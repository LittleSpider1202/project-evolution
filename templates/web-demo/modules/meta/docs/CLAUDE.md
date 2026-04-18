# meta/docs — `docs/` 文档框架

## 职责边界
- 提供项目根 `docs/` 目录的基础文档框架
- 包含两份文件：
  - `project.md` — 项目执行规范（session 生命周期 / feature 管理 / claude-progress 格式 / 质量约束）
  - `arch-decisions.md` — ADR 架构决策记录模板

## 内部约定
- `project.md` 是规范，不是 changelog
- `arch-decisions.md` 用 ADR 格式（编号 + 状态 + 上下文 + 决策 + 影响）
- 每个新决策追加在文件末尾，旧决策不删除（可标 `Status: Superseded by ADR-N`）

## 依赖
- 上游：`tooling/init-runner` 在初始化时拷贝
- 下游：根 CLAUDE.md 中引用 `docs/project.md`

## 禁止
- 不放业务文档（业务文档放 README 或单独建目录）
- 不放进度日志（进度放 `claude-progress.txt`）
