# knowledge — 项目第二大脑

由 `skills/project-learn/` 学习开源项目沉淀的工程实践，按 Obsidian 友好格式组织。可直接用 Obsidian 打开本目录浏览/检索/链接。

## 组织方式

```
knowledge/
├── projects/                      # 按学习的项目分目录
│   └── <project-name>/
│       ├── overview.md            # 概述 + 适用场景
│       ├── structure.md           # 目录结构 + 分层逻辑
│       ├── workflow.md            # 开发流程 / CI / 测试策略
│       └── lessons.md             # 可借鉴 + 不可借鉴的点
│
└── topics/                        # 按主题横向汇总
    ├── multi-session.md           # 多 session 并行开发
    ├── tdd-loop.md                # TDD 工作流
    ├── plugin-pack.md             # 插件打包机制
    └── ...
```

## Obsidian 用法约定

- 双链：用 `[[projects/digital-farmer/structure]]` 风格引用其他笔记
- 标签：每篇笔记顶部 frontmatter 加 `tags: [frontend, multi-session]`
- 索引：`topics/` 下的笔记是入口，链接到具体 `projects/<name>/` 笔记

## 沉淀目标

- 让 `skills/project-create/` 在设计新项目类型时直接参考
- 让 `skills/project-recommend/` 推荐技术选型时调用
- 复用率高的模式 → 抽进 `../templates/<type>/modules/` 或未来的 `../common/`
