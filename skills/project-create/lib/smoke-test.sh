#!/usr/bin/env bash
# 生成阶段后的烟雾测试
#
# 输入环境变量：
#   PROJECT_DIR
#   BACKEND_PORT
#
# 检查项：
#   1. 关键文件存在 (CLAUDE.md / feature_list.json / src/backend/main.py / src/frontend/app/page.tsx / store/data/app.db)
#   2. 后端 import 不报错
#   3. 启动后端 3 秒，curl /health 返回 ok，再 kill
#
# 退出码：
#   0  全部通过
#   1  有失败（继续输出但不阻塞项目创建）

set -u
ok=0
fail=0

check() {
    local name="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo "  ✓ $name"
        ok=$((ok + 1))
    else
        echo "  ✗ $name"
        fail=$((fail + 1))
    fi
}

# 软检查：文件不存在不算失败，只标记跳过（用于不同项目类型可选的产物）
check_if_exists() {
    local name="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo "  ✓ $name"
        ok=$((ok + 1))
    else
        echo "  ⊘ $name (跳过)"
    fi
}

echo "▸ 烟雾测试"

# 1. 必有文件（所有项目类型都该有）
check "CLAUDE.md 存在"                  "test -f \"$PROJECT_DIR/CLAUDE.md\""
check "feature_list.json 存在"           "test -f \"$PROJECT_DIR/feature_list.json\""
check "scripts/tmux-dev.sh 可执行"        "test -x \"$PROJECT_DIR/scripts/tmux-dev.sh\""

# 1b. 可选文件（仅在对应模块存在时检查）
check_if_exists "src/backend/main.py 存在"      "test -f \"$PROJECT_DIR/src/backend/main.py\""
check_if_exists "src/frontend/app/page.tsx 存在" "test -f \"$PROJECT_DIR/src/frontend/app/page.tsx\""
check_if_exists "store/data/app.db 存在"        "test -f \"$PROJECT_DIR/store/data/app.db\""

# 2 + 3. 后端检查（仅当 BACKEND_PORT 与 main.py 同时存在时）
if [ -z "${BACKEND_PORT:-}" ] || [ ! -f "$PROJECT_DIR/src/backend/main.py" ]; then
    echo "  ⊘ 跳过后端测试（empty 项目）"
else
    # 2. 后端 import
    check "后端 import 不报错" \
        "cd \"$PROJECT_DIR/src/backend\" && source .venv/bin/activate && python -c 'from main import app'"

    # 3. 后端 health 端点
    echo "  ⏳ 启动后端测试 /health (端口 $BACKEND_PORT, 最多等 5 秒)..."
    ORIG_DIR=$(pwd)
    cd "$PROJECT_DIR/src/backend"
    source .venv/bin/activate
    # 不用 subshell 包裹 —— subshell 退出会带走后台进程
    nohup uvicorn main:app --port "$BACKEND_PORT" >/tmp/pe-smoke-backend.log 2>&1 &
    SMOKE_PID=$!
    disown
    deactivate 2>/dev/null || true
    cd "$ORIG_DIR"
    echo $SMOKE_PID > /tmp/pe-smoke-backend.pid
    sleep 3

    if curl -s --noproxy '*' --max-time 2 "http://127.0.0.1:${BACKEND_PORT}/health" 2>/dev/null | grep -q '"status":"ok"'; then
        echo "  ✓ /health 返回 {\"status\":\"ok\"}"
        ok=$((ok + 1))
    else
        echo "  ✗ /health 不可访问或返回异常 (查 /tmp/pe-smoke-backend.log)"
        fail=$((fail + 1))
    fi

    # 清理后端进程
    if [ -f /tmp/pe-smoke-backend.pid ]; then
        kill "$(cat /tmp/pe-smoke-backend.pid)" 2>/dev/null
        rm -f /tmp/pe-smoke-backend.pid
    fi
fi

echo ""
echo "  通过: $ok  失败: $fail"
[ $fail -eq 0 ]
