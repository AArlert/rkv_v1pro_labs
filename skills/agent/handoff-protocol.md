# 交接协议（Handoff Protocol）

> **适用**：任何 Agent / 人在一个工作项目（harness 或学习项目）内开始、结束一个工作周期时。
> **禁用**：不用于归档目录（`ppa-lab-archive/`）；不用于跨仓库交接；周期内的中间草稿不走本协议。
> **关联**：接手后动代码前读 `change-control.md`；关单前读 `acceptance-gates.md`；角色分工见 `roles-and-boundaries.md`。

## 1 核心思想：厚存储、薄读口

历史全留档，但**接手只读三段、约百行**，一条命令打印：

```bash
tools/handover.sh <项目目录>        # 例: tools/handover.sh ppa-lab-copilot
```

| 段 | 来源 | 内容 |
|---|---|---|
| ① 当前总览 | `memory/status.jsonl` 首行 | 里程碑、一句话现状、下一步 |
| ② 开工起点 | `memory/log.md` 最新周期块 | 上周期做了什么/没做什么/下一步/验证方式 |
| ③ 待办清单 | 当前 lab 的 `doc/testplan.md` | 状态计数 + 全部非 ✅ 行（ID+行号） |

再往深走**按需 grep，不整读**：查规格先 `grep -n '^## ' doc/ppa-lite-spec.md` 拿节行号再截读；
查历史周期在 `memory/log-archive.md` 里搜日期；✅ 的场景、已归档的周期、已关闭的 lab **不读**。

## 2 文件契约（每个工作项目一套）

```
<项目>/memory/
  status.jsonl          # 首行=当前总览；其下每行一条周期概括（倒序，最多 12 行）
  log.md                # 常青块（强制规则）+ 最新 ≤3 个周期块（倒序）
  log-archive.md        # 滚出的历史周期块（❄️ 平时不读）
  status-archive.jsonl  # 滚出的历史概括行（❄️ 平时不读）
```

- `status.jsonl` 行格式：`{"type":"status|log","date":"YYYY-MM-DD","summary":"…","next":"…"}`。
  首行 `type=status`，**summary ≤200 字**；根因、seed、测试数一律下沉 log.md，不进首行。
- `log.md` 周期块标题格式（机器锚点，勿改）：`## YYYY-MM-DD <一句话标题>（<角色/分支>）`。
- 滚动、计数、校验由 `tools/handover.sh --check` 与后续归档脚本负责——**先写新块，后跑脚本**，脚本只搬旧块。

## 3 周期块模板（写进 log.md 顶部，每项 ≤5 条）

```markdown
## YYYY-MM-DD <一句话标题>（<角色>）
**做了什么**：
**没做什么 / 留给下一步**：
**踩过的坑**：            <!-- 会再犯的坑同时按 postmortem-ledger.md 规则登记 -->
**验证方式**：            <!-- 最小复现命令 + 期望输出，声称 PASS 必附此项 -->
**下一步**：
```

## 4 收尾清单（缺一不可，顺序执行）

1. `log.md` 顶部追加周期块（上模板）。
2. `status.jsonl`：首行下插入本周期概括行，并**重写首行**为最新总览。
3. 状态类文件同步：testplan 行状态回填、RISKs 增减（见 `change-control.md`）。
4. 跑 `tools/handover.sh --check <项目目录>`，警告清零。
5. 提交：commit message 简体中文 Conventional Commits，一次提交自包含（代码+测试+文档）。

## 5 反模式（禁止）

- ❌ 把 handoff 写成叙事日记——只写决策、状态、下一步，过程细节属于 log-archive。
- ❌ 在两处详写同一信息（如 status 里复述 testplan 表）——一处详写，他处链接。
- ❌ 接手时通读 spec / 全部日志 / 全部源码——先跑 handover 命令，再按需 grep。
- ❌ 跳过"验证方式"直接声称完成——无最小复现命令的 PASS 视为未完成。
