# Changelog

All notable changes to **Harness Grill** are documented in this file.

## [Unreleased]

### Added
- **`brief`** (`scripts/harness/brief.sh`, read-only, `--target`, `--json`): one screen to start a session with branch, last commit, dirty paths, policy, the next task package and the top of `PROGRESS.md`. It is a runtime file and is allowed in the `balanced`/`high-local` Claude permissions.
- **Lazy file map `.harness/INDEX.md`:** written by `bootstrap` with the harness paths and one line per top-level directory; project-owned, never overwritten. `upgrade` prints a hint when it is missing.
- **Size limits:** policy keys `progress_max_lines` (default 45) and `index_max_lines` (default 120) with `doctor` check **`context_size`** (warning only; `0` disables).
- **Scratch directory:** `.harness/scratch/` is git-ignored for throwaway QA scripts, screenshots and media.
- **`untracked_caches`:** `doctor` and `verify --full` warn when `.cloudflare`, `.wrangler`, `.vercel`, `.netlify`, `playwright-report` or `test-results` is untracked and not ignored.

### Changed
- Sessions now start with `brief.sh` in `AGENTS.md`, the `task-execution` and `session-handoff` skills, the orchestrator role and the Cursor adapter, instead of reading git status, `PROGRESS.md` and `next-task` one by one.
- `AGENTS.md` is shorter (tighter intro, Session Start, question rule and Map) and gains the scratch-files invariant.
- `session-handoff` keeps `PROGRESS.md` within `progress_max_lines` and moves older history to `.harness/PROGRESS_ARCHIVE.md`.

## [0.4.0] - 2026-12-20

### Added
- **Autonomy presets now do something in Claude Code:** `.harness/autonomy.json` gains `permission_preset` (`none|conservative|balanced|high-local`), `push_task_branches` (`ask|allow`) and `task_branch_prefixes` (default `feat/ fix/ chore/ docs/`; `bootstrap --branch-prefix` appends more). `sync` renders `permissions.allow` (edits, local git, harness scripts, detected stack check commands; `high-local` adds merge/pull and `gh pr` commands) and an always-on `permissions.ask` list (guardrail files, `gh pr merge`, pushes to `main`/`master`).
- **Task-branch push policy:** with `push_task_branches: allow` the guard approves `git push [-u] origin <task-branch>` (and a bare `git push` on a task branch) and still asks for `main`, tags, `src:dst` refspecs to other branches and compound commands.
- **`.harness/claude-settings.extra.json`:** project-specific Claude Code settings deep-merged into `.claude/settings.json` on every `sync`, so nothing needs hand-merging; generated deny/ask rules and hooks cannot be removed. `doctor` compares against the merged result.
- `doctor` check **`claude_permissions`**: warns about over-broad allow rules (`Bash(*)`, `Bash(git push *)`, interpreter wildcards), `Write(...)` rules, and a missing `bash` on Windows.
- Shell writes to guardrail files or `scripts/harness/**` (redirections, `tee`, `sed -i`, `mv`/`cp`/`rm`, interpreter one-liners) now require Human-in-the-Loop approval; `claude-settings.extra.json` is a protected control file.
- `upgrade-harness` explains how to opt in to permission presets on projects whose `autonomy.json` predates them (no file is modified).

- **Checks that do not depend on the agent remembering:** policy key `stop_hook_verify` (`off|cloud|always`; `bootstrap --stop-verify`, default `cloud`) makes the Claude Code Stop hook run `verify.sh --fast` when files changed and block while it fails (three tries, timeout `stop_hook_verify_timeout_seconds`, then an allowed stop with a warning). Other hosts are unchanged.
- **Protected paths:** `protected_paths` globs (`bootstrap --protect`) need human approval for write tools and shell writes, and render `Edit(/<glob>)` ask rules. `REVIEW.md` and `.github/CODEOWNERS` are always protected.
- **`REVIEW.md`** (`bootstrap --review-failure`): short, project-owned reviewer rules, never overwritten. The reviewer reads it from the default branch plus an implementer-written `Review context`, and reports at most five `P2` findings. `validate-verdict` warns above five and gains `--append-debt [--target DIR]`, which logs `P2` findings once under `## From reviews` in `TECH_DEBT.md`.
- **`verify` project skill:** how to run the app for real and show evidence before review; project-owned (added by `upgrade --update-skills` and `--migrate-to-skills` only when missing). `task-execution` requires it for changes that affect behavior or UI.
- **Opt-in CI and code owners:** `bootstrap --ci github` writes a `harness-verify` workflow that runs `verify.sh --full` on pull requests; `--codeowner @org/team` writes `.github/CODEOWNERS` for the files that decide what passes (an existing file is never modified). The summary lists the GitHub settings only a human can change.
- **Task packages:** tasks in `TASKS.json` can share an optional `package` and then ship on one branch and one PR (code, tests and docs together); `pr` records the PR on every task of the package; `review` joins `pending`, `in_progress` and `done` as a status. The `task-execution` skill gains package rules and a "When the design changes mid-task" procedure (list the flow, wait for corrections, record the decision in `DECISIONS.md` and `SPEC.md`, then redo the code).
- **`next-task`** (`scripts/harness/next-task.sh`, read-only, `--json`, `--owner`): returns the next package to work on, the suggested branch, the branch to stack on when a dependency is still in review, and the HITL flag; reports why when nothing is eligible; fails on a malformed file, unknown dependency or cycle. It is a runtime file (upgrade, `doctor` `runtime_scripts`) and is allowed in the `balanced`/`high-local` Claude permissions.
- **Task loop:** policy key `task_loop` (`on|off`; `bootstrap --task-loop`, default `on` for `balanced` and `high-local`, `off` for `conservative`; absent means `off`). With `on` the agent starts the next package without asking and stops only for HITL gates, design or scope decisions, review escalations or when nothing is eligible.
- **Documentation-only warning:** `verify --full` prints a `WARN:` (exit code unchanged) when a branch differs from `main`/`master` only in documentation; silence with `docs_only_warning: "off"`.
- **Local-first environments:** `bootstrap --environments local-first|cloud` writes `environment_strategy`; `local-first` also adds one sentence to `AGENTS.md` and an ADR to `DECISIONS.md` (paid cloud resources need the owner's approval). Phase 3 asks the question.
- `doctor` check **`instruction_style`**: warns about shouted rules (`IMPORTANT`, `MUST`, `NEVER`, `ALWAYS`, `CRITICAL`, `DO NOT`) outside code. Our own templates no longer shout; `harness-diet.md` explains what to remove and how to classify hard rules.

### Fixed
- Windows: Claude Code hooks were generated as `%CLAUDE_PROJECT_DIR%\...\harness.cmd`, which Git Bash does not expand. Claude hooks now always use the bash form with `"shell": "bash"`.
- **Guard fails closed:** the `.sh`/`.cmd`/`.ps1` launchers now probe for a real Python 3 (the Windows Store `python3` stub exits 49 and previously let every tool call through), honor `HARNESS_PYTHON`, and the guard launchers convert any exit code other than 0/2 (or a missing interpreter) into a block (exit 2). `check-stop.sh` warns and exits 0 without Python so a broken Stop hook cannot trap the agent.
- `git -C <path> push --force`, `git -c k=v reset --hard` and other git global options no longer bypass the deny/ask patterns.
- Conventional Commits and the AI co-authorship ban now also cover `git commit -F <file>`, `-F -`, repeated `-m` and `-m "$(cat <<'EOF' ...)"` heredocs.
- Conventional Commits scopes accept Unicode letters (e.g. `chore(arnés): ...`).
- Bodies of quoted heredocs (`<<'EOF'`) are no longer scanned for secret-file names (false positive on JS `p.key`).

### Changed
- Claude Code guard denials now exit `2` with the reason on stderr (the documented blocking path) instead of printing `permissionDecision: deny` JSON; `ask` still prints JSON.
- `permissions.deny` no longer emits `Write(...)` rules (they never match); `Edit(...)` rules cover all file-editing tools.
- The generated `AGENTS.md` gains a short **Command form** invariant (one command per call, full `git push origin <branch>`, edit tools instead of `sed`) and `AUTONOMY.md` states the push policy truthfully.
- `references/autonomy-profiles.md` lists only what the engine enforces; the Phase 3 interview asks the autonomy level with one line per level plus the task branch prefix.
- Block and ask messages name the matched pattern; dependency installs add a Human-in-the-Loop sentence.
- New ask patterns for commands that discard uncommitted work: `git checkout -- <path>`/`git checkout .`, `git restore` (without `--staged`), `git stash drop|clear`, `git clean -f`.
- Edits to `.harness/autonomy.json`, `.claude/settings.json`, `.claude/settings.local.json` and `scripts/harness/**` through write tools now require Human-in-the-Loop approval.
- Claude adapter: the `PreToolUse` matcher is `Bash|PowerShell|Edit|Write|Read`, and `permissions.deny` uses depth-independent rules (`Read(.env)`, `Read(*.pem)`, `Read(*.key)`, ...).

## [0.3.0] - 2026-12-15

**Less agents, more skills.** The harness now centers on one capable agent that loads project skills on demand, with the read-only Senior Reviewer as its only subagent.

### Changed
- **Breaking default — "fewer agents, more skills":** `bootstrap` now defaults to `--topology solo` (previously `4`). The main CLI session implements each task itself, the read-only `senior-reviewer` is the only generated subagent, and no `orchestrator` role is materialized. Pass `--topology 3|4|6` to keep the legacy multi-role teams.
- Phase 2 of the `harness-grill` interview now asks which **domain skills** the project needs instead of how many roles; `references/topologies.md` documents `solo` first and the role presets as legacy opt-in.

- **Instruction diet:** the one-question-at-a-time HITL rule is now defined once (`AGENTS.md` → *Asking the Human*) and referenced everywhere else instead of being repeated in every skill, role, and `AUTONOMY.md`. The generated `AGENTS.md` is ~35% shorter, and the main `SKILL.md` went from 195 to 51 lines with phase details moved to `references/phase-{1,2,3}-*.md` (loaded on demand).
- Every skill `description` now states when to use it ("Use when…"), since the description is what triggers a skill.

### Added
- **Migration:** `upgrade-harness --migrate-to-skills` (with `--dry-run`) converts an existing 3/4/6-role harness to `solo`: specialist roles become domain skills, role files move to `.harness/roles/legacy/`, `TASKS.json` and the operating-model section of `AGENTS.md` are updated, and stale subagent adapters are removed. Nothing is deleted and existing skills are never overwritten.
- Domain project skills `frontend-ui`, `backend-db`, `ai-integrations`, and `e2e-verify` (converted from the specialist roles), selectable with `bootstrap --skills <none|all|comma-list>` and refreshed by `upgrade-harness --update-skills`.
- **Skill lifecycle:** new core skill `skillify` turns user corrections and repeated review findings into skill updates (with a diff and human approval); `task-execution` and `session-handoff` hand lessons to it.
- **Knowledge skills:** every harness ships `project-knowledge` (index of SPEC/DECISIONS plus durable facts) and `glossary` (P0/P1/P2, done, HITL, domain terms); `design-system` is available via `--skills`. They are project-owned: `upgrade-harness --update-skills` never overwrites them.
- **Vetted borrowed skills:** Phase 2 offers to search community skills for the detected stack, and `references/skill-vetting.md` defines the inspect-before-install checklist. New `skill-lock` command (`add`/`verify`/`list`/`remove`) pins each vetted third-party skill in `.harness/skills.lock.json` (source, ref, date, content hash); `doctor` check **`third_party_skills`** warns when a locked skill changes or disappears.
- **`eval` command:** `eval start --skill <name|all>` creates two git worktrees of `HEAD` (with and without the skill), `eval score` compares deterministic verification, change size, and Senior Review verdicts into `.harness/evals/<id>/report.md`, and `eval clean` removes the worktrees.
- **Harness review tracking:** `bootstrap --model` and the new `mark-reviewed --model` record the model and date in `.harness/harness.json`; `doctor --model <id>` (or `HARNESS_MODEL`) check **`harness_review`** warns on a model change or a review older than 180 days. `references/harness-diet.md` documents the periodic pruning workflow.
- `doctor` check **`instruction_budget`**: warns when always-loaded words (`AGENTS.md` + skill descriptions) exceed `instruction_budget_words` in `.harness/autonomy.json` (default `800`).
- `smoke-test.sh --self-test` covers the `solo` topology (single reviewer subagent, no orchestrator, rendered domain skills).

### Fixed
- Project skills are now discoverable in **Claude Code**: `sync-adapters` mirrors every `.agents/skills/<name>/` (SSOT) into `.claude/skills/<name>/` with a generated-by marker, since Claude Code only reads `.claude/skills/`. User-authored entries and `npx skills add` symlinks are never overwritten; stale mirrors are pruned. Covered by `smoke-test.sh --self-test` and `doctor` drift detection.

## [0.2.1] - 2026-12-03

### Changed
- Enforced an invariant **interactive multiple-choice UX (`grill-me` style)** across `skills/harness-grill/SKILL.md`, `references/autonomy-profiles.md`, and generated project templates (`AGENTS.md.tmpl`, `task-execution/SKILL.md.tmpl`, `senior-review/SKILL.md.tmpl`, `01-orchestrator.md`, `AUTONOMY.md.tmpl`): all interviews, design decisions, review escalations, and HITL gates must ask **one question at a time** with **`(Recommended)` first** and a brief rationale, using `ask_question` in Google Antigravity, `AskUserQuestion` in Claude Code, or a clear numbered list with an open-response option in OpenAI Codex and CLIs without a native selector widget.
- Added `AskUserQuestion` to `01-orchestrator.md` `claude_tools` and extended `smoke-test.sh --self-test` to verify the interactive HITL UX invariant across freshly bootstrapped topologies and `upgrade-harness.sh --update-skills`.

## [0.2.0] - 2026-12-03

### Added
- Native **Windows** support alongside macOS and Linux via a zero-dependency Python 3 core (`scripts/harness/harness.py`) plus native `harness.cmd` (CMD) and `harness.ps1` (PowerShell) wrappers, Windows PowerShell/CMD guardrails (`Remove-Item -Recurse -Force`, `iwr | iex`, `rd /s /q`, `C:\...\.env`), and OS-aware hook generation (`--os auto|unix|windows`).
- `doctor` health diagnostic command (`doctor.sh` / `harness.ps1 doctor`) checking SSOT presence, JSON/TOML validity, Senior Reviewer read-only invariants, adapter drift detection, OS hook compatibility, executable permissions, and `PROGRESS.md` freshness (`--strict` and `--json` flags).
- Optional thin adapters for **Cursor** (`.cursor/rules/*.mdc`) and **Gemini CLI** (`GEMINI.md`, `.gemini/settings.json`, `.gemini/agents/*.md`) generated from the same `.harness/` SSOT via `--adapters all`.
- Multi-OS CI matrix running end-to-end self-tests on `ubuntu-latest`, `macos-latest`, and `windows-latest`.

### Changed
- Refactored Unix `.sh` scripts into thin wrappers delegating to `harness.py` to eliminate duplicated logic across platforms.

## [0.1.0] - 2026-12-03

### Added
- Portable 3-phase `harness-grill` meta-skill (`skills/harness-grill/SKILL.md`) installable via `npx skills add mauricloudz/harness-grill`.
- Interactive one-question-at-a-time workflow covering Phase 1 (`SPEC.md` + atomic `TASKS.json`), Phase 2 (3/4/6 role topologies, optional `DietrichGebert/ponytail`, `P0/P1/P2` review policy, Git workflow, QA pyramid), and Phase 3 (environment audit, explicit `AUTONOMY.md`, SSOT + Thin Adapters materialization).
- Multi-protocol lifecycle hooks (`guard-pretool.sh`, `check-stop.sh`) supporting Google Antigravity, Claude Code, and OpenAI Codex with destructive command blocking, `.env`/secret protection, immutable migration enforcement, remote shell pipe blocking (`curl|sh`, `base64 -d|sh`), and Git commit hygiene checks.
- Cross-CLI adapter generator (`sync-adapters.sh`) regenerating `CLAUDE.md`, `.agents/hooks.json`, `.claude/*`, and `.codex/*` idempotently from `.harness/` SSOT while enforcing a read-only Senior Reviewer invariant.
- Stack-adaptive deterministic sensor (`verify.sh`), Senior Reviewer verdict validator (`validate-verdict.sh`), non-destructive upgrader (`upgrade-harness.sh`), environment auditor (`audit-env.sh`), and end-to-end test suite (`smoke-test.sh --self-test`).
- Community documentation (`README.md`, `README.es.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, MIT `LICENSE`), GitHub issue/PR templates, least-privilege CI workflow, branding assets (`logo.svg`, `logo-paint.png`, `og-image.png`), and SEO-ready GitHub Pages site (`docs/`).
