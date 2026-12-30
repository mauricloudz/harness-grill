# Phase 2 — Agnostic Harness Grill

Read [references/topologies.md](./topologies.md) and [references/review-protocol.md](./review-protocol.md), then interview **one question at a time** via the active CLI's interactive selector (`(Recommended)` option first):

1. **Domain skills** *(default operating model is `solo`: one main agent + read-only `senior-reviewer` + project skills)*:
   - Propose the domain skills that fit the stack detected in Phase 1, best-fitting set first as `(Recommended)`:
     - `frontend-ui` — routes, components, styling, accessibility *(web/mobile UI)*
     - `backend-db` — schema, migrations, RLS/auth, API contracts *(any persistence or API)*
     - `ai-integrations` — LLM providers, grounding, third-party APIs *(AI features / external services)*
     - `e2e-verify` — full verification and real-browser checks *(user-facing flows)*
     - `design-system` — tokens, components, UI voice *(any project with a visual identity)*
     - `deploy-verify` — deploy and check the live site *(projects that deploy to a cloud provider; leave it out for libraries and CLIs)*
   - When `deploy-verify` is selected, ask one at a time for each value in its `## Targets` section (names and commands only, no keys or tokens). Then ask the retention policy as one question: `keep_last_n` *(Recommended — place first)*, where old versions stay for a rollback in seconds but a defective one can be reactivated by mistake, vs `keep_latest_only`, where nothing old can come back but a rollback needs `git revert` and a new deploy that builds.
   - Every harness also ships `skillify` (turns corrections and repeated findings into skill updates), `project-knowledge`, and `glossary`. Capture any other project-specific expertise as an additional skill in `.agents/skills/` (use the CLI's skill-creator when available) rather than as a new agent.
   - Only if the user explicitly asks for a team of specialist subagents, offer the **legacy** `3`/`4`/`6` role presets from [references/topologies.md](./topologies.md) and state the trade-off (more handoffs, more context to manage).
2. **Borrowed skills (third-party):**
   - Install **`DietrichGebert/ponytail`** (`npx skills add DietrichGebert/ponytail`) and wire its decision ladder into implementation + `ponytail-review` into `senior-reviewer`? *(Recommended — place first)* vs skip.
   - Name the stack detected in Phase 1 and ask whether to look for community skills for it (e.g. "I detected Next.js + Supabase: search for skills for this stack?"): search and shortlist *(Recommended — place first)* vs skip.
   - For every candidate, follow [references/skill-vetting.md](./skill-vetting.md): inspect **before** installing, get the user's decision per skill, adapt it to the project, and pin it with `skill-lock`. Never install a third-party skill that was not vetted.
3. **Review policy (`P0/P1/P2`) & escalation limit:**
   - `P0` (critical security/data-loss/broken build) and `P1` (functional bug/spec violation/severe bloat) block merge. Every finding, `P2` included, is fixed before merging; only a `P2` waiting on something external goes to `.harness/TECH_DEBT.md`.
   - Max Builder ↔ Senior Reviewer cycles before escalating to human: `3` *(Recommended — place first)*, `2`, or `4`.
4. **Git workflow & commit conventions:**
   - Branching: `feat/T-XXX` branches *(Recommended for sequential tasks — place first)* vs `git worktree` per parallel task.
   - Commits: Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`) concise messages, and **zero AI co-authorship trailers** *(Recommended — place first)* vs custom policy.
   - Commit format, as one question: `standard` (subject plus body when useful) *(Recommended — place first)* vs `short` (one line only; `--commit-format short`).
   - Deliverable language, as one question: the language the user writes in *(Recommended — place first)*, English, or no rule (`--deliverable-language`).
   - Ask whether any words or addresses must never appear in commits or pull requests (client names, internal hosts, tool names): `none` *(Recommended — place first)* vs a list, written to `git_policy.forbidden_deliverable_terms`.
   - Ask which folders must never be versioned (private notes, client files, data exports), detected candidates first and `none` as an option; they become `--never-stage` globs (`never_stage_paths`).
5. **QA verification pyramid:**
   - Confirm exact `--fast` checks (typecheck, lint, unit tests, migration/schema checks) and `--full` checks (production build, integration/Playwright E2E).
   - Ask how to run the app for real, and write the answers into the `verify` skill (`## Run it`: install, start, load test data; it must work from a fresh clone, headless, with test data only; plus known slow or flaky parts). Tests and typecheck can pass while the app does not start.
   - For projects with a UI, ask which screen sizes matter besides desktop `1280×800` and a touch phone `390×844`, and write them into the `verify` skill (`## For UI changes`).
   - Ask, as one question, what the worst thing a bug could cause in this project is (for example "someone sees another user's data"). It becomes the failure definition in `REVIEW.md` (`--review-failure`); the reviewer treats it as always `P0` or `P1`.
6. **Base autonomy profile:**
   - Preview the 3 presets in [references/autonomy-profiles.md](./autonomy-profiles.md) (`balanced` *(Recommended — place first)*, `conservative`, `high-local`) so the user picks a starting point for Phase 3's formal permission sign-off.
