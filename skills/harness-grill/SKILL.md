---
name: harness-grill
description: >-
  Interactive 3-phase meta-skill that grills any software idea into a sharp SPEC.md and atomic
  TASKS.json, designs a tool-agnostic multi-agent harness (Google Antigravity, Claude Code, and
  OpenAI Codex) with a mandatory read-only Senior Reviewer, negotiates explicit autonomy and
  permissions (AUTONOMY.md + PreToolUse/Stop hooks), and materializes a verified SSOT + Thin
  Adapters workspace ready for T-001. Use when starting a new project, bootstrapping an agentic
  workflow, migrating a repository to a cross-CLI harness, or when the user asks to grill an idea
  and prepare an agentic development environment.
---

# Harness Grill

Turn a raw software idea (or existing repository) into a verified, tool-agnostic **Agentic Harness** that runs identically across **Google Antigravity**, **Claude Code**, and **OpenAI Codex**.

> **Core formula:** `Reliable Agent = Model + Pre-Action Guides + Deterministic Post-Action Sensors + File-Based Memory (SSOT)`.

---

## Global Operating Rules

1. **Match the user's language:** Conduct every interview question, summary, and generated project document (`SPEC.md`, `AUTONOMY.md`, `PROGRESS.md`, etc.) in the language the user writes in, unless they explicitly request another language.
2. **Interactive one-question-at-a-time UX (`grill-me` invariant):**
   - Applies to **every** interview question, design decision, approval gate (`Approval Gate 1`, `Approval Gate 2`), and HITL confirmation—never dump a wall of questions or ask confirmation/decision prompts in plain unguided prose.
   - Ask **one focused question at a time** with **2–4 concrete multiple-choice options**, always placing the **`(Recommended)`** option **first** with a brief rationale.
   - Always use the active CLI's native interactive selector when available:
     - **Google Antigravity:** Call `ask_question` (one question per call, unnumbered options, first option prefixed with `(Recommended)` and brief rationale; omit an "Other" option since the UI adds one).
     - **Claude Code:** Call `AskUserQuestion` (one question at a time, `(Recommended)` option first with brief rationale).
     - **OpenAI Codex / other CLIs without a native selector widget:** Present a clear numbered list with the `(Recommended)` option at `#1`, brief rationale, and an explicit open/free-text response option.
   - Adapt each subsequent question based on previous answers; skip questions already answered by the user or detectable from the repository.
   - If the user works inside an existing codebase, inspect existing files (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `README.md`, `git log`) *before* asking redundant questions.
3. **SSOT + Thin Adapters:** Never duplicate role instructions or policies across `.agents/`, `.claude/`, and `.codex/`. Edit only `.harness/` and regenerate adapters via `scripts/harness/sync-adapters.sh`.
4. **Non-negotiable safety invariant:** Every generated harness includes a **Senior Reviewer** running in a **fresh context**, **read-only permissions**, and the **highest-reasoning model tier** available on each CLI.
5. **Respect Git & authorship hygiene:** Ask about Git workflow and commit conventions in Phase 2. Honor Conventional Commits and never inject agent co-authorship trailers if the user disables them (default: disabled).

---

## Reference Manuals (Read On Demand)

Load these files from this skill directory only when needed for the active phase:

- [references/topologies.md](./references/topologies.md) — Role topologies (3, 4, 6, or custom) and model mapping across Antigravity, Claude Code, and Codex.
- [references/autonomy-profiles.md](./references/autonomy-profiles.md) — Autonomy tiers, HITL gates, and command/secret denylist rules.
- [references/review-protocol.md](./references/review-protocol.md) — `P0/P1/P2` review verdicts, cycle escalation, and optional `DietrichGebert/ponytail` integration.
- [references/tool-adapters.md](./references/tool-adapters.md) — Exact adapter formats for Antigravity (`.agents/`), Claude Code (`.claude/`), and Codex (`.codex/`).

---

## Phase 1 — Idea & Planning Grill (`SPEC.md` + `TASKS.json`)

Goal: Stress-test the idea until every ambiguous requirement, scope boundary, and risk is concrete.

### Step 1.1 — Inspect Existing Context (Silent)
Before asking Question 1, check whether the target directory already contains code, a `README`, or existing `.harness/` specs. Summarize any detected stack in one line so you do not re-ask known facts.

### Step 1.2 — Sequential Interview (One Question at a Time)
Cover these dimensions in order (typically 5–7 focused questions total; stop early once clear):

1. **Core problem & primary user:** Who uses this and what painful outcome changes on day one?
2. **MVP boundary vs later phases:** What is strictly inside v1 (shippable end-to-end) vs explicitly deferred to Phase 2+?
3. **Architecture & tech stack:** Runtime, framework, database/storage, hosting, and external APIs/integrations.
4. **Hard constraints & invariants:** Security/auth boundaries, multi-tenancy, privacy/compliance laws, cost ceilings, offline/latency targets, or browser/OS constraints.
5. **Data model & critical user flows:** Top 2–4 end-to-end flows that must never break.
6. **Top technical or product risks:** What could fail silently or blow up scope if ignored early?

### Step 1.3 — Draft & Approve Plan
Present a concise architecture summary and propose:
- `.harness/SPEC.md` (derived from [templates/harness/SPEC.md.tmpl](./templates/harness/SPEC.md.tmpl))
- `.harness/TASKS.json` (atomic tasks `T-001`, `T-002`, ... with owner role, dependencies, scope paths, verification command, and objective acceptance criteria, derived from [templates/harness/TASKS.json.tmpl](./templates/harness/TASKS.json.tmpl))

**Approval Gate 1:** Confirm approval of the spec and backlog using the interactive selector invariant (one question, `(Recommended)` approve option first, plus options to adjust scope or re-grill) before moving to Phase 2.

---

## Phase 2 — Agnostic Harness Grill

Read [references/topologies.md](./references/topologies.md) and [references/review-protocol.md](./references/review-protocol.md), then interview **one question at a time** via the active CLI's interactive selector (`(Recommended)` option first):

1. **Role topology** *(place the best-fitting preset first as `(Recommended)` based on Phase 1)*:
   - **3 roles (Lean):** `orchestrator` + `builder` + `senior-reviewer` *(best for CLIs, libraries, small apps)*
   - **4 roles (Balanced):** `orchestrator` + `builder` + `qa-browser` + `senior-reviewer` *(best for web apps with E2E flows)*
   - **6 roles (Specialist Team):** `orchestrator` + `frontend-ui` + `backend-db` + `ai-integrations` + `qa-browser` + `senior-reviewer` *(best for full-stack / AI / multi-tenant apps)*
   - **Custom:** User defines exact specialist roles (always retaining `orchestrator` + read-only `senior-reviewer`).
2. **Anti-bloat / external skills integration:**
   - Install **`DietrichGebert/ponytail`** (`npx skills add DietrichGebert/ponytail`) and wire its decision ladder into builder roles + `ponytail-review` into `senior-reviewer`? *(Recommended — place first)* vs skip external anti-bloat skill.
   - Include any other domain skills (e.g. `modern-web-guidance`, database/RLS checklist, API contract skill)?
3. **Review policy (`P0/P1/P2`) & escalation limit:**
   - `P0` (critical security/data-loss/broken build) and `P1` (functional bug/spec violation/severe bloat) block merge; `P2` logs to `.harness/TECH_DEBT.md`.
   - Max Builder ↔ Senior Reviewer cycles before escalating to human: `3` *(Recommended — place first)*, `2`, or `4`.
4. **Git workflow & commit conventions:**
   - Branching: `feat/T-XXX` branches *(Recommended for sequential tasks — place first)* vs `git worktree` per parallel task.
   - Commits: Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`) concise messages, and **zero AI co-authorship trailers** *(Recommended — place first)* vs custom policy.
5. **QA verification pyramid:**
   - Confirm exact `--fast` checks (typecheck, lint, unit tests, migration/schema checks) and `--full` checks (production build, integration/Playwright E2E).
6. **Base autonomy profile:**
   - Preview the 3 presets in [references/autonomy-profiles.md](./references/autonomy-profiles.md) (`balanced` *(Recommended — place first)*, `conservative`, `high-local`) so the user picks a starting point for Phase 3's formal permission sign-off.

---

## Phase 3 — Environment Audit, Autonomy Declaration & Materialization

Read [references/autonomy-profiles.md](./references/autonomy-profiles.md) and [references/tool-adapters.md](./references/tool-adapters.md).

### Step 3.1 — Audit Local Environment
Run the portable audit script bundled with this skill (works natively on macOS, Linux, and Windows):

```bash
# macOS / Linux / Git Bash / WSL
bash "<SKILL_DIR>/scripts/audit-env.sh" "<TARGET_REPO_DIR>"

# Windows PowerShell / CMD
python "<SKILL_DIR>\scripts\harness.py" audit "<TARGET_REPO_DIR>"
```

Inspect and briefly report:
- Git state (initialized or not, current branch, remotes, user identity).
- Detected runtimes/package managers (`node`, `pnpm`/`npm`/`bun`, `python3`, `go`, `cargo`, `jq`, `gh`).
- Installed agent CLIs/configs (`Antigravity`, `Claude Code`, `Codex`) and detected stack files.

### Step 3.2 — Explicit Autonomy Declaration & Permission Approval Gate
Present a crisp, inspectable **Autonomy & Guardrails Contract** to the user and require explicit approval before writing hooks or configs:

1. **Selected autonomy tier** (`conservative` | `balanced` | `high-local` | `custom`).
2. **Hard-blocked actions (`PreToolUse` denylist — automatic deny across all 3 CLIs):**
   - Destructive shell commands (`rm -rf /`, `git push --force`, `git reset --hard`, `DROP TABLE`, `TRUNCATE`, remote DB resets).
   - Reading or writing secret files (`.env`, `.env.local`, `.env.production`, `*.pem`, `*.key`; `.env.example` stays allowed).
   - Mutating already-committed database migrations (optional, enabled when migrations directory exists).
3. **Human-in-the-Loop (HITL) approval gates:**
   - Database schema / RLS migrations on remote environments.
   - Installing new external dependencies or connecting paid third-party services.
   - `git push`, production deploys, or modifying `.harness/SPEC.md` / `.harness/AUTONOMY.md` contracts.
   - Review escalation after max Builder ↔ Senior Reviewer cycles.
4. **Stop hook behavior (`check-stop.sh`):**
   - Warns or blocks session exit if `.harness/PROGRESS.md` is stale relative to modified files or current branch.

**Approval Gate 2:** Confirm this autonomy contract using the interactive selector invariant (one question, `(Recommended)` approve option first, plus options to change preset or adjust rules) before materializing any files.

### Step 3.3 — Materialize SSOT + Thin Adapters
Once approved, run the bootstrap script (add `--adapters all` if the user also wants **Cursor** and **Gemini CLI** adapters in addition to Antigravity, Claude Code, and Codex):

```bash
# macOS / Linux / Git Bash / WSL
bash "<SKILL_DIR>/scripts/bootstrap-harness.sh" \
  --target "<TARGET_REPO_DIR>" \
  --project "<PROJECT_NAME>" \
  --topology "<3|4|6>" \
  --autonomy "<conservative|balanced|high-local>" \
  --max-cycles "<3>" \
  --ponytail "<true|false>" \
  --adapters "antigravity,claude,codex"

# Windows PowerShell / CMD
& "<SKILL_DIR>\scripts\harness.ps1" bootstrap --target "<TARGET_REPO_DIR>" --project "<PROJECT_NAME>" --topology "<3|4|6>" --autonomy "<conservative|balanced|high-local>" --max-cycles "<3>" --ponytail "<true|false>"
```

Then populate the project-specific content agreed in Phases 1–3:
- Fill `.harness/SPEC.md`, `.harness/TASKS.json`, `.harness/AUTONOMY.md`, `.harness/autonomy.json`, `.harness/PROGRESS.md`, `.harness/DECISIONS.md`, and project-specific domain checks in `.harness/roles/06-senior-reviewer.md` and `.harness/contracts/review-verdict.schema.json`.
- If the user chose `DietrichGebert/ponytail`, install it into the project (e.g. `npx skills add DietrichGebert/ponytail --skill ponytail -y` inside the target repo, or vendor into `.agents/skills/ponytail/SKILL.md` if offline).
- Run `bash scripts/harness/sync-adapters.sh` (or `scripts\harness\harness.cmd sync` on Windows) inside `<TARGET_REPO_DIR>` so every thin adapter is regenerated cleanly from `.harness/`:
  - `AGENTS.md` (SSOT root instructions)
  - `CLAUDE.md`, `.claude/settings.json` & `.claude/agents/*.md` (Claude Code)
  - `.agents/hooks.json` & `.agents/skills/` (Google Antigravity + Agent Skills open standard)
  - `.codex/config.toml`, `.codex/hooks.json` & `.codex/agents/*.toml` (OpenAI Codex)
  - Optional: `.cursor/rules/*.mdc` (Cursor) and `GEMINI.md` + `.gemini/` (Gemini CLI)

### Step 3.4 — Deterministic Verification & Handoff to `T-001`
Run the bundled verification suite inside `<TARGET_REPO_DIR>`:

```bash
# macOS / Linux
bash scripts/harness/doctor.sh
bash scripts/harness/smoke-test.sh
bash scripts/harness/verify.sh --fast

# Windows (CMD / PowerShell)
scripts\harness\harness.cmd doctor
scripts\harness\harness.cmd smoke-test
scripts\harness\harness.cmd verify --fast
```

Confirm all smoke tests pass (Antigravity `PreToolUse`/`Stop`, Claude Code `PreToolUse`/`Stop`, Codex `PreToolUse`/`Stop`, and `sync-adapters.sh` idempotency).

Finish with a crisp readiness report listing:
- Materialized files and active topology.
- Summary of `.harness/AUTONOMY.md` permissions and HITL gates.
- The exact command/prompt to kick off **`T-001`** in Antigravity, Claude Code, or Codex.

### Upgrading an Existing Harness (Non-Destructive)
When a target repository already contains `.harness/` and only needs updated runtime scripts (`guard-pretool.sh`, `verify.sh`, `check-stop.sh`, `sync-adapters.sh`, `validate-verdict.sh`, `smoke-test.sh`) without overwriting specs, tasks, or autonomy rules:

```bash
bash "<SKILL_DIR>/scripts/upgrade-harness.sh" --target "<TARGET_REPO_DIR>" --dry-run
bash "<SKILL_DIR>/scripts/upgrade-harness.sh" --target "<TARGET_REPO_DIR>"
```
