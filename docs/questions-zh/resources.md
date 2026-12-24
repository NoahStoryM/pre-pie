# 从普通变量到线性盒子

[上一篇](subsets.md)把成员条件看成函数。现在试一个更难的问题。能否通过给类型附加条件，决定一个变量可以用几次？

## 11. 两个上下文等于两套名字吗？

**冻结写法**

```racket
(: twice (Π ([A : U]) (→ A (Pair A A))))
(define (twice A x) (pack x x))

(: first (Π ([A : U] [B : U]) (→ A B A)))
(define (first A B x y) x)
```

先圈出每个形参的使用位置。twice 的 x 用了两次，first 的 y 一次也没用。普通 Pre-Pie 允许这样做。若 A 是盒子的独占所有权，前者会制造两份所有权；若 B 是必须归还的资源，后者会遗失一份义务。

**设计草图 · 线性判断**　给定一个可复制的数 n 和一个必须用一次的盒子 b。

```text
Γ = n : i32        Δ = b : Box i32
Γ ; Δ ⊢ e : T
```

| 构造张量对的尝试 | 左侧取得 | 右侧取得 | 结果 |
|---|---|---|---|
| `(n+n, b)` | n 可重用 | b | 允许 |
| `(b, b)` | b | 又要 b | 不能分出第二份 |
| `(n, n)` | n | n | 遗留了 b |

Γ 可以共享，构造张量对时 Δ 要分给两个子项。仍然可以用同一个词法环境，给绑定记录使用资格。这和 Lisp-2 按表达式位置查找函数名、变量名是两件事。

范畴上看，普通积有对角映射 A → A × A 和到终对象的唯一映射。一般张量没有自动提供复制与丢弃。线性语言仍可有积，关键是组合当前上下文时使用哪些规则。

## 12. Copy 是类型的类型吗？

**设计草图**　先固定静态类型描述符的范围 D。

```text
HasCopy, HasReg : D → Prop
Copyable        = { A ∈ D | HasCopy(A) }
CopyReg         = { A ∈ D | HasCopy(A) ∧ HasReg(A) }
```

这里的 Prop 是说明用的命题分类。把 D 认作宇宙 U 之前要先处理大小和机器表示。对照 [Pre-Racket 的资格讨论](https://github.com/NoahStoryM/pre-racket/issues/150#issuecomment-7866578823)：

| 候选类型 | 能走 Reg 协议 | 允许 Copy |
|---|---|---|
| i32 | 是 | 是 |
| 可走该协议的独占 Box | 是 | 否 |
| 占两个槽的可复制结构 | 否 | 是 |

这解释了为什么 `(∩ Reg Copy)` 有意义，而 `(∩ Reg i32)` 混淆了条件与被检查的对象。若模块隐藏了某项资格，先记为未知。用户写一个恒真的同名函数，不能据此放宽所有权规则。

**反例**　假设约定「只要能写出 A → A × A，就证明 A 可复制」。把本页的 twice 传入，普通 Pre-Pie 对任意小类型都能完成它。它没有检查真实资源。即使改成线性箭头，还要说明两个输出是否真是输入的副本，权限由谁认证。

## 13. 公理一定要加进 Kernel 吗？

先练习一个没有资源的版本。有人给了一个操作 f，并且保证 f 做两次和做一次相同。能否证明做三次也等于做一次？

**冻结写法**　直接把保证写成形参 law。

```racket
(: three (Π ([A : U] [f : (→ A A)]
             [law : (Π ([z : A]) (Id A (f (f z)) (f z)))]
             [x : A])
           (Id A (f (f (f x))) (f x))))
(define (three A f law x)
  (J (law x)
     (y p (Id A (f (f (f x))) y))
     (law (f x))))
```

把 `law (f x)` 写在左边，`law x` 写在右边，得到 f³x = f²x = fx。J 固定左端 f³x，用第二段等式把第一段的右端搬到 fx。

**自己提供一个模型**　取恒等函数。此时两次应用和一次应用都归约为 z。

```racket
(: once (→ Word Word))
(define (once z) z)
(: once-law (Π ([z : Word]) (Id Word (once (once z)) (once z))))
(define (once-law z) (refl Word z))
(: demo (Π ([x : Word]) (Id Word (once (once (once x))) (once x))))
(define demo (three Word once once-law))
```

客户端 three 的证明与具体实现分离了。换一个 f，提供对应的 law 即可。多项假设可以打包成依赖记录，参看 [具名记录示例](../../research/experiments/pre-pie-surface/examples/records.rkt)。全局公理会让后续定义无条件依赖一个事实，这里只证明了带前提的定理。

## 14. 如果用这个办法定义 Box，哪条规律容易漏掉？

**设计草图**　假设有两个空盒 b、c，二者布局相同。用 i、j 记录抽象身份，只在证明里观察它们。

```text
初态    空盒 bᵢ，空盒 cⱼ，载荷 x
操作    put(bᵢ, x)，然后 take
实现甲  返回 (bᵢ, x)，保留 cⱼ
实现乙  返回 (cⱼ, x)，保留 bᵢ
```

两个实现都读回 x，甚至都留下了两个空盒。若契约承诺归还原盒且不影响旁边的 c，则乙失败。若用户不能观察身份，还要区分模型内部的不变量与客户端真正能区分的行为。

再问一次，若客户在 put 之后重用旧的 b 呢？即使实现甲满足往返定律，也得由线性规则或显式状态转移模型阻止旧所有者再次使用。这是两项独立的验收。

## 15. Box 是否隐含了 Heap？

**设计草图**　固定一块已有位置就能演示 put 和 take。加入创建与回收后，再试着把分配器状态 H 从 Box 客户端的视野中移到 Storage 程序里。

```text
Box 客户端                 Storage 中的一种翻译（先走成功分支）
b = ebox()                 (h₁, b) = alloc(h₀)
u = put(b, x)              u = put(b, x)
(b′, y) = take(u)          (b′, y) = take(u)
debox(b′)                  h₂ = free(h₁, b′)
return y                   return (h₂, y)
```

逐行追踪 h₀、h₁、h₂，每个状态只交出去一次。Heap 可以是用户用 Storage 写的库。这个解释没有声称现有后端维护着单个全局堆。

**最后一道反例**　若 h₀ 容量为零，右边第一行怎样继续？分配失败时要交还什么？如果左边没有失败分支，就得说明容量前提或宿主保证。擅自新增可见失败会改变原客户端的契约。

这正是 [Pre-Pie #46](https://github.com/NoahStoryM/pre-pie/issues/46) 与 [Pre-Racket #191](https://github.com/NoahStoryM/pre-racket/issues/191) 准备研究的问题。读到这里，可以回到 [第一篇](README.md) 的签名，把每个参数依次读成「实现者欠客户端的哪一份证据」。
