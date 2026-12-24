# Pre-Pie 研究草稿阶段性收尾审计（只读）

核查时间：2026-12-24 15:43–15:45（北京时间）。目标仓库 NoahStoryM/pre-pie。
GitHub 开放 PR 搜索与逐 PR metadata、逐提交 Actions、精确比较路径均已核对。
未执行 merge、close、rebase、push 或修改 Issue/PR。所有建议待用户裁决。

## 实际状态

- 默认分支 master = `397a83b9d241b3708985aefd8dea93778f088b66`，与 `research/surface-refl-baseline` 相同；冻结 #44。
- master 的最近可见 exact HEAD push CI [51518457892](https://github.com/NoahStoryM/pre-pie/actions/runs/51518457892) success；没有该 SHA 的 PR event 是正常状态。
- 当前恰有 **9 个开放 PR，全部 draft**。全部各自 base 祖先关系为 ahead、behind=0，metadata mergeable=true；这不代表获得合并授权。
- 全部当前 exact HEAD 已有 push 和 PR 的 completed/success。工作流 `Minimal core` 只实际执行 Racket CS9.3 的 `raco test tests/core-test.rkt` 与 `bash tests/cli.sh`，不是 9 个研究实验的联合验收。
- 下表的 commit delta 自各自 base / 自 master；全部 merge base 与其相应 base 一致，所有 master 对照 behind=0。路径计数是 PR 自身 delta。

| PR | base/ref (exact SHA) | head/ref | 完整 HEAD SHA | commit delta | 文件 | 当前 HEAD CI 全绿 |
|---|---|---|---|---:|---:|---|
| #45 | `master` (`397a83b9d241b3708985aefd8dea93778f088b66`) | `docs/tutorial-zh-frozen-surface` | `0ee1e3ae10d9acd60398ae2879a82ba3aee09486` | 1/1 | 19 | [push 50974803669](https://github.com/NoahStoryM/pre-pie/actions/runs/50974803669) / [PR 50974835414](https://github.com/NoahStoryM/pre-pie/actions/runs/50974835414) |
| #48 | `master` (`397a83b9d241b3708985aefd8dea93778f088b66`) | `docs/pre-pie-by-question` | `85085d5f0bcbc61245e1560698776560158f7bac` | 3/3 | 3 | [push 51511985657](https://github.com/NoahStoryM/pre-pie/actions/runs/51511985657) / [PR 51512032961](https://github.com/NoahStoryM/pre-pie/actions/runs/51512032961) |
| #50 | `master` (`397a83b9d241b3708985aefd8dea93778f088b66`) | `research/architecture-audit-49` | `e4381123af521bc6d61b4d2203ed90a1fb7eb0cc` | 7/7 | 7 | [push 51518460636](https://github.com/NoahStoryM/pre-pie/actions/runs/51518460636) / [PR 51516362505](https://github.com/NoahStoryM/pre-pie/actions/runs/51516362505) |
| #53 | `master` (`397a83b9d241b3708985aefd8dea93778f088b66`) | `research/checked-core-51` | `4e183cd83c2944d25c98ab21c65c8d6e329e5537` | 4/4 | 4 | [push 51531993843](https://github.com/NoahStoryM/pre-pie/actions/runs/51531993843) / [PR 51518550306](https://github.com/NoahStoryM/pre-pie/actions/runs/51518550306) |
| #54 | `research/architecture-audit-49` (`e4381123af521bc6d61b4d2203ed90a1fb7eb0cc`) | `research/ctp-constructors-52` | `6be253f5e48c1945a5cd7e64f0f19a4c653339d9` | 9/16 | 9 | [push 51531995920](https://github.com/NoahStoryM/pre-pie/actions/runs/51531995920) / [PR 51518550437](https://github.com/NoahStoryM/pre-pie/actions/runs/51518550437) |
| #55 | `research/checked-core-51` (`4e183cd83c2944d25c98ab21c65c8d6e329e5537`) | `research/checked-core-evidence-next` | `03cf0e085d76409712033533ffc68e784bb7f21e` | 14/18 | 14 | [push 51535214493](https://github.com/NoahStoryM/pre-pie/actions/runs/51535214493) / [PR 51532192904](https://github.com/NoahStoryM/pre-pie/actions/runs/51532192904) |
| #56 | `research/ctp-constructors-52` (`6be253f5e48c1945a5cd7e64f0f19a4c653339d9`) | `research/record-sharing-base-next` | `1bf0d5d2ae0118586411311adbdf947096a46624` | 17/33 | 17 | [push 51535216869](https://github.com/NoahStoryM/pre-pie/actions/runs/51535216869) / [PR 51532197615](https://github.com/NoahStoryM/pre-pie/actions/runs/51532197615) |
| #58 | `research/checked-core-evidence-next` (`03cf0e085d76409712033533ffc68e784bb7f21e`) | `research/checked-evidence-precision-57` | `d74fd51844f634db607ad3d5774dedf51ff7db4a` | 9/27 | 9 | [push 51535331576](https://github.com/NoahStoryM/pre-pie/actions/runs/51535331576) / [PR 51535521393](https://github.com/NoahStoryM/pre-pie/actions/runs/51535521393) |
| #59 | `research/record-sharing-base-next` (`1bf0d5d2ae0118586411311adbdf947096a46624`) | `research/uniform-null-record-57` | `1ce439cb246806af6d451f03b42c14f85d79701c` | 56/89 | 56 | [push 51535470719](https://github.com/NoahStoryM/pre-pie/actions/runs/51535470719) / [PR 51535521949](https://github.com/NoahStoryM/pre-pie/actions/runs/51535521949) |

## 真实拓扑

```
397a83b9 master / surface-refl-baseline
├─ #45 中文教程       0ee1e3ae
├─ #48 问答式文档     85085d5f
├─ #53 Checked Core   4e183cd8
│  └─ #55 自动证据    03cf0e08
│     └─ #58 精准证据 d74fd518
└─ #50 架构审计       e4381123
   └─ #54 ctp 构造    6be253f5
      └─ #56 记录共享 1bf0d5d2
         └─ #59 Null 尾 1ce439cb
               ⋯ 可选跨 checkout 验证 trace：#55/#58
            └─ (#60 预定 Base 原型，尚无开放 PR/HEAD；待实际创建后更新)
```

- #53→#55→#58 是独立重检技术线，真实 Git 父祖依赖。
- #50→#54→#56→#59 是架构/数学表达线，真实 Git 父祖依赖。
- #59 base 仍是 #56，并不真实包含 #53/#55/#58；#58 与 #59 tips 共同祖先 master，compare status diverged，#58 ahead master 27、#59 ahead master 89。两条累计 diff 文件路径交集为 0。
- 截至再次查询 15:45，仍只有以上 9 个开放 PR；预定的 #60 Base 原型尚未提交可检查的 PR，不计入本表或 CI。若后续以 #59 为基线，将位于表达研究线末端，但必须以实际 base/HEAD 和 CI 重新核验，不能把预计拓扑当成当前事实。
- #59 可选验证路径：`null-record-surface/check.py` 使用 `PREPIE_EVIDENCE_CHECK` 指向 #55 的 `evidence/file-check.rkt`；`uniform-record-baseline/check.py` 可接受另一 checkout 根以运行 #55。该 replay 接受已由旧 checker 检查的普通源闭包并保留按身份重命名的 trace，不等于持久模块 identity 或完整 elaboration 保真证明。#59 PR body 也记载 #58 的独立精细重检，但 README/runner 直接接受 #55 的输出标记 `independent signature pass`；#58 的 `sharing/compare.rkt` 实际输出为 `precise verify pass` / `PASS ... precise declarations`。不能把此变量直接换成 #58 程序就宣称联合 runner 兼容；要在整合候选中保存/直接复跑 trace 或显式组合 runner。#59 的 `input-sha256.txt` 记录了旧 scratch 根名，建议研究索引使用 repository/ref + relative path 的可移植清单（保留原证据，新增可移植清单，非覆盖）。
- #58 对 #54 完整 103 声明的独立验收也使用已组装或另一 checkout 的普通源，而非 Git ancestry。
- 9 个 PR 各自 delta 文件一共 **138 个，唯一 138 个，零交集**；#45 仅 README.md 及教程文档/可运行示例，#48 仅 questions-zh 三个文档，其余均研究路径（#50 包含架构主报告）。不存在实质生产文件重叠；两 tips 无路径冲突并不证明语义/入口/复跑契约已统一。

## 各 PR 的收尾角色（用户待决）

| PR | 作用、已知边界 | 候选处理 |
|---|---|---|
| #45 | 实际中文教程、9正8负及5练习变体；冻结表层和阶段边界 | 文档独立审核候选；可先保持冻结教程，待用户裁决的新 Base 语法稳定后新增迁移版，并复跑示例；不应将旧语法直接发布成当前标准，也不应将研究语法假称已发布 |
| #48 | 问答设计/手算、部分伪代码；PR作者原述未运行，#50仅验证明确子集 | 独立文档候选；逐片标示可运行、已运行反例、设计伪代码/手算，保留 #50 确认范围；不需依赖或自动捆绑#45 |
| #50 | 架构审计、冻结回归基线、ctp夹具 | 保留，数学研究链祖先；报告可作为阶段索引基底 |
| #53 | 最小独立重检、Ann边界、共享冻结规范化器 | 保留，重检研究链祖先；非第二套完整语义 |
| #54 | Category/Opposite/Product、投影函子与103声明，通用泛性质仍HOLD | 保留，后续表达研究祖先；ctp仅验收 |
| #55 | 源证据导出及Terra反例，粗证据100M性能HOLD | 保留为#58对照，不能用#58成功抹掉粗证据失败，source→core尚非证明 |
| #56 | 共享依赖包和Base、归约测量；仍保留旧记录表示与中立包装HOLD | 保留为#59比较基线；不直接视为生产优化 |
| #58 | 精准证据与语法共享，285+150+103声明；大型证据预算改善 | 重检研究tip；输出独立判断不证明删去注解、源忠实或完整性 |
| #59 | Null尾统一固定长度异构积、具名Record，8正13负；同构≠defeq，名义Struct未解，scope/motive有限 | 表达研究tip；旧表层原型保留，通过联合验收后才决定生产候选；不是归纳List或新Kernel原语 |

## 应保留的已冻结历史基线（已验证 ref）

| ref | exact HEAD | 来源 |
|---|---|---|
| `research/id-baseline` | `3672fb4778adb7881437941233aeea602fad1804` | Implement intensional Id with based J and derived unit witnesses (#15) |
| `research/minimal-core-baseline` | `246f4e5124a6722348b2f72a02e00105ddb545ce` | Establish the minimal Pre-Pie research baseline (#2) |
| `research/product-layout-baseline` | `088ae2da4ded56276db261b53ef7a8e6b0402826` | Prototype checked pure product layout lowering and slotwise replay (#29) |
| `research/records-interfaces-baseline` | `db12e723d4e56a4ffa3c2efce0310b69c0b42222` | Probe dependent records and explicit sealed interfaces (#39) |
| `research/sigma-baseline` | `e450c257c9e06fd032abce3f2fc1ef044c82139a` | Replace the primitive Pair former with dependent Sigma pairs (#9) |
| `research/source-once-baseline` | `3c353eaa219d2bc0272ded9c345d375704030de7` | Translate one checked finite selector to frozen PreRacket (#27) |
| `research/surface-refl-baseline` | `397a83b9d241b3708985aefd8dea93778f088b66` | Merge #44: freeze public refl and empty currying surface |

这些是历史已验收的研究里程碑，和当前开放草稿不是同一类。保持不可变；不清理其分支或历史证据。

## 推荐阶段收尾方案

**建议 A：研究收敛，不改变 master。** 用户授权后，以 master exact SHA 创建一条新研究汇流分支（例如 `research/consolidated-dec24`，名称待批准），在隔离候选上合入 #58 与 #59 两个 tips（优先保留历史提交的 merge，而非用 squash/rebase 导致祖先证据丢失）；因为两条链各自 tip 已包含前置节点，从 master 到 #58 会带入 #53/#55，从 master 到 #59 会带入 #50/#54/#56。保留原9 PR 开放草稿和各自精确 SHA，不删除 branch、不改 base/HEAD/状态，除非后续用户明确授权。也可以先在独立本地文件副本无修改 remote 地验收出候选，再决定是否发布研究分支。

验收门槛：
1. 检查新候选的 116 个研究累计文件（27+89）与两个 tips 对应路径 byte-identical；冻结 private/core/check/normalize、原 surface/CLI/CI 与 master byte-identical；不改变任何数学规则。
2. Racket CS9.3 实际复跑 stock core/CLI、#50/#53/#54/#55/#56/#58/#59 有效入口，分别保留旧不成功案例预期诊断（no judgment 非类型错误）、#59 的旧/Null-tail 适配层分别运行，显式指定 PLTCOLLECTS；检查所有 traces 与旧/精细双 verifier 双线独立验收。不可用一次 Minimal core CI 替代。
3. #58 的 53/103 精细证据最小预算边界、Terra Refl/Sigma 反例、Ann必要/删除边界继续保留；#56 旧记录共享、#59 Null尾成本对照留存；保留 #59 21 个模块和 167 条声明重复闭包的统计范围，区分合流后新的联合证据。
4. 用研究阶段索引链接各 PR/Issue、exact SHA、测试入口、已验证/HOLD、下一候选；不得将旧草稿的数学约束或尚未裁决的表示迁移当成生产承诺。若远端分支或 PR base/head 变化，重新取证再执行。

**建议 B：如果用户只想清理 PR 列表，不想创建汇流**，保留 #58 与 #59 tips 的 exact branch/commit 作为研究成果，前置 PR 以 archival index 记录其 ancestry 与验证状态；只有用户授权后才将草稿关闭或合并到对应研究分支。不要删除必要 base 分支，也不要为了减少 PR 数重基掉可复现旧证据。

**建议 C：如果用户确定以后要把研究材料统一纳入 master**，优先先走 A 联合验证；再提独立研究归档 PR（仍不改核心）。如需逐 PR 操作，则必须按每条链从父→子顺序处理：#53→#55→#58；#50→#54→#56→#59。现有 stacked PR 的 target 是前置研究分支，而非 master；仅点子 PR merge 不会将全部内容合入 master。若先父 PR 合入 master、再将子 PR retarget master，重新确认 exact diff / CI / ancestry；不建议 squash 令共享 ancestry 消失。分支删除及 PR 关闭都需另有授权。#45/#48 属独立文档，用户可分别选合并、修改或保留。研究汇流仅是研究代码和证据的整合，绝不等于正式实现迁移、语言语义扩张或发布。当前没有理由自动将 #58/#59 或预定 #60 的候选规则及新 surface 放入生产语言。

本轮只读结论：历史基线与 master 保持冻结；两链技术资料可以并列保存或在研究候选汇流，不存在需要抢救的文件冲突；显式研究索引和跨链实际联合验证才是收尾的关键。重大合并、关闭、版本发布、正式语义/表示迁移均交用户决定。


## 15:42 维护者最新裁决及下一节点

#58/#59 研究方向获认可，Null 尾端正式成为**后续设计基线**；此裁决
不授权将既有表层表示迁移至生产，也不授权合并、关闭任何 PR。
本次 #60 原型预定从 #59 exact HEAD `1ce439cb246806af6d451f03b42c14f85d79701c`
叠层，新增隔离 Base collection/数学验收与本计划，不改旧 surface 或
Kernel。实际新 PR/HEAD 与 CI 在 #60 issue 交付记录核验。
研究汇流建议中表达线 tip 应替换成最终 #60 原型提交，重检线仍是
#58；此前表格、文件计数、CI 是 15:43–15:45 的只读历史审计快照，
不是把新原型计入旧 9 PR。联合候选的文件总数、各条实际入口和
跨线 checked trace 须据新的精确 HEAD 重新验收后再决定。
