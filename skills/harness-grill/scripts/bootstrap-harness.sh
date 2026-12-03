#!/usr/bin/env bash
set -euo pipefail

# Materializes an agnostic SSOT + Thin Adapters Agentic Harness into any target repository.

TARGET_DIR="."
PROJECT_NAME=""
TOPOLOGY="4"
AUTONOMY="balanced"
MAX_CYCLES="3"
PONYTAIL="true"
FORCE="false"

usage() {
  cat <<'EOF'
Usage: bootstrap-harness.sh [options]

Options:
  --target DIR          Target project directory (default: .)
  --project NAME        Project name (default: basename of target directory)
  --topology 3|4|6      Role topology preset: 3 (Lean), 4 (Balanced), 6 (Specialist Team)
  --autonomy PROFILE    Autonomy profile: conservative | balanced | high-local
  --max-cycles N        Max Builder <-> Senior Reviewer cycles before escalation (default: 3)
  --ponytail true|false Enable DietrichGebert/ponytail anti-bloat discipline (default: true)
  --force               Overwrite existing .harness/ and AGENTS.md files
  -h, --help            Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target) TARGET_DIR="$2"; shift 2 ;;
    --project) PROJECT_NAME="$2"; shift 2 ;;
    --topology) TOPOLOGY="$2"; shift 2 ;;
    --autonomy) AUTONOMY="$2"; shift 2 ;;
    --max-cycles) MAX_CYCLES="$2"; shift 2 ;;
    --ponytail) PONYTAIL="$2"; shift 2 ;;
    --force) FORCE="true"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

case "$TOPOLOGY" in
  3|4|6) ;;
  *) echo "Error: --topology must be 3, 4, or 6 (got '$TOPOLOGY')" >&2; exit 1 ;;
esac

case "$AUTONOMY" in
  conservative) STOP_HOOK_MODE="block" ;;
  balanced) STOP_HOOK_MODE="warn" ;;
  high-local) STOP_HOOK_MODE="warn" ;;
  *) echo "Error: --autonomy must be conservative, balanced, or high-local (got '$AUTONOMY')" >&2; exit 1 ;;
esac

case "$PONYTAIL" in
  true|false) ;;
  *) echo "Error: --ponytail must be true or false (got '$PONYTAIL')" >&2; exit 1 ;;
esac

if ! printf "%s" "$MAX_CYCLES" | grep -Eq '^[1-9][0-9]*$'; then
  echo "Error: --max-cycles must be a positive integer (got '$MAX_CYCLES')" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATES_DIR="$SKILL_ROOT/templates"

mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
[ -z "$PROJECT_NAME" ] && PROJECT_NAME="$(basename "$TARGET_DIR")"

if [ "$TOPOLOGY" = "6" ]; then
  DEFAULT_BUILDER_ROLE="backend-db"
else
  DEFAULT_BUILDER_ROLE="builder"
fi

TODAY="$(date +%Y-%m-%d)"

# Initialize git repository if needed
if ! git -C "$TARGET_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -C "$TARGET_DIR" init -b main >/dev/null 2>&1 || git -C "$TARGET_DIR" init >/dev/null
fi

render_template() {
  local src="$1"
  local dst="$2"
  if [ -f "$dst" ] && [ "$FORCE" != "true" ]; then
    echo "Skipping existing file (use --force to overwrite): $dst"
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  python3 - "$src" "$dst" "$PROJECT_NAME" "$TOPOLOGY" "$AUTONOMY" "$MAX_CYCLES" "$PONYTAIL" "$DEFAULT_BUILDER_ROLE" "$TODAY" "$STOP_HOOK_MODE" <<'PY'
import sys
from pathlib import Path

src, dst, project, topology, autonomy, max_cycles, ponytail, builder_role, today, stop_mode = sys.argv[1:]
content = Path(src).read_text(encoding="utf-8")
replacements = {
    "{{PROJECT_NAME}}": project,
    "{{TOPOLOGY}}": f"{topology}-roles",
    "{{AUTONOMY_PROFILE}}": autonomy,
    "{{MAX_REVIEW_CYCLES}}": max_cycles,
    "{{PONYTAIL_ENABLED}}": ponytail,
    "{{DEFAULT_BUILDER_ROLE}}": builder_role,
    "{{DATE}}": today,
    "{{STOP_HOOK_MODE}}": stop_mode,
}
for k, v in replacements.items():
    content = content.replace(k, v)
Path(dst).write_text(content, encoding="utf-8")
PY
}

# 1. Core SSOT files
render_template "$TEMPLATES_DIR/AGENTS.md.tmpl" "$TARGET_DIR/AGENTS.md"
render_template "$TEMPLATES_DIR/harness/SPEC.md.tmpl" "$TARGET_DIR/.harness/SPEC.md"
render_template "$TEMPLATES_DIR/harness/TASKS.json.tmpl" "$TARGET_DIR/.harness/TASKS.json"
render_template "$TEMPLATES_DIR/harness/PROGRESS.md.tmpl" "$TARGET_DIR/.harness/PROGRESS.md"
render_template "$TEMPLATES_DIR/harness/DECISIONS.md.tmpl" "$TARGET_DIR/.harness/DECISIONS.md"
render_template "$TEMPLATES_DIR/harness/TECH_DEBT.md.tmpl" "$TARGET_DIR/.harness/TECH_DEBT.md"
render_template "$TEMPLATES_DIR/harness/AUTONOMY.md.tmpl" "$TARGET_DIR/.harness/AUTONOMY.md"
render_template "$TEMPLATES_DIR/harness/autonomy.json.tmpl" "$TARGET_DIR/.harness/autonomy.json"

mkdir -p "$TARGET_DIR/.harness/contracts"
cp "$TEMPLATES_DIR/harness/contracts/review-verdict.schema.json" \
   "$TARGET_DIR/.harness/contracts/review-verdict.schema.json"

# 2. Role definitions for selected topology
mkdir -p "$TARGET_DIR/.harness/roles"
if [ "$FORCE" = "true" ]; then
  rm -f "$TARGET_DIR/.harness/roles/"*.md
fi

copy_role() {
  local role_file="$1"
  cp "$TEMPLATES_DIR/harness/roles/$role_file" "$TARGET_DIR/.harness/roles/$role_file"
}

copy_role "01-orchestrator.md"
case "$TOPOLOGY" in
  3)
    copy_role "02-builder.md"
    ;;
  4)
    copy_role "02-builder.md"
    copy_role "05-qa-browser.md"
    ;;
  6)
    copy_role "02-frontend-ui.md"
    copy_role "03-backend-db.md"
    copy_role "04-ai-integrations.md"
    copy_role "05-qa-browser.md"
    ;;
esac
copy_role "06-senior-reviewer.md"

# 3. Project skills inside .agents/skills/
for skill_name in task-execution senior-review session-handoff; do
  render_template \
    "$TEMPLATES_DIR/project-skills/$skill_name/SKILL.md.tmpl" \
    "$TARGET_DIR/.agents/skills/$skill_name/SKILL.md"
done

# 4. Copy deterministic runtime scripts
mkdir -p "$TARGET_DIR/scripts/harness"
for s in guard-pretool.sh verify.sh check-stop.sh sync-adapters.sh validate-verdict.sh smoke-test.sh; do
  cp "$SCRIPT_DIR/$s" "$TARGET_DIR/scripts/harness/$s"
  chmod +x "$TARGET_DIR/scripts/harness/$s"
done

# 5. Generate thin adapters for Antigravity, Claude Code, and Codex
bash "$TARGET_DIR/scripts/harness/sync-adapters.sh" "$TARGET_DIR"

echo ""
echo "Harness Grill materialized successfully in: $TARGET_DIR"
echo "  Project:   $PROJECT_NAME"
echo "  Topology:  ${TOPOLOGY}-roles (includes read-only senior-reviewer)"
echo "  Autonomy:  $AUTONOMY (policy: .harness/AUTONOMY.md)"
echo "  Next step: bash scripts/harness/smoke-test.sh && bash scripts/harness/verify.sh --fast"
