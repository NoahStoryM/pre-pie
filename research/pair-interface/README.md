# 普通积与依赖积：显式一等函数隔离实验

固定正式基线：`a8d3d7b4294dfbc290b9b61ee85aa588fcf9f7a5`（2026-12-25）。维护者最新命名为 `cons*/car*/cdr*`，不保留先前的 `pair/1st/2nd` 实验别名。本目录只包含研究补丁、程序与验证；正式 Base、Kernel、正规化器、Checked Core 和历史证据未改变。

## 数学接口

```racket
(: cons* (Π ([A : U] [a : A] [F : (→ A U)] [b : (F a)])
            (Σ ([x : A]) (F x))))
(: car* (Π ([A : U] [F : (→ A U)] [p : (Σ ([x : A]) (F x))]) A))
(: cdr* (Π ([A : U] [F : (→ A U)] [p : (Σ ([x : A]) (F x))])
           (F (car* A F p))))

(: cons (Π ([A : U] [a : A] [B : U] [b : B]) (Pair A B)))
(: car (Π ([A : U] [B : U] [p : (Pair A B)]) A))
(: cdr (Π ([A : U] [B : U] [p : (Pair A B)]) B))
```

定义：`cons*` 使用期待类型驱动的 `pack`；`car*/cdr*` 使用已有 `split` 及明确 motive。普通三式把 B 变成常值类型族。六者都作为普通透明、经检查的绑定导出；没有按实参数量或类型分派，也没有隐式类型推断。以下是语义等式，不是新增 Kernel 规则：

```racket
(cons A a B b)  ≡ (cons* A a (λ (_) B) b)
(car A B p)     ≡ (car* A (λ (_) B) p)
(cdr A B p)     ≡ (cdr* A (λ (_) B) p)
```

四投影 β 例及反例明确区分定义相等与命题相等；不新增 Σ η、公理、宇宙或隐式参数。中立项上的四个新/旧投影等式亦由 Sol 独立使用 refl 检验。

## 使用限制与待裁决点

`A : U` 与 `B : U` 限制为小类型；`F : (→ A U)` 这个函数类型本身可大，但族的每个返回类型必须属于 U。当前 U 不是自身的元素。例如 `(Σ ([T : U]) T)` 和 `(Pair Word U)` 可以存在、构造和消去，却不能量化为六个函数的任意类型参数。不要以新语法牺牲大 Σ 表达能力。

保持 `pack/split`。研究补丁另外把旧 unary projection 降解入口公开为明确的检查式 `project-first/project-second`；原 raw/kernel `car/cdr` 与内部 record/get/match 降解保持不变。因此这两个候选是迁移便利，而不是普通一等函数或数学原语。备选：不公开这些名字，使用显式 split、record accessor 或类型特定的透明普通函数：

```racket
(define (large-first [p : (Σ ([T : U]) T)]) : U
  (split p (z U) ((T a) T)))
(define (large-second [p : (Σ ([T : U]) T)]) : (large-first p)
  (split p (z (large-first z)) ((T a) a)))
```

旧 `(car p)`、`(cdr p)` 不再是新一等函数的投影调用：`(car A)` 本身是合法部分应用，不应再按数量重载。是否公开两种检查式投影是本次唯一保留的接口裁决点；现有 pack/split 总能表达具体大小类型的合法构造与消去。

## List 的抽象屏障

原 list/list* 展开维持，不强行把所有大小的构造包进小宇宙函数。原生卫生宏展开后识别已有变量；后续类型中同身份引用形成具名类型族，一般表达式产生匿名常值族，以局部类型表达式为准，而非其运行归约结果。重复变量顺序遮蔽；自动注入 Null 不参与抽象。小类型下通过 refl 验证与 cons/cons* 的定义相等，包括普通、依赖、重复绑定、固定 Null 尾与宏生成变量。旧 raw 核心语法和历史原件不变。

## 复现

从包含本研究目录的 Git checkout 运行：

```sh
python3 research/pair-interface/run.py --racket racket
```

runner 将当前基线复制到临时目录，先检查并应用 `surface.patch`，然后分别在普通检查和启用独立重检时执行正反例；仅在临时副本内迁移列明的历史 math/tutorial/constructor 用例。原 repo 文件不被修改。还运行 stock CLI 测试。完整 Racket9.3 CI 和正式迁移仍是后续门槛，并非已验收生产变更。当前独立结果使用 Racket CS8.16；本机最小发行版缺少 rackunit/raco test，未冒称 core-test 全套已运行。

研究复审：
- Astra 原型的星号版本：52正 forms、21种反例，两种模式均通过；三个实际文件正例的独立 checked-source closure counts 9/9/11。
- Sol 独立数学与交叉复审：通用四 β、中立项旧/新投影定义相等、大小反例、部分应用/高阶、macro anchors、大小 record/match、跨模块重导出；18独立负例均拒绝。
- 全新上下文独立实现复审：三层重命名/重导出、局部六操作遮蔽、固定与顺序遮蔽、旧三名字拒绝，9反例。纯无数学声明的重导出模块仍存在历史限制，已对照基线复现，不是此改动引入。
- 主分支仍为固定正式基线；研究草稿，不合并、不开新数学原语、不发版。
