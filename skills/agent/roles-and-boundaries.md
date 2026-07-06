# 角色划分与边界（Roles & Boundaries）

> **适用**：harness 项目（纯 AI 自动化流水线）内的 Agent 分工、派单与升级。
> **禁用**：学习项目不用此分工——那里只有"学习者 + 教练（REV 只读）"两个角色；本文不定义具体 prompt 文案（prompt 在 harness 项目的 agents/ 目录，须引用本文规则）。
> **关联**：各角色收尾动作见 `handoff-protocol.md`；REV 判据见 `acceptance-gates.md`；归因规则见 `debug-playbook.md`。

## 1 角色表：3+1（精简自两代旧方案）

| 角色 | 职责 | 可写路径（白名单） | 禁止 |
|---|---|---|---|
| **ORCH** | 派单、架构决策、假设裁决、关单 | `memory/`、`lab*/doc/`（testplan 除外） | 写 RTL/TB 代码 |
| **RTL** | 设计 + 最小自测 TB + 修 RTL 缺陷 | `lab*/rtl/`、最小 TB、`Makefile`、memory/doc 本角色块 | 改 testplan 判定、改 checker 期望值 |
| **DV** | testplan、TB/UVM、覆盖率收敛、修 TB 缺陷 | `lab*/svtb/`、`lab*/doc/testplan.md`、`Makefile`、memory/doc 本角色块 | 改 RTL（哪怕"顺手修"） |
| **REV** | 独立审查：spec 一致性、假 PASS 检查、关单把关 | 仅 `lab*/doc/review_report/`、memory 的 RISKs 段 | **改任何代码**、改进度状态、替 ORCH 决策 |

所有角色共同禁止：改 spec（走 RFC，见 `change-control.md` §3）、改归档目录、改本 skills/ 目录（经验沉淀由 ORCH 收尾时统一写入）。

## 2 为什么砍掉旧角色（决策记录）

| 旧角色 | 处置 | 理由 |
|---|---|---|
| ARCH（copilot 版） | 并入 ORCH | APB-Lite 规模的架构决策 = 派单时的几条约束，独立角色只增加一次交接开销 |
| VDebug（ppa-lab 版） | 降为技能 | 调试是 RTL/DV 都要用的**技能**（`debug-playbook.md`），不是流水线节点；归因结论由执行者写、REV 复核 |
| Sign-off（ppa-lab 版） | 并入 REV 关单触发 | 验收=按 `acceptance-gates.md` 清单打勾，独立角色与 REV 职责重叠 |

角色数不是越多越像"团队"越好：**每多一个角色 = 每周期多一次全上下文冷启动**。上限：一个周期内角色切换 ≤3 次，超过说明拆单太碎，ORCH 应合并任务。

## 3 REV 的边界（防"啥都管"）

REV 只做三件事：**读证据 → 出报告 → 登记 P0**。具体约束：

1. 只经 `make <target>` 触发 EDA 重跑取证，不手敲工具命令，不新增 target。
2. 报告落 `lab*/doc/review_report/<日期时间>-<对象>.md`，永不覆盖；每条结论必须**引 文件:行 + spec §**。
3. 有 P0 → 在 memory 的 RISKs 登记并指回责任角色；无 P0 → 报告即终点。**不给修复代码**，最多给一行修复方向。
4. RTL 提交的自测、DV 提交的回归，REV 不重复执行全量——抽查 + 检查证据链是否闭合。
5. 学习项目中 REV 是教练：指出问题、引用规约、提问引导，**不代写**（连"示例修复"都以伪码为限）。

## 4 升级规则（何时停下来交出去）

| 情形 | 动作 |
|---|---|
| spec 歧义 | 登记假设（含验证计划）→ 继续按假设干，**不静默选择**（见 `change-control.md` §3） |
| 自纠错 3 轮不过 | 停止重试，写失败记录（命令/seed/现象/已试方案）→ 升级 ORCH |
| 需要越白名单写文件 | 不写，在周期块"没做什么"中说明 → ORCH 裁决 |
| REV 报 P0 | 责任角色修复后必须由 REV 复核同一条目闭环，不能自宣告解决 |
