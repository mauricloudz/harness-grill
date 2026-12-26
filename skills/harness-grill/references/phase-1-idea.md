# Phase 1 — Idea & Planning Grill (`SPEC.md` + `TASKS.json`)

Goal: Stress-test the idea until every ambiguous requirement, scope boundary, and risk is concrete.

### Step 1.1 — Inspect Existing Context (Silent)
Before asking Question 1, check whether the target directory already contains code, a `README`, or existing `.harness/` specs. Summarize any detected stack in one line so you do not re-ask known facts.

### Step 1.2 — Sequential Interview (One Question at a Time)
Cover these dimensions in order (typically 6–8 focused questions total; stop early once clear). Challenge weak assumptions during the interview: give a concrete reason and a better option instead of agreeing.

1. **Core problem & primary user:** Who uses this and what painful outcome changes on day one?
2. **MVP boundary vs later phases:** What is strictly inside v1 (shippable end-to-end) vs explicitly deferred to Phase 2+?
3. **Architecture & tech stack:** Runtime, framework, database/storage, hosting, and external APIs/integrations.
4. **Hard constraints & invariants:** Security/auth boundaries, multi-tenancy, privacy/compliance laws, offline/latency targets, or browser/OS constraints.
5. **Team, budget & jurisdiction:** team size, monthly budget (Phase 3 asks whether to start local-first), and where the product and its users are. Ask one at a time and skip what is already known. The owner confirms which laws apply; do not guess them or give legal conclusions. Record the answers in `SPEC.md` section 4.
6. **Data model & critical user flows:** Top 2–4 end-to-end flows that must never break.
7. **Top technical or product risks:** What could fail silently or blow up scope if ignored early?

### Task Fields (`TASKS.json`)
Besides `id`, `title`, `status`, `owner_role`, `depends_on`, `scope_paths`, `hitl_required`, `acceptance_criteria` and `verification`, a task can carry:
- `package` (optional string): tasks that share a `package` ship together on one branch and one PR. A task without `package` is its own package. Group the tasks of one feature (contract, backend, screen, tests, docs) so a PR shows something working, not a run of documentation-only PRs.
- `pr` (optional URL or number): written on every task of the package once its PR exists.
- `status`: `pending` → `in_progress` → `review` (PR open, not merged) → `done`; `blocked` marks work waiting on something outside the backlog. `bash scripts/harness/next-task.sh` treats a dependency in `review` or `done` as satisfied (a `review` dependency makes the new branch stack on its package branch) and reads nothing else.

Plan packages so the backlog says what comes next: after a task, the agent runs `next-task.sh` instead of asking what to do.

### Step 1.3 — Draft & Approve Plan
Present a concise architecture summary and propose:
- `.harness/SPEC.md` (derived from [templates/harness/SPEC.md.tmpl](../templates/harness/SPEC.md.tmpl))
- `.harness/TASKS.json` (atomic tasks `T-001`, `T-002`, ... with owner role, dependencies, scope paths, verification command, and objective acceptance criteria, derived from [templates/harness/TASKS.json.tmpl](../templates/harness/TASKS.json.tmpl))
- The project's **knowledge skills**, filled from the interview rather than left as templates: `project-knowledge` (durable domain facts and where each topic lives in `SPEC.md`), `glossary` (domain terms the user used with a specific meaning), and, for UI projects, `design-system` (tokens, components, voice).

**Approval Gate 1:** Confirm approval of the spec and backlog using the interactive selector invariant (one question, `(Recommended)` approve option first, plus options to adjust scope or re-grill) before moving to Phase 2.
