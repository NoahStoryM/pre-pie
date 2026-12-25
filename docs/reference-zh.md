# Pre-Pie 用户侧语言参考

本文记录当前正式开发基线
[10cc67e1](https://github.com/NoahStoryM/pre-pie/tree/10cc67e1bc75d31f25e64051898083758000091e)
的受检用户语言：从 [第一阶段 #64](https://github.com/NoahStoryM/pre-pie/pull/64)
和 [Base #70](https://github.com/NoahStoryM/pre-pie/pull/70)，到
[显式积接口 #73](https://github.com/NoahStoryM/pre-pie/pull/73)、
[match #76](https://github.com/NoahStoryM/pre-pie/pull/76) 与
[原生模块 #77](https://github.com/NoahStoryM/pre-pie/pull/77)。
#70 的历史基线 [3916adc1](https://github.com/NoahStoryM/pre-pie/tree/3916adc1c7f027d84437109aa04dd3696c3d814a)
仍保留。本文不是发布说明，也不将 research 目录中的其他候选视为已公开功能。请先读
[渐进中文教程](tutorial-zh/README.md)，再用本文查阅语法、类型与边界。

## 1. 运行与语言层次

Racket CS 9.3（full distribution），在仓库根目录：

```sh
raco pkg install --link --name pre-pie "$PWD"
racket docs/tutorial-zh/examples/01-functions.rkt
python3 docs/tutorial-zh/run.py --recheck
```

第三条命令自己创建临时 collection，不依赖已安装的包。用
`PREPIE_VERIFY_SOURCE=1 racket your-program.rkt` 开启单模块独立重检。
正常模式也先检查原始源项。启用重检才会再走证据生成、精确投影、
独立验证与对照。数学程序检查成功通常没有终端文字输出。

| 层次 | 本阶段职责 |
|---|---|
| Racket | 读取模块、卫生宏与绑定身份 |
| Base | 用户语法、有限模式、依赖记录、模块闭包与标准绑定 |
| Elaborator | 降解后的源项、双向类型检查、源标注；可选的独立验证入口 |
| Kernel | 数学规则、作用域及独立受检核心；不信任宏或未经验证的证据 |
| 普通数学库 | 由核心构造并检查的数学定义和证明 |

旧 `.pp` 文件依然使用 `racket main.rkt examples/four.pp`。它是另一个
保留的源入口，直接打印类型和正规形，不等同于新用户语言。
特别是旧原生 refl 检查式语法与新用户 `refl` 函数不能混用；旧 raw 入口及内部 checked Core 仍使用 U，不使用表层 Type0。

## 2. 声明、类型和函数

以下表中 A、B 表示类型，e 表示项；不是固定关键字。表层宇宙名称为 `Type0`；它按数学语法的词法绑定产生旧核心原子 `U`。不保留公开 `U` 或 `Type` 别名，程序员可自行将 U 声明为普通数学名称。没有 Type1、Level 或宇宙多态；`Type0 : Type0` 仍不成立。

| 语法 | 含义 |
|---|---|
| `Type0` | 小类型的类型；本身是大类型，无项的综合规则，**不是** Type0 的元素 |
| `Word` | 唯一内建抽象小原子类型；无内建字面量或算术 |
| `(: name T)` 后接 `(define name e)` | 非递归透明定义，必须相邻 |
| `(: f T)` 后接 `(define (f x ...) e)` | 函数形式定义，降为 λ |
| `(define (f [x : A] ...) : R e)` | 同上，内联依赖签名；更早参数可用于后续参数类型和结果类型 |
| `(define v : T e)` / `(define v (ann e T))` | 显式带类型定义，等价于独立签名与普通定义 |
| `(define ((f [x : A]) [y : B]) : R e)` | 嵌套显式具名函数头，从内到外嵌套 Π/λ 组 |
| `(define v (λ ([x : A] ...) : R e))` | 显式带类型的匿名函数定义；同内联具名函数 |
| `define-opaque` | 同样的显式签名/定义形式，正文检查后不参与 δ 展开（同模块与跨模块均然） |
| `(ann e A)` | 表达式标注，检查 e : A，供综合；不是新核心节点 |
| `(Π ([x : A] ...) R)` / `Pi` | 依赖函数类型，向右嵌套 |
| `(→ A B ... R)` / `->` | 非依赖 Π，向右嵌套 |
| `(λ (x ...) e)` / `lambda` | 函数抽象，依预期 Π 检查 |
| `(λ ([x : A] ...) : R e)` / `lambda` | 显式依赖签名，派生为 `(ann (λ (x ...) e) (Π ([x : A] ...) R))` |
| `(f a b ...)` | 左结合的一元应用；允许部分应用 |

默认项按声明顺序可见，不能前向引用或递归引用。绑定具有词法作用域；
内层变量、合法原生导入和顶层数学定义可以遮蔽普通外围名称及 Type0、Word、Pi、lambda、let/let*/set!、Null/null/refl/List 等数学绑定；卫生宏仍引用定义处的真实绑定，可用显式前缀访问被遮蔽的数学语法。顶层若使用与声明语法同名的数学定义，请通过不同的词法别名书写声明。实际 `:` 分隔符（含其词法别名）暂不作为数学局部绑定，实际原生模块指令 require/provide/define-syntax/define-syntax-rule 暂不允许被数学声明遮蔽；这两个例外是当前表层语法/分流策略，不是数学规则。`_`、私有 `#%refl`、`#%local-definitions` 与已移除的 `imports` 名称仍由表层作专门诊断。
同一 λ、Π 或 Σ 绑定组也允许普通同名绑定；按从左到右的一元绑定，后序域和正文引用最近可见的绑定。`_` 可重复，每次独立占一个位置但没有可引用的名字。在数学表达式中写 `_`（含后续参数类型、结果类型或正文）一律定位到引用处拒绝。List 构造的重复前缀规则独立，见下文。无显式标注的匿名 λ 不凭自身综合类型，常用
ann 补足应用的函数头类型。没有一般类型推断或隐式参数搜索。内联变量标注、直接可见的 RHS 显式 ann 或带类型 λ 可建立顶层定义，原类型与正文均通过原始源检查。已有独立签名时保留 RHS 标注并检查两个断言；不要同时重复独立签名与内联具名/变量签名。宏展开后才出现的显式标注不能自动建立顶层定义，可先写独立签名。嵌套函数头目前只支持显式带类型的组（语法递归，不是递归函数定义）；内层头的参数组先进入作用域，外层组的参数类型可引用之前组及本组前序字段。同组、不同组均允许按顺序词法遮蔽；空组折叠，不改变遮蔽。Record 字段、模式及显式 split/J motive 的原重名限制不变。

```racket
#lang pre-pie
(: id (Pi ([A : Type0] [x : A]) A))
(define (id A x) x)

(define same-id (λ ([A : Type0] [x : A]) : A x))
(define ((id-curried [A : Type0]) [x : A]) : A x)
(define id-ascribed : (Π ([A : Type0] [x : A]) A) (λ (A x) x))
(define word-id (ann (id Word) (-> Word Word)))

(define (law [x : Word]) : (= Word (word-id x) (same-id Word x))
  (refl Word x))

(define (Diagonal [A : Type0]) : Type0 (Pair A A))
(define (Twice [F : (-> Type0 Type0)] [A : Type0]) : Type0 (F (F A)))
(: Four Type0)
(define Four (Twice Diagonal Word))
```

Base 的**零元柯里化**是语法空折叠，不是运行期调用或者 thunk：

| 表层写法 | 展开 |
|---|---|
| `(Π () R)`、`(→ R)` | `R` |
| `(Σ () R)` | `R` |
| `(λ () e)` | `e` |
| `(λ () : R e)` | `(ann e R)`，显式类型仍须检查 |
| `(f)` | `f` |
| `(define (f) body)`（有适当签名） | `(define f body)` |

箭头必须有结果，`(->)` 拒绝。旧 raw 入口的省略规则不从此表类推。

大小由形成规则决定。小类型例如 Word、`(→ Word Word)` 可以作为
Type0 的项；`(Π ([A : Type0]) A)` 和 `(→ Type0 Type0)` 是合法大类型，能作为
显式函数签名和参数类型，但不能当成 Type0 的元素，也没有对所有大类型
量化的对象宇宙。

### 2.1 局部透明定义（#80）

| 语法 | 作用域与检查 |
|---|---|
| `(let ([x e] [y : T e] ...) [: R] body ...)` | 并行透明定义；每个 RHS/标注在旧环境中检查，同组允许重复名称，正文取最近绑定 |
| `(let* ([x e] ...) [: R] body ...)` | 顺序透明定义，允许连续同名遮蔽 |
| 正文前 `(define x e)` 或 `(define x : T e)` | 顺序透明局部定义；同块具名普通定义不能重复，允许遮蔽外围绑定 |
| 正文前内联带类型函数头或 `(: f T)` 紧接 `(define (f x ...) ...)` | 同一顺序机制；不提供递归或前向可见性 |
| 正文前 `(set! x e)` | 对同一正文块先前具名普通 define 的仍可见绑定创建新版本；RHS 见旧版本，可改变类型；不产生值或状态 |
| `_` | 独立匿名位置，每个 RHS 仍需检查；不能引用，不接受独立 `(: _ T)` |

每个局部 RHS 在其可见环境综合/检查一次；无使用的可综合 RHS 可省略类型，裸 λ/pack 仍需明确自身期待类型。可选 `: R` 在新环境中检查，若省略则使用外层期待类型，或要求末尾表达式能综合类型。普通局部定义、`set!` 与 `match-define` 可混排，末尾单个表达式；不提供 `letrec`、named let、一般递归、局部宏/记录声明或任意 `begin`。

`set!` 只是一种顺序透明局部定义的表层拼写，不是 Racket 的可变位置。它只能重绑同一正文块先前普通 define（含签名紧接的定义）引入且仍可见的具名身份；不允许参数、let/let* 绑定、模式字段、匿名、顶层或跨正文块写入。模式遮蔽普通定义会失去该重绑资格，但不抹去同块防重复记录。RHS 只能使用 `(set! x e)`，需标注时写 `(set! x (ann e T))`，不接受 `(set! x : T e)`。旧值、闭包、类型及证明仍引用旧版本，后续源码 x 指向新身份；每次 RHS（包括未使用版本）独立检查且保留证据。它不是表达式，不能作为最后结果或实参，没有 Void、Store、分支合流或运行时状态。真正的 Racket set! 不作为数学语法，宏模板需引入数学关键字身份。

透明定义允许新局部名称与其已检查值定义相等。例如在 w : Word 下，`(let ([T : Type0 Word]) : T w)` 成立，但 `((λ ([T : Type0]) : T w) Word)` 必须拒绝。后者的 λ/ann 仍在抽象参数 T 下检查；不会在检查前自动变成 let。Opaque 绑定不会因透明别名而被揭开。

局部绑定可命名大类型的居民，如 Marked；本版本对 let 在类型形成位置直接生成大类型仍有限制（小类型结果可作为 Type0 的居民）。不把大 Σ 伪称为 Type0 的元素，也不增加宇宙。详见[局部绑定可执行示例](tutorial-zh/examples/08-local-bindings.rkt)及[研究与迁移边界](../research/80-local-bindings/README.md)。

## 3. 积、依赖对、Null 与定长异构 List

| 语法 | 含义 |
|---|---|
| `(Σ ([x : A] ...) B)` / `Sigma` | 依赖对类型，后续类型可以使用先前绑定 |
| `(Pair A B)` / `(Pairof A B)` | 非依赖 Σ 的派生语法 |
| `(pack a b)` | 在预期 Σ 类型下检查构造（大小类型均可） |
| `(cons A a B b)`、`(car A B p)`、`(cdr A B p)` | 普通小积透明一等函数，显式类型参数 |
| `(cons* A a F b)`、`(car* A F p)`、`(cdr* A F p)` | 依赖小积透明一等函数，显式类型族 |
| `(split p (z C) ((x y) k))` | 依赖消去；z 只绑定在目标 C，x、y 只绑定在分支 k |
| `Null`、`null` | 可缩类型及其中心，由已有 Π、Σ、Id 派生 |
| `(List* T ... R)` / `(List T ...)` | 非依赖积链；显式 R / 固定 Null 尾端 |
| `(list* A a ... R r)` / `(list A a ...)` | 依赖构造；交错类型值，显式尾 / 固定 Null/null |

`(Pair A B)` 是 `(Σ ([fresh : A]) B)`，其中 fresh 不捕获 B。
`(List)` 是 Null，`(List A)` 是 `(Pair A Null)`，不是 A；
`(List A B)` 是 `(Pair A (Pair B Null))`。
`(List* A B)` 是 `(Pair A B)`，单一类型 `(List* A)` 是 A；零参数 List* 拒绝。
`list` 和 `list*` 是表层构造宏，不是一等函数。`(list Word a Word b)`
生成 Σ/pack/ann 证据，零元 `(list)` 是带 Null 类型的 null。`(list* R r)`
是 `(ann r R)`；至少需要一个类型值组。它们不是递归 List，没有 Listof。

六个透明一等函数（均显式接受类型参数）的类型：

```racket
(: cons (Π ([A : Type0] [a : A] [B : Type0] [b : B]) (Pair A B)))
(: car (Π ([A : Type0] [B : Type0] [p : (Pair A B)]) A))
(: cdr (Π ([A : Type0] [B : Type0] [p : (Pair A B)]) B))
(: cons* (Π ([A : Type0] [a : A] [F : (→ A Type0)] [b : (F a)])
             (Σ ([x : A]) (F x))))
(: car* (Π ([A : Type0] [F : (→ A Type0)] [p : (Σ ([x : A]) (F x))]) A))
(: cdr* (Π ([A : Type0] [F : (→ A Type0)] [p : (Σ ([x : A]) (F x))])
            (F (car* A F p))))
```

`cons*` 使用 pack；`car*/cdr*` 通过 split 派生；普通三式使用常值类型族。
六者皆可部分应用、高阶传递、重命名与重导出。不推测任意类型族。
大 Σ、Type0 值的包装使用明确期待类型的 pack 或 list*；大 Σ 的消去使用 split、
记录访问器或类型专用普通函数。不存在对所有大类型量化的宇宙。
不保留旧单参 `(car p)/(cdr p)` 或旧依赖族 cons 写法；`(car A)` 是普通部分应用。

`list*` 中只有尾部之前的组产生 Σ 字段，字段类型引用之前组的绑定，
每个值仍在原始调用作用域检查。对前缀值，先卫生展开最外层的原生表达式宏：若结果恰是可解析的
已有变量，就在后续类型中按绑定身份抽象其出现；一般表达式生成不可引用的新鲜绑定。
不会穿过 ann 或普通函数应用来识别变量，即使归约后恰为原来的变量。
重复前缀遵循顺序遮蔽（该组自身类型仍引用之前最近的绑定）。
固定 Null 尾由语言生成且永不参与依赖抽象，包括嵌套 `(List)` 形成的尾，不论出现在后续类型还是前缀锚位置。
显式写入的 Null 则是普通可抽象绑定。此转换是有明确语法边界的宏规则，
不把任意代换、函数应用结果或定义相等的表达式当作同一绑定。

Null 是已有构造的全路径空间：
`(Σ ([f : (→ Word Word)]) (= (→ Word Word) (λ (w) w) f))`。
null 为恒等函数和 refl 证据组成的依赖对。任意 Null 项 u 可由普通
定理 unit-contract 证明 `(= Null null u)`。这不是判断 η，也不表示
任何零槽资源可被擦除。当前没有机器布局语义。

```racket
#lang pre-pie
(define (carrier [p : (Σ ([A : Type0]) A)]) : Type0
  (split p (z Type0) ((A x) A)))
(define (select [p : (Σ ([A : Type0]) A)]) : (carrier p)
  (split p (z (carrier z)) ((A x) x)))

(define (first [a : Word] [b : Word]) : Word
  (car Word Word (pack a b)))

(define (make-pair [A : Type0] [B : Type0] [a : A] [b : B]) : (Pair A B)
  (cons A a B b))

(define (swap [p : (List Word (-> Word Word))])
  : (List (-> Word Word) Word)
  (match-define (list a f) p)
  (list (-> Word Word) f Word a))
```

`make-pair` 是普通小积构造；等价于 `(cons* A a (λ (_) B) b)`。`list*` 也能表达大依赖对，例如
`(list* Type0 A A a)` 对应 `(Σ ([T : Type0]) T)`；其最后一组的类型 A 依赖前一组绑定。
通用 typeof、任意表达式的类型自动抽取仍未实现。
更多大小类型、部分应用和重复前缀的现行可运行正例可见
[构造验收模块](../tests/migration/constructions/positive.rkt)。

## 4. 相等与证明

| 语法 | 含义 |
|---|---|
| `(= A a b)` / `(Id A a b)` | A 中 a、b 的命题相等类型，不是布尔判断 |
| `(refl A a)` | 小类型 A 中 a 的自反性；公开普通透明函数，可以部分应用 |
| `(J p (y q C) k)` | based J，对身份 p 做依赖消去 |
| `#%refl` | 私有 introduction，**不能在用户语言直接使用** |

定义相等由正规化比较决定；命题相等是 Id 类型中的值，不会使端点
自动定义相等。公开 refl 的类型是
`(Π ([A : Type0] [x : A]) (= A x x))`，可用于端点定义相等的目标。
大 Id 如 `(= Type0 Word Word)` 合法形成，但 `(refl Type0 Word)` 不成立；
对已有大 Id 证据可用 J 消去，且允许合法大 motive。
J 的 y、q 只绑定在 C 中，k 在原上下文中检查；对实际反身证据才
有 β 化简，中立或不透明证明可能阻塞归约。

```racket
#lang pre-pie
(define (sym [A : Type0] [a : A] [b : A] [p : (= A a b)])
  : (= A b a)
  (J p (y q (= A y a)) (refl A a)))

(define (universe-transport [X : Type0] [p : (= Type0 Word X)] [x : Word])
  : X (J p (Y q Y) x))
```

没有函数外延性、命题外延性、证明无关性、UIP、等式反射或隐式 η。
不能把已证明的数学同构直接用作类型转换。

## 5. 结构性依赖 Record 与模式

```racket
#lang pre-pie
(record marked
  ([A : Type0] [x : A] [proof : (= A x x)])
  #:type-name Marked)

(define (certificate [p : Marked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))

(define (make [w : Word]) : Marked
  (marked Word w (refl Word w)))

(record empty () #:type-name Empty)
(: empty-example Empty)
(define empty-example empty)

(record one ([x : Word]) #:type-name One)
(define (get-one [p : One]) : Word (one-x p))
```

- 构造器名 marked 与类型名 Marked 必须明确、不同，同一命名空间，
  自动产生普通透明访问器 marked-A、marked-x、marked-proof。
  非空构造与访问器可作为一等函数和部分应用；零字段构造是 Null 的值。
- 结构类型是 `(Σ ([A : Type0] [x : A] [proof : (= A x x)]) Null)`。
  后续字段类型引用前面字段，0/1/n 字段共享同一 Null-tail 原理。
- 字段标签和结构 schema 不赋予名义身份：按对应绑定、顺序和类型
  定义相等判断结构可转换性，不按标签判断。Marked 是大类型，不是 Type0
  的居民。类型 schema 是已编译结构的语法抽象，可用原生 provide 独立导出，
  不必同时公开构造器或访问器；反向也成立。名义 Struct 留待研究。

| 支持写法 | 当前限制 |
|---|---|
| `(match p [(marked A x pr) body])` | 单个不可失败、标识符字段模式，可用 `_` 通配符 |
| `(match p : R [(marked A x pr) body])` | 显式结果类型 |
| `(match-define (list x y) p)` | 局部只能在最终表达式前；首层在给定可见签名时可自动补目标 |
| `(match-define (list x y) p : R)` | 局部显式目标类型的补救 |
| 顶层 `(match-define (marked A x pr) p)` | 检查整个对象并生成普通投影绑定；不揭开 opaque |
| 顶层 `(match-define (list x y) (ann p (List A B)))` | 非空 List 模式需要显式 scrutinee 形状 |

List 模式要求精确长度和正确 Null 尾端。宏展开后的变量 scrutinee 按绑定身份抽象返回类型（同一数学定义的导入别名共享其身份）；一般表达式及真正的数学 ann 语法使用常值族。如果 ann 名称被数学变量遮蔽，不会把普通函数调用当作显式标注，可用前缀访问原语法。需要依赖一般表达式时用透明局部定义命名；有选择地依赖时仍可用 fresh typed λ 或直接写 split；空模式沿用检查具体值的历史规则。可见 List 类型以已经展开的类型保留原词法身份；无法识别时显式标注。多个局部 match-define
的后续层可能要显式写结果和可见 List 类型。不再公开 `#:motive` 参数；当前不会一般性猜测依赖
motive，没有字面量、多分支、可失败或任意嵌套模式，不承诺通用 motive、任意 begin、一般递归；局部透明定义范围见 2.1。细节见[教程](tutorial-zh/README.md)。

兼容入口仍有 `(Record Marked)`、`(make-record Marked ...)`、
`(make-record/named Marked [field value] ...)`、
`(get Marked p field)` 与
`(with-record Marked p ([field binder] ...) : R body)`。
它们使用当前 Null-tail schema，而不是旧研究原型的末字段终点；
优先选普通构造器、访问器和 match。旧 split-record 被明确拒绝，
不属于当前有效接口。

## 6. 原生模块与卫生宏

```racket
#lang pre-pie
(require (rename-in pre-pie/math [sym reverse-proof]))

(define-syntax-rule (retain result unused)
  ((ann (lambda (x) result) (-> Word Word)) unused))

(define (back [a : Word] [b : Word] [p : (= Word a b)])
  : (= Word b a)
  (reverse-proof Word a b p))
(define (keep [x : Word] [y : Word]) : Word (retain x y))
(define (keep-law [x : Word] [y : Word]) : (= Word (keep x y) x)
  (refl Word x))
```

跨模块的 [provider](tutorial-zh/examples/05-provider.rkt)、
[facade](tutorial-zh/examples/05-facade.rkt)、
[client](tutorial-zh/examples/05-client.rkt)。

- Racket 的 require/provide 管理原生绑定，rename-in、rename-out、
  prefix-in、only-in、except-in、all-from-out、submod、file 等导入/导出规格可用。
  默认 require 后，数学位置按词法绑定自动识别数学定义，不必重复登记；
  for-syntax 保留 Racket 相位语义。
- define-syntax-rule、define-syntax 与表达式位置的卫生 transformer 结果进入数学检查。
  数学 Type0、Word、Π、Σ、λ、: 等是原生卫生语法绑定（不是按拼写识别的宿主标识符）；
  Racket 宿主宏可用 (require (prefix-in pp: pre-pie/base)) 并在模板使用 pp:lambda、pp:Word、pp:: 等。
  直接使用 Racket 的 lambda 不会被当作数学语法。局部绑定或导入可以遮蔽数学名，
  可用显式前缀访问原数学绑定；局部绑定不占用 intrinsic : 分隔符的词法身份。
  模块目前先分流原生 require/provide/define-syntax/define-syntax-rule，再处理数学声明；
  不支持任意顶层宏、导入后才出现的宿主指令别名或完整有序宿主展开。实际原生指令
  不允许由数学声明遮蔽；同拼写但不同词法身份的数学项可用。
- 重命名、重导出传递同一数学定义的封闭 phase-1 标记，指向隐藏的 phase-0 descriptor，而不按打印名合并不同身份。标记不是证明证书；实际定义仍在模块初始化时检查。
- Record 类型名与构造器是独立原生绑定；例如 `(provide Marked)`
  仅开放结构类型位置，不开放 `marked` 模式。仅导出构造器时，客户端也可用
  `(match p [(marked A x proof) body])`（模式按构造器词法绑定查找其 schema）。
  rename-in/rename-out、prefix-in 与重导出保留相应身份；字段标签不产生名义类型。
  导入类型名允许兼容的 `(Marked)` 零元折叠；不是普通宿主 transformer 或一等
  Record 描述值，也不允许凭伪造标记绕过数学检查。
- 当前 G1 消费者保留实际引用的数学定义或 Record schema 所需的完整提供者检查单元；未引用的提供者
  不加入消费者数学闭包，但 Racket 的 require 仍可实例化它并检查其中的定义。
- 透明定义可展开；不透明定义先完整检查正文，本模块及客户端均不通过 δ 展开正文，
  只能使用其类型、身份与公开数学接口。相同内部表示不使
  不同不透明身份定义相等。
- 当前不是通用模块签名/实例化、第一类模块、普遍生成式抽象体系、
  跨机器持久认证。宏及宿主属性不能替代可信检查；数学源码只接受真实数学绑定及核检后的 descriptor，不承诺任意宿主程序的安全边界或沙箱。

## 7. 普通数学库：全部公开数学函数

库不是额外公理，可用 `(require pre-pie/math)` 聚合或逐模块引用，
直接使用需要的数学函数。源码链接也是精确类型与证明定义；
这些函数的类型参数 A、B、C 之类是小类型。

| 模块 | 名称与职责 |
|---|---|
| [pre-pie/math/identity](../math/identity.rkt) | transport、sym、trans、cong、dependent-cong |
| [pre-pie/math/unit](../math/unit.rkt) | unit-elim、unit-contract、透明别名 null-contract |
| [pre-pie/math/products](../math/products.rkt) | pair-swap、pair-swap-involutive |
| 同上 | pair-assoc-left、pair-assoc-right、pair-assoc-left-right、pair-assoc-right-left |
| 同上 | pair-unit-left-intro、pair-unit-left-elim、pair-unit-left-intro-elim、pair-unit-left-elim-intro |
| 同上 | pair-unit-right-intro、pair-unit-right-elim、pair-unit-right-intro-elim、pair-unit-right-elim-intro |

assoc 的 left/right 以输出括号方向为准；其复合往返律与 swap 对合律
是逐点 Id 证明，不隐含函数相等公理；左右单位映射的往返律也是逐点
命题相等。unit-elim 接受小类型值 motive，大目标可直接写 split/J。
完整实际库调用见 [06-math-library](tutorial-zh/examples/06-math-library.rkt)。
ctp [具体非平凡单对象范畴](tutorial-zh/examples/ctp/endomorphisms.rkt)
及其[客户端](tutorial-zh/examples/ctp/client.rkt) 是表达能力验收；
不是通用数学库公开的 Category/Functor API，也不是完整 ctp 移植。

## 8. 核心原语与派生语法的分界

| 基础构造 | 核心规则 |
|---|---|
| 表层 Type0（核心 U）、Word | 核心 U 在元层 large 形成；Word : U |
| 局部变量、已检查全局常量 | 依据有序上下文与绑定身份 |
| Pi、lambda、一元 application | 依赖函数形成、引入、消去及 λ β |
| Sigma、pack、split | 依赖对形成、引入、消去及 split β |
| Id、私有 refl introduction、based J | 内涵身份形成、引入、消去及 J β |
| 有序透明/不透明定义 | 透明常量 δ；不透明常量中立 |
| 作用域、代换、转型 | α、捕获避免代换、兼容 β/δ；没有任意重写公理 |

Global、de Bruijn Var、作用域证据与签名句柄是实现表示，不是用户侧
可调用的原语；ann 是源检查标注，擦除后不改变数学项；
define、define-opaque 是声明规则，不是额外运行期计算原语。
箭头、自动柯里化、Pair/Pairof、cons/car/cdr、cons*/car*/cdr*、公开 refl、Null/null、
List*/List、list*/list、Record、match、具名/匿名显式 λ、嵌套显式函数头、内联变量/ann 定义、透明局部绑定及普通数学库均建立在这些规则上，
不增加可信数学假设。独立 Checked Core 也不扩大数学核心。

查看数学规范 [core](../spec/core.md)、[Σ](../spec/sigma.md)、
[Id/J](../spec/identity.md) 及其中所链接的纸面元理论。
它们不是机器形式化验证整个程序检查器；有限差分和回归验收只说明已测输入。

## 9. 有限支持、未实现与错误含义

| 当前状态 | 范围 |
|---|---|
| 已实现 | 一宇宙带外部大小判断的 Π、Σ、Id；透明与不透明非递归定义；上述派生语法、数学库；真实源检查、可选独立重检 |
| 有限支持 | 源语法的局部标注/综合；卫生宏及原生模块绑定；有限依赖记录和不可失败匹配；跨模块结构 schema；固定预算正规化 |
| 有明确反例 | Type0 : Type0；裸 pack 综合；用 refl 证明任意相等；揭开 opaque；把 Null 或积的同构当作判断 η；未给 #:type-name；错误 List 尾端 |
| 未实现/研究 | 普遍 typeof、无显式标注的顶层定义、大类型 formation 的完全正交 let 与直接应用特化、一般 motive 推断、名义 Struct、通用模块签名、宇宙层级、命题截断、Refine/Coarsen、一般隐式转换、任意长度归纳 List、一般递归、线性资源与 PreRacket/Storage、运行期后端 |

错误例子见[24 个实际负例](tutorial-zh/examples/negative/)。
源码拒绝、独立重检差异、预算耗尽是不同情况；预算未得到判断，
不等于类型错误。具体后续研究见[当前路线](research-roadmap.md)。
