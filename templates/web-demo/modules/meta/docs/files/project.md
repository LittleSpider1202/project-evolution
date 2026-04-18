# 项目执行规范

定义多 session 并行开发的执行规范、交接流程和质量约束。

---

## Session 生命周期

### 启动（强制）

1. 读 `CLAUDE.md`
2. 用 AskUserQuestion 询问用户："我是哪个角色？"（架构师 / 开发者 / 测试员）
3. 按角色"启动加载"清单加载上下文
4. 读 `claude-progress.txt`，检查前任 session 遗留
5. 如有遗留且属于自己角色，主动提出补位
6. 不加载角色清单之外的文件

### 执行中

#### 工程级别

| 级别 | 判断标准 | 流程 |
|------|---------|------|
| simple | 单文件，1-2 处改动 | 直接做 → 测试 → commit |
| medium | 跨模块，3-5 文件 | /plan → 实现 → 测试 → commit |
| complex | 架构级，多模块联调 | /plan → 实现 → /code-review → 测试 → commit |

#### 需求不清晰时

**先切 Plan 模式与用户对齐**，不能自行脑补。

#### Feature 执行约束

- 一次只做一个 feature
- 只执行 module 等于自己角色的 feature
- 遇到 `depends_on` 未完成的 feature → 跳过
- 用 `git log --oneline -10` 看最近进度

#### 跨角色协作

- 只修改自己职责范围内的文件
- 依赖其他模块时不要自己做：
  1. 在 `feature_list.json` 中确认 module 归属
  2. 加 `depends_on` 字段标注依赖
  3. 跳过被阻塞的 feature
  4. 在 `claude-progress.txt` 留言通知对应角色

### 结束前（强制）

1. 所有代码已 commit
2. 更新 `claude-progress.txt`（格式见下）
3. 应用处于可运行状态（`bash scripts/tmux-dev.sh` → 前后端可访问）
4. 更新 `feature_list.json` 中对应 feature 的 `passes` 状态

---

## claude-progress.txt 格式

每个 session 结束时追加一个条目：

```markdown
## YYYY-MM-DD - {角色} session: {一句话概要}

### 角色
{角色名}

### 本 session 完成
- {commit hash} — {做了什么}

### 遗留问题
- {未完成的工作 / 已知 bug / 注意事项}

### 下一步
- {建议后续 session 做什么}

### 给 {其他角色} 的消息
- {需要其他角色知道的事}
```

约束：
- **遗留问题必须写明**——后续 session 靠这个判断补位
- **下一步必须可执行**——不能只写"继续开发"
- 跨角色依赖时，**给对应角色留言**

---

## Session 交接（补位机制）

新 session 启动后：
1. 读 `claude-progress.txt` 最新条目
2. 检查前任是否完成"结束前"清单：
   - `git status` 是否干净？
   - `feature_list.json` 是否已更新？
   - `claude-progress.txt` 是否有该 session 的记录？
3. 如有遗留：
   - 属于自己角色 → 主动告知用户并提出补位
   - 不属于自己 → 跳过，但在自己的 progress 中标注
4. 补位仅限"结束前"清单（commit + 更新 progress + 更新 feature_list），不续开发新功能

---

## 质量约束

### 卡点处理

遇到以下情况，**主动中断询问用户**：

- 需要真实凭证（API key / 账号密码）
- 架构设计有歧义，多种实现都说得通
- 依赖上游模块未实现，硬编码会引入技术债
- 测试无法在当前环境运行

**原则：合理性 > 完成度。**

### 编码规范

- 类型注解：公开函数必须标注参数和返回值
- 异常处理：捕获具体异常类型，禁止裸 `except:`
- 文件编码：显式 `encoding="utf-8"`
- Python：PEP 8 | TypeScript：项目 ESLint 配置

### 禁止事项

- 禁止跳过 Session 启动步骤
- 禁止未通过测试就标记 `passes: true`
- 禁止留下无法运行的代码就结束 session
- 禁止一次性实现多个 feature
- 禁止引入 Docker/PostgreSQL/Redis 等重依赖（demo 阶段保持轻量）
