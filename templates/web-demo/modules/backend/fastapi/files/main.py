"""FastAPI 应用入口。

只负责创建 app + 配置 CORS + 注册路由。
不包含业务逻辑（业务逻辑在 api/ 下的子路由模块）。
"""
from __future__ import annotations

import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api.health import router as health_router

CORS_ORIGINS = os.environ.get(
    "CORS_ORIGINS", "http://localhost:3000"
).split(",")

app = FastAPI(title="web-demo backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health_router)
