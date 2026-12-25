# 立即应用是否是透明局部绑定：独立数学/表层研究（Sol）

**只供维护者裁决；不要合并或发版。** 正式基线 master 50afdf2102c4c07f3cc747b56932c8f5b83a59e1；实验使用独立 #83 HEAD 49939d84256748879f6dba1cb0ad8e392aaddb14，tree f0a5fefd9a91bd6ffd7d7e65080e25cdc777444e（本地 #83 研究提交树一致），不假定 #83 已正式合并。仅本研究目录，生产 surface、Kernel、normalizer、独立核检器及 CI 均不变。patch.py 仅在明确隔离的新 checkout 应用一次；禁止在正式开发树直接运行。研究源语义，不将最终 Core 判断当作擦除前的全称断言证据。

## 1. 两种判断，明确区别

抽象 λ：若 Γ,x:A ⊢ e:B，则 Γ ⊢ λx.e : Π(x:A).B。普通 App 需先取得函数判断，然后对已检查实参应用；β归约是该合法 term 的计算规则，而非事先跳过全称检查。

透明局部定义：Γ ⊢ a:A，Γ,x:=a:A ⊢ e:B，则得到 Γ ⊢ e[a/x]:B[a/x]。已有 #83 不增核心，使用卫生局部定义环境再替换；为保留 unused RHS 检查，生成旧 Core 中 fresh dummy App（证据层 Ann），最后 β 可归约。本研究把直接字面 λ 的 application-directed specialization 编译到同一机制，**不是**普通 Π 应用优化。

以 w:Word 举例（见 good.rkt 和 baseline/）：
```racket
(let ([T : Type0 Word]) : T w)
((λ ([T : Type0]) : T w) Word)
((ann (λ (T) w) (Π ([T : Type0]) T)) Word)
((λ (T) w) Word)
```
#83 原路径仅第一式通过（抽象 λ/ann 拒绝 w:T，裸 λ operator 无类型可综合）。本实验四式全部通过，源检查+独立核检；确切 scoped Core 均为 Lam(App(Lam(Var 1),Word))，β 正规化 Lam(Var 0)。Core 类型正确只证明实例化后的结果，不证明独立原 λ inhabits Π。

## 2. 更强反例：原 Π 甚至不是良构类型

```racket
(define (good [w : Word]) : (= Word w w)
  ((ann (λ (T) (refl Word w)) (Π ([T : Type0]) (= T w w))) Word))
```
本实验通过两档；独立地声明该 Π 并给出 λ（extra/formation-stand-reject.rkt）在抽象 T 下由于 w:Word 不能当 T，**类型形成失败**，两档实际拒绝。这个反例比“函数不能满足某个良构 Π”更强。如果普通 ann 仍表示全称类型断言，就不能接受第一个表达式。即使要求输出 Core 独立核检也不能恢复已经不成立/不良构的源断言。

维护者必须决定直接调用时注解的语义：
- A. 严格普通 ann/λ：现有 #83 + 显式 let（或未来明确名为 specialize 的表层构造）。所有已检查函数可抽取、抽象、代换，不改变源断言。这是 Sol 首选。
- B. 仅直接字面 λ 允许实例化参数，注解标明此位置特殊的局部期望类型，而独立 λ 仍为抽象项。普通 ann 继续严格：上面的 ann-direct 拒绝，式一与 typed-direct 可等价展开但不声称三种语法同义。也可以明确裸字面 λ direct 只综合实参类型，不从后续使用猜测。
- C. 更强、包含直接 ann 的位置敏感特化（本实验）。在 operator 位，字面 ann λ Pi 解析成局部域/结果注解，不再声称原 Π 或居民在抽象参数下已核检；独立、作为值、经显式抽取或非字面类型宏时仍执行传统 ann。这是有可复现反例的**候选新语义**，不是当前 ann 无害改写。若只要求全 Π 良构而不要求居民全称检查，是附加候选；强反例应拒绝，但首例仍显示 ann 居民断言不成立。保持此区别或另给专用语法，避免把 ann 叫“全称证明已经通过”。

## 3. 多参、部分应用与语义正交性

实验直接 operator literal 解析、顺序依赖 telescope。第 i 个域可见已给前 i-1 个实参的局部定义；第 i 个**实参表达式仍在原调用者词法环境**解析，不能因源码嵌套 let* 捕获。正例依赖域、ann 的 Π 参数名与 λ 参数名不同、连续 typed λ 部分应用、caller 同名遮蔽与 overapplication 都实际通过。caller-domain-reject 使用调用者的 refl x 试图作新 x 的 refl，正确拒绝。typed domain 对裸 pack 等提供期待类型；但裸 λ 无期待类型的 pack 实参不能综合（负例）。裸 λ 的部分应用若剩余未标注参数，本实验拒绝，不能据此断言所有双向推断不可行。部分应用的未给参数仍是抽象参数，不能因为后来可能传入某值而豁免。

**调用分组最小反例**（w:Word）：
```racket
((λ ([T : Type0] [U : Type0]) : U w) Word Word) ; 本实验接受
(((λ ([T : Type0] [U : Type0]) : U w) Word) Word) ; 本实验拒绝
```
第一式两个透明局部定义，U=Word；第二式内部部分应用需要生成一个独立抽象 U 的函数，w 不能为任意 U。这违反把两种源语法无条件视为自动柯里化同义的期待；对于已经合法的 Core 无此冲突。可明确选择在检查之前展平同一个调用链，或保留分组边界；即便展平，抽取部分函数到 let/define 再调用仍可能不等价。不能偷称一般 β/η、增加/去除 ann 或代码抽取保检查性。跨调用分组自动收集后续实参也可能影响宏展开及类型签名的接口契约，需单独定义。

## 4. 实验边界

patch.py 为 #83 隔离运行的单个 surface 函数 & fallback 差分，识别真实数学 λ/ann/Pi 绑定（不按拼写）；对 operator 的原生宏先按现有 outer-expand 机制展开一次，传递同一展开结果给 fallback；实参表达式一次，正例打印各一次。直接 typed λ、字面 ann with literal Π、裸 λ 全给参数；剩余有类型标注的 λ 仍走抽象检查、overapplication 剩余走普通 App、空 λ/空调用保持 #83 折叠。ann 的类型若是宏 (F) 而不是字面 Π，本原型走严格普通 ann，负例。这是语法识别边界，维护者须裁决若希望展开后 Pi 形状也特化如何保证宏展开一次，并处理 type alias 透明等价性；不能声称任意一般 ann 已统一。尚无通用 motive/大类型 formation/自动域推断/任意部分 bare λ 推断，更没有新宇宙/递归。#83 的大Σ居民能力保持，let 大类型 formation 原有限制不改变。源检查仍保留每个 supplied argument（unused 错 RHS 实拒）；opaque 不是可绕过的隐藏表示转换。未做完整生产回归或正式 CI；此分支不推荐当正式实现。

## 5. 冷复跑

从正式研究 PR 取得本目录，另建 #83 的独立 git archive（不要修改 master、#83 原分支或生产文件）：
```sh
d=$(mktemp -d)
git archive 49939d84256748879f6dba1cb0ad8e392aaddb14 | tar -x -C "$d"
cp -a research/immediate-sol "$d/research/"
python -B "$d/research/immediate-sol/run.py" --racket racket
rm -rf "$d"
```
run.py 再复制到自己的 temporary collection、验证原 #83 surface dcb1551b…、先复跑旧 baseline，再应用研究 patch SHA2a8c0d94…、逐例执行 Racket 源和独立 Checked Core 核检；不改传入目录。compare.rkt 对实际打印的最终 scoped source 重检，并核四个 Core exact。Racket CS8.16 实际研究结果 8 baseline 进程（4文件×2） + 22 candidate 进程（11文件×2；good.rkt 含13个正例定义、operator/argument macro各一次），额外强形成反例双档 2 GO/2 REJECT。22 已含该额外4，不额外加计。仅这些实验，不代替完整官方9.3 CI。

结论：保留严格 ann 和显式局部定义最统一；直接 λ 特化可作为独立语法设计研究但必须解释抽取/分组行为；完整 ann 特化需要明确改变断言语义。请维护者先裁决，再决定是否做正式迁移。
