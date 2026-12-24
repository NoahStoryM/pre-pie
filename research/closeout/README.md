# Pre-Pie 2026-12-24 research closeout — 研究汇流，不是生产迁移

This directory is the entry index and replay harness for the two research
histories, not a third language implementation. The maintainer authorized
research-only consolidation. Master, frozen historical refs, old experiment
sources, and the old/new representations remain separate, unchanged.
No release, new axiom, universe, Storage implementation, or general
elaboration/metatheory claim.

## Immutable inputs and lineage

| Role | Commit |
|---|---|
| Frozen master / `research/surface-refl-baseline` | `397a83b9d241b3708985aefd8dea93778f088b66` |
| #53 independent verifier | `4e183cd83c2944d25c98ab21c65c8d6e329e5537` |
| #55 producer | `03cf0e085d76409712033533ffc68e784bb7f21e` |
| #58 precise evidence research tip | `d74fd51844f634db607ad3d5774dedf51ff7db4a` |
| #50 architecture audit | `e4381123af521bc6d61b4d2203ed90a1fb7eb0cc` |
| #54 category constructors | `6be253f5e48c1945a5cd7e64f0f19a4c653339d9` |
| #56 record sharing and Base | `1bf0d5d2ae0118586411311adbdf947096a46624` |
| #59 Null-tail prototype | `1ce439cb246806af6d451f03b42c14f85d79701c` |
| #61 Base surface research tip | `eb69925fbc6a696d1b122347e3a7a3ace1b2d298` |
| Actual research merge #62 | `07ec0ce2d59c764753ff39fae72e452433a2faf1` |
| Merge tree before adding this index | `1b1c0679bd79b7cc4017e1f0d27772b77149e16f` |

```text
master (frozen)
├─ #53 → #55 → #58 ─────────────────┐
└─ #50 → #54 → #56 → #59 → #61 ─────┴─ #62 research-only merge
   #45 and #48 remain independent documentation drafts.
```

The #62 two parents are exactly #61 and #58, not squashed copies. The
independent local normal merge had the same tree. All 100 master paths
were checked by exact Git mode/blob identity; the 27 files unique to #58
and 145 files unique to #61 match their original tips exactly. The union
is 172 added files, all under research. This index/runner and the authorized documentation candidates may add only
`research/closeout/`, `docs/tutorial-zh-base-candidate/`, and
`docs/questions-zh/` files on top. All pinned original paths still match. `verify-tree.py` checks these conditions
and ancestry locally. It cannot establish remote ref locations; those are
a separate live GitHub ref check.

The seven earlier history refs are preserved, not candidates for cleanup:

| Frozen ref | Commit |
|---|---|
| research/minimal-core-baseline | `246f4e5124a6722348b2f72a02e00105ddb545ce` |
| research/sigma-baseline | `e450c257c9e06fd032abce3f2fc1ef044c82139a` |
| research/id-baseline | `3672fb4778adb7881437941233aeea602fad1804` |
| research/source-once-baseline | `3c353eaa219d2bc0272ded9c345d375704030de7` |
| research/product-layout-baseline | `088ae2da4ded56276db261b53ef7a8e6b0402826` |
| research/records-interfaces-baseline | `db12e723d4e56a4ffa3c2efce0310b69c0b42222` |
| research/surface-refl-baseline | `397a83b9d241b3708985aefd8dea93778f088b66` |

## Directory and reading index

Paths below are relative to the repository root. Existing experiment
directories are not moved or renamed, so historical proof receipts and
cross-references remain usable.

| Status | Location | Purpose and boundary |
|---|---|---|
| Frozen implementation | `private/`, `main.rkt`, `spec/`, `examples/`, `tests/`, `.github/workflows/ci.yml` | Original ordinary reader/checker/normalizer, ΠΣId and exact core/CLI tests. |
| Frozen research surface | `research/experiments/pre-pie-surface/` | Earlier #41/#44 surface. Select its collection explicitly; do not expose another variant under its identity. |
| Prior experiments | `coarsen/`, `refine/`, `truncation/`, `executable/`, `shared/`, `product-layout/`, `open-composition/`, `module-link/`, `sealed-interface/`, `dependent-records/`, `ctp/`, `normalization-baseline/` (under research/experiments) | Earlier snapshots, finite translations and mathematical alternatives. Preserve references, scopes, failure cases. Some bridges require a separate pinned PreRacket/WABT runtime. |
| Architecture and mathematical tests | [architecture-audit-49](../architecture-audit-49.md), `research/experiments/architecture-audit-49/`, `ctp-constructors/`, `record-sharing/` | #50/#54/#56. ctp is an acceptance suite, not a mandate to extend the core. General neutral projection bridges and universal properties remain distinct obligations. |
| Checked-source evidence | `research/experiments/checked-core/` | #53 independent checker shares frozen normalization; #55 `evidence/` producer; #58 `sharing/` precise projection. The output verifier checks the projected evidence, not the discarded annotations or faithful source elaboration. Keep the older coarse performance HOLD and Terra's substitution regressions. |
| Representation studies | `research/experiments/base-sharing/`, `null-tail/`, `uniform-record-baseline/`, `null-record-surface/` | #56/#59. Ordinary derived Null, fixed-length dependent telescopes, prior and Null-ended representations, explicit pointwise maps; not defeq, release, inductive List, or new unit primitive. |
| New Base candidate (still research) | `research/experiments/typed-base-math/`, `base-surface-next/` | #61. Actual typed annotations, explicit distinct constructor/`#:type-name`, checked partial constructors and selectors, bounded irrefutable List/record patterns, and finite mathematical fixtures. No silently changed old surface, no general module schema export, nominal Struct, implicit universes or full inference. |
| Assembly and replay index | `research/closeout/` | This directory. Only index, adapters, and verification receipt; no new semantics. |
| Separate documentation drafts | [#45](https://github.com/NoahStoryM/pre-pie/pull/45), [#48](https://github.com/NoahStoryM/pre-pie/pull/48) | Keep frozen tutorial readable. Review migration against any future approved Base before presenting it as current syntax. Distinguish runnable examples from design/hand calculation; not in initial #62. |
| Documentation candidates (separate replay) | `docs/tutorial-zh-base-candidate/`, `docs/questions-zh/` | Updated research tutorial and questions candidates, preserving old drafts as historical references; not a release. |

Suggested reading: old `README.md` and `spec/` → #50 architecture audit →
#53 verifier plus #55 producer and #58 correction/performance receipts →
#59 representation tests and #61 Base examples. For the programmer-facing
candidate, read
[quickstart](../experiments/base-surface-next/examples/quickstart.rkt),
[records](../experiments/base-surface-next/examples/records.rkt),
[lists](../experiments/base-surface-next/examples/lists.rkt).
These are **research syntax**, not a released contract.

## Replay: same checkout, explicit modes

Use Git, Python 3 (ordinary assert-enabled mode), Bash, and **Racket CS 9.3**
with `racket` and `raco` on PATH. All source paths are resolved from
this file's checkout; no private or fixed machine path is needed.
Provide a new output directory for each run; the tool refuses to overwrite.
`--expect-commit` checks the exact selected Git input. A receipt records head,
tree, runtime, per-step exit classification, and log names. For previous
versions inspect the individual README files, rather than replaying this new
harness against unrelated source trees.

```sh
python3 research/closeout/verify-tree.py HEAD
python3 research/closeout/run.py core --out /tmp/prepie-core-replay
python3 research/closeout/run.py math --out /tmp/prepie-math-replay
python3 research/closeout/run.py evidence --out /tmp/prepie-evidence-replay
python3 research/closeout/run.py surface --out /tmp/prepie-surface-replay
python3 research/closeout/run.py perf --out /tmp/prepie-perf-replay
# Or all five of these modes in sequence:
python3 research/closeout/run.py all --out /tmp/prepie-combined-replay
# Optional separate documentation and longer observations, not required by all:
python3 research/closeout/run.py docs --out /tmp/prepie-docs-replay
python3 research/closeout/run.py profile --out /tmp/prepie-profile-replay
```

| Mode | Explicit entry points / expectations |
|---|---|
| core | `raco test tests/core-test.rkt` (156), `bash tests/cli.sh`. This is all the GitHub Minimal core job itself covers. |
| math | #50 audit tests (10), #54 ctp constructor suite and independent check, #56 record-sharing fixture (including expected original bundled 100M HOLD and concrete 104 declarations). |
| evidence | #53 author/independent (46+30), #55 ordinary (285+52 smoke) and assembled (43+54 pass, record-expanded 53 **expected** 100M no judgment), #58 precise ordinary (285+33 smoke) and assembled (43+54+53 pass, coarse HOLD). |
| surface | Original surface tests (38), #56 Base sharing, #59 frozen 16-entry baseline/17 singleton declarations, #59 separate Null-tail 8 positive+13 negative and 167 positive serialized closure declarations in **both** checkers; #61 ordinary typed-base, scoped equality and 8 negatives; #61 separate Base candidate 9 positive+31 negative and 251 declarations in **both** checkers. These counts include repeated imported closures. |
| perf | Frozen exact thresholds at n−1 and n, both old/precise cases and coarse 100M HOLD; #55 smallest cumulative failing prefix 48/49, not a mathematical rejection. |
| docs (separate) | Candidate tutorial `run.py --recheck` (actual two independent checker passes) and questions `examples/check.py` (ordinary old/new module and exact-negative checks; no double-recheck claim). Do not sum repeated positive closures as additional unique mathematical facts. |
| profile (optional) | #59 Null-tail measure/representation cost and old-vs-Null-tail profile (observation workloads). Their wall times are not performance theorems. |

The original surface and both candidate collections use different explicit
`PLTCOLLECTS` roots. Historical #59 runner originally accepts one external
ordinary trace checker, with a #55-specific success marker.
`replay-both.rkt` is an adapter that invokes unchanged #55 and #58 tools
and fails if either fails, retaining both original outputs. The #61 runner
already accepts two explicit checker paths. The combined checkout supplies
both. Positive traces replay the **already stock-checked ordinary declaration
closure**, including renamed global IDs; this is not a proof of arbitrary
surface faithfulness or durable Racket module identity. Negative fixtures
must match their original diagnostics, not be excused by budget exhaustion.

Known exact tick boundaries from the original measurements and rechecked
by `check-pins.rkt` without raising the maximum:

| Fixture | Stock | Coarse #55 at 100M | Precise #58 |
|---|---|---|---|
| Integrated records, 53 | 22,063,277 no judgment / 22,063,278 pass | expected no judgment | 31,542,479 no judgment / 31,542,480 pass |
| #54 full 103 | actual earlier checked | expected no judgment | 41,558,083 no judgment / 41,558,084 pass |

## Future and boundaries

Do not infer formal approval or implementation changes from this consolidation.
The stage leaves candidate syntax and representation choices visible in
separate research roots. A future proposal may reduce the producer's redundant
work, complete expected-type elaboration over more shapes, or improve
module interfaces; revise mathematics only with a separate design/proof and
user approval. Storage remains deferred. Original tutorial #45 and questions #48
remain unchanged in their historical draft branches. Separate updated
documentation candidates can be reviewed without altering the old drafts. Historical benchmarks, evidence and explicit
counterexamples remain as-is.

This harness is not a full monorepo test runner. It deliberately omits
cross-language WABT bridge reruns requiring pinned external systems, complete
proof of normalization/translation, arbitrary Racket execution boundaries,
and resource/backend correctness. CI green is not research acceptance;
the mode-specific actual receipts and their input tree matter. See
[RESULTS.md](RESULTS.md) for observed closeout outcomes.

## Independent full historical replay and documentation

The independent first-tree run in [independent-receipt-07ec0ce2.md](independent-receipt-07ec0ce2.md)
also exercised the historical six cross-language entrypoints with the pinned
PreRacket 865d51b009e3684ec08ca397a79ed661f85f5a07 and verified WABT 1.0.36 archive.
This is a separate runner and receipt, not part of the 22-step runner above.
The final consolidation snapshot is verified separately at its exact commit;
counts from the two suites overlap and must not be added as unique tests.

- [New Chinese Base tutorial](../../docs/tutorial-zh-base-candidate/README.md)  
  A candidate update to #45, with old-to-new migration table and executable
  positive and negative examples. Original tutorial draft retained.
- [Question-based Chinese explanation](../../docs/questions-zh/README.md)  
  Candidate update to #48, keeping all fifteen questions in three parts,
  clearly marking actual code, mathematical reasoning and design sketches.
- [Formal migration proposal](migration-plan.md)  
  Recommended order, layer boundaries, deferred questions, and historical
  retention policy. This is a proposal, not authorization or a production patch.

The independent runner accepts a repository root and fresh output-directory
argument. See its --help and the separate receipt for the historical
PreRacket/WABT prerequisites. Run it in the same clean checkout using each
of core, surface, evidence, performance, boundaries, wasm and docs modes.
