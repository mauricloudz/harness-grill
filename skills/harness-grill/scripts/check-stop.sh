#!/usr/bin/env bash
set -euo pipefail

# Multi-protocol Stop hook for Google Antigravity, Claude Code, and OpenAI Codex.
# Prevents premature handoff when code changed without updating .harness/PROGRESS.md,
# while guaranteeing zero infinite loops via continuationActive / stop_hook_active checks.

HOST_OVERRIDE=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --host)
      HOST_OVERRIDE="${2:-}"
      shift 2
      ;;
    --host=*)
      HOST_OVERRIDE="${1#*=}"
      shift
      ;;
    *)
      shift
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  if [ "$HOST_OVERRIDE" = "antigravity" ]; then
    printf '{}\n'
  fi
  exit 0
fi

export HARNESS_STOP_HOST="$HOST_OVERRIDE"
export HARNESS_SCRIPT_DIR="$SCRIPT_DIR"

python3 -c '
import json
import os
import subprocess
import sys
from pathlib import Path

raw = sys.stdin.read().strip()
try:
    payload = json.loads(raw) if raw else {}
except json.JSONDecodeError:
    payload = {}

host = os.environ.get("HARNESS_STOP_HOST", "").strip().lower()
if host not in ("antigravity", "claude", "codex"):
    if "continuationActive" in payload or "terminationReason" in payload or "hookEventName" in payload:
        host = "antigravity"
    elif os.environ.get("CLAUDE_PROJECT_DIR") or os.environ.get("CLAUDE_CODE"):
        host = "claude"
    else:
        host = "codex"


def allow_stop(warning: str = "") -> None:
    if warning:
        sys.stderr.write(f"[harness-grill] {warning}\n")
    if host == "antigravity":
        print("{}")
    sys.exit(0)


def block_stop(reason: str) -> None:
    if host == "antigravity":
        print(json.dumps({"decision": "continue", "reason": reason}))
        sys.exit(0)
    elif host == "claude":
        print(json.dumps({"decision": "block", "reason": reason}))
        sys.exit(0)
    else:
        sys.stderr.write(f"[harness-grill] {reason}\n")
        sys.exit(2)


# Loop-prevention and non-normal termination guards
if payload.get("continuationActive") is True or payload.get("stop_hook_active") is True:
    allow_stop()
term_reason = str(payload.get("terminationReason", ""))
if term_reason and term_reason not in ("NO_TOOL_CALL", ""):
    allow_stop()

# Resolve repo root
script_dir = Path(os.environ.get("HARNESS_SCRIPT_DIR", ".")).resolve()
candidates = []
if isinstance(payload.get("cwd"), str) and payload["cwd"]:
    candidates.append(Path(payload["cwd"]))
if os.environ.get("CLAUDE_PROJECT_DIR"):
    candidates.append(Path(os.environ["CLAUDE_PROJECT_DIR"]))
candidates.append(script_dir.parent.parent)
candidates.append(Path.cwd())

repo_root = None
for cand in candidates:
    try:
        cur = cand.resolve()
    except OSError:
        continue
    for parent in [cur, *cur.parents]:
        if (parent / ".harness" / "autonomy.json").is_file() or (parent / ".git").exists():
            repo_root = parent
            break
    if repo_root is not None:
        break
if repo_root is None:
    allow_stop()

mode = "warn"
policy_path = repo_root / ".harness" / "autonomy.json"
if policy_path.is_file():
    try:
        loaded = json.loads(policy_path.read_text(encoding="utf-8"))
        mode = str(loaded.get("stop_hook_mode", "warn")).lower()
    except Exception:
        pass

if mode == "off":
    allow_stop()

res = subprocess.run(
    ["git", "-C", str(repo_root), "status", "--porcelain"],
    capture_output=True,
    text=True,
    check=False,
)
if res.returncode != 0:
    allow_stop()

changed_files = []
for line in res.stdout.splitlines():
    if len(line) < 4:
        continue
    path_part = line[3:].strip()
    if " -> " in path_part:
        path_part = path_part.split(" -> ", 1)[1].strip()
    changed_files.append(path_part)

if not changed_files:
    allow_stop()

non_harness_changes = [f for f in changed_files if not f.startswith(".harness/")]
progress_updated = any(f == ".harness/PROGRESS.md" for f in changed_files)

if non_harness_changes and not progress_updated:
    msg = (
        f"Detected {len(non_harness_changes)} modified path(s) outside .harness/ without an update "
        "to .harness/PROGRESS.md. Update .harness/PROGRESS.md (and run verify.sh) before handoff."
    )
    if mode == "block":
        block_stop(msg)
    else:
        allow_stop(msg)

allow_stop()
'
