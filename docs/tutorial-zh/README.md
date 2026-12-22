# Pre-Pie 入门：写程序，也写关于程序的证明

面向熟悉 Racket / Typed Racket、但尚未学习依赖类型论的读者。本文对应研究阶段的 [#41](https://github.com/NoahStoryM/pre-pie/pull/41) 与 [#44](https://github.com/NoahStoryM/pre-pie/pull/44)（后者 HEAD `92d43a03`，合并基线 [397a83b9](https://github.com/NoahStoryM/pre-pie/commit/397a83b9d241b3708985aefd8dea93778f088b66)），不是新版本发布公告。

## 第 0 课：运行

这里有两个独立入口。原有 `.pp` 读入器会输出声明的类型和正规形；实验性 `#lang pre-pie` 使用 Racket 模块及宏，模块实例化成功就是验收，正常情况下不输出任何文字。后续各课使用第二种入口。

在仓库根目录，准备完整的 Racket CS 9.3，执行：

```sh
racket --version
racket main.rkt examples/four.pp
export PLTCOLLECTS="$PWD/research/experiments/pre-pie-surface:"
racket docs/tutorial-zh/examples/01-functions.rkt
bash docs/tutorial-zh/run.sh
```

运行旧 `.pp` 入口时可见类似 `Integer : U = Word` 的输出，包含声明名、类型和正规形；同一个定义在 #lang 文件中不会自动打印，成功退出表示此模块已检查。要观察正规形可回到旧入口和对应的旧语法。

末尾冒号保留 Racket 默认 collection 路径。无需安装新包，无需 PreRacket；这是实验 collection，不是正式安装好的语言包。实际运行 `racket 文件.rkt`，而不是仅用 `raco make`：证明检查发生在模块实例化时。runner 逐个实例化所有正例和原 ctp 示例，并验证反例非零退出及相应诊断。

阅读顺序：

1. [类型是值：U、Π 和类型计算](#第-1-课类型是值)
2. [依赖对 Σ 与解构](#第-2-课依赖对)
3. [相等证明 Id、refl 和 J](#第-3-课相等)
4. [依赖记录](#第-4-课记录)
5. [模块及宏](#第-5-课模块及宏)
6. [ctp：从普通函数到范畴](#第-6-课ctp)
7. [诊断与边界](#第-7-课诊断与边界)
8. [本阶段总结](phase-summary.md)

## 第 1 课：类型是值

读 [01-functions.rkt](examples/01-functions.rkt)。先想 Typed Racket：

`(All (A) (-> A A))` 表达泛型恒等函数的类型。Pre-Pie 则把小类型本身作为参数：

```racket
(: id (Π ([A : U] [x : A]) A))
(define (id A x) x)
(: word-id (→ Word Word))
(define word-id (id Word))
```

`U` 是小类型的宇宙，`Word : U` 是一个抽象的小类型，不表示具体机器整数，也没有可直接使用的整数常量。写 `(Π ([A : U] [x : A]) A)` 时，先引入 A，再引入类型为 A 的 x。它不是把 A 的名字代入一个语法模板；A 是数学项。判断 `Γ ⊢ t : A` 可以读成「在上下文 Γ 下，t 具有类型 A」。应用 `(id Word)` 把返回的函数类型中的 A 替换成 Word。

普通箭头是 Π 的非依赖特例。 `(-> A B C)` 即 A → (B → C)；`(f a b)` 即 `((f a) b)`，多个形参也会顺次展开成一元 λ。支持 ASCII `Pi`、`lambda`、`->`、`Sigma` 与 Unicode `Π`、`λ`、`→`、`Σ`。这些不增加内核规则。

类型构造函数是普通函数：

```racket
(: PairOf (→ U U))
(define (PairOf A) (Pair A A))
(: Twice (→ (→ U U) U U))
(define (Twice F A) (F (F A)))
(: Four U)
(define Four (Twice PairOf Word))
(: four (→ Word Four))
(define (four x) (pack (pack x x) (pack x x)))
```

这里 Four 正规化成两个 Word 对的二元积。改变 Four 的定义后，类型检查器也会重新检查 four。与 Racket 宏不同，PairOf 和 Twice 在数学语言内有类型、可以作为参数，而且受同一套正规化规则约束。

**小类型 vs 大类型。** 直接用 `Word : U` 和 `(-> Word Word) : U`；但 `U` 本身不是 U 的 inhabitant，而是一个被元语言判断为 large 的类型（`U type^large`），没有给 U 自身综合类型的规则。small/large 分类本身不是对象语言里的项。 `(-> U U)`、`(Π ([A : U]) A)` 都是合法的大类型，可用于标注函数或作为另一个显式箭头的输入/输出，但不能当小类型传给接受 U 的函数。没有 U : U。参见 [核心规范](../../spec/core.md)。

**空列表不是零元函数。** 当前实验把 `(Π () A)`、`(lambda () e)`、`(f)`、`(define (f) e)` 分别展开成 A、e、f、`(define f e)`。没有额外 Unit 参数，不提供 thunk 行为，不改变内部项的类型推导能力。宏优先参与原生分派；`(m)` 仍可调用一个零参数语法规则。空 Sigma 和空 record 被拒绝。

小练习：在 01-functions.rkt 中把 word-id 的正文换为 `(lambda (x) (id Word x))`，应仍通过；若把它替换为 `(id Word Word)`，Word 是类型而不是 Word 的 inhabitant，检查应拒绝。

## 第 2 课：依赖对

读 [02-sigma.rkt](examples/02-sigma.rkt)。普通 `(Pair A B)` 两个字段类型独立；依赖对 `(Sigma ([x : A]) B)` 的第二字段类型 B 允许引用第一个字段 x。

我们可以打包「未知的小类型 A 和一个 A 类型的值」：

```racket
(: bundle (-> Word (Sigma ([A : U]) A)))
(define (bundle x) (pack Word x))
(: choose (Pi ([p : (Sigma ([A : U]) A)]) (car p)))
(define (choose p) (cdr p))
```

注意返回类型是 `(car p)`，不是 `U`。在 `(choose (bundle x))` 中，它计算为 Word。这个 Σ 自身是 large，不能写 `(: Typed U)` 然后把该 Σ 定义为 Typed 的值。可以直接将它作为类型写在签名中。

`pack`（别名 `cons`）需要预期的 Σ 类型，因为光看两个字段不一定能唯一确定依赖族。`car/cdr` 是由依赖消去 split 导出的表层形式，不是新的内核原语。

```racket
(: explicit (Pi ([p : (Sigma ([A : U]) A)]) (car p)))
(define (explicit p) (split p (q (car q)) ((A x) x)))
```

`(q (car q))` 是 motive（消去目标类型），q 仅在目标中绑定，描述每个被拆解的包 q 的返回类型。分支中的 A、x 分别绑定字段，x 的类型为 A；目标把 q 替换为 `(pack A x)` 后，car 的计算得到 A，因此分支通过。对实际 pack，split 计算为将字段代入分支结果；对未知的 p，split 可以停留在中性项。没有自动 Σ η，即重新 pack 投影不必与 p 定义相等。详见 [Σ 规范](../../spec/sigma.md)。

小练习：在 recover 的类型 `(-> Word Word)` 不变时，把正文从 `(choose (bundle x))` 改为 `(cdr (bundle x))`，应通过。如果变成 `(car (bundle x))`，结果是类型 Word（它的类型是 U），而不是 Word 的值，应拒绝。

## 第 3 课：相等

读 [03-equality.rkt](examples/03-equality.rkt)。有两个不同层面的等号：

* **定义相等（conversion）**：类型检查器根据 α、λ β、透明定义 δ、split β、J β 比较项。如 `(word-id x)` 与 x 可通过展开及计算变成同一个正规形。这里没有一般的 η，也不会做任意数学推理。
* **命题相等**：`(Id A a b)` 是类型，类型的 inhabitant 是 A 中 a 和 b 相等的证据。不必靠计算直接变成同一个项；也没有从证据反过来强制端点定义相等的规则。

#44 的公开 refl 是普通透明函数：

```racket
(: word-refl (Pi ([x : Word]) (Id Word x x)))
(define word-refl (refl Word))
```

其类型为 `(Pi ([A : U] [x : A]) (Id A x x))`。可以部分应用、作为参数、别名或重导出，允许同名局部变量遮蔽；不能使用私有 `#%refl`。若预期端点可定义相等，`(refl A a)` 可检查为 `(Id A a b)`，不是说它任意证明 b。

例如，通常的「相等可以被对称」不能用 refl 直接完成，因为在上下文里 a、b 只是两个独立变量。用 J 消去相等证据：

```racket
(: sym (Pi ([A : U] [a : A] [b : A]) (-> (Id A a b) (Id A b a))))
(define (sym A a b p) (J p (y q (Id A y a)) (refl A a)))
```

把 p : Id A a b 固定，motive 中 y : A，q : Id A a y。要证明 `Id A y a`，J 只要求给出 y = a、q = refl 的基础情形，即 `(refl A a)`。J 的结果将 y,q 实例化为 b,p，得到 `Id A b a`。

同一原则导出：

* trans：用 J 在第二个路径 q 上消去，基础情形返回第一个路径 p。
* cong：相等经过普通函数 f，motive 是 `(Id B (f a) (f y))`。
* transport：将 `k : P a` 沿 `p : Id A a b` 运到 `P b`，motive 就是 `(P y)`。

上述均为普通库函数，不是内核关键字。对于真正的 refl 证明，J 的正规化直接返回基础分支；对于仅有相等类型的抽象证明，不能自动计算。因此 [06-opaque-J.rkt](examples/negative/06-opaque-J.rkt) 故意失败。这也解释为何不能将同一端点的证明自动视为 refl。没有一般 proof irrelevance、UIP/K 或函数外延性。

**暂留的大小边界：** 大类型的 Id 如 `(Id U Word Word)` 可以形成，也可以作为函数参数并被 J 消去（见 `universe-transport`），但是公开 refl 的 A : U 无法取 U。`(refl U Word)` 不合法。旧 `.pp` 的 check-only `refl` 仍可引入这种大载体的 Id；不要把旧语法与 #lang 混用。将来怎样公开大载体引入仍需独立决策。详见 [Id 规范](../../spec/identity.md) 与 [#lang pilot 文档](../../research/experiments/pre-pie-surface/README.md)。

小练习：打开 negative/02-false-refl.rkt，将签名中的 `(Id Word x y)` 改成 `(Id Word x x)`，证明应通过。反例中的两个独立参数都具有 Word 类型，但仅凭类型相同不能推出其值相同。

## 第 4 课：记录

读 [04-records.rkt](examples/04-records.rkt)。如果把二元依赖对改成容易读的名字：

```racket
(record Typed ([carrier : U] [value : carrier]))
(: bundle (-> Word (Record Typed)))
(define (bundle x) (make-record/named Typed [value x] [carrier Word]))
(: choose (Pi ([p : (Record Typed)]) (get Typed p carrier)))
(define (choose p)
  (split-record Typed p ([carrier A] [value x])
    (q (get Typed q carrier))
    x))
```

字段顺序仍定义依赖 telescope；具名构造允许按名字重新排序输入。 `get` 投影字段，`split-record` 以具名绑定拆解双字段记录。它们展开成 Σ/pack/split，不是新的记录核心。字段数非空，可使用多字段固定 telescope；当前只有双字段的具名 split。没有 row polymorphism、可变字段、自动生成模块签名或独立 nominal 记录身份等承诺。

注意构造名称 `make-record` 为位置参数形式，`make-record/named` 为具名形式。最后的 computation 证明将 choose 应用于 bundle 的结果为 x，因此用 refl 即可。也可直接观察原 [records.rkt](../../research/experiments/pre-pie-surface/examples/records.rkt)。

## 第 5 课：模块及宏

读 [05-provider.rkt](examples/05-provider.rkt)、[05-facade.rkt](examples/05-facade.rkt)、[05-client.rkt](examples/05-client.rkt)。运行 client 时，依赖也被检查。

provider 定义了未导出的私有类型 Anchor，导出的透明 Exposed、封闭的 Hidden。 Exposed 的正文虽引用私有 Anchor，消费者仍可按已检查的透明定义进行转换。消费者不能直接用未导出的 Anchor 名称。 Hidden 只公开已检查的类型和身份，不公开正文；不可以因为其原始正文是 Word → Word 就把它直接当该类型用。不同 opaque 定义即使有相同正文也不是同一个定义身份；这不是证明它们命题不相等。

facade 通过 Racket 的 `rename-out` 重导出 Hidden 为 Public。客户端的 `(-> Hidden Public)` 由恒等函数实现，因为它们是同一原始绑定，而不是恰好拼写相同。另一个模块可用 `rename-in` 导入；严格区分 host 的 `require/provide` 与数学导入的 `imports`。原生模块解析名称，`imports` 授权对应绑定进入数学项；需要列出所用数学来源。对已授权来源的原生等价别名也可引用。

宏作为 Racket 的句法设施而非数学计算：

```racket
(define-syntax-rule (retain result otherwise)
  ((ann (lambda (x) result) (-> Word Word)) otherwise))
```

客户端中 `(retain x y)` 的 x 应当来自调用者，宏新引入的 x 不捕获它。因此 `(retain x y)` 计算为调用者 x。宏展开结果仍必须通过类型检查，不能凭宏成功制造证明；`ann` 给 lambda 一个可综合的显式类型。当前 pilot 暴露的是有限 Racket 表层接口（包括 define-syntax-rule），不是已经实现通用宏 DSL、签名、生成式 functor 或单独编译证明缓存。任意 Racket require/宏代码的宿主权限也不是安全沙箱。

## 第 6 课：ctp

ctp 是用 Pre-Pie 表达范畴结构的研究示例，不是安装好的通用范畴论库。打开原 [endomorphisms.rkt](../../research/experiments/pre-pie-surface/examples/ctp/endomorphisms.rkt)，沿以下顺序读，同时运行 [client.rkt](../../research/experiments/pre-pie-surface/examples/ctp/client.rkt)。

1. E = Pair Word Word；EArr = E → E。把 E 看作唯一对象，态射为它的自映射。`composeE g f x = g (f x)`，先 f 再 g。flipE(x,y)=(y,x)，dupE(x,y)=(x,x)。两者复合次序不同：flipE ∘ dupE 得 (x,x)，dupE ∘ flipE 得 (y,y)。 `opposite-compose` 反转顺序，`opposite-nontrivial` 验证后一结果。
2. PointEq f g = Π(p:E). Id E (f p) (g p)，是逐点相等，不是定义相等或函数 Id。用逐点 Id 是为了不凭空加入函数外延公理。
3. EndCategory 记录了 identity、compose 和左单位、右单位、结合律：每条律的类型引用前面字段，字段值就是证明函数。 `end`、`end-op` 给出两套实例。`product-compose` 对两支映射分别复合，`product-assoc` 给两个逐点结合律证明。
4. `homE pre post f = post ∘ f ∘ pre`；前复合体现源端反变，后复合体现目标端协变。在这个单对象案例中两边类型恰好都为 EArr，不能靠类型区分次序。 `hom-calculation` 使用不交换的 flip/dup 检验结果为 (y,y)，测试套件另将次序故意反转并要求拒绝。
5. flipE 的平方是恒等。对未知 p，`flip-involution` 先 split 成 (x,y)，再用 refl；不能依赖 Pair η。`congE` 和 `symE` 由 J 得来。共轭作用 G(f)=flipE ∘ f ∘ flipE，`conjugate-id` 验证单位律；`naturality` 用 congE 将 flip-involution 推到复合路径，证明 G(f)∘flipE = flipE∘f（逐点）；`conjugate-comp` 再利用该证明验证复合律。
6. FlipTransformation 记录 component 和与它关联的 commuting square。其实它是从 F=identity 到 G=conjugation 的逐点自然性实例。`alpha f` 取 G(f)∘component，即自然性方块的一个对角；`alpha-at-identity`、`alpha-on-dup` 给可检查的实例。client 把 alpha 重命名为 diagonal，导入 E、EArr、diagonal、dupE，再用 refl 证明对角在 dupE 上的具体计算。
7. EndSetoid 把 PointEq 的 reflexive/symmetric/transitive 打包成记录；composition-congruence 以及 conjugate-congruence 沿逐点等价保持等价。这是 checked evidence，而非新的全局 conversion 规则。

这些都在一个具体单对象模型内验证，展示如何通过 Π、Σ、Id、J 构造依赖结构；不表示已有一般的大类型范畴宇宙、商类型、所有函子/自然变换的通用库、自动自然性重写器或 PreRacket 的可执行 ABI。

## 第 7 课：诊断与边界

检查器区分 synthesis（由项推类型）和 checking（给定预期类型检查项）。原始 lambda 和 pack 不直接综合类型；例如作为函数头的 lambda 可用 `ann` 供给类型。正规形比较失败通常表现为 type mismatch；预算耗尽是未判定，不能当数学不相等。错误保留源位置，但当前可能显示内部规范名。

故意失败的文件均独立，不要串入正例模块：

| 文件 | 应当拒绝的原因 |
|---|---|
| [01](examples/negative/01-universe.rkt) | U : U 不成立 |
| [02](examples/negative/02-false-refl.rkt) | x、y 不定义相等，不能用 refl 顺利检查 |
| [03](examples/negative/03-private-marker.rkt) | 私有引入标记不公开 |
| [04](examples/negative/04-large-refl.rkt) | 普通 refl 的第一个参数必须是小类型 |
| [05](examples/negative/05-opaque.rkt) | 不能穿透封闭正文 |
| [06](examples/negative/06-opaque-J.rkt) | J 不能对封闭相等证据直接 β |
| [07](examples/negative/07-no-eta.rkt) | 无 Σ η |
| [08](examples/negative/08-no-thunk.rkt) | 空 lambda 只是 Word，不能把类型 Word 当 Word 的值 |

目前没有一般递归、自然数归纳类型、算术、隐式证明搜索、Refine、线性资源管理、编译后端或 trap 操作。Word 是静态抽象类型。原 `.pp` 不支持 Racket 宏及模块、也不应使用 `#lang` 的公开 refl 多参数语法。继续深入可读 [阶段总结](phase-summary.md) 及规范，不必先阅读 Racket 实现。
