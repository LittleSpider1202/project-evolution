# meta/root-claudemd — 根 CLAUDE.md 模板

## 职责边界
- 提供项目根 `CLAUDE.md` 模板
- 负责"项目总纲"——角色总表 + 模型映射 + Session 启动/结束清单 + 子目录治理导航
- **不**包含模块级规范（那是各模块自己的 CLAUDE.md 的事）

## 外部接口
- 由 `tooling/init-runner` 在初始化时拷贝到项目根

## 内部约定
- 占位符：`{{PROJECT_NAME}}` / `{{ROLES_TABLE}}` / `{{MODULES_LIST}}`，由 SKILL.md 在拷贝时替换
- 文件路径：`files/CLAUDE.md.template` → 项目根 `CLAUDE.md`

## 依赖
- 上游：被 SKILL.md 调用（创建项目时）
- 下游：所有 session 启动时第一个读取的文件

## 禁止
- 不放具体业务规范（业务规范属于各模块 CLAUDE.md）
- 不放变化频繁的内容（changelog / 进度等放 `claude-progress.txt`）
