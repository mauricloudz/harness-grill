# Harness Diet: Keep Instructions Earning Their Place

Instructions are written for the model of their day. A rule that rescued an older model can hold a newer one back: the model could do better, and the instruction is in its way. Review the harness on a schedule instead of only ever adding to it.

## When to Review

- A new model generation becomes the project's default.
- `doctor` reports `harness_review` (model changed, or more than 180 days since the last review) or `instruction_budget` (always-loaded words over budget).
- A skill keeps being loaded but its guidance is ignored or worked around.

Pass the model in use so a change is detected: `bash scripts/harness/doctor.sh --model <model-id>` (or set `HARNESS_MODEL`).

## How to Review

1. **List candidates:** skills and `AGENTS.md` rules that are long, procedural, or older than the current model. Never candidates: the `PreToolUse` guard, secret and destructive-command denylists, HITL gates, and the read-only Senior Reviewer. Those are enforced by code and exist for safety, not capability.
2. **A/B each candidate** on a real task from the backlog:

   ```bash
   bash scripts/harness/eval.sh start --skill <name> --task T-XXX
   # run the same prompt in a fresh agent session in each printed folder
   bash scripts/harness/eval.sh score --id <eval-id> --verdict-with with.json --verdict-without without.json
   bash scripts/harness/eval.sh clean --id <eval-id> --keep-report
   ```

   `--skill all` removes every skill from the control arm to measure the harness as a whole. Reports are saved under `.harness/evals/<eval-id>/`.
3. **Decide per candidate**, asking the human for anything that changes behavior:
   - Control arm as good or better → delete the skill or rule, or cut it to the one sentence that still matters.
   - Skill arm clearly better → keep it; tighten its `description` if it loaded late or not at all.
   - Unclear → repeat on a second task before deciding. One run per arm is a weak signal.
4. **Record the review:** `bash scripts/harness/mark-reviewed.sh --model <model-id>`, then `bash scripts/harness/sync-adapters.sh` and `bash scripts/harness/doctor.sh`.

On Windows use `scripts\harness\harness.cmd eval ...`, `mark-reviewed ...`, and `doctor ...`.

## What the Eval Measures

`eval score` compares, per arm: deterministic verification result, size of the change, number of commits, and (when verdict files are given) the Senior Review verdict, cycles, and `P0`/`P1`/`P2` counts. It does not run the agent and cannot judge quality the checks do not capture, so read both diffs before removing anything.
