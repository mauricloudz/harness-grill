#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if command -v python3 >/dev/null 2>&1; then
  exec python3 "$SCRIPT_DIR/harness.py" validate-verdict "$@"
elif command -v python >/dev/null 2>&1; then
  exec python "$SCRIPT_DIR/harness.py" validate-verdict "$@"
fi
echo "Error: python3 is required to run Harness Grill scripts." >&2
exit 1
