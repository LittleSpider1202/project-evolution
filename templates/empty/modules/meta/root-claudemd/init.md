# meta/root-claudemd 初始化

## 依赖
- 无

## 安装命令
```bash
# 由 SKILL.md 在创建项目时执行（不通过 init.sh 重跑）
# 把 files/CLAUDE.md.template 拷贝到项目根，并替换占位符
cp files/CLAUDE.md.template "$PROJECT_DIR/CLAUDE.md"
sed -i '' "s/{{PROJECT_NAME}}/${PROJECT_NAME}/g" "$PROJECT_DIR/CLAUDE.md"
```

## 配置项
- `PROJECT_NAME`：项目名称（创建时输入）

## 验收
```bash
test -f "$PROJECT_DIR/CLAUDE.md"
grep -q "$PROJECT_NAME" "$PROJECT_DIR/CLAUDE.md"
```
