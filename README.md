# project-evolution

> 项目进化论 — 让每一个新项目都站在过往所有项目的肩膀上

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

一个让"开新项目"从手工搭脚手架升级为"学习 + 沉淀 + 推荐 + 一键落地"的工程演进系统。

```bash
git clone https://github.com/LittleSpider1202/project-evolution.git
```

---

## Quick Start

```bash
# 1. 拉取本仓库（一次性）
git clone https://github.com/LittleSpider1202/project-evolution.git ~/workspace/code/project-evolution

# 2. 把 project-create skill 同步到你的 ~/.claude/skills/
mkdir -p ~/.claude/skills/project-create
cp ~/workspace/code/project-evolution/skills/project-create/SKILL.md \
   ~/.claude/skills/project-create/SKILL.md

# 3. 创建新项目（任选目录，目录名即项目名）
mkdir -p ~/workspace/code/my-app && cd ~/workspace/code/my-app
claude                            # 启动 Claude Code
> /project-create                  # 触发引导：5 步走完，自动生成可运行项目
```

---

## 四大能力

### 1. 学习 — 自动学习开源项目工程实践

输入一个 GitHub 地址，自动 clone、扫描、分析项目的：
- 目录结构与分层逻辑
- 项目管理方式（README / CLAUDE.md / docs / CI）
- 测试策略、构建流程、发布机制
- 优点和不足的总结

由 `skills/project-learn/` 提供（待开发）。

### 2. 知识库 — Obsidian 第二大脑

学习成果沉淀到 `knowledge/` 目录，按 Obsidian 友好的格式组织（双链、标签、结构化笔记），形成"项目第二大脑"。

可直接用 Obsidian 打开 `knowledge/` 目录浏览、检索、链接。

### 3. 脚手架 — 引导式部署最小落地方案 ✅

按沉淀的项目类型脚手架，引导式创建新项目：

- **5 步引导**：项目类型 / 自动取目录名 / 架构概览 / ECC 工具链 / tmux 短指令
- **端口自动检测**：8000/3000 被占用时自动找空闲端口（按 manifest.ports 扫描）
- **失败自动回滚**：任何模块 init 失败时 `rm -rf` 半成品目录，git 状态干净
- **dry-run 预览**：汇总确认前可先看完整命令清单
- **烟雾测试**：生成完后真起 uvicorn 测 `/health`，前后端启动验证
- **角色 + 模型映射**：架构师 (Opus 4.7) / 开发者 (Sonnet 4.6) / 测试员 (Codex)
- **tmux 一键开发环境**：3 tab × 2 pane，注册短指令到 `~/.zshrc`

由 `skills/project-create/` 提供 ✅。

### 4. 推荐 — 基于场景的技术选型推荐

根据用户的需求场景（团队规模 / 性能要求 / 部署目标 / 业务类型），结合 `knowledge/` 沉淀的经验，给出技术选型推荐。

由 `skills/project-recommend/` 提供（待开发）。

---

## 当前可用的项目类型

| 类型 | 用途 | 状态 |
|------|------|------|
| `web-demo` | 前后端 Web Demo（Next.js + FastAPI + SQLite，11 模块） | ✅ |
| `empty` | 空项目骨架（仅项目管理 + tmux + 角色框架，7 模块） | ✅ |

---

## 仓库结构

```
project-evolution/
├── README.md / LICENSE / CONTRIBUTING.md
│
├── docs/
│   └── ports.md                     # 端口检测算法说明
│
├── skills/                          # 4 个核心 skill
│   ├── project-create/              # 能力 3：脚手架部署 ✅
│   │   ├── SKILL.md                 # 引导逻辑（5 步 + 模式分流）
│   │   └── scripts/                 # 5 个 helper 脚本
│   │       ├── extract-bash.py      #   提取 init.md 的 bash 块（UTF-8 安全）
│   │       ├── find-ports.sh        #   端口检测
│   │       ├── check-alias.sh       #   短指令冲突检测
│   │       ├── generate.sh          #   生成阶段总封装（含 trap 回滚 + dry-run）
│   │       └── smoke-test.sh        #   烟雾测试
│   ├── project-learn/               # 能力 1：学习开源项目（待开发）
│   └── project-recommend/           # 能力 4：技术选型推荐（待开发）
│
├── knowledge/                       # 能力 2：Obsidian 知识库
│   ├── projects/<name>/             # 按学习的项目分目录
│   └── topics/                      # 按主题横向汇总
│
└── templates/                       # 能力 3 的脚手架库
    ├── web-demo/                    # 前后端 Web Demo
    │   ├── manifest.json            # 模块清单 + 角色 + 模型映射 + 端口段
    │   └── modules/                 # 11 个模块（积木）
    │       ├── backend/             #   fastapi / api / sqlite
    │       ├── frontend/            #   nextjs
    │       ├── meta/                #   gitignore / root-claudemd / docs / feature-list
    │       └── tooling/             #   init-runner / tmux-3tab / alias
    │
    └── empty/                       # 空项目骨架
        ├── manifest.json            # 无 ports 段（无前后端 server）
        └── modules/                 # 7 个模块（meta + tooling 子集）
```

每个项目类型自包含所有模块，相互独立可演进。后续模块复用率上升时再抽出 `common/` 模块库供 templates 引用。

---

## 模块标准结构

```
modules/<bucket>/<name>/
├── CLAUDE.md           # 长期规范（这个模块怎么写代码 / 边界 / 接口 / 约定）
├── init.md             # 一次性初始化指令（依赖 / 配置 / 建库 / 验收）
└── files/              # 模块代码模板（可选）
```

## 项目类型 = manifest.json

`templates/<type>/manifest.json` 列出包含哪些模块、角色清单、模型映射、端口段。

新建项目时 skill 按 manifest 拉模块 → 拷 files → 执行 init.md → 写元数据 `.claude/{modules.json,project-create.json}`。

---

## 进化飞轮

```
学习开源项目  →  沉淀到 knowledge/  →  抽出可复用模式  →  落到 templates/
     ↑                                                              │
     └──────  推荐 / 创建新项目时复用 ←─────────────────────────────┘
```

时间越久，知识库越厚，模板越成熟，新项目启动越快越稳。

---

## 贡献

见 [CONTRIBUTING.md](CONTRIBUTING.md) — 如何新增模块、新增项目类型、抽取 common 模块。

## License

[MIT](LICENSE)
