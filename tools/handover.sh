#!/usr/bin/env bash
# handover.sh — 接手一条命令：打印「status 首行 + log 最新周期块 + testplan 待办摘要」
# 契约定义见 skills/agent/handoff-protocol.md（本脚本只做机械读取与校验，不写任何文件）
#
# 用法:
#   tools/handover.sh <项目目录>            # 打印接手三段
#   tools/handover.sh --check <项目目录>    # 校验文档纪律（供收尾自检 / pre-commit 用）
# 退出码: 0 正常; 1 参数/文件缺失; 2 --check 发现违例

set -u

MODE=print
if [ "${1:-}" = "--check" ]; then MODE=check; shift; fi
DIR="${1:-}"
[ -z "$DIR" ] && { echo "用法: tools/handover.sh [--check] <项目目录>" >&2; exit 1; }
[ -d "$DIR" ] || { echo "错误: 目录不存在: $DIR" >&2; exit 1; }

STATUS="$DIR/memory/status.jsonl"
LOG="$DIR/memory/log.md"
KEEP_BLOCKS=3      # log.md 保留的周期块上限（超出应滚入 log-archive.md）
KEEP_STATUS=12     # status.jsonl 首行外保留的概括行上限
SOFT_LEN=400       # status 首行软上限（字节数, 约 200 汉字）

warn=0
note() { echo "  ⚠ $1"; warn=$((warn+1)); }

# ---------- ① status 首行 ----------
section_status() {
  echo "━━━ ① 当前总览 (${STATUS#"$DIR"/} 首行) ━━━"
  if [ -f "$STATUS" ]; then
    head -1 "$STATUS"
  else
    echo "(缺失 — 项目尚未初始化 memory/, 见 skills/agent/handoff-protocol.md §2)"
  fi
}

# ---------- ② log 最新周期块 ----------
# 周期块锚点: 以 "## YYYY-MM-DD" 开头的 H2; 打印第一块到下一块之前
section_log() {
  echo ""
  echo "━━━ ② 开工起点 (${LOG#"$DIR"/} 最新周期块) ━━━"
  if [ -f "$LOG" ]; then
    awk '/^## [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/{ n++; if(n==2) exit } n==1{ print }' "$LOG"
    [ "$(count_blocks)" -eq 0 ] && echo "(log.md 存在但无周期块 — 标题需形如: ## 2026-07-06 标题（角色）)"
  else
    echo "(缺失)"
  fi
}

count_blocks() {
  [ -f "$LOG" ] || { echo 0; return; }
  grep -cE '^## [0-9]{4}-[0-9]{2}-[0-9]{2}' "$LOG" || true
}

# ---------- ③ testplan 待办摘要 ----------
# 扫描 <DIR>/lab*/doc/testplan.md 的表格行, 按 ✅/❌/⚠️/🔲 计数并列出非 ✅ 行
section_testplan() {
  echo ""
  echo "━━━ ③ 待办清单 (lab*/doc/testplan.md 非 ✅ 行) ━━━"
  local found=0 tp
  for tp in "$DIR"/lab*/doc/testplan.md; do
    [ -f "$tp" ] || continue
    found=1
    local rel="${tp#"$DIR"/}"
    local done_n fail_n warn_n todo_n
    done_n=$(grep -c '✅' "$tp" || true)
    fail_n=$(grep -c '❌' "$tp" || true)
    warn_n=$(grep -c '⚠️' "$tp" || true)
    todo_n=$(grep -c '🔲' "$tp" || true)
    echo "· $rel — ✅ $done_n | ❌ $fail_n | ⚠️ $warn_n | 🔲 $todo_n"
    grep -nE '❌|⚠️|🔲' "$tp" | grep -E '^\s*[0-9]+:\s*\|' | sed 's/^/    /'
  done
  [ "$found" -eq 0 ] && echo "(未找到 testplan — 尚未建立或该项目不含 lab)"
}

# ---------- --check 校验 ----------
run_check() {
  echo "── handover --check: $DIR ──"
  if [ -f "$STATUS" ]; then
    local len lines
    len=$(head -1 "$STATUS" | wc -c)
    [ "$len" -gt "$SOFT_LEN" ] && note "status.jsonl 首行 ${len}B 超软上限 ${SOFT_LEN}B — 细节应下沉 log.md"
    head -1 "$STATUS" | grep -q '"type"[[:space:]]*:[[:space:]]*"status"' \
      || note "status.jsonl 首行缺 \"type\":\"status\" 字段"
    lines=$(wc -l < "$STATUS")
    [ "$lines" -gt $((KEEP_STATUS+1)) ] && note "status.jsonl 共 ${lines} 行, 超出 1+${KEEP_STATUS} — 旧行应滚入 status-archive.jsonl"
  else
    note "缺 $STATUS"
  fi
  if [ -f "$LOG" ]; then
    local blocks
    blocks=$(count_blocks)
    [ "$blocks" -gt "$KEEP_BLOCKS" ] && note "log.md 有 ${blocks} 个周期块, 超出 ${KEEP_BLOCKS} — 旧块应滚入 log-archive.md"
    [ "$blocks" -eq 0 ] && note "log.md 无合法周期块标题 (## YYYY-MM-DD …)"
  else
    note "缺 $LOG"
  fi
  # 隐形字符文件名巡检 (预防 P-12)
  if find "$DIR" -name '*[^ -~]*' -print 2>/dev/null | grep -P '[\x{200b}-\x{200f}\x{feff}]' >/dev/null 2>&1; then
    note "发现文件名含零宽/方向控制字符 (P-12), 用 ls | od -c 定位"
  fi
  if [ "$warn" -eq 0 ]; then echo "  ✓ 全部通过"; exit 0; else echo "  共 ${warn} 条违例"; exit 2; fi
}

if [ "$MODE" = "check" ]; then
  run_check
else
  section_status
  section_log
  section_testplan
  exit 0
fi
