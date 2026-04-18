# meta/feature-list 初始化

## 依赖
- 无

## 安装命令
```bash
cp files/feature_list.json   "$PROJECT_DIR/feature_list.json"
cp files/claude-progress.txt "$PROJECT_DIR/claude-progress.txt"
sed -i '' "s/{{PROJECT_NAME}}/${PROJECT_NAME}/g" "$PROJECT_DIR/claude-progress.txt"
```

## 验收
```bash
test -f "$PROJECT_DIR/feature_list.json"
test -f "$PROJECT_DIR/claude-progress.txt"
python3 -c "import json; json.load(open('$PROJECT_DIR/feature_list.json'))"
```
