# P1 · 用依赖记录表示组件接口、链接与密封（研究）

对应 [#81](https://github.com/NoahStoryM/pre-pie/issues/81)，冻结正式基线 50afdf2102c4c07f3cc747b56932c8f5b83a59e1。关联 [#35](https://github.com/NoahStoryM/pre-pie/issues/35)、[#38](https://github.com/NoahStoryM/pre-pie/issues/38)、[#39](https://github.com/NoahStoryM/pre-pie/pull/39)、[#46](https://github.com/NoahStoryM/pre-pie/issues/46)、[#77](https://github.com/NoahStoryM/pre-pie/pull/77)、[Pre-Racket #186](https://github.com/NoahStoryM/pre-racket/issues/186)。不依赖 #80，不改 Kernel、正规化器、独立 Checked Core、表层或 CI，不引入新语法、公理、宇宙、Storage 或运行时链接器。

## 1. 一个接口就是一个数学类型

[api.rkt](api.rkt) 的实际可运行定义：

```racket
(record cell-api
  ([Cell : Type0]
   [make : (→ Word Cell)]
   [read : (→ Cell Word)]
   [read-make : (Π ([w : Word]) (= Word (read (make w)) w))])
  #:type-name CellAPI)

(define (client [api : CellAPI] [w : Word])
  : (= Word ((cell-api-read api) ((cell-api-make api) w)) w)
  ((cell-api-read-make api) w))
```

这不是公理声明。CellAPI 是一个以 Null 结尾的依赖 Σ，构造器要求具体载体、实现操作与满足该实现的定律。抽象客户端的局部上下文拥有这些字段和证据，并不拥有任何关于表示的隐含等式。参数的载体不能直接转成 Word，read/make 往返的两端一般也不定义相等，须用给定的 proof。

[word.rkt](word.rkt) 令 Cell = Word，make/read 都是恒等函数；[pair.rkt](pair.rkt) 令 Cell = (Pair Word Null)，make 构造 pair，read = (car Word Null p)。实现内可以直接归约并用 refl 证明各自的 read-make。[client.rkt](client.rkt) 给同一 client 两次链接（普通应用），不改客户端证明；透明实例之间的 Word 观察也可直接 refl。两套整体不透明实例各自以提供的定律运行。

再定义 ReaderAPI（get 与逐点 get-make），derive 接受 CellAPI 并构造 ReaderAPI。get 由上游的 read∘make 派生，proof 调用 client。使用同一 derive 链接两个不透明实现，均取得下游定律。[outer-compute.rkt](outer-compute.rkt) 额外对照：透明 derive 的 get 投影及外层 Pair 的 car 仍可规约至同一个不透明 read(make w) 中立表达式，此等式可 refl，但不代表中立表达式可进一步规约至 w。接口描述、实现满足接口、抽象消费者、组合/链接，是四个不同动作；无需把签名本身当公理。

CellAPI 是大类型：其中 Type0 本身出现在类型字段。现行 Π/Σ 允许以它作参数或居民的类型，但不允许把 CellAPI 声明成 Type0 的居民（有实际反例）。这里的一等**组件值/函数**不意味着任意大接口能作为小类型参数传给普通多态函数。接口类型宏不是一等类型值，不能从这个实验推出更高宇宙、一般 first-class unit 或运行期类型检查。[parametric-large.rkt](parametric-large.rkt) 进一步给出实际可用的 Π 居民：任意 A:Type0 与 a:A，返回 Cell=(Pair Word A) 的 CellAPI，客户端证明可复用；而 [negative/interface-family-small.rkt](negative/interface-family-small.rkt) 试图令一个含 Type0 字段的 Σ 成为 A→Type0 函数结果则被拒绝。大接口居民的函数与大类型值自身必须区分。

## 2. 比较四种抽象边界

| 设计 | 载体对消费者的判断相等 | read(make w) 与 w | 法则 |
|---|---|---|---|
| 抽象参数 api : CellAPI | 只有同一 api 的载体共享；不能假定 Word | 不由 refl | 调用字段 read-make |
| 透明 Word / Pair 实例 | 可展开为真实表示 | 对两例均定义相等 | refl 或字段proof |
| 整体 opaque 实例 + 透明投影 | 载体是不能展开的投影；同一 seal 的别名共享 | 不由 refl | 调用投影的law |
| 选择性密封：公开 Word 载体，opaque 操作及依赖law小包 | Word 明确公开；独立实例可共享此类型 | 不由 refl，因为操作包 opaque | 调用投影的law |
| 选择性密封：只 opaque law | Word 明确公开 | 仍由 refl，操作透明 | 可用显式 opaque 证据，但定律的 opaque 不阻止运算归约 |

第三种示例 [sealed.rkt](sealed.rkt) 在提供者内部先用具体 Pair 表示验证 inside、inside-law，再独立定义 opaque published : CellAPI = inside；导出 published-cell/make/read/law 等透明投影。客户端 [sealed-client.rkt](sealed-client.rkt) 可以调用原接口给出的定律，不知道判断相等的具体载体。原实现名称 inside-make 没有提供，直接引用被拒绝；尝试用 pack 构造 published-cell 也被拒绝。注意当前 define-opaque 自声明之后在**定义模块内部**也不展开；提供者保留 separate transparent inside 和 opaque published，不是使同一名称在模块内外具有两个判断等式。这一办法不需要改核心。

另外提供者可以公开一个独立的透明观察 public-roundtrip : Word→Word；它对所有 w 归约成 w，并不公开 Cell 表示。它不是 published-read∘published-make 的定义相等别名：等式由 agree 用 published-law 证明，refl 被拒绝。这是现行小核心下的可选择计算边界，不是神奇的选择性 δ 展开。若想同时隐藏 Cell 且导出的抽象 make/read 组合直接 β/δ 化简，现有整体 seal 不满足。分别声明 opaque Cell : Type0 = Word，再试图定义从 Word 到 Cell 的 make，当前提供者内部也 type mismatch；不能只给一个类型签名就供应未知表示上的函数。需要带依赖的整体包，或未来研究明确额外的受检表示转换/密封机制。

第四、五种见 [selective.rkt](selective.rkt) / [selective-client.rkt](selective-client.rkt)。保持载体公开，只隐藏不想泄露的操作与相关证明，或仅隐藏证明本身。尤其要将依赖的定律与被隐藏的操作**共同包装**；先单独 opaque 某个操作，再用旧 refl 强行证明新 opaque 操作，不是同一个类型。公开或隐藏是导出接口的明确决策，不能给同名值随意改变判断等式。在 parametric-large.rkt 的 known-j/held-j 对照中，透明 proof 的 J 可归约至 w；仅 proof opaque 时，make/read 仍可 refl，而以该 proof 为参数的 J 仍合法、但处于中立态，试图用 refl 强行断言 J 已归约会被 [negative/opaque-proof-j.rkt](negative/opaque-proof-j.rkt) 拒绝。不预设证明无关性或擦除语义。

## 3. 身份、共享与替换的边界

[identities.rkt](identities.rkt) 的实测：
- [facade.rkt](facade.rkt) 使用原生 rename-in 和 provide 对同一 published 重命名、重导出。两个客户端参数通过不同路径获取同一抽象载体，双向传值成功。
- producer 与 consumer 各自接受同一个接口参数，producer 的结果类型精确依赖此实例。经 facade 两次获得同一实例可连接；任意两个未证明共享的接口参数之间交叉传值则拒绝。
- 两次相同输入的透明 identity-component 应用共享载体；连同两次相同输入的**opaque函数应用**也共享类型（同一中立函数调用，不是每次动态生成新名字）。两条不同的 opaque 全局实例声明，即使使用同一 Word 表示和相同构造体，也不定义相等。实测 word-sealed/word-again 的交叉传值与旧 law 复用被拒绝。[origin-a.rkt](origin-a.rkt) 和 [origin-b.rkt](origin-b.rkt) 更进一步完全同字节且导出同名 seal，但两个模块各自声明的不透明绑定不同；[same-name.rkt](same-name.rkt) 同一模块别名通过、跨模块同名交叉拒绝。这里的拒绝只是不能判断转换，并不自动提供内部“不相等”的 Id 否定证据。若真需每次链接都生成新鲜类型，普通 Π 应用不提供该语义，需要独立的静态密封声明/身份设计；不应该偷偷赋予 λ 生成式语义。
- 两个本地 record 声明标签、构造器名不同，而对应依赖类型、顺序和字段类型相同，则是结构可转换，不引入名义身份。类型表示相同不等价于不透明源绑定身份相同。

接口法则保证**只依赖这组法则的证明**可复用，不表示任意两个实现 observationally equivalent。额外例 [extra-law.rkt](extra-law.rkt)：Cell=Pair Word Word，make w=(w,w)，read=car，同样满足 read-make；若再要求 make(read p)=p，p=(a,b) 时左端=(a,a)；用 refl 证明任意 a,b 拒绝。集合解释中只要 Word 至少有两个不同值，这个额外命题有反例（纸笔模型边界；不是新增 Word 数值常量或判别公理）。故不能从单向 law 推出逆律、抽象实体身份或资源唯一使用。此例不实现 #46 线性资源，只说明其未来契约必须写清身份、转移与不相关资源的观察定律。

## 4. 原生模块 / G1：实际限制，而不是新模块系统

record schema 目前仅在声明模块有效：直接 provide 类型 schema 名失败；在客户端导入 constructor/访问器后用 record 模式解包失败。普通构造器和访问器可导出且受核检。研究同时公开一个普通卫生类型宏 (CellAPIType)，展开为显式 Σ，供不同模块标注；[explicit-sigma.rkt](explicit-sigma.rkt) 直接写同一 Σ，也可调用同一个 client。[hygiene.rkt](hygiene.rkt) 在外部局部绑定 Word，类型宏保留定义处 intrinsic Word，客户端用前缀 pp:Word 显示其正确身份。接口宏目前须与本地 record schema 明确写两遍，构造/消费检查会检查实际类型转换，但并不承诺字段标签语义相同。可改成单一显式 Σ 加手写访问器，减少 schema 重复而增加样板。这是后续 schema 导出或派生宏值得研究的实际边界。

当前 G1 导入真实 provider 完整检查单元，非只核公开表签名。反例 [negative/bad-provider.rkt](negative/bad-provider.rkt) 中 good 满足 CellAPI，而后续**未导出** impossible 证明错误；[negative/g1-consumer.rkt](negative/g1-consumer.rkt) 使用 only-in good 仍拒绝错误 provider。raco make 的成功不等于证明认证，实际编译产物新进程初始化仍拒绝。一个接口中缺少 law（只部分应用构造器）、实现操作返回类型错误、law 对不同实现的端点错误、复用另一个 opaque 实例的 law、无证明的 define-opaque，都独立拒绝。没有要求客户端接受自报证明、未经核检的宿主标记或 ABI 契约。与 #35/#38 的历史独立源码/冻结 Pre-Racket ABI/目标产物契约不同，本轮只验证现有原生 Pre-Pie 数学模块和 G1；不重复运行 Path A/Wasm，也不将其旧结果视为当前组件链接证明。当前 G1 不是独立二进制链接/数据保密/安全沙箱：非 provide 的名字在语言中不可引用，不等于源码、trace 或 checked descriptor 不包含来源定义。透明转发内部函数或卫生宏亦可能有意识公开能力。需要长期 #35/#38 的声明级裁剪、持久来源身份、独立证书+产物关联的，再独立研究 G2；这里不声称解决。

## 5. 与 Racket signature/unit 的对照（纯设计草图，未实现）

[Racket Guide: Units](https://docs.racket-lang.org/guide/units.html) 强调由签名描述输入输出名称，组件可在调用前部分链接，支持复合单元。这里主要借鉴“依赖接口，而不是直接依赖实现名称”，而不是移植宿主动态链接、初始化、递归引用、契约和运行期生成机制。

可能的示意（**不是当前可运行语法**）：

```text
(define-signature CellSig (... Cell : Type0, make : ..., read : ..., law : ...))
(define-unit (provider ...) (export CellSig) ... checked fields + law ...)
(define-unit (client C) (import [C CellSig]) (export ReaderSig) ...)
(link (client provider))
```

若限定在现行表达能力内，signature 仅派生 Σ/record 及访问器；unit 仅是 checked dictionary 或 Π/λ；link 是应用。现有普通函数足以表达纯、定向的端点组合，图状/部分链接可通过显式剩余参数或函数组合表达，但不代表任意 Racket unit 初始化环可被数学核心支持。真正的新名字生成和选择性密封属于独立契约身份机制，不能由签名宏任意赋予。当前顶层一般宿主宏分流有限，不可假设任意 define-signature 宏能自动生成多个数学声明；schema 导出范围是确定设计收益的最小候选。保留 G1，不靠宿主宏泄露表示或绕过核检。

**建议**：先以普通 record、显式 Σ、受检实现及 Π/λ 作为组件编程的正式使用模式；暂不增加新公开语法或 Kernel 规则。可另写教程式范例，研究消除跨模块 schema 重复（定义一次，派生 type/constructor/accessor/pattern）以及受检密封时的公共计算范围。不要混入 let、动态实例身份或 Storage。维护者需要裁决：
1. 优先普通构造及库，还是希望下一次研究精简 signature 声明（不改变数学）。
2. 哪些接口需要保留显式 opaque package、公开载体但隐藏操作、或只隐藏证明；是否需要真正模块内部透明、对外不透明的同一绑定的语义。
3. 将来抽象 identity 是静态声明实例共享为默认，还是某类独立实例化应生成不同身份？先列客户端真正需要生成式的例子。
4. 跨模块 schema 是现在要改善的使用体验，还是继续用显式 Σ/访问器/卫生宏；与 G2 签名裁剪、独立验证分开。

## 6. 复跑

均为冻结正式语言的实际用例，负例独立文件。Racket 8.16 CS 本地执行不替代 CI 9.3。由本目录：

```sh
python -B run.py --racket racket --output /tmp/prepie81-accept-NEW --jobs 1
python -B run-origin.py --racket racket --output /tmp/prepie81-origins-NEW
```

run.py 从当前真实 collection 的 reader 开始，使用新的临时单 collection mount 和源码副本，源码检查/独立 Checked Core 两模式，不使用已经编译的旧候选。对八份主要最终展开闭包再用稳定 tests/migration/replay-source.rkt 独立检查 exact scoped correspondence；冷编译有效模块和坏 provider consumer 后再新进程 recheck。run-origin.py 独立同字节同名两个 provider 及别名反例、透明外层计算，并独立 replay 两份正例的最终闭包。独立检验和实际源证据，不是 general compiler theorem。

### 实施方实际验收记录

本地 Racket CS 8.16（冻结基线，不代替正式9.3）：
- 主组 14 正 + 26 反，源码/独立核检双模式 80/80；补充组 2 正 + 1 反双模式 6/6。总 86 进程。
- 10 份主组及补充组最终 Core 闭包用独立 replay 工具重新核检 exact scoped correspondence，10/10。
- 在新临时输入树实际 raco make 生成 11 个 .zo；三个有效客户端在新进程通过且各闭包核检标记完整（12/13/11）。错误 provider 的编译成功但消费者运行时在 bad-provider.rkt 内 type mismatch 拒绝，9 个前置闭包独立标记后失败；四个编译后检查全通过，编译产物和样例哈希不变。
- 冻结核心既有 raco test tests/core-test.rkt：156/156。原基线 313 tracked 文件未改。
- 首次本地最小8.16安装只缺 raco make 所需 compiler-lib（未进入相关测试），源/独立模式及直接 replay 已通过；用已有本地Racket包环境重新完整运行上述最终套件通过，未改语言或预算门槛。

证据 SHA-256（完整进程日志和 JSON receipt 随私有复核包保留；每次本地绝对路径不同，日志哈希不要求跨机器相同）：
- 主组完整 receipt db80015e5a09cbc717033fbf2ea5dd8e4784b9212071db568735a65870589c1a
- 主组源码阶段 receipt 9db795371a63489c7659a5a884a6ce26dd41107cecf71225e46153c6b3ef086d
- 补充组 receipt 2230f60e363618e54aac980d7943ef87d5a6a0c139db286071925311c76893bd
- 既有 core test 输出 587e158b06781ad19ae135739aabe93965a1405d81e08099a2e96ddda0f2bcf8

暂无本分支正式 CI 9.3 结果，也不扩大测试为一般语义保证。交叉复审、维护者裁决之前保持草稿。
