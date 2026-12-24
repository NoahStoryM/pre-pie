# 从单元素子集到成员谓词

[上一篇](README.md)交出了 `(pack x (refl A x))`。现在给这个包的类型起个名字，看看忘掉证明以后还能找回什么。

## 7. Subset 究竟存了什么？

**冻结写法**

```racket
(: At (Π ([A : U]) (→ A A U)))
(define (At A x y) (Id A y x))

(: Around (Π ([A : U]) (→ A U)))
(define (Around A x)
  (Σ ([y : A]) (At A x y)))
```

固定 A 和 x 后，`(At A x)` 是函数。给它候选值 y，得到一个等式类型。给这个类型一个居民，就说明 y 满足条件。相比之下，`(Around A x)` 已经是一个类型，它的居民同时带着候选值和证据。

这里要小心「单元素」的直觉。所有候选值都等于 x，不保证同一候选值到 x 的所有等式证据都相等。要把第一投影视为子对象的包含映射，还要检查每个成员条件的证据是否唯一到命题相等。一个足够的假设是 A 的每个等式类型都满足下面的 IsProp。

## 8. 为什么还需要 Prop？

**冻结写法**

```racket
(: IsProp (→ U U))
(define (IsProp T)
  (Π ([a : T] [b : T]) (Id T a b)))
```

给定两个 T 的居民，就能证明它们相等。这没有要求先构造一个 T 的居民，所以空命题也符合条件。它也没有让检查器把两个变量直接判成定义相等。

**设计草图**　把「条件」和「条件的证据唯一性」打包。

```text
hProp       := Σ (T : U). IsProp(T)
El(q)       := car(q)
Subset(A)   := A → hProp
Refine(A,P) := Σ (x : A). El(P(x))
```

| 写法 | 要交出的东西 |
|---|---|
| `P : Subset(A)` | 对每个 x 给一个命题及其命题性证明 |
| `x ∈ P` | 这个判断的证据具有类型 El(P(x)) |
| `P ⊆ Q` | 对任意 x，把 El(P(x)) 的证据变成 El(Q(x)) 的函数 |
| `x : Refine(A,P)` | 在上面的 Σ 模型里，x 是包含值和成员证据的包 |

**试写自反性**　若目标是 P ⊆ P，答案就是 `(λ (x p) p)`。这里用不到等式的 refl。也还没有获得自动子类型转换。

hProp 的第一格装的是小类型，因此整个包是大类型。这里的 hProp、Subset 和 Refine 是数学缩写。不要直接写 `(: hProp U)`，也不要把只接受小类型的 A 实例化为 U。

## 9. 忘了原谓词，make-predicate 怎样找回来？

先看冻结核心可以表达的部分。取一个映射 `i : B → A`，输入候选值 x，问「哪个 b 映到这里？」

**冻结写法**

```racket
(: Fiber (Π ([B : U] [A : U]) (→ (→ B A) A U)))
(define (Fiber B A i x)
  (Σ ([b : B]) (Id A (i b) x)))

(: IsEmbedding (Π ([B : U] [A : U]) (→ (→ B A) U)))
(define (IsEmbedding B A i)
  (Π ([x : A]) (IsProp (Fiber B A i x))))
```

**推演**　若有 `e : IsEmbedding B A i`，可以把 `Fiber B A i x` 与 `e x` 打包。前者描述成员关系，后者保证它是单纯命题。这就是候选的 `make-predicate(i,e)(x)`。

为什么要保留 i？想象一个只有一枚棋子的集合 B 和两个格子组成的 A。把棋子放左格或右格，A 和 B 都没变，左格是否被占用却改变了。只知道两个类型无法恢复位置。

### 手算一次往返

令 B 为 Refine(A,P)，i 取第一投影。要证明 x 属于 P，下面两份材料可以互相转换。

```text
p : El(P(x))
   ↦ ((x,p), refl x)

((y,q), r) 其中 q : El(P(y))，r : Id A y x
   ↦ transport(λ z. El(P(z)), r, q)
```

第一个方向直接选 x。第二个方向沿 r 把 y 处的证据搬到 x。这个搬运就是上一页的 J 换了目标。

**冻结写法**

```racket
(: move (Π ([A : U] [P : (→ A U)] [y : A] [x : A])
          (→ (Id A y x) (P y) (P x))))
(define (move A P y x r q)
  (J r (z proof (P z)) q))
```

自反时搬运返回 q。反向从一般嵌入出发，重建出的包形如 `(x,(b,r))`，取回 b；从 b 可重建 `(i(b),(b,refl))`。还须证明往返与投影相容。这里给的是映射和计算直觉，完整目标见 [#47](https://github.com/NoahStoryM/pre-pie/issues/47)。仓库已有 [精化投影的证明样例](../../research/experiments/refine/subset.pp)，它使用旧 .pp 入口。

## 10. 能恢复命题就能写 if 吗？

试问一个函数收到了 p : Id A y x，另一个函数只收到了 y，谁能交出等式证明？前者直接返回 p。后者还缺判定相等的方法，甚至未必能证明相等。

**设计草图**　给可判定的整数条件单独写一版。这里的 i32 与比较运算来自目标应用，冻结 Pre-Pie 的 Word 不提供这些运算。

```racket
(define (Positive x) (> x 0))
(define (Negative x) (< x 0))
(define (union T P Q) (λ (x) (or (P x) (Q x))))
(define Nonzero (union i32 Positive Negative))
```

手算 `(Nonzero -1)`，结果为真。如果把第一项 Positive 当成筛选范围，−1 在检查之前就已被排除。T 指定输入域，允许在实现里擦除。交集换成 and，差集用 P 且非 Q。

| 给 Positive 取补时的范围 | 结果 | −1 是否在内 |
|---|---|---|
| Nonnegative | 只有 0 | 否 |
| i32 | 所有非正数 | 是 |

换回命题谓词时，若 P、Q 同时成立，普通带标签和会保留左右两份可区分的答案。要得到单纯命题意义的并，需另证命题性或使用适当截断。构造性否定也不自动产生布尔判定。详见 [局部交并差的原始反例](https://github.com/NoahStoryM/pre-racket/issues/165)。

**下一步**　如果换成「A 的值可以复制」这个条件，谁来提供证据？[继续读第三篇](resources.md)。
