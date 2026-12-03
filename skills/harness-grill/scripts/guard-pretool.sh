#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if command -v python3 >/dev/null 2>&1; then
  exec python3 "$SCRIPT_DIR/harness.py" guard "$@"
elif command -v python >/dev/null 2>&1; then
  exec python "$SCRIPT_DIR/harness.py" guard "$@"
fi
echo "Blocked: python3 is required to evaluate Harness Grill guardrails." >&2
exit 2
