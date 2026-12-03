#!/usr/bin/env bash
set -euo pipefail

# Deterministic validator for Senior Reviewer verdicts (.harness/contracts/review-verdict.schema.json).
# Reads raw JSON or a ```json ... ``` fenced block from a file path or stdin.
#
# Exit codes:
#   0 = Valid verdict, safe to proceed (APPROVE or CHANGES_REQUESTED within cycle cap)
#   1 = Invalid JSON / schema mismatch / broken invariant (e.g., APPROVE with P0/P1 or failed check)
#   3 = Valid verdict requiring mandatory Human Escalation (BLOCKED or cycle >= max_cycles with CHANGES_REQUESTED)

MAX_CYCLES=""
INPUT_FILE=""

usage() {
  cat <<'EOF'
Usage: validate-verdict.sh [--max-cycles N] [verdict.json | -]

Validates a Senior Reviewer JSON verdict against Harness Grill invariants.
Reads from stdin when no file argument (or '-') is provided.

Exit codes:
  0  Valid verdict within normal workflow
  1  Invalid JSON, schema violation, or broken review invariant
  3  Mandatory human escalation (BLOCKED or max review cycles reached)
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --max-cycles)
      MAX_CYCLES="${2:-}"
      shift 2
      ;;
    --max-cycles=*)
      MAX_CYCLES="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -)
      INPUT_FILE="-"
      shift
      ;;
    *)
      INPUT_FILE="$1"
      shift
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required to run validate-verdict.sh." >&2
  exit 1
fi

export HARNESS_VERDICT_MAX_CYCLES="$MAX_CYCLES"
export HARNESS_VERDICT_FILE="$INPUT_FILE"
export HARNESS_SCRIPT_DIR="$SCRIPT_DIR"

python3 -c '
import json
import os
import re
import sys
from pathlib import Path

input_file = os.environ.get("HARNESS_VERDICT_FILE", "")
if input_file and input_file != "-":
    p = Path(input_file)
    if not p.is_file():
        sys.stderr.write(f"Error: verdict file not found: {input_file}\n")
        sys.exit(1)
    raw = p.read_text(encoding="utf-8")
else:
    raw = sys.stdin.read()

raw = raw.strip()
if not raw:
    sys.stderr.write("Error: empty reviewer verdict input.\n")
    sys.exit(1)

# Extract fenced ```json ... ``` block if reviewer wrapped output in markdown
fenced = re.search(r"```(?:json)?\s*\n(.*?)\n```", raw, flags=re.DOTALL | re.IGNORECASE)
candidate = fenced.group(1).strip() if fenced else raw

try:
    verdict = json.loads(candidate)
except json.JSONDecodeError as exc:
    sys.stderr.write(f"Error: invalid JSON in reviewer verdict: {exc}\n")
    sys.exit(1)

if not isinstance(verdict, dict):
    sys.stderr.write("Error: verdict root must be a JSON object.\n")
    sys.exit(1)

# Resolve max_cycles from flag or .harness/TASKS.json (default 3)
max_cycles = 3
env_max = os.environ.get("HARNESS_VERDICT_MAX_CYCLES", "").strip()
if env_max:
    if not env_max.isdigit() or int(env_max) < 1:
        sys.stderr.write(f"Error: --max-cycles must be a positive integer (got {env_max!r}).\n")
        sys.exit(1)
    max_cycles = int(env_max)
else:
    script_dir = Path(os.environ.get("HARNESS_SCRIPT_DIR", ".")).resolve()
    for base in (Path.cwd(), script_dir.parent.parent):
        tasks_file = base / ".harness" / "TASKS.json"
        if tasks_file.is_file():
            try:
                t = json.loads(tasks_file.read_text(encoding="utf-8"))
                mc = int(t.get("max_review_cycles", 3))
                if mc >= 1:
                    max_cycles = mc
            except Exception:
                pass
            break

errors = []
allowed_top = {"task_id", "cycle", "verdict", "checks", "findings", "summary"}
missing_top = allowed_top - set(verdict.keys())
extra_top = set(verdict.keys()) - allowed_top
if missing_top:
    errors.append(f"Missing required field(s): {sorted(missing_top)}")
if extra_top:
    errors.append(f"Unexpected top-level field(s): {sorted(extra_top)}")

task_id = verdict.get("task_id")
if not isinstance(task_id, str) or not re.match(r"^T-[0-9]{3,}$", task_id):
    errors.append(f"Invalid task_id (expected T-XXX): {task_id!r}")

cycle = verdict.get("cycle")
if not isinstance(cycle, int) or isinstance(cycle, bool) or cycle < 1:
    errors.append(f"Invalid cycle (expected integer >= 1): {cycle!r}")

decision = verdict.get("verdict")
if decision not in ("APPROVE", "CHANGES_REQUESTED", "BLOCKED"):
    errors.append(f"Invalid verdict enum: {decision!r}")

summary = verdict.get("summary")
if not isinstance(summary, str) or not summary.strip():
    errors.append("summary must be a non-empty string")

required_checks = {
    "acceptance_criteria",
    "security_and_boundaries",
    "error_handling_and_edge_cases",
    "ponytail_simplicity",
}
checks = verdict.get("checks")
failed_checks = []
if not isinstance(checks, dict):
    errors.append("checks must be an object")
else:
    missing_checks = required_checks - set(checks.keys())
    if missing_checks:
        errors.append(f"Missing required check(s): {sorted(missing_checks)}")
    for k, v in checks.items():
        if v not in ("pass", "fail", "n/a"):
            errors.append(f"Invalid check value for {k!r}: {v!r}")
        elif v == "fail":
            failed_checks.append(k)

findings = verdict.get("findings")
p0_count = 0
p1_count = 0
p2_count = 0
allowed_finding_keys = {"severity", "file", "line", "issue", "recommendation"}
if not isinstance(findings, list):
    errors.append("findings must be an array")
else:
    for idx, f in enumerate(findings):
        if not isinstance(f, dict):
            errors.append(f"findings[{idx}] must be an object")
            continue
        extra_f = set(f.keys()) - allowed_finding_keys
        if extra_f:
            errors.append(f"findings[{idx}] has unexpected field(s): {sorted(extra_f)}")
        for req_k in ("severity", "file", "issue", "recommendation"):
            if not isinstance(f.get(req_k), str) or not f[req_k].strip():
                errors.append(f"findings[{idx}].{req_k} must be a non-empty string")
        if "line" in f and (not isinstance(f["line"], int) or isinstance(f["line"], bool) or f["line"] < 1):
            errors.append(f"findings[{idx}].line must be an integer >= 1")
        sev = f.get("severity")
        if sev == "P0":
            p0_count += 1
        elif sev == "P1":
            p1_count += 1
        elif sev == "P2":
            p2_count += 1
        else:
            errors.append(f"findings[{idx}].severity must be P0, P1, or P2 (got {sev!r})")

# Hard quality invariants
if not errors:
    if decision == "APPROVE":
        if p0_count > 0 or p1_count > 0:
            errors.append(
                f"Invariant violation: APPROVE is forbidden with blocking findings (P0={p0_count}, P1={p1_count})."
            )
        if failed_checks:
            errors.append(
                f"Invariant violation: APPROVE is forbidden with failed check(s): {failed_checks}."
            )
    elif decision == "CHANGES_REQUESTED":
        if p0_count == 0 and p1_count == 0:
            errors.append(
                "Invariant violation: CHANGES_REQUESTED must include at least one P0 or P1 finding."
            )

if errors:
    for e in errors:
        sys.stderr.write(f"INVALID VERDICT: {e}\n")
    sys.exit(1)

if decision == "BLOCKED":
    print(f"ESCALATE: {task_id} cycle {cycle} returned BLOCKED (P0={p0_count}, P1={p1_count}, P2={p2_count}). Human intervention required.")
    sys.exit(3)

if decision == "CHANGES_REQUESTED" and cycle >= max_cycles:
    print(f"ESCALATE: {task_id} reached max review cycles ({cycle}/{max_cycles}) with unresolved blockers (P0={p0_count}, P1={p1_count}). Human intervention required.")
    sys.exit(3)

print(f"VALID VERDICT: {task_id} cycle {cycle}/{max_cycles} -> {decision} (P0={p0_count}, P1={p1_count}, P2={p2_count})")
sys.exit(0)
'
