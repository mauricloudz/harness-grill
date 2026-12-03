# Changelog

All notable changes to **Harness Grill** are documented in this file.

## [0.1.0] - 2026-12-03

### Added
- Portable 3-phase `harness-grill` meta-skill (`skills/harness-grill/SKILL.md`) installable via `npx skills add mauricloudz/harness-grill`.
- Interactive one-question-at-a-time workflow covering Phase 1 (`SPEC.md` + atomic `TASKS.json`), Phase 2 (3/4/6 role topologies, optional `DietrichGebert/ponytail`, `P0/P1/P2` review policy, Git workflow, QA pyramid), and Phase 3 (environment audit, explicit `AUTONOMY.md`, SSOT + Thin Adapters materialization).
- Multi-protocol lifecycle hooks (`guard-pretool.sh`, `check-stop.sh`) supporting Google Antigravity, Claude Code, and OpenAI Codex with destructive command blocking, `.env`/secret protection, immutable migration enforcement, remote shell pipe blocking (`curl|sh`, `base64 -d|sh`), and Git commit hygiene checks.
- Cross-CLI adapter generator (`sync-adapters.sh`) regenerating `CLAUDE.md`, `.agents/hooks.json`, `.claude/*`, and `.codex/*` idempotently from `.harness/` SSOT while enforcing a read-only Senior Reviewer invariant.
- Stack-adaptive deterministic sensor (`verify.sh`), Senior Reviewer verdict validator (`validate-verdict.sh`), non-destructive upgrader (`upgrade-harness.sh`), environment auditor (`audit-env.sh`), and end-to-end test suite (`smoke-test.sh --self-test`).
- Community documentation (`README.md`, `README.es.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, MIT `LICENSE`), GitHub issue/PR templates, least-privilege CI workflow, branding assets (`logo.svg`, `logo-paint.png`, `og-image.png`), and SEO-ready GitHub Pages site (`docs/`).
