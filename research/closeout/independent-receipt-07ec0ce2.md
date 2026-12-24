# Independent confluence regression receipt

Subject: Pre-Pie exact detached public checkout H `07ec0ce2d59c764753ff39fae72e452433a2faf1`, tree `1b1c0679bd79b7cc4017e1f0d27772b77149e16f`. No tracked changes after run. No writes to production, no push or merge. Racket CS 9.3. Historical bridge dependency: frozen PreRacket `865d51b009e3684ec08ca397a79ed661f85f5a07` and WABT v1.0.36 official ubuntu archive verified against official SHA256 `4aa0929db06c2376cc76f6d9e920dbde2ea6f1fd55bbaed6cd65167e9e39ecd3`.

## Actual entrypoints

| Group | Command outcomes | Highlights |
|---|---|---|
| Core+math | 25 PASS | Core 156 RackUnit; CLI shell; 10 complete `.pp` CLI examples; Coarsen, ctp, dependent records, executable, layout, Refine, truncation, architecture audit, ctp constructors; independent ctp constructor probe; sealed host identity 4. |
| Surface | 13 PASS | Old surface 38 RackUnit + seven actual modules; Base sharing 12 modules; Null-record surface 21; #61 40 (9 positive+31 negative) both #55/#58 trace; uniform baseline 16; typed ordinary 8 negatives. |
| Evidence | 11 PASS + 3 expected HOLD | #53 46 and independent 30; #55 52 RackUnit; #58 33 RackUnit; precise replay 43,54,53,103 declarations; ordinary 35 + finite ctp 30 with prefix, scoped equality. |
| Performance | 5 PASS | Stock/equality-first normalization, record-sharing (incl original negative/HOLD), profiling, uniform width cost, old/new tail trace. |
| Historical runtime | 10 PASS | Three WABT executable versions, erasure probes11, classifier/shared/product-layout/open composition/module link/sealed interface. Actual Path A/Wasm and optimization off/on. |

Total **67 commands, 64 PASS, 3 predicted budget HOLD, no unexpected failures**. 427 RackUnit-reported tests across the above (not a unique global count, some suites duplicate checks). Nested custom positive/negative checks are identified in logs rather than added to that number. Additional independently run drivers: precise singleton17 stock/coarse exact PASS; exact threshold tests record53 at 31,542,480 ticks and ctp103 at 41,558,084 ticks pass, respective n-1 no judgment. Null-tail 12 semantic cases and six budget pairs all match: 2191; 3321/4159; 1,666,446; 11,822,848/12,083,695. The full Null-tail binary search is not rerun; exact-boundary probes above independently check its reported endpoints.

Expected HOLD: original #55 coarse assembled record53, coarse ctp103 at 100M, #58 comparison --check-only record53; these reject neither the mathematics nor the precise checker. Historical coarse prefix48 accepted; 49 and 50 no judgment. The precise path can accept the same 53/103 fixtures at the tested budget. No claim of general complexity or arbitrary-source correspondence theorem.

Performance stock ctp43 860124 ticks; integrated53 22063278. Metered equality-first candidate 513503 and 4729382 respectively; not production nor general optimizer theorem. Old neutral reconstructed case retains original budget HOLD; stock package 101, neutral consumers103, concrete checks104, wrong endpoint rejected, no definitional eta, propositional eta accepted, large not U rejected.

Runtime: open composition eight scenarios with signed i32 extrema/non-symmetric layouts; whole/linked observational agreement, machine code not always identical; product-layout supports zero slots and ordinary copy/drop, no claim for resources/effects; module-link seven negative cases + ABI-only control; sealed-interface ten negatives + ABI-only control. Frozen semantic limits remain.

## Tutorial snapshot (separate pinned candidate)

Exact above H source + Astra's README cb82fb591006ec83842c7665ff5fd792251cb195f8c1ad65c5d81154c82cec5b and runner 7fb1be75bbefb93428ff3b88b0adba9d8c2415808b2529476601a254c95aa826 (before minor prose refinement) independently ran `python3 docs/tutorial-zh-base-candidate/run.py --recheck`: EXIT0, 9 positive +2 actual README standalone +17 negative with source-location =28 checks, both evidence replays. No semantic issue found. Suggested clarifying that cons/list are checking-only, unlike ordinary first-class record constructors. Final documentation revision must be checked separately.

## Reproducible raw records

`independent-regressions.py checkout group --output NEW-DIRECTORY` (`core`, `surface`, `evidence`, `performance`, `wasm`) sets Racket/bridge paths, runs exact actual entrypoints and saves command, exit, status, time, test count and stdout/stderr to `OUT/*.jsonl` and `logs/`. The historical runner was executed from an independent work area. The portable runner published alongside this receipt is a subsequent packaging of those entrypoints, with explicit repository/output/runtime parameters and failing exit status on unexpected results. Additional drivers: `independent-precise-boundary.rkt`, `independent-null-tail-keypoints.rkt`. Budget n-1 is deliberately a no-judgment, not falsehood. Some standalone source fragments depend on assembled prefixes; tested via their checked-in runner instead of pretending they are complete programs. No finite suite establishes mathematical completeness, module authenticity, general translation correctness, or arbitrary normalization metatheory.
