#!/usr/bin/env python3
"""Keep cross-bank names in step across src/bank*.s.

Two passes, both safe to run any number of times:

1. Exports. Each bank's `.export` block is rewritten to list every named
   label the bank defines (not da65's automatic Lxxxx names), so any bank
   can use any other bank's names through `ca65 -U`.
2. Far calls. `farcall $XXXX, $b8, $ba` lines (and farcall_xy) whose
   target is a plain address get the target's name, looked up in the bank
   the call maps: the $8000 bank for targets below $A000, the $A000 bank
   above. Names come from build/simcity.dbg, so run `make` first; a target
   with no name there is left as it is.

Usage: tools/link_names.py [FILE ...]   (default: every src/bank*.s)
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DBG = ROOT / "build" / "simcity.dbg"

LABEL_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*):")
AUTO_RE = re.compile(r"^L[0-9A-F]{4}$")
EXPORT_RE = re.compile(r"^\.export\s")
FARCALL_RE = re.compile(
    r"^(?P<head>(?:\w+:)?\s+farcall(?:_xy)?\s+)\$(?P<tgt>[0-9A-Fa-f]{4})"
    r"(?P<tail>\s*,\s*\$(?P<b8>[0-9A-Fa-f]{2})\s*,\s*\$(?P<ba>[0-9A-Fa-f]{2}).*)$"
)


def bank_names():
    """(bank number, address) -> name, for named labels in the last build."""
    if not DBG.exists():
        return {}
    segs, names = {}, {}
    for line in DBG.read_text().splitlines():
        kind, _, rest = line.partition("\t")
        fields = dict(f.split("=", 1) for f in rest.split(",") if "=" in f)
        if kind == "seg":
            m = re.fullmatch(r'"BANK([0-9A-F]{2})(?:_\w+)?"', fields["name"])
            if m:
                segs[fields["id"]] = int(m.group(1), 16)
        elif kind == "sym" and fields.get("type") == "lab" and "seg" in fields:
            name = fields["name"].strip('"')
            if fields["seg"] in segs and not AUTO_RE.match(name):
                names[(segs[fields["seg"]], int(fields["val"], 16))] = name
    return names


def target_bank(tgt, b8, ba):
    value = b8 if tgt < 0xA000 else ba
    return value & 0x0F if value & 0x80 else None   # bit 7 clear: PRG RAM


def sync_exports(lines):
    names = [m.group(1) for l in lines if (m := LABEL_RE.match(l))
             and not AUTO_RE.match(m.group(1))]
    body = [l for l in lines if not EXPORT_RE.match(l)]
    if not names:
        return body
    block, row = [], []
    for n in names:
        if row and len(".export " + ", ".join(row + [n])) > 76:
            block.append(".export " + ", ".join(row))
            row = []
        row.append(n)
    block.append(".export " + ", ".join(row))
    # Put the block after the last .include line (or at the top).
    at = max((i for i, l in enumerate(body) if l.startswith(".include")), default=-1) + 1
    if at < len(body) and body[at].strip():
        block.append("")
    return body[:at] + block + body[at:]


def link_farcalls(lines, names):
    out = []
    for line in lines:
        m = FARCALL_RE.match(line)
        if m:
            tgt, b8, ba = (int(m.group(k), 16) for k in ("tgt", "b8", "ba"))
            bank = target_bank(tgt, b8, ba)
            name = names.get((bank, tgt)) if bank is not None else None
            if name:
                line = f"{m.group('head')}{name}{m.group('tail')}"
        out.append(line)
    return out


def main():
    files = [pathlib.Path(a) for a in sys.argv[1:]] or sorted((ROOT / "src").glob("bank*.s"))
    names = bank_names()
    for path in files:
        text = path.read_text()
        lines = link_farcalls(sync_exports(text.splitlines()), names)
        new = "\n".join(lines) + "\n"
        if new != text:
            path.write_text(new)


if __name__ == "__main__":
    main()
