# project-create

模块化项目脚手架库。配合 `~/.claude/skills/project-create/` skill 使用，让"开新项目"从手工搭脚手架变成"选积木 + 一键启动"。

## 仓库结构

```
project-create/
├── skills/
│   ├── project-create/               # 创建项目的 skill 源
│   │   └── SKILL.md
│   └── project-learn/                # 学习开源项目经验的 skill (待开发)
│       └── README.md
│
├── knowledge/                        # project-learn 沉淀的工程实践笔记
│   └── <project-name>/...
│
└── templates/                        # 项目类型库
    ├── web-demo/
    │   ├── manifest.json             # 模块清单 + 角色 + 模型映射
    │   └── modules/                  # 该类型的所有模块（积木）
    │       ├── backend/
    │       ├── frontend/
    │       ├── meta/                 # 项目治理（CLAUDE.md/docs/feature_list）
    │       └── tooling/              # 自动化脚本（init.sh/tmux/alias）
    │
    └── plugins/
        ├── manifest.json
        └── modules/
            └── ...
```

每个项目类型自包含所有模块，相互独立可演进。

后续项目类型增多、出现较多可复用模块时，再抽出 `common/` 模块库，让 templates 通过引用使用：

```
project-create/
├── common/                           # 共享模块（按需抽取）
│   ├── meta/feature-list/
│   ├── tooling/tmux-3tab/
│   └── mode/tcc/
└── templates/
    ├── web-demo/                     # manifest 可引用 common: 前缀的模块
    └── plugins/
```

## 模块标准结构

每个模块就是一个目录，含两个核心文件 + 可选代码文件：

```
modules/<bucket>/<name>/
├── CLAUDE.md           # 长期规范（这个模块怎么写代码）
├── init.md             # 一次性初始化指令（依赖/配置/建库）
└── files/              # 模块代码模板（可选）
```

## 项目类型 = manifest.json

`templates/<type>/manifest.json` 列出包含哪些模块、角色清单、模型映射。

新建项目时 skill 按 manifest 拉模块 → 拷 files → 执行 init.md → 写元数据 `.claude/modules.json`。

## 沉淀路径

在某个项目里改进了一个模块 → `/project-create extract` → 自动回流到这个仓库 → 下个项目自动获益。
