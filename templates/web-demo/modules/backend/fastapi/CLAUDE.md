# backend/fastapi — FastAPI 后端骨架

## 职责边界
- 提供后端入口 `main.py`（创建 FastAPI app + CORS + 注册路由）
- 提供 `pyproject.toml`（依赖 + 脚本）
- 提供 `.env.example`（环境变量占位）
- **不**提供具体业务路由（那是 `backend/api` 的事）
- **不**提供数据访问（那是 `backend/sqlite` 的事）

## 外部接口
- `app` 对象（`main:app`）— 由 uvicorn 启动
- 启动命令：`uvicorn main:app --reload --port 8000`

## 内部约定
- 端口固定 8000（与前端 CORS 配置一致）
- CORS 允许 `http://localhost:3000`（前端默认端口）
- 所有路由通过 `app.include_router(...)` 注册（路由文件在 `api/`）
- 环境变量读取走 `os.environ.get(KEY, default)`，不引入 pydantic-settings 等额外库

## 依赖
- 上游：项目根目录
- 下游：`backend/api`（注册路由）/ `backend/sqlite`（数据访问）

## 禁止
- 禁止把业务路由直接写在 `main.py`
- 禁止全局可变状态（每个请求自有 scope）
