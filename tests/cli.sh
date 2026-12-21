#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
result=$(racket main.rkt examples/four.pp)
printf '%s\n' "$result"
grep -Fxq 'Four : U = (Sigma ((x1 : (Sigma ((x2 : Word)) Word))) (Sigma ((x3 : Word)) Word))' <<<"$result"
temp=$(mktemp)
trap 'rm -f -- "$temp"' EXIT
printf '%s\n' '(: Impossible U)' '(define Impossible U)' >"$temp"
if bad=$(racket main.rkt "$temp" 2>&1); then
  printf 'unexpected acceptance: %s\n' "$bad" >&2
  exit 1
fi
grep -Fq 'large type, not an inhabitant of U' <<<"$bad"

pairs_output=$(racket main.rkt examples/pairs.pp)
printf '%s\n' "$pairs_output" | grep -Fx 'type-field : (Pi ((x1 : Word)) U) = (lambda (x1) Word)'
printf '%s\n' "$pairs_output" | grep -Fx 'value-field : (Pi ((x1 : Word)) Word) = (lambda (x1) x1)'

id_output=$(racket main.rkt examples/identity.pp)
grep -Fxq 'closed-neutral : U = (J sealed (x1 x2 U) Word)' <<<"$id_output"
grep -Fxq 'unit-large-beta : U = Word' <<<"$id_output"
grep -Fxq 'tuple3-first : (Pi ((x1 : Word)) Word) = (lambda (x1) x1)' <<<"$id_output"
printf '%s\n' '(: Impossible (Pi ([x : Word] [y : Word]) (Id Word x y)))' \
  '(define (Impossible x y) refl)' >"$temp"
if bad=$(racket main.rkt "$temp" 2>&1); then
  printf 'unexpected acceptance: %s\n' "$bad" >&2
  exit 1
fi
grep -Fq 'refl requires definitionally equal endpoints' <<<"$bad"
