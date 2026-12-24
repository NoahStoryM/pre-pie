# 冻结基线：Σ、固定长度 List、记录与 Null

范围：#55 Checked Core / #56 依赖记录已验收的研究分支材料。
没有改正式 Kernel、语义规则或表层原型。输入哈希见
input-sha256.txt。ctp 只提供验收，不决定数学构造。
下面按当前**实际可运行**或**尚未支持**区分。

## 1. 普通数学 Null 与产品

[singleton.pp](singleton.pp) 是冻结旧语言的独立完整源程序。
Null 取一个明确闭合的普通可居留小类型 A 及 a:A，再定义
`Σ(x:A).Id A a x`。Null 的标准值是 `(pack a refl)`。
依赖消去由一次 split 和 J 派生，证明逐点收缩
`Π(p:Null).Id Null null p`，消去 β、向大目标 U 的消去亦通过。
仅有命题等同：中立 p 的 `refl : Id Null null p` 明确拒绝。
不是一个新增的 Null 原语、任意记录 η、证明无关性或函数外延性。

用这个 Null 作为固定长度异构产品末尾：

```racket
(: List2 U)
(define List2 (Sigma ([x : Word] [y : Word]) Null))
```

当前 stock Pair Word Word 只是单层 Sigma；List2 有额外 Null 尾。
两者可经普通 split/pack 转换，两个逐点 Id roundtrip 证明
实际通过（List2 的回程必须用 unit contraction/elim）。
把两者直接视为相同类型则实际拒绝。没有将同构变成新换算规则。
这里是**固定长度**异构列表，不是任意长度的归纳 List。

真正依赖的列表
`(Sigma ([T : U] [x : T] [p : (Id T x x)]) Null)`
可形成、构造、依赖投影；但不能标注自身 : U，因为其 formation
为 large。只用非依赖的 Pair 无法直接表达后续字段类型依赖前项。
未来宇宙层级另议，本轮不扩核。

## 2. 当前表层的精确限制

[surface.rkt](surface.rkt) 使用实际 #lang pre-pie 原型。已通过
21 条数学声明、4 个 record schema：

- 零 Π、零 λ、零实参分组、零参数 define 当前已经通过
  #lang 降低为空折叠；旧 .pp 对零 Π/Σ 都拒绝。
- #lang 的零 Σ 仍报 nonempty Sigma required。
  候选后续统一 `(Σ () T) = T` 是表层的空折叠原则，
  不是新 Kernel 类型形成规则。若空记录选 Null，则正好是
  `Σ().Null`，而不是所有空 Σ 都应强行变 Null。
- 现有空记录拒绝。单字段 record 退化为裸字段类型，
  多字段是最后一字段作为末尾、不带 Null 的嵌套 Sigma。
  因此未来统一所有记录有 Null 尾在定义相等意义上**确实迁移**了
  旧表示，需保留旧基线、迁移样例、明确抽象屏障。
- 双记录形状相同而字段标签不同，当前可以直接交换；标签没有授予
  数学上的名义类型身份。单开一层 nominal/opaque 抽象更合适，
  已有 define-opaque 类型 alias 不接受未经授权转换。
- 具名构造允许按任意列出顺序但按 telescope 声明顺序检查，
  缺失/错类型拒绝。以后字段不能被先前字段引用，前向字段引用
  拒绝。真正 Racket/数学词法卫生与内层值遮蔽有计算证据。
- 旧内建 split-record 只支持二字段；1、3字段明确为表层不足。
  三字段可用上一轮 #56 卫生宏派生，不为此增加 Kernel 规则。
- 普通公开 refl 只接受小载体；大载体 Id 是旧 stock 检查式
  可支持的数学能力，不暗示表层 refl 已普遍支持。大目标
  elimination 本身可用。

## 3. 公平的表示代价小样例

[representation-cost.rkt](representation-cost.rkt) 用同一个
冻结 checker、相同 Null 普通定义前导、同一输入和六次独立投影
的 refl 计算证据，比较旧裸末字段与 Null 尾；对每例二分得到
最小 stock normalizer budget ticks，阈值-1 明确 no-judgment，
证明正常形为 refl。并列实际结果：

| 字段 | 旧裸末字段 | 统一 Null 尾 |
|---|---:|---:|
| Word 1 | 296 | 592 |
| Word 2 | 519 | 881 |
| Word 4 | 1255 | 1753 |
| Word 8 | 3903 | 4673 |
| 依赖3字段：T/U、x/T、Id T x x | 1921 | 2533 |

宽0在旧 record 中不存在，不能伪造一个旧代价；普通 Null 本身
已实际构造/消去。相同操作的结果并不表示两侧类型定义相等，
也不意味着未来优化仍有同样开销。这些是有限基线，不是性能定理、
机器布局、资源擦除或通用 List 复杂度结论。

## 4. 复跑

从工作根，Racket9.3 在 PATH，给上游 #56 surface 根和 #55 evidence 根：

```sh
python3 path/to/check.py <frozen-surface-repo> <frozen-evidence-repo>
racket path/to/representation-cost.rkt <frozen-surface-repo>
```

两份正例、14个分类负例，共16次实际入口实例化/检查；另
singleton.pp 17条数学声明由 #55 producer 自动导出、
独立 verifier 检查、普通旧 core/types 逐字差分一致。
拒绝不是预算耗尽。详见 check.log、checked-singleton.log、cost.log。
