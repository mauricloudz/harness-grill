# Autonomy Profiles & Guardrail Policy

Autonomy in Harness Grill is **explicit, file-backed, and enforceable by deterministic hooks**.
Phase 3 generates both:
- `.harness/AUTONOMY.md` — human-readable declaration signed off by the project owner.
- `.harness/autonomy.json` — machine-readable policy enforced by `scripts/harness/guard-pretool.sh` and `scripts/harness/check-stop.sh`, and rendered into `.claude/settings.json` by `sync-adapters.sh`.

---

## Preset Profiles

`bootstrap --autonomy <profile>` writes `profile`, `permission_preset`, `push_task_branches` and the stop-hook mode below. Everything in this table is generated or enforced by the engine.

| Behavior | `conservative` | `balanced` *(Recommended)* | `high-local` |
| :--- | :--- | :--- | :--- |
| Claude Code allow list (no prompt) | none | Edits anywhere in the project (`Edit(/**)`), read-only git, `git add/commit/switch/checkout -b/restore --staged/mv`, harness scripts (`verify`, `doctor`, `smoke-test`, `validate-verdict`, `sync-adapters`), and the detected stack's check commands (package scripts `test/lint/typecheck/build/format/check`, `pytest`/`ruff`/`mypy`, `go test/build/vet`, `cargo test/build/check/clippy/fmt`) | `balanced` plus `<pm> run *`, `git merge`, `git pull --ff-only`, `git stash push/list`, `gh pr create/edit/ready/view/status/checks/diff` |
| Push of task branches (`git push origin <prefix>…`) | Ask (`push_task_branches: ask`) | Allowed (`allow`) | Allowed (`allow`) |
| Push of `main`/`master`/other branches, tags, `--all`, deletes | Ask | Ask | Ask |
| Always asks (Claude `permissions.ask` + guard) | Harness control files (`autonomy.json`, `claude-settings.extra.json`, `.claude/settings*.json`, `scripts/harness/**`), `gh pr merge`, pushes to `main`/`master`, dependency installs, `git checkout --`/`restore`/`stash drop`/`clean`, remote DB push | same | same |
| Always denied (guard exit 2) | Destructive commands (`rm -rf /`, `git push --force`, `git reset --hard`, `git clean -fdx`), `DROP`/`TRUNCATE`, curl/wget piped to a shell, secret files (`.env*`, `*.pem`, `*.key`, `id_rsa`), committed migrations on `main`, AI co-authorship trailers and non-Conventional commits (when configured) | same | same |
| Stop hook on stale `PROGRESS.md` | `block` | `warn` | `warn` |
| Codex `approval_policy` | `untrusted` | `on-request` | `on-request` |

The guard (push policy, deny/ask patterns, stop hook) applies to every adapter. The **allow lists exist only for Claude Code**: Codex, Antigravity, Gemini CLI and Cursor get the guard and the push policy but no allow lists, so their prompts follow each tool's own approval settings.

---

## Policy Keys (`.harness/autonomy.json`)

| Key | Values | Meaning |
| :--- | :--- | :--- |
| `permission_preset` | `none` \| `conservative` \| `balanced` \| `high-local` | Which Claude Code allow list `sync` generates. Default when absent: `none`. |
| `push_task_branches` | `ask` \| `allow` | With `allow`, the guard approves `git push [-u] origin <branch>` (or a bare `git push`) when every target starts with a task prefix. Force-ish flags, tags, deletes, `+refspec`, compound commands and `src:dst` refspecs with a non-task side fall back to ask. |
| `stop_hook_verify` | `off` \| `cloud` \| `always` | Claude Code only: the Stop hook runs `verify --fast` when files changed and blocks while it fails (three tries, then it allows with a warning). `cloud` runs only when `CLAUDE_CODE_REMOTE=true`. Default when absent: `off`; `bootstrap --stop-verify` writes `cloud` unless told otherwise. Other hosts are unaffected (their hook timeouts are about 15 s). |
| `stop_hook_verify_timeout_seconds` | number | Timeout for that run, default `480`. A timeout counts as a failure. |
| `protected_paths` | list of globs | Gitignore-style globs (`**`, `*`, `?`) relative to the repo root for files that decide what passes, e.g. `tests/acceptance/**`. Write tools and shell writes (redirections, `tee`, `sed -i`, `mv`/`cp`/`rm`) on a match need human approval; Claude gets an `Edit(/<glob>)` ask rule. `bootstrap --protect` sets them. `REVIEW.md` and `.github/CODEOWNERS` are always protected. |
| `task_branch_prefixes` | list | Default `["feat/", "fix/", "chore/", "docs/"]`; `bootstrap --branch-prefix tarea` (repeatable or comma-separated) appends `tarea/`. |

`balanced` and `high-local` write `push_task_branches: allow`; `conservative` writes `ask`.

### Project-specific Claude Code settings

Put extra permissions, hooks or settings in `.harness/claude-settings.extra.json` instead of editing `.claude/settings.json`. On every `sync` it is deep-merged into the generated file: objects merge recursively, arrays keep the generated items first and append new ones (no duplicates), and scalars from the extra file win. Generated deny/ask rules and the guard/stop hooks cannot be removed this way. Invalid JSON fails `sync`. Editing the file needs human approval, and `doctor` check `claude_permissions` warns about over-broad merged rules (`Bash(*)`, `Bash(git push *)`, interpreter wildcards, any `Write(...)` rule).

### Existing projects

Projects bootstrapped before these keys exist keep `permission_preset: none` (no allow rules) after `upgrade-harness`; the upgrade prints a note. To opt in, set `"permission_preset": "<profile>"` and `"push_task_branches": "allow"` in `.harness/autonomy.json`, then run `bash scripts/harness/sync-adapters.sh`.

---

## Standard Hard Denylist (Always Active)

`guard-pretool.sh` inspects shell commands and file paths before execution across Antigravity, Claude Code, Codex and Gemini CLI. In Claude Code a deny exits `2` with the reason on stderr:

1. **Destructive filesystem & Git operations:**
   - `rm -rf /`, `rm -rf ~`, `rm -rf /*`, `rm -rf .git`
   - `git push --force`, `git push -f`, `git reset --hard`, `git clean -fdx`
2. **Destructive database commands:**
   - `DROP TABLE`, `DROP DATABASE`, `TRUNCATE TABLE`, `supabase db reset --linked`
3. **Secret protection:**
   - Direct reads/writes to `.env`, `.env.local`, `.env.production`, `.env.staging`, `id_rsa`, `*.pem`, `*.key`.
   - `.env.example` and `.env.template` remain explicitly allowed.
4. **Immutable migrations (when `protect_committed_migrations: true`):**
   - Blocks editing existing SQL migration files already committed to `main` (agents must create a new forward migration).

---

## Standard HITL Approval Gates

Regardless of preset, agents pause and ask the human (one question at a time, per the generated `AGENTS.md` → **Asking the Human**) before:
1. Applying remote schema or security/RLS migrations.
2. Adding new paid services, external APIs, or unapproved runtime dependencies.
3. Pushing `main` or other non-task branches (or any push under `push_task_branches: ask`), merging pull requests, deploying to production, or altering `.harness/SPEC.md` or `.harness/AUTONOMY.md`.
4. Editing the harness guardrails (`.harness/autonomy.json`, `.harness/claude-settings.extra.json`, `.claude/settings*.json`, `scripts/harness/**`, `REVIEW.md`, `.github/CODEOWNERS`, and every `protected_paths` glob), by edit tools or by shell writes (redirections, `tee`, `sed -i`, `mv`/`cp`/`rm`, interpreter one-liners).
5. Proceeding after hitting `max_review_cycles` (default: `3`) with unresolved `P0` or `P1` findings.
