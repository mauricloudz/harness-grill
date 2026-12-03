#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if command -v python3 >/dev/null 2>&1; then
  exec python3 "$SCRIPT_DIR/harness.py" stop "$@"
elif command -v python >/dev/null 2>&1; then
  exec python "$SCRIPT_DIR/harness.py" stop "$@"
fi
exit 0
