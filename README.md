<div align="center">
  <img src="./assets/logo-paint.png" alt="Harness Grill minimalist meme logo showing a confident collar with a four-point AI star tag and leash grilling over charcoal" width="230" />

  <h1>Harness Grill</h1>

  <p><strong>Medium-rare specs. Well-done deterministic guardrails.</strong></p>
  <p>Put your raw idea on the grill and forge a tool-agnostic agentic harness ready for T-001.</p>

  <p>
    <a href="https://github.com/mauricloudz/harness-grill/actions/workflows/ci.yml"><img src="https://github.com/mauricloudz/harness-grill/actions/workflows/ci.yml/badge.svg" alt="CI status" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License" /></a>
    <a href="https://mauricloudz.github.io/harness-grill/"><img src="https://img.shields.io/badge/docs-GitHub%20Pages-orange.svg" alt="Documentation" /></a>
  </p>

  <p>
    English | <a href="./README.es.md">Español</a> | <a href="https://mauricloudz.github.io/harness-grill/">Website</a>
  </p>
</div>

---

**Harness Grill** is a portable, open-source meta-skill (`skills/harness-grill/SKILL.md` + templates + deterministic scripts) that turns any software idea—or existing repository—into a disciplined, cross-CLI **Agentic Harness** that works identically across **Google Antigravity**, **Claude Code**, and **OpenAI Codex**.

> `Reliable Agent = Model + Pre-Action Guides + Deterministic Post-Action Sensors + File-Based Memory (SSOT)`

Stop switching between AI coding tools and losing context, rules, or safety rails. Everything lives once in `AGENTS.md`, `.harness/`, and `.agents/skills/`, and thin adapters are generated automatically for every CLI.

**One agent, many skills, one independent reviewer.** Instead of a team of specialist agents to manage, the harness gives a single capable agent the project's expertise as skills it loads on demand, and keeps one read-only Senior Reviewer for an unbiased second look.

---

## Quick Install

Install globally or inside any project using the Agent Skills CLI:

```bash
npx skills add mauricloudz/harness-grill
```

Install globally across all detected agents:

```bash
npx skills add mauricloudz/harness-grill -g --agent '*'
```

Or copy `skills/harness-grill/` directly into `.agents/skills/harness-grill/` (Antigravity / Codex / open standard) or `.claude/skills/harness-grill/` (Claude Code).

Then open your project in **Antigravity**, **Claude Code**, or **Codex** and run:

> *"Use the `harness-grill` skill to grill my project idea and set up our agentic harness."*

The skill automatically conducts the interview in **your language** (English, Spanish, etc.), asking **one focused question at a time** with multiple-choice options and **`(Recommended)` first**—using native interactive selectors (`ask_question` in Antigravity, `AskUserQuestion` in Claude Code, or a clear numbered list with an open option in Codex/other CLIs) both during setup and at runtime HITL gates.

### Updating

`upgrade` installs the scripts of the copy that runs it, so an old copy brings old scripts back. Update the skill first:

```bash
npx skills update harness-grill
```

Then ask your agent to *"use the `harness-grill` skill to upgrade this project's harness"*, or run `upgrade-harness.sh` yourself (see [Standalone CLI Usage](#standalone-cli-usage-macos-linux--windows)). A copy you made by hand has to be replaced by hand.

---

## How the 3-Phase Grill Works

```mermaid
flowchart LR
    P1["Phase 1: Idea Grill<br/>1 question at a time<br/>→ SPEC.md + TASKS.json"] --> G1{"Approval"}
    G1 --> P2["Phase 2: Harness Grill<br/>Domain skills + Ponytail<br/>P0/P1/P2 + Git + QA"]
    P2 --> P3["Phase 3: Audit & Autonomy<br/>Env check → AUTONOMY.md<br/>SSOT + Thin Adapters"]
    P3 --> V["smoke-test.sh + verify.sh<br/>Ready for T-001"]
```

### Phase 1 — Idea & Planning Grill (`grill-me`)
- Interviews you one question at a time on core problem, MVP vs later phases, architecture/stack, hard constraints (security, privacy), team size, budget and jurisdiction, critical flows, and risks. It challenges weak assumptions instead of agreeing.
- Produces `.harness/SPEC.md` and an atomic backlog in `.harness/TASKS.json` (`T-001`, `T-002`, ...) with dependencies, scope paths, and objective acceptance criteria, and fills the project's knowledge skills (`project-knowledge`, `glossary`, optional `design-system`).

### Phase 2 — Agnostic Harness Grill
- Picks the project's **domain skills** for the default `solo` operating model — **one agent, many skills, one independent reviewer**:
  - The main CLI session plans, implements, verifies, and merges each task itself.
  - Expertise lives in skills loaded on demand: `frontend-ui`, `backend-db`, `ai-integrations`, `e2e-verify`, plus `deploy-verify` for projects that deploy to a cloud provider and any project-specific skill.
  - `senior-reviewer` is the only subagent role, kept for isolation rather than expertise. For a broad search the main session may also use a temporary read-only search helper.
  - Legacy `3`/`4`/`6` role teams remain available on request (`--topology 3|4|6`).
- **Hard invariant:** `senior-reviewer` always runs in a **fresh context**, **strictly read-only**, on the **highest reasoning model tier**, outputting a JSON verdict validated against `review-verdict.schema.json`. Each review is bound to one commit and has a scope and a time limit.
- Optional integration of [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) anti-bloat ladder for implementation plus a `ponytail-review` pass for the Senior Reviewer, and a vetted search for community skills that fit your stack (inspected before install, then pinned with `skill-lock`).
- Configures `P0/P1/P2` review policy (configurable cycle cap before human escalation), Git branching/worktree conventions, and your QA verification pyramid.

### Phase 3 — Environment Audit, Autonomy Declaration & Materialization
- Audits the local environment (`git`, runtimes, `jq`, `gh`, installed agent CLIs, detected stack).
- Presents an explicit **Autonomy & Guardrails Contract** (`conservative`, `balanced`, or `high-local`) and writes your approved rules into `.harness/AUTONOMY.md` + `.harness/autonomy.json`.
- Asks whether the agent should start the next task package by itself (`--task-loop`) and whether to develop local-first (`--environments`).
- Asks which paths decide what passes (`--protect`), the worst thing a bug can cause (`--review-failure`), and whether to add the GitHub workflow and code owners (`--ci github`, `--codeowner`).
- Asks which folders must never be versioned (`--never-stage`), the commit format (`--commit-format standard|short`) and the language of commits and pull requests (`--deliverable-language`).
- Materializes the SSOT + Thin Adapters structure and runs deterministic smoke tests before handing off directly to **`T-001`**.

---

## SSOT + Thin Adapters Architecture

| Layer | Files | Purpose |
| :--- | :--- | :--- |
| **SSOT (Edit Here)** | `AGENTS.md`, `.harness/{SPEC,PROGRESS,DECISIONS,TECH_DEBT,AUTONOMY,INDEX}.md`, `.harness/{TASKS,autonomy,harness}.json`, `.harness/skills.lock.json`, `.harness/roles/06-senior-reviewer.md`, `REVIEW.md` | Single source of truth for specs, backlog, handoffs, permissions, pinned third-party skills, and the reviewer definition. `REVIEW.md` holds project-owned reviewer rules and is never overwritten |
| **Shared Skills** | `.agents/skills/<name>/SKILL.md` | Lifecycle (`task-execution`, `senior-review`, `session-handoff`, `skillify`, `verify`), knowledge (`project-knowledge`, `glossary`, optional `design-system` and `deploy-verify`), and optional domain skills (+ optional `ponytail`). `verify` says how to run the app for real and show evidence before review, with a UI checklist for desktop and touch phones; `deploy-verify` covers checking a deploy on the live site. Both are project-owned |
| **Google Antigravity** | `.agents/hooks.json` | Native `PreToolUse` & `Stop` hooks (camelCase JSON protocol) |
| **Claude Code** | `CLAUDE.md`, `.claude/settings.json`, `.claude/agents/*.md`, `.claude/skills/` (links or copies of `.agents/skills/`) | `@AGENTS.md` pointer, `permissions` (secret denylist, ask rules, and an allow list that follows the autonomy profile), hooks, and subagents (`senior-reviewer` on `opus`, `disallowedTools: Edit, Write`). Project-specific settings go in `.harness/claude-settings.extra.json`, merged on every sync. `.claude/skills/` holds relative links on macOS and Linux and copies on Windows; teams that mix systems set `"skills_mirror": "copy"` in `.harness/autonomy.json` |
| **OpenAI Codex** | `.codex/config.toml`, `.codex/hooks.json`, `.codex/agents/*.toml` | Sandbox config, hooks, and TOML subagents (`senior-reviewer` on `sandbox_mode = "read-only"`) |
| **Cursor *(optional)*** | `.cursor/rules/00-harness.mdc`, `.cursor/rules/role-*.mdc` | Always-on SSOT pointer + glob-scoped role rules (`--adapters all`) |
| **Gemini CLI *(optional)*** | `GEMINI.md`, `.gemini/settings.json`, `.gemini/agents/*.md` | `@AGENTS.md` pointer, hooks, and `read_only: true` reviewer (`--adapters all`) |
| **CI & code owners *(optional)*** | `.github/workflows/harness-verify.yml`, `.github/CODEOWNERS` | `--ci github` runs `verify.sh --full` on every pull request; `--codeowner @org/team` owns the files that decide what passes. Existing files are never modified |
| **Cross-Platform Engine** | `scripts/harness/{harness.py,harness.cmd,harness.ps1,*.sh}` | Zero-dependency Python 3 core + Unix `.sh` & Windows `.cmd`/`.ps1` wrappers (`guard`, `stop`, `verify`, `sync`, `validate-verdict`, `brief`, `next-task`, `doctor`, `skill-lock`, `eval`, `mark-reviewed`, `upgrade`, `smoke-test`) |

---

## Keeping the Harness Healthy

The generated project ships commands to keep instructions lean and skills trustworthy over time:

| Command (`scripts/harness/`) | What it does |
| :--- | :--- |
| `doctor.sh [--strict] [--model <id>]` | Health report (`--strict` also fails on warnings): SSOT files, adapter drift, reviewer read-only invariant, plus `instruction_budget` (always-loaded words vs. the limit in `.harness/autonomy.json`, default 800), `third_party_skills` (locked skills still match what was vetted), `harness_review` (model changed, detected from the Stop hook in Claude Code and Codex, or last review older than 180 days), `claude_permissions` (over-broad allow rules such as `Bash(*)` or `Bash(git push *)`, and any `Write(...)` rule), `instruction_style` (shouted rules like `IMPORTANT` or `MUST` outside code), `runtime_scripts` (a runtime wrapper such as `next-task.sh` is missing; run `upgrade`), `context_size` (see `brief.sh`) and `untracked_caches` (CLI caches and test output not yet in `.gitignore`) |
| `brief.sh [--target <dir>] [--json]` | Read-only. One screen to start a session: branch, last commit, dirty paths, policy, the next task package, a count of open debt and the top of `PROGRESS.md`. The file map `.harness/INDEX.md` is read only when needed, and `doctor` check `context_size` warns when `PROGRESS.md` or `INDEX.md` outgrows `progress_max_lines` (45) or `index_max_lines` (120) |
| `next-task.sh [--json] [--owner <role>]` | Read-only. Returns the next task package to work on: its tasks, the suggested `branch`, `stack_on` (the branch to build on when a dependency is still in `review`), and whether a task needs human approval (HITL). `--owner` limits it to one `owner_role`. If nothing is eligible it says why; it fails on a malformed `TASKS.json`, an unknown dependency or a cycle |
| `validate-verdict.sh [--append-debt] [--commit <sha>]` | Validates the reviewer's JSON verdict; an `APPROVE` with a `P2` still to fix is rejected. With `--commit` (or `commit` in the verdict), an `APPROVE` exits 4 when code changed after that commit. With `--append-debt`, a valid `APPROVE` records its items waiting on something external once under `## From reviews` in `.harness/TECH_DEBT.md` |
| `skill-lock.sh scan\|add\|verify\|list\|remove` | `scan --path <dir>` (before installing) or `--name <skill>` lists executable files and lines worth reading, without running anything; it is not a verdict. `add` prints the same report and pins the skill in `.harness/skills.lock.json` (source, ref, date, content hash); `verify` detects later changes |
| `eval.sh start\|score\|clean` | A/B test: creates git worktrees with and without a skill, then compares verification, change size and review verdicts into `.harness/evals/<id>/report.md`. `start --runs N` (1 to 10) makes several runs per side, reported as median and range. Time, turns and cost are added when you save Claude Code's JSON output. You run the same prompt in every folder |
| `mark-reviewed.sh [--model <id>]` | Records the model and date of the last harness review in `.harness/harness.json`. `--model` accepts several ids separated by commas; without it, the model detected from the Stop hook is used |
| `sync-adapters.sh` | Regenerates every CLI adapter from the SSOT, including `.claude/skills/`. With links, Claude Code sees an edit to a skill at once; run it for new skills and for the other adapters |

Skills grow with the project: the `skillify` skill turns your corrections and repeated review findings into skill updates, with a diff and your approval. `upgrade --update-skills` keeps the lessons under `## Project lessons` and does not overwrite a skill that the project edited: it leaves the new version in `.harness/scratch/skill-updates/`. In a project created before v0.5.0 the first run cannot tell your edits apart, so it refreshes the skill and saves the previous file there. The meta-skill's manuals cover the rest: [skill-vetting.md](./skills/harness-grill/references/skill-vetting.md) (inspect third-party skills before installing) and [harness-diet.md](./skills/harness-grill/references/harness-diet.md) (prune instructions newer models no longer need).

---

## Guardrails, Autonomy & Verification

> Updated in v0.5.1.

**The guard fails closed.** The `.sh`/`.cmd`/`.ps1` launchers probe for a real Python 3 (the Windows Store `python3` stub is skipped). Set `HARNESS_PYTHON` to pick one: a path, or a command with arguments such as `py -3`; an unusable value blocks instead of picking another one. If none is found, or the guard exits with anything other than 0 or 2, the tool call is blocked. `check-stop.sh` warns and exits 0 without Python, so a broken Stop hook cannot trap the agent. The guard also sees through `git -C <path>` and `git -c k=v`, and checks commit messages passed with `-F <file>`, `-F -`, repeated `-m` or a heredoc. It asks before edits to the harness guardrail files (`.harness/autonomy.json`, `.harness/claude-settings.extra.json`, `.claude/settings*.json`, `scripts/harness/**`, `REVIEW.md`, `.github/CODEOWNERS`), by edit tools or shell writes, and before commands that discard uncommitted work: `git checkout -- <path>` / `git checkout .`, `git restore`, `git stash drop|clear`, `git clean -f`.

**It also checks what gets published.** With `allow_ai_coauthorship: false`, AI co-author trailers and "generated with" lines are denied in commit, tag and merge messages and in `gh` pull request, issue, release and API text, including body and notes files. `git_policy.forbidden_deliverable_terms` lists words that must not appear in that text, `git_policy.commit_format: "short"` allows one-line commit messages only, and `never_stage_paths` stops `git add` and `git commit` from versioning private folders. Installing a skill with the `skills` installer always asks first. The limit: the guard sees shell commands made through the agent, not text sent by GitHub MCP tools or by a person in a terminal.

**Autonomy profiles change what Claude Code asks.** `bootstrap --autonomy <profile>` writes `permission_preset` to `.harness/autonomy.json`, and `sync` renders it into `.claude/settings.json`:

| Profile | Allowed without a prompt (Claude Code) | Pushes to task branches |
| :--- | :--- | :--- |
| `conservative` | Nothing extra | Ask |
| `balanced` | Edits in the project, read-only git, `git add/commit/switch/checkout -b/restore --staged/mv`, harness scripts, and the detected stack's check commands (tests, lint, typecheck, build) | Allowed |
| `high-local` | `balanced` plus `<pm> run *`, `git merge`, `git pull --ff-only`, `git stash push/list`, and `gh pr create/edit/ready/view/status/checks/diff` | Allowed |

Every profile asks for pushes to `main`/`master`, tags and other branches, `gh pr merge`, deploy commands, dependency installs and the guardrail files, and denies reads and edits of `.env*`, `*.pem` and `*.key`. Task branches are those starting with `feat/`, `fix/`, `chore/` or `docs/` (`push_task_branches`); `--branch-prefix tarea/` adds more. The allow lists exist only for Claude Code; the other CLIs get the guard and the push policy. Put project-specific Claude settings in `.harness/claude-settings.extra.json`: it is deep-merged into `.claude/settings.json` on every `sync`, and generated deny/ask rules and hooks cannot be removed. Projects bootstrapped before these keys keep `permission_preset: none` after `upgrade`, which prints how to opt in. Details: [autonomy-profiles.md](./skills/harness-grill/references/autonomy-profiles.md).

**Verification does not depend on the agent remembering.**
- **Stop hook (Claude Code):** runs `verify.sh --fast` when files changed and blocks while it fails, up to three tries, then allows the stop with a warning. `--stop-verify off|cloud|always` (default `cloud`: cloud sessions only). Other CLIs are unaffected.
- **Protected paths:** `--protect 'tests/acceptance/**'` (repeatable) makes edits to files that decide what passes need human approval.
- **`REVIEW.md`:** short reviewer rules you own (`--review-failure` sets what failure means here). The reviewer reads it from `main`, so a branch cannot change its own review rules, plus a `Review context` block the implementer writes.
- **No technical debt:** every finding (`P0`, `P1`, `P2`) is fixed in the change that finds it. The one exception is a `P2` that depends on another person, a provider, a physical device or a date; it names an owner and what closes it.
- **`verify` skill:** how to run the app and show evidence; `task-execution` requires it for changes that affect behavior or UI. Its UI checklist covers desktop and touch-phone captures.
- **Opt-in CI:** `--ci github` and `--codeowner @org/team` (see the table above). The bootstrap summary lists the steps only a human can do in GitHub: protect the default branch, require the `harness-verify` job, require code-owner review, and include administrators. Branch protection, rulesets and code owners work in public repositories on GitHub Free; private ones need GitHub Pro, Team or Enterprise, and without protection `harness-verify` reports on each PR but does not block the merge.

**Workflow: packages, next task and loop.**
- **Task packages:** tasks in `.harness/TASKS.json` that share a `package` ship together on one branch and one PR, with code, tests and docs in the same PR; a task without `package` is its own package. `pr` records the PR on every task of the package. Statuses: `pending`, `in_progress`, `review` (PR open, not merged), `done`, `blocked`.
- **`brief.sh` and the lazy index:** sessions start with `brief.sh` and find code through `.harness/INDEX.md`, one line per path, instead of loading a tour of the tree. Size limits keep `PROGRESS.md` and the index short, with older history in `.harness/PROGRESS_ARCHIVE.md`.
- **`next-task.sh`:** the agent runs it instead of asking what is next (see the table above). A dependency in `review` counts as satisfied and the new branch stacks on it.
- **Task loop:** `task_loop` in `.harness/autonomy.json` (`bootstrap --task-loop on|off`). `on` starts the next package without asking and stops only for HITL gates, design or scope decisions, review escalations or when nothing is eligible; `off` reports it and waits. The default is `on` for `balanced` and `high-local`, `off` for `conservative`. A missing key means `off`, so existing projects stay off until you add it.
- **Documentation-only branches:** `verify.sh --full` prints a `WARN:` (exit code unchanged) when a branch differs from `main`/`master` only in documentation. Silence it with `docs_only_warning: "off"`.
- **When the design changes mid-task:** the agent lists the flow and waits for your corrections, records the decision in `DECISIONS.md` and `SPEC.md`, and only then redoes the code.
- **Environments:** `--environments local-first` adds a line to `AGENTS.md` and an ADR (paid cloud resources need the owner's approval); `cloud` only records the choice as `environment_strategy`.

See [review-protocol.md](./skills/harness-grill/references/review-protocol.md) and [phase-3-materialize.md](./skills/harness-grill/references/phase-3-materialize.md).

---

## Standalone CLI Usage (macOS, Linux & Windows)

All commands run natively on **macOS**, **Linux**, and **Windows (PowerShell / CMD / Git Bash / WSL)** using Python 3 stdlib only:

```bash
# macOS / Linux / Git Bash / WSL
bash skills/harness-grill/scripts/audit-env.sh /path/to/your-project
bash skills/harness-grill/scripts/bootstrap-harness.sh \
  --target /path/to/your-project --project my-app --topology solo --skills all \
  --autonomy balanced --max-cycles 3 --ponytail true --adapters all \
  --stop-verify cloud --protect 'tests/acceptance/**' \
  --review-failure "Wrong totals charged to a customer" \
  --ci github --codeowner @acme/platform \
  --task-loop on --environments local-first \
  --never-stage 'private/**' --commit-format short --deliverable-language English

cd /path/to/your-project
bash scripts/harness/doctor.sh
bash scripts/harness/smoke-test.sh
bash scripts/harness/verify.sh --fast

# Inspect a third-party skill before installing it, pin it, and A/B a skill on a real task
bash scripts/harness/skill-lock.sh scan --path /path/to/downloaded/skill --source <owner>/<repo>
bash scripts/harness/skill-lock.sh add --name <skill> --source <owner>/<repo> --ref <commit-or-tag>
bash scripts/harness/eval.sh start --skill <skill> --task T-001

# Non-destructive upgrade later (preserves SPEC.md, TASKS.json, AUTONOMY.md; add --update-skills to refresh .agents/skills/)
bash skills/harness-grill/scripts/upgrade-harness.sh --target /path/to/your-project --dry-run

# Convert an existing 3/4/6-role harness to the one-agent model (roles become skills; nothing is deleted)
bash skills/harness-grill/scripts/upgrade-harness.sh --target /path/to/your-project --migrate-to-skills --dry-run
```

```powershell
# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 audit C:\path\to\your-project
.\skills\harness-grill\scripts\harness.ps1 bootstrap --target C:\path\to\your-project --project my-app --topology solo --skills all --autonomy balanced --adapters all

cd C:\path\to\your-project
.\scripts\harness\harness.ps1 doctor
.\scripts\harness\harness.ps1 smoke-test
.\scripts\harness\harness.ps1 verify --fast
.\scripts\harness\harness.ps1 skill-lock verify
.\scripts\harness\harness.ps1 eval start --skill <skill> --task T-001
```

---

## Self-Testing This Repository

```bash
# macOS / Linux
bash skills/harness-grill/scripts/smoke-test.sh --self-test

# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 smoke-test --self-test
```

This bootstraps temporary sandboxes for the `solo` model and the legacy `3`, `4`, and `6` role topologies (including optional **Cursor** and **Gemini CLI** adapters) and verifies `sync` idempotency, JSON/TOML validity, Senior Reviewer read-only enforcement, Antigravity/Claude/Codex/Gemini `PreToolUse` & `Stop` protocols (Unix + PowerShell guardrails), `validate-verdict`, `doctor` drift detection, guard fail-closed behavior, autonomy permission presets, non-destructive `upgrade`, immutable migration guards, and multi-tenant RLS checks.

---

## Contributing & License

Contributions are welcome! Read [CONTRIBUTING.md](./CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md) before opening a PR.

Released under the [MIT License](./LICENSE).
