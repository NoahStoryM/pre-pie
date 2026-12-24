# Initial actual merge replay — research inputs 07ec0ce2

Racket CS 9.3. Input commit fetched from the actual remote merge
`07ec0ce2d59c764753ff39fae72e452433a2faf1`, tree
`1b1c0679bd79b7cc4017e1f0d27772b77149e16f`, parents exact #61/#58.
The closeout runner was staged alongside this immutable input. Its selected
five modes were actually run, in separate processes, on that same commit.
The final harness additionally asserts the exact trace declaration counts
reported below; these counts were independently extracted from the actual
logs. This receipt is evidence for these input bytes, not a claim to have
run a future documentation commit. Re-run the final published head or
compare its original inputs exactly and run this harness there.

All 100 frozen master paths and 27 + 145 research paths matched Git
mode/blob identity. The seven remote historical references and master were
read separately and their exact SHA values matched the original pins.
All 22 steps accepted their specified result; one deliberately unsuccessful
old evidence run returned no judgment and was classified as expected.
Wall times below are observations with concurrent workloads, not benchmarks.

| Mode | Step | Exit | Observed outcome | Seconds |
|---|---|---:|---|---:|
| core | core-156 | 0 | success | 2.441 |
| core | cli | 0 | success | 1.373 |
| math | audit-49 | 0 | success | 1.881 |
| math | ctp-54 | 0 | success | 1.278 |
| math | ctp-54-independent | 0 | success | 0.977 |
| math | record-sharing-56 | 0 | success | 28.703 |
| evidence | checked-core-53 | 0 | success | 0.267 |
| evidence | checked-core-53-independent | 0 | success | 0.315 |
| evidence | evidence-55-regression | 0 | success | 17.17 |
| evidence | evidence-55-assembled | 1 | expected no-judgment | 19.356 |
| evidence | precise-58-regression | 0 | success | 9.851 |
| evidence | precise-58-assembled | 0 | success | 28.034 |
| surface | old-surface | 0 | success | 13.3 |
| surface | base-sharing-56 | 0 | success | 10.59 |
| surface | uniform-baseline-59 | 0 | success | 11.376 |
| surface | null-surface-59-both | 0 | success | 36.599 |
| surface | typed-base-61-source | 0 | success | 1.603 |
| surface | typed-base-61-scoped | 0 | success | 0.768 |
| surface | typed-base-61-negatives | 0 | success | 2.949 |
| surface | base-surface-61-both | 0 | success | 64.905 |
| perf | pinned-budgets | 0 | success | 38.999 |
| perf | record-prefix-55-HOLD | 0 | success | 40.611 |

## Actual scope

- Core 156 tests, CLI; #50 10 tests; #54 7 plus independent CTP pass;
  #56 ten stock judgments, including original bundle no judgment and
  concrete observations 104.
- #53 author 46 / independent 30, #55 52 smoke and 285 ordinary declarations
  plus shared 43/open-composition 54; its record-expanded 53 deliberately
  remains an expected 100M no-judgment. #58 33 smoke and 285 ordinary, shared
  43, open-composition 54, all 53 expanded records precise pass.
- Old experimental surface 38 tests; #56 12 module checks; #59 earlier
  baseline 16 and 17 ordinary singleton declarations.
- #59 Null-tail modules: 8 positive, 13 exact expected negative diagnostics.
- #61 typed ordinary 35, finite ctp 30, scoped exact-type/body comparison,
  8 ordinary negative judgments. New Base modules: 9 positive, 31 expected
  negative diagnoses with source locations retained.

## Independent serialized closure counts (both checker passes)

- null-surface-59-both: coarse counts = precise counts = [16, 22, 16, 15, 5, 10, 41, 42]; 8 closures, 167 declarations per independent checker.
- base-surface-61-both: coarse counts = precise counts = [10, 29, 26, 30, 12, 5, 34, 52, 53]; 9 closures, 251 declarations per independent checker.

Counts include repeated imported closures, not unique new theorems. The #59
same-run wrapper executes both unchanged checkers; #61 explicitly supplies
both checker paths. Native Racket module identity persistence and arbitrary
source fidelity are not inferred.

## Exact replay gates

```text
PASS integrated-records stock 22063277 no-judgment / 22063278 pass (53 declarations)
HOLD (expected) integrated-records coarse at 100000000: no-judgment
PASS integrated-records precise 31542479 no-judgment / 31542480 pass (53 declarations)
HOLD (expected) ctp-54 coarse at 100000000: no-judgment
PASS ctp-54 precise 41558083 no-judgment / 41558084 pass (103 declarations)
```

Old cumulative prefix measurement, preserved as no judgment rather than
typing rejection:

```text
stock 22063277: no-judgment; stock 22063278: 53
exporter passed 53 declarations, traversal 26570483
prefix 48 ends Fdemo: pass (2475.04052734375 ms)
prefix 50 ends NamedHom: no-judgment (8064.79833984375 ms)
prefix 49 ends Tdemo: no-judgment (7896.13671875 ms)
prefix 48 ends Fdemo: pass (2627.992431640625 ms)
prefix 49 ends Tdemo: no-judgment (7284.860595703125 ms)
#f
```

Optional profile mode and legacy external-runtime WABT bridge reruns were
not included in these 22 steps. Historical measurement receipts remain
available at their original paths and exact commits.
