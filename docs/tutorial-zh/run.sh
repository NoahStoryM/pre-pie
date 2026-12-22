#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
export PLTCOLLECTS="$PWD/research/experiments/pre-pie-surface:${PLTCOLLECTS:-}"
for f in docs/tutorial-zh/examples/*.rkt \
  research/experiments/pre-pie-surface/examples/ctp/{endomorphisms,client}.rkt; do
  racket "$f"
  printf 'PASS %s\n' "$f"
done
check_bad() {
  local f="docs/tutorial-zh/examples/negative/$1.rkt" diagnostic="$2" out
  if out=$(racket "$f" 2>&1); then
    printf >&2 'Unexpected acceptance: %s\n' "$f"
    exit 1
  fi
  if ! grep -Fq "$diagnostic" <<<"$out"; then
    printf >&2 'Unexpected diagnostic: %s\n%s\n' "$f" "$out"
    exit 1
  fi
  printf 'PASS %s (rejected: %s)\n' "$f" "$diagnostic"
}
check_bad 01-universe 'U is a large type, not an inhabitant of U'
check_bad 02-false-refl 'type mismatch'
check_bad 03-private-marker 'private proof introduction'
check_bad 04-large-refl 'U is a large type, not an inhabitant of U'
check_bad 05-opaque 'type mismatch'
check_bad 06-opaque-J 'type mismatch'
check_bad 07-no-eta 'type mismatch'
check_bad 08-no-thunk 'type mismatch'
