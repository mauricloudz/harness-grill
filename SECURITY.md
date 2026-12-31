# Security Policy

## Scope

Harness Grill ships an executable Python 3 engine (`skills/harness-grill/scripts/harness.py`) and thin launchers (`*.sh`, `harness.cmd`, `harness.ps1`). They run as deterministic lifecycle hooks (`PreToolUse`, `Stop`) and verification sensors across Google Antigravity, Claude Code, and OpenAI Codex.

Security issues in scope include:
- Command or file-path guardrail bypasses in the guard (`harness.py guard` and its launchers)
- A launcher that lets a tool call through when Python is missing or the guard fails
- Shell injection or unsafe quoting in the engine or any launcher
- A changed third-party skill that `skill-lock verify` reports as unchanged
- Accidental secret exposure or privilege escalation in generated CLI adapter configs

## Reporting a Vulnerability

Please **do not** open a public issue for an unpatched security vulnerability.

Instead:
1. Use GitHub's private **Security Advisories** feature under this repository's **Security → Advisories → Report a vulnerability** tab.
2. Include the affected script/file, minimal reproduction payload or command, and impact summary.

You can expect an acknowledgment within 72 hours and a coordinated fix release once verified.

## Hardening Defaults

- The guard reads `.harness/autonomy.json` and denies destructive commands, secret paths (`.env*`, `*.pem`, `*.key`), remote shell pipe execution (`curl | sh`, `wget | bash`), and AI co-authorship trailers when they are disabled.
- The guard fails closed: a tool call is blocked when Python 3 is missing, `HARNESS_PYTHON` is unusable, or the guard exits with an unexpected code. The `Stop` hook is the exception: without Python it warns and lets the agent stop.
- The guard is a policy check, not a sandbox: it only sees the tool calls that each CLI sends to its hooks.
- GitHub Pages (`docs/`) ships zero third-party scripts, enforces HTTPS/HSTS, and declares a strict Content Security Policy (`default-src 'self'`).
