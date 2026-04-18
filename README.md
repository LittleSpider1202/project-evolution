# project-evolution

> 项目进化论 — 让每一个新项目都站在过往所有项目的肩膀上

一个让"开新项目"从手工搭脚手架升级为"学习 + 沉淀 + 推荐 + 一键落地"的工程演进系统。

---

## 四大能力

### 1. 学习 — 自动学习开源项目工程实践

输入一个 GitHub 地址，自动 clone、扫描、分析项目的：
- 目录结构与分层逻辑
- 项目管理方式（README / CLAUDE.md / docs / CI）
- 测试策略、构建流程、发布机制
- 优点和不足的总结

由 `skills/project-learn/` 提供。

### 2. 知识库 — Obsidian 第二大脑

学习成果沉淀到 `knowledge/` 目录，按 Obsidian 友好的格式组织（双链、标签、结构化笔记），形成"项目第二大脑"。

可直接用 Obsidian 打开 `knowledge/` 目录浏览、检索、链接。

### 3. 脚手架 — 引导式部署最小落地方案

按沉淀的项目类型脚手架，引导式创建新项目：
- 选项目类型 → 自动拉模块 → 一键 init.sh + tmux 开发环境
- 每个项目类型自包含一组模块（积木），自由演进
- 创建出的项目"开箱即跑"（前后端可访问 / 数据库初始化好）

由 `skills/project-create/` 提供。

### 4. 推荐 — 基于场景的技术选型推荐

根据用户的需求场景（团队规模 / 性能要求 / 部署目标 / 业务类型），结合 `knowledge/` 沉淀的经验，给出技术选型推荐。

由 `skills/project-recommend/` 提供（待开发）。

---

## 仓库结构

```
project-evolution/
├── skills/                          # 4 个核心 skill
│   ├── project-learn/               # 能力 1：学习开源项目
│   ├── project-create/              # 能力 3：脚手架部署
│   └── project-recommend/           # 能力 4：技术选型推荐 (待开发)
│
├── knowledge/                       # 能力 2：Obsidian 知识库
│   ├── projects/<name>/             # 按学习的项目分目录
│   └── topics/                      # 按主题横向汇总
│
└── templates/                       # 能力 3 的脚手架库
    ├── web-demo/
    │   ├── manifest.json            # 模块清单 + 角色 + 模型映射
    │   └── modules/                 # 模块（积木）
    │       ├── backend/
    │       ├── frontend/
    │       ├── meta/
    │       └── tooling/
    │
    └── plugins/
        ├── manifest.json
        └── modules/
```

每个项目类型自包含所有模块，相互独立可演进。

后续模块复用率上升时再抽出 `common/` 模块库，让 templates 通过引用使用。

---

## 模块标准结构

```
modules/<bucket>/<name>/
├── CLAUDE.md           # 长期规范（模块怎么写代码）
├── init.md             # 一次性初始化指令（依赖/配置/建库）
└── files/              # 模块代码模板（可选）
```

## 项目类型 = manifest.json

`templates/<type>/manifest.json` 列出包含哪些模块、角色清单、模型映射。

新建项目时 skill 按 manifest 拉模块 → 拷 files → 执行 init.md → 写元数据 `.claude/modules.json`。

---

## 进化飞轮

```
学习开源项目  →  沉淀到 knowledge/  →  抽出可复用模式  →  落到 templates/
     ↑                                                              │
     └──────  推荐 / 创建新项目时复用 ←─────────────────────────────┘
```

时间越久，知识库越厚，模板越成熟，新项目启动越快越稳。
