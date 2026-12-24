# 从「define 是证明吗？」读懂 Pre-Pie

假设手里有一个值 `x`。能否交出一个 `y`，连同一份证据，保证 `y = x`？先试最简单的答案。后面我们会把这个答案包装成子类型，再问同样的做法能不能保证归还原来的盒子。

| 阅读顺序 | 读完能自己回答的问题 |
|---|---|
| 本页 · 定义、函数和等式 | 为什么可以直接交出 x？为什么有时还需要 J？ |
| [第二篇 · 从单元素子集到成员谓词](subsets.md) | 忘掉构造过程后，能从包含映射恢复什么？ |
| [第三篇 · 从普通变量到线性盒子](resources.md) | 为什么证明读回原值，仍可能还错盒子？ |

**阅读约定**　全篇是分段阅读的伪代码。标为「冻结写法」的片段对齐 [397a83b9 的实验表层](../../research/experiments/pre-pie-surface/README.md)，可用它们熟悉书写习惯。片段会引用前文定义，没有作为独立模块验收。「推演」用于手算，「反例」故意不成立，「设计草图」包含待研究能力。想动手运行时，先看仓库中的 [records.rkt](../../research/experiments/pre-pie-surface/examples/records.rkt)；另有 [#45 的中文教程](https://github.com/NoahStoryM/pre-pie/pull/45)。

## 1. 写下签名就证明了吗？

**冻结写法**

```racket
#lang pre-pie
(: keep (Π ([A : U] [x : A]) A))
(define (keep A x) x)
```

从左到右读签名。任取一个小类型 A，再给一个 A 的居民 x，目标是交回一个 A 的居民。检查函数体时，纸上已有两条假设：

| 已知 | 可以拿来做什么 |
|---|---|
| `A : U` | 用 A 表示一种小类型 |
| `x : A` | 在要求 A 的地方交出 x |

这张表就是上下文 Γ。判断 `Γ ⊢ x : A` 成立，所以正文写 x 就够了。把 A 当作命题读，同一个定义证明「由 A 可得 A」。签名提出目标，定义给证据，检查器核对两者。只有签名并不授予定理。

**反例**　把正文换成 A。检查器要的是 A 的居民，你交出了类型 A，它的类型是 U。换成下面的签名，正文 A 才合适。

```racket
(: keep-type (→ U U))
(define (keep-type A) A)
```

这里 U 是一个可书写的小类型宇宙。`Word : U`，但没有 `U : U`。Word 是抽象类型，例子用参数取得它的居民，不假定存在整数常量。

## 2. 全称量化就是把类型当参数吗？

**冻结写法**

```racket
(: keep-word (→ Word Word))
(define keep-word (keep Word))

(: sound (Π ([x : Word]) (Id Word (keep-word x) x)))
(define (sound x) (refl Word x))
```

第一段把类型作为实参，得到一个还在等值的函数。第二段量化的是普通值 x。两者都用 Π。若后面的类型与参数无关，就可以写普通箭头。

**推演**　为什么 `sound` 不用另外引用某条定理？

```text
keep-word x  ≡  keep Word x  ≡  x
目标          Id Word (keep-word x) x
归约后        Id Word x x
```

检查器能通过计算看出端点相同，这叫定义相等。目标 `Id Word x x` 是可以交出证据的类型。公开函数 `refl` 接受小类型和它的居民两个参数，内部自反引入规则是原始规则。没有为 keep-word 额外假设一条公理。

**试猜**　`(refl Word)` 与 `(refl)` 各是什么？前者还等一个 Word 的居民，后者按冻结表层的零参数规则就是 refl 本身。`(refl x)` 不会自动补上 Word。

## 3. 存在一个答案，为什么要返回一对？

**冻结写法**

```racket
(: answer (Π ([A : U] [x : A])
            (Σ ([y : A]) (Id A y x))))
(define (answer A x)
  (pack x (refl A x)))
```

先盖住第二个字段。第一格选了 x，所以把 y 换成 x，第二格恰好要填 `Id A x x`。若第一格改选 z，第二格就要证明 `Id A z x`。这解释了第二格为什么依赖第一格。

| 表达式 | 从中得到什么 |
|---|---|
| `(car (answer A x))` | 见证 x |
| `(cdr (answer A x))` | 这个见证与 x 相等的证据 |
| `(Pair A B)` | 第二格始终是 B，相当于不依赖第一格的 Σ |

这里的「存在」允许取出见证。若只想公开存在性而禁止取出答案，还要研究 [命题截断](../../research/refine-subsets.md)。

## 4. 已经有 refl，为什么还要 J？

给定 `p : Id A x y`，想把 y 用作上一题的答案。第二格需要 `Id A y x`，方向恰好反了。

**冻结写法**

```racket
(: reverse-id (Π ([A : U] [x : A] [y : A])
                (→ (Id A x y) (Id A y x))))
(define (reverse-id A x y p)
  (J p (z q (Id A z x)) (refl A x)))

(: another (Π ([A : U] [x : A] [y : A] [p : (Id A x y)])
             (Σ ([z : A]) (Id A z x))))
(define (another A x y p)
  (pack y (reverse-id A x y p)))
```

读 J 时固定起点 x。把终点临时叫 z，把走到它的证据叫 q。目标随 z 变成 `Id A z x`。在自反情形，z 就是 x，交出 `refl A x` 即可。J 将这个答案用于给定的 p。只有 p 归约成自反证据时，J 才按计算规则返回基例。

**反例**　直接把 reverse-id 的正文换成 `(refl A x)`。上下文里有 p，并不使两个独立变量 x、y 自动定义相等。详见 [Id 规则](../../spec/identity.md)。

## 5. Lambek 的范畴从哪里出现？

先只看普通函数与积。把「在 x : A 的假设下构造 B」读作态射 A → B。将一个证明代入另一个，正好得到复合。

**冻结写法**

```racket
(: chain (Π ([A : U] [B : U] [C : U])
           (→ (→ A B) (→ B C) A C)))
(define (chain A B C f g x) (g (f x)))
```

若上下文还有一个独立变量 y : B，就用积 A × B 表示输入。若 y 的类型依赖 x，就要连同 x 一起打包，如上题的 Σ。还可以自己试一遍柯里化：给定 `f : (→ (Pair A B) C)`，正文 `(λ (x y) (f (pack x y)))` 在期望类型 `(→ A B C)` 下逐个接收输入。

这给出范畴语义的直觉。证明两种变换互逆时要明确相等标准，冻结核心没有一般 η 规则。

## 6. 立即调用 lambda 就是透明定义吗？

**冻结写法**

```racket
(: W U)
(define W Word)
(: reveal (→ W Word))
(define (reveal w) w)
```

这里能展开 W。单独检查一个参数 `W : U` 时却不知道它是 Word。`(ann e T)` 只要求 e 具有类型 T，绑定名字还需要声明或局部作用域。

**设计草图 · [#5](https://github.com/NoahStoryM/pre-pie/issues/5#issuecomment-8003538458)**

```racket
((lambda (W) (ann (lambda (w) w) (→ W Word)))
 (ann Word U))
```

若按透明 let 处理，先检查实参，再把已知的 Word 代入，剩下的就是 Word 上的恒等函数。冻结版普通应用要求调用头能综合类型，裸 lambda 没有这项能力。即使给外层标注「对任意 W 都成立」，也无法从任意 W 返回同一个 Word。这个差别决定了将来展开器需要保留哪些信息。

**下一步**　把第三题的返回类型单独命名。它恰好描述了只包含 x 的子集。[继续读第二篇](subsets.md)。
