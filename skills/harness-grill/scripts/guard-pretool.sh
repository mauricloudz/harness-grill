#!/usr/bin/env bash
set -euo pipefail

# Multi-protocol PreToolUse guardrail for Google Antigravity, Claude Code, and OpenAI Codex.
# Reads JSON payload from stdin, evaluates .harness/autonomy.json rules, and responds in the
# host CLI's native protocol.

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
  # Minimal POSIX fail-safe when python3 is missing
  RAW_INPUT="$(cat || true)"
  if printf "%s" "$RAW_INPUT" | grep -Eiq '(rm[[:space:]]+-rf[[:space:]]+(/|~|\*|\.git)|git[[:space:]]+push.*(--force|-f)|git[[:space:]]+reset[[:space:]]+--hard|drop[[:space:]]+(table|database)|truncate[[:space:]]+table)'; then
    if [ "$HOST_OVERRIDE" = "antigravity" ]; then
      printf '{"decision":"deny","reason":"Blocked destructive command by Harness Grill guard."}\n'
      exit 0
    fi
    echo "Blocked destructive command by Harness Grill guard." >&2
    exit 2
  fi
  if [ "$HOST_OVERRIDE" = "antigravity" ]; then
    printf '{"decision":"allow"}\n'
  fi
  exit 0
fi

export HARNESS_GUARD_HOST="$HOST_OVERRIDE"
export HARNESS_SCRIPT_DIR="$SCRIPT_DIR"

python3 -c '
import json
import os
import re
import subprocess
import sys
from pathlib import Path

raw = sys.stdin.read().strip()
try:
    payload = json.loads(raw) if raw else {}
except json.JSONDecodeError:
    payload = {}

# 1. Detect host protocol
host = os.environ.get("HARNESS_GUARD_HOST", "").strip().lower()
if host not in ("antigravity", "claude", "codex"):
    if "toolCall" in payload or "hookEventName" in payload:
        host = "antigravity"
    elif os.environ.get("CLAUDE_PROJECT_DIR") or os.environ.get("CLAUDE_CODE"):
        host = "claude"
    else:
        host = "codex"


def emit(decision: str, reason: str = "") -> None:
    if host == "antigravity":
        out = {"decision": decision}
        if reason:
            out["reason"] = reason
        print(json.dumps(out))
        sys.exit(0)
    elif host == "claude":
        if decision in ("deny", "ask"):
            out = {
                "hookSpecificOutput": {
                    "hookEventName": "PreToolUse",
                    "permissionDecision": decision,
                    "permissionDecisionReason": reason or f"Policy decision: {decision}",
                }
            }
            print(json.dumps(out))
        sys.exit(0)
    else:
        # Codex: exit 2 + stderr blocks tool execution; exit 0 allows
        if decision == "deny":
            sys.stderr.write(f"Blocked by Harness Grill: {reason}\n")
            sys.exit(2)
        if decision == "ask":
            sys.stderr.write(f"HITL approval required by Harness Grill: {reason}\n")
            sys.exit(2)
        sys.exit(0)


# 2. Resolve repository root & load autonomy.json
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
    repo_root = Path.cwd()

DEFAULT_POLICY = {
    "profile": "balanced",
    "protect_committed_migrations": True,
    "deny_command_patterns": [
        r"(^|[;&|\s])rm\s+-[a-zA-Z]*r[a-zA-Z]*f\s+(/|~|/\*|\.git)(\s|$)",
        r"(^|[;&|\s])rm\s+-[a-zA-Z]*f[a-zA-Z]*r\s+(/|~|/\*|\.git)(\s|$)",
        r"git\s+push([^;&|]*)\s(--force|-f)(\s|$)",
        r"git\s+reset\s+--hard",
        r"git\s+clean\s+-[a-zA-Z]*f[a-zA-Z]*d[a-zA-Z]*x",
        r"(^|[\s\"\x27;])DROP\s+(TABLE|DATABASE|SCHEMA)([\s\"\x27;]|$)",
        r"(^|[\s\"\x27;])TRUNCATE\s+(TABLE\s+)?[a-zA-Z0-9_.\"`]+",
        r"supabase\s+db\s+reset([^;&|]*)--linked",
        r"(curl|wget)[^;&|]*\|\s*(sh|bash|zsh)(\s|$)",
        r"base64\s+(-d|-D|--decode)[^;&|]*\|\s*(sh|bash|zsh)(\s|$)",
    ],
    "ask_command_patterns": [
        r"git\s+push(\s|$)",
        r"supabase\s+db\s+push",
        r"(npm|pnpm|yarn|bun)\s+(install|add)(\s|$)",
        r"(pip|pip3|uv\s+pip)\s+install(\s|$)",
    ],
    "deny_file_patterns": [
        r"(^|/)\.env$",
        r"(^|/)\.env\.(local|development|staging|production)(\..+)?$",
        r"\.pem$",
        r"\.key$",
        r"(^|/)id_(rsa|ed25519)$",
    ],
    "allow_file_patterns": [
        r"(^|/)\.env\.(example|sample|template)$",
    ],
}

policy = dict(DEFAULT_POLICY)
policy_path = repo_root / ".harness" / "autonomy.json"
if policy_path.is_file():
    try:
        loaded = json.loads(policy_path.read_text(encoding="utf-8"))
        if isinstance(loaded, dict):
            policy.update(loaded)
    except Exception:
        pass


def convert_posix_classes(pat: str) -> str:
    return pat.replace("[:space:]", r"\s")


# 3. Extract tool name, command, and target file path across host schemas
tool_name = ""
command = ""
file_paths = []

if isinstance(payload.get("toolCall"), dict):
    tc = payload["toolCall"]
    tool_name = str(tc.get("name", ""))
    args = tc.get("args") or {}
    if isinstance(args, dict):
        for k in ("CommandLine", "command", "cmd"):
            if isinstance(args.get(k), str):
                command = args[k]
                break
        for k in ("Path", "TargetFile", "file_path", "path", "AbsolutePath"):
            if isinstance(args.get(k), str) and args[k]:
                file_paths.append(args[k])
else:
    tool_name = str(payload.get("tool_name") or payload.get("toolName") or "")
    tinput = payload.get("tool_input") or payload.get("toolInput") or {}
    if isinstance(tinput, dict):
        for k in ("command", "CommandLine", "cmd"):
            if isinstance(tinput.get(k), str):
                command = tinput[k]
                break
        for k in ("file_path", "path", "Path", "TargetFile"):
            if isinstance(tinput.get(k), str) and tinput[k]:
                file_paths.append(tinput[k])

deny_file_res = [re.compile(convert_posix_classes(p), re.IGNORECASE) for p in policy.get("deny_file_patterns", [])]
allow_file_res = [re.compile(convert_posix_classes(p), re.IGNORECASE) for p in policy.get("allow_file_patterns", [])]


def is_secret_path(p: str) -> bool:
    norm = p.replace("\\", "/").strip().strip("\x27\"")
    if not norm:
        return False
    for rx in allow_file_res:
        if rx.search(norm):
            return False
    for rx in deny_file_res:
        if rx.search(norm):
            return True
    return False


# 4. File-level secret checks
for fp in file_paths:
    if is_secret_path(fp):
        emit("deny", f"Access to secret file \x27{fp}\x27 is blocked by .harness/AUTONOMY.md (use .env.example instead).")

# 5. Immutable migration guard for write/edit tools
write_tool_names = {"write_file", "edit_file", "write_to_file", "replace_file_content", "multi_replace_file_content", "edit", "write"}
if policy.get("protect_committed_migrations", True) and tool_name.lower() in write_tool_names:
    for fp in file_paths:
        norm = fp.replace("\\", "/")
        if re.search(r"(^|/)(supabase/)?migrations/[^/]+\.sql$", norm, re.IGNORECASE):
            try:
                abs_fp = Path(fp)
                if not abs_fp.is_absolute():
                    abs_fp = (repo_root / fp).resolve()
                else:
                    abs_fp = abs_fp.resolve()
                rel = str(abs_fp.relative_to(repo_root.resolve())).replace("\\", "/")
                res = subprocess.run(
                    ["git", "-C", str(repo_root), "ls-tree", "--name-only", "main", "--", rel],
                    capture_output=True,
                    text=True,
                    check=False,
                )
                if res.returncode == 0 and res.stdout.strip():
                    emit(
                        "deny",
                        f"Migration \x27{rel}\x27 is already committed on main and immutable. Create a new forward migration instead.",
                    )
            except Exception:
                pass

# 6. Shell command checks
if command:
    for token in re.split(r"[\s;&|<>()=]+", command):
        clean_tok = token.strip("\x27\"")
        if is_secret_path(clean_tok):
            emit("deny", f"Shell access to secret file \x27{clean_tok}\x27 is blocked by .harness/AUTONOMY.md.")

    for pat in policy.get("deny_command_patterns", []):
        rx = re.compile(convert_posix_classes(pat), re.IGNORECASE)
        if rx.search(command):
            emit("deny", f"Destructive command blocked by .harness/AUTONOMY.md policy (matched \x27{pat}\x27).")

    # Git commit policy checks (no AI co-authorship trailers & Conventional Commits)
    if re.search(r"(^|[;&|\s])git\s+commit(\s|$)", command):
        git_policy = policy.get("git_policy") or {}
        if git_policy.get("allow_ai_coauthorship") is False:
            if re.search(
                r"(co-authored-by\s*:.*(claude|anthropic|openai|codex|copilot|gemini|antigravity|cursor|aider|devin|bot|ai\b|noreply@anthropic\.com)|generated\s+(with|by)\s+(claude|codex|antigravity|ai))",
                command,
                re.IGNORECASE | re.DOTALL,
            ):
                emit("deny", "AI co-authorship trailers are disabled by .harness/autonomy.json (git_policy.allow_ai_coauthorship=false).")

        if git_policy.get("conventional_commits") is True:
            m_msg = re.search(r"(?:^|\s)-m\s+(?:\"([^\"]+)\"|\x27([^\x27]+)\x27)", command)
            if m_msg:
                raw_msg = (m_msg.group(1) or m_msg.group(2) or "").replace("\\n", "\n")
                first_line = raw_msg.splitlines()[0].strip() if raw_msg else ""
                if first_line and not re.match(
                    r"^(feat|fix|chore|docs|refactor|test|ci|build|perf|style|revert)(\([a-zA-Z0-9._/-]+\))?!?: .+",
                    first_line,
                ):
                    emit(
                        "deny",
                        f"Commit message \x27{first_line}\x27 must follow Conventional Commits (e.g. \x27feat: add endpoint\x27).",
                    )

    for pat in policy.get("ask_command_patterns", []):
        rx = re.compile(convert_posix_classes(pat), re.IGNORECASE)
        if rx.search(command):
            emit("ask", f"Command requires Human-in-the-Loop approval per .harness/AUTONOMY.md: {command}")

emit("allow")
'
