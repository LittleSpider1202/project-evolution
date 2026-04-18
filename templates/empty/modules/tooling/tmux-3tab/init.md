# tooling/tmux-3tab 初始化

## 依赖
- tmux 3+

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/scripts"
cp files/tmux-dev.sh "$PROJECT_DIR/scripts/tmux-dev.sh"

# 替换占位符
sed -i '' "s/{{SESSION_NAME}}/${SHORTCUT}/g"      "$PROJECT_DIR/scripts/tmux-dev.sh"
sed -i '' "s|{{PROJECT_DIR}}|${PROJECT_DIR}|g"    "$PROJECT_DIR/scripts/tmux-dev.sh"
sed -i '' "s/{{BACKEND_PORT}}/${BACKEND_PORT}/g"  "$PROJECT_DIR/scripts/tmux-dev.sh"

chmod +x "$PROJECT_DIR/scripts/tmux-dev.sh"
```

## 配置项
- `SHORTCUT`：tmux session 名（即用户的短指令），如 `farmer`
- `PROJECT_DIR`：项目绝对路径
- `BACKEND_PORT`：后端端口（写入 uvicorn 启动命令）

## 验收
```bash
test -x "$PROJECT_DIR/scripts/tmux-dev.sh"
grep -q "$SHORTCUT" "$PROJECT_DIR/scripts/tmux-dev.sh"
```
