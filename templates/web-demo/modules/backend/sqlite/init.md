# backend/sqlite 初始化

## 依赖
- 系统：sqlite3 可执行文件
- `backend/fastapi` 必须先装

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/src/backend/dao"
mkdir -p "$PROJECT_DIR/store/data"
mkdir -p "$PROJECT_DIR/scripts"

cp files/__init__.py    "$PROJECT_DIR/src/backend/dao/__init__.py"
cp files/connection.py  "$PROJECT_DIR/src/backend/dao/connection.py"
cp files/schema.sql     "$PROJECT_DIR/src/backend/dao/schema.sql"
cp files/init-db.sh     "$PROJECT_DIR/scripts/init-db.sh"
chmod +x                "$PROJECT_DIR/scripts/init-db.sh"

# 建库 + 跑 schema（init-db.sh 用相对路径，必须在 PROJECT_DIR 下执行）
( cd "$PROJECT_DIR" && bash scripts/init-db.sh )
```

## 配置项
- `.env` 中 `DATABASE_PATH`（默认 `store/data/app.db`）

## 验收
```bash
test -f "$PROJECT_DIR/store/data/app.db"
sqlite3 "$PROJECT_DIR/store/data/app.db" "PRAGMA foreign_keys;"
# 期望: 1
```
