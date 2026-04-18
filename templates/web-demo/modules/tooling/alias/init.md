# tooling/alias 初始化

## 依赖
- `tooling/tmux-3tab` 必须先装

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/scripts"
cp files/install-alias.sh "$PROJECT_DIR/scripts/install-alias.sh"

# 替换占位符
sed -i '' "s/{{SHORTCUT}}/${SHORTCUT}/g"          "$PROJECT_DIR/scripts/install-alias.sh"
sed -i '' "s|{{PROJECT_DIR}}|${PROJECT_DIR}|g"    "$PROJECT_DIR/scripts/install-alias.sh"

chmod +x "$PROJECT_DIR/scripts/install-alias.sh"
```

## 验收
```bash
test -x "$PROJECT_DIR/scripts/install-alias.sh"
```

注：本脚本不在 `init.sh` 中自动运行——需要用户主动跑 `bash scripts/install-alias.sh` 才会修改 `~/.zshrc`。
