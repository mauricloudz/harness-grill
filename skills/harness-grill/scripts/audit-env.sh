#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-.}"
if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: target directory does not exist: $TARGET_DIR" >&2
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

cmd_ver() {
  local bin="$1"
  local flag="${2:---version}"
  if command -v "$bin" >/dev/null 2>&1; then
    local out
    out="$("$bin" "$flag" 2>&1 | head -n 1 || true)"
    printf "yes (%s)" "${out:-installed}"
  else
    printf "no"
  fi
}

echo "# Harness Grill — Environment Audit"
echo ""
echo "- **Target directory:** \`$TARGET_DIR\`"
echo "- **OS / Arch:** $(uname -s) $(uname -m)"
echo "- **Shell:** ${SHELL:-unknown}"
echo ""

echo "## Git Status"
if git -C "$TARGET_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch="$(git -C "$TARGET_DIR" branch --show-current 2>/dev/null || echo 'detached')"
  remote="$(git -C "$TARGET_DIR" remote get-url origin 2>/dev/null || echo 'none')"
  git_user="$(git -C "$TARGET_DIR" config user.name 2>/dev/null || echo 'unset')"
  git_email="$(git -C "$TARGET_DIR" config user.email 2>/dev/null || echo 'unset')"
  dirty="$(git -C "$TARGET_DIR" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  echo "- **Git repo:** yes (branch: \`${branch:-main}\`, uncommitted paths: $dirty)"
  echo "- **Origin remote:** \`$remote\`"
  echo "- **Git identity:** \`$git_user <$git_email>\`"
else
  echo "- **Git repo:** no (will initialize on bootstrap)"
fi
echo ""

echo "## Runtimes & CLI Tools"
echo "- **git:** $(cmd_ver git --version)"
echo "- **python3:** $(cmd_ver python3 --version)"
echo "- **jq:** $(cmd_ver jq --version)"
echo "- **node:** $(cmd_ver node --version)"
echo "- **npm:** $(cmd_ver npm --version)"
echo "- **pnpm:** $(cmd_ver pnpm --version)"
echo "- **bun:** $(cmd_ver bun --version)"
echo "- **go:** $(cmd_ver go version)"
echo "- **cargo:** $(cmd_ver cargo --version)"
echo "- **gh:** $(cmd_ver gh --version)"
echo ""

echo "## Agent CLIs Detected"
ag_present="no"
[ -d "${HOME}/.gemini/antigravity" ] && ag_present="yes (~/.gemini/antigravity)"
claude_present="$(cmd_ver claude --version)"
[ "$claude_present" = "no" ] && [ -d "${HOME}/.claude" ] && claude_present="config (~/.claude)"
codex_present="$(cmd_ver codex --version)"
[ "$codex_present" = "no" ] && [ -d "${HOME}/.codex" ] && codex_present="config (~/.codex)"
echo "- **Google Antigravity:** $ag_present"
echo "- **Claude Code:** $claude_present"
echo "- **OpenAI Codex:** $codex_present"
echo ""

echo "## Detected Project Markers"
markers=()
[ -f "$TARGET_DIR/package.json" ] && markers+=("package.json")
[ -f "$TARGET_DIR/pyproject.toml" ] && markers+=("pyproject.toml")
[ -f "$TARGET_DIR/requirements.txt" ] && markers+=("requirements.txt")
[ -f "$TARGET_DIR/go.mod" ] && markers+=("go.mod")
[ -f "$TARGET_DIR/Cargo.toml" ] && markers+=("Cargo.toml")
[ -d "$TARGET_DIR/supabase/migrations" ] && markers+=("supabase/migrations")
[ -d "$TARGET_DIR/migrations" ] && markers+=("migrations")
[ -d "$TARGET_DIR/.harness" ] && markers+=(".harness (existing)")
[ -f "$TARGET_DIR/AGENTS.md" ] && markers+=("AGENTS.md (existing)")
if [ "${#markers[@]}" -eq 0 ]; then
  echo "- Greenfield / empty directory (no stack files detected)"
else
  for m in "${markers[@]}"; do
    echo "- \`$m\`"
  done
fi
