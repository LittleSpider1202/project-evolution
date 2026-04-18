# frontend/nextjs 初始化

## 依赖
- node>=18
- pnpm

## 安装命令
```bash
mkdir -p "$PROJECT_DIR/src/frontend/app"
cp files/package.json       "$PROJECT_DIR/src/frontend/package.json"
cp files/next.config.js     "$PROJECT_DIR/src/frontend/next.config.js"
cp files/tsconfig.json      "$PROJECT_DIR/src/frontend/tsconfig.json"
cp files/tailwind.config.ts "$PROJECT_DIR/src/frontend/tailwind.config.ts"
cp files/postcss.config.js  "$PROJECT_DIR/src/frontend/postcss.config.js"
cp files/app/layout.tsx     "$PROJECT_DIR/src/frontend/app/layout.tsx"
cp files/app/page.tsx       "$PROJECT_DIR/src/frontend/app/page.tsx"
cp files/app/globals.css    "$PROJECT_DIR/src/frontend/app/globals.css"

# 替换占位符
sed -i '' "s/{{PROJECT_NAME}}/${PROJECT_NAME}/g"   "$PROJECT_DIR/src/frontend/app/page.tsx"
sed -i '' "s/{{PROJECT_NAME}}/${PROJECT_NAME}/g"   "$PROJECT_DIR/src/frontend/package.json"
sed -i '' "s/{{FRONTEND_PORT}}/${FRONTEND_PORT}/g" "$PROJECT_DIR/src/frontend/package.json"
sed -i '' "s/{{BACKEND_PORT}}/${BACKEND_PORT}/g"   "$PROJECT_DIR/src/frontend/next.config.js"

cd "$PROJECT_DIR/src/frontend"
pnpm install
```

## 配置项
- `PROJECT_NAME` — 项目名（替换 page.tsx + package.json）
- `BACKEND_PORT` — 后端端口（写入 next.config.js 的 rewrites）
- `FRONTEND_PORT` — 前端端口（写入 package.json 的 dev/start 脚本）

## 验收
```bash
test -f "$PROJECT_DIR/src/frontend/node_modules/.package-lock.json"
test -f "$PROJECT_DIR/src/frontend/app/page.tsx"
grep -q "$PROJECT_NAME" "$PROJECT_DIR/src/frontend/app/page.tsx"
grep -q "${BACKEND_PORT}" "$PROJECT_DIR/src/frontend/next.config.js"
```
