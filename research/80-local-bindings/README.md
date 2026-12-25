# #80 P0 · 非递归透明局部绑定（正式迁移草稿）

基线 **50afdf2102c4c07f3cc747b56932c8f5b83a59e1**。本分支依据维护者裁决迁移透明局部绑定，基于 master 而非把研究草稿直接合并；仍为独立草稿，不合并、不发版。原 [#83](https://github.com/NoahStoryM/pre-pie/pull/83) HEAD 49939d84256748879f6dba1cb0ad8e392aaddb14、tree f0a5fefd9a91bd6ffd7d7e65080e25cdc777444e 完整保留为试验与反例基线。承接 [#80](https://github.com/NoahStoryM/pre-pie/issues/80)、[#65](https://github.com/NoahStoryM/pre-pie/issues/65)、[#67](https://github.com/NoahStoryM/pre-pie/pull/67)、[#74](https://github.com/NoahStoryM/pre-pie/pull/74)、[#76](https://github.com/NoahStoryM/pre-pie/pull/76) 与 [PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186)。不改变 #81，不预设后续采用此设计。

## 候选使用方式

```racket
(define (f [w : Word]) : Word
  (let* ([T Word] [x : T w]) x))

(define (g [w : Word]) : Word
  (define T Word)
  (define x : T w)
  (define (id [p : T]) : T p)
  (id x))
```

- `(let ([x rhs] [y : Type rhs] ...) body ...)` 并行：每个 RHS 及其类型标注在进入该组前的环境综合/检查。同组具名允许重复，正文取最新绑定；所有 RHS/标注仍见旧环境，所以同名外层绑定仍可引用。
- `let*` 为顺序组，每次扩展一个透明局部定义；后续 RHS 及其类型可依赖先前定义，同名允许顺序遮蔽。两种形式均允许零绑定、重复匿名 `_`（每个 RHS 仍检查；在数学表达式中引用 `_` 拒绝）。
- 内部 `define x rhs`、`define x : T rhs`、带类型局部函数头、相邻独立签名 `(: f T)` 后的 `(define (f x) ...)` 经同一顺序机制。仅前导定义与末尾单个数学表达式；局部定义非递归，同一正文块的普通具名 define 禁止重复，允许嵌套块及外层合法遮蔽；前向引用不可获得新绑定，明确有外层同名时 RHS 仍见旧绑定。独立签名 (: _ T) 禁止，内联匿名定义仍检查。普通 define 重复门不扩张为对旧 match-define 模式字段遮蔽的新禁止。**不同于 Racket 的内部定义相互可见/递归规则。** 不引入 named let、letrec、局部宏/记录声明或一般递归。
- 可省略绑定类型当且仅当 RHS 能综合；已有 `ann`、typed λ、应用及变量等可综合，裸 λ 与 pack 未提供自身类型时拒绝（即便无使用），有显式 RHS 期待类型时通过。结果 `: B` 可省略：在有外层期待类型时按其检查正文，否则正文需能综合。不尝试从后续使用反推 RHS 类型。
- `match-define` 保留原抽象 split 路线，能与局部 define 混排；字段不是具体投影替换。例如即使 RHS 是 `(marked Word w ...)`，解构得到的抽象 `A,x` 不允许直接声称 x : Word。匹配及 list* 在真实局部名字还具备词法身份时建立依赖；然后由源判断消去定义。已注解或直接 ann 的可见 List shape 支持；不承诺任意 RHS 推出 List shape，也不扩展旧有限 expected-type/motive 适配器。
- 使用真实 Pre-Pie 词法关键字；可通过原生 require 的 rename/prefix/re-export 调用。宿主 Racket let/let* 不冒充数学形式。宏可以产生绑定、RHS、类型与前导 define，使用处词法遮蔽保持。记录曾发现的 bug：host-let 误报宿主内部位置、透明函数类型别名下 leading macro 重复；迁移仍用真实 host binding 拦截并复用已降低的 λ 正文。在正式迁移中，尾宏若产生定义定位到调用处缺末尾表达式；自引用/前向缺名在现有绑定解析失败后给明确诊断。未见名字通过私有 surface syntax 的实际子节点传递词法身份（不是字符串或跨 scope 丢失的 syntax-property 数据）。

[marked.rkt](marked.rkt) 是 #80 两个完整原例及推断 q 的第三种变体。它们都是大 Σ 的**居民**，并未将 Marked 声称为 Type0 的居民。[basic.rkt](basic.rkt)、[hygiene.rkt](hygiene.rkt)、[module-client.rkt](module-client.rkt) 覆盖上述交互。

## 数学区别及派生

在 w : Word 下，透明定义 T : Type0 := Word 后可用 T ≡ Word 检查 w，因此

```racket
(let ([T : Type0 Word]) : T w)       ; GO
((λ ([T : Type0]) : T w) Word)       ; REJECT
((ann (λ (T) w) (Π ([T : Type0]) T)) Word) ; REJECT
```

λ/ann 的抽象检查不变，合法依赖立即应用仍可通过；并未特化应用、恢复 #:motive 或增加等式规则。Opaque 名字通过局部别名仍保持不透明。任意透明类型的定义相等并不意味着所有类型可以作为 Type0 居民。

内部源标记 `#%local-definitions` 是**候选 elaborator 输入语法**，不是 Kernel 构造、公开 Base 关键字或证明。surface 为各局部绑定分配新鲜 canonical ID；并行 RHS 同外层环境，顺序嵌套。候选源检查器为已经检查的 value/type 设置透明 context entry，不增加 de Bruijn 槽，lookup 按穿越的真实抽象 binder 数弱化已检查 value/type。RHS 只在绑定引入时综合/检查一次；随后引用不再展开宏或把 unchecked 表达式插入作用域。正文检查时使用透明 substitution。每个 RHS 还保留为 checked dummy beta-redex：

```text
  body[e/x] 已在透明定义环境下检查，类型 B[e/x]
  App (Lam (shift body[e/x] 1)) e
```

这是 #67 路线的派生证据。证据 producer 为该 Lam 带 Pi(domain, shifted B) 的 Ann，旧独立 rechecker 验证整棵精确 witness，包括无使用的 RHS。App 本身是普通已接受的 Core beta-redex；不能用“抽象 (λ (x) body) 先检查再立即应用”替代。源检查与 evidence producer 精确 scoped 对应；这仍是有限可复现实验，不是一般保型/消去证明。

**限制：** `(let ([A Word]) : Type0 A)` 可在小类型形成位置使用；当前不支持用 let 本身形成仍然大于 Type0 的类型（例如 `(define (mk [w : Word]) : (let ([A Word]) (Σ ([B : Type0]) B)) (pack Word w))`）。本候选的形成路径需要其结果可综合为小类型；不是单宇宙理论中的不可能性定理，也不是拒绝大 Σ 居民或不允许大类型作参数。若需要一般大类型 formation 正交性，可另行研究不泄漏未验证 RHS 的源证明机制，不能引入 Type1 或把大类型谎称为 Type0 居民。相关反例锁定。

## 隔离策略

原 #83 分别复制 source checker 和 witness producer。正式迁移移除这两份大副本：唯一新的 private/source-locals.rkt 提供透明 context entry、lookup 弱化、同组 RHS 综合和 dummy App 外壳折叠；既有 private/check.rkt、private/evidence-source.rkt 各仅插入显式 source-local hooks，分别使用原 Core shift 与原带证据 shift、不同 App/Lam/Ann 构造，其余数学判断不变。没有把独立 Checked Core 验证和源检查合并。

私有 source marker 仅在 elaborator 的明确 #:surface-locals? #t 模式下识别；Base 初始化调用显式开启，source-checked 保存该模式用于独立 producer 和 opaque replay。默认 raw API / raw CLI 保持原语法，连旧 raw 用户把 #%local-definitions 当普通全局名的情形也不切换模式。不使用源码中任何同名 symbol 的全树扫描。公开 Base 不导出该标记，使用或绑定其保留拼写直接拒绝；私有 surface 元数据也不等证明。新 trace 可通过 tests/migration/replay-source.rkt --surface-locals 显式重检；旧 trace 不需要该开关。模式开关不绕过任何数学检查。

保持 private/core.rkt、private/normalize.rkt、private/scoped-evidence.rkt、private/precise-evidence.rkt、private/checked-core.rkt、private/evidence.rkt、kernel.rkt、main.rkt 字节不变。旧 CI 对 source checker 字节冻结的检查不被直接删掉：迁移补丁 tests/migration/source-local-hooks.patch 仅包含小型 hook 插入，反应用于候选的**临时副本**后必须与固定旧 source checker 原件逐字节相同、producer 必须还原基线 SHA；CI 额外执行两套实际 source 引擎在 mode-off 的精确 scoped 与行为差分（4 正例、4 budget0 无判断、4 拒绝、1 legacy 普通 marker 名），并保留核心、正规化器、旧 CLI 文件冻结及增加独立重检器相关文件 SHA 门。所有旧历史 fixture 和 budget 门保留，不改核心数学规则。

## 可执行验收

从仓库根目录在 Racket（研究实测 CS 8.16，正式 CI 9.3 待确认）执行：

```sh
python3 research/80-local-bindings/run.py
racket research/80-local-bindings/budget.rkt
```

run.py 自动建立独立 collection 挂载，九个正模块（含独立复审的三个正例与正式迁移正例）与34个预期拒绝各跑源检查/独立重检，86 次；每个成功 closure 均必须有对应 independent verification marker，正例两种模式的序列化 trace 完全相同。负例独立文件检查诊断和源码位置，不把 budget exhausted/contract violation 当预期拒绝。精确 scoped 对照：
1. 单绑定 let / let* / 内部 define / 手写 ordinary dummy λ 应用 / 推断 RHS 5 种 scoped type+body 完全相等，归约后与直接返回值一致；
2. #80 两个 Marked 例与推断 q 例 3 种 scoped type+body 完全相等。

budget.rkt 用有限重复引用函数链显示 erased-Core 节点数：depth1=25、4=271、8=4583，均 source/independent GO；budget0 预期 no judgment。宏只展开一次不代表最终 witness DAG 共享或归约成本线性；复制 witness 仍可膨胀，不提升现行预算，不把耗尽当类型拒绝。

旧 constructions/match-binding suite 各有一条历史“let 未实现”的负例，候选仅将其替换为 letrec/parallel-forward 拒绝；原正语义保留，并新增本研究双模 suite 为 surface CI 子项。现行教程/模块/构造/typed λ/Type0 回归对照；教程已迁移两种 Marked 例和独立08局部绑定例，保留旧 typed λ 的实测写法。独立测试及正式 CI 尚需维护者审查，不凭有限测试宣称一般完备性或发布。


## 独立交叉复审

原 #83 历史候选的 Sol 独立隔离归档 `PrePie-80-Sol-Candidate-Review.zip` SHA-256 `4ae8391a36f2022d5a09459134006f6a5df63cc9c7b81be3d3cb1e0a55234ddd`，锁定 #83 原研究最终 surface SHA `dcb1551bc8788a524483d91a356f46c0d73a004c5d34cd4e50c5a5d1bcd15113`。实际 CS8.16 双模16/16（每模5正、2语义拒绝、1大类型 formation 明确限制），原始 macro twice 反例从两次改为恰一次，带 compile-time seen? 的原误拒绝转通过；多层 λ/Π/J/split 的 de Bruijn 弱化、opaque body 与独立重检通过，抽象 match-define 与错误无用 RHS 仍拒。其四件简洁 fixture 已单独纳入本目录 `sol-*.rkt`，除 raw-witness 的相对 import 路径改为本目录外原样，来源为上述独立归档。精确 witness `Lam(App(Lam(Var 1),Var 0))`，归约 `Lam(Var 0)`，原始 RHS 必留。进一步通过不代表一般保型证明或正式合入授权。

## 历史正式迁移第一轮验收（CS8.16，旧同组禁重裁决）

- 原 #83 68/68 与 Sol 16/16 历史记录单独保留；本迁移新 suite 86/86，2组 exact，Sol exact unused-RHS witness，成本深度1/4/8=25/271/4583、预算0无判断；显式 source-mode 边界通过。中文教程 40/40 源+独立重检。
- mode-off 旧/新引擎的 13 个 exact/行为比较通过；反应用审计恢复旧 check SHA 5c748756267ea878945cf62bb2651cc22d49b9dd8703ded709e0b7cc5da39f10 及原 producer SHA b7dc105f6caf73196602b093129ae1386a1f0605ae3f4262db0d2cb791bb87a4。
- 旧 constructions/pair-interface 各52、Type0/match 各36、module64+4 cold、typed λ80+6 exact、core156、boundary29、CLI、kernel46+30、ordinary API 与35/30声明的 typed-math 原始重放均本地CS8.16通过。完整历史重放、正式 Racket9.3 CI 仍作为草稿验收，不把上述有限运行当作一般数学证明或合入授权。
- 旧禁重规则正式历史候选 #87 初始 HEAD 2118a19a、tree 180cc9249 的源码摘要：surface 80b3d8d892eb1e75dd39f085ac4bab696c37847221b89c1cacea8c8228d06c95；source-locals 6f2e3f7b7065a51002912ea399d48746748ed8cec57deaa34a7e7dba326facdd；check 54a849b6372c693a81d18fba785fffd2b2c0980a0a1e4f911f5d30571cd4997e；evidence-source 8cbb8fe593fc38ee5454efacc8860bf9b6ba7836fdf38cd05b0826e22b54c251；elaborator fe87f7a8ea6fb43f83a7ec8d0c1ac78705d9daa707ce185c0475be1a0a255fa8。本次86双模日志SHA 4e9c6a27133839c10103cd9bf50f3c7964655f191c78d40a7cba86f0a659d984。教程日志SHA aa6587c1bbd7d38ba94ccc13b827770294eb3f5429b342150df5dd7ac0e079bd。


## 最新同组遮蔽裁决

在 #87 初始候选（2118a19a）验收后，维护者替换了旧同组禁止重名的规则。原载体与原反例保存在该历史提交。Base lambda/Pi/Sigma/let/let* 的每个绑定槽独立新鲜化，按顺序建立词法环境；后继依赖域仅见先前 binders 中最新同名者。并行 let 的全部 RHS 与自身标注仍见旧外围环境，正文取最后绑定；let* 后续 RHS 则见前序最新绑定。匹配可见 List 形状缓存以真实最近的名称身份为准，后绑定不可见形状也须隐藏先前缓存；已编译的先前域身份不被后来同名捕获。

普通作用域的同名顺序不扩散至普通内部 define 重复门、Record 字段、模式或显式 split/J motive。旧 raw 核心语法的 distinct 约束不改，Base 用真实新鲜 canonical IDs 派生多元组为一元槽。三个原拒绝 fixture 均在新规则下明确转正（构造 ordinary-duplicate、typed-lambda duplicate/nested-head-duplicate），不会静默删除原证据。没有立即应用特化。

binder-equivalences.rkt 比较10组 grouped/nested/renamed exact scoped Core；binder-positive.rkt 检查 partial application、Pi/Sigma近绑定、并行/顺序同名 RHS、宏卫生/once、visible-List shape；独立反例检查最近绑定不正确的 proof/type、旧模式/record/motive重名仍拒。

同组遮蔽 revision 最终本地 CS8.16：108/108 双模式；2 组既有 exact scoped 对照及10组新 repeated-binder exact 对照（含 Σ 的第二同名域、ann binder 与 λ 不同名字）；Sol unused exact witness、成本25/271/4583及 budget0 拒无判断、source-mode 边界仍过。日志 SHA256 0b9d77395e9beaabc800fd0bc8f689411f4ea52d98ac310189575a65718bb3d6。构造原52次（6正20反）、typed λ原80次（11正29反及6 exact）、显式积52、Type0 36、match36、module64与4 cold、教程40均重新通过。旧 source-mode off 引擎、核心、正规化器、独立重检及显式 source mode hooks 与初始#87字节相同；旧精确预算31,542,480和41,558,084各通过、一差无判断。最终 surface SHA256 2588a4ee2328a776ccda2ddcd2eb62344b31b1e8ce33588d42d2d0e031b33ac5。不改变未裁决的立即应用策略。
