# meta/docs 初始化

## 依赖
- 无

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/docs"
cp files/project.md          "$PROJECT_DIR/docs/project.md"
cp files/arch-decisions.md   "$PROJECT_DIR/docs/arch-decisions.md"
```

## 验收
```bash
test -f "$PROJECT_DIR/docs/project.md"
test -f "$PROJECT_DIR/docs/arch-decisions.md"
```
