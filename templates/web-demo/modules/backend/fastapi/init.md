# backend/fastapi 初始化

## 依赖
- python>=3.10
- uv（包管理）

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/src/backend"
cp files/main.py        "$PROJECT_DIR/src/backend/main.py"
cp files/pyproject.toml "$PROJECT_DIR/src/backend/pyproject.toml"
cp files/.env.example   "$PROJECT_DIR/.env.example"

cd "$PROJECT_DIR/src/backend"
uv venv
uv pip install -e .
```

## 配置项
- `.env` 可选环境变量：`BACKEND_PORT`（默认 8000），`CORS_ORIGINS`（默认 http://localhost:3000）

## 验收
```bash
cd "$PROJECT_DIR/src/backend"
source .venv/bin/activate
python -c "from main import app; print(app.title)"
# 期望: web-demo backend
```
