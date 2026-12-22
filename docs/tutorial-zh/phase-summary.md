# Pre-Pie 研究阶段收尾

## 已建立的基线

- 目标是独立小型静态数学语言，探索在 PreRacket 之外表达类型级计算和证据；不是将 PreRacket 当前类型系统直接替换。
- 一个可写小宇宙 U、元语言的 small/large 形成判断、Π/λ/application、Σ/pack/split、Id/内部 refl/based J、顺序检查的非递归定义和透明/不透明边界。普通箭头与非依赖 Pair 是派生句法。定义相等为 α 与兼容的 β/δ（含 split/J 的 β）；没有 η、等式反射或证明无关性。参见 [core](../../spec/core.md)、[Sigma](../../spec/sigma.md)、[Id](../../spec/identity.md)。
- [Pi 元理论](../../research/metatheory.md)、[Sigma 元理论](../../research/sigma-metatheory.md)、[Id 元理论](../../research/id-based-j.md) 提供纸面论证及边界。数学正规化/合流/保持性论证不等于可执行检查器形式化正确性；有限正规化预算仍可耗尽。
- `private/core.rkt` 管理作用域表示（de Bruijn 与全局身份）；`private/check.rkt` 双向检查与表层展开；`private/normalize.rkt` 语法正规化/替换/透明常量查询；`main.rkt` 是文件/查询 API 边界；独立命名替换 oracle 用于 differential tests。宿主 Racket 不作为对象语言归约器。
- [#39](https://github.com/NoahStoryM/pre-pie/pull/39) 依赖记录及显式封闭接口探针；[#41](https://github.com/NoahStoryM/pre-pie/pull/41) 独立可运行 Racket #lang pilot，利用 Racket 绑定及宏，模块实例化重查依赖闭包，增加记录及 ctp 案例；[#44](https://github.com/NoahStoryM/pre-pie/pull/44) 将公开 refl 作为小类型载体上的普通透明函数，并明确零长度 Π/lambda/application/define 是空折叠。上述 pilot 不改变旧 .pp 核心及 PreRacket 生产内核。
- #44 阶段验收（Racket CS 9.3）：156 核心测试，38 surface 测试，CLI、旧 identity.pp 与七个实际 #lang pilot 模块成功。当前 CI 的 Minimal core 只覆盖既有核心/CLI；surface 须额外运行其 check.rkt。#41 的正规化计量试验仅研究成本，不是已采用的算法优化。

## 主要研究结论及适用范围

- **Refine / Coarsen：** 对小类型 A 的证据对 Σ(x:A).P(x)，若每个 P(x) 有局部 hProp 证据，投影才具有子对象式语义；证据的命题相等不意味着定义相等或自动擦除。[Refine 探针](../../research/refine-subsets.md) 与 [Coarsen 探针](../../research/coarsen-split-classifiers.md) 检查了指定 split classifier（给定 section 及其路径）上的等价关系、因子分解与逐点唯一性；不提供一般商类型或 choice。[两者的关系与边界](../../research/refine-coarsen.md)。
- **Trunc：** [小命题截断候选](../../research/small-propositional-truncation.md) 研究仅向 hProp 消去、命题式 β 计算的惰性截断；[逻辑层](../../research/truncation-logic.md) 区分 Σ 携带证据与截断后的 mere existence。只有纸面设计与探针，不是新增核心形成/消去规则，也不推出一般可判定性、proof irrelevance 或运行时擦除。
- **证明、计算、执行导出：** [proof and execution](../../research/proof-and-execution.md) 区分正规化、典范性和可执行语义；可检查的存在或唯一性证明不自动生成运行时代码。[executable-export](../../research/executable-export-judgment.md) 提出对特定受检查项及链接环境的独立执行导出判断，明确表示、ABI、强制求值的封闭证据等边界，而不是 U 上的布尔谓词。
- **共享源与表示：** [source-once](../../research/experiments/shared/README.md) 实际从有限 selector 的一份已检查 Pre-Pie 源导出 PreRacket 并核对 Path A/Wasm；仅对指定输入及纯语法子集有效。[擦除反例](../../research/shared-erasure-and-resources.md) 表明所有权、非终止、布局、封闭证据等不能因静态证明或结果未使用而自动删除。
- **积、组合及独立链接：** [product layout](../../research/product-structure-and-layout.md)、[open composition](../../research/open-composition.md) 与 [separate link](../../research/separate-link-contract.md) 证明了特定纯产品 routing 模型的恒等/组合，并用两路实际重放、负例检查验证了开放绑定、跨阶段与链接边界。类型树和声明身份不能被槽位数替代；无全语言翻译、一般编译器正确性或独立生产者验证定理。
- **ctp / 记录 / 接口：** [ctp](../../research/ctp-categories.md) 与 [records](../../research/records-and-module-boundaries.md) 研究依赖索引态射、setoid、法则证据、Σ 记录与封装边界；[#37](https://github.com/NoahStoryM/pre-pie/pull/37)、[#39](https://github.com/NoahStoryM/pre-pie/pull/39)、[#41](https://github.com/NoahStoryM/pre-pie/pull/41) 提供实例检查，含 Hom 逆/协变、自然性及重导出；逐点证明不授予函数外延或一般范畴/商的全局打包。

## 冻结坐标

本教程对应的 master 合并基线与冻结分支 [research/surface-refl-baseline](https://github.com/NoahStoryM/pre-pie/tree/research/surface-refl-baseline) 均指向 [397a83b9d241b3708985aefd8dea93778f088b66](https://github.com/NoahStoryM/pre-pie/commit/397a83b9d241b3708985aefd8dea93778f088b66)，内容树为 `a4222866cd4858382a3cd0f6e3d600e7d63c5601`。此前保留的研究基线分支包括 [minimal-core 246f4e5](https://github.com/NoahStoryM/pre-pie/tree/research/minimal-core-baseline)、[sigma e450c25](https://github.com/NoahStoryM/pre-pie/tree/research/sigma-baseline)、[id 3672fb4](https://github.com/NoahStoryM/pre-pie/tree/research/id-baseline)、[source-once 3c353ea](https://github.com/NoahStoryM/pre-pie/tree/research/source-once-baseline)、[product-layout 088ae2d](https://github.com/NoahStoryM/pre-pie/tree/research/product-layout-baseline)、[records-interfaces db12e72](https://github.com/NoahStoryM/pre-pie/tree/research/records-interfaces-baseline)。文档后续更新不改变这些研究基线。

## 明确不承诺的事项

- 大载体的 Id 可形成及消去，公开小载体 refl 暂不能引入；旧 .pp 保留 check-only refl。后续决策不能暗中引入 U : U 或以重载绕过大小规则。
- 没有一般高阶类型宇宙层级、归纳类型、全局分类器/商、一般类型推断、证明自动化、通用签名/生成式模块、独立验证接口缓存、机器布局/资源线性模型或运行时代码生成。现有研究文档的探针不等于全部设施已经实现。
- 无隐式 trap 是 PreRacket 保持纯性的方向，不是 Pre-Pie 目前实现了异常或 trap 机制；对象语言的现有静态核心与 host 工具失败/预算耗尽必须分开讨论。curry / uncurry 可以在确定的对象语言片段中作为普通函数研究；不假定程序语言的一般数学性质可自动判定或由转换检查器保证。

## 下一阶段依赖

先熟悉当前用法及语言语义，再选择研究议题。规范及 pilot 都是现有可核验基线。长期桥接 PreRacket 时仍需独立决定资源模型、静态证据怎样关联运行时表示、擦除及 ABI；当前数学证据不自动授予任何线性资源能力。参见 [研究路线](../../research/roadmap.md)、[共享擦除及资源](../../research/shared-erasure-and-resources.md)、[可执行导出判断](../../research/executable-export-judgment.md) 和 [PreRacket #186](https://github.com/NoahStoryM/pre-racket/issues/186)。没有因为本阶段收尾而提前启动后续语言设计。
