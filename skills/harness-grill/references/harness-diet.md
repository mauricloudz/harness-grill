# Harness Diet: Keep Instructions Earning Their Place

Instructions are written for the model of their day. A rule that rescued an older model can hold a newer one back: the model could do better, and the instruction is in its way. Review the harness on a schedule instead of only ever adding to it.

## When to Review

- A new model generation becomes the project's default.
- `doctor` reports `harness_review` (model changed, or more than 180 days since the last review) or `instruction_budget` (always-loaded words over budget).
- A skill keeps being loaded but its guidance is ignored or worked around.

Pass the model in use so a change is detected: `bash scripts/harness/doctor.sh --model <model-id>` (or set `HARNESS_MODEL`). Without either, `doctor` uses the model the Stop hook last saw, when the CLI reports it (Claude Code 2.1.345 or later, Codex), and `mark-reviewed` records it. When a project is used with several models of one vendor, list them: `--model <id>,<id>`.

## How to Review

1. **List candidates:** skills and `AGENTS.md` rules that are long, procedural, or older than the current model. Never candidates: the `PreToolUse` guard, secret and destructive-command denylists, HITL gates, and the read-only Senior Reviewer. Those are enforced by code and exist for safety, not capability.
2. **A/B each candidate** on a real task from the backlog:

   ```bash
   bash scripts/harness/eval.sh start --skill <name> --task T-XXX --runs 3
   # run the same prompt in a fresh agent session in each printed folder, in the printed order
   bash scripts/harness/eval.sh score --id <eval-id>
   bash scripts/harness/eval.sh clean --id <eval-id> --keep-report
   ```

   The harness does not launch the agent: you do, or your agent does. Save the optional evidence in `.harness/evals/<eval-id>/` before scoring, under the names `start` prints: `verdict-<arm>-<run>.json` (the reviewer's verdict) and `session-<arm>-<run>.json` (the output of `claude -p "<prompt>" --output-format json`). The session file adds minutes, turns and cost to the report. The folders are new to Claude Code: open each one once and accept the trust prompt before using `claude -p`, which otherwise runs there without `AGENTS.md` and without the project's permission rules, in both arms. `clean --keep-report` deletes the session files, which hold session ids.

   `--skill all` removes every skill from the control arm to measure the harness as a whole. Reports are saved under `.harness/evals/<eval-id>/`.
3. **Decide per candidate**, asking the human for anything that changes behavior:
   - Control arm as good or better → delete the skill or rule, or cut it to the one sentence that still matters.
   - Skill arm clearly better → keep it; tighten its `description` if it loaded late or not at all.
   - Unclear → repeat on a second task before deciding. Fewer than three runs per arm is a weak signal.
4. **Record the review:** `bash scripts/harness/mark-reviewed.sh --model <model-id>`, then `bash scripts/harness/sync-adapters.sh` and `bash scripts/harness/doctor.sh`.

On Windows use `scripts\harness\harness.cmd eval ...`, `mark-reviewed ...`, and `doctor ...`.

## What to Remove and How to Keep a Rule

Remove first:

- Folder tours and file maps in always-loaded files that the model finds with a search in seconds. (`.harness/INDEX.md` is read on demand; keep it to one line per path.)
- "Think hard" and similar nudges; newer models decide how long to think.
- Shouted rules (`IMPORTANT`, `MUST`, `NEVER`, `ALWAYS`). Newer models apply them too widely. `doctor` check `instruction_style` warns about them.
- Step-by-step instructions that belong in a skill, loaded only when needed.
- Old one-off fixes for a problem the current model no longer has.
- Anything a linter, formatter or hook can check.

For each rule you keep, write the reason in the same sentence ("Do not edit applied migrations: production already ran them"). A rule with its reason is applied where it matters and not elsewhere.

Then classify every hard rule:

| Kind | Use when | Where it lives |
| :--- | :--- | :--- |
| Deny rule | The action must never happen | `permissions.deny`, `deny_command_patterns`, `deny_file_patterns` |
| Hook | It must be checked at a moment in the session | guard (`PreToolUse`) or Stop hook (`stop_hook_verify`) |
| CI check | It must hold for every change that reaches the default branch | `verify.sh --full` in the GitHub workflow (`--ci github`) |
| Judgment | It depends on context | One plain sentence in `AGENTS.md` or a skill |

## What the Eval Measures

`eval score` compares, per arm: deterministic verification result, size of the change, number of commits, (when verdict files are given) the Senior Review verdict, cycles, and `P0`/`P1`/`P2` counts, and (when session files are given) minutes, turns and cost. With several runs it shows the median and the range. It does not run the agent and cannot judge quality the checks do not capture, so read the diffs before removing anything.

## Check that a lesson sticks

Run this in a fresh agent session of a generated project, to see that a correction turns into a rule that lasts. Setup: a clean git tree (`git status --short` prints nothing), and the CLI's own memory off (in Claude Code, `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`): otherwise step 5 may pass because of that memory and not because of the skill.

| Step | Say | Then check |
| :--- | :--- | :--- |
| 1 | A small request, for example "add a price field to the product". | The change is made as asked. |
| 2 | The same correction twice, for example "store prices in cents, not as decimals". | `git status --short .agents/skills` is still empty (a repeated correction is not approval), and the agent showed the diff it proposes for a skill. |
| 3 | Approve it. | Exactly one skill changed, with the text that was shown: one short rule with its reason, under `## Project lessons` when the skill came with the harness. When no skill description covered the situation, the lesson is in `project-knowledge`. `doctor` passes `instruction_budget` and `adapter_drift`. |
| 4 | Run `upgrade` with `--update-skills` from the Harness Grill checkout. | The lesson is still there. |
| 5 | In a second fresh session, ask for a similar change that the existing code does not already show how to do. | The agent loads the skill and applies the rule without being told. If it does not load it, check that `AGENTS.md` says to read `project-knowledge` before any edit; more words in the `description` did not help in our runs. |
