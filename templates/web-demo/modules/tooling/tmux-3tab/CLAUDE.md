# tooling/tmux-3tab — tmux 开发环境脚本

## 职责边界
- 提供 `scripts/tmux-dev.sh`
- 一键启动 3 tab × 2 pane 固定布局，每个 tab 对应一个角色

## 布局

```
Tab 1 [架构师]                 Tab 2 [开发者]                 Tab 3 [测试员]
┌──────────┬──────────┐        ┌──────────┬──────────┐        ┌──────────┬──────────┐
│  claude  │  free    │        │  claude  │ uvicorn  │        │  codex   │ pnpm dev │
│  opus 4.7│ pane     │        │ sonnet 4.6│ backend │        │ gpt-5.4  │ frontend │
└──────────┴──────────┘        └──────────┴──────────┘        └──────────┴──────────┘
                                          (后端 dev server)              (前端 dev server)
```

## 内部约定
- session 名 = 项目短指令（如 `farmer`）
- 已存在 session 时直接 attach（不重建）
- 所有 pane 启动时 cd 到项目根
- 角色 pane 用 `tmux send-keys` 发送启动命令但**不带回车**（让用户确认后手动启动）—— 防止 tmux 启动时 claude/codex 还在初始化导致命令丢失

## 依赖
- 上游：tmux 3+ 已安装
- 下游：用户运行 `<短指令>` 命令时调用（短指令是 alias，由 `tooling/alias` 注册）

## 禁止
- 禁止硬编码用户路径（用变量）
- 禁止把 SESSION 名写死（应该是模板，由 SKILL.md 替换）
