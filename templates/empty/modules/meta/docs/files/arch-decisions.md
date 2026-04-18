# 架构决策记录（ADR）

记录项目中重要的架构决策。每条采用 ADR 格式，按时间顺序追加。

---

## ADR-001 — 多 session 并行开发架构（架构师 / 开发者 / 测试员）

**Status:** Accepted

**Date:** {{INIT_DATE}}

**Context:**
项目采用 Claude Code 多角色 session 并行开发。需要明确角色分工、模型分配和文件权限边界。

**Decision:**
- 三个角色：架构师（claude-opus-4-7）/ 开发者（claude-sonnet-4-6）/ 测试员（codex）
- 每个角色一个 tmux tab，文件写权限互斥
- 共享文件：`CLAUDE.md` / `feature_list.json` / `claude-progress.txt`

**Consequences:**
- 优点：分工清晰，模型按能力分配，避免单 session context 爆炸
- 代价：跨角色协作依赖 progress.txt 异步交接，可能有时序问题

---

<!-- 后续决策追加在这里：

## ADR-002 — {决策标题}

**Status:** Accepted | Proposed | Deprecated | Superseded by ADR-N

**Date:** YYYY-MM-DD

**Context:**
{背景}

**Decision:**
{做什么}

**Consequences:**
{影响}

-->
