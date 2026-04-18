# backend/sqlite — SQLite 数据访问层

## 职责边界
- 提供 SQLite 连接函数 `get_conn()`
- 提供 schema.sql（建表 SQL，初始为空，由用户按需添加业务表）
- 提供 `init-db.sh` 脚本（建库 + 跑 schema）
- **不**包含 ORM（直接用 sqlite3 标准库）
- **不**包含具体业务表（业务表由开发者按需添加到 schema.sql）

## 外部接口
- `connection.py:get_conn() -> sqlite3.Connection` — 打开数据库连接
- `schema.sql` — 建表 SQL（执行后建立项目所需的所有表）

## 内部约定

### 连接管理
- 用 `sqlite3.connect(DATABASE_PATH)` 打开连接
- `PRAGMA foreign_keys = ON`
- `PRAGMA journal_mode = WAL`（并发友好）
- `row_factory = sqlite3.Row`（dict-like 访问）

### Schema 管理
- 业务表全部写在 `schema.sql`
- 表结构变更：手工编辑 `schema.sql` + 重跑 `bash scripts/init-db.sh`（demo 阶段不引入 alembic）
- 字段命名：`snake_case`
- 时间戳：`created_at INTEGER NOT NULL DEFAULT (unixepoch())`

### SQL 风格
- 关键字大写：`SELECT * FROM users WHERE id = ?`
- 参数化查询，禁止字符串拼接
- 单条查询 `cursor.fetchone()`，多条 `cursor.fetchall()`

## 依赖
- 上游：`backend/fastapi`（被 service 层调用）
- 下游：无（最底层）

## 禁止
- 禁止字符串拼接 SQL（SQL 注入风险）
- 禁止在业务代码里写 `sqlite3.connect()`，必须走 `get_conn()`
- 禁止吞 sqlite 异常
