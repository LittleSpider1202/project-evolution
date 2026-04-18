# tooling/init-runner 初始化

## 依赖
- 无

## 安装命令
```bash
cp files/init.sh "$PROJECT_DIR/init.sh"
chmod +x "$PROJECT_DIR/init.sh"
```

## 验收
```bash
test -x "$PROJECT_DIR/init.sh"
```
