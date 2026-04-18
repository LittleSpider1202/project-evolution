# tooling/alias — 短指令注册脚本

## 职责边界
- 提供 `scripts/install-alias.sh`
- 让用户在终端任何地方敲 `<短指令>` 就能 attach 进 tmux 开发环境

## 内部约定
- 安全追加：不直接覆写 `~/.zshrc`，只在末尾追加（带 marker 注释，便于卸载）
- 检测重复：如果同名 alias 已存在，提示用户手动处理
- 兼容 zsh 和 bash（自动检测 shell）

### 写入 .zshrc 的内容格式

```bash
# >>> project-evolution alias: <SHORTCUT> >>>
alias <SHORTCUT>='bash {{PROJECT_DIR}}/scripts/tmux-dev.sh'
# <<< project-evolution alias: <SHORTCUT> <<<
```

## 依赖
- 上游：`tooling/tmux-3tab`（提供被 alias 调用的 tmux-dev.sh）
- 下游：用户运行后 `source ~/.zshrc` 生效

## 禁止
- 禁止默默修改用户 rc 文件而不告知
- 禁止覆盖已有 alias
