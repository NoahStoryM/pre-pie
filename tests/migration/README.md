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

The source corpus includes #61's pinned nine positive/31 negative original fixtures. The reference checkout is never rewritten. The breaking Base migration materializes a second fixture tree using explicitly counted replacements: former check-directed cons/list constructions use pack or the new typed list, and the formerly referenceable underscore is renamed to an ordinary binder. Original negative modules and their intentional new-Base counterparts are both verified; no declaration is omitted from exact comparison. See the explicit migration map in run.py. It also covers independent source/record/list/macro/module/opacity and actual math clients. Source-only and independently audited candidate module modes distinguish the marker and independently replay the serialized source closure with the pinned coarse and precise checker. Cross-collection scoped comparison parses both through a single frozen checker and maps global UID by declaration ordinal; scope uses de Bruijn structure, not spelling. Opaque bodies cannot be observed in a checked signature. Candidate ordinary verified API internally compares original opaque RHS during checking, rather than disclosing it. Identical ordered closures are expected for the selected common subset only. The deliberately different old record construction is accepted in original #41 and rejected by the new explicit-name grammar; the old representation mismatch is a documented migration boundary, not a soundness failure. A finite checker API and checked closure comparison are not arbitrary-source/macro or module authenticity proofs.

The tutorial runner tests the actual candidate collection and all positive/negative code examples. The historical questions are retained under their own real old/new research collections and are not used to claim new formal documentation. No new universe, equality rule, normalization algorithm or runtime construct is tested as a newly implemented language feature.

The construction suite (`tests/migration/constructions/run.py`) exercises public explicit ordinary cons/car/cdr and dependent cons*/car*/cdr* as checked ordinary functions and large checking-only pack, list*/list explicit and synthetic tails, sequential repeated identities, native macros evaluated once, cross-module aliases, and anonymous binder/refusal cases. The internally generated Null tail is protected in both arrow directions (it is neither an abstractable occurrence nor an anchor); explicit user occurrences are ordinary. Historical scoped equality uses the exact full closure. Unused automatic product-function imports may be omitted before source assembly; explicit or used dependencies are retained and checked. The pinned history stays byte-identical; only disposable fixture copies translate legacy projections to explicit Split motives to preserve exact scoped comparison. Raw `.pp` and the pinned kernel syntax are unchanged; no Base compatibility fallback remains.

### Match binding migration

`match-binding/run.py` verifies the migrated variable/general-expression rule,
explicit ann as a constant anchor, lexical shadowing, large records, nested
flat patterns, and macro-once behavior in scrutinee, explicit annotation,
visible List shape, result type, and nested codomain. The previous
`list-shadow` conservative rejection is now a scoped positive case; a real
outer/inner type confusion remains a negative case. Old public explicit
match motives are rejected. The history adapter changes selected copied
fixtures only: direct variable motives become ordinary result annotations,
and the general-expression motive is lowered to the same annotated nested
Split core to preserve the exact scoped comparison. The pinned originals,
the mathematical core, normalization and verifier remain unchanged.
### Native module binding migration (G1)

The maintained language, examples and math library use native require/provide;
the former imports directive is deliberately rejected. Mathematical definitions
carry opaque phase-1 term markers pointing to hidden phase-0 checked slots.
The marker is neither a certificate nor permission to bypass the original
source checker or its independent rechecker. Native aliases/reexports preserve
slot identity; copied authentic term markers still denote that same term.
Mathematical syntax keywords and separators use lexical free-identifier identity,
not transformer payload or spelling. An ordinary Racket macro imports Pre-Pie
syntax explicitly (e.g. pp:lambda, pp:Word, pp::). G1 retains the whole demanded
provider units; native requires still instantiate their imported modules.
The fixture runner verifies both modes, reserved-name and scope collisions,
ordinary host values, intentional top-level directive limitations, and actual
cold execution of compiled positive and invalid-provider cases.

Historical reference fixtures retain their old explicit registrations. Only
temporary candidate copies strip the two exact counted historical imports
directives; the maintained client uses require directly, while its temporary
reference copy restores the original imports registration. No declarations are
filtered from exact scoped comparisons.

The joint module/match acceptance adds imported opaque scrutinees with
renamed aliases and private macro references, selection between distinct
opaque identities, explicit ann as constant family, shadowing of native
match/lambda/ann names, actual prefixed colon/List/Pi/lambda/match aliases,
zero-stage matching, and the nested return-type macro-once case with
renamed native syntax. It verifies both source modes and exact scoped output.

### Public universe name Type0

The Base lexical keyword Type0 lowers to the unchanged stock core atom U.
The type0 suite covers actual lexical aliases, ordinary mathematical names U
and Type, token shadowing, phase separation, host templates and values,
unbound old/default names, and the unchanged small/large boundary. Checked
source traces and all raw kernel fixtures continue to use U. Only Base
presentation of the appropriate source-check diagnostics uses Type0; raw CLI
and independent internal representations remain unchanged.

Historical surface migration uses the reviewed exact lines in
type0_history.py: the old universe positions are adapted only in disposable
legacy-source copies, and maintained shared reference fixtures receive
the inverse spelling change in a separate temporary copy for the original
language. This does not reinterpret an arbitrary host or user identifier U
as a mathematical universe and does not alter the pinned original files.
