# 贡献模块指南

## 新增一个模块

```
templates/<type>/modules/<bucket>/<name>/
├── CLAUDE.md       # 必需 — 模块规范（边界/接口/约定）
├── init.md         # 必需 — 初始化指令（markdown 格式，含 bash code block）
└── files/          # 可选 — 模块代码文件
    └── ...
```

### CLAUDE.md 模板

```markdown
# {模块名} — {一句话定位}

## 职责边界
- 这个模块负责什么
- 不负责什么

## 外部接口
- 暴露给其他模块的函数/类/路由

## 内部约定
- 命名、分文件、错误处理风格

## 依赖
- 上游模块（被谁调用）
- 下游模块（调用谁）

## 禁止
- 不允许在这个模块出现的模式
```

### init.md 模板

```markdown
# {模块名} 初始化

## 依赖
- python>=3.10
- 系统：sqlite3

## 安装命令
\`\`\`bash
cd src/backend
uv add fastapi 'uvicorn[standard]'
\`\`\`

## 配置项
- `.env` 中需要 `DATABASE_URL`

## 初始化操作
\`\`\`bash
mkdir -p store/data
sqlite3 store/data/app.db < src/backend/dao/schema.sql
\`\`\`

## 验收
\`\`\`bash
curl localhost:8000/health
\`\`\`
```

## 新增一个项目类型

```
templates/<type>/
├── manifest.json
└── modules/...
```

格式见现有 `templates/web-demo/manifest.json` 参考。

## 抽取 common 模块（后续）

当某个模块在多个 templates 下重复出现，抽到顶层：

```
common/<bucket>/<name>/    ← 提取到这里
templates/web-demo/manifest.json    # src 改为 "common:<bucket>/<name>"
templates/plugins/manifest.json     # 同上
```

## 沉淀流程

在某个项目里改进了模块/新增了类型 → 用 `/project-create extract` skill 自动生成 PR 草稿。
