# Category / Opposite / Product 与投影函子（#52）

隔离研究，基于 #50 的两项验收和冻结 Pre-Pie 397a83b9。叠在 #50 的研究分支上只是复用已检查样例；没有改变正式 Kernel、surface 或 Base。#50 仍是草稿，不能自动合并。

## 先看数学使用体验

**倾向方案 A：** 用大 schema 表示范畴，用普通函数返回或接收范畴，定义直接组合。

```racket
;; 理想 Base 写法，未确定语法，也不是当前可执行文件。
(define C (PathEndCategory Selector TwoWord))
(define D (PathCategory Selector))
(define C-op (OppositeCategory C))
(define P (ProductCategory C D))
(: fst (Functor P C))
(define fst (product-projection-1 C D))
```

**倾向方案 B：** 具名记录/解构宏隐藏 Σ 反复展开，保留数学证据必须检查的语义。Category 整体是大 schema（不是 U 的居民），给定 C、D 后的 FunctorData 才是普通小类型。语法设计优先能实际展开并通过数学检查，尚不承诺 `Category` 已可作为普通透明类型别名，或 schema 可跨模块直接导出。

```racket
;; 候选表层；保留字段依赖、Setoid 观察关系与显式证明。
(struct Category
  ([Ob : U]
   [Arr : (→ Ob Ob U)]
   [Eq : ...]
   [id : ...]
   [compose : ...]
   [laws : ...]))
```

以下是真实旧 .pp 检查程序中的简洁片段（其余签名及依赖见实际源；不是独立程序）：

```racket
(define (CatO O H A B) (H B A))
(define (OpComp O H comp A B C g f) (comp C B A f g))
(define (Proj1Obj O1 O2 A) (car A))
(define (Proj2Obj O1 O2 A) (cdr A))
```

产品态射为两分量，等价证据也逐分量打包。反范畴颠倒端点与复合顺序，结合律方向反转须使用原 Setoid 的 symmetry 证明；不能假设定义相等。完整代码 [opposite.pp](opposite.pp)、[product.pp](product.pp)，大合同上的普通函数使用嵌套 split 一次解构：[category-constructors.pp](category-constructors.pp)。两个投影函子 [product-functors.pp](product-functors.pp) 在给定源/目标具体字段后证明 respect、identity、compose。

## 实际验收，不假设新原语

Racket CS 9.3。两组独立运行命令从 repo 根执行：

```sh
raco test research/experiments/ctp-constructors/check.rkt
racket research/experiments/ctp-constructors/independent-check.rkt
```

- 第一组将既有 category.pp、#50 混合范畴及纯路径部分与本目录普通定义拼接，共 **103 条声明**，6 个额外负例（7 RackUnit checks）。含原本86、13条积投影函子/实例、1条 FunctorBetween、3条两独立非交换因子实例；实际全部通过。错误组件、方向、不同路径证据关系、非法大类型和两因子错序拒绝。
- 第二组以86声明基线，追加4个独立正例（组合 Opposite(Product C D) 的中性 C/D 大合同、带异端点的反向箭头、另一对象类型 Word、开放路径 p/q 在产品第二分量的保留），真实90通过；6负例拒绝（错端点/大类型/观察关系≠包Id/错顺序）而非预算耗尽。
- Astra 独立复算86声明（最低观测接受预算 1,666,446 ticks，不承诺时间），另89声明独立双非交换因子（混合 Selector 与 EndCategory Null）通过 10M，两个因子分别算到 (x,x) 和 (y,y)，因此不是平凡第二因子。Terra 独立实际复跑86、90、99，检查 Proj1Flip、Proj2Path 及 FunctorData:U。
- 仅复用普通 ΠΣId、原 Setoid 合同及路径范畴，不含额外公理、UIP、函数外延性、记录 η 或证明无关性。固定 Word 没有居民/算术，不把两个开放符号区别冒充内部不等证明。
- **大小的实证：** 给定两具体范畴，可用小 Σ 形成 FunctorData；FunctorBetween 可接两个显式大 Category 合同并返回 U。进一步对完全中性 K,L 由 ProductCategory K L 的公共投影直接给 BundledProj1/2 的构造尝试 100M 预算耗尽，未得到判断。故本轮通用投影函子只在显式字段级建立，不宣称这一任意中性封装桥梁已完成。重复投影的一种包装构造同样耗尽，单次依赖 split 后通过；性能与数学能力要分开。

## NaturalTransformation：已验证与下一步

既有表层真实可执行例（独立实际复跑）：

```racket
;; 节选：源程序在 pre-pie-surface/examples/ctp/endomorphisms.rkt
;; 使用已经定义的 flip-transformation, conjugate-arrow, composeE。
(: alpha (-> EArr EArr))
(define (alpha f)
  (composeE (conjugate-arrow f)
            (get FlipTransformation flip-transformation component)))
```

F=id，G=flip 共轭，α 组件 flipE；自然性由 flip involution、congruence 证明，α(id) 和 α(dup) 已实际检查。此处公开 #lang refl 为透明函数；新 .pp 示例中的 refl 是旧入口检查式，不混用。新反例独立拒绝错误交换方块的 refl 与类型错的组件。

候选体验（未实现这份语法）：

```racket
(: α (NaturalTransformation F G))
(define α (make-natural-transformation F G components naturality))
(α f)       ; 派生 G(f) ∘ α_A
(α (id A))  ; 通过自然性及单位律，逐点得到组件
```

下一步比较：任意函子组合、真正中性大合同链接、积的泛性质（投影/配对及适当的逐点唯一性）、双反范畴等价及普通 Nat 封装。当前只验证通用范畴构造、给定字段的投影函子及已有具体自然变换，**不声称完整通用函子范畴、自然变换库或积泛性质已证明**。也不把双 Opposite 直接当整个记录的定义相等。

## 抽象屏障和建议

显式 tuple/telescope 目前重复传递全套 C/D（包括 law 参数）只是实验工程写法；数学上的 H/E/Unit/Comp 只依赖必要数据，ProdLaws 才需要两侧法律。尽量区分操作数据与定律，后续以共享字段/卫生 schema 和一次解构减少人为 proof threading 与归约；不要以资源资格或自动证明擦除来消掉合法依赖。保持 core 检查、源 elaborator 与用户 Base 便利分别承担职责。没有启动生产重构、Storage 或新公理。
