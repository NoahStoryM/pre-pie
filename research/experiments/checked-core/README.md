# Checked Core 独立重检：隔离实验（#51）

状态：研究候选，非生产 Kernel，未扩充 Π、Σ、Id 或数学等式。固定旧 master 397a83b9；Racket CS 9.3。对应 #49/#50 的架构审计。

## 先看程序员体验

下面是**已执行的旧 .pp 程序**，不是新增公共语法：

```racket
(: id-at-word (-> Word Word))
(define id-at-word
  ((ann (lambda (A x) x) (Pi ([A : U] [x : A]) A))
   Word))
```

现有源入口将其检查并化为恒等函数。如果仅保留擦除后的 λ-headed core application，重检器不能凭裸 λ 自行综合类型。因而实验给中间项保留必要的类型见证，再独立检查并擦除（不是新增数学原语）。未来用户无需关心内部证据形状；Base 的公共数学写法保持冻结。

## 两个抽象屏障

- `verify-signature` 逐条检查声明的形成和 body，随后才将其加入签名；透明定义可揭示，opaque 仍先检查但对外仅给类型/身份。
- `verify-term` 在已验证签名下，以 oldest-first 类型列表形成上下文，复查期望类型、Term 和必要的 Ann 证据；产生封装的 checked-term（绑定签名与上下文）。`checked-term-normal-form` 只接受该封装，拒绝裸 core。提取原始项/类型仅得到普通数据，并不授予新的可信身份。

判断形式：

- Σ; Γ ⊢ a ⇑ form_s ⇒ A
- Σ; Γ ⊢ e ⇑ A ⇒ t
- Σ; Γ ⊢ e ⇓ A ⇒ t

其中 A 与 t 是去 Ann 的 scoped AST，Σ 表示已复核签名（非依赖对符号在这一段的用途），s∈{small,large}。实现用现有 core 的 de Bruijn 表示与冻结 normalizer（shift/instantiate/convertible），但 **重检不调用旧 source elaborator**。Ann 是候选证据，只在综合时先形成类型、再检查子项；不让 β 丢掉未经检查的参数。Pi、Sigma、Id、split、J 按冻结数学规则，motive/branch 在各自上下文检查，不引入额外等式。复用弱头归约与转换是明确的共享可信依赖，不算第二套完整验证内核。

## 两种表示及待验证取舍

本次选择显式 Ann 的小切片，减少重复注解；优点是普通有类型的子项可以重新检查并擦除，不必携带每个节点完整的类型推导。完整 typed IR 或证书/推导 tree 是另一种可能（明确期望类型、减少重新综合、可独立验证），尚未比较生产成本。不能用 core->datum 打印后重读源代替重检，也不能把旧类型检查成功、宏 metadata 或 host 对象的相等当作新的数学权威。

独立复审发现源输入中宿主表示的相等语义与数学相等必须分开处理。已对隔离候选采用普通、精确构造节点的防御性检查和重建（包括变量/Word/Refl），严格校验字段、预算、作用域及签名身份；只将 canonical AST 存入 checked 对象、签名和上下文。此次复跑只覆盖常规合法/非法数据，**未证明任意不可信宿主对象或代码的安全性，也不提供沙箱或跨模块身份认证**。显示名字只是诊断元数据，同一签名以 symbol identity 识别且须规范名；不能用这个原型推导可持久化 seal 或跨签名 import authenticity。

## 实测

从本目录或仓库根执行文件路径：

```sh
racket research/experiments/checked-core/check.rkt
racket research/experiments/checked-core/independent-check.rkt
```

Astra 46 项（旧41+5常规规范化测试）；Terra 30 项独立测试；Dot 与 Terra 对最终文件复跑都退出0。7 个代表性输入由新/旧入口产生完全相同的 core term/type，包括：

- λ-headed dependent application 与 binder 内 dependent Ann；
- 带大域的 Σ pack，含嵌套投影 motive 的 split；
- J β 与两绑定的 dependent transport。

反例包含错误上下文、非精确索引、越界、伪/前向/重复 Global、同名不同 seal、错误 Ann、未用坏参数、opaque body/错误 reveal、非法 U:U、split/J 作用域和 false refl。预算不足独立异常、后续足额可再试。裸擦除项缺综合证据时，本候选拒绝是**证据不足**，不是证明数学上不可类型化。

最小验证不等于一般健全性/完备性定理；纸面可靠性依赖冻结代换与语义保持条件。尚未实现 source elaborator 自动导出证据、所有旧合法 source 的重检、序列化、跨模块信任边界、任意 host code 安全。下一步若维护者同意，可以试验对旧 elaborator 在少数真实路径生成 Ann 和独立复查的接口；保留旧入口和完整回归，对不同 typed evidence 方案实测后再决定。不要把实验原型直接替换 Kernel。
