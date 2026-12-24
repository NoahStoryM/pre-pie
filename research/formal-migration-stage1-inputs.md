# Stage-1 candidate input pins

Research reference: 0b2051ecc0fd0459f1b114385de3bb2db1c1031e. Legacy master 397a83b9d241b3708985aefd8dea93778f088b66. Candidate does not require research reference at runtime. Tests use a separate pinned reference checkout.

| Research-reference path | SHA-256 | Candidate path |
|---|---|---|
| private/core.rkt | 8f82984e5857695deb6841249aa019cfb910d4682a045bd337366ed5a7f338c9 | private/core.rkt |
| private/check.rkt | 5c748756267ea878945cf62bb2651cc22d49b9dd8703ded709e0b7cc5da39f10 | private/check.rkt |
| private/normalize.rkt | a8ff5a2d146b99ac7ef07aa2680c3a37ff85849090170a515d4f7c6df3c90733 | private/normalize.rkt |
| main.rkt | 873ae488ff015039dc91aba321d1dfbaadd1fef7d4f5f109b9fd146d63f469ca | main.rkt |
| research/experiments/checked-core/verify.rkt | f691260f0de844fa21bbb779e51a2bdbcadb50cba4801fe1b06acd356c7d42c3 | private/checked-core.rkt |
| research/experiments/checked-core/evidence/elaborate-evidence.rkt | 045d2922528b6e879bdb08a448970cbd79e89c6384027bcf318db3df315ec5e9 | private/evidence-source.rkt |
| research/experiments/checked-core/evidence/scoped-evidence.rkt | c303bcab39f822665bd0184de7347cf4a88f79e9530bf351b89b0496c208b05c | private/scoped-evidence.rkt |
| research/experiments/checked-core/sharing/precise.rkt | 92f76ef3b5c021857e546354cf95e97c8ea2bdb09251bde01c6a80b08bc099c5 | private/precise-evidence.rkt |
| research/experiments/base-surface-next/pre-pie/language.rkt | dfd00d4d76ee0509ef3748e70bb3a04f795be2d2644631b9078c48abe9e87c8f | private/surface.rkt |

First four paths remain byte-identical. Independent verifier is the same audited judgment code: only relative imports and Ann/Decl extraction to private/evidence.rkt changed. Producer, annotation-aware scope tools and precise projection change only imports. Base adapter changes imports and source-check runtime boundary, leaving syntax lowering unchanged. New elaborator facade compares original source-checked snapshots and independently verified evidence with exact scoped erasure; opaque RHS differential replays the same checked source prefix but never exports the sealed body. Comparison, producer and verifier budgets explicitly separate from source budget. Source checking remains mandatory regardless of independent mode.

Original legacy master paths unchanged; no new Kernel rules. The package excludes research/docs/examples and tests/migration from automatic compilation/test traversal, since explicit migration runners deliberately include negative fixtures and historical candidate code. Regular CI explicitly runs those fixtures and legacy tests; no expected failure is silently skipped in declared gate.
