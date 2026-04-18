#!/usr/bin/env bash
# 项目初始化脚本
# 用法：bash init.sh
#
# 该脚本在「git clone 拉源码后」运行，用来恢复本地运行环境：
#   - 装后端 Python 依赖
#   - 装前端 Node 依赖
#   - 建 SQLite 数据库（跑 schema.sql）
#   - 拷贝 .env.example -> .env（如果不存在）
set -e

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

echo "[1/5] 检查工具..."
command -v python3 >/dev/null || { echo "✗ 需要 Python 3.10+"; exit 1; }
command -v uv      >/dev/null || { echo "✗ 需要 uv (https://docs.astral.sh/uv/)"; exit 1; }
command -v pnpm    >/dev/null || { echo "✗ 需要 pnpm"; exit 1; }
command -v sqlite3 >/dev/null || { echo "✗ 需要 sqlite3"; exit 1; }
echo "  ✓ 工具齐全"

echo "[2/5] 安装后端依赖..."
cd src/backend
if [ ! -d ".venv" ]; then
    uv venv
fi
uv pip install -e . >/dev/null
cd "$ROOT_DIR"
echo "  ✓ 后端依赖装完"

echo "[3/5] 安装前端依赖..."
cd src/frontend
pnpm install --silent
cd "$ROOT_DIR"
echo "  ✓ 前端依赖装完"

echo "[4/5] 初始化数据库..."
mkdir -p store/data store/logs
bash scripts/init-db.sh
echo "  ✓ 数据库已初始化"

echo "[5/5] 准备环境配置..."
if [ ! -f ".env" ] && [ -f ".env.example" ]; then
    cp .env.example .env
    echo "  ✓ 已生成 .env（从 .env.example）"
else
    echo "  ✓ .env 已存在，跳过"
fi

echo ""
echo "✓ 初始化完成"
echo ""
echo "下一步："
echo "  bash scripts/tmux-dev.sh   # 启动开发环境（3 tab × 2 pane）"
