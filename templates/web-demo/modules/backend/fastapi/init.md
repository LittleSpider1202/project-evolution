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

# 替换占位符（端口由 SKILL.md 检测分配）
sed -i '' "s/{{BACKEND_PORT}}/${BACKEND_PORT}/g"   "$PROJECT_DIR/.env.example"
sed -i '' "s/{{FRONTEND_PORT}}/${FRONTEND_PORT}/g" "$PROJECT_DIR/.env.example"

cd "$PROJECT_DIR/src/backend"
uv venv
uv pip install -e .
```

## 配置项
- `BACKEND_PORT` — 后端监听端口（由 SKILL.md 端口检测分配，默认尝试 8000）
- `FRONTEND_PORT` — 前端监听端口（写入 CORS_ORIGINS）

## 验收
```bash
cd "$PROJECT_DIR/src/backend"
source .venv/bin/activate
python -c "from main import app; print(app.title)"
# 期望: web-demo backend
```
