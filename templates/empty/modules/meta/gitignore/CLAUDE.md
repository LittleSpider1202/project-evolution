# meta/gitignore — `.gitignore` 模板

## 职责边界
- 提供项目根 `.gitignore`
- 覆盖 Python + Node + 运行时数据 + IDE/系统垃圾文件

## 内部约定
- `store/` 是运行时数据目录，必须 ignore
- `.env` ignore，但 `.env.example` 不能 ignore
- 不 ignore `package-lock.json` / `pnpm-lock.yaml` / `uv.lock`（锁版本要进 git）

## 依赖
- 上游：`tooling/init-runner` 在初始化时拷贝
- 下游：所有 git 操作都依赖此文件

## 禁止
- 不 ignore CLAUDE.md / docs / scripts
