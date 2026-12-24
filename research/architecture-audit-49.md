# Pre-Pie 架构审计与 ctp 子集验收（#49）
 
状态：独立审计、交叉复审、回归及隔离夹具；**设计建议，未修改正式实现**。基线 [397a83b9](https://github.com/NoahStoryM/pre-pie/tree/397a83b9d241b3708985aefd8dea93778f088b66)。不引入新公理、宇宙层级、正式宏系统或 Storage。关联 #5、#16、#20、#34、#46、#47，PR #45、#48；PreRacket #139、#166、#185、#186、#187、#190、#191。

## 结论与建议

- 数学方面：现有 Π、Σ、Id 已足够开始 ctp 小型数学结构库，暂不增加原语。首次目标是小对象与小态射载体，结构/定律的依赖记录可为大类型，不把 Category 塞进 U。
- 架构方面：最大问题不是文件数，而是源检查器既负责语法、约束和签名，又构造可信核心项。优先建立小规模、可独立重检的核心契约，保留旧实现作对照；不要立即全面重写。
- 验收方面：本次 314 项既有 RackUnit 检查、Core CLI、教程正反例、12 个表层模块和归约基准实跑通过。新隔离夹具另外 10 项通过：既验证纯路径类别，又验证带真实端点索引及非交换态射的混合范畴。
- 用户侧：先用普通函数及显式类型/证据表达数学；仅当重复明显时用宏或 elaborator 派生。通过两个新夹具提炼正式库，而非直接搬运全部研究目录。
- 长期：保留现有 PreRacket/Box，未来以独立 Storage、用户 Heap、Box 的抽象实现研究跨语言契约。本阶段不实施。

## A. Astra 独立审计：数学规则、代码层次与抽象屏障

以下路径相对于冻结 commit。对照 [PreRacket #139 审计](https://github.com/NoahStoryM/pre-racket/pull/139)，先从实际入口追踪判断与消费者，再确立接口，而不是按文件大小重构。

### 数学连接词 ≠ AST 构造 ≠ 表层语法

`spec/core.md`、`spec/sigma.md`、`spec/identity.md`；`private/core.rkt:3–23`、`private/check.rkt:112–272`。

| 项 | 当前语义及处理建议 |
|---|---|
| U、Π/λ/App、Σ/Pack/Split、Id/Refl/J | 形成、引入、消去与计算的规则族。small/large 区分不能绕开；U 本身不属于 U。保留 β、δ、α，不预设 η、UIP、函数外延性、证明无关性或等式反射。 |
| Word | 刚性闭小类型种子，不含居民、整数运算、布局或资源资格。开放库可参数化 A:U，不需要专名 Word；若删去且无另一个小型种子，封闭小类型起点不再存在。暂留参考种子，以后研究经过核验的基础签名参数化。 |
| Var/Global | 上下文或签名引用，不是新数学连接词。Global 的 ID 是身份，显示名仅用于诊断。当前 canonical 名保持；未来独立链接、缓存不得因相同打印符号合并 seal，也不得让同 ID 的别名改变数学相等。 |
| ann | 源层给综合模式必要的类型见证（裸 λ、pack、refl 不总能综合）；检查后擦除。不是数学计算原语，不能因此删掉源注解能力或先归约错误实参。 |
| define / define-opaque | 有序签名扩展、检查 body；透明可 δ 展开，opaque 保留类型和身份但不公开定义等式。不允许自引用或未验证 postulate。局部透明 let 候选必须先检查 RHS、捕获规避并区分局部定义等式与普通 λ 参数，未实现。 |
| split | 依赖消去及 β。motive 绑定整个对，branch 绑定两个分量；car/cdr 已用 split 派生。普通投影/非依赖 pattern matching 并未证明可替代一般依赖 split。 |
| J | based path induction 固定左端、在 motive 绑定右端及路径；transport、sym、trans、cong 已可派生。只有真实 refl 才触发 J 计算；不透明路径可中立。旧 .pp 具有大载体引入规则；表层公开的 refl 是小载体普通透明函数，未来大类型接口另议，不引入 U:U。 |

先区分两类承诺：数学判断的可靠性/强正规化（已有纸笔、外部定理推导，非完整机械证明），以及实际程序/归约预算实测。预算耗尽 = 未完成判断，不是“不相等”或“不合法”。

### 实际屏障

- `private/check.rkt:27–110,112–230,236–272` 同时处理名称、语法糖、formation、infer/check、声明、直接构造 core；`private/core.rkt` 的内部已经检查约定不是独立 verifier。
- `private/normalize.rkt:18–97` 的 shift、instantiate、归约/比较分别处理有绑定节点；新增构造存在漏更新作用域的风险。先抽出可审查的 scope/visitor 契约，并保留独立 oracle。
- `main.rkt:8–63` 的 opaque program handle 已是有价值的公开边界；读/查询用 stock reader 检查而不是信任宿主。复用此屏障，避免暴露内部可信构造器。
- **推荐首个切片：** scoped/typed core + 明确签名/可见性 + 独立核复查。保存足够的 expected type/类型见证/推导；raw de Bruijn、打印后的 datum 和宏属性均不是 checked evidence。
- 判别用例：合法但不能重新综合的 lambda-headed core App；错误 ann、未绑定 Var/越界、陌生 Global、同名不同 seal、motive/branch 绑定深度错、错误透明展开、宏生成非法项。记录原错误位置及拒绝/预算未知的区别。

### 分层目标

| 层 | 责任 |
|---|---|
| Racket | 卫生语法变换、phase/绑定、require/provide、模块和源码位置 |
| Elaborator | 源作用域、补充必要注解、记录/motive 展开、错误诊断；生成待核检查项 |
| Kernel | 形成、类型、转换、良构签名及显式检查；不信任宏属性 |
| Base | 普通 ΠΣId 定义、派生证明、语法糖；不增公理 |
| 数学库 | Setoid、Category、Functor、Natural 等；结构、运算与定律记录 |
| Module adapter | 跨模块签名、稳定身份、公开定义等式、不透明实现与验证关联 |

`research/experiments/pre-pie-surface/pre-pie/language.rkt:14–28,38–190,192–264,266–292` 当前真实模块实例化时重检依赖源闭包；term descriptor 跨模块传递，record schema 基本是本地 compile-time 表，尚不是可独立链接的通用 schema。宿主宏可以执行 Racket 代码，数学检查不等于安全沙箱。先派生及实测接口，后考虑缓存；不能用名字/打印值当身份、把 opaque 当公理。

性能优先测量：实际 43 声明 ctp 860,124 ticks、53 声明整合 22,063,278 ticks。先试受控 identity 比较、避免重复归约/投影、接口复用。没有先改 NbE 的证据；不引入 η 或改变原有转换。分别记录足额预算下结果、固定预算的成本、源定位与错误行为。

## B. Neon 独立复审：主要反例与约束

独立读同一冻结源码后，结论支持最小核与小切片路线，特别强调：

1. 擦去 ann 的 core 不能用 `core->datum` 后重新读源充当独立 verifier；合法 β/代换产生的 lambda-headed application 不一定在裸源中可综合。Lam/Pack/Refl 需要期望类型，App、J、Split 可能需要子项类型见证。必须真正复查带类型判断的中间对象，而非再次跑同一个 elaborator 或把 typed AST 当可信凭据。
2. Word 可从通用数学库抽掉专名，但无闭小种子时封闭构造能力改变。不能从大类型 U 造 U 的居民；不应该为了美观删除语义种子。
3. `define-opaque` 检查实现后封闭，不是未证明假设。#48 的 `three` 局部幂等律是参数化条件定理，而非全局公理。也不能把所有调用中可特化的透明 let 等同于数学普通函数。旧 λ 的 body 针对任意参数检查，不是只针对一次具体调用。
4. `CategoryLaws O H E unit comp : U` 可以成立：给定这些参数后 law 类型只量化小对象/态射/证据；整个函数的 Π 与包含小类型族的通用 Category schema 可为 large。两者不矛盾。禁止提前引入 resizing、宇宙自分类和记录 η。
5. `raco make` 只证明宿主模块编译，不能代替实际实例化时数学检查。把 core、surface/数学库、桥接三组回归分开。保持旧 oracle，预算耗尽不能缓存成否定。

### 交叉复审：两个验收模型互补

- **Astra 混合索引范畴（推荐短期主要实例）**：`H(A,B)=Pair(Id O A B, X→X)`。态射由端点路径和 endomorphism 组成，复合路径用 trans、第二分量用函数复合。Hom 关系只比较第二分量逐点；这是有意选择的 Setoid 观察关系，不是包本身 Id/定义相等，不声称 UIP 或证明擦除。透明表示可投影第一分量，任意函数未必 respect Eq，因此必须让公开运算带同余证据。两种 selector 的正规形不同，但 **不**声称有内部不等证明或存在任意跨对象箭头。
- **Neon 纯路径范畴（独立 J 验收）**：任意小 X，H(A,B)=Id X A B，Hom Eq 为路径的 Id，左右单位、结合和双参数同余可由 J 证明；不需 hSet、UIP、funext。其任务是验证路径相关定律，不只是忘掉证据。
- 两者都通过实际隔离测试。Opposite/Product 的通用构造仍待以两个独立 Category 合同证明，不将某个具体实例冒充通用产品。两方案互补，没有必须新增原语的分歧。

## C. 短期 ctp 计划与 Base 验收
 
既有 [ctp研究](ctp-categories.md) 对小对象、Hom、自然性对角映射有实际 `category.pp` 与表层 endomorphisms/client；保留这些参考，不直接宣布生产数学库。

| 次序 | 验收 | 关键拒绝和限制 |
|---|---|---|
| 1 | 从 ΠΣId 派生 sym/trans/cong/transport、Unit、点态关系、Setoid | 不把 proof fields 当定义相等；不宣称证据擦除或 Bool 判定。 |
| 2 | Category: 给小 Obj、端点 Arr(A,B)、同态等价、id/compose 及等价相容、左右单位、结合；以新增混合索引实例证明非交换并核错端点 | 不将 Category 写成 U 居民；带不同端点/错序拒绝；能比较第二分量不代表可替换整包。 |
| 3 | OppositeCategory、ProductCategory：分别从合同交换方向/单位/结合，逐分量组合两个实例和定律 | 不把同构当 defeq，不要求记录 η；先验证真正两 factor，含错序。 |
| 4 | Functor 对象映射/带端点态射映射、respect/id/compose；NaturalTransformation 存 components + naturality，保留 ctp `d(f)=G(f)∘α_A` 派生入口及另一因式分解证明 | 只要求逐点/态射等价，不用未授权 funext；非平凡 conjugation、错误 component/square 拒绝。 |
| 5 | 通用 schema/跨模块复用试验，记录与宏透明派生，检查库表示的封闭性及错误诊断 | 不把 Racket 标识符身份等同数学 Id，不把本地实验 schema 当已支持导出模块。 |

Hom 双函子由 (j∘f∘i) 派生，处理反变端点；若目标 Setoid 大范畴无法内部打包，先证逐项作用、相容和复合，不增宇宙。ctp 原先有限运行测试提供对照，不等于一般数学证明。

### 用户侧语法草图（未运行，未来待裁决）

```racket
#lang pre-pie
;; 设计草图：大 schema 不是 U 的居民，省略 law telescope。
(struct Category
  ([Ob : U]
   [Arr : (→ Ob Ob U)]
   [Eq : ...]
   [id : ...]
   [compose : ...]
   [laws : ...]))

(: opposite (→ Category Category))
(: product (→ Category Category Category))
;; Natural 的分量及定律只保存一份。
;; (α f) 派生为 (compose (G₁ f) (component α A))
```

以上不承诺 `struct Category` 是可跨模块引用的大类型 alias；具体如何用明确 telescope、卫生宏和 elaborator 表达待局部验证。**实际可执行示例**见 [path-category.pp](experiments/architecture-audit-49/path-category.pp)、[path-end-category.pp](experiments/architecture-audit-49/path-end-category.pp)、[check.rkt](experiments/architecture-audit-49/check.rkt)。代码保留旧 .pp 语法，和公开 #lang 的 refl 区分。

### #47 子对象逻辑协调

先在固定小 A 上定义 `P : A→U` 和局部 `Πx.isProp(P x)` 证据。Refine 作为 Σ，投影包含及纤维性质由 Id/J 推导。证据类型保留；隐藏/擦除/命题无关/defeq 非同义。#16 已有局部 embedding 研究。hProp 与 Subset(A) 的大类型边界明确；不假定 U:U 或一般小宇宙 resizing。

局部相交可用证据积，包含按点态函数；谓词 `A→Boolean`、`A→U`、`A→hProp` 不同。任意并集、存在及否定/补的命题闭包需要额外构造或证明（如截断、空/和、函数外延性条件），不先扩核。直觉主义伪补不等经典补。子范畴需 id/compose 封闭；商关系必须同余，Setoid 不是真商；对象取商的端点重新索引另议。此线可共享基础 Equality/Transport/Σ 库，不阻塞五构造验收。

## D. Terra 独立验证基线（实际运行）

官方完整 Racket v9.3 [cs]，安装器 SHA256 `30dc59d9b5af083eacf793253d35782c5231e8bfb7a7331fe32ccd9a41fd792f`，独立 detached checkout，安装器完整性验证通过。

| 固定对象 | HEAD | tree | GitHub Actions |
|---|---|---|---|
| master/surface-refl | 397a83b9d241b3708985aefd8dea93778f088b66 | a4222866cd4858382a3cd0f6e3d600e7d63c5601 | [#99](https://github.com/NoahStoryM/pre-pie/actions/runs/51511657625) |
| PR #45 | 0ee1e3ae10d9acd60398ae2879a82ba3aee09486 | 4181e4c64d81393a73d0379ade0abee655b4163b | [#98](https://github.com/NoahStoryM/pre-pie/actions/runs/50974835414) |
| PR #48 | 85085d5f0bcbc61245e1560698776560158f7bac | 2a6a3879a0511dbde2f7417f386e6f42dbb1a968 | [#103](https://github.com/NoahStoryM/pre-pie/actions/runs/51512032961) |

两个 PR 均为独立草稿，实际 CI 仅 core 156 + CLI。历史冻结基线 minimal-core 246f4e5、sigma e450c25、id 3672fb4、source-once 3c353ea、product-layout 088ae2d、records-interfaces db12e72、surface-refl 397a83b9 均存在。

### 本轮实测：master

| RackUnit 入口 | 通过 |
|---|---:|
| tests/core-test.rkt | 156 |
| research/experiments/coarsen/check.rkt | 19 |
| research/experiments/ctp/check.rkt | 13 |
| research/experiments/dependent-records/check.rkt | 19 |
| research/experiments/executable/check.rkt | 16 |
| research/experiments/pre-pie-surface/check.rkt | 38 |
| research/experiments/refine/check.rkt | 16 |
| research/experiments/truncation/check.rkt | 14 |
| research/experiments/sealed-interface/host-identity.rkt | 4 |
| research/experiments/product-layout/check.rkt | 19 |
| 合计 | **314** |

Terra 295 项；Dot 实跑 product-layout 19。另 `bash tests/cli.sh`、`racket research/experiments/dependent-records/check.rkt`、`racket research/experiments/normalization-baseline/measure.rkt` 均退出0。12 个 surface examples 逐个 `racket` 执行（`PLTCOLLECTS="$PWD/research/experiments/pre-pie-surface:"`）。十个独立 .pp CLI（four/pairs/identity 和 coarsen/split-classifier、coarsen/prop-bundles、ctp/category、executable/classifier、product-layout/layout、refine/subset、truncation/trunc-interface）均通过；依赖的 open-composition/stages.pp、shared/variants.pp、ctp-records.pp 不宣称独立执行。归约实测 860124、22063278 ticks 与历史一致；时间仅本机参考。

### PR #45 与 #48

- #45：独立重跑 `bash docs/tutorial-zh/run.sh`，9 个实际正模块（7 教程、2 ctp）及 8 个精确预期诊断，全部通过；另 5 个练习变体按期通过/拒绝。48 相对链接、7 同页锚点核到。README 指明 #lang 是研究 collection。建议可读、可合并，由维护者裁决。
- #48：三个 Markdown，而非新实现。选出 README 首7、subsets 首4、resources 3 共14个冻结写法段，按阅读顺序合并成内存 #lang 模块，实际实例化通过。排除明确未来草图；另测 keep 返回 A、reverse-id 不用 J、hProp:U、裸 lambda 调用头、带 ann 仍错误返回任意 W 五反例，全部按期拒绝。13 个相对文件链接存在。**不是每段独立可运行，更不是所有草图已实现**。可保留现有标签，后续主动分离成完整例模块。两个独立 PR checkout 各实跑 core 156 项，全部通过；未合并。
- 新验收夹具：`raco test research/experiments/architecture-audit-49/check.rkt`，10 项通过。纯路径14声明；混合模型附加15声明、旧43共58；左右 selector defeq? #f；5 个独立混合负例及路径错端点拒绝。代码由两位独立代理生成，经其自身及 Dot 复跑；未修数学核。

CI 建议三组：可信 core+CLI；数学/用户层 surface、ctp、records 等及教程/新增拒绝例；长期跨语言单独固定 PreRacket 865d51b009e3684ec08ca397a79ed661f85f5a07 与 WABT1.0.36。六个桥接 runner 与 erasure-probes **本轮未重新执行**，短期ctp不依赖。此报告不变更 CI 文件。

## E. 决策及下一阶段顺序

1. 保持 ΠΣId 和 U 工程化的数学冻结，在 P0 拿回归矩阵与增量证据作为前提；把 PR #45 和 #48 留给用户审核。
2. 先做 P1 最小 Checked Core 契约隔离试验（含显式签名、scope/type/expected 见证、负例）；旧入口保持；若规则变化，先给出证明义务与反例。预算归约优化另设可撤回试验。
3. P2 逐步建立 Base 实际库和明确的大记录共享机制，再以 C 的短期数学定律、具体非平凡实例及拒绝为验收。用户优先裁决 Base 的数学写法，不需要参与内部重构。
4. P3 配合 #47 固定载体子对象逻辑。长期 #46/#191：静态 Pre-Pie 普通 Π 可复制/丢弃，不能授予运行期 Copy/Drop/ownership/Reg。独立 Storage → 用户 Heap → 重建 Box，先以接口/状态、身份和旁资源、重复归还/旧所有权、耗尽显式分支及表示关系研究证据，现行 Box 语义/ABI 保留。未启动 Storage。
5. 待裁决但不堵 P1/P2：Word 将来的通用签名种子、公开 large refl 策略、大 schema 导出及 Base 具名记录写法、真正独立重检接口表示（typed syntax 或证明证书）、普通定义/宏/elaborator 分界。默认推荐先小切片试验而非大重构。

本轮结果仅提案与隔离用例。保持正式实现、历史基线及两份文档 PR 不变，等待维护者决定重构与正式数学库路线。
