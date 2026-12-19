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
  echo "Blocked: no working Python 3 found to evaluate Harness Grill guardrails (set HARNESS_PYTHON to override)." >&2
  echo "Blocked by Harness Grill: no working Python 3 found to evaluate guardrails."
  exit 2
fi
# Never exec: the guard must only ever exit 0 (allow) or 2 (block). Any other exit
# code (e.g. the Windows Store python stub exiting 49) is a hook error that hosts
# treat as non-blocking, so convert it into a block.
rc=0
"$PY" "$SCRIPT_DIR/harness.py" guard "$@" || rc=$?
if [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ]; then
  exit "$rc"
fi
echo "Blocked: the Harness Grill guard failed with exit code $rc (interpreter: $PY); failing closed." >&2
echo "Blocked by Harness Grill: guard failed with exit code $rc; failing closed."
exit 2
