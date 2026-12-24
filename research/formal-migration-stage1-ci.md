# Pre-Pie 阶段 1：分层 CI 与迁移回归计划（Terra 独立建议）

基准：研究 HEAD `0b2051ecc0fd0459f1b114385de3bb2db1c1031e` / tree `80b60bc379bc8cd862ac3ce6a54debbb341bdd82`；生产参照 `397a83b9d241b3708985aefd8dea93778f088b66`。前项已实际验收 79 命令（76 PASS + 3 EXPECTED-HOLD），427 RackUnit 项（存在重复测试，非唯一计数）。本文件是迁移验收设计，不宣称新正式实现已通过。

## 1. 不可变化的数学合同

- 冻结数学规则、原 normalizer、生产参照和历史研究档案。阶段 1 允许提炼现有已裁决 Base 语法/普通定义及接口边界；不新增原语、公理、η、宇宙规则、宏证明授权、新 ctp 功能、Storage 或正规化器改写。
- 保留旧 raw .pp、旧表层、两代证据重检器为独立参照。旧记录严谨保留；统一 Null 尾是有意识的表示变化，单字段旧裸类型与新 Pair T Null 不定义相等，不能要求不成立的逐字差分。
- 任何正式 Base 入口最终经可信检查。验证候选展开后，在相同 canonical signature 比较 scoped 类型与 body；不用打印名称或字符串相同冒充绑定身份。证据 producer 不是独立 verifier，不让元数据/被删除注释替代数学检查。
- 明确三种判定：ACCEPT（实际成功）、REJECT（预期数学/表层诊断匹配，不含预算耗尽）、NO-JUDGMENT（预算耗尽，不说明可类型化或不可类型化）。环境依赖缺失、外部工具错误或超时单列 BLOCKED，均不是上述三种数学判断。CI 按预期判定表比对；已知 NO-JUDGMENT 可以是研究分组符合预期，但不得标记该程序为数学通过/拒绝。

## 2. 必需 CI（每次 PR/push，按层并行，所有门禁均须完成）

| Job | 测试入口与范围 | 失败门禁 |
|---|---|---|
| core | 既有 `raco test tests/core-test.rkt`（156），`bash tests/cli.sh`；旧 CLI positive/negative、旧 .pp 示例；`independent-regressions.py ROOT core --output NEW` 为完整前期覆盖（含数学实验）。 | 任意数学规则、原语边界、透明/不透明、scope、旧行为意外改变即阻塞。 |
| formal-base | 使用**新的正式 collection** 运行迁移后的真实正反模块（由候选适配正式路径），同一组固定旧例仍用旧 collection 单独运行。基线：9 正+31 负、21 Null-record、12 Base sharing、16 uniform；显式 source span、合法语法与失败类别。 | 仅调用研究旧 adapter 不算正式 Base 通过；必须标清每个被测 entrypoint 与 collection 路径。 |
| mathematical-library | 正式普通库的 transport/sym/trans/cong/Null/有限积、一般 Marked/Idempotent、已验收 ctp finite（非平凡端点，不扩展）。旧普通35/ctp30，现有 ctp 核心定义检查及 independent check 保留。 | 正例必须有实际定义/proof 经检查；负端点、非法宇宙、opaque、无 η、proof relevance 误用拒绝。禁止为 fixture 特化核心。 |
| checked-core | 快门：#53 原46+独立30、#55 52 RackUnit、#58 33 RackUnit（各自冻结入口）；正式 Base 正例导出模块完整闭包，由 stock #55 和 precise #58 重检，核对声明数、scoped body/type、formerly-needed Ann、透明边界。 | 任一重检失败、闭包截断、源程序未经正式 checker 即接受、scope 捕获/错误身份或差分失配即阻塞。旧 source 浅层错误只在原 checker 判定；不要声称舍弃 annotation 后仍验证了原源语义。 |
| docs | `python3 docs/tutorial-zh-base-candidate/run.py --recheck`，旧/新 `docs/questions-zh/examples/check.py`；新的正式入口运行真实迁移教程版本（9正+2独立代码块+17负及双trace）；#48 三正24负，common37/base18 新表层 trace。 | 文档代码必须由实际声称的 collection 检查，负例检查类别及源码位置、不可含 budget exhaustion。设计伪代码明示，不能靠复制研究 runner 证明正式入口。 |
| bounded-budget-smoke | 以短小精确 fixtures 固定 n/n−1：identity 2191、Marked 3321/4159、singleton17；独立运行两种记录形状及 no-unit-eta。 | 在原、候选**同规格同计算器**精确票据中检查已声明阈值；若只改语法造成 lowering 变化导致预算变化，作为需独立解释的性能差异，而非数学拒绝。不可无审查调大预算掩盖回归。 |

注：可将前 6 jobs 按候选代码实际依赖合成较少 jobs，但结果必须保留分层；每次主 PR 的核心、正式 Base、数学库、独立重检和文档必须实际运行，而非通过路径过滤跳过。若迁移阶段尚无 formal collection/导出接口，则标 HOLD，不能用研究旧 entrypoint 冒充正式迁移通过。

## 3. 较重研究与兼容 job（合并门禁前跑同一 SHA；日常可手动/定期或在影响相关层时触发）

`research/closeout/independent-regressions.py` 是已实测历史组基线。每个组新输出目录，保留 stdout/stderr、命令、退出码、HEAD/tree/runtime，实际命令：

```sh
# 在 exact clean checkout 内，指定 Racket CS 9.3。
export RACKET=/path/to/racket-9.3/bin/racket
export PRE_RACKET_ROOT=/path/to/pinned/pre-racket
export WABT_BIN=/path/to/wabt-1.0.36/bin
for group in core surface evidence performance wasm boundaries docs; do
  python3 research/closeout/independent-regressions.py . "$group" --output "/new-output/$group" || exit 1
done
# 冻结树检查用于原始研究汇流 ref，而不是把合理的迁移文件变化误判为篡改。
python3 research/closeout/verify-tree.py 0b2051ecc0fd0459f1b114385de3bb2db1c1031e
```

| 重任务 | 具体规格 |
|---|---|
| evidence | original coarse assembled53 no-judgment、coarse ctp103 at 100M no-judgment、precise --check-only53 coarse comparison no-judgment（恰3项）；同一 precise stock/coarse erasure 对53/103实际成功，不将 coarse HOLD 误写成 verifier 拒绝。record53 precise 31,542,480 ticks，ctp103 precise 41,558,084，n−1 HOLD。旧 non-recoverable annotation 边界保留。 |
| performance/boundaries | stock integrated53 22,063,278；原 ctp43 860,124；旧/Null 测量、精确 n/n−1（2191,3321,4159,1,666,446,11,822,848,12,083,695），原中性大结构100M HOLD；共同封装 neutral103/concrete104 accepted 且错误端点拒绝。性能票据分 stock、candidate，禁止从有限 tick 得出一般复杂度/强归约定理。 |
| wasm | 冻结 PreRacket `865d51b009e3684ec08ca397a79ed661f85f5a07`、WABT 1.0.36；六个历史桥接入口（classifier/shared/product-layout/open-composition/module-link/sealed-interface），Path A/Wasm opt off/on，11 erasure tests。仅证明限定历史纯片段未退化，不在本阶段迁移运行时、资源或推导新的语义保持定理。 |
| whole research archive | portable 7组同一最终候选 commit（基线79命令/427 RackUnit）；原历史脚本与新正式专项门禁都执行，保留结果差异。研究原件归档无需强行参与每次短 PR，但阶段1首次正式候选合并决策之前，全部 replay 为必备。 |

## 4. 迁移专用差分矩阵（在新的实现与既有参照之间）

- **相同源/同形**：等价的独立签名和内联标注、macro 展开后同一原语、ΠΣId、绑定卫生、module 重命名/重导出、透明闭包、新旧相同规则输入；核对 scoped 类型与 body（共用已匹配 signature），可比较时正常形/可观察输出；不仅运行返回码。
- **有意改变**：旧记录最后字段与新 Null 尾、旧语法别名与新显式 `#:type-name`；记录迁移映射/数学往返及反例。旧和新版逐字核心不相等之处必须标示为预期变化，不放宽 definitionally equal 条件。
- **边界**：空/一/多记录与 list、部分应用普通 ctor/getter vs checking-only cons/list、同形结构不名义化、opaque 外部表示、schema 不导出、forward/遮蔽、motive 显式 fallback、小/大类型与 U、非平凡 ctp law。正负结果分类拒绝未授权语法/能力；若某项仍不支持，记录 exact error 与最小反例，不引入特殊 Kernel 规则。
- **独立检查**：候选通过前置 checker 后抓取最后一个完整 closure；#55/#58 直接验证该闭包。对比 declaration list/scoped body/type，普通数据与数学语法，不测试攻击性 host payload。接受输出理论上不保证 producer 任意输入保真；这是清晰保留的证明义务。
- **兼容策略**：旧参照和新正式入口在独立 PLTCOLLECTS 环境运行，不能从路径 fallback 到另一个实现。将实际模块路径、Racket版本、文件/fixture SHA 与拒绝分类记录到 CI receipt。

## 5. 可复现性、GitHub Actions 与发布

沿用现有 ubuntu-24.04、Racket CS9.3，checkout 只读权限且 persist-credentials=false。运行时/依赖确认真实版本；WABT release 官方 Ubuntu archive SHA256 `4aa0929db06c2376cc76f6d9e920dbde2ea6f1fd55bbaed6cd65167e9e39ecd3`，PreRacket pinned SHA。若依赖、下载或 runner 不可用，应标 BLOCKED 而不是生产测试通过；按实际环境安装并复测。研究 job 保存日志和精确头/树；不修改 historical ref/proof，旧档案路径/sha 守恒。CI workflow 可以并行，重 job 采用显式 timeout；墙钟秒数不属于数学失败判据。禁止缓存仅以人类可读类型名为 key。

建议保护分支要求核心、正式表层、普通数学库、Checked Core 最小重检及文档通过；合入阶段首次实现需同 SHA 的全量研究验收和独立复审。包含明确的未解决证明义务/支持边界，单列已知预算 HOLD；研究通过不自动等于新版本可发布。不做任何正式规则变更或发布授权。
