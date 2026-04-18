# meta/feature-list — 功能追踪 + 进度日志

## 职责边界
- 提供项目根 `feature_list.json`（功能进度追踪）
- 提供项目根 `claude-progress.txt`（session 交接日志）

## 内部约定

### feature_list.json 格式
```json
[
  {
    "index": 1,
    "module": "backend/api",
    "level": "simple",
    "description": "...",
    "depends_on": [],
    "steps": ["Step 1: ...", "Step 2: ..."],
    "passes": false
  }
]
```
- `index` — 自增 ID
- `module` — 归属角色或模块（如 `backend/api`、`frontend`、`arch`）
- `level` — `simple` / `medium` / `complex`
- `depends_on` — 依赖的 feature index 列表
- `passes` — 是否完成（测试通过 + commit）

### claude-progress.txt
- 追加式日志，每个 session 结束追加一条
- 格式见 `docs/project.md` 的"claude-progress.txt 格式"段

## 依赖
- 上游：`tooling/init-runner` 拷贝
- 下游：架构师维护 `feature_list.json`，所有角色追加 `claude-progress.txt`

## 禁止
- 不在 `feature_list.json` 里写实现细节（实现细节在 commit message 和 progress 里）
- 不修改 `claude-progress.txt` 的历史条目（只追加）
