#!/usr/bin/env bash
# 按 manifest.ports 段检测空闲端口
#
# 用法：find-ports.sh <manifest.json>
# 输出：env 风格行，可 source / eval
#   BACKEND_PORT=8001
#   FRONTEND_PORT=3000

set -u
MANIFEST="$1"

[ -f "$MANIFEST" ] || { echo "manifest 不存在: $MANIFEST" >&2; exit 1; }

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

# 如果 manifest 没有 .ports 段或 .ports 为空对象 → 直接静默退出
if ! jq -e 'has("ports") and (.ports | length > 0)' "$MANIFEST" >/dev/null 2>&1; then
    exit 0
fi

# 遍历 manifest.ports 对象的所有 key
for key in $(jq -r '.ports | keys[]' "$MANIFEST"); do
    preferred=$(jq -r ".ports[\"$key\"].preferred" "$MANIFEST")
    range=$(jq -r ".ports[\"$key\"].scan_range" "$MANIFEST")
    port=$(find_free_port "$preferred" "$range")
    if [ -z "$port" ]; then
        echo "✗ 端口 $key (起 $preferred) 找不到空闲" >&2
        exit 1
    fi
    echo "${key}=${port}"
done
