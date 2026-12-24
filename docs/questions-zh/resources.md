# 从普通变量到线性盒子

[上一篇](subsets.md)将成员条件视为函数。数学条件是否就能决定变量使用几次？本页只有普通 Pre-Pie 数学定义是可运行代码；Storage、Heap、Box 和资源资格图均为设计讨论，不改变冻结的 Pre-Racket v0.5 参考实现。

## 11. 两个上下文等于两套名字吗？

**旧、新实测**

```racket
(: twice (Π ([A : U]) (→ A (Pair A A))))
(define (twice A x) (cons x x))
(: first (Π ([A : U] [B : U]) (→ A B A)))
(define (first A B x y) x)
```

twice 使用 x 两次，first 不使用 y，普通 Pre-Pie 允许。若 x 是盒子的独占所有权，重复变量可能制造两份所有权；若 y 必须归还，丢弃可能遗失义务。不是说两实际函数可以接收运行期 Box。

**设计草图：线性判断**

```text
Γ = n : i32        Δ = b : Box i32
Γ ; Δ ⊢ e : T
```

| 构造张量对的尝试 | 左侧 | 右侧 | 恰好一次规则 |
|---|---|---|---|
| (n+n, b) | n 可重用 | b | 允许 |
| (b, b) | b | 又要 b | 不能分第二份 |
| (n, n) | n | n | 遗留 b |

Γ 可共享；组合张量项时 Δ 按规则分给子项。仍可用同一词法环境记录绑定及约束，与 Lisp-2 按表达式位置查找函数/变量不同。恰好一次、仿射或其他数量结构另行裁决。

**数学解释**：笛卡尔积的对角映射和终对象给出复制/丢弃规律，一般幺半张量没有自动附带它们。普通 Pair 不推出线性 Copy；Null 可缩性亦不授权擦除零槽实体资源。目前 Box Word 两个 #lang 实际拒绝（unbound mathematical name）。

## 12. Copy 是类型的类型吗？

**设计草图**：固定静态类型描述符范围 D。

```text
HasCopy, HasReg : D → Prop
Copyable        = { A ∈ D | HasCopy(A) }
CopyReg         = { A ∈ D | HasCopy(A) ∧ HasReg(A) }
```

Prop 是说明用命题分类，不是新增宇宙，D 是否就是 U 需分析大小、表示和资源语义。对照 [Pre-Racket 资格讨论](https://github.com/NoahStoryM/pre-racket/issues/150#issuecomment-7866578823)，下表为候选说明，不保证最新 API：

| 候选描述 | 能走 Reg 协议 | 可有 Copy 资格 |
|---|---|---|
| 单槽普通数值 i32 | 是 | 是 |
| 可走协议的独占 Box | 是 | 否 |
| 两槽可复制结构 | 否 | 是 |

资格交集可作谓词交；Reg 条件与被检查对象 i32 不是同类元素。资格被模块隐藏应当未知。用户写恒真同名函数，不等于取得可信释放、复制、擦除许可。

**反例（数学推导，见 Q11 实际定义）**：若「存在 A→A×A 就证明 A 可复制」，twice 已对任意小类型构造之，却没检验实体资源身份。即便使用线性箭头，还须说明输出是否真正是输入副本、资格由何可信判断认证。描述性质与授予运行权限不同。

## 13. 公理一定要加进 Kernel 吗？

给 f:A→A 与 law 证明 f 做两次等于做一次，能否推出三次等于一次？

**旧、新实测**

```racket
(: three (Π ([A : U] [f : (→ A A)]
             [law : (Π ([z : A]) (Id A (f (f z)) (f z)))]
             [x : A])
           (Id A (f (f (f x))) (f x))))
(define (three A f law x)
  (J (law x) (y p (Id A (f (f (f x))) y)) (law (f x))))
```

**数学推导**：law(f x) 与 law x 串起，f³x=f²x=fx。J 固定左端 f³x，再沿第二段路径移动右端。这是给定 law 的定理，不是所有函数幂等的公理。

**旧、新实测：提供模型**

```racket
(: once (→ Word Word))
(define (once z) z)
(: once-law (Π ([z : Word]) (Id Word (once (once z)) (once z))))
(define (once-law z) (refl Word z))
(: demo (Π ([x : Word]) (Id Word (once (once (once x))) (once x))))
(define demo (three Word once once-law))
```

**新表层实测：SICP 封装**。把载体、操作、法律放入同一依赖结构，[base.rkt](examples/base.rkt) 实际复用 three：

```racket
(record idempotent
  ([A : U]
   [f : (-> A A)]
   [law : (Π ([z : A]) (= A (f (f z)) (f z)))])
  #:type-name Idempotent)
(define (three-record [p : Idempotent])
  : (Π ([x : (idempotent-A p)])
      (= (idempotent-A p)
         ((idempotent-f p) ((idempotent-f p) ((idempotent-f p) x)))
         ((idempotent-f p) x)))
  (match p [(idempotent A f law) (three A f law)]))
```

普通大 Σ 合同、构造器与 checked split 派生。客户端不必处理嵌套投影；结果和证据仍经可信检查。记录同形不授予名义身份，数学同构不自动变机器同表示，模块还需不透明接口导出。资源契约可有类似分工，但本例不证明线性行为、不授予机器资格。

## 14. 如果用这个办法定义 Box，哪条规律容易漏掉？

**设计草图**：两个空盒 b、c 布局相同，以 i、j 记录抽象身份。

```text
初态    空盒 bᵢ，空盒 cⱼ，载荷 x
操作    put(bᵢ,x)，然后 take
实现甲  返回 (bᵢ,x)，保留 cⱼ
实现乙  返回 (cⱼ,x)，保留 bᵢ
```

两实现均读回 x，留下两个空盒。若契约要求归还原盒并保持旁边资源，乙失败。若身份不对客户可见，需分开内部不变量与客户端可观察行为。即便甲满足往返值律，也需所有权转移防止旧 b 重用；与值等式是独立验收。[Pre-Racket #187 研究](https://github.com/NoahStoryM/pre-racket/issues/187) 不能由此直觉宣称完整资源安全已证明。

## 15. Box 是否隐含了 Heap？

**设计草图（假设成功分支，未实现 Storage）**：固定已有位置可演示 put/take；加入创建释放，试把分配器状态 H 移入 Storage 编写的库。

```text
Box 客户端                 Storage 中的一种翻译
b = ebox()                 (h₁,b) = alloc(h₀)
u = put(b,x)               u = put(b,x)
(b′,y) = take(u)           (b′,y) = take(u)
debox(b′)                  h₂ = free(h₁,b′)
return y                   return (h₂,y)
```

这描述可能的屏障跟踪 h₀、h₁、h₂ 依次转交，不声称现行后端有单一全局堆，也未证明用户 Heap 一定正确重建 Box。

**最后一道反例**：h₀ 容量为零，alloc 怎么结束、必须交还何物？未说明失败条件的接口不能自动获得相同语义。长期倾向区分可预期的普通数据失败、发散、机器限制，不默认新增隐式 Trap；不改变冻结 v0.5 语义，不在本轮实施 Storage。对应 [Pre-Pie #46](https://github.com/NoahStoryM/pre-pie/issues/46)、[Pre-Racket #191](https://github.com/NoahStoryM/pre-racket/issues/191)、[总纲 #186](https://github.com/NoahStoryM/pre-racket/issues/186)。

回到 [第一篇](README.md)，每份签名要求实现者提交哪份证据、哪些运行性质尚不由数学判断推出，就清晰了。
