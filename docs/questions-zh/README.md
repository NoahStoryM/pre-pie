# 从「define 是证明吗？」读懂 Pre-Pie

假设手里有一个值 `x`。能否交出一个 `y`，连同证据保证 `y = x`？先试最简单的答案，再把它包装成子类型，最后问为什么归还一个值不等于归还原盒子。

| 阅读 | 要回答的问题 |
|---|---|
| 本页：定义、函数和等式 | 为什么直接返回 x 就够？为什么有时还要 J？ |
| [第二篇：从单元素子集到成员谓词](subsets.md) | 能从包含映射恢复什么？命题与判定有何不同？ |
| [第三篇：从普通变量到线性盒子](resources.md) | 数学正确性为何不足以保证资源使用正确？ |

**版本与验证约定**：这是 #48 原问答（HEAD `85085d5f`）的候选更新版，原稿仍保留在其独立草稿；#50 曾复验部分原片段。本页依据研究汇流 `07ec0ce2`（tree `1b1c0679`）的实际行为，不宣称正式 Kernel 或生产语言已迁移。

- **旧、新实测**：旧 `pre-pie-surface` 与新 `base-surface-next` 两个隔离 #lang，都实际实例化了 [common.rkt](examples/common.rkt)（34条声明）；下文为有上下文的节选。
- **新表层实测**：在新 collection 实际实例化 [base.rkt](examples/base.rkt)。新旧 collection 不混用；旧数据和签名保持历史意义。
- **数学推导／反例**：说明理由，而非额外计算规则。
- **设计草图**：尚不属于上述可运行语言，尤其资源、命题截断、自动转换及未来接口。

从仓库根目录运行 `python3 docs/questions-zh/examples/check.py`（Racket 9.3 在 PATH；可用 RACKET 指定解释器），验证旧、新 common、新 Base 和24个实际负例诊断；不将预算耗尽视为数学拒绝。旧 `.pp` 并不是这里的 #lang（例如用检查式 refl，不接受全部零元分组）。中文教程见 [新 Base 候选教程](../tutorial-zh-base-candidate/README.md)，原 #45 仍保留。

## 1. 写下签名就证明了吗？

**旧、新实测**

```racket
#lang pre-pie
(: keep (Π ([A : U] [x : A]) A))
(define (keep A x) x)
```

任取小类型 A，再给 A 的居民 x，目标是交回 A 的居民。上下文 Γ 已有 A:U 与 x:A，所以 Γ ⊢ x:A 成立。把类型作为命题读，这证明「由 A 可得 A」。签名提出目标，定义给证据，检查器核对，不是假设一条公理。

**实测反例**：把正文改成 A，检查器要 A 的居民，但 A 的类型是 U，拒绝。下面才可以返回 A：

```racket
(: keep-type (→ U U))
(define (keep-type A) A)
```

Word : U，但没有 U : U。Word 是抽象类型，不预设整数常量或算术。新表层还验证 `(define (keep [A : U] [x : A]) : A x)` 与独立签名降到同一 scoped core 类型与 λ 体，参见 [新表层实验](../../research/experiments/base-surface-next/README.md)。

## 2. 全称量化就是把类型当参数吗？

**旧、新实测**

```racket
(: keep-word (→ Word Word))
(define keep-word (keep Word))
(: sound (Π ([x : Word]) (Id Word (keep-word x) x)))
(define (sound x) (refl Word x))
```

第一段给类型实参，得到还等一个值的函数；第二段量化普通值。两者都由 Π 表达；无依赖可用普通箭头。自动柯里化中的部分应用已实际运行。

**数学推导**：keep-word x ≡ keep Word x ≡ x，于是 Id Word (keep-word x) x 归约成 Id Word x x。这叫定义相等，不同于交出一个 Id 证明。#lang 的公开 refl 是接受小类型与其居民的一等普通函数，内部使用已有引入规则。`(refl Word)` 还等 Word 值，`(refl)` 依零元规则为自身；均实测。`(refl x)`（x:Word）明确拒绝，参数不会自动补齐；`(refl U Word)` 也拒绝，因为 U 不是 U 的居民。核心可形成大 Id，不说明表层公开 refl 已普遍支持大载体。

## 3. 存在一个答案，为什么要返回一对？

**旧、新实测**

```racket
(: answer (Π ([A : U] [x : A])
            (Σ ([y : A]) (Id A y x))))
(define (answer A x) (cons x (refl A x)))
```

第一格选 x，第二格要填 Id A x x。若第一格选 z，第二格要证明 Id A z x。car 取见证，cdr 取证据；Pair 是后一格不依赖前一格的 Σ。这里的存在携带可取出的见证，并非只断言存在。命题截断另见 [研究记录](../../research/refine-subsets.md)，没有默认证明擦除。

**新表层实测**：给字段命名并复用构造器，仍是 Σ 的派生：

```racket
(record marked ([A : U] [x : A] [proof : (= A x x)])
  #:type-name Marked)
(define (certificate [p : Marked])
  : (= (marked-A p) (marked-x p) (marked-x p))
  (match p [(marked A x proof) proof]))
```

Marked 代表 Σ ([A : U] [x : A] [proof : Id A x x]) Null。构造器和访问器是普通透明函数；match 用有类型的 split 解构，不是失败分支。记录末尾是选定的可缩的小类型 Null；零字段为 Null，一字段为 Pair T Null，而不是裸 T。旧表层末字段模型不同，不能无声替换。新表层 List 是有限异构 Pair 链，不是可变长度归纳列表；不提供前项绑定，依赖字段用 Σ telescope。= 是 Id 别名；非空 cons/list 仍是检查式，不能裸取或部分应用；若要让 car 综合匿名构造的类型需 ann。Marked 含 A:U 是大 schema，不能声明 (: Marked U)，也不授予名义身份。详见 [实际样例](../../research/experiments/base-surface-next/examples/quickstart.rkt)。

## 4. 已经有 refl，为什么还要 J？

给 p : Id A x y，若以 y 作为见证，第二格需要 Id A y x，方向反了。

**旧、新实测**

```racket
(: reverse-id (Π ([A : U] [x : A] [y : A])
                (→ (Id A x y) (Id A y x))))
(define (reverse-id A x y p)
  (J p (z q (Id A z x)) (refl A x)))
(: another (Π ([A : U] [x : A] [y : A] [p : (Id A x y)])
             (Σ ([z : A]) (Id A z x))))
(define (another A x y p) (cons y (reverse-id A x y p)))
```

**数学推导**：固定起点 x，目标随终点 z 变成 Id A z x。自反时 z=x，交 refl A x；J 把基例运到 p 的情形。只有 p 归约到 refl 时，J 才按 β 归约到基例；中立证明未必计算掉。

**实测反例**：直接把 reverse-id 正文改成 (refl A x) 不通过。上下文中的 p 不会使独立变量 x、y 定义相等。详见 [Id 规则](../../spec/identity.md)。

## 5. Lambek 的范畴从哪里出现？

**旧、新实测**

```racket
(: chain (Π ([A : U] [B : U] [C : U])
           (→ (→ A B) (→ B C) A C)))
(define (chain A B C f g x) (g (f x)))
(: curry (Π ([A : U] [B : U] [C : U])
           (→ (→ (Pair A B) C) A B C)))
(define (curry A B C f x y) (f (cons x y)))
```

**数学推导**：把「在 x:A 下构造 B」视作态射 A→B，代入就是复合。独立参数用积表达，依赖输入用 Σ。柯里化说明计算与组合的联系，但要声称双向逆、积的泛性质或笛卡尔闭结构，必须指明等价或唯一性层次。冻结核心不含一般 η 或函数外延性。ctp 是验收集而非决定核心的规范；[研究代码](../../research/experiments/ctp-constructors/README.md)只支持已验证范围。

## 6. 立即调用 lambda 就是透明定义吗？

**旧、新实测**

```racket
(: W U)
(define W Word)
(: reveal (→ W Word))
(define (reveal w) w)
(: applied-id (→ Word Word))
(define applied-id
  ((ann (lambda (A x) x) (Π ([A : U] [x : A]) A)) Word))
```

透明定义 W 可展开成 Word；任意形参 W:U 不因名字叫 W 就成为 Word。ann 只检查并提供类型信息；已注解 lambda 能综合类型和应用，却不自动授予未知类型与 Word 的转换。若 W 由 define-opaque 定义，reveal 不再当然通过定义相等。

**设计草图（非可运行的透明 let 写法）**：

```racket
((lambda (W) (ann (lambda (w) w) (→ W Word)))
 (ann Word U))
```

若将来以透明局部定义解释，可先保存实参 Word 再审正文。两个实测 #lang 均拒绝裸 lambda 应用，标注通用 Π W:U. W→Word 也不能凭空实现。以 (define v (ann e T)) 统一不同注解是后续设计；本轮普通定义仍需签名，新内联函数写法是已验证表层糖。

**下一步**：[继续第二篇](subsets.md)，给 Q3 返回类型起名，问何时真正定义一个子对象。
