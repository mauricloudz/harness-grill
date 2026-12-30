# Phase 3 — Environment Audit, Autonomy Declaration & Materialization

Read [references/autonomy-profiles.md](./autonomy-profiles.md) and [references/tool-adapters.md](./tool-adapters.md).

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

1. **Selected autonomy tier**, asked as one multiple-choice question with one line per level saying what it allows without asking, `balanced` first as `(Recommended)`:
   - `balanced` — Claude Code edits, local git (add/commit/branch), the project's test/lint/build scripts, and pushing its own task branches; asks before pushing `main`, installing packages, or merging.
   - `conservative` — nothing is pre-approved in Claude Code: every edit, commit and push prompts as usual (Stop hook blocks on stale `PROGRESS.md`).
   - `high-local` — `balanced` plus any package script, `git merge`/`pull --ff-only`, and `gh pr create/edit/view`; still asks to merge PRs or push `main`.

   Also ask whether the agent should go straight to the next task package when one finishes (`--task-loop`): `on` *(Recommended for `balanced` and `high-local`)* starts it without asking and still stops at HITL gates and design decisions; `off` reports it and waits.

   Also ask the **task branch prefix** if the user's convention is not `feat/` (e.g. `tarea/`) and pass it as `--branch-prefix`.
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
   - In Claude Code, `stop_hook_verify` can also run `verify.sh --fast` when the working tree has changes and block the stop while it fails (up to three tries). Ask as one multiple-choice question: `cloud` *(Recommended, runs only in Claude Code cloud sessions)*, `always`, or `off` (`--stop-verify`). Other CLIs keep the PROGRESS check only: their hook timeouts are about 15 seconds, too short for the checks.
5. **Environment strategy**, asked as one multiple-choice question: `local-first` *(Recommended when cloud resources cost money)* — local emulators and test data until the final stage, paid cloud resources need approval (`--environments local-first`; it writes an ADR in `.harness/DECISIONS.md`); `cloud` — cloud services from the start (`--environments cloud`); or skip it (no flag).
6. **Files that decide what passes and CI:**
   - Ask which paths decide what passes (acceptance tests, the check config, CI files, fixtures), one question at a time with the detected candidates first and `none` as an option. They become `--protect` globs (`protected_paths`): edits need human approval. `REVIEW.md` and `.github/CODEOWNERS` are always protected.
   - Ask whether to generate the GitHub workflow: `--ci github` *(Recommended when the project is on GitHub)* or `--ci none`. It runs the same `verify.sh --full` on every pull request. If the user works with others, also ask for the code-owner handle (`--codeowner @org/team`) that owns those files.
   - With `--ci github`, say this before the user decides: protected branches (with required status checks), rulesets and code owners work in public repositories on GitHub Free; private repositories need GitHub Pro, Team or Enterprise. In a repository owned by a personal account, every collaborator on a private repository gets write access; there is no read-only role. Without protection, `harness-verify` still reports on each PR but does not block the merge. Then the mitigation is: everyone works on task branches and PRs; the owner merges only when `harness-verify` is green; the guard asks before an agent pushes `main` but does not limit people; invite only people trusted to push to `main`, or move the repository to an organization to give read access.

**Approval Gate 2:** Confirm this autonomy contract using the interactive selector invariant (one question, `(Recommended)` approve option first, plus options to change preset or adjust rules) before materializing any files.

### Step 3.3 — Materialize SSOT + Thin Adapters
Once approved, run the bootstrap script (add `--adapters all` if the user also wants **Cursor** and **Gemini CLI** adapters in addition to Antigravity, Claude Code, and Codex):

```bash
# macOS / Linux / Git Bash / WSL
bash "<SKILL_DIR>/scripts/bootstrap-harness.sh" \
  --target "<TARGET_REPO_DIR>" \
  --project "<PROJECT_NAME>" \
  --topology "solo" \
  --skills "<none|all|frontend-ui,backend-db,ai-integrations,e2e-verify,design-system,deploy-verify>" \
  --autonomy "<conservative|balanced|high-local>" \
  --branch-prefix "<only if not feat/, e.g. tarea/>" \
  --task-loop "<on|off, default follows the autonomy level>" \
  --environments "<local-first|cloud, optional>" \
  --max-cycles "<3>" \
  --ponytail "<true|false>" \
  --adapters "antigravity,claude,codex" \
  --stop-verify "<cloud|always|off>" \
  --protect "<comma-separated globs, e.g. tests/acceptance/**>" \
  --never-stage "<globs never to version, e.g. private/**, optional>" \
  --commit-format "<standard|short>" \
  --deliverable-language "<language, optional>" \
  --review-failure "<worst thing a bug can cause here>" \
  --ci "<github|none>" \
  --codeowner "<@org/team, optional>"

# Windows PowerShell / CMD
& "<SKILL_DIR>\scripts\harness.ps1" bootstrap --target "<TARGET_REPO_DIR>" --project "<PROJECT_NAME>" --topology "solo" --skills "<none|all|comma-list>" --autonomy "<conservative|balanced|high-local>" --max-cycles "<3>" --ponytail "<true|false>"
```

To add an optional skill to an existing project, run `bootstrap --skills <name>` again without `--force`: existing files are kept, it names the skills to add to `AGENTS.md`, and the other flags do not change an existing `autonomy.json`.

Then populate the project-specific content agreed in Phases 1–3:
- Fill `.harness/SPEC.md`, `.harness/TASKS.json`, `.harness/AUTONOMY.md`, `.harness/autonomy.json`, `.harness/PROGRESS.md`, `.harness/DECISIONS.md`, and project-specific domain checks in `.harness/roles/06-senior-reviewer.md` and `.harness/contracts/review-verdict.schema.json`.
- Add the forbidden terms agreed in Phase 2, if any, to `git_policy.forbidden_deliverable_terms` in `.harness/autonomy.json` (there is no bootstrap flag).
- Fill the blank descriptions in `.harness/INDEX.md` (one `path — what lives there` line per path). Sessions start with `bash scripts/harness/brief.sh` and use this file to find code. It is project-owned: `bootstrap`, `sync` and `upgrade` never overwrite it.
- Fill the knowledge skills in `.agents/skills/` with what Phase 1 and 2 established: `project-knowledge` ("Facts Worth Knowing"), `glossary` ("Domain Terms"), `verify` (how to run the app and show evidence), and `design-system` and `deploy-verify` (`## Targets` and the retention policy) when selected. Check that `REVIEW.md` has a real failure definition instead of the `TODO`. They are project-owned: `upgrade-harness --update-skills` never overwrites them.
- If the user chose `DietrichGebert/ponytail`, install it into the project (e.g. `npx skills add DietrichGebert/ponytail --skill ponytail -y` inside the target repo, or vendor into `.agents/skills/ponytail/SKILL.md` if offline).
- For each third-party skill approved in Phase 2 (including `ponytail`), follow [references/skill-vetting.md](./skill-vetting.md) and pin it: `bash scripts/harness/skill-lock.sh add --name <name> --source <owner>/<repo> --ref <commit-or-tag>`.
- Run `bash scripts/harness/sync-adapters.sh` (or `scripts\harness\harness.cmd sync` on Windows) inside `<TARGET_REPO_DIR>` so every thin adapter is regenerated cleanly from `.harness/`:
  - `AGENTS.md` (SSOT root instructions)
  - `CLAUDE.md`, `.claude/settings.json`, `.claude/agents/*.md` & `.claude/skills/` (Claude Code; relative links to `.agents/skills/`, or copies on Windows and with `skills_mirror: copy`)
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

Record the model the harness was set up with: `bash scripts/harness/mark-reviewed.sh --model <model-id>` (`doctor --model <model-id>` later flags a model change).

Finish with a crisp readiness report listing:
- Materialized files, operating model (`solo` or legacy preset), and installed project skills.
- Summary of `.harness/AUTONOMY.md` permissions and HITL gates.
- When `--ci github` was used, the steps only a human can do in GitHub: protect the default branch, require the `harness-verify` job by name, require code-owner review (unless working alone), and include administrators.
- When `--ci github` was used on a private repository, the GitHub plan limit and its mitigation from Step 3.2, unless the plan already covers it.
- The exact command/prompt to kick off **`T-001`** in Antigravity, Claude Code, or Codex.
