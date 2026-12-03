# Cross-CLI Adapter Contracts (Antigravity, Claude Code & Codex)

Harness Grill maintains one Source of Truth in `AGENTS.md` and `.harness/`, and generates thin, tool-specific adapters via `scripts/harness/sync-adapters.sh`.

---

## 1. Google Antigravity

- **Root instructions:** `AGENTS.md` (discovered natively walking up to repo root).
- **Skills:** `.agents/skills/<skill-name>/SKILL.md`.
- **Hooks:** `.agents/hooks.json`
  - Top-level keys are named hook groups (`"harness-guard"`, `"harness-stop"`).
  - `PreToolUse` entries use `{ "matcher": "run_command|write_file|edit_file|read_file", "hooks": [{ "type": "command", "command": "../scripts/harness/guard-pretool.sh" }] }`.
  - `Stop` entries are a flat array of handler objects: `[{ "type": "command", "command": "../scripts/harness/check-stop.sh" }]`.
  - **Working directory:** directory containing `hooks.json` (`.agents/`), so scripts use `../scripts/harness/...`.
  - **stdin JSON (`camelCase`):** `hookEventName`, `cwd`, `toolCall.name`, `toolCall.args` (`CommandLine`, `Path`), and for `Stop`: `continuationActive`, `terminationReason`.
  - **stdout JSON:**
    - `PreToolUse`: `{"decision": "allow" | "deny" | "ask" | "force_ask", "reason": "..."}`
    - `Stop`: `{"decision": "continue", "reason": "..."}` (or `{}` to allow stop).

---

## 2. Claude Code

- **Root instructions:** `CLAUDE.md` containing `@AGENTS.md` and pointer to `.harness/`.
- **Skills:** `.agents/skills/` (or linked via `npx skills add`).
- **Hooks & Permissions:** `.claude/settings.json`
  - Top-level `"hooks"` object with `"PreToolUse"` (`matcher: "Bash|Edit|Write|Read"`) and `"Stop"`.
  - Commands invoke `"$CLAUDE_PROJECT_DIR/scripts/harness/guard-pretool.sh"` and `"$CLAUDE_PROJECT_DIR/scripts/harness/check-stop.sh"`.
  - **stdin JSON (`snake_case`):** `hook_event_name`, `cwd`, `tool_name`, `tool_input` (`command`, `file_path`), and for `Stop`: `stop_hook_active`.
  - **Blocking output:** Structured JSON `{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny"|"ask"|"allow", "permissionDecisionReason": "..."}}` (exit `0`), or `exit 2` with reason on `stderr`.
- **Subagents:** `.claude/agents/<role-id>.md`
  - Markdown files with YAML frontmatter (`name`, `description`, `model`, `tools` / `disallowedTools`) generated directly from `.harness/roles/*.md`.

---

## 3. OpenAI Codex

- **Root instructions:** `AGENTS.md` (read natively).
- **Skills:** `.agents/skills/<skill-name>/SKILL.md`.
- **Config:** `.codex/config.toml`
  - Sets default sandbox policy, approval policy, and profiles.
- **Hooks:** `.codex/hooks.json`
  - Top-level `"hooks"` object with `"PreToolUse"` (`matcher: "Bash"`) and `"Stop"`.
  - Commands resolve repo root dynamically (`"$(git rev-parse --show-toplevel)/scripts/harness/guard-pretool.sh"`).
  - **stdin JSON (`snake_case`):** `session_id`, `cwd`, `tool_name`, `tool_input.command`.
  - **Blocking output:** `exit 2` with human-readable denial reason on `stderr` (or `exit 0` to allow).
  - **Note:** Codex requires users to review and trust repo hooks once via `/hooks` on first launch.
- **Subagents:** `.codex/agents/<role-id>.toml`
  - TOML manifests (`name`, `description`, `model_reasoning_effort`, `sandbox_mode`, `developer_instructions`) generated directly from `.harness/roles/*.md`.

---

## Multi-Protocol Auto-Detection in Shared Scripts

Both `guard-pretool.sh` and `check-stop.sh` inspect incoming `stdin` JSON + environment variables to detect the active host automatically:

1. Presence of `toolCall` or `hookEventName` (camelCase) → **Antigravity protocol**.
2. Presence of `CLAUDE_PROJECT_DIR` or `CLAUDE_CODE` env var (or `hook_event_name` with Claude tool names) → **Claude Code protocol**.
3. Fallback with `tool_name` / `session_id` → **Codex protocol**.
