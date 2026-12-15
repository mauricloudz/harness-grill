# Senior Review Protocol (`P0/P1/P2`) & Optional `Ponytail` Integration

## Mandatory Fresh-Context Review Loop

1. Builder finishes task `T-XXX` on branch `feat/T-XXX` and passes `scripts/harness/verify.sh`.
2. If UI or critical E2E flows changed (in 4-role or 6-role topologies), `qa-browser` verifies them.
3. The main agent (or `orchestrator` in legacy topologies) invokes **`senior-reviewer`** in a **fresh conversation/subagent context** with:
   - Only `git diff main...HEAD`, the active task from `.harness/TASKS.json`, and the relevant section of `.harness/SPEC.md`.
   - Strictly **read-only** tool access.
4. `senior-reviewer` outputs a structured verdict conforming to `.harness/contracts/review-verdict.schema.json`.
5. Merge decision:
   - `APPROVE` (zero `P0` and zero `P1` findings): record any `P2` items in `.harness/TECH_DEBT.md`, merge to `main`, mark task `done` in `.harness/TASKS.json`, update `.harness/PROGRESS.md`.
   - `CHANGES_REQUESTED` (any `P0` or `P1` finding): return actionable findings to the specialist builder.
   - `BLOCKED` or **cycle count > `max_cycles` (default 3)**: stop immediately and escalate to the human with root cause and diff summary.

---

## Severity Definitions

| Severity | Merge Impact | Examples |
| :--- | :--- | :--- |
| **`P0` (Critical Blocker)** | Hard block | Security/auth bypass, cross-tenant data leak, secret exposure, data loss risk, broken build/tests, violation of legal/safety invariants. |
| **`P1` (Blocker)** | Hard block | Functional bug, unhandled edge case, missing boundary validation, contradiction of `SPEC.md`, severe bloat/over-engineering (`ponytail-review`). |
| **`P2` (Non-Blocking)** | Log to `.harness/TECH_DEBT.md` | Naming polish, minor refactor, optional performance tweak, small doc cleanup. |

---

## Optional `DietrichGebert/ponytail` Integration

When enabled during Phase 2:

1. **Installation:**
   ```bash
   npx skills add DietrichGebert/ponytail --skill ponytail
   ```
   (Lives under `.agents/skills/ponytail/SKILL.md` so Antigravity, Claude Code, and Codex discover it automatically.)
2. **Builder Rule ("The Ladder"):** Before creating new files, abstractions, or dependencies, builders evaluate in strict order:
   1. **YAGNI** — Is it required by `T-XXX` acceptance criteria?
   2. **Reuse** — Does existing repo code already solve it?
   3. **Standard Library / Native Platform** — Does the language, DB, or Web API provide it natively?
   4. **Installed Dependency** — Does an already-installed package handle it?
   5. **Minimal Clear Code** — Write the smallest readable solution without skipping validation, security, error handling, or accessibility.
3. **Senior Reviewer Pass (`ponytail_simplicity` check):**
   - Flag speculative wrappers, unused abstractions, dead helpers, or redundant dependencies as `P1` (if they obscure maintenance) or `P2` (minor cleanup).
