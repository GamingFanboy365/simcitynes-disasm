#!/usr/bin/env python3
"""Put long labels on their own line in ca65 sources.

da65 writes 'Label:  instruction' and runs long labels into the
instruction ('LongLabel:lda'). This splits any label longer than six
characters onto its own line. Usage: tools/fix_labels.py FILE...
"""
import re
import sys

LABEL = re.compile(r"^([A-Za-z_]\w*):[ \t]*(\S.*)$")


def fix(text):
    out = []
    for line in text.splitlines():
        m = LABEL.match(line)
        if m and len(m.group(1)) > 6 and not m.group(2).startswith(";"):
            out.append(f"{m.group(1)}:")
            out.append(f"        {m.group(2)}")
        else:
            out.append(line)
    return "\n".join(out) + "\n"


if __name__ == "__main__":
    for path in sys.argv[1:]:
        with open(path) as f:
            text = f.read()
        with open(path, "w") as f:
            f.write(fix(text))
