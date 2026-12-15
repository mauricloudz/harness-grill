# Phase 1 — Idea & Planning Grill (`SPEC.md` + `TASKS.json`)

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
- `.harness/SPEC.md` (derived from [templates/harness/SPEC.md.tmpl](../templates/harness/SPEC.md.tmpl))
- `.harness/TASKS.json` (atomic tasks `T-001`, `T-002`, ... with owner role, dependencies, scope paths, verification command, and objective acceptance criteria, derived from [templates/harness/TASKS.json.tmpl](../templates/harness/TASKS.json.tmpl))
- The project's **knowledge skills**, filled from the interview rather than left as templates: `project-knowledge` (durable domain facts and where each topic lives in `SPEC.md`), `glossary` (domain terms the user used with a specific meaning), and, for UI projects, `design-system` (tokens, components, voice).

**Approval Gate 1:** Confirm approval of the spec and backlog using the interactive selector invariant (one question, `(Recommended)` approve option first, plus options to adjust scope or re-grill) before moving to Phase 2.
