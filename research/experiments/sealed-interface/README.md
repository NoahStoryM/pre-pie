# Explicit, closed sealed-interface probe

Use Racket CS 9.3, WABT 1.0.36 and frozen PreRacket at
`865d51b009e3684ec08ca397a79ed661f85f5a07` on PLTCOLLECTS.

```sh
racket research/experiments/sealed-interface/run.rkt /tmp/prepie-sealed-results
raco test research/experiments/sealed-interface/host-identity.rkt
```

A single trusted driver reads a closed, inert public signature from an
rktd file. It checks the provider's Sigma package and checks the client
independently under an abstract Pi context with the very same public
declarations. Import aliases resolve within the graph to the same binders.
An origin/version in an rktd file cannot mint authority: the graph's
loader must already supply the canonically resolved origin. The recorded
source, signature and generated payload bytes are checked in the same
private build workspace; no persistent authenticity or distribution
protocol is claimed.

The stock typed product exporter lowers a provider composition of public
operations justified by the exposed law. The real frozen PreRacket
source link calls that specialization through its scalar ABI. This is not
a general lowering of a separately checked arbitrary opaque client, and
not a native Pre-Pie module implementation. The ABI-only control selects
a different input. Opt off/on both validate and execute as Wasm.

The host identity fixture separately tests Racket rename/reexport and
phase-aware import lookup; it is not the provider's core type equality.
