# 验收门槛（Acceptance Gates）

> **适用**：每个 lab 从设计到关单的五道关卡判定；REV 关单审查以本文为唯一清单。
> **禁用**：不用于日常自测（那只需 `make comp && make run` 绿）；选做项不得升级为阻塞项；本文不定义 TC 内容（那是 testplan 的事）。
> **关联**：证据不足的处理见 `debug-playbook.md` §4；排除登记依据见 `arch-constraints.md` §5；关单后的收尾动作见 `handoff-protocol.md` §4。

## 1 五道关卡

| 关卡 | 通过判据 | 必附证据 |
|---|---|---|
| **G1 设计关**（RTL） | `make comp` 零 error 零 warning*；最小自测 TB `make run` 全 PASS；lint 无阻塞违例 | comp.log、run.log 路径 + 最小复现命令 |
| **G2 审查关**（REV） | review report 无 P0；OPEN 假设全部复核过 | `review_report/<文件>` 文件名 |
| **G3 验证关**（DV） | testplan 场景行全 ✅（或 ❌ 已登记已知 bug + 裁决记录）；回归 PASS 数只增不减 | 回归 log + testplan 状态计数 |
| **G4 覆盖率关**（DV，lab4 级） | 五类（Stmt/Branch/Cond/FSM/Toggle）全 ≥90%；≥95% 优良；排除项全部走 §3 三要件 | 覆盖率报告 + 排除登记表 |
| **G5 关单**（ORCH） | G1~G4 证据链闭合；memory 三件套已更新；`handover.sh --check` 零警告 | 周期块 + status 首行 |

\* 编译 warning 若确认无害，逐条登记豁免理由，不许整类静默。

## 2 证据纪律

- **声称 PASS 必附最小复现命令**（目录 + make target + 期望输出摘要）。无命令 = 未通过。
- 证据必须落在约定路径（`svtb/sim/*.log`、`review_report/`、覆盖率报告目录），review 报告永不覆盖。
- 数字必须可复算：如 "42 TC / 224 checks"，log 里要能 grep 出对应计数。
- REV 抽查方式：重跑证据对应的 make target，比对关键行——不重复全量回归。

## 3 覆盖率排除三要件（缺一不许排除）

1. **结构性依据**：说明为何不可达/不可翻（如 default 态不可达、PREADY 硬连线）。
2. **spec/决策引用**：引 spec § 或 `arch-constraints.md` 条目编号。
3. **登记表行**：写入 lab 的 coverage_exclusion 表（含 .do 排除命令），可追溯。

> 反例警示：连加 2 轮激励无进展就该做可达性分析，硬凑 TC 是浪费预算（P-03）。

## 4 分级基线（沿用课程标准）

| 等级 | 判据 |
|---|---|
| 合格 | 五类覆盖率全 ≥90%，必做场景全 PASS |
| 优良 | ≥95%，含选做场景 |
| 优秀 | 100%（合法排除后），全场景 + 迭代补充用例 |

## 5 反模式（禁止）

- ❌ 口头 PASS / "应该没问题" —— 没有 log 就没有发生。
- ❌ 把上一轮的旧 log 当本轮证据（log 时间戳必须晚于最后一次代码改动）。
- ❌ 用排除登记消化本可用 TC 覆盖的空洞。
- ❌ G3 未过就开始冲 G4 覆盖率数字。
