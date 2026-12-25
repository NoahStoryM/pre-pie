#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${RACKET:=racket}" "${RACO:=raco}"
# Use a full Racket distribution or minimal distribution with compiler-lib.
"$RACKET" --version
"$RACO" make use.rkt use-host-syntax-alias.rkt use-host-rename.rkt bad-unchecked.rkt
echo 'COMPILE_POS 4 (including intentionally invalid runtime source)'
for f in use use-host-syntax-alias use-host-rename phase host-inspection use-math-macro use-host-macro-word-pi; do
  PREPIE_VERIFY_SOURCE=1 "$RACKET" -t "$f.rkt" >"${TMPDIR:-/tmp}/phase1-${f}.log" 2>&1
  echo "PASS $f"
done
grep -F '#(struct:math-binding ...)' "${TMPDIR:-/tmp}/phase1-host-inspection.log"
neg() {
  local f=$1 expected=$2 log="${TMPDIR:-/tmp}/phase1-$1.log"
  if PREPIE_VERIFY_SOURCE=1 "$RACKET" -t "$f.rkt" >"$log" 2>&1; then
    echo "FALSE ACCEPT $f"; exit 1
  fi
  grep -F "$expected" "$log" >/dev/null || { cat "$log"; exit 1; }
  echo "REJECT $f"
}
neg host-use 'mathematical binding is not a host expression'
neg host-builtin 'mathematical binding is not a host expression'
neg host-authentic 'mathematical binding is not a host expression'
neg bad-raw 'unbound mathematical name'
neg bad-phase1 'unbound mathematical name'
neg bad-self 'forward or recursive mathematical declaration'
neg bad-forward 'forward or recursive mathematical declaration'
neg bad-forgery 'unbound mathematical name'
neg bad-reserved 'reserved mathematical atom has a native binding'
neg bad-pi-alias 'reserved mathematical operator has a native binding'
neg bad-math-word 'reserved mathematical atom has a native binding'
neg bad-math-pi 'reserved mathematical operator has a native binding'
neg bad-unchecked 'U is a large type, not an inhabitant of U'
neg bad-host-lambda-macro 'reserved mathematical operator has a native binding'
echo 'PASS 7; REJECT 14; 4 compile-positive; runtime checker remains mandatory'
