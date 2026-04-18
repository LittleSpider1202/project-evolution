---
name: project-create
description: 引导式创建项目脚手架。从本地模板库（templates/<type>/modules/）按模块组装可运行项目（前后端启动 + 数据库初始化 + tmux 3 tab 开发环境 + 角色模型分配）。自动检测端口避免冲突，含失败回滚 + dry-run 预览 + 烟雾测试。
allowed-tools: AskUserQuestion, Bash, Read, Write, Edit, Glob
---

# project-create — 引导式项目脚手架

## 关键路径

```
TEMPLATES_ROOT="/Users/hz/workspace/code/project-evolution/templates"
SCRIPTS_DIR="/Users/hz/workspace/code/project-evolution/skills/project-create/scripts"
```

`scripts/` 下的辅助脚本：
- `extract-bash.py` — 从 init.md 提取 ## 安装命令 段的 bash 块（Python 实现，UTF-8 安全）
- `find-ports.sh` — 按 manifest.ports 检测空闲端口
- `check-alias.sh` — 检查短指令是否被 zshrc/bashrc 占用
- `generate.sh` — 生成阶段总封装（含 trap rollback + dry-run）
- `smoke-test.sh` — 项目生成后跑烟雾测试

---

## 模式分流（启动时自动判断）

```bash
if [ -f ".claude/project-create.json" ]; then
  MODE=optimize       # 已是管理项目
elif [ -f "CLAUDE.md" ]; then
  MODE=adopt          # 有 CLAUDE.md 但未管理
else
  MODE=create         # 全新（最常见）
fi
```

按 MODE 跳转下方对应章节。

---

## 【创建模式】(MODE=create)

### Step 1 — 选项目类型

读 `${TEMPLATES_ROOT}/` 下所有目录作为可选项。当前可选：

- `web-demo` — 前后端 Web Demo（Next.js + FastAPI + SQLite）
- `empty` — 空项目骨架（仅项目管理 + tmux + 角色框架，不预设技术栈）

用 AskUserQuestion 问：

```
Q: 选择项目类型
  - web-demo — 前后端 Web Demo（Next.js + FastAPI + SQLite）
  - empty — 空项目骨架（仅项目管理 + tmux + 角色框架，不预设技术栈）
  - 取消
```

→ `TYPE=<选择>`，读 `${TEMPLATES_ROOT}/${TYPE}/manifest.json` 存为 `MANIFEST` 路径。

### Step 2 — 检测当前目录（自动，无交互）

```bash
PROJECT_DIR=$(pwd)
PROJECT_NAME=$(basename "$PROJECT_DIR")
```

#### 安全校验

| 风险 | 表现 | 处理 |
|------|------|------|
| 危险路径 | `/`、`$HOME`、`$HOME/workspace`、`/tmp` | 拒绝，提示先 `mkdir -p ~/workspace/code/<name> && cd` |
| 非空目录 | `ls -A` 有除 `.git/` 外的文件 | 询问 [a] 在此继续 [b] 退出 |
| 已是管理项目 | 有 `.claude/project-create.json` | 模式分流时已处理 |

### Step 3 — 架构概览

```
Q: 架构概览（来自 manifest.description）
  - 保留默认（推荐）
  - 跳过（CLAUDE.md 里自己改）
  - 修改（Other 输入）
```

→ `DESCRIPTION`

### Step 4 — ECC 工具链

#### 4a. 自动检测全局（不询问）

```bash
for a in $(jq -r '.ecc.agents[]' "$MANIFEST"); do
    [ -f "$HOME/.claude/agents/$a.md" ] && echo "  ✓ $a" || echo "  ✗ $a"
done
# skills 和 rules 同理
```

#### 4b. 询问安装位置

```
Q: ECC 资源如何处理？（已检测：xxx 项已装，yyy 项缺失）
  - 用全局（推荐）— 缺失项稍后用 /configure-ecc 装到 ~/.claude/
  - 装到项目本地 — 拷贝所需资源到 <project>/.claude/{agents,skills,rules}/
  - 跳过 — 不用 ECC
```

→ `ECC_LOCATION=global|local|skip`

### Step 5 — tmux 短指令名

按 PROJECT_NAME 推荐：

```bash
suggest_shortcut() {
    local name=$1
    if echo "$name" | grep -qE '[-_]'; then
        echo "$name" | tr '-_' '\n' | awk '{printf "%s", substr($0,1,1)}'
    elif [ ${#name} -le 4 ]; then
        echo "$name"
    else
        echo "${name:0:4}"
    fi
}
```

#### 早检测冲突

在询问前跑 `${SCRIPTS_DIR}/check-alias.sh <推荐值>`：

| 输出 | 含义 | 处理 |
|------|------|------|
| `available` | 可用 | 直接推荐 |
| `marker:...` | 已被本工具注册过 | 提示"已注册，重跑会跳过；要换名吗？" |
| `conflict:...` / `function:...` | 被其他配置占用 | 推荐换名（如加后缀 `-dev`） |

```
Q: 短指令名（之后敲 <SHORTCUT> 一键开 tmux）？
  - <自动推荐>（已查 zshrc 不冲突）
  - <Other> 自定义
```

→ `SHORTCUT`

### 汇总确认（含 dry-run 预览）

#### 端口检测（在汇总前跑）

```bash
eval $("${SCRIPTS_DIR}/find-ports.sh" "$MANIFEST")
# 设置 BACKEND_PORT / FRONTEND_PORT 等环境变量
```

#### 显示参数

```
项目类型：           {TYPE}
名称（取自目录）：   {PROJECT_NAME}
路径（当前 cwd）：   {PROJECT_DIR}
描述：               {DESCRIPTION}
ECC 位置：           {ECC_LOCATION}
短指令：             {SHORTCUT}

端口（自动检测）：   后端 {BACKEND_PORT} / 前端 {FRONTEND_PORT}
模块（按顺序）：     manifest.modules 的 name 列表
```

#### 询问

```
Q: 确认在当前目录生成项目？
  - 确认
  - 先看 dry-run 预览（执行 scripts/generate.sh 用 DRY_RUN=1 显示所有命令清单）
  - 取消
```

如选 dry-run，跑：

```bash
DRY_RUN=1 \
TEMPLATES_ROOT="$TEMPLATES_ROOT" TYPE="$TYPE" \
PROJECT_DIR="$PROJECT_DIR" PROJECT_NAME="$PROJECT_NAME" \
SHORTCUT="$SHORTCUT" BACKEND_PORT="$BACKEND_PORT" FRONTEND_PORT="$FRONTEND_PORT" \
ECC_LOCATION="$ECC_LOCATION" \
bash "${SCRIPTS_DIR}/generate.sh"
```

显示完后再问"确认 / 取消"。

---

### 生成阶段（无交互）

调用 `scripts/generate.sh`，它会：
1. 创建项目目录 + git init
2. 按 manifest.modules 顺序执行每个模块的 init.md（从 ## 安装命令 段提取 bash）
3. 处理 ECC（按 ECC_LOCATION）
4. 写元数据 `.claude/project-create.json` + `.claude/modules.json`
5. git first commit
6. **失败时自动 rm -rf $PROJECT_DIR**（如果是新建的目录）

```bash
TEMPLATES_ROOT="$TEMPLATES_ROOT" TYPE="$TYPE" \
PROJECT_DIR="$PROJECT_DIR" PROJECT_NAME="$PROJECT_NAME" \
SHORTCUT="$SHORTCUT" BACKEND_PORT="$BACKEND_PORT" FRONTEND_PORT="$FRONTEND_PORT" \
ECC_LOCATION="$ECC_LOCATION" \
bash "${SCRIPTS_DIR}/generate.sh"
```

退出码 0 → 继续 smoke test。
退出码 1 → 已自动回滚，提示用户哪个模块失败 + 看上面输出，结束。

### 烟雾测试

```bash
PROJECT_DIR="$PROJECT_DIR" BACKEND_PORT="$BACKEND_PORT" \
bash "${SCRIPTS_DIR}/smoke-test.sh"
```

8 项检查：关键文件存在 / backend import / `/health` 返回 ok。失败不阻塞，只输出红字提示。

### 输出"下一步"

```
✓ 项目已创建：${PROJECT_DIR}

端口（已检测，避免冲突）：
  后端：${BACKEND_PORT}
  前端：${FRONTEND_PORT}

下一步：
  1. cd ${PROJECT_DIR}
  2. bash scripts/install-alias.sh   # 注册短指令 ${SHORTCUT}
  3. source ~/.zshrc                 # 或新开 terminal
  4. ${SHORTCUT}                       # 一键打开 tmux 开发环境

进 tmux 后：
  Tab 1 [架构师]  按回车启动 claude opus
  Tab 2 [开发者]  按回车启动 claude sonnet
  Tab 3 [测试员]  按回车启动 codex / 前端 / 后端
```

---

## 【优化模式】(MODE=optimize)

读 `.claude/project-create.json`，问：

```
Q: 要做什么？
  - tmux  — 重生成 scripts/tmux-dev.sh
  - sync  — 检查模板更新（待实现）
  - role  — 调整角色（待实现）
```

### tmux 子操作

按当前元数据的 ports/shortcut 重新拷贝 + 替换 tmux-3tab 模板。

### sync / role / extract / add-toolchain / docs-refresh

待实现，当前阶段提示 "待开发"。

---

## 【接管模式】(MODE=adopt)

```
Q: 检测到 CLAUDE.md 但未纳管。是否纳入 project-evolution 管理？
  - 是 → 走简化版引导（Step 1 + Step 5），只生成 .claude/project-create.json
  - 否 → 退出
```

---

## 错误处理

| 情况 | 处理 |
|------|------|
| 模板路径不存在 | 提示用户 git clone project-evolution |
| 端口检测全失败 | `find-ports.sh` 退出 1，列出已占端口，建议释放 |
| 模块 init.md 执行失败 | `generate.sh` trap 自动回滚（rm -rf 新建目录），输出最后成功的模块名 |
| smoke test 失败 | 不阻塞，输出红字提示用户检查 |

---

## 实现备注

- 所有用户交互必须用 AskUserQuestion 工具
- 重活全在 `scripts/` 脚本里，SKILL.md 只引导 + 调用
- `scripts/extract-bash.py` 是 UTF-8 安全的章节提取（中文标题 ## 安装命令 OK）
- `scripts/generate.sh` 用 `set -u + trap EXIT` 实现失败回滚
- 占位符替换在每个模块的 init.md 里用 `sed -i ''`（macOS 兼容）
- 所有脚本 cwd 必须显式（cd "$PROJECT_DIR" 或 cd "$MODULE_DIR"）
