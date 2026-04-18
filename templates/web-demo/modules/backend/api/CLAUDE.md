# backend/api — API 路由模块

## 职责边界
- 一个文件 = 一个业务子域的路由（如 `health.py` / `users.py` / `orders.py`）
- 路由 → 解析参数 → 委托 service → 返回响应
- **不**在路由文件里写业务逻辑（业务逻辑在 service 层）
- **不**在路由文件里直接访问数据库（数据访问在 dao 层）

## 外部接口
- 每个文件 export 一个 `router: APIRouter`
- 由 `main.py` 通过 `app.include_router(router)` 注册

## 内部约定

### 文件命名
- 单数：`health.py`、`user.py`（如果是单个资源）
- 复数：`users.py`、`orders.py`（如果是资源集合）

### 路由命名
- 路径：`/api/{resource}`（除了 `/health` 这种系统级端点）
- HTTP 方法：标准 RESTful（GET/POST/PUT/DELETE）

### 响应格式
- 成功：直接返回 dict 或 pydantic model
- 失败：抛 `HTTPException(status_code=..., detail=...)`，不要返回 `{"error": ...}` 这种自定义格式

### 参数验证
- 用 Pydantic model 接收 body
- 用 `Query(...)` / `Path(...)` 接收 query/path 参数

## 依赖
- 上游：`backend/fastapi`（注册路由）
- 下游：`backend/services`（业务逻辑） / `backend/sqlite`（数据访问）

## 禁止
- 禁止在路由里写超过 10 行的业务逻辑（抽到 service）
- 禁止在路由里 print（用 logging）
- 禁止吞异常（要么抛 HTTPException，要么 raise）
