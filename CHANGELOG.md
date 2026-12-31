# Changelog

All notable changes to **Harness Grill** are documented in this file.

## [Unreleased]

### Changed
- **Upgrade instructions:** both READMEs and `SKILL.md` say to update the installed skill before running `upgrade`, which installs the scripts of the copy that runs it, and `SKILL.md` covers `--update-skills`.
- **`SECURITY.md`:** covers the Python engine and the Windows launchers, and states that the `Stop` hook does not fail closed.

## [0.5.1] - 2026-12-29

### Fixed
- **`HARNESS_PYTHON` with arguments:** values such as `py -3` work in the `.sh`, `.cmd` and `.ps1` launchers; before, the whole value was run as one command name and the guard blocked every tool call. A path with spaces, quoted or not, also works (a path with spaces plus arguments is not supported).
- **Unusable `HARNESS_PYTHON`:** the `.sh` launchers name the bad value, never pick another interpreter, and `check-stop.sh` warns and exits 0 instead of failing. A blank or quoted value no longer aborts `harness.cmd`, and an unexpected error in `harness.ps1` or `guard-pretool.sh` now blocks.
- **Interpreter discovery:** the `.sh` launchers also try `py -3`, and on Windows shells try `python3` last, where it can be the Microsoft Store stub.
- **Batch shims on Windows:** a `.bat` interpreter shim (as `pyenv-win` installs) no longer ends `harness.cmd` during discovery, before the guard runs.
- **`smoke-test` on stricter projects:** a project that denies what the defaults only ask about (pushing to `main`, `npm install`, `git restore` and similar) now passes; a policy that allows it still fails.

## [0.5.0] - 2026-12-29

### Added
- **`eval --runs N`** (1 to 10): interleaved arms, median and range per signal, a per-run table, and optional `verdict-<arm>-<run>.json` and `session-<arm>-<run>.json` files (minutes, turns, cost).
- **Current model detection:** the Stop hook notes the model the CLI reports; `doctor` `harness_review` and `mark-reviewed` use it. `reviewed_with_model` may list several ids separated by commas.
- **`## Project lessons`:** the section of a harness skill that `upgrade --update-skills` keeps; the `skillify` skill writes there.
- **Lesson check** in `references/harness-diet.md`: a scenario to see that a correction lasts. After running it in real sessions, `skillify` asks for approval of the exact text (repeating a correction is not a yes).
- **Context economy:** `solo` projects may use a temporary read-only search helper, and change approach after two failed attempts.
- **No technical debt:** every finding (`P0`, `P1`, `P2`) is fixed in the change that finds it. A finding may carry `external` (`kind` `person|provider|device|date`, `owner`, `close_when`), only for a `P2` that depends on something outside the work.
- `brief` counts open items in `.harness/TECH_DEBT.md`, split into those to fix and those waiting on something external (`debt` in `--json`).
- `upgrade` lists the project's own lines that still treat `P2` as debt; it does not edit them.
- **Reviews bound to a commit:** the verdict takes an optional `commit`, and `validate-verdict --commit <sha>` checks it against the commit sent to review. A mismatched or unknown commit is invalid.
- **`not_checked`** check value for passes a reviewer did not finish; an `APPROVE` cannot carry it.
- **Deploy approval in the guard:** deploy scripts and targets, provider CLI deploy commands (`wrangler`, `vercel`, `firebase`, `gcloud`, `terraform` and others) and `gh workflow run` of a deploy workflow ask first; Claude also gets ask rules for `package.json` deploy scripts. `kubectl` and `helm` are not covered. Always on, so existing projects get it after `upgrade`.
- **Optional `deploy-verify` skill** (`bootstrap --skills deploy-verify` or `all`): targets, checks before and after a deploy, and a version retention policy (`keep_last_n` or `keep_latest_only`). Project-owned, never refreshed by `upgrade`; the `task-execution` skill follows it after a merge that deploys.
- **UI checklist in `verify`** (`## For UI changes`): captures on desktop `1280×800` and a touch phone `390×844`, layout, touch, empty-storage and real-data checks. `upgrade --update-skills` prints a hint when an existing `verify` skill lacks the section.
- **Judgment rule in `AGENTS.md`:** challenge weak ideas with evidence, fit proposals to the team size and budget, and say what is mocked. Phase 1 asks for team size, budget and jurisdiction, and `SPEC.md` records them.
- **GitHub plan note:** `bootstrap --ci github` and Phase 3 say that branch protection, rulesets and code owners need a public repository on GitHub Free, or a paid plan for private ones.
- **`brief`** (`scripts/harness/brief.sh`, read-only, `--target`, `--json`): one screen to start a session with branch, last commit, dirty paths, policy, the next task package and the top of `PROGRESS.md`. It is a runtime file and is allowed in the `balanced`/`high-local` Claude permissions.
- **Lazy file map `.harness/INDEX.md`:** written by `bootstrap` with the harness paths and one line per top-level directory; project-owned, never overwritten. `upgrade` prints a hint when it is missing.
- **Size limits:** policy keys `progress_max_lines` (default 45) and `index_max_lines` (default 120) with `doctor` check **`context_size`** (warning only; `0` disables).
- **Scratch directory:** `.harness/scratch/` is git-ignored for throwaway QA scripts, screenshots and media.
- **`untracked_caches`:** `doctor` and `verify --full` warn when `.cloudflare`, `.wrangler`, `.vercel`, `.netlify`, `playwright-report` or `test-results` is untracked and not ignored.
- **Deliverable checks in the guard:** AI attribution is now also denied in `git tag`/`git merge` messages and in `gh pr`, `gh issue`, `gh release` and `gh api` text, including body and notes files; a `gh` body file the guard cannot read is denied. New `git_policy.forbidden_deliverable_terms`. Attribution includes `Claude-Session:` trailers and session links. The guard reads inline shell code (`bash -lc`, `eval`, `npx -c` and similar) and argument-list commands, not script files or git aliases, and not GitHub MCP tools or a person in a terminal.
- **`never_stage_paths`** (`bootstrap --never-stage`): the guard denies `git add`/`git commit`/`git update-index --add` that would version a match, also in linked worktrees, and `doctor` check **`never_stage`** warns about matches already tracked.
- **Commit and PR format:** `git_policy.commit_format` (`bootstrap --commit-format standard|short`) and `git_policy.deliverable_language` (`--deliverable-language`, followed by the `task-execution` skill, not enforced).
- **`skill-lock scan`** (`--name` or `--path`, `--json`): a static read of a skill before installing it. `skill-lock add` prints the same report and locks as before.
- The guard asks before the `skills` installer (`npx skills add` and equivalents) on every project, including existing ones after `upgrade`; `sync` adds matching Claude ask rules.

### Changed
- **`.claude/skills/` are relative links** to `.agents/skills/` (copies on Windows or with `skills_mirror: copy`). Existing copies become links on the next `sync`.
- **`results.json` has a new shape:** `{"runs": N, "with": {"runs": [...]}, "without": {"runs": [...]}}`. A run that changed no file now gives no conclusion.
- `upgrade --update-skills` keeps a skill edited in the project and puts the new version in `.harness/scratch/skill-updates/`; a skill with no record is refreshed and, when it differs, the old file is saved there.
- **Behaviour change:** after `upgrade`, an `APPROVE` with `P2` findings that lack `external` is rejected. `CHANGES_REQUESTED` with only `P2` findings is valid, `--append-debt` records only external items, and the warning above five `P2` findings is gone.
- The reviewer role, `REVIEW.md`, the project skills, `AGENTS.md` and `TECH_DEBT.md` templates state the rule. The role and `REVIEW.md` of an existing project are its own and are not rewritten.
- `upgrade` also refreshes a verdict schema that lacks only `external`.
- The `senior-review` skill has a request template, one reviewer per cycle, a time limit (15 minutes, 10 for a re-review), a read-only scope and what to do when the code changes or the deadline passes. Existing projects get it with `upgrade --update-skills`.
- `upgrade` refreshes `review-verdict.schema.json` when it is still the original shipped file; a customized one is kept, with a hint when it lacks `commit`. The project-owned reviewer role is not touched.
- `e2e-verify` checks both screen sizes, opens every capture and asks for browser tests with a touch project, an overflow assertion and an empty-storage load. `frontend-ui` adds rules for draggable elements and for example data on public pages.
- `AGENTS.md` and several skill descriptions are reworded to stay within the always-loaded word budget.
- `upgrade` does not edit an existing project's `AGENTS.md`, `SPEC.md` or `verify` skill, so existing projects do not get the judgment rule, the team and budget line or the UI checklist on their own.
- Sessions now start with `brief.sh` in `AGENTS.md`, the `task-execution` and `session-handoff` skills, the orchestrator role and the Cursor adapter, instead of reading git status, `PROGRESS.md` and `next-task` one by one.
- `AGENTS.md` is shorter (tighter intro, Session Start, question rule and Map) and gains the scratch-files invariant.
- `session-handoff` keeps `PROGRESS.md` within `progress_max_lines` and moves older history to `.harness/PROGRESS_ARCHIVE.md`.
- The `AGENTS.md` commit rule covers pull requests, and `task-execution` says how to write them and where to record later checks.
- Several commits in one command line are each checked.

### Fixed
- A lesson saved in `project-knowledge` was often not read by the next session. New projects get this line in the operating model of `AGENTS.md`; add it by hand to an existing one: "Before any edit, even a small one, read `.agents/skills/project-knowledge/SKILL.md` and the skills that match the files you touch".
- `AGENTS.md` suggested absolute paths, which do not match the permission rules generated for the harness scripts.
- `upgrade --update-skills` erased, without a word, lessons saved in the skills that come with the harness.
- The reviewer could not ask for changes when it only had `P2` findings.
- An `APPROVE` could be used to merge code changed after the review: `validate-verdict` now exits 4 (`STALE VERDICT`) when files changed since the reviewed commit. Untracked files only print a warning.
- Running `bootstrap` again without `--force` no longer overwrites `.harness/roles/*.md` or the review verdict schema, and it names the selected skills that a kept `AGENTS.md` does not list.
- AI attribution check: `Generated with [Claude Code](...)` and `--trailer "Co-authored-by=..."` are now caught; a human co-author is no longer rejected because "bot" appears later in the message; "generated by airflow" no longer matches.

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
