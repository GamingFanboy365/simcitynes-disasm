#!/usr/bin/env python3
"""Measure how much of PRG ROM has been disassembled.

A PRG byte counts as "disassembled" once it is no longer pulled in raw from
the base ROM with a ROMDATA line, i.e. it is written out as instructions or
as .byte/.word data in our own source. CHR (graphics) is not counted.

Usage:
    tools/progress.py                 print the summary
    tools/progress.py --update FILE   also rewrite the block between the
                                      progress markers in FILE (README.md)
"""

import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
PRG_SIZE = 0x20000
BANK_SIZE = 0x2000
NUM_BANKS = PRG_SIZE // BANK_SIZE

START = "<!-- progress:start -->"
END = "<!-- progress:end -->"

ROMDATA_RE = re.compile(
    r"^\s*ROMDATA\s+\$([0-9A-Fa-f]+)\s*,\s*\$([0-9A-Fa-f]+)\s*(?:;.*)?$"
)
ANY_ROMDATA_RE = re.compile(r"^\s*ROMDATA\b")


def raw_bytes_per_bank():
    """Return a list with the number of raw (ROMDATA) bytes in each bank."""
    covered = bytearray(PRG_SIZE)
    for path in sorted((ROOT / "src").rglob("*.s")):
        for lineno, line in enumerate(path.read_text().splitlines(), 1):
            if not ANY_ROMDATA_RE.match(line):
                continue
            m = ROMDATA_RE.match(line)
            if not m:
                sys.exit(f"{path}:{lineno}: ROMDATA arguments must be plain hex literals")
            start, size = int(m.group(1), 16), int(m.group(2), 16)
            if start + size > PRG_SIZE:
                sys.exit(f"{path}:{lineno}: ROMDATA runs past the end of PRG ROM")
            for i in range(start, start + size):
                if covered[i]:
                    sys.exit(f"{path}:{lineno}: PRG offset ${i:05X} is included twice")
                covered[i] = 1
    return [sum(covered[b * BANK_SIZE:(b + 1) * BANK_SIZE]) for b in range(NUM_BANKS)]


def bar(fraction, width=30):
    filled = round(fraction * width)
    return "█" * filled + "░" * (width - filled)


def render(raw):
    done_total = PRG_SIZE - sum(raw)
    pct_total = 100 * done_total / PRG_SIZE
    lines = [
        f"**PRG disassembled: {pct_total:.2f}%** "
        f"({done_total:,} of {PRG_SIZE:,} bytes)",
        "",
        f"`{bar(done_total / PRG_SIZE)}`",
        "",
        "| Bank | Disassembled | Progress |",
        "|------|-------------:|----------|",
    ]
    for b, r in enumerate(raw):
        done = BANK_SIZE - r
        lines.append(
            f"| ${b:02X} | {100 * done / BANK_SIZE:6.2f}% | `{bar(done / BANK_SIZE, 20)}` |"
        )
    lines += [
        "",
        "_Counts PRG bytes written as source rather than pulled raw from the "
        "base ROM. CHR graphics are not counted. Regenerate with `make progress`._",
    ]
    return "\n".join(lines)


def update(path, block):
    text = path.read_text()
    if START not in text or END not in text:
        sys.exit(f"{path}: progress markers not found")
    head, rest = text.split(START, 1)
    _, tail = rest.split(END, 1)
    path.write_text(f"{head}{START}\n{block}\n{END}{tail}")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--update", metavar="FILE", type=pathlib.Path)
    args = ap.parse_args()
    raw = raw_bytes_per_bank()
    block = render(raw)
    print(block)
    if args.update:
        update(args.update, block)


if __name__ == "__main__":
    main()
