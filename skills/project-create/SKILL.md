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

### Step 2 — 名称 + 路径

用 AskUserQuestion 一次问两题：

```
Q1: 项目名称？
  - <在 Other 输入>，如 my-app

Q2: 项目根目录？
  - ~/workspace/code/{name}（推荐，按 Q1 自动拼）
  - <Other> 自定义
```

→ `PROJECT_NAME` / `PROJECT_DIR`

校验：`PROJECT_DIR` 不能已存在（避免覆盖）。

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

显示 manifest.ecc 段（agents/skills/rules 列表），问：

```
Q: 自动配置 ECC 工具链？
  预览：
    Agents: planner, tdd-guide, code-reviewer, ...
    Skills: tdd-workflow, verification-loop
    Rules:  common, python, web, zh
  - 安装（推荐）— 写入 .claude/settings.json
  - 跳过 — 之后用 /project-create add-toolchain 添加
```

→ `INSTALL_ECC=yes|no`

### Step 5 — tmux 短指令名

默认推荐：`PROJECT_NAME` 的首字母缩写（如 `web-demo-sample` → `wds`）。

```
Q: 短指令名（之后敲 <SHORTCUT> 一键打开 tmux）？
  - <自动生成的缩写>（推荐）
  - <Other> 自定义
```

→ `SHORTCUT`

### 汇总确认

展示所有参数，最后一次 AskUserQuestion：

```
项目类型：     {TYPE}
名称：         {PROJECT_NAME}
路径：         {PROJECT_DIR}
描述：         {DESCRIPTION}
ECC 安装：     {INSTALL_ECC}
短指令：       {SHORTCUT}

技术栈（自动）：从 manifest 读出来的 modules 名字列表
角色（自动）：  manifest.roles 列表（含模型）
端口（自动检测）：稍后分配

Q: 确认生成？
  - 确认
  - 重来一遍 → 回到 Step 1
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

# 用 awk/sed 抽取 bash 块并执行
awk '/^## 安装命令/{flag=1;next}/^## /{flag=0}flag && /^```bash/,/^```/{if(!/^```/)print}' "$INIT_FILE" | bash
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
  "ecc_installed": ${INSTALL_ECC}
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

#### 5. ECC 配置（如果 INSTALL_ECC=yes）

写 `.claude/settings.json`，内容引用全局 ECC 资源：

```json
{
  "extensions": {
    "agents": ["planner", "tdd-guide", "code-reviewer", "build-error-resolver", "security-reviewer"],
    "skills": ["tdd-workflow", "verification-loop"],
    "rules":  ["common", "python", "web", "zh"]
  }
}
```

具体字段以 `manifest.ecc` 为准。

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
