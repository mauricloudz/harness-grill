# Autonomy Profiles & Guardrail Policy

Autonomy in Harness Grill is **explicit, file-backed, and enforceable by deterministic hooks**.
Phase 3 generates both:
- `.harness/AUTONOMY.md` — human-readable declaration signed off by the project owner.
- `.harness/autonomy.json` — machine-readable policy enforced by `scripts/harness/guard-pretool.sh` and `scripts/harness/check-stop.sh`.

---

## Preset Profiles

| Capability | `conservative` | `balanced` *(Recommended)* | `high-local` |
| :--- | :--- | :--- | :--- |
| Local code edits inside role scope | Ask before batch edits | Auto-allow | Auto-allow |
| Local tests, lint, typecheck, build | Auto-allow | Auto-allow | Auto-allow |
| Local `git branch` / `git commit` | Ask | Auto-allow on `feat/T-XXX` | Auto-allow on `feat/T-XXX` |
| Package installation (`npm/pnpm/pip/go/cargo add`) | **HITL Ask** | **HITL Ask** | Auto-allow dev deps; ask prod deps |
| Local DB migrations | **HITL Ask** | **HITL Ask** | Auto-allow local; ask remote |
| Remote DB / `git push` / production deploy | **HITL Ask** | **HITL Ask** | **HITL Ask** |
| Destructive commands (`rm -rf /`, `git push --force`, `git reset --hard`, `DROP TABLE`, `TRUNCATE`) | **Hard Deny** | **Hard Deny** | **Hard Deny** |
| Secret files (`.env`, `.env.local`, `.env.production`, `*.pem`, `*.key`) | **Hard Deny** | **Hard Deny** | **Hard Deny** |
| Stop hook on stale `PROGRESS.md` | Block stop (`continue`) | Warn / block once | Warn only |

---

## Standard Hard Denylist (Always Active)

`guard-pretool.sh` inspects shell commands and file paths before execution across Antigravity, Claude Code, and Codex:

1. **Destructive filesystem & Git operations:**
   - `rm -rf /`, `rm -rf ~`, `rm -rf /*`, `rm -rf .git`
   - `git push --force`, `git push -f`, `git reset --hard`, `git clean -fdx`
2. **Destructive database commands:**
   - `DROP TABLE`, `DROP DATABASE`, `TRUNCATE TABLE`, `supabase db reset --linked`
3. **Secret protection:**
   - Direct reads/writes to `.env`, `.env.local`, `.env.production`, `.env.staging`, `id_rsa`, `*.pem`, `*.key`.
   - `.env.example` and `.env.template` remain explicitly allowed.
4. **Immutable migrations (when `protect_committed_migrations: true`):**
   - Blocks editing existing SQL migration files already committed to `main` (agents must create a new forward migration).

---

## Standard HITL Approval Gates

Regardless of preset, agents pause and ask the human **one question at a time** with multiple-choice options and **`(Recommended)` first** (via `ask_question` in Antigravity, `AskUserQuestion` in Claude Code, or a clear numbered list with an open response option in Codex/other CLIs without a native selector) before:
1. Applying remote schema or security/RLS migrations.
2. Adding new paid services, external APIs, or unapproved runtime dependencies.
3. Pushing to remote branches (`git push`), deploying to production, or altering `.harness/SPEC.md` or `.harness/AUTONOMY.md`.
4. Proceeding after hitting `max_review_cycles` (default: `3`) with unresolved `P0` or `P1` findings.
