#!/usr/bin/env bash
# 注册短指令到 ~/.zshrc 或 ~/.bashrc
# 用法：bash scripts/install-alias.sh
set -e

SHORTCUT="{{SHORTCUT}}"
PROJECT_DIR="{{PROJECT_DIR}}"

# 自动检测 shell rc 文件
if [ -n "$ZSH_VERSION" ] || [ "$(basename "$SHELL")" = "zsh" ]; then
    RC_FILE="$HOME/.zshrc"
else
    RC_FILE="$HOME/.bashrc"
fi

MARKER_BEGIN="# >>> project-evolution alias: ${SHORTCUT} >>>"
MARKER_END="# <<< project-evolution alias: ${SHORTCUT} <<<"

# 已存在 → 提示用户处理
if grep -qF "$MARKER_BEGIN" "$RC_FILE" 2>/dev/null; then
    echo "alias '${SHORTCUT}' 已注册在 $RC_FILE"
    echo "如需更新，先手动删除以下区块再重跑："
    echo "  $MARKER_BEGIN ... $MARKER_END"
    exit 0
fi

# 检查 alias 名是否被占用
if grep -qE "^[[:space:]]*alias[[:space:]]+${SHORTCUT}=" "$RC_FILE" 2>/dev/null; then
    echo "✗ alias '${SHORTCUT}' 已被其他配置占用，请改用其他短指令名" >&2
    exit 1
fi

# 追加
{
    echo ""
    echo "$MARKER_BEGIN"
    echo "alias ${SHORTCUT}='bash ${PROJECT_DIR}/scripts/tmux-dev.sh'"
    echo "$MARKER_END"
} >> "$RC_FILE"

echo "✓ 已注册 alias '${SHORTCUT}' 到 $RC_FILE"
echo ""
echo "下一步："
echo "  source $RC_FILE"
echo "  ${SHORTCUT}                  # 一键打开 tmux 开发环境"
