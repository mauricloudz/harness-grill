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
- **Skills:** `.claude/skills/<skill-name>/SKILL.md`. Claude Code does **not** read `.agents/skills/`, so `sync-adapters.sh` makes each `.claude/skills/<skill-name>` a relative link to `.agents/skills/<skill-name>` (the SSOT), which Claude Code follows and loads once. Where the target OS is Windows, or the link cannot be created, it writes a copy with a generated-by marker instead. Other entries (user-authored folders, links that point elsewhere) are never touched. Edit skills only in `.agents/skills/`; a new or removed skill needs `sync`.
  - **Teams with Windows:** a checkout without symlink support turns each committed link into a small text file (`doctor` reports it as `adapter_drift`, `sync` replaces it with a copy). Set `"skills_mirror": "copy"` in `.harness/autonomy.json` so that every machine generates the same files. The default is `auto`.
- **Hooks & Permissions:** `.claude/settings.json` (generated; never hand-edit)
  - Top-level `"hooks"` object with `"PreToolUse"` (`matcher: "Bash|PowerShell|Edit|Write|Read"`) and `"Stop"`.
  - Hook entries always use the bash form on every OS, with `"shell": "bash"`: `"$CLAUDE_PROJECT_DIR/scripts/harness/guard-pretool.sh" --host claude` and `.../check-stop.sh`. Claude Code runs hooks through bash (Git Bash on Windows), so `%VAR%\...\harness.cmd` commands are wrong there.
  - **Interpreter:** the launchers find Python 3 by themselves. If they pick the wrong one, set `HARNESS_PYTHON` to a path or a command with arguments (`py -3`), for example under `env` in `.claude/settings.local.json`. An unusable value blocks every guarded tool call.
  - **stdin JSON (`snake_case`):** `hook_event_name`, `cwd`, `tool_name`, `tool_input` (`command`, `file_path`), and for `Stop`: `stop_hook_active`.
  - **Blocking output:** `deny` exits `2` with `Blocked by Harness Grill: <reason>` on `stderr` (the documented blocking path, evaluated before permission rules). `ask` prints `{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "ask", "permissionDecisionReason": "..."}}` and exits `0`.
  - **`permissions`:** `deny` (`Read`/`Edit` of `.env*`, `*.pem`, `*.key`; `Write(...)` rules never match, so none are generated), `ask` (harness control files, `gh pr merge`, the `skills` installer, pushes to `main`/`master`) and, for `balanced`/`high-local`, `allow` generated from `permission_preset` (includes the harness scripts such as `brief.sh`, the session-start command; see [autonomy-profiles.md](./autonomy-profiles.md)). Rules are evaluated deny, then ask, then allow.
  - **Stop hook verification:** with `stop_hook_verify` set to `always`, or `cloud` and `CLAUDE_CODE_REMOTE=true`, the Stop hook runs `verify --fast` (timeout `stop_hook_verify_timeout_seconds`, default 480) when the working tree has changes and blocks the stop with the last lines of output while it fails. After three blocked tries it allows the stop and prints a `{"systemMessage": ...}` warning. Only Claude Code does this: the other hosts' Stop hooks time out after about 15 seconds, so they keep the `PROGRESS.md` check only.
  - **Protected paths:** `permissions.ask` also lists `Edit(/REVIEW.md)`, `Edit(/.github/CODEOWNERS)` and one `Edit(/<glob>)` per `protected_paths` entry.
  - **Extension file:** project-specific Claude Code settings go in `.harness/claude-settings.extra.json`. `sync` deep-merges it into the generated settings (lists: generated first, then new items; scalars: extra wins), so generated deny/ask rules and hooks cannot be removed and no hand-merge is needed after `sync`. Invalid JSON makes `sync` fail.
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

## 4. Cursor (Optional Adapter)

Enable with `--adapters all` or `"adapters": ["antigravity", "claude", "codex", "cursor"]` in `.harness/autonomy.json`:
- `.cursor/rules/00-harness.mdc`: `alwaysApply: true` pointer to `AGENTS.md` and `.harness/`.
- `.cursor/rules/role-<id>.mdc`: Scoped role rules generated from `.harness/roles/*.md` with `globs` derived from `write_paths`.

---

## 5. Gemini CLI (Optional Adapter)

Enable with `--adapters all` or include `"gemini"` in `.harness/autonomy.json`:
- `GEMINI.md`: Thin pointer `@AGENTS.md`.
- `.gemini/settings.json`: `PreToolUse` and `Stop` hooks invoking the same `guard` and `stop` commands.
- `.gemini/agents/<role-id>.md`: Subagent files generated from `.harness/roles/*.md` (`read_only: true` on `senior-reviewer`).

---

## Cross-Platform Hook Execution (macOS, Linux & Windows)

- Core logic runs in Python 3 stdlib (`scripts/harness/harness.py`) with zero third-party packages.
- On **macOS / Linux / WSL / Git Bash**, `sync-adapters.sh` emits `.sh` hook wrappers.
- On **Windows (CMD / PowerShell)**, `harness.cmd sync` (or `--os windows`) emits `harness.cmd` hook commands for Antigravity, Codex and Gemini (Claude Code always gets the bash form and needs Git Bash on `PATH`) that resolve `py -3`, `python`, or `python3` safely without hitting the Microsoft Store stub.
- Run `doctor` (`bash scripts/harness/doctor.sh` or `scripts\harness\harness.cmd doctor`) anytime to detect OS hook mismatch or adapter drift.

---

## Multi-Protocol Auto-Detection in Shared Scripts

Both `guard` and `stop` inspect incoming `stdin` JSON + environment variables to detect the active host automatically:

1. Presence of `toolCall` or `hookEventName` (camelCase) → **Antigravity protocol**.
2. Presence of `CLAUDE_PROJECT_DIR` or `CLAUDE_CODE` env var → **Claude Code protocol**.
3. `--host gemini` or fallback with `tool_name` / `session_id` → **Codex / Gemini CLI protocol** (`exit 2` + `stderr`).
