# meta/gitignore 初始化

## 依赖
- 无

## 安装命令
```bash
cp files/.gitignore "$PROJECT_DIR/.gitignore"
```

## 验收
```bash
test -f "$PROJECT_DIR/.gitignore"
grep -q "store/" "$PROJECT_DIR/.gitignore"
grep -q "node_modules/" "$PROJECT_DIR/.gitignore"
```
