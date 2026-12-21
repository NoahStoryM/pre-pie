#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
result=$(racket main.rkt examples/four.pp)
printf '%s\n' "$result"
grep -Fxq 'Four : U = (Pair (Pair Word Word) (Pair Word Word))' <<<"$result"
temp=$(mktemp)
trap 'rm -f -- "$temp"' EXIT
printf '%s\n' '(: Impossible U)' '(define Impossible U)' >"$temp"
if bad=$(racket main.rkt "$temp" 2>&1); then
  printf 'unexpected acceptance: %s\n' "$bad" >&2
  exit 1
fi
grep -Fq 'large type, not an inhabitant of U' <<<"$bad"
