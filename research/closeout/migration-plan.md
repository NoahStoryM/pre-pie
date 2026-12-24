# 研究汇流后的正式迁移与历史保留建议

基线：研究汇流 07ec0ce2，tree 1b1c0679。#58 独立检查线与 #61 Base 表层线在同一冻结数学核心上组合。汇流只整理研究结果，不是生产迁移或正式发布；本方案等待维护者明确裁决。

## 1. 保持抽象屏障

| 层次 | 值得提炼的成果 | 当前不可越过的边界 |
|---|---|---|
| Kernel／可信数学 | Π、Σ、Id、已有形成/消去/计算规则；旧 checker/normalizer 为可复现参照。#53/#55/#58 展示独立重检的实现接口及可测共享机会。 | 不为便利添加 η、等式反射、函数外延性、证明无关性、宇宙规则或特殊 ctp 原语。重检复用部分原工具，不冒充完整数学正确性证明；先验证导出/重检对应、作用域、透明与不透明。#58 sharing 只是工程候选，不自动替代可信实现。 |
| Elaborator | #61 内联函数标注→独立标注/λ 的 scoped core 精确相等；检查/综合分离；显式 result 或 whole-value motive 的 irrefutable 解构→已有 split；依赖记录投影的前缀代换。 | 非空 cons/list 是检查式，不能为匿名数据假造类型信息；一等化应先确定是小类型级普通函数、显式注解构造还是表层推断问题。通用 motive、任意嵌套 pattern 和多层局部期望传播未完成，保留明确注解的 fallback。 |
| Base／普通语法 | #59 Null 尾、#61 显式 #:type-name、构造器/selectors 普通一等定义；Pair/Pairof、=/Id 形成语法别名；有限 List/list 卫生宏；零 Π/Σ/λ/调用折叠。 | 固定异构 List 非归纳列表，Pair A Null 非 A 的定义相等，记录不名义化；large type-name 不是 U 居民；schema 跨模块未支持。统一普通 (define v (ann e T)) 是候选设计，不是现入口已支持的无外签名语法。 |
| 数学普通库 | transport/sym/trans/cong、Null singleton 的收缩/消去、积的往返、成员纤维的命题性/嵌入条件、幂等律和证据复用可先提炼为经过检查的普通定义。 | 不能因 fixture 写出某接口宣布原生 Refine/Coarsen/Prop/Trunc、隐式转换或选择已实现。抽象类型应另说明计算及身份契约。 |
| 模块与表示 | 普通数学构造器、selector、checked 投影别名经真实模块重命名和导入已验证，保留证据及不透明边界。 | schema 跨模块、名义/生成式 Struct、接口身份和独立编译逻辑是独立任务。Racket 绑定身份不能自动覆盖数学相等，同布局不授予互换、资源资格或擦除许可。 |

迁移顺序建议：
1. **冻结 Kernel 规则**，先在独立候选 collection 固化已裁决的 Base 表层；保留旧 raw .pp 和旧表层作为可执行参照。
2. **统一 source → elaborator → checked evidence → verifier 的接口**。先精确梳理形式、作用域、透明签名、拒绝原因与差分 oracle；明确 producer 的证据修整不等同于验证原始被删除注解或证明源忠实。之后再评估 #53/#55/#58 哪部分通用实现应提炼为正式检查边界，不直接替换 normalizer。
3. **普通数学库逐项提炼**并有公开契约：优先 transport/sym/trans/cong、标准 Null、有限积等通用定义，然后是依赖记录与证明复用。不把实验中的便利函数一概升级为核心。
4. **模块与后端抽象分开**，在下一阶段分别处理身份导出、生成式类型、可计算/可擦除接口；不在此次迁移引入 Storage。

## 2. 数学库与测试集不倒置

ctp 只测试通用抽象：Setoid、Category 数据与定律、Opposite/Product、字段级及共同封装的投影函子、具体非恒等自然变换。#54 任意中性大结构的独立 ProductCategory 再投影仍有预算反例；#56 共同返回 product 与双投影是不同合同，不能声称已证明原目标或积的全部泛性质。正式库应先沉淀可复用且不依赖范畴专例的 Π/Σ/Id 定义，再决定具名合同 API。用 Marked、Idempotent、异构积等非 ctp 用例保持通用性。不为完整移植 ctp 改数学核心或宇宙。

当前原型性能只支持有限观察：Null 尾统一减少 surface 特判，但同规格 Marked/Category 提取消耗额外正规化工作；#56 中性大类型 100M 无判断是性能问题，不是数学不可表达的定论。简单缓存、递归 WHNF 未全面解决，保留失败测量，不合并为生产优化。未来 NbE、闭包或共享 DAG，先明确语义和不透明边界，以冻结 normalizer 和独立词法模型对照。

## 3. 正式迁移前的最小验收门槛

1. 同一固定源、运行时、精确 SHA 重跑旧 raw、旧 #lang、Null 尾、新 Base 及实际正反例，检查 source span、预算无判断。联合 CI 明确覆盖研究 fixture 后才称联合研究验收；基础 CI 不替代实验。
2. 候选展开先可信 checker 检查，再独立 scoped evidence 重检、保留旧/new差分 oracle。检查捕获避免、同名异绑定、forward reference、局部/顶层 pattern、空模式、匿名构造综合失败、大 schema、透明/不透明、module rename。
3. 记录旧导出观察是否改变。Null 尾把单字段裸类型迁为 Pair T Null，是真实类型表示变更。另有迁移样例、明确等价或兼容边界，不改历史快照/proof。数学同构非定义相等。
4. 正式 API（命名、collection、Base/Elaborator 组织）交维护者裁决。名义类型、一般 schema 导出、通用 motive、匿名构造推断或一等形式分别建最小验收，不捆绑进 Kernel。
5. PreRacket/Box v0.5 参考模型仍冻结。Storage→用户 Heap→重建 Box 是长期综合验收；资源、执行、表示、擦除契约需要独立语义保持。不得从静态命题证明推断运行权限或 Storage 已完成。

## 4. 历史归档

保留 #45（旧教程）、#48（旧问答）原分支和精确 HEAD；研究汇流的 docs/tutorial-zh-base-candidate 和 docs/questions-zh 是已裁决语法下的候选更新，实际程序与未来伪代码分开。保存 #50/#54/#56/#59/#61 各分支、测试入口、反例与测量，不以新同形程序改写旧观察。旧 pre-pie-surface、Null 尾 collection、base-surface-next 保留独立路径，不混装。两代 checked evidence 作为工程对照保存，经正式迁移审查才决定复制代码哪些可收敛。归档既不宣告所有数学性质已证明，也不关闭尚待裁决的问题。

建议收尾后暂停新功能研究，将此验收状态作为下一阶段 Base 正式迁移的候选入口，待用户审阅再开正式实现 PR；旧 Kernel、master、历史 refs、未合并草稿和未完成证明均原样保留。
