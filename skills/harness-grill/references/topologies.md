# Role Topologies & Cross-CLI Model Mapping

Every Harness Grill topology follows **least privilege** and enforces one hard invariant:

> **Invariant:** The **Senior Reviewer** always executes in a **fresh context**, with **read-only permissions** (no file edits/writes), using the **highest reasoning model tier** on each CLI.

---

## Default: `solo` — One Agent, Many Skills

`--topology solo` (default). The main CLI session plans, implements, verifies, and merges every task itself. Expertise comes from **project skills** in `.agents/skills/`, loaded on demand by their `description`; it never comes from extra agents.

| Piece | What it is | Why |
| :--- | :--- | :--- |
| Main agent | The CLI session, guided by `AGENTS.md` + `task-execution` | One general agent already covers every domain; fewer handoffs, no lost context |
| Core skills | `task-execution`, `senior-review`, `session-handoff` | Lifecycle runbooks |
| Domain skills (`--skills`) | `frontend-ui`, `backend-db`, `ai-integrations`, `e2e-verify`, plus any project-specific skill; optional project-owned `design-system` and `deploy-verify` | Project expertise, loaded only when relevant |
| `senior-reviewer` | The **only** subagent (`.harness/roles/06-senior-reviewer.md`) | Isolation: fresh context, read-only, highest reasoning tier |

Rules of thumb:
- New expertise → add or improve a **skill**. A new agent is justified only by isolation needs (separate context or stricter permissions), never by domain.
- Write boundaries come from each task's `scope_paths` in `.harness/TASKS.json` and the `PreToolUse` guard, not from per-role agents.
- Parallelism → several sessions of the same agent in separate `git worktree`s on tasks with disjoint `scope_paths`.
- Broad searches → a temporary built-in read-only search helper is fine: it answers in 15 lines or fewer with exact paths and lines, never edits, and the main agent reads the decisive files itself. It is not a role and no file defines it.
- Two failed attempts at the same fix → stop patching, write down what is known, re-read the evidence, then change approach, use a stronger model tier or ask. Do not spend a stronger tier on routine search.

---

## Legacy Multi-Role Presets (Opt-In)

Offer these only when the user explicitly wants a team of specialist subagents. They add an `orchestrator` that delegates each task to an `owner_role`, at the cost of more handoffs and more instructions to maintain.

### 1. Lean — 3 Roles
Best for CLIs, SDKs, libraries, microservices, and solo prototypes.

| Role | Ownership | Write Scope |
| :--- | :--- | :--- |
| `orchestrator` | Reads `PROGRESS.md` + `TASKS.json`, creates branches, delegates, enforces cycle cap, merges | `.harness/*`, Git ops |
| `builder` | Implements application code and unit tests for the assigned `T-XXX` | Project source & tests |
| `senior-reviewer` | Audits diff against `SPEC.md`, security, edge cases, and bloat (`P0/P1/P2`) | **Read-only** |

### 2. Balanced — 4 Roles
Best for web apps, dashboards, and APIs that need dedicated E2E / browser verification.

| Role | Ownership | Write Scope |
| :--- | :--- | :--- |
| `orchestrator` | Planning, branching/worktrees, delegation, merges, handoff | `.harness/*`, Git ops |
| `builder` | Full-stack feature implementation for `T-XXX` | `src/`, `app/`, `lib/` |
| `qa-browser` | Runs `verify.sh`, writes/executes automated & browser E2E checks | `tests/`, `e2e/` |
| `senior-reviewer` | Fresh-context read-only audit + structured verdict | **Read-only** |

### 3. Specialist Team — 6 Roles
Best for multi-tenant SaaS, AI apps, realtime UIs, and database/RLS-heavy systems.

| Role | Ownership | Write Scope |
| :--- | :--- | :--- |
| `orchestrator` | Coordination, Git branches/worktrees, review loop cap, merge & handoff | `.harness/*`, Git ops |
| `frontend-ui` | UI routes, components, styling, accessibility, client performance | `src/app/`, `src/components/`, `src/styles/` |
| `backend-db` | Schema, migrations, RLS/auth policies, API routes, business invariants | `supabase/`, `migrations/`, `src/lib/db/`, `src/app/api/` |
| `ai-integrations` | LLM SDK abstraction, grounding, prompt caching, webhooks, messaging | `src/lib/ai/`, `src/lib/integrations/` |
| `qa-browser` | Deterministic verification, unit/integration tests, real-browser E2E | `tests/`, `e2e/` |
| `senior-reviewer` | Fresh-context read-only security, spec, domain & anti-bloat audit | **Read-only** |

---

## Cross-CLI Model & Sandbox Mapping

`scripts/harness/sync-adapters.sh` reads YAML frontmatter from `.harness/roles/*.md` and renders equivalent configurations across all three CLIs:

| Role Tier | Google Antigravity | Claude Code (`.claude/agents/*.md`) | OpenAI Codex (`.codex/agents/*.toml`) |
| :--- | :--- | :--- | :--- |
| **Orchestrator** | `inherit` (main session) | Main session (`sonnet` / default) | Default profile (`reasoning_effort = "medium"`) |
| **Builder / Specialist** | `inherit` | `model: sonnet` | `model_reasoning_effort = "high"`, `sandbox_mode = "workspace-write"` |
| **QA / Browser** | `flash` (browser) / `inherit` (tests) | `model: sonnet` | `model_reasoning_effort = "medium"`, `sandbox_mode = "workspace-write"` |
| **Senior Reviewer** | `pro` / highest reasoning (read-only) | `model: opus`, `disallowedTools: Edit, Write, NotebookEdit` | `model_reasoning_effort = "high"` (or `"xhigh"`/`"max"` if supported), `sandbox_mode = "read-only"` |

---

## Role Frontmatter Contract (`.harness/roles/*.md`)

Each role file in `.harness/roles/` starts with YAML frontmatter parsed by `sync-adapters.sh`:

```yaml
---
id: senior-reviewer
name: Senior Reviewer
description: Fresh-context read-only code and security auditor issuing P0/P1/P2 verdicts.
access: read-only
claude_model: opus
claude_tools: Read, Grep, Glob, Bash
claude_disallowed_tools: Edit, Write, NotebookEdit
codex_reasoning: high
codex_sandbox: read-only
antigravity_model: pro
write_paths: []
---
```
