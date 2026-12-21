# 第一项扩展候选：依赖对，不增加第二套积

设计草案，不改变首版。与 [#3](https://github.com/NoahStoryM/pre-pie/issues/3) 配套。

**Σ 形成、构造、消去。** 在 Γ,x:A 中形成 B，Σ 与 Π 一样按分量取最大形成级别。pack a b 要求 a:A、b:B[a/x]。候选为依赖 split：对 p:Σx:A.B，若 motive C 在 z:Σx:A.B 下形成，branch 在 x:A,y:B 下检查为 C[pack x y/z]，结果为 C[p/z]；仅对 pack 规定 β。Pair A B 是鲜绑定的非依赖 Σ，cons 是 pack 的书写形式。car 用常量 motive A；cdr 用 motive B[car z/x]，分支满足类型只需 car(pack x y) 的 β，不需要 η。复用 Four 作为迁移回归。

两个取舍：对象语言 motive 若只接受 `Σ…→U`，只能表达小结果；要投影 `Σ(A:U).A` 的类型字段，必须使用形成判断层的 motive（或特设投影），不能假设对象层可量化所有大类型。只有原生 car/cdr 且没有 η 时，`pack (car p) (cdr p)` 对中立 p 不等于 p；不能凭两个投影推出任意依赖消去。用 Π 的 Church 编码对虽可模拟部分小数据用例，但编码量化 U，自己属于大形成，不能替换仍应居于 U 的小 Pair。比较 [Martin-Löf 原始规则](https://archive-pml.github.io/martin-lof/pdfs/An-Intuitionistic-Theory-of-Types-Predicative-Part-1975.pdf)、[Pie](https://docs.racket-lang.org/pie/) 和 [Agda Σ](https://agda.readthedocs.io/en/stable/language/built-ins.html)。

**随后是 Id。** 以 refl 引入、J 消去，只对 refl 计算。transport、sym、trans、cong 可定义。若上下文有 p:Id A a b，可显式把 F a 的元素 transport 到 F b；不因此把 a 与 b 加入核心转换。中立 p 上的 J 可停住。不默认 η、K/UIP、函数外延或等式反射。

**Refine 与量词。** Σ 能表达显式携证值却不会自动给出子类型、证明无关或擦除。Σ(n:Nat).Fin(n) 的第二字段有可观察数据；单例证据可证明唯一也不等于编译相关性已解决。可另比 Σ 加 squash/受限消去，再明确 elaborator 插入证据和忘却到 A 的规则。索引成员证明可擦除，参与访问的索引不一定可擦除；一个槽的 Box 不因此 Copy。∀ 在构造性解释下可看作 Π；允许提取见证的 ∃ 可看作 Σ，仅主张存在且不让程序提取则另需截断或受限消去。参见 [F* 精化](https://fstar-lang.org/tutorial/book/part2/part2_universes.html) 和 [Agda 擦除](https://agda.readthedocs.io/en/stable/language/runtime-irrelevance.html)。

**宇宙门槛。** 首版已可表达 `Π(A:U).A→A` 和 Twice。扩展后 Package=Σ(A:U).A 可形成大类型并接受 pack Word w，但不能把 Package 送入 F:U→U。仅当真实程序要把这样的类型作为可量化、可复用的一等代码，才比较 U₁ 或级别多态；能显式使用固定大类型不是这一需求。参考 [Agda 层级](https://agda.readthedocs.io/en/latest/language/universe-levels.html)。

建议顺序：首版证明义务记录 → 隔离 Σ/依赖消去，替代 Pair → 再独立验证 Id/J → 有真实使用后比较 Refine、截断与擦除。暂不实施、也不以构造参数数量衡量核心大小。
