# Separately checked pure module link

Use Racket CS 9.3, WABT 1.0.36 and frozen PreRacket
`865d51b009e3684ec08ca397a79ed661f85f5a07` on PLTCOLLECTS.

```sh
racket research/experiments/module-link/run.rkt /tmp/prepie-module-results
```

Use a private build directory. The runner writes three Pre-Pie fixtures,
real provider/entry source modules, and both opt levels of WAT/Wasm.
Only the verified provider feeds the linked replay; the ABI-only control
is intentionally excluded from the checked route. See [the contract](../../separate-link-contract.md).
