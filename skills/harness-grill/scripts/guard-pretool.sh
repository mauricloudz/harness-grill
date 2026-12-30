#!/usr/bin/env bash
set -euo pipefail
# A launcher error must block too: any exit code other than 0 or 2 is non-blocking for the host.
trap 'rc=$?; if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then exit 2; fi' EXIT
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# HARNESS_PYTHON is a path (spaces allowed) or a command with arguments ("py -3"). Without it, use the first
# command that really runs Python 3; on Windows `python3` can be the Microsoft Store stub, so it goes last.
PY=()
hp="${HARNESS_PYTHON:-}"
if [ -n "$hp" ]; then
  hp="${hp//\"/}"
  if [ -f "$hp" ]; then
    PY=("$hp")
  else
    set -f
    # shellcheck disable=SC2206
    PY=($hp)
    set +f
    if [ ${#PY[@]} -gt 0 ] && ! command -v "${PY[0]}" >/dev/null 2>&1; then
      PY=()
    fi
  fi
else
  case "${OSTYPE:-}" in
    msys* | cygwin* | win32*) candidates=(python "py -3" python3) ;;
    *) candidates=(python3 python "py -3") ;;
  esac
  for c in "${candidates[@]}"; do
    # shellcheck disable=SC2086
    if $c -c 'import sys; raise SystemExit(0 if sys.version_info[0] == 3 else 1)' </dev/null >/dev/null 2>&1; then
      # shellcheck disable=SC2206
      PY=($c)
      break
    fi
  done
fi
if [ ${#PY[@]} -eq 0 ]; then
  hint="set HARNESS_PYTHON to override"
  if [ -n "${HARNESS_PYTHON:-}" ]; then hint="HARNESS_PYTHON is set but unusable: '$HARNESS_PYTHON'"; fi
  echo "Blocked: no working Python 3 found to evaluate Harness Grill guardrails ($hint)." >&2
  echo "Blocked by Harness Grill: no working Python 3 found to evaluate guardrails."
  exit 2
fi
# Never exec: the guard must only ever exit 0 (allow) or 2 (block). Any other exit
# code (e.g. the Windows Store python stub exiting 49) is a hook error that hosts
# treat as non-blocking, so convert it into a block.
rc=0
"${PY[@]}" "$SCRIPT_DIR/harness.py" guard "$@" || rc=$?
if [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ]; then
  exit "$rc"
fi
echo "Blocked: the Harness Grill guard failed with exit code $rc (interpreter: ${PY[*]}); failing closed." >&2
echo "Blocked by Harness Grill: guard failed with exit code $rc; failing closed."
exit 2
