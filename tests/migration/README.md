# Independent stage-1 migration checks

Reference: exact public research checkout `0b2051ecc0fd0459f1b114385de3bb2db1c1031e` (not a moving branch). All commands run actual candidate root collection via a temporary `pre-pie` symlink and independently selected historical collections; module origin is checked, no package installation. The ordinary checked source API and frozen raw CLI remain separate.

From a clean candidate checkout:
```sh
git clone https://github.com/NoahStoryM/pre-pie.git /path/to/reference
git -C /path/to/reference checkout --detach 0b2051ecc0fd0459f1b114385de3bb2db1c1031e
# Use Racket CS 9.3, explicit per-job fresh outputs.
for group in core evidence surface math docs; do
  python3 tests/migration/run.py "$group" --reference /path/to/reference --output "/new-output/$group" || exit 1
done
```
For heavy historical replay, also supply frozen `--pre-racket-root` (`865d51b009e3684ec08ca397a79ed661f85f5a07`) and `--wabt-bin` (official WABT1.0.36 Ubuntu archive SHA256 `4aa0929db06c2376cc76f6d9e920dbde2ea6f1fd55bbaed6cd65167e9e39ecd3`). This replays the 79-command research baseline on its own exact checkout and preserves the three expected budget no-judgments as such; it does not claim those programs were rejected. The Stage 1 workflow retains ordinary legacy CI and runs each smaller group independently plus heavy on PR/dispatch. Missing dependency/timeout is a failing environment gate, not a mathematical result. Raw receipts live outside source trees.

The same-source corpus includes #61's pinned nine positive/31 negative fixtures (not rewritten), plus independent source/record/list/macro/module/opacity and actual math clients. Source-only and independently audited candidate module modes distinguish the marker and independently replay the serialized source closure with the pinned coarse and precise checker. Cross-collection scoped comparison parses both through a single frozen checker and maps global UID by declaration ordinal; scope uses de Bruijn structure, not spelling. Opaque bodies cannot be observed in a checked signature. Candidate ordinary verified API internally compares original opaque RHS during checking, rather than disclosing it. Identical ordered closures are expected for the selected common subset only. The deliberately different old record construction is accepted in original #41 and rejected by the new explicit-name grammar; the old representation mismatch is a documented migration boundary, not a soundness failure. A finite checker API and checked closure comparison are not arbitrary-source/macro or module authenticity proofs.

The tutorial runner tests the actual candidate collection and all positive/negative code examples. The historical questions are retained under their own real old/new research collections and are not used to claim new formal documentation. No new universe, equality rule, normalization algorithm or runtime construct is tested as a newly implemented language feature.
