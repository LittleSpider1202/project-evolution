# backend/api 初始化

## 依赖
- `backend/fastapi` 必须先装（提供 main.py 注册路由的入口）

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/src/backend/api"
cp files/health.py     "$PROJECT_DIR/src/backend/api/health.py"
cp files/__init__.py   "$PROJECT_DIR/src/backend/api/__init__.py"
```

## 验收
```bash
cd "$PROJECT_DIR/src/backend"
source .venv/bin/activate
python -c "from api.health import router; print(router.routes[0].path)"
# 期望: /health
```
