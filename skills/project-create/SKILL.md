---
name: project-create
description: 引导式创建项目脚手架。从本地模板库（templates/<type>/modules/）按模块组装可运行项目（前后端启动 + 数据库初始化 + tmux 3 tab 开发环境 + 角色模型分配）。自动检测端口避免冲突。
allowed-tools: AskUserQuestion, Bash, Read, Write, Edit, Glob
---

# project-create — 引导式项目脚手架

## 模板库位置

```
TEMPLATES_ROOT="/Users/hz/workspace/code/project-evolution/templates"
```

后续会切换为 GitHub raw URL，当前阶段固定本地路径。

---

## 模式分流（启动时自动判断）

第一步：在用户当前 cwd 检测项目状态。

```bash
if [ -f ".claude/project-create.json" ]; then
  MODE=optimize       # 已是 project-evolution 管理的项目
elif [ -f "CLAUDE.md" ]; then
  MODE=adopt          # 有 CLAUDE.md 但未管理 → 询问是否纳入
else
  MODE=create         # 全新项目（最常见）
fi
```

按 MODE 跳转到下方对应章节。

---

## 【创建模式】(MODE=create)

### Step 1 — 选项目类型

读 `${TEMPLATES_ROOT}/` 下所有目录作为可选项。当前可选：

- `web-demo` — 前后端 Web Demo（Next.js + FastAPI + SQLite）

用 AskUserQuestion 询问：

```
Q: 选择项目类型
  - web-demo
```

记下选择 → `TYPE=<选择>`

读 `${TEMPLATES_ROOT}/${TYPE}/manifest.json`，存为 `MANIFEST`。
从 MANIFEST 提取：modules / roles / ports / ecc

### Step 2 — 检测当前目录（自动，无交互）

**不问用户**，直接用当前 cwd：

```bash
PROJECT_DIR=$(pwd)
PROJECT_NAME=$(basename "$PROJECT_DIR")
```

#### 安全校验

按下面优先级检查，命中任意一条就用 AskUserQuestion 确认：

| 风险 | 表现 | 处理 |
|------|------|------|
| 危险路径 | `$PROJECT_DIR` 是 `/`、`$HOME`、`$HOME/workspace`、`/tmp` 等 | **拒绝**，提示用户先 `mkdir -p ~/workspace/code/<name> && cd` |
| 非空目录 | `ls -A` 有除 `.git/` 之外的文件 | 询问：`[a] 在此目录继续（不覆盖现有文件，模块 init.md 失败时会报错） [b] 退出（推荐 mkdir 新目录后再来）` |
| 已是 project-evolution 项目 | 存在 `.claude/project-create.json` | 走【优化模式】（不应该到这里，模式分流时已处理） |

#### 在汇总确认时展示

```
项目名（自动）：   {PROJECT_NAME}     ← 从目录名取
项目路径（自动）： {PROJECT_DIR}
```

允许用户在汇总时选"重来一遍"重新走 5 步（但需要他先退出 skill，cd 到正确目录后再敲 `/project-create`）。

### Step 3 — 架构概览

显示 manifest.description，问：

```
Q: 架构概览
  - 保留默认（推荐）
  - 跳过（稍后在 CLAUDE.md 里自己写）
  - 修改（在 Other 输入新描述）
```

→ `DESCRIPTION`

### Step 4 — ECC 工具链

#### 自动检查（不询问）

按 manifest.ecc 列表，对每项检查全局是否已装：

```bash
check_ecc_global() {
    local missing_agents=()
    local missing_skills=()
    local missing_rules=()
    for a in $(jq -r '.ecc.agents[]' "$MANIFEST"); do
        [ -f "$HOME/.claude/agents/$a.md" ] || missing_agents+=("$a")
    done
    for s in $(jq -r '.ecc.skills[]' "$MANIFEST"); do
        [ -f "$HOME/.claude/skills/$s/SKILL.md" ] || missing_skills+=("$s")
    done
    for r in $(jq -r '.ecc.rules[]' "$MANIFEST"); do
        [ -d "$HOME/.claude/rules/$r" ] || missing_rules+=("$r")
    done
}
```

#### 询问安装位置

显示全局检查结果，问用户怎么处理：

```
全局 ECC 检测：
  Agents:  planner ✓  tdd-guide ✓  code-reviewer ✓  build-error-resolver ✗  security-reviewer ✗
  Skills:  tdd-workflow ✓  verification-loop ✓
  Rules:   common ✓  python ✓  web ✓  zh ✓

Q: ECC 资源如何处理？
  - 用全局（推荐）— 全局已有的自动可用，缺失的稍后用 /configure-ecc 装到 ~/.claude/
  - 装到项目本地 — 拷贝所需资源到 <project>/.claude/{agents,skills,rules}/，仅本项目可见
  - 跳过 — 不用 ECC（不推荐）
```

→ `ECC_LOCATION=global|local|skip`

> 何时选 `local`：项目要分发给团队 / 想锁定 ECC 版本 / 不想污染全局。
>
> 何时选 `skip`：纯实验项目，不需要 ECC 工具链。

### Step 5 — tmux 短指令名

从 PROJECT_NAME（即当前目录名）按以下规则自动推荐：

```bash
# 1. 按 - 或 _ 分割，取每段首字母拼接（如 web-demo-sample → wds，my_app → ma）
# 2. 如果只有一段且 ≤4 字符，直接用全名（如 farmer → farmer）
# 3. 如果只有一段但太长，截前 4 字符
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

```
Q: 短指令名（之后敲 <SHORTCUT> 一键打开 tmux）？
  - <自动推荐>（推荐）
  - <Other> 自定义
```

→ `SHORTCUT`

### 汇总确认

展示所有参数，最后一次 AskUserQuestion：

```
项目类型：           {TYPE}
名称（取自目录）：   {PROJECT_NAME}
路径（当前 cwd）：   {PROJECT_DIR}
描述：               {DESCRIPTION}
ECC 位置：           {ECC_LOCATION}     (global / local / skip)
短指令：             {SHORTCUT}

技术栈（自动）：从 manifest 读出来的 modules 名字列表
角色（自动）：  manifest.roles 列表（含模型）
端口（自动检测）：稍后分配

Q: 确认在当前目录生成项目？
  - 确认
  - 取消（如需换目录：cd 到目标目录后重敲 /project-create）
```

---

### 生成阶段（无交互，按顺序执行）

#### 1. 端口检测

读 `manifest.ports`，对每个端口变量执行：

```bash
find_free_port() {
    local start=$1
    local range=${2:-100}
    local port=$start
    while [ $port -lt $((start + range)) ]; do
        if ! lsof -nP -iTCP:$port -sTCP:LISTEN >/dev/null 2>&1; then
            echo $port
            return 0
        fi
        port=$((port + 1))
    done
    echo "✗ 在 [$start, $((start+range))) 范围内找不到空闲端口" >&2
    return 1
}
```

把每个 `<NAME>` → 实际端口的映射存为 shell 变量（如 `BACKEND_PORT=8001`），同时收集到 `PORTS_JSON`（JSON 对象）便于写元数据。

如果某个端口找不到 → 报错给用户，让其手动释放冲突服务后重跑。

#### 2. 创建项目目录 + git init

```bash
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"
git init -b main
mkdir -p .claude
```

#### 3. 按 manifest.modules 顺序拉每个模块

对每个 `module` in `manifest.modules`：

```
MODULE_DIR="${TEMPLATES_ROOT}/${TYPE}/modules/${module.name}"
INIT_FILE="${MODULE_DIR}/init.md"

# 提取 init.md 中 ## 安装命令 段下的 bash code block
cd "$MODULE_DIR"

# 设置环境变量供 init.md 内的命令使用
export PROJECT_NAME PROJECT_DIR SHORTCUT BACKEND_PORT FRONTEND_PORT

# 抽取 ## 安装命令 段内所有 ```bash 代码块
awk 'BEGIN{flag=0; in_bash=0}
/^## 安装命令/ {flag=1; next}
/^## / && flag && !in_bash {flag=0}
/^```bash/ && flag {in_bash=1; next}
/^```/ && in_bash {in_bash=0; next}
in_bash {print}' "$INIT_FILE" | bash
```

注意：每个模块的 init.md 假设当前 shell 工作目录在 `$MODULE_DIR`，且 `files/...` 是相对路径。

如果某模块执行失败 → 中断，提示用户哪个模块、哪一行报错，不继续后续模块。

#### 4. 写元数据

```bash
# .claude/project-create.json
cat > "$PROJECT_DIR/.claude/project-create.json" <<EOF
{
  "type": "${TYPE}",
  "manifest_version": "${MANIFEST_VERSION}",
  "created_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "name": "${PROJECT_NAME}",
  "shortcut": "${SHORTCUT}",
  "description": "${DESCRIPTION}",
  "ports": ${PORTS_JSON},
  "roles": ${ROLES_JSON},
  "ecc_location": "${ECC_LOCATION}"
}
EOF

# .claude/modules.json
cat > "$PROJECT_DIR/.claude/modules.json" <<EOF
${MODULES_JSON}
EOF
```

`MODULES_JSON` 形如：
```json
[
  { "name": "meta/gitignore",     "version": "0.1.0", "to": "." },
  { "name": "meta/root-claudemd", "version": "0.1.0", "to": "." },
  ...
]
```

#### 5. ECC 资源处理

按 Step 4 的 `ECC_LOCATION` 选择：

##### `global`（默认）

不做任何事——全局 `~/.claude/agents/*.md`、`~/.claude/skills/<name>/SKILL.md`、`~/.claude/rules/<name>/` 自动可见。

如果 Step 4 检测到全局有缺失，输出提示但不阻塞：

```
ECC 全局缺失项：build-error-resolver, security-reviewer
建议运行 /configure-ecc 安装到 ~/.claude/
```

##### `local`（拷贝到项目）

把 manifest.ecc 列出的资源从 `~/.claude/` 拷到 `<project>/.claude/`：

```bash
mkdir -p "$PROJECT_DIR/.claude/agents" \
         "$PROJECT_DIR/.claude/skills"  \
         "$PROJECT_DIR/.claude/rules"

for a in $(jq -r '.ecc.agents[]' "$MANIFEST"); do
    if [ -f "$HOME/.claude/agents/$a.md" ]; then
        cp "$HOME/.claude/agents/$a.md" "$PROJECT_DIR/.claude/agents/"
    else
        echo "⚠ agent '$a' 全局未装，本地副本无法生成（请先 /configure-ecc）"
    fi
done

for s in $(jq -r '.ecc.skills[]' "$MANIFEST"); do
    if [ -d "$HOME/.claude/skills/$s" ]; then
        cp -r "$HOME/.claude/skills/$s" "$PROJECT_DIR/.claude/skills/"
    else
        echo "⚠ skill '$s' 全局未装，本地副本无法生成"
    fi
done

for r in $(jq -r '.ecc.rules[]' "$MANIFEST"); do
    if [ -d "$HOME/.claude/rules/$r" ]; then
        cp -r "$HOME/.claude/rules/$r" "$PROJECT_DIR/.claude/rules/"
    else
        echo "⚠ rule '$r' 全局未装，本地副本无法生成"
    fi
done
```

##### `skip`

不做任何事，也不输出提示。

#### 6. git first commit

```bash
cd "$PROJECT_DIR"
git add -A
git commit -m "init: project scaffold from project-evolution / ${TYPE}"
```

#### 7. 输出"下一步"

```
✓ 项目已创建：${PROJECT_DIR}

文件清单（核心）：
  CLAUDE.md          — 角色总表 + 模型映射 + 启动清单
  feature_list.json  — 功能追踪（空）
  docs/project.md    — 执行规范
  scripts/tmux-dev.sh — 一键 3 tab 开发环境

端口（已检测，避免冲突）：
  后端：${BACKEND_PORT}
  前端：${FRONTEND_PORT}

下一步：
  1. cd ${PROJECT_DIR}
  2. bash scripts/install-alias.sh   # 注册短指令 ${SHORTCUT} 到 ~/.zshrc
  3. source ~/.zshrc
  4. ${SHORTCUT}                       # 一键打开 tmux 开发环境

进 tmux 后：
  Tab 1 [架构师]  按回车启动 claude opus
  Tab 2 [开发者]  按回车启动 claude sonnet
  Tab 3 [测试员]  按回车启动 codex / 前端 / 后端
```

---

## 【优化模式】(MODE=optimize)

读 `.claude/project-create.json`，问用户要做什么：

```
Q: 要做什么？
  - tmux  — 重生成 scripts/tmux-dev.sh（端口/角色变动后用）
  - sync  — 检查模板更新（待实现）
  - role  — 调整角色（待实现）
```

### tmux 子操作

按当前 `.claude/project-create.json` 的 ports/shortcut 重新生成 tmux-dev.sh：

```bash
TYPE=$(jq -r .type .claude/project-create.json)
SHORTCUT=$(jq -r .shortcut .claude/project-create.json)
BACKEND_PORT=$(jq -r .ports.BACKEND_PORT .claude/project-create.json)

cp "${TEMPLATES_ROOT}/${TYPE}/modules/tooling/tmux-3tab/files/tmux-dev.sh" scripts/tmux-dev.sh
sed -i '' "s/{{SESSION_NAME}}/${SHORTCUT}/g"      scripts/tmux-dev.sh
sed -i '' "s|{{PROJECT_DIR}}|$(pwd)|g"            scripts/tmux-dev.sh
sed -i '' "s/{{BACKEND_PORT}}/${BACKEND_PORT}/g"  scripts/tmux-dev.sh
chmod +x scripts/tmux-dev.sh
```

### sync / role 子操作

待实现。当前阶段提示 "待开发"。

---

## 【接管模式】(MODE=adopt)

提示用户：

```
检测到当前目录有 CLAUDE.md 但不是 project-evolution 管理的项目。

Q: 是否纳入 project-evolution 管理？
  - 是 → 引导填写最少信息（项目类型/角色），只生成 .claude/project-create.json，不动现有文件
  - 否 → 退出
```

如选"是"：复用创建模式的 Step 1 + Step 5 收集 TYPE/SHORTCUT，端口跑检测，只写 `.claude/project-create.json`，不拷任何模块文件。

---

## 错误处理

- 模板路径不存在 → 提示用户检查 `${TEMPLATES_ROOT}` 是否存在
- 端口检测全部失败 → 列出已占用端口，建议释放后重跑
- 模块 init.md 执行失败 → 中断后续模块，输出失败模块名 + 错误信息
- git init/commit 失败 → 不影响项目本身，提示用户自己 git init

## 实现备注

- 所有 AskUserQuestion 必须用工具，禁止纯文本询问
- 每一步用 Bash 工具执行 shell，不要在 SKILL.md 里写 inline 脚本
- 占位符替换统一用 `sed -i ''`（macOS 兼容）
- 创建过程的状态变量（PROJECT_DIR/PORT 等）通过环境变量传递给子进程
