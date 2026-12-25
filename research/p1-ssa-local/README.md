# P1 · 局部 `set!` 作为顺序绑定的新版本（隔离研究）

**候选，不是正式语言。** 父提交是草稿 [#83](https://github.com/NoahStoryM/pre-pie/pull/83) `49939d84256748879f6dba1cb0ad8e392aaddb14`（正式基线 `50afdf2102c4c07f3cc747b56932c8f5b83a59e1`）。本 PR 目标分支 `research/local-bindings-p0`，与 P0 正式迁移独立，不合入 master、不发版。先验证最小语义；不改变 #83 的已有规则，不把旧 P0 同块重复 define 的允许误称为新用户的裁决。维护者已裁决正式语言同块重复普通 define 禁止，P1 首先在未迁移的研究基线上进行；正式迁移需要独立应用该规则。旧重复 define 只用作 scoped Core 对照，不推荐作为最终公开语法。

## 数学动机与 PreRacket 对照

[PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186) 明确尽量派生已有机制、一般递归不进入可信归约、区分静态和运行期及理论与有限实验。实际核读 v0.5 参考实现 [865d51b](https://github.com/NoahStoryM/pre-racket/tree/865d51b009e3684ec08ca397a79ed661f85f5a07) 的 [README 中 unified set!](https://github.com/NoahStoryM/pre-racket/blob/865d51b009e3684ec08ca397a79ed661f85f5a07/README.md#L422)、[private/check/bang.rkt](https://github.com/NoahStoryM/pre-racket/blob/865d51b009e3684ec08ca397a79ed661f85f5a07/pkgs/pre-racket-lib/private/check/bang.rkt#L12) 与 [context-refinement 设计](https://github.com/NoahStoryM/pre-racket/blob/865d51b009e3684ec08ca397a79ed661f85f5a07/docs/architecture/v0.5-phase-1-context-refinement.md#L149)：

- PreRacket 检查 RHS 在旧环境、单值、RHS 返回后检查旧绑定资格（Copy 或已 consumed，禁止 live non-Copy），创建 fresh-version，保存 RHS 新类型/细化事实，新状态重写为 set-version!，结果为 Void；旧快照不改变，另有 view、iteration、join 及线性状态规则。
- Pre-Pie P1 **不是 Racket 可变位置和并不返回 Void**，也不引入 PreRacket 的实体资源、分支 join、一般递归或存储。它只借鉴“RHS 见旧值，后续绑定见新值”的思想，定义为局部顺序透明绑定语法，无赋值 Kernel 或运行时状态。

在 Γ 下检查 e₀ : A₀，具有新鲜 canonical ID x₀；每个 RHS eᵢ 在包含前序稳定版本的 Γᵢ−1 中检查或综合 Bᵢ，Bᵢ 可以依赖前序值。增加 xᵢ : Bᵢ := eᵢ，后续源码名 x 解析至 xᵢ，旧版本作为原 Context entry 完整保留。没有 Aᵢ = Aᵢ−1 的限制，也没有追溯性变量重命名/替换。

```racket
(define (go [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (define x : Word a)
  (set! x (f x))
  (set! x (g x))
  x)
```

派生为 `(let* ([x0 : Word a] [x1 (f x0)] [x2 (g x1)]) x2)`（实际新鲜身份，不是文本替换）。`set!` RHS 检查一次，宏只展开一次；前版本及未用 RHS 的已检查 witness 和 P0 dummy App 證据仍保留；可以经同样 β 归约，但不声称消除所有重复归约或有一般性保型新定理。依赖类型中的定义相等只在稳定透明定义环境内成立；现有抽象 λ、opaque 和 Type0 大/小规则不改变。

### 版本、旧闭包和证明

```racket
(define (capture [a : Word] [b : Word]) : (= Word a a)
  (define x a)
  (define (old [q : Word]) : Word x)
  (define p : (= Word x x) (refl Word x))
  (set! x b)
  p) ; old closure 和 p 仍指向 a
```

旧 proof 不会变成 (= Word b b) 的证明；旧 closure 的结果也不追溯改变。两个互不相等的抽象 Word 参数提供反例。类型变化和依赖类型举例：

```racket
(define (types [w : Word]) : Word
  (define T Word)
  (define v : T w)
  (set! T (Pair Word Word))
  v) ; v 的旧类型仍归约为 Word

(define (new-type [w : Word]) : Word
  (define x Word)
  (set! x : x w) ; 可选研究形式，类型 x 也在旧环境中解析为 Word
  x)
```

### 待裁决的语法：是否保留 inline 标注

本候选同时支持 `(set! x rhs)` 与 `(set! x : B rhs)`，第二种完全等同于 `(set! x (ann rhs B))`，不是旧类型约束。只在 RHS 能综合类型时省略标注；裸 λ/pack 不猜类型，即便结果不使用，仍拒绝。推荐保留可选 inline 标注以对齐 define/Typed Racket；如果维护者希望 set! 最小语法，完全可以只保留 ann 入口（数学语义不变）。`set! x : x w` 验证类型和 RHS 皆见旧版本。

## 词法范围的保守候选（需维护者裁决）

- 只在同一个数学 body 的前导局部非递归 define 序列，针对先前具名 define（包括局部函数和后续版本）；未声明、顶层或输入参数、外层局部、普通 let/let* 的绑定、抽象 λ/匹配字段不能作为目标。局部 define 遮蔽参数后，新局部名可以 set!；匿名 `_` 无可重绑身份。拒绝 out-of-body、作为实参/结果值、最后一个 set! 无结果；不引入 begin、named let、条件合流。
- 先前 define 与不可失败 match-define 混排时，非遮蔽的先前局部名仍是同一顺序 continuation；若模式字段遮蔽原名，不能据旧身份夺权。一般嵌套 let/λ/match 分支开始新 body，必须在其中重新定义自己的名字；不得写外层或跨分支 join。未来可选择扩大可重绑的局部参数/let 名范围，但那是单独裁决，需明确词法作用域与后继控制流，不做当前默认。
- 真实 Pre-Pie 关键字身份而非字符拼写；原生 require 的重命名、prefix 与宿主宏模板卫生支持。Racket host set! 不能冒充数学关键字。宏生成的局部 define 与 set! 具有同一卫生引入身份，允许；宏捕获调用者同拼写但不同词法身份的目标，拒绝。普通变量同名 set! 的数学应用仍可用。
- 只是 surface 的 body 降低。无需新增 Kernel 节点、源 marker、normalizer/独立 rechecker、P0 源判断或 P0 evidence producer 代码；已有小宇宙/大 Σ 限制照旧。不扩大匿名/重复参数规则，不自动采用任何未裁决正式P0迁移。

## 可执行验证

`basic.rkt`：顺序调用、类型变化、旧 RHS、自我依赖、旧 closure/proof、旧类型别名、局部嵌套、pattern continuation、大 Σ 居民、匿名、关键字遮蔽、typed RHS。
`hygiene.rkt`、`module-client.rkt`：两次各一次 RHS/set! 宏展开、宏引入的 binder、卫生遮蔽、重命名/prefix/重导出。
`negative_cases.py`：范围、旧版本不可变、未使用错误 RHS、裸 λ/pack、Type0、大/小类型、host mutation、非法宏目标、typed 错误输入。负例需准确源码位置，不把 budget/host contract 异常误称拒绝。
`compare.rkt`：精确 scoped Core 比较 set!、历史重复 define（只作对照）、同名 let*、新鲜 x0/x1/x2 let*；归约后同直接组合。未用 set! RHS witness 不等于直接返回的 scoped Core，仍保留，β 归约才相等。inline 标注与 ann scoped Core exact。

运行：
```sh
python3 research/p1-ssa-local/run.py
```
双模式（source-only / independent Checked Core）。有效 trace 两模式逐字节一致；在迁移 suite 的 surface 组加入 P1 独立入口，外部 Racket9.3 CI 随研究 draft PR 跑。独立审查及 CI 结果需另行确认；不是合并授权。旧 frozen 可信数学核心文件完全不变。

## 本地实测（CS 8.16）

- P1 66/66 双模式：4 正模块与 29 负例，全部指定拒绝/通过，source/independent traces 一致。三组精确 scoped 对照（顺序/新鲜版本、未用 RHS、inline/ann）通过，宏两次运行每次各两次声明/RHS展开（每个调用一次）。
- P0 68/68 双模式及原二组 exact、unused RHS witness、三深度预算与预算0拒绝均通过。
- Frozen core 与 checked-boundary 合计 185/185；kernel ordinary 46/46、independent 30/30、legacy CLI 已通过。其余旧 surface/math/docs CI 及本地回归待完成确认，不以本地 8.16 冒称 9.3。
- PreRacket [eval.rkt](https://github.com/NoahStoryM/pre-racket/blob/865d51b009e3684ec08ca397a79ed661f85f5a07/pkgs/pre-racket-lib/private/eval.rkt#L663) 真实按新 version 存解释值并返回 void，[lower.rkt](https://github.com/NoahStoryM/pre-racket/blob/865d51b009e3684ec08ca397a79ed661f85f5a07/pkgs/pre-racket-lib/private/lower.rkt#L732) 生成新 Wasm local；P1 本身没有可变版本环境，只消去透明局部定义。二者的运行时机制不混为一谈。
