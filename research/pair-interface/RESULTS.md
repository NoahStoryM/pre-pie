# 隔离实际回归回执

- 冻结基线：`a8d3d7b4294dfbc290b9b61ee85aa588fcf9f7a5`。
- 研究补丁 SHA-256：`0d69eba76a9bf66e2007cdaecf3b495f07a443cb06ca2ae197eb93f30ab05052`。
- Racket CS 8.16，执行 `python3 research/pair-interface/run.py --root <冻结基线副本> --racket <Racket 8.16>`，exit 0。
- 3 个正例模块 × 2 模式全部通过；18 个独立负例 × 2 模式全部正确拒绝；旧教程/ctp/构造迁移的 14 个真实入口均在独立重检档通过；旧 pack-synthesis 正确拒绝；stock CLI 通过。除临时 surface patch 外，原始 private 文件逐 SHA 保持不变。
- `raco test tests/core-test.rkt` 未执行成功（本地最小 Racket 缺少 raco test/rackunit）；正式 9.3 CI 不等同于已应用 patch 的复跑，不宣称完整回归。
- 此处不是全部历史重跑，仍按冻结基线留存完整历史。没有生产修改、合并或发版。

原始 stdout SHA-256：`6047cbaf0d2f22350b28b348b285f447102e3a8bfecdf4798da1015558523c3a`。

```text
PASS positive.rkt independent=0
PASS first-class.rkt independent=0
PASS modules.rkt independent=0
REJECT large-domain-pair independent=0
REJECT large-domain-first independent=0
REJECT large-family-output independent=0
REJECT large-ordinary-cons independent=0
REJECT large-ordinary-cdr independent=0
REJECT large-domain-second independent=0
REJECT neutral-eta-not-defeq independent=0
REJECT nonvariable-not-abstracted independent=0
REJECT duplicate-shadows-first independent=0
REJECT old-unary-car-not-projection independent=0
REJECT old-unary-cdr-not-projection independent=0
REJECT old-family-cons independent=0
REJECT bare-project independent=0
REJECT project-no-arity independent=0
REJECT pack-no-expected-type independent=0
REJECT old-pair independent=0
REJECT old-1st independent=0
REJECT old-2nd independent=0
PASS positive.rkt independent=1
PASS first-class.rkt independent=1
PASS modules.rkt independent=1
REJECT large-domain-pair independent=1
REJECT large-domain-first independent=1
REJECT large-family-output independent=1
REJECT large-ordinary-cons independent=1
REJECT large-ordinary-cdr independent=1
REJECT large-domain-second independent=1
REJECT neutral-eta-not-defeq independent=1
REJECT nonvariable-not-abstracted independent=1
REJECT duplicate-shadows-first independent=1
REJECT old-unary-car-not-projection independent=1
REJECT old-unary-cdr-not-projection independent=1
REJECT old-family-cons independent=1
REJECT bare-project independent=1
REJECT project-no-arity independent=1
REJECT pack-no-expected-type independent=1
REJECT old-pair independent=1
REJECT old-1st independent=1
REJECT old-2nd independent=1
MIGRATED PASS docs/tutorial-zh/examples/01-functions.rkt
MIGRATED PASS docs/tutorial-zh/examples/02-products.rkt
MIGRATED PASS docs/tutorial-zh/examples/03-records.rkt
MIGRATED PASS docs/tutorial-zh/examples/04-equality.rkt
MIGRATED PASS docs/tutorial-zh/examples/05-client.rkt
MIGRATED PASS docs/tutorial-zh/examples/05-facade.rkt
MIGRATED PASS docs/tutorial-zh/examples/05-provider.rkt
MIGRATED PASS docs/tutorial-zh/examples/06-math-library.rkt
MIGRATED PASS docs/tutorial-zh/examples/07-typed-lambda.rkt
MIGRATED PASS docs/tutorial-zh/examples/ctp/client.rkt
MIGRATED PASS docs/tutorial-zh/examples/ctp/endomorphisms.rkt
MIGRATED PASS tests/migration/constructions/positive.rkt
MIGRATED PASS tests/migration/constructions/provider.rkt
MIGRATED PASS tests/migration/constructions/client.rkt
MIGRATED REJECT pack-synthesis
Integer : U = Word
PairOf : (Pi ((x1 : U)) U) = (lambda (x1) (Sigma ((x2 : x1)) x1))
Point : U = (Sigma ((x1 : Word)) Word)
Twice : (Pi ((x1 : (Pi ((x2 : U)) U))) (Pi ((x3 : U)) U)) = (lambda (x1) (lambda (x2) (x1 (x1 x2))))
Four : U = (Sigma ((x1 : (Sigma ((x2 : Word)) Word))) (Sigma ((x3 : Word)) Word))
type-field : (Pi ((x1 : Word)) U) = (lambda (x1) Word)
value-field : (Pi ((x1 : Word)) Word) = (lambda (x1) x1)
PASS stock CLI and untouched original private sources
```
