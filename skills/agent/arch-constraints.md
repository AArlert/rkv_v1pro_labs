# 架构约束（PPA-Lite 实现决策与红线）

> **适用**：对 PPA-Lite（APB Slave + SRAM + 包处理核）动 RTL、写 checker 预期、做审查时。
> **禁用**：本文**不替代 spec**——需求裁判永远是 `ppa-lite-spec.md`，本文只收 spec 之外的实现决策、已接受限制与不可达路径；TB 编写技巧不收（见 `debug-playbook.md` 与人卡）。
> **关联**：违反本文红线属 RTL 缺陷（`debug-playbook.md` §4）；改动本文所列决策走 `change-control.md`；语义类踩坑详情见 `postmortem-ledger.md` P-05~P-09。

## 1 接口硬约束

| 约束 | 内容 | 依据 |
|---|---|---|
| PREADY | 硬连线 1，无等待态（toggle 合法排除项） | spec §4.1 / 假设 A-1 |
| PSLVERR | 组合输出，仅在 ACCESS 相（PSEL&PENABLE）有效；命中保留区（0x02C~0x03F）与越界地址必须报 | spec §4 |
| APB 读 PKT_MEM | 同步 SRAM：SETUP 相发起 re，ACCESS 相数据有效（P-06） | 实现决策 |
| 复位 | 异步低有效 rst_n；复位后 FSM 必在 S_IDLE、全 CSR 回默认值 | spec |

## 2 CSR 属性语义（checker 预期以此为准）

| 属性 | 写行为 | 读行为 | 陷阱 |
|---|---|---|---|
| RW | 存储 | 读回存储值 | — |
| RO | 忽略写 | 从 M3 输入端口**实时**取值，不是寄存器 | 读数据按位域拼接 |
| W1P（CTRL.start） | 写 1 产生单拍脉冲，不存储 | 恒读 0 | start 判定用**已生效**的 reg_enable：同拍写 enable+start 不被接受 |
| RW1C（IRQ_STA） | 写 1 清零 | 读回状态 | 清与置同拍冲突时**清优先**（if-else 互斥） |

## 3 核心实现决策（含理由，改动需走变更控制）

1. **M3 读端口组合输出**（非寄存）：规避 DUT→SRAM→DUT 双拍往返；代价是路径变长，本规模可接受。
2. **单读端口 SRAM 仲裁**：MUX 选择信号用 `m3_mem_rd_en`（非 busy_o），M3 停读后 M1 立即可用。
3. **快/慢路径错误信号分源**：单 word 包同拍 DONE 路径用组合 `hdr_*_err`，多 word 路径用锁存 `*_error_o`，禁止混用（P-07）。
4. **payload 校验范围**：sum/xor 仅累加 `byte_offset < pkt_len` 的字节，尾部非对齐字节跳过。
5. **PKT_LEN_EXP "已配置"语义**：非零即已配置，为 0 时旁路一致性检查（假设 A-2，REV 已复核）。
6. **中断输出**：`irq_o = reg_done_irq | reg_err_irq` 纯组合；done/err 置位靠上升沿检测（P-08）。
7. **顶层悬空端口是刻意的**：M1 的 enable_o / *_irq_en_o 在 ppa_top 悬空（内部消费），不是漏连。

## 4 已接受的限制（不修，验收不阻塞）

| ID | 内容 | 处置 |
|---|---|---|
| R-4/U-2 | busy=1 期间 APB 读 PKT_MEM 返回 M3 当前读数据（非精确寻址） | 单读端口物理限制；TB 禁止在 busy 期间做 PKT_MEM 读测试 |

## 5 不可达路径清单（TC 与覆盖率都不要碰）

| 路径 | 原因 | 处置 |
|---|---|---|
| spec §7.2 IDLE 行 "若曾完成过则 done_o=1" | FSM 无 DONE→IDLE 直连边，拓扑上不可达 | 不写 TC |
| FSM `case(state)` default 分支 | state 仅 3 个合法编码 | 覆盖率合法排除（P-03） |
| 单 word 包的投机性 word1 读 | 实现副作用，非功能行为 | TC 不得校验此读 |
| PADDR[11:7] toggle | 地址空间仅到 0x05C | 覆盖率合法排除 |

## 6 命名与目录

- 模块前缀 `ppa_`；M1=APB slave if，M2=packet SRAM，M3=proc core，顶层 `ppa_top`。
- 每 lab 固定 `rtl/ + svtb/{tb,sim}/`，仿真只从 `svtb/sim/` 经 make 入口启动。
