# 从单元素子集到成员谓词

[上一篇](README.md)交出了 (cons x (refl A x))。给这个包的类型起名，看看忘掉证据后还能找回什么。本篇使用 [common.rkt](examples/common.rkt) 的实测节选；未新增 Refine、Prop 或自动转换为语言构造。

## 7. Subset 究竟存了什么？

**旧、新实测**

```racket
(: At (Π ([A : U]) (→ A A U)))
(define (At A x y) (Id A y x))
(: Around (Π ([A : U]) (→ A U)))
(define (Around A x) (Σ ([y : A]) (At A x y)))
```

固定 A、x 后，At A x 是函数，取 y 得等式类型；其居民说明条件。而 Around A x 已是类型，居民同时带候选值与证据。这是依赖对的意义，不因名字改变成员相等规则。

**数学推导**：总路径空间由 J 收缩到中心，不意味着投影到 A 的每个纤维都是命题。同一候选值的两份路径证据不必一般相等。第一投影为子对象包含映射，需检查各纤维命题性；一个足够条件是每个 Id A y x 满足下题 IsProp。

**实测反例**：任取小 A、P:A→U、x:A、p,q:P(x)。直接用 refl 证明 cons x p 与 cons x q 相等会被拒绝；第一投影相同不足以判断完整对定义相等。但这不是 p、q 不可能命题相等的证明。[精化研究](../../research/refine-subsets.md)保留反例和局部命题性条件。

## 8. 为什么还需要 Prop？

**旧、新实测**

```racket
(: IsProp (→ U U))
(define (IsProp T)
  (Π ([a : T] [b : T]) (Id T a b)))
```

给出 IsProp T 的居民，得到任意两个 T 居民之间的路径。不先要求 T 有居民（空命题语义上也可能满足），不新增原生空类型、不令两变量定义相等、不提供全局证明无关性。缺少函数外延性，也不能无条件宣布 IsProp(T) 自身一定是命题。

**数学缩写（非内建关键字）**：

```text
hProp       := Σ (T : U). IsProp(T)
El(q)       := car(q)
Subset(A)   := A → hProp
Refine(A,P) := Σ (x : A). El(P(x))
```

P 给每个 x 的成员条件及命题性证据；x∈P 是 El(P(x)) 的居民；P⊆Q 对每个 x 将 El(P(x)) 的证据变为 El(Q(x))；Refine 的居民是值与成员证据的依赖对。

**旧、新实测（普通函数展开）**：

```racket
(: RefineOf (Π ([A : U] [P : (→ A (Σ ([T : U]) (IsProp T)))]) U))
(define (RefineOf A P) (Σ ([x : A]) (car (P x))))
(: sub-reflexive (Π ([A : U] [P : (→ A (Σ ([T : U]) (IsProp T)))] [x : A])
  (→ (car (P x)) (car (P x)))))
(define (sub-reflexive A P x p) p)
```

没有获得自动子类型转换。hProp 是大 Σ，明写该大类型成立，(: hProp U) 拒绝。RefineOf 得到的小 Σ 的第一分量 A 与成员类型均小。能接收一个已形成大类型的函数，不等于那个大类型可以放进 U。未来宇宙层级、截断和包含映射接口仍需独立裁决。

## 9. 忘了原谓词，make-predicate 怎样找回来？

取 i:B→A，输入候选值 x，问「哪个 b 映到这里？」

**旧、新实测**

```racket
(: Fiber (Π ([B : U] [A : U]) (→ (→ B A) A U)))
(define (Fiber B A i x) (Σ ([b : B]) (Id A (i b) x)))
(: IsEmbedding (Π ([B : U] [A : U]) (→ (→ B A) U)))
(define (IsEmbedding B A i) (Π ([x : A]) (IsProp (Fiber B A i x))))
(: predicate-from-embedding
   (Π ([B : U] [A : U] [i : (→ B A)] [e : (IsEmbedding B A i)] [x : A])
     (Σ ([T : U]) (IsProp T))))
(define (predicate-from-embedding B A i e x)
  (cons (Fiber B A i x) (e x)))
```

给定纤维命题性证明 e 的普通构造，不是自动认证的 make-predicate。只知道两种类型不能恢复嵌入位置；同一枚棋子放左格或右格，来源目标类型相同，映射不同。一般高阶类型中，逐点注入性和纤维命题性的嵌入不可随意混为一谈。

**数学推导**：B=Σ y:A.P(y)，i 是第一投影。两个纤维映射分别是：

```text
p : P(x)                 ↦ ((x,p), refl x)
((y,q), r) ; r:Id A y x   ↦ transport(P,r,q)
```

第一个选 x，第二个沿路径搬运条件证据，正是 J。

**旧、新实测**

```racket
(: move (Π ([A : U] [P : (→ A U)] [y : A] [x : A])
          (→ (Id A y x) (P y) (P x))))
(define (move A P y x r q) (J r (z proof (P z)) q))
```

[common.rkt](examples/common.rkt) 检查 to-fiber、from-fiber 和 fiber-beta（自反时来回归约为原证据）。完整条件性的纤维等价/注入证明另见 [旧 .pp 样例](../../research/experiments/refine/subset.pp)、[研究说明](../../research/refine-subsets.md)，不能从这份映射直觉自动推出全部泛性质。隐式转换一致性和模块身份应分别验证。长期问题见 [#47](https://github.com/NoahStoryM/pre-pie/issues/47)。

## 10. 能恢复命题就能写 if 吗？

给 p:Id A y x，可直接返回 p；只给 y 时仍缺判定方法。命题性、证据存在、可判定性、可执行性、擦除许可是不同判断。对抽象 Word，实测 (: bad Word) (define bad 0) 拒绝；没有这套整数常量及比较运算。

**设计草图（应用目标，非当前接口）**：

```racket
(define (Positive x) (> x 0))
(define (Negative x) (< x 0))
(define (union T P Q) (λ (x) (or (P x) (Q x))))
(define Nonzero (union i32 Positive Negative))
```

若已有可判定整数条件，共同定义域 i32 上的并应接受 -1，不能先按 Positive 筛输入。补集与定义域有关；在非负整数域，Positive 的补集仅0；在 i32 域含非正整数。T 是否参与布局、可否擦除需另证。

**数学推导／限制**：一般命题族的普通带标签和保留左右证据；成为命题需要相应截断或命题性条件，不能默认证明无关性。全称用 Π；proof-relevant Σ 与仅断言存在的命题截断不同。原生归纳类型（包括尚未引入的和类型表达方案）、截断、布尔判定、自动转换不属于本轮新核心能力。详见 [命题截断](../../research/small-propositional-truncation.md) 与 [局部交并差](https://github.com/NoahStoryM/pre-racket/issues/165)。

**下一步**：[继续第三篇](resources.md)，谁有权提供执行资格的证据？
