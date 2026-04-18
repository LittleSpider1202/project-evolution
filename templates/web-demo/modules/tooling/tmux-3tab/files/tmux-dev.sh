#!/usr/bin/env bash
# tmux 开发环境
#
# Tab 1 [架构师]:  左 claude (Opus 4.7)   | 右 free pane
# Tab 2 [开发者]:  左 claude (Sonnet 4.6) | 右 free pane
# Tab 3 [测试员]:  左 codex (gpt-5.4)     | 右上 frontend (pnpm dev)
#                                         | 右下 backend (uvicorn)
# 服务日志统一进测试员 tab，便于查看运行状态。

SESSION="{{SESSION_NAME}}"
DIR="{{PROJECT_DIR}}"

# 已有 session 直接 attach
if tmux has-session -t "$SESSION" 2>/dev/null; then
    tmux attach-session -t "$SESSION"
    exit 0
fi

# ───────────────── Tab 1: 架构师 ─────────────────
tmux new-session -d -s "$SESSION" -n 架构师 -c "$DIR"
tmux split-window  -h -t "$SESSION:架构师" -c "$DIR"
# 左 pane：准备 claude 启动命令（不回车，让用户确认）
tmux send-keys -t "$SESSION:架构师.0" "claude --model claude-opus-4-7"

# ───────────────── Tab 2: 开发者 ─────────────────
tmux new-window -t "$SESSION" -n 开发者 -c "$DIR"
tmux split-window -h -t "$SESSION:开发者" -c "$DIR"
tmux send-keys -t "$SESSION:开发者.0" "claude --model claude-sonnet-4-6"

# ───────────────── Tab 3: 测试员 ─────────────────
tmux new-window -t "$SESSION" -n 测试员 -c "$DIR"
# 先左右分（左 codex，右一整列）
tmux split-window -h -t "$SESSION:测试员" -c "$DIR"
# 右列再上下分（上 frontend，下 backend）
tmux split-window -v -t "$SESSION:测试员.1" -c "$DIR"
tmux send-keys -t "$SESSION:测试员.0" "codex"
tmux send-keys -t "$SESSION:测试员.1" "cd src/frontend && pnpm dev"
tmux send-keys -t "$SESSION:测试员.2" "cd src/backend && source .venv/bin/activate && uvicorn main:app --reload --port {{BACKEND_PORT}}"

# 聚焦到 Tab 1 左 pane
tmux select-window -t "$SESSION:架构师"
tmux select-pane -t "$SESSION:架构师.0"

# Attach
tmux attach-session -t "$SESSION"
