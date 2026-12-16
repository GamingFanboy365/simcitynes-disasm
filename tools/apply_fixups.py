#!/usr/bin/env python3
"""Apply hand fix-ups to a generated bank source.

    tools/apply_fixups.py src/bankNN.s

Reads tools/trace/bankNN.fixups if it exists. Three kinds of line:

    old text ==> new text
        old text must occur exactly once in the source (so a fix-up can't
        silently stop applying after a reimport). '\\n' stands for a line break.

    all old text ==> new text
        every occurrence is replaced; there must be at least one.

    symbol NAME [$ADDR SIZE]
        every raw '$XXXX' operand in ADDR..ADDR+SIZE-1 is written as NAME or
        NAME+n; at least one must exist. Without ADDR and SIZE they are read
        from NAME's definition in include/*.inc ('; N bytes' gives the size). When symbols overlap, the smallest
        one that holds the address wins. Comments are left alone.

Used for operands da65 can't write the way we want: an address one byte
before a named table, or PRG RAM seen at $8000 in banks where that window
also holds ROM.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_RE = re.compile(r"(?<![#\w])\$([0-9A-F]{4})\b")


_defs = None


def include_defs():
    """name -> (address, size) for 'name = $xxxx' lines in include/*.inc."""
    global _defs
    if _defs is None:
        _defs = {}
        def_re = re.compile(r"^\s*(\w+)\s*=\s*\$([0-9A-Fa-f]{4})\s*(?:;(.*))?$")
        for inc in sorted((ROOT / "include").glob("*.inc")):
            for line in inc.read_text().splitlines():
                m = def_re.match(line)
                if m:
                    sm = re.search(r"(\d+) bytes", m.group(3) or "")
                    _defs[m.group(1)] = (int(m.group(2), 16), int(sm.group(1)) if sm else 1)
    return _defs


def apply_symbols(text, symbols, where):
    used = {s[0]: 0 for s in symbols}

    def lookup(addr):
        hits = [s for s in symbols if s[1] <= addr < s[1] + s[2]]
        if not hits:
            return None
        name, base, _ = min(hits, key=lambda s: s[2])
        used[name] += 1
        return name if addr == base else f"{name}+{addr - base}"

    out = []
    for line in text.split("\n"):
        code, semi, comment = line.partition(";")
        if code.strip() and not code.lstrip().startswith("."):
            code = RAW_RE.sub(lambda m: lookup(int(m.group(1), 16)) or m.group(0), code)
        out.append(code + semi + comment)
    for name, n in used.items():
        if not n:
            sys.exit(f"{where}: symbol {name} matches no operand")
    return "\n".join(out)


def main():
    for arg in sys.argv[1:]:
        src = pathlib.Path(arg)
        fix = ROOT / "tools" / "trace" / (src.stem + ".fixups")
        if not fix.exists():
            continue
        text = src.read_text()
        symbols = []
        for n, line in enumerate(fix.read_text().splitlines(), 1):
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            where = f"{fix}:{n}"
            if line.startswith("symbol "):
                parts = line.split()
                if len(parts) == 2 and parts[1] in include_defs():
                    symbols.append((parts[1], *include_defs()[parts[1]]))
                elif len(parts) == 4 and parts[2].startswith("$"):
                    symbols.append((parts[1], int(parts[2][1:], 16), int(parts[3], 0)))
                else:
                    sys.exit(f"{where}: expected 'symbol NAME [$ADDR SIZE]' with NAME defined")
                continue
            every = line.startswith("all ")
            old, sep, new = line[4 if every else 0:].replace("\\n", "\n").partition(" ==> ")
            if not sep:
                sys.exit(f"{where}: expected 'old ==> new'")
            count = text.count(old)
            if count == 0 or (count != 1 and not every):
                sys.exit(f"{where}: {old!r} occurs {count} times in {src}, expected "
                         + ("at least once" if every else "once"))
            text = text.replace(old, new)
        if symbols:
            text = apply_symbols(text, symbols, fix)
        src.write_text(text)


if __name__ == "__main__":
    main()
