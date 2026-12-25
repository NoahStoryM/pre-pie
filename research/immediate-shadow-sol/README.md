# #84 后续独立研究：位置绑定、同组重名和相邻应用 spine

**研究草稿，不合并、不发版。** 保留 #84 历史 HEAD 9c6d4fda3052d71cdcfde9adfe745d8c5190661d、tree b163597455a7dd2eca714f4a075c625e9b690295 与原始反例。实验在精确 #83 独立基线 49939d84256748879f6dba1cb0ad8e392aaddb14 / tree f0a5fefd9a91bd6ffd7d7e65080e25cdc777444e 上先应用 #84 研究 patch，再应用本目录三次小差分。生产实现、Kernel/normalizer/Checked Core/旧checker 均未改变；不是完整迁移。维护者已裁决 λ/Π/Σ/let/let* 同组普通重名按最近词法变量，let RHS 均外层、let* 逐步、同块 define 不重名、_ 独立匿名、Record 和模式旧约束。这里只研究 binder+application 的交互，不替独立迁移代理处理同块定义。

## 1. 三类等式不要混淆

x,a:Word（外层 x 可由程序员读成另一个值）：

```racket
((λ (x x) x) a x)
(((λ (x) (λ (x) x)) a) x)
(let ([x a] [x x]) x)
```

三个结果应都是外层 x，而不是 a，因为第二实参/RHS 仍是调用者环境。普通已检查 λ 柯里化为 Lam(Lam(...))，同名不意味着同一 slot；Pi/Sigma 也都是按位置分开的绑定。普通 Core β 只在已知合法的 term 上成立。若使用 #84 的直接 application-directed 特化，它对源 Λ 的参数用透明局部定义，需要另定义如何归并**源应用链**，不是 Core 优化。真正把函数存到变量再应用，仍要求该中间 λ 的抽象类型检查；不能借用事后知道的实参来宣称旧中间函数已经合法。

R1 实际 .rkt 例中三式**相同 scoped Core**（显示为数学构造）：
```text
Lam(Lam(App(Lam(App(Lam(Var 3),Var 2)),Var 0)))
```
独立 Checked Core 复核通过，β 正规形 Lam(Lam(Var 1))。两个 dummy App 保留 supplied RHS 检查，外层 a/x 未捕获。顺序 let* 使用第二 RHS 所见第一 x=a，实际例子证明 a=a。typed telescope 中 [A:Type0][A:A] 的第二域引用第一个 A，第二个 A 的值可在已给 Word 后用于返回；Sigma 居民和重复普通 abstract λ 签名亦实际通过。Record/模式重复仍拒绝。仅 spelling 不等于绑定身份；宏卫生使用真实 lexical id，canonical 名每位置 fresh，各位置无重复 Core binder。

## 2. 分组三个候选、可复现反例

#84 已证 w:Word：
```racket
((λ ([T : Type0] [U : Type0]) : U w) Word Word) ; 双参透明实例化通过
(((λ ([T : Type0] [U : Type0]) : U w) Word) Word) ; #84 拒绝
```
后者在第一层结束时要求形成剩余 U 抽象函数，w 不能在任意 U 居民。这是源 checking 差异，Core 不是反例（旧第二式根本无 Core）。下面三个研究版本只对**相邻语法 spine**改变：
- R1：收集直接嵌套 application 层，直到字面 λ（或 #84 字面 ann λ Pi）；相邻无结果注解的 naked λ body chain 可收集至同一 telescope。上两式重新都通过且 scoped Core exact。保留真正独立 λ/中间值、ann 包住 partial 的屏障；显式 typed 外层返回 Π 也仍需抽象返回函数检查，nested-annotation-reject 实际拒绝。不会自动展平任意 typed body 或插入代码、更不能跨过局部存储/opaque。
- R2：R1 的宏边界太窄，直接宏返回 λ 能特化，nested macro-spine 却失败。只在相邻 operator spine 每一层调用已有原生 outer-expand 一次；如未命中特化，重用扩展后的树走 ordinary fallback，不能再次执行原生宏。macro-spine 由拒绝变通过，宏打印 ONCE 恰一次；fallback macro closure 用 seen? 守卫，实际 FALLBACK_ONCE 一次。保持 ann/返回Π/独立中间值屏障。
- R3：修复 R2 的空 application 阻断；原来的零元折叠应为同一相邻 spine 的语法 identity。因此 (((λ ([T:Type0]) : T w)) Word) 由 R2 拒绝转 R3 通过。递归下降只接受 compound operator（树严格变小）；普通语法/ann 标记为 identifier，仍是边界。**没有**把真正独立函数声明或变量值存放当作“可展平”。宏在内部λ body、任意 nonliteral typed lambda、一般可计算类型别名仍需独立设计，不宣称一般macro/ann等价。

这些是**源规则候选**。R3 能消除指定相邻语法分组差异，不代表抽取代码、增加/去掉 ann、所有中间 λ 保检查性。#84 的最强反例（原全称 Π formation 都不成立却 direct ann 特化通过）完全未消除。若严格 ann 保留全称断言，应拒绝它，且考虑显式 specialize/let 替代；若采纳字面/ann direct 特化，需要维护者正式裁决注解解释、哪些相邻 syntax 层可收集、哪些返回注解是独立函数检查屏障。区别 ordinary currying equality vs application-directed source typing。

## 3. 保持另外的设计裁决
位置绑定实现：每个 binder 用独立 fresh，环境反序映射最近 id；Pi/Sigma 前缀按位置截取再反序；let 并行编译 RHS 与类型注解于旧环境，let* 单步扩展；visible List 形状旧名在新 binding 遮蔽时删除。Record/模式仍走 strict bind，独立拒绝重复。同时发现 #83/#84 旧 sequence-body 会把同块 define 降成多个 let*，允许 (define x w)(define x w)，与新裁决冲突；extra/internal-duplicate.rkt 仍实际接受，明确是独立正式迁移需修复，不在研究 R1/R2/R3 偷改。对于函数体真正嵌套块仍应保留独立遮蔽。_、宏 hygiene 不修改。无递归、无额外公理/宇宙/Storage。

## 4. 可复现路径
从新研究草稿取得本目录，从精确 #84 HEAD 取得 research/immediate-sol（本PR若依赖该研究分支已有目录也可）。在空目录只解包 #83：
```sh
d=$(mktemp -d)
git archive 49939d84256748879f6dba1cb0ad8e392aaddb14 | tar -x -C "$d"
cp -a research/immediate-sol research/immediate-shadow-sol "$d/research/"
python -B "$d/research/immediate-shadow-sol/run.py" --racket racket
rm -rf "$d"
```
不要在生产或其他研究工作树直接应用 patch。run.py 再独立复制；验证旧 surface dcb1551b…、#84 2a8c0d94…，R1 1cd5a372…、R2 63bd754f…、R3 6e914649…。仅 surface diff；所有正负例均以 Racket CS8.16 实际源+独立核检方式测试，exact compare.rkt 冷核 scoped source。不是完整官方9.3 CI。R1 双档8文件16/16预期、3宏/注解附加例双档6/6、同块 define 待修反例独立实证仍接受；R2 双档宏行为及注解8/8，额外零元拒绝；R3 针对零元与宏/注解8/8，最终统一复跑另记录全链。用户裁决前保持研究草稿，不合并发版。

### 完整统一复跑（已完成）
同一独立临时目录顺次应用 #84、R1、R2、R3，退出码 0。R1 22 项双模式验收、2 项同块 define 历史反例（接受，待独立迁移修复）；R2 8 项；R3 14 项，共 46/46 预期行为，R1/R3 各两组精确 scoped Core 对照均通过。正例的独立核检模式检查每个导出 checked source 的独立证据；原历史 #84 反例保留。生产未改变。

## 5. R4：独立交叉复审发现的三个 R3 回归
上一版本已冻结，不改动 R1/R2/R3 patch。独立审查发现三项原版不可接受的分组/metadata 行为：

```racket
(define (f [p : (List Word)]) : Word
  ((λ ([q : (List Word)]) : Word (match q [(list x) x])) p))
(define (f2 [w : Word] [A : Type0] [p : (List A)] [A : Type0]) : Word
  (match p [(list x) w]))
(define (f3 [w : Word]) : Word
  ((λ () (λ ([T : Type0]) : T w)) Word))
```

分别是特化未传参数域可见 List witness、后续同名 binder 误使已经编译的旧域失去可见性、空裸 λ 包装阻断相邻调用启发式。保留 R3 的三个失败 fixture；R4 从相同 R3 SHA 增补最小候选：

- 直接在 body adapter 提供**已解析、已编译**的参数域形状证据；使用 term binder 作为查找 key，类型族 telescope 的先前绑定作为解析环境。不从实参猜形状，不重跑原宏，不绕开 checker。不同 ann term/type binder 名、partial、依赖 List、重名遮蔽均有实际用例；后来非 List 绑定必须移除可见旧 List，错误模式长度继续拒绝。
- 普通 λ 与 immediate λ 均不再按未来同拼写取消已有域。与 #87 独立正式研究的词法 metadata 原则一致，但本实验仅修改隔离 surface；不引入 #87 整树，不改其代码或历史。
- 恰一 body、无显式结果注解、词法未遮蔽的零元 λ 是本候选的语法 identity，可去掉任意连续层。带显式返回 Π 的零元 λ、存储中间函数、ann 包住 partial 仍为抽象检查边界，且有反例。不扩大强 ann 特化语义。

R4 surface SHA `7ef98dff69cf534382edd5d1b859ea242065386c7996ce135233422c0e7b4279`。完整 run.py 会在旧 46 项之后重现独立发现的 R3 反例，并运行 R4；`--r4-only` 仅重放旧 patch、执行 R3 新反例和 R4 全部回归。老 R3 证据保持不变。仍不宣称正式迁移、全语言支持或强 ann 等价性。

**R4 验收实录：** R3 三反例双模 6/6 预期拒，R4 完整新旧 40/40 预期行为，旧两组 scoped Core exact 对照仍通过。独立随后重跑 #84 原 good、formation-special、formation-stand-reject、alias-ann-reject 各双模式 8/8，宏各一次、强 ann 正反结果不变。两次执行均退出 0。合计本次新增验证 54/54（含明确预期拒），加上上一冻结版 46/46，共 100/100；不是完整正式 CI 或新的数学语义裁决。
