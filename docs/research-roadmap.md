# 阶段一正式基线与后续研究

本文件是 [PreRacket #186 长期研究总纲](https://github.com/NoahStoryM/pre-racket/issues/186)
的 Pre-Pie 侧阶段索引。不修改旧规范，不把下一步研究提案当成已裁决
功能，更不表示已经开始新实现。

## 一、正式开发和研究历史分别保留

- 正式 master 基线：[第一阶段合并 #64，ee943e7c](https://github.com/NoahStoryM/pre-pie/tree/ee943e7cc074afe6ff56014221c117e008c16b33)。
  已有 Racket collection、Base、常用数学库以及源检查/可选独立重检边界。
  冻结的数学规则、旧归约器、旧 CLI 与研究验收仍保留。
- 独立研究汇流：[0b2051ec](https://github.com/NoahStoryM/pre-pie/tree/0b2051ecc0fd0459f1b114385de3bb2db1c1031e)。
  两条研究线的全部原始历史、实验、证明义务及失败/预算无判断用例保留，
  不将整个实验树直接作为正式实现。迁移的来源见[输入清单](../research/formal-migration-stage1-inputs.md)。
- [现行用户教程](tutorial-zh/README.md) 与[参考](reference-zh.md) 使用正式入口。
  [历史 #45 教程](https://github.com/NoahStoryM/pre-pie/tree/0ee1e3ae10d9acd60398ae2879a82ba3aee09486/docs/tutorial-zh)
  和 #48 问答保留原本的语义、伪代码/实际测试区分，不拿旧语法冒充正式功能。

| 研究内容 | 固定研究来源与当前边界 |
|---|---|
| 架构、ctp、依赖记录、Null 尾、Base | #50 e4381123 → #54 6be253f5 → #56 1bf0d5d2 → #59 1ce439cb → #61 eb69925f |
| 独立核心、证据与精准投影 | #53 4e183cd8 → #55 03cf0e08 → #58 d74fd518 |
| 研究汇流与正式迁移 | #62 0b2051ec；#64 6272178a → master ee943e7c |
| 旧文档 | #45 0ee1e3ae；#48 85085d5f |

前两条研究线的 tip 都是 0b2051ec 的祖先。#64 只迁移已验收内容；
上表不是逐一再合并旧草稿的指令。归档建议是保留研究引用、
分支和所有反例，待维护者决定是否关闭已由汇流和迁移替代的草稿；
关闭不等于再次合并，不删历史、不 squash/rebase。
旧问答可迁移其经过实际验证的内容，而不将旧设计伪代码当作现行 API。

## 二、下一阶段候选，按依赖关系审查

1. **使用者体验和正交性：[Pre-Pie #63](https://github.com/NoahStoryM/pre-pie/issues/63)。**
   先比较现有检查式 cons/list、显式小类型交错参数的普通构造函数、
   仅处理可见注解的卫生宏，以及经 elaborator 作真正源类型综合的
   typeof 查询。后两者不是同一个操作。最小反例：一个语法宏可以从
   `(ann Word Word)` 取出 Word 而不检查错误正文；受检 typeof 不可
   将这当合法类型查询。没有预期类型的 λ、Σ 引入不能只凭元数决定类型；
   大类型形成不能偷渡为 U 的居民。先明确数学语义、作用域和可判定的
   保守拒绝边界，优先普通定义和 Racket 派生；不新增 Kernel typeof。
2. **模块和宏的抽象屏障。** 在现有 require/provide、rename/re-export、
   opaque/transparent、词法遮蔽和独立身份正反例基础上，评估类型查询、
   跨模块 schema、模块签名和版本契约。绑定身份不是数学相等。
   目前检查的是实际源闭包；不假设通用模块签名或可序列化认证。
3. **正规化与共享。** 保留现有 syntactic normalizer 和预算做对照。
   先测大型依赖记录的重复代换、透明展开和证据大小，再比较 WHNF、
   缓存、闭包/延迟代换、NbE 等隔离方案。不改变定义相等和不透明规则；
   区分预算无判断、源拒绝和独立重检差异，不以 ctp 用例硬编码优化。
4. **普通数学定义与验收。** 保持数学库的小载体通用定义，优先改善
   证明复用和 Base 表达；ctp #34 作为短期非平凡数学表达测试集，
   不扩张为完整移植或替代语言设计。若现有构造不能表达案例，区分
   数学能力不足、必要假设、表层不足和实现性能，保留最小反例。
5. **远期候选。** 宇宙层级和命题抽象、命题截断、Refine/Coarsen、
   静态/运行语义、线性资源，以及基于 Pre-Pie 研究 Storage、用户定义
   Heap 重建 Box 语言，均保持独立设计议题；现阶段不实现，不扩大核心。
   保留 PreRacket/Box 参考实现与生产基线。先厘清数学与跨语言抽象，
   再考虑程序执行。参见旧[研究路线](../research/roadmap.md)与
   [PreRacket #187](https://github.com/NoahStoryM/pre-racket/issues/187)。

所有新设计先独立研究、复审和保存反例，再由维护者裁决；不自动采纳
新公理、规则或语法。验收保持旧 core/CLI、独立 evidence、正式表层、
数学库、文档、真实包安装和 pinned research replay 的分层契约
（[迁移 CI 说明](../tests/migration/README.md)）。
数学语义、极小可信核心、SICP 抽象屏障和自然使用体验优先于功能数量。
