# skills/ — 结构化工程经验包（单一事实源）

> 本目录是全仓库共享的工程经验资产，学习项目与 harness 项目都只**链接**这里，不复制。
> 本文件是薄索引：只回答"有什么、谁读、何时读"。经验内容本身在各子文件里，不在这里复述。

## 设计原则（四条，来自 obsidian-auto-headings 实践）

1. **厚存储 · 薄读口** — 历史细节全留档，接手热路径压缩到百行以内（见 `agent/handoff-protocol.md`）。
2. **机械交脚本 · 语义留 Agent** — 归档、滚动、摘要、校验由 `tools/handover.sh` 等脚本做；Agent 只写新周期块和一句话概括。
3. **单一事实源** — 同一份知识只详写一处，其余只放链接。本目录各文档的分工边界在下表，越界内容一律移走。
4. **明确禁用场景** — 每篇文档头部声明"适用 / 禁用 / 关联"，防止误用与漂移。

## Agent 经验文档（`agent/`，AI 热读，结构化可 grep）

| 文档 | 一句话职责 | 读取温度 |
|---|---|---|
| `handoff-protocol.md` | 交接契约：memory 文件格式、周期块模板、读盘纪律 | 🔥 每次接手 |
| `roles-and-boundaries.md` | 角色划分（ORCH/RTL/DV/REV）、可写路径白名单、升级规则 | 🔥 每次接手 |
| `change-control.md` | 变更控制：每类变更的必做动作、假设登记、回滚准则 | 🌤 动代码前 |
| `debug-playbook.md` | 调试手册：分层排查顺序 + 症状→根因速查表 + 归因纪律 | 🌤 遇 FAIL 时 |
| `acceptance-gates.md` | 验收门槛：五道关卡、证据要求、覆盖率排除三要件 | 🌤 关单前 |
| `arch-constraints.md` | PPA-Lite 实现约束：spec 之外的设计决策、已接受限制、不可达路径 | 🌤 涉及 RTL 时 |
| `postmortem-ledger.md` | 故障复盘台账：14 条真实踩坑（含根因与预防规则），append-only | ❄️ 按症状 grep |

## 人用知识卡片（学习用）

现存 9 张 `manual-*` 卡片（APB 协议 / CSR 属性 / VCS flags / Verdi / Makefile 模板 / SV TB 模式 /
UVM 骨架 / 覆盖率收敛 / Spyglass）暂在 `ppa-lab-copilot/skill/`，整理阶段将迁至 `skills/human/`。
人卡与 agent 文档的分界：**人卡教"是什么/怎么学"，agent 文档定"必须做/禁止做"**。

## 与其他文档的分工边界（防重复）

| 文件 | 只写什么 | 不写什么 |
|---|---|---|
| 仓库根 `README.md` | 课程门面：背景、目录、链接 | 工程经验、流程规则 |
| 各项目 `CLAUDE.md` | 入口：读什么、跑什么命令 | 经验内容（只链接本目录） |
| `doc/ppa-lite-spec.md` | 需求规格（唯一裁判） | 实现决策（去 `arch-constraints.md`） |
| `memory/`（各项目） | 当前状态与周期日志 | 可复用经验（沉淀到本目录） |
| 本目录 | 跨项目可复用的工程经验 | 项目瞬时状态、课程介绍 |

## 机械脚本

- `tools/handover.sh <项目目录>` — 一条命令打印接手三段（status 首行 + log 最新块 + testplan 待办摘要）；`--check` 模式校验文档纪律。契约定义见 `agent/handoff-protocol.md`。
