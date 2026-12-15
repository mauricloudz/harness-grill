<div align="center">
  <img src="./assets/logo-paint.png" alt="Harness Grill minimalist meme logo showing a confident collar with a four-point AI star tag and leash grilling over charcoal" width="230" />

  <h1>Harness Grill</h1>

  <p><strong>Medium-rare specs. Well-done deterministic guardrails.</strong></p>
  <p>Put your raw idea on the grill and forge a tool-agnostic agentic harness ready for T-001.</p>

  <p>
    <a href="https://github.com/mauricloudz/harness-grill/actions/workflows/ci.yml"><img src="https://github.com/mauricloudz/harness-grill/actions/workflows/ci.yml/badge.svg" alt="CI status" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License" /></a>
    <a href="https://mauricloudz.github.io/harness-grill/"><img src="https://img.shields.io/badge/docs-GitHub%20Pages-orange.svg" alt="Documentation" /></a>
  </p>

  <p>
    English | <a href="./README.es.md">Español</a> | <a href="https://mauricloudz.github.io/harness-grill/">Website</a>
  </p>
</div>

---

**Harness Grill** is a portable, open-source meta-skill (`skills/harness-grill/SKILL.md` + templates + deterministic scripts) that turns any software idea—or existing repository—into a disciplined, cross-CLI **Agentic Harness** that works identically across **Google Antigravity**, **Claude Code**, and **OpenAI Codex**.

> `Reliable Agent = Model + Pre-Action Guides + Deterministic Post-Action Sensors + File-Based Memory (SSOT)`

Stop switching between AI coding tools and losing context, rules, or safety rails. Everything lives once in `AGENTS.md`, `.harness/`, and `.agents/skills/`, and thin adapters are generated automatically for every CLI.

**One agent, many skills, one independent reviewer.** Instead of a team of specialist agents to manage, the harness gives a single capable agent the project's expertise as skills it loads on demand, and keeps one read-only Senior Reviewer for an unbiased second look.

---

## Quick Install

Install globally or inside any project using the Agent Skills CLI:

```bash
npx skills add mauricloudz/harness-grill
```

Install globally across all detected agents:

```bash
npx skills add mauricloudz/harness-grill -g --agent '*'
```

Or copy `skills/harness-grill/` directly into `.agents/skills/harness-grill/` (Antigravity / Codex / open standard) or `.claude/skills/harness-grill/` (Claude Code).

Then open your project in **Antigravity**, **Claude Code**, or **Codex** and run:

> *"Use the `harness-grill` skill to grill my project idea and set up our agentic harness."*

The skill automatically conducts the interview in **your language** (English, Spanish, etc.), asking **one focused question at a time** with multiple-choice options and **`(Recommended)` first**—using native interactive selectors (`ask_question` in Antigravity, `AskUserQuestion` in Claude Code, or a clear numbered list with an open option in Codex/other CLIs) both during setup and at runtime HITL gates.

---

## How the 3-Phase Grill Works

```mermaid
flowchart LR
    P1["Phase 1: Idea Grill<br/>1 question at a time<br/>→ SPEC.md + TASKS.json"] --> G1{"Approval"}
    G1 --> P2["Phase 2: Harness Grill<br/>Domain skills + Ponytail<br/>P0/P1/P2 + Git + QA"]
    P2 --> P3["Phase 3: Audit & Autonomy<br/>Env check → AUTONOMY.md<br/>SSOT + Thin Adapters"]
    P3 --> V["smoke-test.sh + verify.sh<br/>Ready for T-001"]
```

### Phase 1 — Idea & Planning Grill (`grill-me`)
- Interviews you one question at a time on core problem, MVP vs later phases, architecture/stack, hard constraints (security, privacy, budget), critical flows, and risks.
- Produces `.harness/SPEC.md` and an atomic backlog in `.harness/TASKS.json` (`T-001`, `T-002`, ...) with owner roles, scope paths, and objective acceptance criteria.

### Phase 2 — Agnostic Harness Grill
- Picks the project's **domain skills** for the default `solo` operating model — **one agent, many skills, one independent reviewer**:
  - The main CLI session plans, implements, verifies, and merges each task itself.
  - Expertise lives in skills loaded on demand: `frontend-ui`, `backend-db`, `ai-integrations`, `e2e-verify`, plus any project-specific skill.
  - `senior-reviewer` is the only subagent, kept for isolation rather than expertise.
  - Legacy `3`/`4`/`6` role teams remain available on request (`--topology 3|4|6`).
- **Hard invariant:** `senior-reviewer` always runs in a **fresh context**, **strictly read-only**, on the **highest reasoning model tier**, outputting a JSON verdict validated against `review-verdict.schema.json`.
- Optional integration of [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) anti-bloat ladder for builders plus a `ponytail-review` pass for the Senior Reviewer.
- Configures `P0/P1/P2` review policy (configurable cycle cap before human escalation), Git branching/worktree conventions, and your QA verification pyramid.

### Phase 3 — Environment Audit, Autonomy Declaration & Materialization
- Audits the local environment (`git`, runtimes, `jq`, `gh`, installed agent CLIs, detected stack).
- Presents an explicit **Autonomy & Guardrails Contract** (`conservative`, `balanced`, or `high-local`) and writes your approved rules into `.harness/AUTONOMY.md` + `.harness/autonomy.json`.
- Materializes the SSOT + Thin Adapters structure and runs deterministic smoke tests before handing off directly to **`T-001`**.

---

## SSOT + Thin Adapters Architecture

| Layer | Files | Purpose |
| :--- | :--- | :--- |
| **SSOT (Edit Here)** | `AGENTS.md`, `.harness/{SPEC,PROGRESS,DECISIONS,TECH_DEBT,AUTONOMY}.md`, `.harness/{TASKS,autonomy}.json`, `.harness/roles/*.md` | Single source of truth for specs, backlog, handoffs, permissions, and roles |
| **Shared Skills** | `.agents/skills/<name>/SKILL.md` | Lifecycle (`task-execution`, `senior-review`, `session-handoff`, `skillify`), knowledge (`project-knowledge`, `glossary`, optional `design-system`), and optional domain skills (+ optional `ponytail`) |
| **Google Antigravity** | `.agents/hooks.json` | Native `PreToolUse` & `Stop` hooks (camelCase JSON protocol) |
| **Claude Code** | `CLAUDE.md`, `.claude/settings.json`, `.claude/agents/*.md`, `.claude/skills/` (mirror) | `@AGENTS.md` pointer, secret denylist, hooks, and subagents (`senior-reviewer` on `opus`, `disallowedTools: Edit, Write`) |
| **OpenAI Codex** | `.codex/config.toml`, `.codex/hooks.json`, `.codex/agents/*.toml` | Sandbox config, hooks, and TOML subagents (`senior-reviewer` on `sandbox_mode = "read-only"`) |
| **Cursor *(optional)*** | `.cursor/rules/00-harness.mdc`, `.cursor/rules/role-*.mdc` | Always-on SSOT pointer + glob-scoped role rules (`--adapters all`) |
| **Gemini CLI *(optional)*** | `GEMINI.md`, `.gemini/settings.json`, `.gemini/agents/*.md` | `@AGENTS.md` pointer, hooks, and `read_only: true` reviewer (`--adapters all`) |
| **Cross-Platform Engine** | `scripts/harness/{harness.py,harness.cmd,harness.ps1,*.sh}` | Zero-dependency Python 3 core + Unix `.sh` & Windows `.cmd`/`.ps1` wrappers (`guard`, `stop`, `verify`, `sync`, `validate-verdict`, `doctor`, `upgrade`, `smoke-test`) |

---

## Standalone CLI Usage (macOS, Linux & Windows)

All commands run natively on **macOS**, **Linux**, and **Windows (PowerShell / CMD / Git Bash / WSL)** using Python 3 stdlib only:

```bash
# macOS / Linux / Git Bash / WSL
bash skills/harness-grill/scripts/audit-env.sh /path/to/your-project
bash skills/harness-grill/scripts/bootstrap-harness.sh \
  --target /path/to/your-project --project my-app --topology solo --skills all \
  --autonomy balanced --max-cycles 3 --ponytail true --adapters all

cd /path/to/your-project
bash scripts/harness/doctor.sh
bash scripts/harness/smoke-test.sh
bash scripts/harness/verify.sh --fast

# Non-destructive upgrade later (preserves SPEC.md, TASKS.json, AUTONOMY.md; add --update-skills to refresh .agents/skills/)
bash skills/harness-grill/scripts/upgrade-harness.sh --target /path/to/your-project --dry-run

# Convert an existing 3/4/6-role harness to the one-agent model (roles become skills; nothing is deleted)
bash skills/harness-grill/scripts/upgrade-harness.sh --target /path/to/your-project --migrate-to-skills --dry-run
```

```powershell
# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 audit C:\path\to\your-project
.\skills\harness-grill\scripts\harness.ps1 bootstrap --target C:\path\to\your-project --project my-app --topology solo --skills all --autonomy balanced --adapters all

cd C:\path\to\your-project
.\scripts\harness\harness.ps1 doctor
.\scripts\harness\harness.ps1 smoke-test
.\scripts\harness\harness.ps1 verify --fast
```

---

## Self-Testing This Repository

```bash
# macOS / Linux
bash skills/harness-grill/scripts/smoke-test.sh --self-test

# Windows (PowerShell / CMD)
.\skills\harness-grill\scripts\harness.ps1 smoke-test --self-test
```

This bootstraps temporary sandboxes for the `solo` model and the legacy `3`, `4`, and `6` role topologies (including optional **Cursor** and **Gemini CLI** adapters) and verifies `sync` idempotency, JSON/TOML validity, Senior Reviewer read-only enforcement, Antigravity/Claude/Codex/Gemini `PreToolUse` & `Stop` protocols (Unix + PowerShell guardrails), `validate-verdict`, `doctor` drift detection, non-destructive `upgrade`, immutable migration guards, and multi-tenant RLS checks.

---

## Contributing & License

Contributions are welcome! Read [CONTRIBUTING.md](./CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md) before opening a PR.

Released under the [MIT License](./LICENSE).
