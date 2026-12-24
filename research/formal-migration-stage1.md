# Pre-Pie 正式迁移第一阶段：package、Base 与 Checked Core

待审查的工程计划，尚未改源码。维护者已批准从研究基线进入迁移第一阶段，
仍不合 master、不发布、不引入 Storage 或任何新数学。研究输入固定
0b2051ecc0fd0459f1b114385de3bb2db1c1031e（tree 80b60bc379bc8cd862ac3ce6a54debbb341bdd82），
冻结 master 397a83b9d241b3708985aefd8dea93778f088b66。

## 1. 先定 PR 基线：推荐独立 master 迁移候选

我赞同 Dot 的建议：候选 PR 从冻结 master 创建，而不是汇流 branch。
汇流 0b2051 已保存完整研究历史和44个新增 index/docs 等，不应把全部
research delta（172+44 paths）一并当成正式实现。单独在迁移候选的
研究来源清单与测试记录里引用 exact SHA、文件/哈希、测试入口与未解反例。
生产提取从已审核的 #53/#55/#58 和 #61 实验，按职责独立搬入必要
模块；候选 diff 因此仅包含新增 package/实现/普通库/分层测试、CI 与
最小文档索引。原研究材料可由固定 checkout 作独立差分 oracle，不是
运行期依赖。用户审阅之前不合入 master、不发布；历史基线、原研究PR/
汇流、旧教程及问答不删除或改写。

## 2. 具体目录：与 Base 负责人方案相容

采用根目录单 collection Racket package（info.rkt 指定 collection
pre-pie，保留目前 root main.rkt 的已有 Racket API）；不用额外
pkgs 树，也不另设相同名字的 Kernel/Base/Elaborator #lang。新 reader
导向 pre-pie/base，由 Base 适配器负责表层。Racket 宏、模块、卫生
绑定与静态数学判断职责分别维护。

    info.rkt                    package/collection metadata
    main.rkt                    旧 raw .pp library/CLI，字节保持
    lang/reader.rkt              #lang pre-pie -> pre-pie/base
    base.rkt                    仅公开语言适配器重导出
    kernel.rkt                  独立重检 sealed verifier/observation facade
    elaborator.rkt              ordinary source -> checked source / optional verification
    private/
      core.rkt                  冻结 scoped AST，字节保持
      normalize.rkt             冻结 shift/substitution/归约/预算，字节保持
      check.rkt                 冻结 raw 源 checker，字节保持
      surface.rkt               #61 scope/macro lowering 与模块运行适配器
      evidence.rkt              raw Ann/Decl（不是数学原语）
      checked-core.rkt          #53 独立 formation/check/synth
      evidence-source.rkt       #55 源证据 producer
      scoped-evidence.rkt       #55 注解感知作用域和代换
      precise-evidence.rkt      #58 可替换纯证据投影
    math.rkt                    经审查数学库公开入口
    math/{identity,unit,products}.rkt
    tests/migration/            新候选入口、差分、负例、span、独立重检
    research/ 或 docs/          最小 migration 来源 pin、验收与限制索引

文件名仅适配工程；不用提前拆分数百行 surface 到多个没稳定接口的层。
先提炼边界，再必要时把 surface 的 module-runtime/lowering 分开。
旧 core/normalizer/checker 继续同时作为真实 oracle，候选直接复用这些
相同 module 实例，不产生两个不同 host struct type 的 Core。
新 package 可独立安装/装载，不引用研究 checkout 或 scratch 路径。
Racket single collection 测试可在独立临时根中将候选 checkout
链接为 pre-pie，再设置 PLTCOLLECTS；或者隔离链接安装。
不要改系统或用户的默认 Racket package 目录。

**保持原字节**：根 main.rkt、private/core/check/normalize.rkt、
spec、原 examples、原 tests/core-test.rkt 与 tests/cli.sh。
master 原 research 目录及旧表层全部不变。候选根新增上列路径；
CI 可在候选分支添工作流，不替换原 core/CLI gate。
README 可另增很小的候选入口/权限说明，不把旧语法冒充新标准。
待审核后才决定正式 default 和旧 API 迁移，但本阶段不更名旧入口。

## 3. 关键抽象屏障：源检查永远存在，独立重检是明确可选的第二关

当前事实：#61 initialize 对真实闭包调用冻结 elaborate all，再返回
term(unit,key)。可选 trace 重放普通闭包是经验核验，并未将该 term
直接关联 independently verified signature。#53/#55/#58 可以补上
明确的验证入口；不能把验证开关等同于主数学类型检查，也不能把
证据 producer 自称 checked 当作权威。

建议最小运行路径：

    Racket native syntax objects / scope resolver / module closure
        -> Base lowers to ordinary annotated source (source spans)
        -> legacy trusted source checker: always checks original forms
        -> opaque source-checked program (no public constructor)
        -> optional independent audit on SAME forms:
             #55 source producer checks original ann/type/body
             -> raw scoped evidence (Ann/Decl)
             -> #58 pure projection (no typing authority)
             -> #53 independently verify ordered signature
             -> sealed verified-signature / optional receipt
        -> module exports checked descriptors only after applicable gates pass

默认/兼容状态：既有可信源 checker 成功才允许 module exports，保持
当前 #61 的 source checker 行为。独立验证 mode 由显式函数或候选运行
选项启用，必须真实重走 producer/projector/verifier；若 source
成功而重检失败，报告实现差异或预算无判断，不返回号称 independently
verified 的成果。不能用 trace 成功、source-checked handle、旧
checker 成功或 env 字符串代替 verifier success。只有明确经过两关的
观察才称双重检通过；不把默认 source-only 也标为双重检。

最小接口候选（职责稳定，名字可以评审后调整）：

| 层 | 契约 |
|---|---|
| private/evidence | Ann(e,T), Decl(uid,diagnostic-name,type,body,transparent?) 原始数据；按 scoped Core 定义的 de Bruijn scope，UID 不是字符串；raw 不携带 authority。 |
| private/checked-core + kernel facade | verify-signature ordered decls -> sealed verified signature；verify-term signature raw term raw expected #:context telescope -> sealed checked-term；oldest-first telescope，每型只引用 prefix；Ann 在验证输出中擦除。仅导出最窄 sealed predicates/queries，不能暴露构造器或 raw reveal callback。 |
| elaborator source API | check-source forms #:budget -> opaque source-checked handle（保存已检查的普通源闭包/旧 signature 与 order，非公开构造器）。真正调用冻结 private/check，原 ann/body/type 均检查。 |
| elaborator optional audit | verify-source source-checked #:producer-budget #:verification-budget -> opaque verified receipt/handle。按相同 source forms 调用新 producer，重检原注解，再精细投影、独立验证。输出 sealed verifier handle；不接受外部传入的 arbitrary success flag；失败状态分开。 |
| Base module-runtime | 在真实模块实例化时走 check-source，显式开启 audit 时校验同一闭包并在 abort 前不导出。保持 checked graph 节点与 canonical name/UID 的注册，重命名/重导出只传递已有 descriptor。底层 module identity 持久认证仍不宣称解决。 |
| Query | 旧 main.rkt 全部原 API 维持。最小 verification facade 可查询 checked term/type/NF；如需直接查询已 verified Global，内部只读 checked-global 使用独立 verifier 已形成的 entry type，不从外部重新伪造 scope/type。不暴露 opaque RHS，对 opaque Global 得到中立项；同名非同身份。 |

注意新 sealed signature 的原实现为 hasheq table，无 public
declaration query；需要时可将 verified ordered IDs 存入封装并增只读
checked-global/checked-normal-type。不能将已经擦除 Ann 的 large 或
lambda-headed type 错当成可综合 raw type再检查；该类型来自 kernel
已经验证的内部 entry，于同一 signature 下方可建立 closed handle。
本轮可只保留最窄 verifier API，不强迫旧 main.rkt 改 query route；
先验证 checked-core 可独立使用而非立刻替换旧权威。

源诊断分类（必须遵守）：
- source reader/expander/formation/check/synth 普通错误保留原语法位置。
- independently recheck 拒绝了 producer 声称正确的输出，是实施差异/内部
  验证失败；不要谎称用户数学源错误；保留最小反例和声明位置。
- source/producer/verification/normalize 预算分别明确 no judgment，
  不伪装类型错误、自动提升预算或跳过重检。冻结 Racket 9.3 CS；
  对 #61 原 100M closure 与旧 .pp 1M 预算策略先保真，新的测试明确传入
  budget。不混合 evidence traversal 与 normalization ticks。
- #58 projection 可以合法删除错误的原始证据注解，仅证明输出核心判断，
  不证明被丢弃的源注解有效或 source→core 保真。因此必须有真实 source
  checker / source producer 对原注解的检查，保留普通 ann Word Word
  区分反例。raw constructor 不授予数学证明；不宣称 Racket 任意 host
  sandbox。所有实际证据输出仍在 verifier 中独立重检。

## 4. Base/数学库与 #63 的单独研究

先迁移 #61 已裁决、已实测的语法：Pair 默认、Pairof alias、= 为 Id
的表层别名；显式 distinct constructor / #:type-name；structural record
以依赖 Σ 的 Null 尾表示，constructor/selector 普通依赖函数；空/单字段
统一但旧单字段裸类型与 Pair T Null 非 defeq。保留旧 #lang 路径作为
冻结参照；只在独立候选入口迁移已批准表示。固定长度异构 List 不是
归纳列表；nonempty cons/list 目前是 checking syntax，带期望型可构造，
裸 lambda/匿名构造不凭空综合。零 binder/调用为空折叠，不加 thunk。
内联 typed define 依赖型形成与 lambda 降解；统一 (define v (ann e T))
是尚未公开实现的候选，不能借收尾默默接纳。match/match-define 目前只
限静态 irrefutable 有限模式、显式 result 或有限可见 motive，仍交回
冻结 checker。名义 Struct、跨模块 schema、通用 motive 另开研究。
public refl 是已有小载体透明函数，内核 marker 不公开。

数学库优先普通被检查定义 transport/sym/trans/cong、Null 收缩/消去、
有限积往返。stdlib 不提供伪造的 Refine/Coarsen/Prop/Trunc、
proof irrelevance、隐式转换。ctp 只是非平凡验收；抽象库不能因它
堆专例或新增公理。大结构仍不能当作 U 居民，旧语义一致。

#63 指 **未来独立研究**：typeof 静态类型综合，不同于 #30 的
make-typeof 分类。显式交错类型和值的小型一等 cons、注解提取宏、
延后 elaboration 的受检查询分别对照；不能靠参数数量猜调用方式。
(ann Word Word) 的正文错误若被宏丢掉，返回类型不能证实原表达式；
不能因此新增 Kernel typeof 或静态查询公共接口。保留当前
check-only cons/list，显式 ann 与未来普通派生方案单独审查。
#63 不进入第一阶段实现（同样不做通用推断、更改 universe）。

## 5. 有序迁移与验收 gate

### A: 独立验证入口与 package candidate（最窄可运行，先实施）

1. root info、kernel/elaborator 窄接口新增；从 exact #53/#55/#58 版本
   提取普通 raw verifier/source/export/projection，仅必要路径与薄 facade
   调整，不改 formation/check/synth 的数学规则，不重写 normalize。
   Ann/Decl 放共享 internal evidence module 供 producer/verifier 同一
   结构类型使用。源 source-only 和可选 verified handles 明确不同状态。
2. 实际通过冻结 checker 检查同一 ordinary source forms，再独立重检
   producer export；以测试专用读取方式在 opaque RHS 丢弃前作 old
   check-closed 对照。逐 declaration 顺序、透明状态、类型/擦除 core
   做 global UID 一致重命名后 exact 比较；正规形只是补充观察，不是
   取代 exact scoped comparison。旧 internal code 不从 research 路径
   引入生产运行期。
3. 覆盖原 #53 46+30、#55 285 ordinary / 97 assembled / 52 smoke、
   #58 285 ordinary / 150 assembled / 103 ctp 及33 smoke 的具代表性
   回归；保留完整研究基线的原脚本，不为候选伪造重跑结果。
   明确 Ann在synthesis、Terra Refl/Sigma/J依赖代换、开放ΠΣId、scope
   影射、透明/不透明、原 source 错误及预算 no judgment。精确
   53/103性能边界保留：31,542,480 / 41,558,084 precise 最小预算，
   coarse 100M HOLD；如候选 traversal 有改变明确记录差异，不隐藏
   超预算，也不把数学不可表达与工程性能混为一谈。

### B: Base collection/普通库（可并行整理，等待 A 验证接口再合接）

4. lang/reader + base facade + #61 surface 适配器迁移。actual module
   instantiation source-check 总是运行，独立 mode 真实调用 A；
   验证模块的 exports/renaming/re-export/opaque identity；记录原 source
   拒绝、motive/shape limitation，不能将 trace replay 当 authority。
5. 同样模块在旧参照及候选 collection 的不同环境分别实际运行；#61
   40模块（9正31负），#59旧候选21模块（8正13负）原版本不可改，
   标注代际表示差异；新候选正例/反例独立回归、精确源码位置、
   optional verifier 检查实际 closure。普通数学库实例且非 ctp 用例；
   不在此时扩展 #63 或 #61 未支持语法。
6. package 只需本自身 source 可加载；验证无研究文件或绝对路径的
   runtime dependency。教程按候选入口实测，不发布为当前正式语言。

### C: 审查与后续取舍（不属于本次自动实现）

两层集成验证过后才选是否将 optional independent checker 变成
默认/唯一权威，让 queries 读取新 sealed signature、收敛 legacy 与
producer 的代码重复、进一步模块接口与归约共享设计。不能用这轮试验
得出的有限成功推导 一般 completeness/soundness、源忠实或完整
模块持久身份。扩大 Kernel、universe、资源/Storage、命题原则、
归约器/AST重写均需独立研究/用户裁决。

## 6. 分层 CI 与可追溯性

| 新增 gate | 运行内容与判断 |
|---|---|
| legacy | 旧 core 156 + CLI 不动；冻结源哈希、旧 #lang 原 collection 38；保持报告精确范围。 |
| package-smoke | 候选独立 package/collection 安装式加载，source API、任选 independent mode、正常 module export；显式 source and verify budget、普通坏源/失败响应。 |
| evidence-differential | source + projected core 已检查；旧/新 scoped type/term exact（按声明对应 UID）；正规形、open telescope、opacity、no judgment；普通最小反例每次 CI。 |
| surface/mathematics | 实际模块实例化，不只展开；positive/negative 诊断位置；旧/新 collection 隔离；数学 Base 普通定义、非 ctp 与有限 ctp，显式 optional verification 全程生效。 |
| extended research | exact confluence 0b2051 的 closeout all/docs、较重 53/103 预算与旧/new 表示比较，各自明确输入/ref，手动/独立 job。既有 WABT 跨语言试验需 pinned PreRacket 和工具；CI Minimal core 不能替代全部研究验证。 |

正式迁移 PR 可新增分层 workflow（保留原 core CI 和 source reference），
但不能因为当前默认 CI 绿色就宣布新 Base/独立验证完成。
测试报告逐层记录 exact HEAD、Racket版本、输入基线、exit/diagnostic、
命名 scope/core 等价范围和仍未验收的 HOLD，分开 theorem 和实验。
新 package 和新增 CI 均不构成 release。先通过计划评审，再实现 A，
A/B 各自独立复审，最终结果交维护者决定是否进入下一阶段。

## 7. 独立复审的五项必须保留的 gate

1. **同一个标准 Null**：Base 的空 record、List 空尾、普通 unit
   API 必须引用同一已检查的 canonical Null/null definition origin，
   通过 rename/re-export 保存身份，不允许由不同模块反复生成同名但
   不同绑定的 Null 再靠打印文本解释为相同。测试 empty pattern、单字段、
   math/unit 与 Base 的交叉应用；区别命题等价、定义相等与 opaque identity。
2. **= 与 public refl 的大小边界**：= 只按已批准的 Id 形成别名，
   不增加等式原理；当前 surface 一等 refl 接受小载体，合法的大 Id
   formation 与 public refl 的适用性须分别检查，不将大类型强塞入 U。
   内核 checking-only refl 规则仍冻结，private marker 不对普通表层公开。
3. **源检查不等于 witness 验证**：源码 ann/body 先由冻结 source checker
   检查；optional verified receipt 则必须由独立 #53 verifier 发出。
   source-only/independent pass 分别观测，普通无效 ann 反例不能因投影被
   擦除而冒充原源审核；输出数学正确不证明原注解或 elaboration 忠实。
4. **真实 package 与旧入口隔离**：新 collection 真实实例化和两套
   checker 入口必须实际跑；旧 #lang 与 raw .pp 固定在独立研究/生产参照，
   不可通过 PLTCOLLECTS fallback 假装候选通过。候选 runtime 不依赖
   research 路径或私有 scratch，旧 master 所有原件保存。
5. **math aliases 与 opaque**：canonical ordinary checked definitions
   才能作为公开库别名重导出；同名独立封装不等于同一 Global UID。
   Null/identity/product 的导入/rename 与 module client 保持对象
   identity，隐藏 opaque RHS 后不可通过打印名/布局或 generic getter
   泄露代表。测试双 provider/alias、封装前后等式和不透明负例。

## 8. CI 的落地合同

详见同一提交的 CI 验收计划（formal-migration-stage1-ci.md），包含
Terra 独立 gate 和 79 历史命令基线。结果严格分类：
ACCEPT=实际成功；REJECT=正常预期源码/数学拒绝并核对诊断；
NO-JUDGMENT=预算耗尽，绝不宣称数学接受或拒绝；BLOCKED=依赖、
外部工具或墙钟超时等工程原因。任何未预期结果阻塞验收。
旧 0b2051 的三项预期预算 HOLD 保留且 n−1/n 精确边界仍复验。
每次 regular PR 执行 core、formal Base、math、independent verification、
docs 及小预算 gate（若新入口尚未实现，明确标 BLOCKED）；heavy 研究
对照、精确大型预算、性能、WABT 外部环境在同一最终 SHA 合并决策前
实际重跑，并区分日常 regular。测试不能从路径 fallback 成旧 adapter。
历史完整基线保留 exact SHA，不以当前候选代码替代其参照。
