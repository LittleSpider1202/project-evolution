# 端口检测算法

SKILL.md 在创建项目时主动检测空闲端口，避免与已运行服务冲突。

## 原理

每个 manifest.json 声明 `ports` 段，列出本项目类型所需的端口变量及"首选端口"。SKILL.md 按以下算法分配实际端口：

```
对每个 PORT_VAR (如 BACKEND_PORT, FRONTEND_PORT):
  port = preferred
  while port < preferred + scan_range:
      if 端口空闲: 用此端口，break
      port += 1
  否则: 报错退出（推荐用户先释放冲突服务）
```

## 检测端口空闲的实现

### 推荐：bash + lsof（macOS / Linux）

```bash
find_free_port() {
    local start=$1
    local range=${2:-100}
    local port=$start
    while [ $port -lt $((start + range)) ]; do
        if ! lsof -nP -iTCP:$port -sTCP:LISTEN >/dev/null 2>&1; then
            echo $port
            return 0
        fi
        port=$((port + 1))
    done
    echo "✗ 在 [$start, $((start+range))) 范围内找不到空闲端口" >&2
    return 1
}

BACKEND_PORT=$(find_free_port 8000)
FRONTEND_PORT=$(find_free_port 3000)
```

### 备选：python（跨平台，无需 lsof）

```python
import socket

def find_free_port(start: int, scan_range: int = 100) -> int:
    for port in range(start, start + scan_range):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
            try:
                s.bind(("127.0.0.1", port))
                return port
            except OSError:
                continue
    raise RuntimeError(f"no free port in [{start}, {start+scan_range})")
```

## SKILL.md 集成位置

在引导流程的「确认 → 生成」之间，新增「端口分配」步骤：

```
Step 1   选项目类型
Step 2   名称 + 路径
Step 3   架构概览
Step 4   ECC 工具链
Step 5   tmux 短指令名
Step 6   汇总确认
   ↓
Step X   【自动】端口分配（无交互）
   - 读 manifest.json 的 ports 段
   - 按 find_free_port 检测每个端口
   - 把分配结果写入环境变量传给各模块 init.md
   ↓
Step Y   【自动】拉模块 → 执行 init.md → 写元数据
```

## 元数据持久化

分配结果写入 `.claude/project-create.json`：

```json
{
  "ports": {
    "BACKEND_PORT": 8765,
    "FRONTEND_PORT": 3456
  }
}
```

后续 `/project-create sync` 或 `tmux` 操作可从此读取。
