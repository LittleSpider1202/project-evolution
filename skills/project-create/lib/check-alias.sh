#!/usr/bin/env bash
# 检查短指令是否在 ~/.zshrc / ~/.bashrc 已被占用
#
# 输入：$1 = 短指令名
# 退出码：
#   0  可用
#   1  已被本工具注册过（同名 marker，可覆盖）
#   2  被其他配置占用（不能覆盖，建议改名）

shortcut="$1"
[ -z "$shortcut" ] && { echo "usage: check-alias.sh <shortcut>"; exit 0; }

for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
    [ -f "$rc" ] || continue

    # 已被本工具注册（marker 存在）
    if grep -qF "# >>> project-evolution alias: ${shortcut} >>>" "$rc"; then
        echo "marker:${rc}"
        exit 1
    fi

    # 被其他 alias 占用
    if grep -qE "^[[:space:]]*alias[[:space:]]+${shortcut}=" "$rc"; then
        echo "conflict:${rc}"
        exit 2
    fi

    # 被 function 定义占用
    if grep -qE "^[[:space:]]*(function[[:space:]]+)?${shortcut}\(\)" "$rc"; then
        echo "function:${rc}"
        exit 2
    fi
done

echo "available"
exit 0
