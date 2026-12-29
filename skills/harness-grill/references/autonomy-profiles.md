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
| Always asks (Claude `permissions.ask` + guard) | Harness control files (`autonomy.json`, `claude-settings.extra.json`, `.claude/settings*.json`, `scripts/harness/**`), `gh pr merge`, pushes to `main`/`master`, deploy commands, dependency installs, `git checkout --`/`restore`/`stash drop`/`clean`, remote DB push | same | same |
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
| `never_stage_paths` | list of globs | Same glob dialect as `protected_paths`, for files that must never be versioned, e.g. `private/**`. The guard denies a `git add`/`git stage` that would stage a match (it asks git which files the pathspecs cover), and a `git commit` whose index, `-a` or pathspecs include one; deleting or untracking a match is allowed. `doctor` check `never_stage` warns about matches that are already tracked. `bootstrap --never-stage` sets them. Default `[]`. |
| `git_policy.allow_ai_coauthorship` | boolean | With `false`, the guard denies AI co-author trailers and "generated with/by" lines in `git commit`, `git tag`/`merge` messages and in `gh pr create/edit/comment/review/merge`, `gh issue create/edit/comment`, `gh release create/edit` and `gh api`, including body and notes files. A `gh` body or notes file the guard cannot read is denied. |
| `git_policy.forbidden_deliverable_terms` | list of strings | Literal, case-insensitive terms (word-bounded on letters and digits) that must not appear in the text of those same commands. Branch names, repository names and file paths are not checked. Default `[]`. |
| `git_policy.commit_format` | `standard` \| `short` | `short`: the guard denies a commit message with more than one non-blank line. `bootstrap --commit-format`. Default `standard`. |
| `git_policy.deliverable_language` | string | Language for commits, PR titles, bodies and comments; the `task-execution` skill follows it. Not enforced by the guard. `bootstrap --deliverable-language`. Default `""`. |
| `task_branch_prefixes` | list | Default `["feat/", "fix/", "chore/", "docs/"]`; `bootstrap --branch-prefix tarea` (repeatable or comma-separated) appends `tarea/`. |
| `task_loop` | `off` \| `on` | `on`: after a task the agent runs `scripts/harness/next-task.sh` and starts the returned package without asking; it stops only for a HITL gate, a design or scope decision, a review escalation, or when nothing is eligible. `off`: it reports the next package and waits. Default when absent: `off`; `bootstrap` writes `on` for `balanced` and `high-local`, `off` for `conservative` (`--task-loop on\|off` overrides). |
| `docs_only_warning` | `warn` \| `off` | `verify --full` prints a `WARN:` (never changes the exit code) when the branch differs from `main`/`master` only in documentation (`*.md`, `*.mdx`, `*.txt`, `docs/**`, `.harness/**`). Default `warn`. |
| `environment_strategy` | `local-first` \| `cloud` (optional) | Set by `bootstrap --environments`. `local-first` also adds one line to `AGENTS.md` and an ADR to `DECISIONS.md`: local emulators and test data, paid cloud resources need the owner's approval. Absent means no stated strategy. |
| `progress_max_lines` | number | Lines of `.harness/PROGRESS.md` that `brief` prints; `doctor` check `context_size` warns when the file is longer. Older history belongs in `.harness/PROGRESS_ARCHIVE.md`. Default `45` (also when absent); `0` disables. |
| `index_max_lines` | number | `doctor` `context_size` warns when `.harness/INDEX.md` is longer. Default `120` (also when absent); `0` disables. |

`balanced` and `high-local` write `push_task_branches: allow`; `conservative` writes `ask`.

### What the guard does not see

These checks read the shell commands the agent runs, including inline code (`bash -c` and `-lc`, `sh`, `zsh`, `eval`, `npx -c`, `cmd /c`, `pwsh -Command`, text fed to a shell, `find -exec`) and argument lists sent by a host. When the guard cannot tell which files a `git add` takes (loops, `xargs`, `$(…)`, a pathspec file), it denies only if a matching file could be staged. `never_stage_paths` matches paths, not contents: a private file copied or moved elsewhere is no longer covered. Script files and git aliases are not read, nor are PowerShell `-EncodedCommand`, commands run on another host, or programs that call git or `gh` themselves. Text sent through GitHub MCP tools, or typed by a person in a terminal or in the web interface, is not checked. Text the guard cannot know in advance (an editor session, the output of another program) is not checked either, apart from unreadable `gh` body files, which are denied.

### `brief` (read-only)

`bash scripts/harness/brief.sh [--target DIR] [--json]` is the first step of a session. It prints the project name, branch, last commit, number of dirty paths, a one-line policy summary, the next package (same logic as `next-task`), the first `progress_max_lines` lines of `PROGRESS.md`, and a pointer to `.harness/INDEX.md` when it exists. It never writes. It exits 1 only without a `.harness/` directory; a malformed `TASKS.json` is reported on the next-package line with exit 0.

### `next-task` (read-only)

`bash scripts/harness/next-task.sh [--target DIR] [--json] [--owner ROLE]` reads `.harness/TASKS.json` and never writes. An `in_progress` task is reported first (resume). Otherwise the first `pending` task, in file order, whose package is eligible wins: every dependency outside the package must be `done` or `review`. The result is the package's tasks that are not `done`, in file order, plus `branch` (the project's own prefix when `--branch-prefix` added one, else the first of `task_branch_prefixes`, followed by the package's first task id, e.g. `feat/T-004`), `stack_on` (the branch of an unmerged `review` dependency, so the new branch is stacked on it), `hitl_required` and `loop`. With nothing eligible it says why (all done, waiting for review, blocked by which ids) and exits 0 with `"tasks": []`. A malformed file, an unknown dependency id or a dependency cycle exits 1.

### Project-specific Claude Code settings

Put extra permissions, hooks or settings in `.harness/claude-settings.extra.json` instead of editing `.claude/settings.json`. On every `sync` it is deep-merged into the generated file: objects merge recursively, arrays keep the generated items first and append new ones (no duplicates), and scalars from the extra file win. Generated deny/ask rules and the guard/stop hooks cannot be removed this way. Invalid JSON fails `sync`. Editing the file needs human approval, and `doctor` check `claude_permissions` warns about over-broad merged rules (`Bash(*)`, `Bash(git push *)`, interpreter wildcards, any `Write(...)` rule).

### Existing projects

Projects bootstrapped before these keys exist keep `permission_preset: none` (no allow rules) after `upgrade-harness`; the upgrade prints a note. To opt in, set `"permission_preset": "<profile>"` and `"push_task_branches": "allow"` in `.harness/autonomy.json`, then run `bash scripts/harness/sync-adapters.sh`. Likewise `task_loop` stays `off` until you set `"task_loop": "on"`; run `upgrade-harness --update-skills` to get the package-aware `task-execution` skill.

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
5. Installing a third-party skill with the `skills` installer (`npx skills add` and equivalents). This one is built into the guard, so existing projects get it on upgrade.
6. Deploying. The guard asks before package scripts, `make`/`just`/`task` targets and script files named `deploy` (also `cf:deploy`, `deploy:prod`), the deploy subcommands of provider CLIs (`wrangler`, `vercel`, `netlify`, `fly`, `firebase`, `gcloud`, `railway`, `terraform`, `pulumi` and similar) and `gh workflow run` of a deploy workflow. `--dry-run` passes on provider CLIs only. It does not see `kubectl`, `helm` or a deploy inside a script with another name: add ask rules in `.harness/claude-settings.extra.json` or patterns in `ask_command_patterns` for those.
7. Proceeding after hitting `max_review_cycles` (default: `3`) with unresolved `P0` or `P1` findings.
