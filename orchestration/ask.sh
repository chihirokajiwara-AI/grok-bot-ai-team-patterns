#!/usr/bin/env bash
set -euo pipefail
usage() { echo 'Usage: ask.sh <model> <taskfile> [--caller NAME]' >&2; exit 64; }
[[ $# -ge 2 ]] || usage
model=$1; task=$2; shift 2
caller=local
if [[ $# -gt 0 ]]; then
  [[ $# -eq 2 && $1 == --caller && -n $2 ]] || usage
  caller=$2
fi
[[ -f $task && -r $task ]] || { echo 'Unreadable task file' >&2; exit 66; }
[[ ${ASK_DEPTH:-0} == 0 ]] || { echo 'Nested calls refused' >&2; exit 65; }
IFS=',' read -r -a allowed <<< "${ASK_MODELS:-sonnet,opus}"
found=0
for item in "${allowed[@]}"; do
  [[ $model == "$item" && -n $model ]] && found=1
done
[[ $found == 1 ]] || { echo 'Model refused' >&2; exit 65; }
limit=${ASK_MAX_CONCURRENT:-3}
[[ $limit =~ ^[1-9][0-9]*$ ]] || { echo 'Invalid concurrency limit' >&2; exit 64; }
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mkdir -p "$base/results/.locks"
slot=
cleanup() { [[ -z $slot ]] || rmdir -- "$slot"; }
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
for ((i=1; i<=limit; i++)); do
  candidate="$base/results/.locks/$i"
  if mkdir -- "$candidate" 2>/dev/null; then slot=$candidate; break; fi
done
[[ -n $slot ]] || { echo 'Concurrency limit reached' >&2; exit 75; }
out=$(mktemp -d "$base/results/run.XXXXXXXX")
cp -- "$task" "$out/task.md"
printf 'Caller: %s
' "$caller"
read -r -a command <<< "${ASK_CLI:-claude -p}"
[[ ${#command[@]} -gt 0 ]] || { echo 'Empty CLI command' >&2; exit 64; }
if [[ ${ASK_CLI:-claude -p} == 'claude -p' ]]; then
  command+=(--model "$model")
fi
export ASK_DEPTH=1 ASK_MODEL="$model" ASK_CALLER="$caller"
status=0
"${command[@]}" < "$out/task.md" > "$out/summary.txt" 2>&1 || status=$?
printf '%s
' "$status" > "$out/rc"
printf 'Result: %s
' "$out"
cat -- "$out/summary.txt"
exit "$status"
