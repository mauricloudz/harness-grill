# Security Policy

## Scope

Harness Grill ships executable shell scripts (`skills/harness-grill/scripts/*.sh`) designed to run as deterministic lifecycle hooks (`PreToolUse`, `Stop`) and verification sensors across Google Antigravity, Claude Code, and OpenAI Codex.

Security issues in scope include:
- Command or file-path guardrail bypasses in `guard-pretool.sh`
- Shell injection or unsafe quoting in `sync-adapters.sh`, `bootstrap-harness.sh`, `verify.sh`, or `check-stop.sh`
- Accidental secret exposure or privilege escalation in generated CLI adapter configs

## Reporting a Vulnerability

Please **do not** open a public issue for an unpatched security vulnerability.

Instead:
1. Use GitHub's private **Security Advisories** feature under this repository's **Security → Advisories → Report a vulnerability** tab.
2. Include the affected script/file, minimal reproduction payload or command, and impact summary.

You can expect an acknowledgment within 72 hours and a coordinated fix release once verified.

## Hardening Defaults

- All hooks read `.harness/autonomy.json` and fail-closed on destructive commands, secret paths (`.env*`, `*.pem`, `*.key`), remote shell pipe execution (`curl | sh`, `wget | bash`), and unauthorized AI co-authorship trailers when disabled.
- GitHub Pages (`docs/`) ships zero third-party scripts, enforces HTTPS/HSTS, and declares a strict Content Security Policy (`default-src 'self'`).
