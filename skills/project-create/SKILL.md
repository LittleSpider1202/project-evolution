---
name: project-create
description: 交互式创建新项目。通过 AskUserQuestion 分步收集项目信息（名称、描述、技术栈、角色），自动生成 CLAUDE.md、docs/、feature_list.json 等项目骨架，支持多 session 并行开发。
allowed-tools: AskUserQuestion, Bash, Write, Read, Glob
---

# project-create — 交互式项目脚手架

通过对话引导用户创建一个新项目，自动生成完整的项目管理骨架。

## 执行流程

严格按以下步骤执行，每一步用 AskUserQuestion 收集信息，**不要跳步**。

### Step 1：项目基本信息

用 AskUserQuestion 收集：

**问题 1：项目名称是什么？**
- 选项方式：让用户直接输入（提供 2-3 个风格参考即可）
- 结果存为 `PROJECT_NAME`

**问题 2：用一两句话描述这个项目？**
- 结果存为 `PROJECT_DESCRIPTION`

### Step 2：技术栈

用 AskUserQuestion 收集：

**问题：主要编程语言？**
- 选项：Python / TypeScript / Go / Rust / 其他
- 结果存为 `LANGUAGE`

### Step 3：Agent 角色定义

角色不是人，是 **Agent session**——每个角色对应一个独立的 Claude Code session，负责项目的一个模块。例如电商项目中：CLI 角色负责命令行工具、DAO 角色负责数据层、Daemon 角色负责调度层。

用 AskUserQuestion 收集：

**问题 1：这个项目需要几个 Agent 角色？**
- 选项：
  - 1（单模块项目，一个 Agent 全权负责）
  - 2-3 个（按模块分工，例如前端 + 后端 + 数据层）
  - 4-6 个（多模块并行，例如 CLI / DAO / Daemon / Skill）
- 如果选 1，跳过角色详细定义，使用默认单角色

**问题 2（多角色时）：列出角色名称和职责**
- 先问用户项目有哪些模块（例如"CLI、DAO、Daemon"），每个模块对应一个 Agent 角色
- 建议始终包含一个"架构"角色（负责整体规划、CLAUDE.md 维护、feature 管理，不直接写模块代码）
- 逐个收集每个角色的：
  - 名称（简短，如 CLI / DAO / Daemon / 架构）
  - 职责范围
  - 可修改的文件/目录
  - 不可修改的文件/目录
  - 启动加载清单（进入角色后需要先读哪些文件）

结果存为 `ROLES` 数组。

### Step 4：架构概览

用 AskUserQuestion 收集：

**问题：简要描述项目架构（分几层？主要模块？）**
- 如果用户不确定，可以先跳过，后续补充
- 结果存为 `ARCHITECTURE_OVERVIEW`

### Step 5：确认并生成

汇总所有收集到的信息，展示给用户确认：

```
项目名称：xxx
描述：xxx
语言：xxx
角色：xxx
架构：xxx
```

用 AskUserQuestion 确认：**信息正确吗？确认后开始生成项目。**

确认后，执行生成。

## 生成步骤

### 1. 创建目录结构

```bash
mkdir -p ${PROJECT_DIR}/{src,tests,docs,store/data,store/runtime,scripts,.claude/rules}
git init ${PROJECT_DIR}
```

### 2. 生成 CLAUDE.md

读取 `references/CLAUDE.md.template`，替换所有占位符：

- `{{PROJECT_NAME}}` → 用户输入的项目名称
- `{{PROJECT_DESCRIPTION}}` → 用户输入的描述
- `{{ROLES_LIST}}` → 角色名称列表，用 / 分隔
- `{{ROLES_TABLE}}` → 生成角色定义表格（Markdown table）
- `{{ROLES_DETAIL}}` → 生成每个角色的启动加载和职责详情
- `{{ARCHITECTURE_OVERVIEW}}` → 用户输入的架构描述

### 3. 生成 docs/project.md

从 `references/project.md.template` 复制，无需替换（内容是通用的）。

### 4. 生成其他文件

| 文件 | 内容 |
|------|------|
| `feature_list.json` | `[]`（空数组） |
| `claude-progress.txt` | 标题 + 空模板注释 |
| `docs/arch-decisions.md` | ADR 空模板 |
| `docs/env-notes.md` | 空模板 |
| `.gitignore` | 按语言生成（Python/TS/Go/Rust 各有默认） |
| `init.sh` | 基础初始化脚本（检查工具、创建目录） |
| `scripts/tmux-dev.sh` | 按角色数量生成 tab/pane 布局 |
| `.claude/rules/session.md` | session 管理规则 |

### 5. tmux 布局生成规则

根据角色数量自动调整：

- **1 角色**：单 tab，左右分屏
- **2-3 角色**：tab1（主）左右分屏 + tab2（dev）按角色数分屏
- **4-6 角色**：tab1（leader）左右分屏 + tab2（dev）4 分屏 + tab3（monitor）左右分屏

### 6. .gitignore 语言模板

**Python:**
```
__pycache__/
*.pyc
*.egg-info/
dist/
.venv/
```

**TypeScript:**
```
node_modules/
dist/
.next/
```

**Go:**
```
/bin/
/vendor/
```

**Rust:**
```
/target/
```

通用部分（所有语言）：
```
store/
.env
*.conf
!*.conf.example
.DS_Store
.idea/
.vscode/
*.swp
```

## 生成完成后

输出摘要：

```
项目已创建：${PROJECT_DIR}

文件清单：
  CLAUDE.md          — 项目总纲（已填充）
  docs/project.md    — 执行规范
  feature_list.json  — 功能追踪（空）
  ...

下一步：
  1. cd ${PROJECT_DIR}
  2. 用 Claude Code 打开，它会自动读取 CLAUDE.md
  3. Claude 会问你"我是哪个角色？"，选择后开始工作
```
