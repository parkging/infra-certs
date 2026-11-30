#!/usr/bin/env python3
"""리포 안 Markdown 문서의 상대 링크가 실제 파일을 가리키는지 검사한다."""
import os
import re
import sys

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
link = re.compile(r"\]\(([^)#\s]+)(#[^)]*)?\)")
bad = []
for d, dirs, files in os.walk(root):
    dirs[:] = [x for x in dirs if x not in (".git", "collections")]
    for f in files:
        if not f.endswith(".md"):
            continue
        p = os.path.join(d, f)
        with open(p, encoding="utf-8") as fh:
            for n, line in enumerate(fh, 1):
                for m in link.finditer(line):
                    t = m.group(1)
                    if t.startswith(("http://", "https://", "mailto:")):
                        continue
                    if not os.path.exists(os.path.normpath(os.path.join(d, t))):
                        bad.append(f"{os.path.relpath(p, root)}:{n}: {t}")
print("\n".join(bad) if bad else "모든 상대 링크 정상")
sys.exit(1 if bad else 0)
