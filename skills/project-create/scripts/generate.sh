#!/usr/bin/env bash
# 生成阶段总封装
#
# 输入环境变量（由 SKILL.md 在调用前 export）：
#   TEMPLATES_ROOT  模板库根（如 ~/workspace/code/project-evolution/templates）
#   TYPE            项目类型（如 web-demo）
#   PROJECT_DIR     项目绝对路径
#   PROJECT_NAME    项目名（取自目录名）
#   SHORTCUT        tmux 短指令
#   BACKEND_PORT    后端端口（端口检测后传入）
#   FRONTEND_PORT   前端端口
#   ECC_LOCATION    global | local | skip
#   DRY_RUN         1 表示只打印，不执行
#
# 退出码：
#   0  全部成功
#   1  某模块失败 + 已回滚
#   2  环境变量缺失 / 模板路径不存在

set -u
SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

# ---- 必填校验 ----
for var in TEMPLATES_ROOT TYPE PROJECT_DIR PROJECT_NAME SHORTCUT ECC_LOCATION; do
    if [ -z "${!var:-}" ]; then
        echo "✗ 缺少环境变量: $var" >&2
        exit 2
    fi
done
# 可选端口（如果 manifest 有 ports 段才需要）
BACKEND_PORT="${BACKEND_PORT:-}"
FRONTEND_PORT="${FRONTEND_PORT:-}"
DRY_RUN="${DRY_RUN:-0}"
MANIFEST="${TEMPLATES_ROOT}/${TYPE}/manifest.json"

[ -f "$MANIFEST" ] || { echo "✗ manifest 不存在: $MANIFEST" >&2; exit 2; }

# ---- 回滚机制 ----
PROJECT_PRE_EXISTED=0
[ -e "$PROJECT_DIR" ] && PROJECT_PRE_EXISTED=1

LAST_OK_MODULE=""
ROLLBACK_DONE=0

rollback() {
    local code=$?
    [ $ROLLBACK_DONE -eq 1 ] && return
    ROLLBACK_DONE=1
    if [ $code -ne 0 ]; then
        echo "" >&2
        echo "✗ 生成中断 (退出码 $code)" >&2
        echo "  最后成功的模块: ${LAST_OK_MODULE:-<无>}" >&2
        if [ $PROJECT_PRE_EXISTED -eq 0 ] && [ "$DRY_RUN" != "1" ]; then
            echo "  正在回滚 $PROJECT_DIR ..." >&2
            rm -rf "$PROJECT_DIR"
            echo "  ✓ 已回滚" >&2
        else
            echo "  保留 $PROJECT_DIR (目录创建前已存在或为 dry-run)" >&2
        fi
    fi
}
trap rollback EXIT

# ---- 工具函数 ----
log() {
    echo "$@"
}
run() {
    if [ "$DRY_RUN" = "1" ]; then
        echo "  [dry-run] $*"
    else
        eval "$@"
    fi
}

# ---- 1. 创建项目目录 + git init ----
log ""
log "▸ 创建项目目录"
run "mkdir -p \"$PROJECT_DIR\""
run "cd \"$PROJECT_DIR\" && git init -b main >/dev/null"
run "mkdir -p \"$PROJECT_DIR/.claude\""

# ---- 2. 按 manifest.modules 顺序拉每个模块 ----
log ""
log "▸ 安装 $(jq '.modules | length' "$MANIFEST") 个模块"

# 把所有需要的占位符 export 给子 shell（init.md 里用 $PROJECT_DIR/$PROJECT_NAME 等）
export PROJECT_DIR PROJECT_NAME SHORTCUT BACKEND_PORT FRONTEND_PORT

modules_count=$(jq '.modules | length' "$MANIFEST")
for i in $(seq 0 $((modules_count - 1))); do
    name=$(jq -r ".modules[$i].name" "$MANIFEST")
    module_dir="${TEMPLATES_ROOT}/${TYPE}/modules/${name}"
    init_file="${module_dir}/init.md"

    log "  [$((i+1))/${modules_count}] ${name}"

    if [ ! -f "$init_file" ]; then
        echo "  ✗ init.md 不存在: $init_file" >&2
        exit 1
    fi

    if [ "$DRY_RUN" = "1" ]; then
        echo "    [dry-run] 将执行 ${init_file} 中的 ## 安装命令"
        # 显示命令清单供用户审查
        python3 "$SCRIPTS_DIR/extract-bash.py" "$init_file" | sed 's/^/      | /'
    else
        ( cd "$module_dir" && python3 "$SCRIPTS_DIR/extract-bash.py" "$init_file" | bash )
        if [ $? -ne 0 ]; then
            echo "  ✗ 模块 ${name} 安装失败" >&2
            exit 1
        fi
    fi

    LAST_OK_MODULE="$name"
done

# ---- 3. ECC 处理 ----
log ""
log "▸ ECC 资源 ($ECC_LOCATION)"

case "$ECC_LOCATION" in
    global)
        log "  ↳ 用全局 (~/.claude/)，不复制文件"
        ;;
    local)
        run "mkdir -p \"$PROJECT_DIR/.claude/agents\" \"$PROJECT_DIR/.claude/skills\" \"$PROJECT_DIR/.claude/rules\""
        for a in $(jq -r '.ecc.agents[]?' "$MANIFEST" 2>/dev/null); do
            if [ -f "$HOME/.claude/agents/$a.md" ]; then
                run "cp \"$HOME/.claude/agents/$a.md\" \"$PROJECT_DIR/.claude/agents/\""
            else
                log "  ⚠ agent '$a' 全局未装"
            fi
        done
        for s in $(jq -r '.ecc.skills[]?' "$MANIFEST" 2>/dev/null); do
            if [ -d "$HOME/.claude/skills/$s" ]; then
                run "cp -r \"$HOME/.claude/skills/$s\" \"$PROJECT_DIR/.claude/skills/\""
            else
                log "  ⚠ skill '$s' 全局未装"
            fi
        done
        for r in $(jq -r '.ecc.rules[]?' "$MANIFEST" 2>/dev/null); do
            if [ -d "$HOME/.claude/rules/$r" ]; then
                run "cp -r \"$HOME/.claude/rules/$r\" \"$PROJECT_DIR/.claude/rules/\""
            else
                log "  ⚠ rule '$r' 全局未装"
            fi
        done
        ;;
    skip)
        log "  ↳ 跳过 ECC"
        ;;
esac

# ---- 4. 写元数据 ----
log ""
log "▸ 写元数据 .claude/project-create.json + .claude/modules.json"

if [ "$DRY_RUN" != "1" ]; then
    manifest_version=$(jq -r '.version' "$MANIFEST")
    roles_json=$(jq '.roles' "$MANIFEST")
    modules_json=$(jq --arg ver "$manifest_version" '
        .modules | map({
            name: .name,
            version: $ver,
            to: .to
        })
    ' "$MANIFEST")
    ports_json=$(printf '{"BACKEND_PORT":%s,"FRONTEND_PORT":%s}' "$BACKEND_PORT" "$FRONTEND_PORT")

    cat > "$PROJECT_DIR/.claude/project-create.json" <<EOF
{
  "type": "${TYPE}",
  "manifest_version": "${manifest_version}",
  "created_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "name": "${PROJECT_NAME}",
  "shortcut": "${SHORTCUT}",
  "ports": ${ports_json},
  "roles": ${roles_json},
  "ecc_location": "${ECC_LOCATION}"
}
EOF

    echo "$modules_json" > "$PROJECT_DIR/.claude/modules.json"
fi

# ---- 5. git first commit ----
log ""
log "▸ git first commit"
if [ "$DRY_RUN" != "1" ]; then
    ( cd "$PROJECT_DIR" && git add -A && git commit -q -m "init: scaffold from project-evolution / ${TYPE}" ) || true
fi

log ""
log "✓ 全部模块安装完成"
exit 0
