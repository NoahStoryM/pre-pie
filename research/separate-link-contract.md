# Separate source linkage over the pure product fragment

Research for [#35](https://github.com/NoahStoryM/pre-pie/issues/35).
Neither production implementation changes.

## Smallest contract supported by the prototype

- Identify origin, public member and signature. Compare ordered typed carrier
  shapes and dependency identities before flattening. For a sealed type,
  canonical owner plus declaration identity is the key, never spelling or
  width. Reexport resolves to the same canonical key. Adapters, if added,
  must be explicit and separately justified.
- Record ordered logical word paths and the exact calling ABI. For this
  experiment, only the public scalar i32 arguments and flat Values of i32
  cross the actual PreRacket source boundary. Non-width facts, including
  singleton position and opaque identities, remain in the research contract.
- Check/export each source arrow against a typed reference and witness.
  The checked wrapper compares source (including its spec and proof) and
  emitted target bytes against its expected local build. The runtime files
  are not picked by matching machine types alone. Spec identity and witness
  validity do not imply a backend theorem. The current model uses one
  trusted driver and a stable, private build directory; it does not validate
  serialized claims from independent producers, prevent concurrent changes,
  or provide signed/attested provenance.
- On the pure admitted grammar, separate equal input/output routes denote
  the same word selections because the middle encoding agrees at the typed
  boundary. This explains the example. Independent checker calls and WAT/Wasm
  outcomes test the two compiler routes, not all source terms.

## Separation and evidence

The provider and consumer are checked and lowered from distinct Pre-Pie
fixtures with a shared representation prelude; neither fixture contains the
other's body. The consumer receives a registry-resolved shape rather than an
opaque Pre-Pie module import: seal identity and alias/reexport are enforced
in the **experimental contract**, not native nominal typing. Separately,
a checked local Pre-Pie fixture observes that aliasing an opaque declaration
preserves conversion, while two opaque declarations with equal bodies do not
convert. That single-namespace test is not native cross-module opacity. Absolute
Pre-Pie abstraction hiding and first-class compiled interface loading
remain unimplemented. The provider becomes a real relative phase-0
PreRacket source library; the entry compiles its independently lowered
consumer stage and calls the provider through require. The frozen compiler
checks the library and links both into one Wasm module. It does not link
arbitrary precompiled Wasm objects, nor does the frozen compiler support
transitive phase-0 reexports in this setup.

The joined source and linked target agree on the signed result with Path A
and validated Wasm, opt off/on. Wrong shape at the same width, distinct
seals for the same shape, slot order, ABI, mutated body with stale witness,
changed checked source and replaced target artifact are all rejected. The
ABI-only control accepts a replacement with identical scalar signature but
returns the other input. This is why layout checking alone does not suffice.

Keep pure linking as the next verification layer: seal creation policy,
dependency and interface loading, binding provenance, and checked artifact
closure. Racket's hygienic module binding is a candidate identity carrier,
not a substitute for checking a serialized artifact. A future for-logic
import should expose checked static contracts with explicit phase/binding
identity, not execute target code during reduction. It is not in the frozen
language. Before attempting linear translation, specify ownership transfer,
single-use/alias rules, Trap observations and borrow lifetimes at the boundary.
A research-only linear model could be explored independently; this experiment
has not cleared a production linear linking gate.
