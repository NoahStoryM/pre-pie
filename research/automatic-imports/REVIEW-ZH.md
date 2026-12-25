# 模块统一：独立研究对照（冻结基线 a8d3d7b4）

本研究不改变正式语言、Kernel、正规化器或独立重检器。候选补丁仅供复制到冻结基线运行。#73 的正式积接口迁移及 #74 的 match 研究独立于此。

## 已实际复跑的方案 A：Phase 0 描述符

沿用 private term 值。原生 require/provide 按词法绑定身份发现实际被引用的数学定义，不再解析 require 规格或要求重复 imports。按声明而非整个 unit 裁剪消费者检查闭包，但提供者仍完整检查。真实 Racket 8.16：14 项实现案例及 40 项独立双模式案例全部通过。原型 README、补丁与 replay.py 可复现；另保留未通过的保留名冲突反例。

- only-in / except-in / rename-in / prefix-in / re-export 均由 Racket 管理；本地及导入绑定使用词法身份；跨模块宏可引用其定义处私有数学绑定。
- 不透明身份的合法重导出保持；不同定义仅因布局、名字或实现相同不会被合并。
- 收集类型及正文的传递依赖（包括不透明正文用于独立核检）；未使用定义不进入消费者闭包。当前实现仍需遍历全 unit 建索引，且 Racket 聚合模块的依赖实例化并不因此惰性化。
- 普通宿主值不是有效数学项；真实 term 描述符经过宿主别名仍可能被使用。宿主宏不是安全沙箱；不声称对恶意宿主执行环境的隔离。
- 已知反例：`(require (only-in racket/base [add1 Word]))` 后 `(define X Word)` 静默解析内建 Word，而非原生导入绑定。不能作为正式实现接受。应拒绝冲突或改为绑定感知的保留语法识别。

## 独立 Gemini Neon 方案 B：封闭 Phase 1 绑定

真实 Neon 对话在冻结 a8d3d7b4 上通过 GitHub MCP 及只读克隆研究。其报告独立原型使用私有不透明 `math-binding(rt-id)` 作为 phase 1 transformer，指向未公开 phase 0 已检 term 槽位。Base 用 syntax-local-value 判断数学绑定，先于 procedure? 宏展开分支。按 rt-id 自由标识符同一性去重；本模块前向/递归引用必须先显式拒绝。普通 Racket 尝试在表达式位置使用数学绑定，transformer 报诊断；原生宏可卫生引用提供者私有数学绑定。宿主 phase 1 仍不是安全沙箱。

Neon 自报 Racket CS 8.7、PREPIE_VERIFY_SOURCE=1、raco make 跨模块 .zo 实测，正反例涵盖私有宏、phase 隔离、标识符重导出、opaque、forward、自引用、宿主值与 imports 移除。报告的消费者闭包 G1 unit 与 G2 decl 相比：sym 7→3，pair-swap 21→2，混合导入 28→10，综合案例 27→24。聚合数学库依然急切完整实例化；子路径导入可避免不必要提供者加载。上述是 Neon 的独立实测报告，尚无其原型文件可供本地逐字节复跑，不能列入本仓库 14+40 通过数。其建议优先复用原生绑定、允许 Racket 的顶层遮蔽，并独立裁决 G1/G2。

## 待决与下一实验

A 的优势是最小修改且真实主机别名保持原描述符，缺点是编译期分类信息有限。B 的优势是可在展开期分类、具名诊断、隐藏运行期槽位；代价是不同阶段的 transformer 表示、对宿主值接口不兼容，以及必须显式防止 forward/self。两者均无须新数学公理。B 应先做独立可复现对照；不能把自报结果当作已独立复跑。

另外比较显式 `for-math` 原生 require transformer：若作为导入意图/限制（非 Racket phase shift），仍须支持跨模块宏私有绑定、组合 require spec、已检查描述符分类和精确诊断。尚未实现或决定这一变体。维护者需要选择默认自动导入还是显式数学导入；决定保留语法名冲突、顶层遮蔽、G1/G2 迁移粒度、宿主宏范围（表达式与顶层是不同问题）。跨模块 record schema 仍独立研究。
