# frontend/nextjs — Next.js 前端骨架

## 职责边界
- 提供 Next.js 14 App Router 项目骨架
- 默认页面只显示 `Welcome to {{PROJECT_NAME}}`，不预设任何业务交互
- TypeScript + Tailwind CSS

## 外部接口
- 启动命令：`pnpm dev`（端口 3000）
- 构建命令：`pnpm build`
- 通过 `fetch('/api/...')` 调后端（前后端同源由开发者负责，可用 next.config 的 rewrites）

## 内部约定

### App Router 结构
- 路由：`app/<path>/page.tsx`
- 布局：`app/<path>/layout.tsx`
- 全局样式：`app/globals.css`

### 命名
- 组件：PascalCase（`UserCard.tsx`）
- 工具：camelCase（`fetchUser.ts`）
- 文件：组件用 PascalCase，其他用 kebab-case

### 类型
- 公开组件 props 用 type/interface 显式声明
- 不滥用 `any`（必要时用 `unknown` + 类型守卫）

### 样式
- Tailwind 优先
- 复杂样式抽 CSS module（`<name>.module.css`）
- 不写内联 style 字符串

## 依赖
- 上游：项目根
- 下游：调用 backend/api 的端点

## 禁止
- 禁止直接在 page.tsx 写超 100 行（拆组件）
- 禁止在客户端组件里硬编码后端 URL（用相对路径或环境变量）
- 禁止把 secret 放进 `NEXT_PUBLIC_*` 环境变量
