# knowledge

由 `skills/project-learn/` 学习开源项目沉淀出的工程实践笔记。

## 组织方式

```
knowledge/
├── <project-name>/         # 按项目分目录
│   ├── overview.md          # 项目概述 + 适用场景
│   ├── structure.md         # 目录结构 + 分层逻辑
│   ├── workflow.md          # 开发流程 / CI / 测试策略
│   └── lessons.md           # 可借鉴 + 不可借鉴的点
└── topics/                  # 按主题横向汇总（后续）
    ├── multi-session.md
    ├── tdd-loop.md
    └── ...
```

笔记的目标：
- 让 `skills/project-create/` 在新项目类型设计时直接参考
- 沉淀复用模式 → 抽进 `templates/` 或 `common/`
