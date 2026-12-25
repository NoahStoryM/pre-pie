# Pre-Pie 入门：用 Base 写数学程序

面向熟悉 Racket / Typed Racket 的程序员。学习重点是**普通定义、类型依赖、证明和派生语法**，而不是实现细节。本教程使用已合入 master 的阶段一正式 collection，保留 [#61 的隔离 Base 原型](https://github.com/NoahStoryM/pre-pie/pull/61) 的数学语义与 [研究汇流基线](https://github.com/NoahStoryM/pre-pie/tree/0b2051ecc0fd0459f1b114385de3bb2db1c1031e/docs/tutorial-zh-base-candidate) 的已验收内容，并新增普通数学库。它承接 [#45 的冻结中文教程（旧版，完整历史）](https://github.com/NoahStoryM/pre-pie/tree/0ee1e3ae10d9acd60398ae2879a82ba3aee09486/docs/tutorial-zh)。**本文档描述当前 checkout，局部版本迁移基于已合并局部绑定 #87 的 master [a45c1b61](https://github.com/NoahStoryM/pre-pie/tree/a45c1b61af1f9dcbc70c9254fb143174a75c5829)；[Base #70](https://github.com/NoahStoryM/pre-pie/pull/70) 后的 [显式积接口 #73](https://github.com/NoahStoryM/pre-pie/pull/73)、[match #76](https://github.com/NoahStoryM/pre-pie/pull/76) 和 [原生模块 #77](https://github.com/NoahStoryM/pre-pie/pull/77) 及 [Type0 #79](https://github.com/NoahStoryM/pre-pie/pull/79) 已合入，局部绑定来自 [#80](https://github.com/NoahStoryM/pre-pie/issues/80) 的独立迁移。局部 set! 来自 [#86](https://github.com/NoahStoryM/pre-pie/pull/86) 的研究并按最新裁决迁移；当前整合候选同时包含 [#89](https://github.com/NoahStoryM/pre-pie/pull/89) 的跨模块结构 schema 与 [#90](https://github.com/NoahStoryM/pre-pie/pull/90) 的局部版本；不表示这些迁移草稿已合入或发版。** [#70 历史基线 3916adc1](https://github.com/NoahStoryM/pre-pie/tree/3916adc1c7f027d84437109aa04dd3696c3d814a) 保留。

## 0. 运行和阅读方式

在仓库根目录准备 Racket CS 9.3（full distribution）。如果希望在自己账户中安装这个 collection，可链接当前 checkout：

```sh
racket --version
raco pkg install --link --name pre-pie "$PWD"
racket docs/tutorial-zh/examples/01-functions.rkt
```

仅想试运行而不修改账户的包配置，则在 Bash 中临时链接 collection；两种方式选一种即可：

```sh
collects=$(mktemp -d)
ln -s "$PWD" "$collects/pre-pie"
export PLTCOLLECTS="$collects:"
racket docs/tutorial-zh/examples/01-functions.rkt
unset PLTCOLLECTS
rm "$collects/pre-pie"
rmdir "$collects"
```

`PLTCOLLECTS` 末尾冒号保留默认 collection；不要混入另一个实验 `#lang pre-pie` collection 路径。不需安装 PreRacket。模块实例化成功即通过检查，通常不输出文字；仅 `raco make` 不能替代实际实例化。

教程 runner 会自行使用临时 collection（无需安装，也不修改默认配置）：

```sh
python3 docs/tutorial-zh/run.py
python3 docs/tutorial-zh/run.py --recheck
```

第二条通过同一正式 collection 的真实 Base 和 Checked Core 独立重检；默认运行也必须通过原始源检查。独立重检是明确的第二关，不是替代源检查。可用 `PREPIE_VERIFY_SOURCE=1 racket ...` 对单个程序启用。旧 `.pp` 入口仍可用 `racket main.rkt examples/four.pp` 观察类型与正规形，但它没有本教程的 Base 表层语法，两者不应混用。

若已熟悉 Racket，建议顺序阅读 `01-functions`、`07-typed-lambda` 与 `08-local-bindings`，再读
`02-products`、`03-records`、`04-equality`、`05-provider`/`05-facade`/`05-client`、
`06-math-library`，最后看 `ctp/endomorphisms` 与 `ctp/client`。
文件名中的 `07` 不表示必须等到数学库之后才学习带类型 λ。

## 1. 函数，以及作为小类型的类型参数

完整文件：[01-functions.rkt](examples/01-functions.rkt)。

在 Typed Racket，我们常用 `All` 描述多态。Pre-Pie 的小类型可以直接作为数学参数：

```racket
#lang pre-pie
(: id (Π ([A : Type0] [x : A]) A))
(define (id A x) x)

(define (id-inline [A : Type0] [x : A]) : A x)

(: word-id (-> Word Word))
(define word-id (id Word))
```

`Type0` 是表层现行的小类型宇宙名称，核心仍拼写 U；不保留公开 U 或 Type 别名，也没有 Type1 或宇宙层级规则。程序员可以自行定义普通名称 U。`A : Type0` 表示 A 是一个小类型，后一个参数 x 的类型依赖 A。`(id Word)` 部分应用后是 Word → Word 的函数。这里 `Word` 是抽象的小类型，而不是整数常量。没有现成的 Word 数值、算术或机器地址操作可用。

显式类型写法共享同一个带类型的定义：独立签名、内联具名函数、带类型的匿名 λ，以及表达式标注 ann。下面是 [完整实际示例](examples/07-typed-lambda.rkt) 的片段：

```racket
(define (id1 [A : Type0] [x : A]) : A x)
(define id2 (λ ([A : Type0] [x : A]) : A x))
(define id3 (ann (λ (A x) x) (Π ([A : Type0] [x : A]) A)))
(: id4 (Π ([A : Type0] [x : A]) A))
(define id4 (lambda (A x) x))
(define id5 : (Π ([A : Type0] [x : A]) A) (λ (A x) x))
(define ((id6 [A : Type0]) [x : A]) : A x)
```

带类型的匿名 λ（λ 或 lambda）派生为 `(ann (λ (A x) x) (Π ([A : Type0] [x : A]) A))`，因此也可直接作为表达式，例如 `((λ ([x : Word]) : Word x) w)`（w : Word）。顶层 `(define v : T e)`、直接显式 `(define v (ann e T))` 与 `(: v T)` 后接 `(define v e)` 检查同一个 e 和 T；若独立签名后的 RHS 本身是 ann 或带类型 λ，则内外两个标注都检查，不丢掉错误断言；不要重复书写独立签名与内联变量或具名函数签名。仍不支持无标注的普通顶层综合或从任意宏产生的 RHS 自动建立定义（见反例 16）。嵌套显式具名函数头从内到外保留每组绑定：
`(define ((id [A : Type0]) [x : A]) : A x)` 表示先抽象 A，再抽象 x。分组不是固定运行期元数；组内与跨组均允许普通名称重名，按从左到右的一元抽象顺序遮蔽，后面的域可引用最近的先前绑定。`_` 是每次独立占一个位置且不可引用的匿名绑定，可重复；空组同样折叠。当前仅新增显式带类型的嵌套函数头（语法递归，不是递归函数定义），不支持普通未标注嵌套头。

`(-> A B C)` 是非依赖函数类型，等于 A → (B → C)；`(f a b)` 依次应用。类型构造也可用普通函数表示，例如（完整文件内的片段）：

```racket
(define (Diagonal [A : Type0]) : Type0 (Pair A A))
(define (Twice [F : (-> Type0 Type0)] [A : Type0]) : Type0 (F (F A)))
(: Four Type0)
(define Four (Twice Diagonal Word))
```

**边界。** `Word : Type0`，但 `Type0` 本身是大类型，不是 Type0 的元素。大类型可以作为明确的签名，如 `(-> Type0 Type0)`；不能把它塞进接受小类型 Type0 的参数。支持 Π/Pi、Σ/Sigma、λ/lambda、→/-> 等拼写。零元柯里化是空折叠：`(Π () R)`、`(Σ () R)` 等价展开为 R；`(lambda () e)` 与普通的 `(f)` 展开为 e 和 f，不凭空创建 Unit 参数、thunk 或证明。

### 1.1 给表达式起名字：透明局部定义

完整文件：[08-local-bindings.rkt](examples/08-local-bindings.rkt)。

```racket
(define (f [w : Word]) : Word
  (let* ([T Word] [x : T w]) x))

(define (g [w : Word]) : Word
  (define T Word)
  (define q : T w)
  (define (id [x : T]) : T x)
  (id q))
```

- `let` 的绑定组并行，每个 RHS（及自身类型标注）均见外层旧环境，同组具名重名也允许，正文取最后一个绑定，但每个 RHS/标注仍见旧环境。 `let*` 的后续组见先前定义，允许连续同名遮蔽。
- 内部 `define` 类似顺序透明定义，而不是 Racket 的递归定义块；同块具名普通定义不能重复，允许遮蔽外层，RHS 仍可见原先外层的同名绑定。可混排局部函数头、相邻 `(: name T)` 签名及旧 `match-define`，最后必须有一个数学表达式。
- RHS 能综合类型时可省标注（包括未使用/匿名）；裸 λ、pack 本身不能综合，须明确 RHS 期待类型。每个 RHS 都检查，不能靠未使用或 `_` 隐藏错误。 `_` 每次匿名且不可引用，不允许独立 `(: _ T)`。
- 透明局部定义与抽象 λ 的区别可观察：`(let ([T : Type0 Word]) : T w)` 合法，因为 T 定义相等于 Word；`((λ ([T : Type0]) : T w) Word)` 不合法，因为普通 λ 必须先对抽象 T 检查正文。立即应用仍是普通函数检查，没有自动特化。
- 大 Σ 的居民可以用局部定义命名；目前让 let 自身在**类型形成位置**返回大类型（而不是小类型值或大类型居民）仍有限制。不能把它当 Type0 的居民，也不增加宇宙。

例如 `(λ (x x) x)` 与 `(λ (x) (λ (x) x))` 的 scoped Core 相同；最内层的 x 被引用。Π/Σ 的同组域类型依次处于之前参数的作用域。旧模式/record 字段的重名限制以及同块内部普通 define 的重名限制不变。见反例 21–25。局部 `match-define` 本身仍是旧抽象解构，字段不自动变成具体投影；例如从一个装有 Word 的 Marked 中解出的抽象 A 与 x 仍按字段依赖检查。


### 1.2 对局部名称创建新版本：set!

完整文件：[09-local-versions.rkt](examples/09-local-versions.rkt)。

```racket
(define (steps [a : Word] [f : (-> Word Word)] [g : (-> Word Word)]) : Word
  (define x a)
  (set! x (f x))
  (set! x (g x))
  x)
```

等价于用新鲜的 x0、x1、x2 写 `let*`，不是把旧 x 存储位置改写。每个 RHS 都使用当时可见的旧版本，新版本允许改变类型；此前建立的函数闭包、依赖类型和证明仍引用旧版本。需要类型标注时写 `(set! x (ann e T))`，不支持 `(set! x : T e)`。

```racket
(define (type-change [w : Word]) : Word
  (define x Word)
  (set! x (ann w x))
  x)
```

上例旧 x 是 Word 类型，新 x 是 w；ann 的完整判断仍在旧环境中检查。set! 仅用于同一正文块先前普通 define 创建的仍可见具名绑定；参数、let/let* 绑定、模式字段、匿名、顶层和外块名称不能重绑。末尾必须有表达式。不是 Racket 的赋值、Void 或运行时 Store。见反例 26–28。


## 2. Pair、Null 和定长异构 List

完整文件：[02-products.rkt](examples/02-products.rkt)。

`(Pair A B)` 是非依赖二元积，`Pairof` 是别名。普通积的构造与两种投影都是显式类型参数的一等函数：

```racket
(define (second [p : (Pair Word Word)]) : Word (cdr Word Word p))
(define (first [x : Word]) : Word
  (car Word Null (pack x null)))

(define (duplicate [A : Type0] [a : A]) : (Pair A A)
  (cons A a A a))
```

`pack` 在期待 Σ 类型下检查两个分量；这里 car 已提供 Pair 的类型，故无需额外 ann。
在没有期待类型时，pack 不能自己推断任意依赖族。依赖小积使用更一般的星号版本：

```racket
(define (with-proof [A : Type0] [a : A]) : (Σ ([x : A]) (= A x x))
  (cons* A a (λ (x) (= A x x)) (refl A a)))
```

`car* A F p` 返回 A，`cdr* A F p` 返回 `(F (car* A F p))`。
六种函数都是普通透明函数，能部分应用、重命名或作为参数。普通版本由常值类型族派生。
大 Σ 不在 Type0 中，不能通过这些小类型函数量化所有大类型；使用 pack/split 或记录访问器。
旧二值 cons、旧一参投影与旧依赖族 cons 写法不再兼容。

这里的 List 是定长异构积，`List*` 为显式尾类型形式：

| 表达 | 展开 |
| --- | --- |
| `(List)` | `Null` |
| `(List A)` | `(Pair A Null)` |
| `(List A B)` | `(Pair A (Pair B Null))` |
| `(List* A B)` | `(Pair A B)` |
| `(List* A)` | `A` |
| `(list Word a Word b)` | `(ann (pack a (pack b null)) (List Word Word))`（相应匿名 Σ） |
| `(list* Word a Word b)` | `(ann (pack a b) (Pair Word Word))` |

`list*`/`list` 是依赖构造宏，接收交错的类型和值。例如 `A : Type0, a : A` 时 `(list* Type0 A A a)` 的类型是 `(Σ ([T : Type0]) T)`，最后一组是尾类型和尾值，不再包装一层。在后续类型中，前缀若是经原生卫生宏展开后的已有变量，则按绑定身份抽象；重复前缀按顺序遮蔽，值仍在原作用域。一般表达式不自动猜测依赖；固定 Null 尾不作为锚，也不会被抽象。`(list)` 就是一个 Null 项，`list*` 至少一组。更多可运行
的依赖构造、部分应用和遮蔽例子可见
[现行构造验收模块](../../tests/migration/constructions/positive.rkt)。

`Null` 与 `null` 通过现有 Π、Σ、Id 派生；没有增加单位类型原语。`(List Word)` 不是 Word，它还有一个 Null 尾端。并非任意长度的递归运行期 List。

```racket
(define (swap [p : (List Word Word)]) : (List Word Word)
  (match-define (list a b) p)
  (list Word b Word a))
```

模式写法仍为 `(list a b)`，不需要交错类型。此模式不可失败：长度和 Null 尾端必须符合类型。`match` 同样支持单个子句，目前只支持定长 List 或 Record 的标识符模式（可用 `_` 忽略字段），不支持一般的失败、多分支、字面量或嵌套模式匹配。

## 3. 依赖 Record：将数据与证明一起包装

完整文件：[03-records.rkt](examples/03-records.rkt)。

依赖对不是普通 Pair 的别名：`(Σ ([A : Type0]) A)` 的第二个字段必须具有第一个字段所给出的类型。第一分量是类型，第二分量是该类型的值。这个 Σ 本身是大类型，使用显式 split 或类型专用普通函数（见完整程序中的 bundle-carrier 和 choose）。多个依赖字段可以自然排成以 Null 结尾的 telescope。

下面是一份**完整可直接运行**的小记录程序（与文件中的相关定义一致）：

```racket
#lang pre-pie
(record marked
  ([A : Type0] [x : A] [proof : (= A x x)])
  #:type-name Marked)

(define (certificate [p : Marked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))

(define (example [w : Word]) : (= Word w w)
  (certificate (marked Word w (refl Word w))))
```

- `marked` 是构造器，`Marked` 是结构性类型名；`#:type-name` 必须明确写出且与构造器不同，不靠大小写猜测。实际类型是 `(Σ ([A : Type0] [x : A] [proof : (= A x x)]) Null)`。
- `marked-A`、`marked-x`、`marked-proof` 是普通透明的 checked 函数，后两个结果类型依赖前面的投影。`(marked Word)` 可部分应用；它们也能作为普通参数。
- 字段共享一个依赖环境。模式将已有证据取出，不需要 programmer 手写层层 split。空记录就是 Null，单字段记录仍有 Null 尾端。两个记录若同顺序的字段类型在对应绑定下定义相等，则其结构类型可转换；标签不赋予名义身份。
- Marked 含有 A : Type0，是大类型，不可写为 `(: Marked Type0)`。这里类型名是可独立导出的结构 schema；名义 `struct` 仍待研究。

**何时需要更多标注？** 直接注解且可见签名足够时，省略返回类型标注就像上面的 certificate。当前自动推断范围有限；例如 `(: read-carrier (Π ([p : Marked]) Type0))` 与 `(define (read-carrier q) ...)` 的参数名字不同，写 `(match q : Type0 [(marked A x proof) A])` 即可。宏展开后的变量匹配按该变量的词法绑定身份抽象返回类型；一般表达式（包括显式 ann）采用常值族。需要依赖一般表达式，可以先给它一个透明局部名字：

```racket
(define (from-expression [w : Word]) : (= Word w w)
  (let ([q : Marked (mark-word w (refl Word w))])
    : (= (marked-A q) (marked-x q) (marked-x q))
    (match q [(marked A x proof) proof])))

(define (from-local [w : Word]) : (= Word w w)
  (define q : Marked (mark-word w (refl Word w)))
  (match q : (= (marked-A q) (marked-x q) (marked-x q))
    [(marked A x proof) proof]))
```

这里 `mark-word` 是文件中已定义的部分应用。旧 fresh typed λ 命名仍可用（文件中也保留此例）。List 模式若看不见 `List ...` 形状，可给 scrutinee 写真正的数学 `ann`；但这会采用常值族，不自动依赖其内部变量。需要依赖时，优先使用已有变量与可见签名，或用上面的透明局部定义（也可用 fresh typed λ）命名。旧 `#:motive` 公开写法已取消。多个局部 match-define 的后续层可能还需普通 `: Result` 和可见 List 类型。跨 λ 组的可见类型使用已展开且保持绑定身份的类型；若无法辨认 List 形状，请显式标注。空模式沿用检查具体值的历史规则。当前不承诺通用 motive 推断；底层 split 保留显式 motive。

## 4. 相等证明：refl 不会替你猜定理

完整文件：[04-equality.rkt](examples/04-equality.rkt)。

`(= A a b)` 是旧 `(Id A a b)` 的新首选书写，表示 A 中 a 与 b 相等的**类型**，不是布尔判断。

- 定义相等：检查器通过正规化判断两个项能否变成同一个项，如 `(id Word x)` 与 x。
- 命题相等：有一个值具有 `(= A a b)` 类型，代表数学证据。这并不自动令 a、b 定义相等。

公开的 `refl` 是普通透明函数，类型 `(Π ([A : Type0] [x : A]) (= A x x))`。端点若定义相等，`(refl A x)` 可以证明它们的命题相等。两个任意 Word 值却不因此相等。

已有证明可通过 J 使用，例如相等的对称性：

```racket
(define (sym [A : Type0] [a : A] [b : A] [p : (= A a b)])
  : (= A b a)
  (J p (y q (= A y a)) (refl A a)))
```

直觉：对 p 做依赖消去，只需检查 y=a、q=refl 的情形。J 遇到真正的 refl 可以计算；对抽象、不透明证明，不能假定它就是 refl。文件中还给出 trans、transport、Null 的可缩性证明及大 Id 的消去。**Null 的可缩性是命题证明，不是新增判断等式**：未知的 Null 值不是判断上等于 null。也不自动认为重新构造一个中立 Pair/Record 与原项定义相等，没有一般的 η、等式反射或函数外延性。大载体 Id 如 `(= Type0 Word Word)` 可以形成，但 public refl 只接受小类型，`(refl Type0 Word)` 仍不可用。

## 5. 模块与抽象屏障

完整文件：[provider](examples/05-provider.rkt)、[facade](examples/05-facade.rkt)、[client](examples/05-client.rkt)。

Racket 的 `require/provide` 管理原生绑定；数学源码默认自动识别经由原生绑定引用的数学定义。provider 的类型名 `Marked`、普通生成构造器 `marked`、投影分别可用 provide 导出，互不强制。只导出类型名就能使用其结构类型，但不能直接引用未导出的构造器模式；只导出构造器，则可以调用它、按其词法身份匹配。重命名和前缀、重导出保留来源身份，不靠拼写猜类型。结构等价的本地 schema 或显式 Σ 仍可互用，并不产生名义类型。

在三个实际文件中，provider 导出 `Marked` 与 `marked`，facade 将二者分别重命名为 `PublicMarked` 和 `public-marked`，客户端可以直接写：

```racket
(define (read-imported [p : PublicMarked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(public-marked A x proof) proof]))
```

[09-schema-export.rkt](examples/09-schema-export.rkt) 则只公开类型名。schema 被引用时仍需检查完整 G1 提供者闭包；不引入逐声明裁剪 (G2)，也不制造额外数学公理。

透明 `define` 可以在正规化时展开；`define-opaque` 先完整检查正文，之后本模块和客户端都不能通过 δ 展开正文，只能依据其类型和身份使用它。provider 的例子：

```racket
(: token Marked)
(define-opaque token
  (marked (-> Word Word) (lambda (w) w)
          (refl (-> Word Word) (lambda (w) w))))
(match-define (marked token-A token-x token-proof) token)
```

顶层 match-define 先检查隐藏的整个值，再定义透明投影绑定。即使内部字段类型是 Word→Word、字段值是恒等函数，客户端仍只能使用抽象的 token-A、token-x 和已检查的 token-proof，不能擅自揭开 token。文件另有真实 Racket 卫生宏 `retain`，证明它不会捕获调用者变量。宏产生的数学项仍要通过同一可信检查。目前默认数学语法本身是原生卫生绑定（Type0、Word、λ、Π 等）。在普通 Racket 模块定义数学宏时，可用 (require (prefix-in pp: pre-pie/base)) 并在模板中写 pp:lambda、pp:Word、pp::；这与 Racket 自身的 lambda 不同。仍不支持任意顶层宏和任意宿主指令别名。当前实现不是通用模块签名、名义 Struct、生成式抽象类型或宿主代码沙箱。

## 6. 直接导入普通数学库

完整文件：[06-math-library.rkt](examples/06-math-library.rkt)。在前面自己推导相等运算的基础上，可以使用数学库中的透明普通函数，而不必重复写 J：

```racket
#lang pre-pie
(require pre-pie/math)

(define (back [a : Word] [b : Word] [p : (= Word a b)])
  : (= Word b a)
  (sym Word a b p))

(define (swap-twice [p : (Pair Word (-> Word Word))])
  : (= (Pair Word (-> Word Word))
       (pair-swap (-> Word Word) Word
                  (pair-swap Word (-> Word Word) p)) p)
  (pair-swap-involutive Word (-> Word Word) p))
```

`require` 由 Racket 引入绑定，数学位置按实际引用的数学定义关联检查。当前消费者保留整个相关提供者的检查单元；未引用的来源不加入其数学闭包，但 Racket 仍会实例化 require 的模块。可用 only-in / except-in / rename-in / prefix-in 控制命名空间。还可以细分：

- `pre-pie/math/identity`：transport、sym、trans、cong、dependent-cong。
- `pre-pie/math/unit`：unit-elim、unit-contract（同义透明别名 null-contract）。Null/null 仍由 Base 提供同一个来源；unit-elim 接受小类型值的 motive。
- `pre-pie/math/products`：pair-swap、pair-assoc-left/right、pair-unit-left/right-intro/elim，及逐点的往返律。assoc 的方向以结果括号为准。

普通库函数接受小类型参数 A : Type0，所以不能用 `(sym Type0 Word Word p)` 模拟大载体的通用相等运算；需要大载体的消去仍可直接写 J。这些是一般小类型的定理，不止有限样例，但这里没有引入函数外延性或判断 η。逐点证明两个操作互逆也并不意味着 `(Pair Word Null)` 与 Word 定义相等。若需大类型 List/Record，可继续用结构表层语法与显式消去；普通库中的小类型函数不能替代一般大类型的语法构造。

## 7. 读一个真实的数学库验收例：ctp

运行 [单对象范畴实例](examples/ctp/endomorphisms.rkt) 和 [重命名客户端](examples/ctp/client.rkt)（runner 已包含两者）。

不用先懂完整范畴论，可以沿这条路径：

1. E = Pair Word Word，`EArr` = E→E；flip 交换两个词，dup 复制首分量，复合顺序确实不同。
2. `PointEq` 用 Π 量化每个输入，再给出逐点 Id 证明；没有假设函数外延性。
3. `EndCategory` 是五字段依赖 Record：恒等箭头、复合、两个单位律和结合律。后面三条律依赖前两字段。构造器 `end-category` 只是普通函数，`associative-from` 用 match 取出依赖的结合律证据。
4. `homE` 用前后复合实现 Hom 的反变/协变作用；`naturality` 与 `alpha-on-dup` 验证一个非恒等自然变换及其对角线计算。客户端通过重命名导入继续使用证明。

这两个验收模块保留 #61 基线的数学定义与验收目标，并迁移到当前表层语法，不扩大数学库。它们是**具体单对象模型**的真实 checked 示例，ctp 仍是数学表达验收集，不是 Pre-Pie 为范畴论特制的 Kernel 或已经完整移植的库。

## 8. 遇到错误时

完整文件均在 [examples/negative/](examples/negative/)，分别运行时应该失败：

| 例子 | 边界 |
| --- | --- |
| 01、04、11 | 大/小类型分层；Type0 非 Type0 居民；公开 refl 不接受 Type0 |
| 02、03、05、06、07 | 不能凭 refl 证明任意等式、使用私有证明入口、揭开 opaque 或假设 η |
| 08、09、10 | 零元 λ 不是 thunk，pack 必须有预期类型，List 模式不能忽略错误尾端 |
| 12、13 | type-name 必须明确，依赖字段证据必须符合类型 |
| 14、16、17 | 当前表层限制：一般 motive 推断、无显式标注的顶层定义、名义 Struct（旧 15 schema 导出已转为正例 09） |
| 18、19、20 | Null 收缩不是判断 η；普通小类型库不接受大载体；积的同构不是类型定义相等 |
| 26、27、28 | set! 不重绑参数、不接受内联冒号标注、旧 proof 不自动迁移到新值 |

检查器报错位置仍关联源码；内部规范名可能出现在诊断。**预算耗尽表示没有得到判断，不是数学反例。** 教程 runner 不把预算耗尽当作预期类型拒绝。

### 从旧教程迁移（#45 保持历史不变）

| 冻结旧教程 | 本教程 |
| --- | --- |
| 旧 `(cons a b)` / `pack` | 期待类型下 `(pack a b)`；普通积也可用 `(cons A a B b)` |
| 旧依赖族 `(cons A a F b)` | `(cons* A a F b)` |
| 旧 `(car p)/(cdr p)` | 小积显式传入 A/B 或 A/F；大 Σ 使用 split 或记录访问器 |
| 旧 `(list a b)` 表达式 | `(list A a B b)` 或明确期待类型下 `(pack a (pack b null))`；模式不变 |
| `Id` | 首选 `=`（同数学形成规则） |
| `(record Typed ...)` 与 `(Record Typed)` | `(record typed ... #:type-name Typed)` 与类型位置 Typed |
| `make-record/get/split-record` | 普通构造器/访问器，首选 match 或 match-define |
| 最后一字段直接终止 | 每字段为 Σ head，固定 Null 尾端；这是表示差异，不是判断相等 |
| 旧表层拒绝空 Sigma/空 record | 当前空 Σ 折叠；空记录对应 Null |
| 独立签名为主 | 亦可内联具名/匿名 λ 及显式 ann 定义 |
| 旧表层 `U` | `Type0`；核心及旧 raw `.pp` 仍是 U |
| 旧 `(imports ...)` | 原生 `require` 后直接引用数学绑定，不再重复登记 |
| 旧 `match ... #:motive ...` | 普通 `: R` 或可见期待类型；需要选择性依赖时用 fresh typed λ 或显式 split |

旧 #45 所用 collection、语法及验收记录依旧可独立取用；本教程没有覆盖或删除它。阶段一、#70、#73、#76、#77 均已合入 master，尚未发布版本；一般类型/依赖 motive 推断、大类型 formation 的完全正交 let 与直接应用特化、Refine/Coarsen、完整宇宙层级、线性资源、Storage 与运行后端都**未因此加入**。更深入可读 [历史原型说明](https://github.com/NoahStoryM/pre-pie/blob/0b2051ecc0fd0459f1b114385de3bb2db1c1031e/research/experiments/base-surface-next/README.md) 和 [冻结核心规范](../../spec/core.md)。
