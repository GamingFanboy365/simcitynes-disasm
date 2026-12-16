#!/usr/bin/env python3
"""Apply hand fix-ups to a generated bank source.

    tools/apply_fixups.py src/bankNN.s

Reads tools/trace/bankNN.fixups if it exists. Each line is

    old text ==> new text

and old text must occur exactly once in the source (so a fix-up can't
silently stop applying after a reimport). Used for operands da65 can't write
the way we want, such as an address one byte before a named table.
"""

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def main():
    for arg in sys.argv[1:]:
        src = pathlib.Path(arg)
        fix = ROOT / "tools" / "trace" / (src.stem + ".fixups")
        if not fix.exists():
            continue
        text = src.read_text()
        for n, line in enumerate(fix.read_text().splitlines(), 1):
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            old, sep, new = line.partition(" ==> ")
            if not sep:
                sys.exit(f"{fix}:{n}: expected 'old ==> new'")
            count = text.count(old)
            if count != 1:
                sys.exit(f"{fix}:{n}: {old!r} occurs {count} times in {src}, expected once")
            text = text.replace(old, new)
        src.write_text(text)


if __name__ == "__main__":
    main()
