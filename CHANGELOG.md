# Changelog

All notable changes to **Harness Grill** are documented in this file.

## [0.2.1] - 2026-12-03

### Changed
- Enforced an invariant **interactive multiple-choice UX (`grill-me` style)** across `skills/harness-grill/SKILL.md`, `references/autonomy-profiles.md`, and generated project templates (`AGENTS.md.tmpl`, `task-execution/SKILL.md.tmpl`, `senior-review/SKILL.md.tmpl`, `01-orchestrator.md`, `AUTONOMY.md.tmpl`): all interviews, design decisions, review escalations, and HITL gates must ask **one question at a time** with **`(Recommended)` first** and a brief rationale, using `ask_question` in Google Antigravity, `AskUserQuestion` in Claude Code, or a clear numbered list with an open-response option in OpenAI Codex and CLIs without a native selector widget.
- Added `AskUserQuestion` to `01-orchestrator.md` `claude_tools` and extended `smoke-test.sh --self-test` to verify the interactive HITL UX invariant across freshly bootstrapped topologies and `upgrade-harness.sh --update-skills`.

## [0.2.0] - 2026-12-03

### Added
- Native **Windows** support alongside macOS and Linux via a zero-dependency Python 3 core (`scripts/harness/harness.py`) plus native `harness.cmd` (CMD) and `harness.ps1` (PowerShell) wrappers, Windows PowerShell/CMD guardrails (`Remove-Item -Recurse -Force`, `iwr | iex`, `rd /s /q`, `C:\...\.env`), and OS-aware hook generation (`--os auto|unix|windows`).
- `doctor` health diagnostic command (`doctor.sh` / `harness.ps1 doctor`) checking SSOT presence, JSON/TOML validity, Senior Reviewer read-only invariants, adapter drift detection, OS hook compatibility, executable permissions, and `PROGRESS.md` freshness (`--strict` and `--json` flags).
- Optional thin adapters for **Cursor** (`.cursor/rules/*.mdc`) and **Gemini CLI** (`GEMINI.md`, `.gemini/settings.json`, `.gemini/agents/*.md`) generated from the same `.harness/` SSOT via `--adapters all`.
- Multi-OS CI matrix running end-to-end self-tests on `ubuntu-latest`, `macos-latest`, and `windows-latest`.

### Changed
- Refactored Unix `.sh` scripts into thin wrappers delegating to `harness.py` to eliminate duplicated logic across platforms.

## [0.1.0] - 2026-12-03

### Added
- Portable 3-phase `harness-grill` meta-skill (`skills/harness-grill/SKILL.md`) installable via `npx skills add mauricloudz/harness-grill`.
- Interactive one-question-at-a-time workflow covering Phase 1 (`SPEC.md` + atomic `TASKS.json`), Phase 2 (3/4/6 role topologies, optional `DietrichGebert/ponytail`, `P0/P1/P2` review policy, Git workflow, QA pyramid), and Phase 3 (environment audit, explicit `AUTONOMY.md`, SSOT + Thin Adapters materialization).
- Multi-protocol lifecycle hooks (`guard-pretool.sh`, `check-stop.sh`) supporting Google Antigravity, Claude Code, and OpenAI Codex with destructive command blocking, `.env`/secret protection, immutable migration enforcement, remote shell pipe blocking (`curl|sh`, `base64 -d|sh`), and Git commit hygiene checks.
- Cross-CLI adapter generator (`sync-adapters.sh`) regenerating `CLAUDE.md`, `.agents/hooks.json`, `.claude/*`, and `.codex/*` idempotently from `.harness/` SSOT while enforcing a read-only Senior Reviewer invariant.
- Stack-adaptive deterministic sensor (`verify.sh`), Senior Reviewer verdict validator (`validate-verdict.sh`), non-destructive upgrader (`upgrade-harness.sh`), environment auditor (`audit-env.sh`), and end-to-end test suite (`smoke-test.sh --self-test`).
- Community documentation (`README.md`, `README.es.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, MIT `LICENSE`), GitHub issue/PR templates, least-privilege CI workflow, branding assets (`logo.svg`, `logo-paint.png`, `og-image.png`), and SEO-ready GitHub Pages site (`docs/`).
