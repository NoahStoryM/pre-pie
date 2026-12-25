# match、list* 与透明局部命名：隔离研究

固定正式基线 a8d3d7b4294dfbc290b9b61ee85aa588fcf9f7a5；关联 #65、#67、PreRacket #186。独立于积接口正式草稿 #73 和模块系统研究。本目录只有实验补丁、例子及回放程序，不修改正式实现与可信数学核心。

## 推荐的分工

1. 对非空 irrefutable match，原生卫生宏先展开 scrutinee，展开结果是已有变量 p 时，在返回类型 B 中按**绑定身份**抽象 p；一般表达式（包括用户显式 ann）形成匿名常值族。模式字段的绑定仅进入分支，不进入 B。与 list* 共享此原则，不按求值后的相等或文本拼写判断。保留底层 split 的显式 motive。
2. 只要求变量并非数学必要；普通表达式常值结果本来就能直接匹配，推荐 TR 式语法允许一般表达式。它也是重要逃生口，例如透明全局值通过 ann 固定在外层，而不是强制在任意新的 whole 上形成返回类型。
3. 取消公开 #:motive **不等于原文本兼容**。旧全称族 C(z) 可同时引用外部 p；新 match p 自动抽象全部 p。一般替换：令 q fresh、S 已显式可表达，先使用普通 typed λ（或 ann）构建抽象，再应用于原 e：

~~~racket
((λ ([q : S]) : C[q/z]
   (match q : C[q/z] [pattern branch]))
 e)
~~~

这不是新增规则。初始 Γ,z:S 下形成的 motive，在 fresh q 下重新检查；z 旧只绑定在 C，分支不被捕获。β 后对应原 split，不需要假设函数或记录 η。真实 frozen reference 的四个选择性依赖/大Σ/一般 List 例用 refl 验证旧/新定义相等。保留 split 可直接表示所有原有数学消去。有限 Base 形状适配器并非对任意语法自动推导 S/Result，不能保证所有旧源码只改一行。

## 透明 let 是独立裁决

实验只提供一个**显式、非递归 typed binding + 显式返回类型**：

~~~racket
(define (from-expression [w : Word]) : (= Word w w)
  (let ([q : Marked (mark-word w (refl Word w))])
    : (= (marked-A q) (marked-x q) (marked-x q))
    (match q [(marked A x proof) proof])))
~~~

RHS/type 在外层；q 的唯一绑定身份在 B/body 编译 match/list* 之后才消除（不是直接文本替换原 AST）。用经过 checking 的 ann e A 代入已解析 q，然后发射普通 dummy application，迫使 RHS 即使完全未引用也检查：

~~~racket
((ann (λ (unused) body′) (→ A B′)) (ann e A))
~~~

unused fresh，body′/B′ 是已解析身份的捕获避免代换，应用仍由原 Kernel checker 和独立重检器检查；opaque 不透明，不是假设 q=e 可用于任意抽象 motive。dummy App β 归约后是 transparent local definition 的语义，不意味源级 λ 可以直接专门化以实参类型检查抽象本体。

正反例的区分：

~~~racket
(define (transparent [x : Word]) : Word
  (let ([T : U Word]) : T x))
;; 以下普通抽象 λ 必须拒绝（不是 let）:
(define (bad [x : Word]) : Word
  ((λ ([T : U]) : T x) Word))
~~~

旧 motive 迁移也能用 abstract typed λ，故不必为取消 #:motive 同时裁决 transparent let。一般多绑定、匿名 let binder、依赖 sequential let*、局部 define、推断型 let 均未实现/未裁决。不要因立即调用而改变普通 λ、ann 检查语义。

## 发现的真实反例和修复

- 外层 A:U，let 新 A : List A。raw type metadata 会捕获新名字 A；改为外层识别的 arity + 已解析 type。
- 显式 ann 的 List 类型宏曾被处理两次。保留原 ann 作为匿名锚判断，底层用 plain value + 已检查 shape 的 ann。
- let 的直接无标注 match，返回类型 B 宏曾被编译两次。先编译 B，直接匹配使用已解析内部结果；不扩大一般 expected-type 综合。四个一次宏测试分别覆盖 scrutinee、显式 ann、let List type、直接 let result。

独立复审还保留两个历史/限定边界：

- 零字段 List/record 匹配历史上不产生 split，只检查具体 B(p)。zero-legacy 正例与 zero-abstract-type 负例明确区分具体值和抽象类型形成。若维护者要强制零字段也形成任意 whole 的 Π motive，会形成源语义变更，须单独裁决。
- 多层 flat match 可用，递归嵌套 pattern 未支持。raw expected-type adapter 仍有限：外部 List metadata 穿越 let 可能需显式 ann；类型宏在旧 declared/result adapter 或嵌套 λ 的 raw codomain 可能重复展开（known-limit 实测拒绝）。不宣称所有宏恰好一次、任意类型综合或全程序编译等价。

## 独立验收

三位不同上下文的 GPT 代理分别实现、数学分析并审查，均使用 Racket CS8.16 与实际 Base/独立 Checked Core。发现上述真实回归后修复并重复运行，初始正反例和追加大类型、opaque、卫生、透明 RHS、选择性绑定等分别验证。冻结 master reference-equivalences 独立检查旧写法与 fresh typed λ 的 refl 等式；新正例包括透明 let 与抽象 λ 在选择性依赖上的 refl 等式。源码与可信 Kernel/normalizer/independent verifier 均未动。

运行（在含该研究目录的正式基线 checkout）：

~~~sh
python3 research/match-let-binding/run.py --racket racket
~~~

先在未经 patch 的临时副本跑原始对照，再应用研究 patch、跑 source/independent 两档正反例，最后仅在临时副本迁移现行教程 03-records 的 expression motive 并执行教程 runner。用户可阅读 positive.rkt、reference-equivalences.rkt、四个 once 测试及 negative_cases.py。9.3 正式 CI、正式迁移及所有未覆盖的历史表现仍是另外的门槛；不合并、不发布。
