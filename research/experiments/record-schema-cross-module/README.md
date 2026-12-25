# 跨模块结构 Record：从 #85 到正式迁移

历史原型 [#85](https://github.com/NoahStoryM/pre-pie/pull/85) 的冻结 head
[`73866f24`](https://github.com/NoahStoryM/pre-pie/tree/73866f24037bed3ce63ee67d21c6632fc9100e50/research/experiments/record-schema-cross-module)
保留完整实验、分支和原始验收，基线为 `50afdf21`。本次正式迁移基于
`a45c1b61af1f9dcbc70c9254fb143174a75c5829`（#87 已合入）的独立草稿，
不请求合并或发版。并不直接合并旧研究分支。

## 用户模型与限制

- 原生 `require/provide` 可分别导入/导出结构类型名、普通透明构造器、访问器。
  只导入类型名也可使用原有 Record 结构辅助写法；没有自动引入未公开的名字。
  构造器模式按其词法身份查找结构（即使类型名未直接导入），rename/prefix/re-export
  保留身份。显式命名/结构类型相等不等于名义身份。
- 大类型仍不属于 Type0；无额外宇宙或通用签名、Unit、实例化、G2、名义
  struct 或逐声明裁剪。结构表示并不因构造器名字未导出而密封；真正抽象应显式
  `define-opaque`，其内部/外部语义不变。
- 只编译提供方已解析的 Core-source Sigma 形状、依赖字段及 checked slot 映射；
  不重新执行提供方字段宏。真实构造器 marker 关联 schema；不是额外数学原语，
  不是可用作宿主值的一等描述符，也不是独立证明。G1 提供方完整检查，并保留
  Racket eager 实例化与正常 phase 语义。复制真实 marker 是 alias，不声称宿主沙箱。
- #87 的透明局部定义、同组重名及 lexical shadowing 保持。共享 host-transformer
  判别排除数学 binding 与 schema（包括 #87 新增的展开入口），保留原宏源码定位。
  对普通 lambda/ann 不引入立即应用特化。Kernel、elaborator、正规化器、
  独立 Checked Core 重检器相对新 master 不变。

## 验收

```bash
python3 tests/migration/record-schema/run.py --racket racket --output /tmp/record-schema-fresh
python3 docs/tutorial-zh/run.py --recheck
```

正式测试复用冻结研究实际 fixture，并增加 #87 跨模块局部定义和零元类型折叠的
交互。源码两模式、每个 checked closure 的独立收据、直接精确 scoped Core
重检、提供方先编译再冷展开消费者、全部冷编译、真实/伪造 marker、
封装、G1 无效提供者、遮蔽、phase 和原语错误均核验。CI 使用同一正式入口。

旧官方历史 fixture `schema-export.rkt` 仍在 `0b2051ec` reference 的原语言中拒绝；
只用既有一行 Type0 拼写 adapter 在正式语言中转正，双模式精确差分并用冻结独立
重检。教程原 15 号文件逐字节迁移到正例 09，普通教程入口无需研究 flag；
其他旧负例及预算门不变。历史 #85 r3 的研究 flag 仅保留在其原研究分支。
