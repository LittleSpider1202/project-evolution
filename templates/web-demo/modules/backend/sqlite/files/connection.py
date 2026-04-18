"""SQLite 连接管理。

提供 get_conn() 函数，所有数据访问统一走这里。
"""
from __future__ import annotations

import os
import sqlite3
from pathlib import Path

DEFAULT_PATH = "store/data/app.db"


def _resolve_db_path() -> Path:
    raw = os.environ.get("DATABASE_PATH", DEFAULT_PATH)
    path = Path(raw)
    if not path.is_absolute():
        # 相对于项目根（假设 cwd 为项目根）
        path = Path.cwd() / path
    path.parent.mkdir(parents=True, exist_ok=True)
    return path


def get_conn() -> sqlite3.Connection:
    """打开 SQLite 连接。

    - foreign_keys: ON
    - journal_mode: WAL
    - row_factory: Row（dict-like 访问）
    """
    conn = sqlite3.connect(_resolve_db_path())
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.execute("PRAGMA journal_mode = WAL")
    return conn
