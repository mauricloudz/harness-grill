#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PY="${HARNESS_PYTHON:-}"
if [ -z "$PY" ]; then
  for c in python3 python; do
    if command -v "$c" >/dev/null 2>&1 \
      && "$c" -c 'import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)' </dev/null >/dev/null 2>&1; then
      PY="$c"
      break
    fi
  done
fi
if [ -z "$PY" ]; then
  echo "Error: a working Python 3 is required to run Harness Grill scripts (set HARNESS_PYTHON to override)." >&2
  exit 1
fi
exec "$PY" "$SCRIPT_DIR/harness.py" validate-verdict "$@"
