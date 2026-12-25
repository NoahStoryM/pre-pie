# 跨模块依赖 Record 的原生绑定（隔离候选）

基线：`50afdf2102c4c07f3cc747b56932c8f5b83a59e1`。承接 #81 / #82 的
数学结论，但不依赖其分支；也不依赖局部绑定、SSA、立即调用研究。此为独立
研究草稿，**不改变正式实现，不引入新数学规则，不请求合并**。分支内只修改
Base 的 `private/surface.rkt`，添加实验与现有 CI 中的独立验收步骤，Kernel、Elaborator、
正规化器、Checked Core 及其独立重检器保持原样。

## 1. 用户模型

Signature = 依赖 Record；Unit = 依赖函数；Linking = 应用。由原生
`require` / `provide` 传递数学名称和既有的 Record 结构元信息，不引入新的
模块系统或把签名视为公理。

`provider.rkt`：

```racket
#lang pre-pie
(provide CellAPI cell-api cell-api-Cell cell-api-make cell-api-read cell-api-law)
(define carrier : Type0 Word)
(record cell-api
  ([Cell : Type0]
   [make : (→ carrier Cell)]
   [read : (→ Cell carrier)]
   [law : (Π ([w : carrier]) (= carrier (read (make w)) w))])
  #:type-name CellAPI)
```

消费者直接导入：

```racket
#lang pre-pie
(require (rename-in "provider.rkt" [CellAPI API] [cell-api C]))

(define (roundtrip [api : API] [w : Word]) :
 (= Word ((cell-api-read api) ((cell-api-make api) w)) w)
 (cell-api-law api w))

(define (run [api : API] [w : Word]) : Word
 (match api [(C T make read law) (read (make w))]))
```

一次声明产生类型名（schema 的数学类型拼写）、普通透明构造器和普通透明
访问器。用户可独立选择导出哪些名字。仅导入类型名时可以使用已有的
`Record`、`make-record`、`make-record/named`、`get` 和 `with-record`；
不凭空引入构造器/访问器的名称。仅导入构造器时，其真实绑定可用于模式，不
凭空导入类型名或其他访问器。依照原本地 Record 的零元折叠规则，`(CellAPI)` 与 `CellAPI` 完全相同；非空应用并非类型函数。重命名、前缀、选择导入、排除、重导出由
Racket 自己解释。字段名是 schema 的结构标签而不是第二套模块命名空间。
结构相同、标签不同的两个 Record 仍数学可转换，构造器模式只提供结构分解，
不授予名义身份。

`CellAPI` 是大类型，不能作为 `Type0` 的居民；仍可作为函数参数和结果类型。
没有把大类型降格为小类型，也没有新增 universe。

## 2. 简单候选：冻结提供方已经解析的 schema

原版本地 Record 的 schema 在 `checked-body` 的编译环境内，导出构造器与
访问器却未导出 schema。单纯把原字段语法传到客户端并重新宏展开并不可靠：
卫生绑定的作用域并不能保证宏是纯函数。客户端重新展开提供方的字段宏，
可能观察不同的 phase 状态、重复副作用，甚至产生另一个 Σ。实验
`field-macro.rkt` 故意只接受一次字段宏调用；嵌套 Record 被多次使用且通过
独立重检，实际没有重放字段宏。

选择仅复用提供方已编译的 Core-source Σ shape、字段标签、已解析字段类型、
binder 身份，以及实际外部数学引用的 runtime slot。它们作为一个原生
syntax binding 的 payload 一次生成。对外真实构造器 marker 关联该同一
schema binding；对外仍是普通一等 checked term。数学类型名称不是宿主值，
也不是新的 kernel global 类型定义。消费者实例化 metadata，将外部引用
重映射至真正的 checked slots，freshen 局部符号，不重新执行原始字段宏，
并将完整结构继续送进原有的 Core checker 与独立 Checked Core 重检。

闭包锚定到提供方构造器的真实 runtime slot；即使客户端只使用类型语法，
提供方整个数学 unit 仍进入 G1 检查，而不是仅相信 phase marker。
`negative/bad-provider.rkt` 内部错误证明未导出，类型名-only 的消费者
以及只 require 未使用的消费者均必须拒绝；编译 `.zo` 并不是数学验收。
私有依赖类型及未导出的 checked term 可以通过其实际 lexical slots 保持
结构的正确性，客户端不能以未导出的文本名称访问它们。此处特意不主张
一般宿主值认证或恶意 Racket 插件安全；Racket 宏是宿主层可执行代码。
仿造同名 host struct marker 不被当作数学 schema；复制真正 marker 则是
合法 alias，与原数学 marker 的语义一致。跨 phase 不会凭名字自动导入。

## 3. 抽象实践：签名、实现、密封与定律

`sealed.rkt` 使用已导入的 CellAPI，在内部先用透明 Pair 实现构造并检查
实际定律，最后只对整个实例 `seal` 使用现有 `define-opaque`，再提供
`Cell`、`create`、`read`、`law`；客户端无需手写 Σ schema。客户端
`sealed-client.rkt` 可以使用定律，不能凭反身性计算隐藏操作，不能把
Word/Pair 直接伪装成抽象 Cell。此为当前 opaque 规则的实际示例，**不是**
赋予同一绑定“在本模块透明、在外部不透明”的新语义；原定义依旧在所有
引用处遵循已有语义，内部透明工作通过单独未导出的 `inside` 保留。

未来若需要薄密封语法，可基于该结构派生、显式指定哪些绑定公开与密封；
目前不形成新语法提案或通用 unit/sig 系统。仍须独立讨论透明边界、身份与
表示是否共享、生成式模块、跨语言 ABI 与 G2；本实验仅 G1。现有规则及用户
对 #81 的正式裁决不变。

## 4. 运行与回放

```bash
python research/experiments/record-schema-cross-module/run.py \
  --racket racket --output /tmp/record-schema-fresh
```

运行器创建临时真实 collection，核对来源，并复制 fixture，禁止覆盖结果目录。
运行 13 正例、23 反例，每个两种模式；独立重检 stdout 标志必须对应每个
checked closure；13 个最终 closure 再直接交给冻结的 `replay-source.rkt`
重放。两种模式的 `core-schema` vs `core-explicit` 完整输出逐字节比较。另将直接/rename/prefix/re-export 的 `(TypeName)` 零元折叠与裸名称逐字节比较；非空类型应用和宿主表达式仍拒绝。
类型名-only 依赖闭包固定为 13 声明，包含提供方私有依赖与未显式导入的
实例。先独立冷编译提供方、再在新进程从未编译消费者重新展开 schema
（五个消费者必须准确复现原 trace），然后冷编译并重验所有正例以及错误
G1 提供方。源码和编译产物哈希保护。原 CI 仍在，在现有 CS9.3 surface 验收中另增仅本研究的一步；本地可使用实际 CS8.16 + compiler-lib，不冒充 9.3。

关键样例：
- `client/type-only/ctor-only/reexport-client`：完整接口、只导入类型或构造器、
  rename、only、except、prefix、re-export、依赖 match、顶层 match-define。
- `nested-client/macro-client/copied-client`：大 Σ、嵌套私有 schema、只允许
  一次展开的字段宏、提供方模板在本地遮蔽下保持卫生、真实 marker alias。
- `structural`：结构性类型转换，不把 schema 元信息变为名义身份。
- `sealed-client`：透明实现、opaque 边界、接口定律可用；伪装表示或非法
  refl 均拒绝。
- `negative`：不正确的定律、G1 全提供方、phase-only/错误 phase、排除后
  名字不可用、字段/模式 arity、错误结构及宿主伪造、局部名称遮蔽、前向
  schema、大小类型边界、重复类型名称。未改变现有 forward/recursion policy。

## 5. 待独立复审与维护者裁决

1. 是否采纳“类型名称的 schema marker 和构造器 marker 可独立原生导出”
   的体验？类型名称-only 已允许结构性构造/匹配辅助宏，因此隐藏构造器
   名称不意味着隐藏表示；若需要抽象类型，应由数学 opaque 边界控制。
2. 是否维持已编译的结构 metadata，不做源 AST 重放？建议采纳。若需要
   缓存/优化，应保持原生绑定与 checked slot 关系，不以打印名作身份。
3. 哪些已有 Record 辅助形式需要未来整理？本实验不新增、不删除公共语法。
4. 薄密封先独立研究，不与 schema 导出耦合。本研究不更改 opaque 数学语义，
   不使接口声明替代证明，不为大 Σ 增加特例或公理。

独立 Sol 在初版发现导入 schema marker 被误当宿主 transformer：本地 `(LocalType)` 可折叠、导入 `(TypeName)` 却拒绝。仅在两个 native-transformer 分支排除真实 exported-schema marker；原宿主使用仍拒绝，既有类型应用判断保持。新增正反例和完整 trace 对照。尚未完成更新后的独立代理与远端 CI 最终验收。在维护者确认之前不合并、不发版。

## 6. 历史验收的明确研究差分

Racket CS9.3 run 51767182003 在旧历史负例 `schema-export.rkt` 处停止；
已冻结的 reference 仍正确拒绝，而 #85 候选已经支持该语法。教程旧
`15-schema-export.rkt` 同样属于这一已改变的候选边界。不能为了旧断言
回退功能，也不应该跳过历史反例或改写冻结教程。

新的 migration surface 路径先照旧核验原历史负例拒绝，再对同一个原例的
既有 Type0 拼写迁移版本显式检查候选的 source/independent 两模式，
比较精确 scoped Core 并直接重检。其他历史负例不变。docs CI 对旧教程
runner 传入显式 `--record-schema-candidate`，只要求旧 15 号原文件在
候选中转正并验证其全部 checked closures；其他所有教程正负例不变。
不带此开关仍保留正式教程旧断言。根 README、正式教程和语言参考保持
master 基线内容；本研究 README 记录候选的新增体验。可以在本研究分支
运行：

```bash
python3 docs/tutorial-zh/run.py --recheck --record-schema-candidate
```

本轮只修正验收迁移差分，不改 schema 实现、Kernel 或数学语义。远端 CI
尚待新候选的验证，未合并、未发布。
