#!/usr/bin/env bash
set -euo pipefail

# Stack-adaptive deterministic verification sensor (--fast | --full).
# Always validates harness integrity, then runs configured or auto-detected project checks.

MODE="fast"
for arg in "$@"; do
  case "$arg" in
    --fast) MODE="fast" ;;
    --full) MODE="full" ;;
    -h|--help)
      echo "Usage: $0 [--fast | --full]"
      exit 0
      ;;
    *)
      echo "Unknown flag: $arg (expected --fast or --full)" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

FAILURES=0

run_check() {
  local label="$1"
  shift
  printf "==> [verify:%s] %s\n" "$MODE" "$label"
  if "$@"; then
    printf "    PASS: %s\n" "$label"
  else
    printf "    FAIL: %s\n" "$label" >&2
    FAILURES=$((FAILURES + 1))
  fi
}

# 1. Always validate harness JSON / TOML / shell integrity
validate_harness() {
  if command -v python3 >/dev/null 2>&1; then
    python3 - <<'PY'
import json
import sys
from pathlib import Path

json_files = [
    ".harness/TASKS.json",
    ".harness/autonomy.json",
    ".harness/contracts/review-verdict.schema.json",
    ".agents/hooks.json",
    ".claude/settings.json",
    ".codex/hooks.json",
]
for jf in json_files:
    p = Path(jf)
    if p.is_file():
        json.loads(p.read_text(encoding="utf-8"))

try:
    import tomllib
except ImportError:
    tomllib = None

if tomllib is not None:
    toml_paths = [Path(".codex/config.toml")] + sorted(Path(".codex/agents").glob("*.toml")) if Path(".codex/agents").is_dir() else [Path(".codex/config.toml")]
    for tf in toml_paths:
        if tf.is_file():
            tomllib.loads(tf.read_text(encoding="utf-8"))
PY
  fi

  for sh_file in scripts/harness/*.sh; do
    if [ -f "$sh_file" ]; then
      bash -n "$sh_file"
    fi
  done
}

run_check "harness metadata, JSON/TOML, and shell syntax" validate_harness

# 2. Validate SQL multi-tenant RLS if supabase/migrations exists
validate_rls_migrations() {
  python3 - <<'PY'
import re
import sys
from pathlib import Path

mig_dir = Path("supabase/migrations")
if not mig_dir.is_dir():
    sys.exit(0)

all_sql = "\n".join(p.read_text(encoding="utf-8") for p in sorted(mig_dir.glob("*.sql")))
tables = re.findall(
    r"CREATE\s+TABLE(?:\s+IF\s+NOT\s+EXISTS)?\s+(?:public\.)?\"?([a-zA-Z0-9_]+)\"?\s*\(([^;]+?)\);",
    all_sql,
    flags=re.IGNORECASE | re.DOTALL,
)
missing = []
for table_name, body in tables:
    if re.search(r"\btenant_id\b", body, flags=re.IGNORECASE):
        rls_pat = rf"ALTER\s+TABLE\s+(?:ONLY\s+)?(?:public\.)?\"?{re.escape(table_name)}\"?\s+ENABLE\s+ROW\s+LEVEL\s+SECURITY"
        if not re.search(rls_pat, all_sql, flags=re.IGNORECASE):
            missing.append(table_name)

if missing:
    sys.stderr.write(f"Tables with tenant_id missing ENABLE ROW LEVEL SECURITY: {', '.join(missing)}\n")
    sys.exit(1)
PY
}

if [ -d "supabase/migrations" ] && command -v python3 >/dev/null 2>&1; then
  run_check "supabase multi-tenant RLS invariant" validate_rls_migrations
fi

# 3. Custom verify config (.harness/verify.config.json) overrides auto-detection
if [ -f ".harness/verify.config.json" ] && command -v python3 >/dev/null 2>&1; then
  CMDS="$(python3 - "$MODE" <<'PY'
import json, sys
cfg = json.load(open(".harness/verify.config.json", encoding="utf-8"))
mode = sys.argv[1]
cmds = list(cfg.get("fast", []))
if mode == "full":
    cmds.extend(cfg.get("full", []))
for c in cmds:
    print(c)
PY
)"
  if [ -n "$CMDS" ]; then
    while IFS= read -r cmd; do
      [ -z "$cmd" ] && continue
      run_check "custom: $cmd" bash -lc "$cmd"
    done <<< "$CMDS"
  fi
else
  # 4. Auto-detected stack sensors
  if [ -f "package.json" ] && command -v node >/dev/null 2>&1; then
    PKG_MGR="npm"
    if [ -f "pnpm-lock.yaml" ] && command -v pnpm >/dev/null 2>&1; then
      PKG_MGR="pnpm"
    elif [ -f "yarn.lock" ] && command -v yarn >/dev/null 2>&1; then
      PKG_MGR="yarn"
    elif { [ -f "bun.lockb" ] || [ -f "bun.lock" ]; } && command -v bun >/dev/null 2>&1; then
      PKG_MGR="bun"
    fi

    has_script() {
      node -e "const p=require('./package.json'); process.exit(p.scripts && p.scripts['$1'] ? 0 : 1)"
    }

    has_script typecheck && run_check "$PKG_MGR run typecheck" "$PKG_MGR" run typecheck
    has_script lint && run_check "$PKG_MGR run lint" "$PKG_MGR" run lint
    has_script test && run_check "$PKG_MGR run test" "$PKG_MGR" run test

    if [ "$MODE" = "full" ]; then
      has_script build && run_check "$PKG_MGR run build" "$PKG_MGR" run build
      has_script test:e2e && run_check "$PKG_MGR run test:e2e" "$PKG_MGR" run test:e2e
    fi
  fi

  if [ -f "pyproject.toml" ] || [ -f "requirements.txt" ]; then
    command -v ruff >/dev/null 2>&1 && run_check "ruff check ." ruff check .
    command -v pytest >/dev/null 2>&1 && run_check "pytest" pytest
  fi

  if [ -f "go.mod" ] && command -v go >/dev/null 2>&1; then
    run_check "go vet ./..." go vet ./...
    run_check "go test ./..." go test ./...
  fi

  if [ -f "Cargo.toml" ] && command -v cargo >/dev/null 2>&1; then
    run_check "cargo check" cargo check
    run_check "cargo test" cargo test
  fi
fi

if [ "$FAILURES" -gt 0 ]; then
  echo ""
  echo "Verification failed with $FAILURES error(s)." >&2
  exit 1
fi

echo ""
echo "All verify ($MODE) checks passed."
