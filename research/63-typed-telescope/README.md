# #63 · 复用已有值名的依赖 Σ 与 Null 尾 list：隔离研究

Frozen baseline: NoahStoryM/pre-pie commit 2529ea51d504e920b495b0cdc0dbcccfdc43bdfc; exact local Git object archived to a separate directory. Source brief: issue #63 comment 8036325041. No production source changed or branch/PR opened by Terra. Only patch is on the isolated copy's Base implementation private/surface.rkt; Kernel, normalizer, elaborator, checked core, primitives and old cons/list untouched. Racket CS 8.16. Finite evidence, not a correctness theorem.

## Reproduction

This research directory is added to the repository; production source is not changed. The runners create disposable exact-baseline checkouts and apply only typed-telescope.patch. From the repository root, with Racket CS 8.16 and Python 3:

    python3 research/63-typed-telescope/replay.py --repo . --racket racket --logs /tmp/pie63-terra-logs
    python3 research/63-typed-telescope/independent/replay.py --repo . --racket racket --logs /tmp/pie63-sol-logs

Use fresh log directories. Terra uses relative #lang s-exp; Sol uses #lang pre-pie with isolated collection binding. The scoped checker compares erased scoped core and opacity via global ordinal bijection; the annotation-aware comparison also compares raw scoped types and RHS terms, including opaque bodies. Independent recheck exercises the existing core. Zero budget is no judgment. The prototype uses separate expansion counters; it does not establish a strict total-step budget or general hygiene theorem.

Final reviewed patch SHA-256: 3295dbc6abcaf4303cbbcae24dcecce11c73b552162f53f2e5da536e41002d7f.

## Candidate semantics
* Distinct experimental names, hygienically resolved against exact exported syntax bindings; old list and two-argument cons untouched. Interleaved argument count exact: cons exactly four, list even (including zero). Emit one ann with ordinary cons/Null and nested Sigma. Never use type inference failure or budget exhaustion to disambiguate.
* Outer list-headed native macro transformations on values recursively applied before deciding whether a value is a bare identifier. A bare identifier resolving via existing local-ref (bound-identifier) or global-ref (free-identifier) gets fresh canonical Sigma binder. Import aliases of same origin resolve to same anchor. (ann a A), (f a), (lambda ...) and other expression syntax are nonanchors regardless of definitional equality. Identifier transformer support not introduced: frozen Base only handles list-headed native transformers.
* Current type compiled in original lexical environment, then resolved canonical origin IDs replaced by previously chosen fresh IDs only inside this type. No string substitution; same spelling with different local scope remains distinct. Type-contained inner binders already have fresh canonical symbols and cannot be rewritten inadvertently. Values compiled exactly once from original lexical env after outer native macro transformation; no abstraction on value expressions. First value's type unchanged by its own binder. No normalizing/inlining/revealing values to choose anchors. General-expression fields have fresh inaccessible binder; earlier identity mapping persists across them. Null terminator not a new universe primitive.
* Duplicate policy provisional: typed-cons only head introduces binder, so repeated terminal value (typed-cons A a A a) is legal. For typed-list, duplicate same canonical anchor anywhere is rejected, even final field (all list fields introduce Sigma over Null tail). Distinguish same-spell/different-binding from same binding across aliases. Alternative allowing repeated last list value or rejecting only actually referenced repeated anchors needs maintenance decision. No silent shadowing.
* Scoped family in (typed-cons A a (= A a c) p) is Id A x c. Calling builder with c:=a produces Id A x a; not same as selecting (typed-cons A a (= A a a) ...) directly, whose family is Id A x x. Actual negative fixture tries to convert former to latter and rejects. Explicit annotation supports other intended dependencies.
* p : Id A a a cannot be silently rewritten to a proof about arbitrary Sigma binder x. Tail type Id (Id A a a) p p abstracts only a, leaving p in original context; frozen ordinary checker rejects ill-formed type. No fallback to constant family.
* Existing two-argument cons is checking-form, not synthesizing function; typed-cons is elaborating binding form, not first-class curried function (partial application cannot capture future source binding identity through runtime values). Explicit family-cons can be ordinary first-class term with family passed intentionally. Legacy list even arity and candidate typed-list even arity collide; use separate names for now, explicit mode possible, eventual migration requires deliberate breaking decision.

## Test coverage
Positive module: local variable dependency, list proof, large U field (large Sigma not forced into U), empty/single/multiple list, anonymous intermediate, general application, annotated nonanchor, macro-to-name, external underscore and genuine underscore anchor, same-type distinct names, inner shadowing, hygienic same spelling in generated lambda, renamed global, cross-alias identity, bare lambda, projection beta for head/tail and nested large list, repeated terminal cons, transparent global vs its equal lambda body, explicit family, and substitution order. Companion hand.rkt explicitly states all families; raw evidence comparison avoids merely testing convertibility. once-run checks macro expansion occurs exactly once using phase-level counter. Negatives include malformed cardinality, wrong first/intermediate/last field, wrong lambda expected type, U:U-like small-universe claim, unbound value, duplicate list alias, impossible proof family, application is nonanchor, substitution-order mismatch.

Negative logs identify Racket source syntax failure vs stock source checker failure, preserving source locations. For verification mode, a source rejection stops requested module before independent verification; marker from helper modules is not evidence that invalid requested module passed. All source failures expected independent of mode. No general proof of macro hygiene, imported origin consistency, arbitrary record syntax/property correctness, budget bound or existing package migration. Experiment uses #lang s-exp "../base.rkt" directly to pin the exact local source rather than depending on ambient installed pre-pie collections. Production #lang pre-pie packaging/old syntax migration remain untouched.


## 独立数学审查及交叉复审

Astra 独立在精确冻结基线上实测手写降解：21 条正例声明、6 个负例模块；负例为类型拒绝而非预算耗尽。形式化边界：以 Γ 解析 A、a、b，仅当 a 经约定语法阶段成为已绑定标识符时，把 B 中对应身份的自由引用重绑为新 x；其余表达式建立不可引用的新鲜绑定，B 保留原自由引用。在 Γ,x:A 下确认 B' 合法，再按 B'[a/x] 检查 b，使用既有 Σ 引入规则。List 是同样的 telescope，以 Null 为尾，逐项检查值；不需 U:U，不添加原语。

这不承诺任意表层文本代换稳定。例如 a,c:A，先绑定 a 得到 (Σ ([x:A]) (= A x c))，然后代入 c:=a 得固定右端点；先将原表层 c 换成 a 再重新展开得到对角族。两族通常不定义相等。若先解析为带独立 binder 的语法树，再做捕获规避的正规代换，则已有 Σ 的代换引理依然适用。宏是语法绑定工具，不是普通函数对值的运算。对 p:(= A a a) 不能自动把自由证据变成 x 的证明；须拒绝。

独立 Sol 在最终同一 patch 上运行 22 模块（14 正、8 负）×两检查路径，44/44 合预期；六组手写 ann/Σ 共49项 scoped declarations 精确匹配。初版误把 typed-cons 末值当作第二绑定，拒绝 (typed-cons A a A a)，已由 Terra 修复并经 Sol 复跑。Sol 验证同值非同身份、导入重命名/别名、同形不同卫生作用域、内部遮蔽、Null/null 外部遮蔽、zero-curried (a) 不成为 anchor、annotation 不成为 anchor、宏展开揭示裸标识符，以及既有 list 保留语义。

Terra 最终 38/38 模式检查、33/33 scoped 及 33/33 annotation-aware 对照；独立 replay source 两模块，零预算无判断。Sol 额外 44/44 和 49 项对照。各自计数不同，不能相加为不同数学定理。

## 待维护者裁决（研究原型 GO，公开语法未定）

1. 保留 typed-cons/typed-list 独立入口，或确定迁移机制后显式更名。旧 (list A a) 是两个值且能良构；新写法是一项。不得依据元数/类型试错暗猜。
2. 当前候选允许原生 list-headed 宏展开为裸标识符后绑定；普通 (ann a A)、(a)、(f x) 不绑定。Astra 保守主张原始标识符方案亦可讨论。固定阶段和 canonical binding identity，而不是定义相等或归约结果。
3. 当前 typed-list 重复同一身份（含末项）明确拒绝，亦包括同源导入别名；另可选择末项无依赖时允许或明确遮蔽策略。普通 typed-cons 尾值不建 binder，重复合法。
4. 现有检查式二参 cons/list 与一等 family-cons / pair-cons 职责独立；后者显式提供类型族并支持部分应用。四参绑定形式不是一等函数，不宜静默混成同一调用机制。
5. 保留显式 ann/Σ、family 参数表达其他家族；不得因 ill-formed abstraction 静默恢复常值族。
6. 正式采用前仍需维护者指定公开语法、迁移路线、精确整体展开预算和更多 module schema/record 覆盖。Kernel、master、#65/#66 均未修改或合并。
