-- 项目数据库 schema
--
-- 业务表请按需添加在下方。
-- 修改 schema 后重跑：bash scripts/init-db.sh

PRAGMA foreign_keys = ON;

-- 示例：取消注释并按需修改
-- CREATE TABLE IF NOT EXISTS users (
--     id          INTEGER PRIMARY KEY AUTOINCREMENT,
--     name        TEXT    NOT NULL,
--     created_at  INTEGER NOT NULL DEFAULT (unixepoch())
-- );
