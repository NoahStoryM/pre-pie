# Open composition replay

With Racket CS 9.3, WABT 1.0.36 on PATH, and frozen PreRacket
`865d51b009e3684ec08ca397a79ed661f85f5a07` on PLTCOLLECTS, run:

```sh
racket research/experiments/open-composition/run.rkt /tmp/prepie-open-results
```

The runner emits source fixture variants, two separate `#lang pre-racket/base`
programs per case, and WAT/Wasm artifacts for both modes. The left and right
routes consume the same inputs and compare independent expected results;
output byte equality is informational. The extra failing fixtures are
intentional. See [open-composition](../../open-composition.md).
