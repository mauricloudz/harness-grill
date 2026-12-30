#!/usr/bin/env bash
set -euo pipefail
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
  echo "Error: a working Python 3 is required to run Harness Grill scripts ($hint)." >&2
  exit 1
fi
exec "${PY[@]}" "$SCRIPT_DIR/harness.py" validate-verdict "$@"
