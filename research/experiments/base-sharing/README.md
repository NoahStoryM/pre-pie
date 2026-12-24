# Base 表达实验：共享依赖字段与复用定律

研究用隔离模块，沿用 #54 的冻结数学核心和既有 #lang pre-pie
表层原型。**ctp 是数学表达能力验收集，不是移植目标。**
本实验没有修改语言实现，也没有引入新原语、η、外延性、
证明无关性、特设范畴规则或宇宙层级。

## 程序员先看这里

[quickstart.rkt](quickstart.rkt) 是可独立运行的完整程序，核心使用部分：

```racket
(record Marked
  ([A : U]
   [x : A]
   [proof : (Id A x x)]))

(: Self (-> (Record Marked) U))
(define (Self p)
  (Id (get Marked p A) (get Marked p x) (get Marked p x)))

(: certificate (Pi ([p : (Record Marked)]) (Self p)))
(define (certificate p)
  (unpack3 Marked p (A x proof) Self proof))
```

前面的 `unpack3` 是样例里普通的 Racket 卫生宏，不是新的表层原语。
它把整个包的两层 Sigma 仅解构一次，给程序员可以直接使用的局部名称。
第三字段的类型同时依赖前两个字段，既不凭空添加转换，也不把对象
投影定义相等误当作记录 η。具名构造中的 `[x x]` 左侧是字段标签，
右侧是调用者的词法变量，已实际验证：

```racket
(: example (Pi ([x : Word]) (Id Word x x)))
(define (example x)
  (certificate
    (make-record/named Marked [x x] [A Word] [proof (refl Word x)])))
```

**仍须给 motive**：这里只写一次正常数学定义 `Self`，宏负责把它正确
应用到外层包和 `(pack a tail)` 重建的内层中立包。

```racket
(define-syntax-rule (unpack3 schema p (a b c) M body)
  (split (ann p (Record schema)) (whole (M whole))
    ((a rest)
      (split rest (tail (M (ann (pack a tail) (Record schema))))
        ((b c) body)))))
```

给定 `M : (-> (Record schema) U)`，外层返回 `M p`；内层固定第一
字段 a 后返回 `M (pack a tail)`。最内层 branch 按 Sigma β 在真正的
构造项上检查。此宏仅消除 branch 中重复投影；M 自身可能投影，归约器
仍可重复展开。因此没有把源码共享或 binder 数量当成运行时间保证。

## 另两个普通数学用例

- [shared-records.rkt](shared-records.rkt) 用相同宏处理 `Idempotent`
  与 `Marked` 两种不同 schema。在中立输入上复用依赖字段；另一个
  固定 motive 的 `with3/fixed` 对大小结果类型都可用。实际检查
  具名字段重排、构造计算、引入的 `ignored` 与 `rest` 不捕获同名
  调用者变量。小 `Triple` 重建在中立项上不是定义相等，然而经
  dependent split 可以证明逐点 Id 路径（`repack-path`）。
- [associative.rkt](associative.rkt) 是独立的普通代数结构验收，不是
  特设 Category 算法。操作和定律分离：

```racket
(: reverse-op (Pi ([A : U]) (-> (-> A A A) A A A)))
(define (reverse-op A op x y) (op y x))

(: reverse-assoc (Pi ([A : U] [op : (-> A A A)])
                     (-> (Assoc A op) (Assoc A (reverse-op A op)))))
(define (reverse-assoc A op law x y z)
  (symmetric A (op (op z y) x) (op z (op y x)) (law z y x)))
```

`Assoc` 是普通小类型族。只有第二项需要原证明。泛型
`opposite : Semigroup -> Semigroup` 一次解构并重用原结合律，
未假设交换律。用二元组矩形带实例 `(x,y)·(u,v)=(x,v)`，
原顺序和反序的计算证据分别得到 `(x,v)` 和 `(u,y)`；
两个开放 Word 符号不是内部可判定不等式，不声称已经证明不等。

## 真实模块边界与尚未实现的语法

[client.rkt](client.rkt) 原生 require/rename-in + imports 从
shared-records.rkt 复用已经检查的 `dup-structure`、`shared-law`
和数学项。客户端不必知晓嵌套 Sigma 形状即可调用 theorem，确实
实例化成功。它没有导出 schema 或额外构造器，也不意味着获得
不透明生成式类型。负例 `schema-export.rkt` 明确说明现有 record
模板不构成可 provide 的 Racket 绑定；数学项导入与 schema 导入
不可混为一谈。

将通用多字段具名拆包写入现有 surface 的候选设计（未实现）：

```racket
(split-record Marked p ([A A] [x x] [proof proof])
  (q (Self q)) proof)
```

目前内建 split-record 只支持两字段；上面只是候选语法。
通用任意长度可以由 schema/telescope 递归产生 split 和逐层 motive，
不应增加 Kernel 构造，也不强求所有 motive 都是 U 中的类型族。
对**依赖且大值** motive 仍需要保留显式句法中的绑定/代换，
此实验小值族宏并未覆盖它。固定大值结果的宏已运行。
是否推断省略 motive 是独立 elaborator 决策；当前不新增推断规则。

## 三类边界，不能混淆

| 最小用例 | 实际结果 | 分类 |
| --- | --- | --- |
| large-as-small | large type is not an inhabitant of U | 数学大小边界。含 A : U 的包可形成大类型并受检查，但不能把它标为 U 的居民；未来宇宙议题，不为了验收新增。 |
| eta-is-not-beta | type mismatch | 数学定义相等不足以用 refl 证明中立记录重建；正例 repack-path 展示显式命题证明，不加 η。 |
| wrong-law | type mismatch | 数学证明方向错误；用 J 派生 symmetry 修正，而非新增规则。 |
| builtin-three-fields | split-record currently requires two fields | 表层语法不足，已有 split 和卫生宏可派生。 |
| schema-export | provided identifier is not defined or required | 模块/schema 表层边界；普通数学项可查验跨模块调用。 |
| macro-wrong-body | type mismatch | 宏展开仍须数学检查，不能把 Word 当函数返回。 |

#54 的任意中立 Category 包直接投影 100M 预算耗尽，则属于目前
实现性能/待判断，并非上述任何数学拒绝。这个小例不声称解决
该压力测试，不把有限运行等同于正规化语义证明。
共享数据与定律是 Base 层通用习惯；性能测量和 normalization
实验另行进行。

## 复跑

Racket CS 9.3，仓库根目录（实验可位于任意目录）：

```sh
python3 path/to/base-record-sharing/check.py .
```

`RACKET=/path/to/racket` 可选择已安装解释器。通过的是实际
`racket` 模块实例化，不是仅宏展开或 raco make。
实测四份正例、六份逐项诊断负例，共 10 项；
正例共 31 条显式数学声明与 5 个 schema 形成检查（源文件计数，
不含自动内部 prelude 以及跨模块依赖重复重检）。全部通过，
不同进程耗时仅为环境观测，非性能基准。不改变 #45/#48/#50/#53/#54
草稿状态和正式源码。

### Independent review

Neon independently instantiated all original four positive and six negative
modules at the frozen surface entry point. The additional `indexed.rkt`
example uses a distinct dependent record `[A : U] [x : A] [F : A → U]`
and produces a function of type `F x → F x` using the same ordinary macro
scheme. Its variant `negative/indexed-wrong-body.rkt` attempts to return
`x : A` instead and is rejected by core checking; no extra primitive is
involved. These two cases extend the runner to five positive and seven
negative module instantiations. The macro performs source-level sharing;
it is not a claim about performance on arbitrary record arities or
dependent large-valued motives.
