#!/usr/bin/env bash
set -euo pipefail

# Non-destructive upgrader for existing Harness Grill projects.
# Refreshes scripts/harness/*, optional project skills, and regenerates thin CLI adapters
# while strictly preserving user-owned SSOT files (AGENTS.md, SPEC.md, TASKS.json,
# PROGRESS.md, DECISIONS.md, TECH_DEBT.md, AUTONOMY.md, autonomy.json, roles/*.md).

TARGET_DIR="."
DRY_RUN="false"
UPDATE_SKILLS="false"
SKIP_SMOKE="false"

usage() {
  cat <<'EOF'
Usage: upgrade-harness.sh [options]

Options:
  --target DIR       Target project directory containing an existing .harness/ (default: .)
  --dry-run          Print planned updates without modifying any files
  --update-skills    Also refresh .agents/skills/{task-execution,senior-review,session-handoff}/SKILL.md
  --skip-smoke       Skip running scripts/harness/smoke-test.sh after upgrading
  -h, --help         Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target) TARGET_DIR="$2"; shift 2 ;;
    --dry-run) DRY_RUN="true"; shift ;;
    --update-skills) UPDATE_SKILLS="true"; shift ;;
    --skip-smoke) SKIP_SMOKE="true"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATES_DIR="$SKILL_ROOT/templates"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: target directory does not exist: $TARGET_DIR" >&2
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

if [ ! -d "$TARGET_DIR/.harness" ]; then
  echo "Error: $TARGET_DIR does not have a .harness/ directory. Run bootstrap-harness.sh first." >&2
  exit 1
fi

RUNTIME_SCRIPTS=(
  "guard-pretool.sh"
  "verify.sh"
  "check-stop.sh"
  "sync-adapters.sh"
  "validate-verdict.sh"
  "smoke-test.sh"
)

echo "Harness Grill Upgrade"
echo "  Target:        $TARGET_DIR"
echo "  Mode:          $([ "$DRY_RUN" = "true" ] && echo 'dry-run (no writes)' || echo 'apply')"
echo "  Preserved:     AGENTS.md, .harness/{SPEC,PROGRESS,DECISIONS,TECH_DEBT,AUTONOMY}.md, .harness/{TASKS,autonomy}.json, .harness/roles/*.md"
echo ""

UPDATED_COUNT=0
for s in "${RUNTIME_SCRIPTS[@]}"; do
  src="$SCRIPT_DIR/$s"
  dst="$TARGET_DIR/scripts/harness/$s"
  if [ ! -f "$src" ]; then
    continue
  fi
  if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
    echo "  [unchanged] scripts/harness/$s"
    continue
  fi
  if [ "$DRY_RUN" = "true" ]; then
    echo "  [would update] scripts/harness/$s"
  else
    mkdir -p "$TARGET_DIR/scripts/harness"
    cp "$src" "$dst"
    chmod +x "$dst"
    echo "  [updated] scripts/harness/$s"
  fi
  UPDATED_COUNT=$((UPDATED_COUNT + 1))
done

if [ "$UPDATE_SKILLS" = "true" ]; then
  META_JSON="$(python3 - "$TARGET_DIR" <<'PY'
import json, re, sys
from pathlib import Path
root = Path(sys.argv[1])
max_cycles = "3"
ponytail = "true"
tasks_p = root / ".harness" / "TASKS.json"
if tasks_p.is_file():
    try:
        max_cycles = str(json.loads(tasks_p.read_text(encoding="utf-8")).get("max_review_cycles", 3))
    except Exception:
        pass
agents_p = root / "AGENTS.md"
if agents_p.is_file():
    m = re.search(r"`Ponytail`\s*=\s*`(true|false)`", agents_p.read_text(encoding="utf-8"))
    if m:
        ponytail = m.group(1)
print(f"{max_cycles}|{ponytail}")
PY
)"
  MAX_CYCLES="${META_JSON%%|*}"
  PONYTAIL="${META_JSON##*|}"

  for skill_name in task-execution senior-review session-handoff; do
    src="$TEMPLATES_DIR/project-skills/$skill_name/SKILL.md.tmpl"
    dst="$TARGET_DIR/.agents/skills/$skill_name/SKILL.md"
    if [ "$DRY_RUN" = "true" ]; then
      echo "  [would update] .agents/skills/$skill_name/SKILL.md"
    else
      mkdir -p "$(dirname "$dst")"
      python3 - "$src" "$dst" "$MAX_CYCLES" "$PONYTAIL" <<'PY'
import sys
from pathlib import Path
src, dst, max_cycles, ponytail = sys.argv[1:]
content = Path(src).read_text(encoding="utf-8")
content = content.replace("{{MAX_REVIEW_CYCLES}}", max_cycles).replace("{{PONYTAIL_ENABLED}}", ponytail)
Path(dst).write_text(content, encoding="utf-8")
PY
      echo "  [updated] .agents/skills/$skill_name/SKILL.md"
    fi
    UPDATED_COUNT=$((UPDATED_COUNT + 1))
  done
fi

if [ "$DRY_RUN" = "true" ]; then
  echo ""
  echo "Dry run complete ($UPDATED_COUNT planned change(s)). Would run sync-adapters.sh and smoke-test.sh."
  exit 0
fi

echo ""
echo "Regenerating thin CLI adapters..."
bash "$TARGET_DIR/scripts/harness/sync-adapters.sh" "$TARGET_DIR"

if [ "$SKIP_SMOKE" != "true" ]; then
  echo ""
  echo "Running project smoke tests..."
  bash "$TARGET_DIR/scripts/harness/smoke-test.sh"
fi

echo ""
echo "Upgrade complete ($UPDATED_COUNT file(s) updated; all SSOT specs/tasks/autonomy preserved)."
