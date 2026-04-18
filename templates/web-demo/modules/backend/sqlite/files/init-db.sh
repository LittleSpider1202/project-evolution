#!/usr/bin/env bash
# 初始化 SQLite 数据库
# 用法：bash scripts/init-db.sh
set -e

DB_PATH="${DATABASE_PATH:-store/data/app.db}"
SCHEMA_PATH="src/backend/dao/schema.sql"

mkdir -p "$(dirname "$DB_PATH")"

if [ -f "$SCHEMA_PATH" ]; then
    sqlite3 "$DB_PATH" < "$SCHEMA_PATH"
    echo "✓ 数据库已初始化: $DB_PATH"
else
    echo "✗ schema 不存在: $SCHEMA_PATH" >&2
    exit 1
fi
