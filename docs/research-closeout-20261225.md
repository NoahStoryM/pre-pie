# Pre-Pie 阶段收尾索引（2026-12-25）

当前正式开发基线：[master 10cc67e1](https://github.com/NoahStoryM/pre-pie/tree/10cc67e1bc75d31f25e64051898083758000091e)。
这轮以已经实现的语言为学习对象，**没有发布版本，也不启动新特性研究**。
后续维护者裁决只更名表层宇宙 U 为 Type0（核心 U 不变）；本索引固定上述历史收尾基线，现行语法以 README 与语言参考为准。
此前的 [Base #70 基线 3916adc1](https://github.com/NoahStoryM/pre-pie/tree/3916adc1c7f027d84437109aa04dd3696c3d814a)
和更早研究基线仍保留。

## 程序员阅读顺序

1. 先读 [README](../README.md) 的安装与 hello 示例；运行
   [00–01 函数教程](tutorial-zh/README.md) 和 [01-functions.rkt](tutorial-zh/examples/01-functions.rkt)。
   理解类型作为值、Π、自动柯里化与 ann。Word 是抽象小类型，不是整数。
2. 读 [02-products.rkt](tutorial-zh/examples/02-products.rkt)：先掌握
   普通积的 cons/car/cdr，再读依赖积 cons*/car*/cdr*、pack/split、Null 与定长 List。
   大 Σ 用 pack/split 或专用访问器。
3. 先了解 [相等与 refl](tutorial-zh/examples/04-equality.rkt) 的最小例子，
   再读 [03-records.rkt](tutorial-zh/examples/03-records.rkt) 的依赖记录、match 与依赖返回类型；
   最后返回第 4 节理解 J 与命题相等。不要把同构或证明直接当成定义相等。
4. 读 [provider](tutorial-zh/examples/05-provider.rkt)、
   [facade](tutorial-zh/examples/05-facade.rkt) 和 [client](tutorial-zh/examples/05-client.rkt)：
   体验原生 require/provide、重命名、卫生宏与 opaque 抽象屏障。
5. 用 [06-math-library.rkt](tutorial-zh/examples/06-math-library.rkt) 直接调用数学库；
   有需要再看 [identity](../math/identity.rkt)、[unit](../math/unit.rkt)、[products](../math/products.rkt)
   的定理定义及证明。若想了解函数语法的完整变体，可读 [07-typed-lambda.rkt](tutorial-zh/examples/07-typed-lambda.rkt)。
6. 读具体 [ctp 单对象范畴](tutorial-zh/examples/ctp/endomorphisms.rkt)
   与[客户端](tutorial-zh/examples/ctp/client.rkt)，体会数学结构、运算与定律同处一个抽象。
   这不是通用 Category/Functor 库，也不是完整移植。
7. 遇到疑问时查[中文语言参考](reference-zh.md)和[实际错误例](tutorial-zh/examples/negative/)。
   Core 规范和实现可按兴趣另读，不是使用语言的前置条件。

完整示例可以分别运行；教程 runner 的 `--recheck` 还会独立复查受检源项。
成功通常没有输出。区分实际通过检查的程序、不能运行的负例与研究草图。

## 研究与正式迁移的对应

| 研究档案（保留原分支） | 已合入的正式迁移 |
| --- | --- |
| [#72](https://github.com/NoahStoryM/pre-pie/pull/72)，HEAD [d0f6f991](https://github.com/NoahStoryM/pre-pie/tree/d0f6f9917b141b2521f0db0424db50c9e22b6296)，[实验报告](https://github.com/NoahStoryM/pre-pie/blob/d0f6f9917b141b2521f0db0424db50c9e22b6296/research/pair-interface/README.md) | [#73](https://github.com/NoahStoryM/pre-pie/pull/73)，HEAD [d7eb544e](https://github.com/NoahStoryM/pre-pie/tree/d7eb544e480526031fc1cdc6e1ebea7f633f73c3)，合并 [0b783eaf](https://github.com/NoahStoryM/pre-pie/tree/0b783eaf3017f17cf32262636a92031f17eeca51)，[合并后验收](https://github.com/NoahStoryM/pre-pie/pull/73#issuecomment-8056690875)：普通积/依赖积六个透明一等函数，类型参数显式，大 Σ 仍支持。 |
| [#74](https://github.com/NoahStoryM/pre-pie/pull/74)，HEAD [1d4cfcc4](https://github.com/NoahStoryM/pre-pie/tree/1d4cfcc40d622bef69de3fd41aeb33b1ba08e063)，[隔离报告](https://github.com/NoahStoryM/pre-pie/blob/1d4cfcc40d622bef69de3fd41aeb33b1ba08e063/research/match-let-binding/README.md)及[隔离验收](https://github.com/NoahStoryM/pre-pie/pull/74#issuecomment-8056291098) | [#76](https://github.com/NoahStoryM/pre-pie/pull/76)，HEAD [33b1d68e](https://github.com/NoahStoryM/pre-pie/tree/33b1d68ea81d995c54b9c64614f5a00e082257d3)，合并 [5a4e547c](https://github.com/NoahStoryM/pre-pie/tree/5a4e547c8be4d7e77f183e4e0c3ea643583e778e)，[合并后验收](https://github.com/NoahStoryM/pre-pie/pull/76#issuecomment-8057941578)：match 变量依赖、一般表达式/ann 常值族，取消公开 #:motive。透明 let 没有迁移。 |
| [#75](https://github.com/NoahStoryM/pre-pie/pull/75)，HEAD [d0e70329](https://github.com/NoahStoryM/pre-pie/tree/d0e703297eef2172ccf4815e758e65261fd09008)，[自动导入候选](https://github.com/NoahStoryM/pre-pie/blob/d0e703297eef2172ccf4815e758e65261fd09008/research/automatic-imports/REVIEW-ZH.md)、[Phase 1 对照](https://github.com/NoahStoryM/pre-pie/blob/d0e703297eef2172ccf4815e758e65261fd09008/research/phase1-bindings/README.md) | [#77](https://github.com/NoahStoryM/pre-pie/pull/77)，原独立验收 HEAD [00995cd3](https://github.com/NoahStoryM/pre-pie/tree/00995cd393ed9e35796ed8d8858a43e320a776ca)，[原验收](https://github.com/NoahStoryM/pre-pie/pull/77#issuecomment-8057438058)；整合 #76 后 HEAD [12144ba8](https://github.com/NoahStoryM/pre-pie/tree/12144ba89f17622fa8031f520208f4500298ef96)，合并 [10cc67e1](https://github.com/NoahStoryM/pre-pie/tree/10cc67e1bc75d31f25e64051898083758000091e)，[整合验收](https://github.com/NoahStoryM/pre-pie/pull/77#issuecomment-8057993338)：默认识别数学绑定、原生 require/provide、真实词法语法身份、G1。未引入 for-math 或 G2。 |

研究草稿 #72、#74、#75 记录了探索方案、反例、复现补丁与取舍，不是正式实现；
建议作为已裁决部分的历史档案保留，未裁决部分独立阅读，不合并整个实验。
截至此索引，三个研究 PR 仍是草稿，正式 #73、#76、#77 已合入。
各正式验收的 CI 与实际测试记录在上述评论；未把研究分支未应用的 CI 或外部代理报告
合并计入正式实现的验证统计。历史 pinned 原件保留，迁移对照只修改临时副本，
通过精确作用域比较，未过滤声明。Kernel、正规化器、独立重检器与现有预算规则不因这轮迁移变化。

## 已知边界和未决事项

- Π、Σ、Id 数学规则、大/小类型区分、透明/不透明定义及原有正规化语义保持不变。
  公开 refl 只接受小类型；不能通过函数外延性、证明无关性、记录 η、等式反射等不在核心的原则偷换证明。
- 明确去掉旧双值 cons、旧单参投影，以及公开 imports、match #:motive；
  保留预期类型的 pack、显式 motive 的 split、依赖积星号函数、真实词法绑定的 match。
  通用 motive 推断、嵌套/可失败模式仍未解决；零字段匹配沿用具体值检查。
- 模块使用 G1 完整相关提供者检查单元，Racket require 仍实例化提供者。
  Phase 1 标记不是证书；宿主宏必须实际产生数学语法绑定，并经可信检查。
  不将当前阶段分流视为任意宿主顶层宏、有序展开、模块签名或跨模块 schema 系统。
  实际模块指令与局部冒号遮蔽有窄语法限制。
- 透明 let、直接应用特化、名义 Struct、跨模块 schema、G2、正规化性能与证据复用等
  保留为后续议题；不因当前验收自动推进。完整宇宙层级、命题截断、Refine/Coarsen、
  Storage、线性资源与运行期后端继续留在长期研究范围。
- ctp 仍是数学表达验收集，不是决定语言核心的完整移植目标。
  预算耗尽表示未取得判断，不是已证明错误；有限回归不等于整个实现的编译正确性定理。

进一步路线见[正式迁移后的研究路线](research-roadmap.md)与
[PreRacket #186 长期总纲](https://github.com/NoahStoryM/pre-racket/issues/186)。
