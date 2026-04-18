#!/usr/bin/env python3
"""提取 init.md 中指定章节下的所有 bash 代码块。

用法：
    extract-bash.py <init.md> [section_title]

默认 section_title = "安装命令"，可改为"验收"等。

输出：将所有 ```bash ... ``` 块的内容拼接打印到 stdout。
不假设 markdown 标题层级，只匹配 "## <title>"。
对中文标题、嵌套缩进、CRLF 都健壮。
"""
from __future__ import annotations

import re
import sys
from pathlib import Path


def extract(content: str, section: str) -> list[str]:
    # 匹配 "## <section>" 到下一个 "## " 或文件结尾
    section_re = re.compile(
        r"^##\s+" + re.escape(section) + r"\s*\n(.*?)(?=\n##\s|\Z)",
        re.DOTALL | re.MULTILINE,
    )
    m = section_re.search(content)
    if not m:
        return []
    body = m.group(1)
    # 提取该段下所有 ```bash 块
    return re.findall(r"```bash\s*\n(.*?)\n```", body, re.DOTALL)


def main() -> int:
    if len(sys.argv) < 2:
        sys.stderr.write("usage: extract-bash.py <init.md> [section_title]\n")
        return 2

    init_md = Path(sys.argv[1])
    section_title = sys.argv[2] if len(sys.argv) >= 3 else "安装命令"

    if not init_md.exists():
        sys.stderr.write(f"file not found: {init_md}\n")
        return 1

    content = init_md.read_text(encoding="utf-8")
    blocks = extract(content, section_title)

    if not blocks:
        sys.stderr.write(
            f"warning: 在 {init_md} 找不到 '## {section_title}' 段或段内无 ```bash 块\n"
        )
        return 0

    for block in blocks:
        sys.stdout.write(block.rstrip() + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
