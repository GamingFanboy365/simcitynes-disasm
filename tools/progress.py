#!/usr/bin/env python3
"""Measure how much of PRG ROM has been disassembled.

A PRG byte counts as "disassembled" once it is no longer pulled in raw from
the base ROM with a ROMDATA line, i.e. it is written out as instructions or
as .byte/.word data in our own source. CHR (graphics) is not counted.

Byte coverage only says every byte is in source. The "Named" column says how
much of that is understood: the share of each bank's labels that have a real
name instead of da65's automatic Lxxxx name. Local labels count too: @Lxxxx
is still automatic, @name is named.

The RAM measure counts CPU RAM addresses ($0000-$07FF): one named in
include/ram.inc (with every byte of a "N bytes" entry), against the distinct
addresses that instructions still write as raw numbers outside those.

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


LABEL_RE = re.compile(r"^(@?[A-Za-z_][A-Za-z0-9_]*):")
AUTO_RE = re.compile(r"^@?L[0-9A-F]{4}$")


def labels_per_bank():
    """Return (named, total) label counts for each bank's source file."""
    counts = []
    for b in range(NUM_BANKS):
        path = ROOT / "src" / f"bank{b:02X}.s"
        names = [m.group(1) for line in path.read_text().splitlines()
                 if (m := LABEL_RE.match(line))] if path.exists() else []
        counts.append((sum(1 for n in names if not AUTO_RE.match(n)), len(names)))
    return counts


RAM_DEF_RE = re.compile(r"^([a-z_][a-z0-9_]*)\s*=\s*\$([0-9A-Fa-f]{2,4})\b(.*)$")
RAM_SIZE_RE = re.compile(r";\s*(\d+) bytes")
RAM_OPERAND_RE = re.compile(
    r"^\s*(?:@?[A-Za-z_][A-Za-z0-9_]*:\s*)?[a-z]{3}\s+\(?\$([0-9A-F]{2,4})\b")


def ram_counts():
    """Return (named entries, raw addresses) for CPU RAM $0000-$07FF."""
    covered, entries = set(), 0
    for line in (ROOT / "include" / "ram.inc").read_text().splitlines():
        m = RAM_DEF_RE.match(line)
        if not m or int(m.group(2), 16) >= 0x800:
            continue
        entries += 1
        addr = int(m.group(2), 16)
        size = int(s.group(1)) if (s := RAM_SIZE_RE.search(m.group(3))) else 1
        covered.update(range(addr, addr + size))
    raw = set()
    for path in sorted((ROOT / "src").glob("*.s")):
        for line in path.read_text().splitlines():
            m = RAM_OPERAND_RE.match(line)
            if m and (a := int(m.group(1), 16)) < 0x800 and a not in covered:
                raw.add(a)
    return entries, len(raw)


def bar(fraction, width=30):
    filled = round(fraction * width)
    return "█" * filled + "░" * (width - filled)


def render(raw, labels, ram):
    done_total = PRG_SIZE - sum(raw)
    pct_total = 100 * done_total / PRG_SIZE
    named_total = sum(n for n, _ in labels)
    label_total = sum(t for _, t in labels)
    lines = [
        f"**PRG disassembled: {pct_total:.2f}%** "
        f"({done_total:,} of {PRG_SIZE:,} bytes)",
        "",
        f"`{bar(done_total / PRG_SIZE)}`",
        "",
        f"**Labels named: {100 * named_total / max(label_total, 1):.2f}%** "
        f"({named_total:,} of {label_total:,})",
        "",
        f"`{bar(named_total / max(label_total, 1))}`",
        "",
        f"**RAM named: {100 * ram[0] / max(sum(ram), 1):.2f}%** "
        f"({ram[0]:,} named in `include/ram.inc`, {ram[1]:,} addresses still raw)",
        "",
        f"`{bar(ram[0] / max(sum(ram), 1))}`",
        "",
        "| Bank | Disassembled | Named labels | Named |",
        "|------|-------------:|-------------:|-------|",
    ]
    for b, r in enumerate(raw):
        done = BANK_SIZE - r
        named, total = labels[b]
        frac = named / total if total else 0
        lines.append(
            f"| ${b:02X} | {100 * done / BANK_SIZE:6.2f}% | {named:>4} of {total:<4} "
            f"| `{bar(frac, 20)}` |"
        )
    lines += [
        "",
        "_Disassembled: PRG bytes written as source rather than pulled raw from the "
        "base ROM (CHR graphics are not counted). Named: labels with a real name "
        "rather than da65's automatic `Lxxxx` (local `@Lxxxx` labels inside routines count as unnamed). RAM: CPU RAM addresses with a name, against distinct addresses still written as raw numbers. Regenerate with `make progress`._",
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
    block = render(raw, labels_per_bank(), ram_counts())
    if args.update:
        update(args.update, block)
    print(block)


if __name__ == "__main__":
    main()
