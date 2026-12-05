#!/usr/bin/env bash
set -euo pipefail
[[ $# -eq 2 && -d $1 ]] || {
  echo 'Usage: codex-review.sh <dir> "<prompt>"' >&2
  exit 64
}
exec codex exec -s read-only -C "$1" "$2"
