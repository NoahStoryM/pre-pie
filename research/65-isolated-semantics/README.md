# #65 原型：连续 λ、形参身份与局部定义

**隔离研究，不是公开语法。** 固定 #66 基线 6614d2aea1032180cda0204a5142ee9370fc7e30（不含其后诊断修复）。本目录仅保存研究差分、用例和回归器，不修改生产表层、Elaborator、Kernel 或独立验证器。暂不合并或发布。

## 复跑

    python3 research/65-isolated-semantics/run.py --root . --racket /path/to/racket

需要 Python 3.9+ 和 Racket CS（实测 8.16）。--root 提供固定 #66 源树；若 surface 文件已有后续修复，脚本从 Git checkout 取出固定 SHA 的旧 surface。逐项核对 11 个 Git blob identity（含 check、evidence-source、checked-core、normalizer、Elaborator、Kernel）。运行时只在内存应用差分，唯一环境适配是定位 elaborator.rkt 的 require；不写入生产文件。每个模块使用实际 surface、原 checker；PREPIE_VERIFY_SOURCE=0/1 两档。正例要求 checked-source trace 和对应独立验证 marker；典范样例额外用原 checker 的 scoped declarations，按 Global 声明顺序双射做精确结构比较。负例拒绝且无宿主 contract / budget 错误；本次输出人工核对了诊断文件、行列（非完整位置规格证明）。--batch 可选 common / extra / full / wild-shadow / wild-ignore / route1 / route2 / route3。

## 范围及实测

Racket CS 8.16 已完整复跑：**228 / 228 行为检查**，重叠案例故意用于差分，不是 228 条互不相同的定理。

|批次|数量|
|---|---:|
|连续 typed λ + 显式透明单绑定 let + 原普通应用（common）|28 × 2 = 56|
|RHS、作用域、证据补充（extra）|8 × 2 = 16|
|同组重名三策略（含 ordinary / ignored underscore）|11 × 2 × 3 = 66|
|三条立即应用路线差分|15 × 2 × 3 = 90|

### 连续 typed λ

仅在连续明确 typed telescope 末端获得最后的返回类型，沿原嵌套组构造已有 ann/λ/Π，保留独立绑定身份，不拼接未解析名字。实际六种 id 拼写 scoped type/body 精确一致（inline、nested head、ann、unannotated head + typed λ、嵌套 typed λ、零组链）。部分应用通过；错误中间标注、非连续任意计算拒绝。未引入宏生成 arbitrary RHS 的 top-level 推断。

### 显式透明 let 与抽象 let

最小透明定义试验仅单绑定，显式 T/B：

    (let ([v : T e]) : B body)

在 Base 解析身份后，以 (ann e* T*) 替换 v，其中 e*、T* 在外层，B/body 在新鲜 v 的 scope。生成旧核心语法：

    ((ann (λ (unused) body[v := (ann e* T*)])
          (→ T* B[v := (ann e* T*)]))
     e*)

unused 新鲜，不再将已编译树交给 surface 递归展开。不是未检查就直接 β 消去：dummy App 强制原 RHS 即使未使用也检查。RHS 仅展开一次；可能多次复制已解析语法，不宣称共享或运行时求值次数相同。

    (define (ok [w : Word]) : Word
      (let ([A : U Word]) : A w))

实际 core 为 Pi Word Word / Lam (App (Lam (Var 1)) Word)。未用 RHS 的合法 let 仍为 Lam (App (Lam (Var 1)) (Var 0))，错误未用 RHS 拒绝。重复内部 λ 身份、跨同名 binder 的自由变量捕获测试均由实际 checker 和独立验证器接受。opaque Alias、opaque 函数强行 refl、U:U、不成型 B、非递归 RHS 拒绝；large Π RHS/result 和依赖 witness 接受。

**抽象 let 的另一候选** 完全等同普通 ((ann (λ(v) body) (Π ([v : T]) B)) e)。它在抽象 v 下检查 body，保持 let/λ 等式，但上例 w:Word 不因具体 A:=Word 而通过。Sol 独立实测 4 例×两档（8/8，另计）：卫生抽象 let 宏拒绝类型特化，合法返回 U 的 A 通过，未用坏 RHS 拒绝，scoped App 保留。两种 let 均可派生，语义不同，需维护者裁决。

### 同组重名三候选

现状同组重名拒绝，嵌套遮蔽接受。三个额外内存试验：full（全部逐 binder shadow），wild-shadow（只重复 _，仍普通变量），wild-ignore（_ 不入 scope）。full 与逐层独立 λ scoped core 精确一致，第二域的 x 见前一个 x，正文 x 命中最近 binder。_ _ 的正文引用在 ordinary 策略取最后一个，在 ignored 策略（无外部同名）拒绝；若存在外层 _，ignored 策略可能落到外层，需另外裁决，不能静默修改现有普通变量语义。宏卫生区分不同 binding identity；record 字段、模式与 Σ 重复规则未放宽。raw result annotation adapter 遇重复组保守禁用。

### 立即调用三条路

给定 w:Word：

|表达式|路线 1|路线 2|路线 3|
|---|---|---|---|
|(let ([A : U Word]) : A w)|接受|接受|接受|
|((λ (A) (ann w A)) Word)|拒绝|接受|接受|
|((λ ([A : U]) : A w) Word)|拒绝|拒绝|接受|
|((ann (λ (A) w) (Π ([A : U]) A)) Word)|拒绝|拒绝|拒绝|

路线 1 为显式透明 let、普通应用不变；路线 2 **仅单一裸立即 λ，实参显式 ann 或内建 Word，正文显式 ann**，不是一般局部推断；路线 3 仅额外试验直接单一 typed 形参。实际路线 3 加一层零参数应用 (((λ ([A : U]) : A w)) Word) 却拒绝；经直接宏展开接受，ann 包裹的宏拒绝。因此检查前特化改变源码可接受性，不是检查后 β 优化。路线 2/3 均拒错未用参数、opaque 类型、无期待裸高阶实参；带 ann 高阶实参接受。普通 typed 多参数 ((λ ([w : Word] [v : Word]) : Word v) z w) 由 refl 保证返回调用处 w。**新多绑定 let、一般实参/正文综合、无 ann 的立即多参特化、一般 motive、共享或预算改善均未实现**，不计成功案例。

## 建议裁决

1. 连续 typed λ：GO 作为表层候选，保留组和中间显式义务。
2. 重名：先保持现状，或者明确采用完整逐形参 shadow；决定 _ 语义，再审视 Σ 的一致性与诊断。
3. let：若维护 λ/ann 统一优先，先选显式抽象 let；若确实需要透明局部定义，承认其是不同的源语言语义并独立指定。本实验验证透明 let 可派生，并未证明它应成为默认。
4. 立即特化：路线 3 有等价与零组反例，不建议。路线 2 暂 HOLD，等待真正作用域感知的局部综合及证据策略。

不扩张 #66 合入条件；不新增数学原语、公理或宇宙。不能从上述静态实验推出 PreRacket 求值顺序、计算次数或线性资源性质。
