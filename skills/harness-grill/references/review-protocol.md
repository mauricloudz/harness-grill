# Senior Review Protocol (`P0/P1/P2`) & Optional `Ponytail` Integration

## Mandatory Fresh-Context Review Loop

1. Builder finishes the task package (one task, or the tasks sharing a `package`, on one branch and one PR; written `feat/T-XXX` below), passes `scripts/harness/verify.sh` and commits it.
2. If UI or critical E2E flows changed (in 4-role or 6-role topologies), `qa-browser` verifies them.
3. The main agent (or `orchestrator` in legacy topologies) invokes **`senior-reviewer`** in a **fresh conversation/subagent context** with:
   - The commit SHA, the scope, the deadline, its diff (`git diff main...<sha>`), the active task from `.harness/TASKS.json`, and the relevant section of `.harness/SPEC.md`.
   - `REVIEW.md` as it exists on the default branch (`git show main:REVIEW.md`; the working copy when it is not on `main` yet), so a branch cannot change its own review rules.
   - A `Review context` block written by the implementer: decisions the owner made during the task, what was verified by running the app (with the output or screenshot), and anything the diff does not show.
   - On a re-review, the previous verdict and `git diff <previous sha> <sha>`, with the instruction to focus on what changed since the last cycle.
   - Strictly **read-only** tool access.
4. `senior-reviewer` outputs a structured verdict conforming to `.harness/contracts/review-verdict.schema.json`.
5. Merge decision:
   - `APPROVE` (zero `P0` and zero `P1` findings): run `bash scripts/harness/validate-verdict.sh --append-debt --commit <sha>` so the `P2` items are logged once under `## From reviews` in `.harness/TECH_DEBT.md` (one line each: `- [T-XXX] file:line — issue (fix: recommendation)`), merge to `main` (or open the package PR and set its tasks to `review`, writing `pr` on each), mark every task of the package `done` in `.harness/TASKS.json` once merged, update `.harness/PROGRESS.md`. Then, with `task_loop: on`, run `bash scripts/harness/next-task.sh` and start the next package.
   - `CHANGES_REQUESTED` (any `P0` or `P1` finding): return actionable findings to the specialist builder.
   - Exit `4` (stale approval): code changed after the reviewed commit; re-review only the diff since it.
   - `BLOCKED` or **cycle count > `max_cycles` (default 3)**: stop immediately and escalate to the human with root cause and diff summary.

---

## One commit, one scope, one time limit

The `senior-review` project skill is the detailed source (request template, timeout handling).

- A review covers one commit. The verdict may name it in `commit`, and `validate-verdict --commit <sha>` checks it: an `APPROVE` goes stale (exit `4`) when other files change afterwards, apart from the workflow's bookkeeping files and changes that only came from `main` or `master`.
- One reviewer per cycle, limited to 15 minutes (10 for a re-review) unless `REVIEW.md` says otherwise. It reads code and evidence and does not build or run the app.
- A check left unfinished is `not_checked`, and an incomplete review cannot approve.
- When the reviewed code has to change, stop the running review and start the next one on the new commit.

---

## `REVIEW.md`: Project-Owned Reviewer Rules

`REVIEW.md` is a short file at the repository root (about 150 words), created at bootstrap and never overwritten afterwards. It says what failure means in this project (`--review-failure`, always `P0` or `P1`), asks for a file and line as evidence for every behavior claim, asks the reviewer to flag a bug that is part of a pattern so every case gets fixed, skips lockfiles, generated code and anything `verify.sh` or CI already checks, and caps style and naming findings (`P2`) at five. `validate-verdict` prints a warning (not a failure) for more than five `P2` findings. The file is protected like the other guardrails: editing it needs human approval.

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
