#!/usr/bin/env python3
"""Turn da65 output for one bank into a project source file.

    tools/import_bank.py --bank 0F --listing build/bank0F.da65.s --out src/bank0F.s

What it does:
  * drops da65's header and every 'NAME := $xxxx' line for a name that is
    already defined in include/*.inc
  * keeps other equates (addresses in other banks), rewritten as 'NAME = $xxxx'
  * turns 'jsr FarCall' / 'jsr FarCallXY' followed by four inline bytes into
    the farcall / farcall_xy macros
  * turns the vector bytes at $FFFA into '.word Nmi, Reset, Irq' when those
    labels exist
"""

import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
EQU_RE = re.compile(r"^(\w+)\s*:=\s*\$([0-9A-Fa-f]+)\s*(;.*)?$")
DEF_RE = re.compile(r"^\s*(\w+)\s*=\s*\$([0-9A-Fa-f]+)")
BYTES_RE = re.compile(r"^\s+\.byte\s+(.*)$")
DA65_HEADER_RE = re.compile(r"^; (da65 V|Created:|Input file:|Page:)")
LABEL_RE = re.compile(r"^(\w+):")


def included_names():
    names = {}
    for inc in (ROOT / "include").glob("*.inc"):
        for line in inc.read_text().splitlines():
            m = DEF_RE.match(line)
            if m:
                names[m.group(1)] = int(m.group(2), 16)
    # Labels exported by other banks: these are auto-imported (ca65 -U),
    # so they need no equate either.
    lbl = ROOT / "build" / "simcity.lbl"
    if lbl.exists():
        for line in lbl.read_text().splitlines():
            parts = line.split()
            if len(parts) == 3 and parts[0] == "al":
                name = parts[2].lstrip(".")
                if not name.startswith("@") and not re.fullmatch(r"L[0-9A-F]{4}", name):   # automatic and local names are never exported
                    names.setdefault(name, int(parts[1], 16))
    return names


def parse_bytes(text):
    text = text.split(";", 1)[0]
    return [int(x.strip().lstrip("$"), 16) for x in text.split(",") if x.strip()]


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--bank", required=True)
    ap.add_argument("--base", required=True, help="CPU address the bank runs at, e.g. E000")
    ap.add_argument("--listing", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--title", default="")
    ap.add_argument("--segment", help="segment name (default BANKnn)")
    ap.add_argument("--append", action="store_true",
                    help="add this listing to the end of --out as another part of the bank")
    ap.add_argument("--size", default="2000", help="size of this part in hex (default 2000)")
    ap.add_argument("--export", action="store_true",
                    help="export this part's named labels so other banks can use them")
    args = ap.parse_args()

    known = included_names()
    bank_base = int(args.base, 16)
    fixed_by_addr = {v: k for k, v in known.items() if v >= 0xC000}
    lines = pathlib.Path(args.listing).read_text().splitlines()

    # Pass 1: equates and labels
    labels = {}
    equates = []
    body = []
    started = False
    for line in lines:
        m = EQU_RE.match(line)
        if m:
            name, value = m.group(1), int(m.group(2), 16)
            if name in known:
                if known[name] != value:
                    sys.exit(f"{name}: include says ${known[name]:04X}, da65 says ${value:04X}")
            else:
                equates.append((name, value))
            labels[value] = name
            continue
        if not started:
            # Skip da65's own header, but keep a comment written for the
            # bank's first label
            if (DA65_HEADER_RE.match(line) or not line.strip()
                    or ".setcpu" in line):
                continue
            started = True
        body.append(line)

    # Pass 2: far calls and vectors. Inline bytes may be split over lines,
    # so collect enough bytes after the jsr.
    out = []
    i = 0
    while i < len(body):
        line = body[i]
        m = re.match(r"^(\w+:)?(\s+)jsr\s+(FarCall|FarCallXY)\s*$", line)
        if m:
            got, j = [], i + 1
            extra = []
            while len(got) < 4 and j < len(body):
                bm = BYTES_RE.match(body[j])
                if not bm or LABEL_RE.match(body[j]):
                    break
                vals = parse_bytes(bm.group(1))
                need = 4 - len(got)
                got += vals[:need]
                extra = vals[need:]
                j += 1
            if len(got) == 4:
                b8, ba, lo, hi = got
                tgt = hi << 8 | lo
                # Only name targets inside this bank: the same address in
                # another window can belong to different banks.
                in_bank = bank_base <= tgt < bank_base + int(args.size, 16)
                if in_bank:
                    tname = labels.get(tgt, f"${tgt:04X}")
                elif tgt >= 0xC000:
                    tname = fixed_by_addr.get(tgt, f"${tgt:04X}")
                else:
                    tname = f"${tgt:04X}"
                macro = "farcall" if m.group(3) == "FarCall" else "farcall_xy"
                label = m.group(1) or ""
                out.append(f"{label}{m.group(2)}{macro} {tname}, ${b8:02X}, ${ba:02X}")
                if extra:
                    out.append("        .byte   " + ",".join(f"${v:02X}" for v in extra))
                i = j
                continue
        out.append(line)
        i += 1

    text = "\n".join(out)
    if all(re.search(rf"^{n}:", text, re.M) for n in ("Nmi", "Reset", "Irq")):
        text = re.sub(
            r"^Vectors:\s*\.byte\s+\$[0-9A-F]{2},\$[0-9A-F]{2},\$[0-9A-F]{2},\$[0-9A-F]{2},\$[0-9A-F]{2},\$[0-9A-F]{2}\s*$",
            "Vectors:\n        .word   Nmi\n        .word   Reset\n        .word   Irq",
            text, flags=re.M)

    head = [
        f"; PRG bank ${args.bank} (8 KiB).{(' ' + args.title) if args.title else ''}",
        "; See docs/rom-layout.md for how this bank is mapped.",
        "",
        '.include "hardware.inc"',
        '.include "ram.inc"',
        '.include "macros.inc"',
        "",
    ]
    # da65 lists every name it was given; keep only the ones the code uses.
    equates = [(n, v) for n, v in equates if re.search(rf"\b{n}\b", text)]
    if equates:
        head.append("; Addresses in other banks")
        width = max(len(n) for n, _ in equates)
        for name, value in sorted(equates, key=lambda e: e[1]):
            head.append(f"{name.ljust(width)} = ${value:04X}")
        head.append("")
    if args.export:
        exported = [m.group(1) for m in re.finditer(r"^(\w+):", text, re.M)
                    if not re.fullmatch(r"L[0-9A-F]{4}", m.group(1))]
        if exported:
            head.append("; Labels other banks may use (they are auto-imported there).")
            line = ".export"
            for name in exported:
                if len(line) + len(name) + 2 > 76:
                    head.append(line.rstrip(","))
                    line = ".export"
                line += f" {name},"
            head.append(line.rstrip(","))
            head.append("")
    head.append(f'.segment "{args.segment or "BANK" + args.bank}"')
    head.append("")
    sys.path.insert(0, str(ROOT / "tools"))
    from fix_labels import fix
    if args.append:
        # Keep only the equates and the segment line of the header.
        start = len(head) - 2
        for marker in ("; Labels other banks may use (they are auto-imported there).", "; Addresses in other banks"):
            if marker in head:
                start = min(start, head.index(marker))
        prev = pathlib.Path(args.out).read_text().rstrip()
        pathlib.Path(args.out).write_text(prev + "\n\n" + fix("\n".join(head[start:]) + "\n" + text.rstrip()))
    else:
        pathlib.Path(args.out).write_text(fix("\n".join(head) + "\n" + text.rstrip()))
    print("wrote", args.out)


if __name__ == "__main__":
    main()
