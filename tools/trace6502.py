#!/usr/bin/env python3
"""Recursive-descent code tracer for one 8 KiB PRG bank.

Starting from entry points, follows branches, jumps and subroutine calls
inside the bank and marks every byte that is reached as an instruction.
Bytes that are never reached are reported as gaps (probably data, or code
only reachable through pointers we haven't found yet).

It can also write a da65 info file so da65 disassembles code as code and
everything else as bytes.

Example:
    tools/trace6502.py --bank 0F --base E000 --vectors \
        --entry E000 --noreturn EA12 --info build/bank0F.info

Options:
    --entry ADDR      extra entry point (repeatable)
    --noreturn ADDR   subroutine that does not return to the byte after the
                      JSR (e.g. a jump-table dispatcher reading inline data)
    --vectors         use NMI/RESET/IRQ from the end of the bank
    --data A-B        force a range (inclusive) to be treated as data
"""

import argparse
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
BANK_SIZE = 0x2000

# Official 6502 opcodes: opcode -> (mnemonic, addressing mode)
MODES = {
    "imp": 1, "acc": 1, "imm": 2, "zp": 2, "zpx": 2, "zpy": 2, "izx": 2,
    "izy": 2, "rel": 2, "abs": 3, "abx": 3, "aby": 3, "ind": 3,
}
OPS = {}


def _op(mn, mode, *codes):
    for c in codes:
        OPS[c] = (mn, mode)


_tbl = {
    "ADC": {"imm": 0x69, "zp": 0x65, "zpx": 0x75, "abs": 0x6D, "abx": 0x7D, "aby": 0x79, "izx": 0x61, "izy": 0x71},
    "AND": {"imm": 0x29, "zp": 0x25, "zpx": 0x35, "abs": 0x2D, "abx": 0x3D, "aby": 0x39, "izx": 0x21, "izy": 0x31},
    "ASL": {"acc": 0x0A, "zp": 0x06, "zpx": 0x16, "abs": 0x0E, "abx": 0x1E},
    "BCC": {"rel": 0x90}, "BCS": {"rel": 0xB0}, "BEQ": {"rel": 0xF0}, "BMI": {"rel": 0x30},
    "BNE": {"rel": 0xD0}, "BPL": {"rel": 0x10}, "BVC": {"rel": 0x50}, "BVS": {"rel": 0x70},
    "BIT": {"zp": 0x24, "abs": 0x2C},
    "BRK": {"imp": 0x00},
    "CLC": {"imp": 0x18}, "CLD": {"imp": 0xD8}, "CLI": {"imp": 0x58}, "CLV": {"imp": 0xB8},
    "CMP": {"imm": 0xC9, "zp": 0xC5, "zpx": 0xD5, "abs": 0xCD, "abx": 0xDD, "aby": 0xD9, "izx": 0xC1, "izy": 0xD1},
    "CPX": {"imm": 0xE0, "zp": 0xE4, "abs": 0xEC},
    "CPY": {"imm": 0xC0, "zp": 0xC4, "abs": 0xCC},
    "DEC": {"zp": 0xC6, "zpx": 0xD6, "abs": 0xCE, "abx": 0xDE},
    "DEX": {"imp": 0xCA}, "DEY": {"imp": 0x88},
    "EOR": {"imm": 0x49, "zp": 0x45, "zpx": 0x55, "abs": 0x4D, "abx": 0x5D, "aby": 0x59, "izx": 0x41, "izy": 0x51},
    "INC": {"zp": 0xE6, "zpx": 0xF6, "abs": 0xEE, "abx": 0xFE},
    "INX": {"imp": 0xE8}, "INY": {"imp": 0xC8},
    "JMP": {"abs": 0x4C, "ind": 0x6C},
    "JSR": {"abs": 0x20},
    "LDA": {"imm": 0xA9, "zp": 0xA5, "zpx": 0xB5, "abs": 0xAD, "abx": 0xBD, "aby": 0xB9, "izx": 0xA1, "izy": 0xB1},
    "LDX": {"imm": 0xA2, "zp": 0xA6, "zpy": 0xB6, "abs": 0xAE, "aby": 0xBE},
    "LDY": {"imm": 0xA0, "zp": 0xA4, "zpx": 0xB4, "abs": 0xAC, "abx": 0xBC},
    "LSR": {"acc": 0x4A, "zp": 0x46, "zpx": 0x56, "abs": 0x4E, "abx": 0x5E},
    "NOP": {"imp": 0xEA},
    "ORA": {"imm": 0x09, "zp": 0x05, "zpx": 0x15, "abs": 0x0D, "abx": 0x1D, "aby": 0x19, "izx": 0x01, "izy": 0x11},
    "PHA": {"imp": 0x48}, "PHP": {"imp": 0x08}, "PLA": {"imp": 0x68}, "PLP": {"imp": 0x28},
    "ROL": {"acc": 0x2A, "zp": 0x26, "zpx": 0x36, "abs": 0x2E, "abx": 0x3E},
    "ROR": {"acc": 0x6A, "zp": 0x66, "zpx": 0x76, "abs": 0x6E, "abx": 0x7E},
    "RTI": {"imp": 0x40}, "RTS": {"imp": 0x60},
    "SBC": {"imm": 0xE9, "zp": 0xE5, "zpx": 0xF5, "abs": 0xED, "abx": 0xFD, "aby": 0xF9, "izx": 0xE1, "izy": 0xF1},
    "SEC": {"imp": 0x38}, "SED": {"imp": 0xF8}, "SEI": {"imp": 0x78},
    "STA": {"zp": 0x85, "zpx": 0x95, "abs": 0x8D, "abx": 0x9D, "aby": 0x99, "izx": 0x81, "izy": 0x91},
    "STX": {"zp": 0x86, "zpy": 0x96, "abs": 0x8E},
    "STY": {"zp": 0x84, "zpx": 0x94, "abs": 0x8C},
    "TAX": {"imp": 0xAA}, "TAY": {"imp": 0xA8}, "TSX": {"imp": 0xBA}, "TXA": {"imp": 0x8A},
    "TXS": {"imp": 0x9A}, "TYA": {"imp": 0x98},
}
for _mn, _modes in _tbl.items():
    for _mode, _code in _modes.items():
        _op(_mn, _mode, _code)

STOPS = {"RTS", "RTI", "BRK"}


def hexaddr(s):
    return int(s.replace("$", ""), 16)


class Tracer:
    def __init__(self, data, base):
        self.data = data
        self.base = base
        self.end = base + len(data)
        self.code = bytearray(len(data))   # 1 = first byte of an instruction, 2 = operand byte
        self.labels = {}                   # addr -> reason
        self.external = {}                 # addr outside bank -> set of kinds
        self.noreturn = set()
        self.inline = {}                   # subroutine -> number of inline data bytes after the JSR
        self.farcalls = set()              # inline subroutines whose 4 bytes are bank, bank, address
        self.inline_data = set()
        self.farcall_targets = []
        self.forced_data = set()
        self.problems = []

    def farcall_hits_me(self, bank8000, bankA000, tgt):
        """True if a far call with these bank bytes runs code in this bank."""
        if not self.inside(tgt):
            return False
        if self.base >= 0xC000:            # $C000/$E000 windows are never switched by far calls
            return True
        value = bank8000 if tgt < 0xA000 else bankA000
        return bool(value & 0x80) and (value & 0x0F) == self.bank

    def inside(self, a):
        return self.base <= a < self.end

    def byte(self, a):
        return self.data[a - self.base]

    def run(self, entries):
        todo = list(entries)
        for e in entries:
            self.labels.setdefault(e, "entry")
        while todo:
            pc = todo.pop()
            while True:
                if not self.inside(pc):
                    break
                off = pc - self.base
                if self.code[off] == 1:
                    break
                if self.code[off] == 2 or pc in self.forced_data or pc in self.inline_data:
                    self.problems.append(f"${pc:04X}: flow runs into the middle of an instruction or forced data")
                    break
                op = self.byte(pc)
                if op not in OPS:
                    self.problems.append(f"${pc:04X}: unknown opcode ${op:02X}")
                    break
                mn, mode = OPS[op]
                n = MODES[mode]
                if pc + n > self.end:
                    self.problems.append(f"${pc:04X}: instruction runs past the end of the bank")
                    break
                clash = [pc + i for i in range(1, n) if self.code[off + i] == 1]
                if clash:
                    self.problems.append(f"${pc:04X}: operand overlaps an instruction at ${clash[0]:04X}")
                    break
                self.code[off] = 1
                for i in range(1, n):
                    self.code[off + i] = 2
                operand = None
                if n == 2:
                    operand = self.byte(pc + 1)
                elif n == 3:
                    operand = self.byte(pc + 1) | self.byte(pc + 2) << 8
                nxt = pc + n
                if mode == "rel":
                    tgt = (nxt + (operand - 256 if operand >= 128 else operand)) & 0xFFFF
                    self._target(tgt, "branch", todo)
                    pc = nxt
                    continue
                if mn == "JMP" and mode == "abs":
                    self._target(operand, "jump", todo)
                    break
                if mn == "JMP" and mode == "ind":
                    break
                if mn == "JSR":
                    self._target(operand, "call", todo)
                    if operand in self.noreturn:
                        break
                    if operand in self.inline:
                        size = self.inline[operand]
                        for i in range(size):
                            if self.inside(nxt + i):
                                self.inline_data.add(nxt + i)
                        if operand in self.farcalls and size >= 4 and self.inside(nxt + 3):
                            tgt = self.byte(nxt + 2) | self.byte(nxt + 3) << 8
                            self.farcall_targets.append((pc, self.byte(nxt), self.byte(nxt + 1), tgt))
                            if self.farcall_hits_me(self.byte(nxt), self.byte(nxt + 1), tgt):
                                self._target(tgt, "call", todo)
                        nxt += size
                    pc = nxt
                    continue
                if mn in STOPS:
                    break
                pc = nxt

    def _target(self, tgt, kind, todo):
        if self.inside(tgt):
            if tgt not in self.labels or self.labels[tgt] == "branch":
                self.labels[tgt] = kind
            todo.append(tgt)
        else:
            self.external.setdefault(tgt, set()).add(kind)

    def gaps(self):
        out, start = [], None
        for i, c in enumerate(self.code):
            if c == 0 and start is None:
                start = i
            elif c != 0 and start is not None:
                out.append((self.base + start, self.base + i - 1))
                start = None
        if start is not None:
            out.append((self.base + start, self.end - 1))
        return out


def read_names(path):
    """Read a names file: one 'ADDR NAME [; comment]' per line, '#' comments."""
    names = {}
    for line in pathlib.Path(path).read_text().splitlines():
        # '#' starts a comment only before the ';' comment (it is common in
        # 6502 text such as "lda #0").
        text, _, comment = line.partition(";")
        text = text.split("#", 1)[0].strip()
        if not text:
            continue
        parts = text.split()
        if len(parts) < 2:
            continue
        size = int(parts[2]) if len(parts) > 2 else 1
        names[hexaddr(parts[0])] = (parts[1], size, comment.strip())
    return names


def include_names():
    """Names defined in include/*.inc as 'name = $xxxx'. A comment like
    '; 2 bytes' gives the size, so da65 writes name+1 and so on."""
    names = {}
    def_re = re.compile(r"^\s*(\w+)\s*=\s*\$([0-9A-Fa-f]+)\s*(?:;(.*))?$")
    for inc in sorted((ROOT / "include").glob("*.inc")):
        for line in inc.read_text().splitlines():
            m = def_re.match(line)
            if not m or m.group(1).isupper() and m.group(1).endswith("_INC"):
                continue
            size = 1
            sm = re.search(r"(\d+) bytes", m.group(3) or "")
            if sm:
                size = int(sm.group(1))
            addr = int(m.group(2), 16)
            if addr > 0xFFFF or m.group(1).startswith("BASEROM_"):
                continue                   # constants, not addresses
            names[addr] = (m.group(1), size, "")
    return names


def fixed_bank_names(path):
    """Labels at $C000-$FFFF (banks that never move) from an ld65 -Ln file."""
    names = {}
    for line in pathlib.Path(path).read_text().splitlines():
        parts = line.split()
        if len(parts) == 3 and parts[0] == "al":
            addr, name = int(parts[1], 16), parts[2].lstrip(".")
            if addr >= 0xC000 and not name.startswith("@") and not re.fullmatch(r"L[0-9A-F]{4}", name):
                names[addr] = (name, 1, "")
    return names


def write_info(path, tr, rom_rel, bank, names=None, part=(0, BANK_SIZE)):
    names = names or {}
    lo, size = part
    lines = [
        "# Generated by tools/trace6502.py",
        "GLOBAL {",
        f'    INPUTNAME  "{rom_rel}";',
        f"    INPUTOFFS  ${0x10 + bank * BANK_SIZE + lo:X};",
        f"    INPUTSIZE  ${size:X};",
        f"    STARTADDR  ${tr.base + lo:X};",
        "    CPU        \"6502\";",
        "};",
    ]
    # ranges
    i, n = lo, lo + size
    while i < n:
        kind = "code" if tr.code[i] else "bytetable"
        j = i
        while j < n and (tr.code[j] != 0) == (kind == "code"):
            j += 1
        lines.append(f"RANGE {{ START ${tr.base + i:04X}; END ${tr.base + j - 1:04X}; TYPE {kind}; }};")
        i = j
    labelled = set()
    for addr, (name, nsize, comment) in sorted(names.items()):
        if name.startswith("@") and not tr.base + lo <= addr < tr.base + lo + size:
            continue      # another bank's (or part's) local label means nothing here
        entry = f'LABEL {{ NAME "{name}"; ADDR ${addr:04X};'
        if nsize > 1:
            entry += f" SIZE {nsize};"
        if comment:
            safe = comment.replace('"', "'")   # da65 info files cannot escape quotes
            entry += f' COMMENT "{safe}";'
        lines.append(entry + " };")
        labelled.add(addr)
    for addr in sorted(tr.labels):
        if addr not in labelled and tr.base + lo <= addr < tr.base + lo + size:
            lines.append(f'LABEL {{ NAME "L{addr:04X}"; ADDR ${addr:04X}; }};')
    pathlib.Path(path).write_text("\n".join(lines) + "\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--rom", default=str(ROOT / "baserom" / "simcity.nes"))
    ap.add_argument("--bank", required=True, type=lambda s: int(s, 16))
    ap.add_argument("--base", required=True, type=hexaddr)
    ap.add_argument("--entry", action="append", default=[], type=hexaddr)
    ap.add_argument("--noreturn", action="append", default=[], type=hexaddr)
    ap.add_argument("--data", action="append", default=[])
    ap.add_argument("--inline", action="append", default=[],
                    help="ADDR:N - JSR ADDR is followed by N bytes of inline data")
    ap.add_argument("--farcall", action="append", default=[], type=hexaddr,
                    help="ADDR - far-call routine (implies --inline ADDR:4)")
    ap.add_argument("--vectors", action="store_true")
    ap.add_argument("--words", action="append", default=[],
                    help="ADDR:N - table of N little-endian code pointers")
    ap.add_argument("--bewords", action="append", default=[],
                    help="ADDR:N - table of N big-endian code pointers (high byte first)")
    ap.add_argument("--split", action="append", default=[],
                    help="LO:HI:N - N code pointers split into a low-byte and a high-byte table")
    ap.add_argument("--rts-words", action="append", default=[],
                    help="ADDR:N - table of N pointers stored as target-1 (for RTS dispatch)")
    ap.add_argument("--info", help="write a da65 info file here")
    ap.add_argument("--names", action="append", default=[],
                    help="names file (ADDR NAME [SIZE] [; comment]) for --info; may be repeated")
    ap.add_argument("--known", action="store_true",
                    help="also use names from include/*.inc and fixed-bank labels from build/simcity.lbl")
    ap.add_argument("--entries", help="file with one entry address per line ('#' comments)")
    ap.add_argument("--quiet", action="store_true")
    ap.add_argument("--externals", action="store_true",
                    help="list JSR/JMP targets in $8000-$BFFF outside this bank (entries for the bank mapped beside it)")
    ap.add_argument("--part", help="OFFS:SIZE (hex, bank-relative) - write only this part of the bank to --info,"
                    " for banks whose parts run in different windows")
    args = ap.parse_args()

    rom = pathlib.Path(args.rom).read_bytes()
    off = 0x10 + args.bank * BANK_SIZE
    data = rom[off:off + BANK_SIZE]
    tr = Tracer(data, args.base)
    tr.bank = args.bank
    tr.noreturn = set(args.noreturn)
    for spec in args.inline:
        a, n = spec.split(":")
        tr.inline[hexaddr(a)] = int(n)
    for a in args.farcall:
        tr.inline[a] = 4
        tr.farcalls.add(a)
    for r in args.data:
        a, b = (hexaddr(x) for x in r.split("-"))
        tr.forced_data.update(range(a, b + 1))
    entries = list(args.entry)
    if args.entries:
        for line in pathlib.Path(args.entries).read_text().splitlines():
            line = line.split("#", 1)[0].strip()
            if line:
                entries.append(hexaddr(line.split()[0]))
    if args.vectors:
        for v in (0xFFFA, 0xFFFC, 0xFFFE):
            entries.append(tr.byte(v) | tr.byte(v + 1) << 8)
        tr.forced_data.update(range(0xFFFA, 0x10000))
    def table_entry(ptr, where):
        if tr.inside(ptr):
            entries.append(ptr)
            tr.labels[ptr] = "table"
        else:
            tr.external.setdefault(ptr, set()).add("table")
        tr.forced_data.update(where)

    for spec in args.words:
        a, n = spec.split(":")
        a, n = hexaddr(a), int(n)
        for i in range(n):
            table_entry(tr.byte(a + 2 * i) | tr.byte(a + 2 * i + 1) << 8, (a + 2 * i, a + 2 * i + 1))
    for spec in args.bewords:
        a, n = spec.split(":")
        a, n = hexaddr(a), int(n)
        for i in range(n):
            table_entry(tr.byte(a + 2 * i) << 8 | tr.byte(a + 2 * i + 1), (a + 2 * i, a + 2 * i + 1))
    for spec in args.rts_words:
        a, n = spec.split(":")
        a, n = hexaddr(a), int(n)
        for i in range(n):
            ptr = (tr.byte(a + 2 * i) | tr.byte(a + 2 * i + 1) << 8) + 1
            table_entry(ptr & 0xFFFF, (a + 2 * i, a + 2 * i + 1))
    for spec in args.split:
        lo, hi, n = spec.split(":")
        lo, hi, n = hexaddr(lo), hexaddr(hi), int(n)
        for i in range(n):
            table_entry(tr.byte(lo + i) | tr.byte(hi + i) << 8, (lo + i, hi + i))
    tr.run(entries)

    ncode = sum(1 for c in tr.code if c)
    print(f"bank ${args.bank:02X} @ ${args.base:04X}: {ncode} of {BANK_SIZE} bytes reached as code")
    for p in tr.problems:
        print("problem:", p)
    if not args.quiet:
        for a, b in tr.gaps():
            print(f"gap ${a:04X}-${b:04X} ({b - a + 1} bytes)")
    if args.externals:
        ext = sorted(a for a, k in tr.external.items() if 0x8000 <= a < 0xC000 and k & {"call", "jump", "table"})
        print("externals:", " ".join(f"{a:04X}" for a in ext))
    if args.info:
        names = {}
        if args.known:
            # Names for PRG RAM seen at $8000-$BFFF are left out: there they
            # would clash with ROM labels of whichever bank is mapped. Those
            # operands are named by 'symbol' rules in tools/trace/*.fixups.
            names.update({a: v for a, v in include_names().items()
                          if not 0x8000 <= a < 0xC000})
            lbl = ROOT / "build" / "simcity.lbl"
            if lbl.exists():
                for addr, val in fixed_bank_names(lbl).items():
                    if not (args.base <= addr < args.base + BANK_SIZE):
                        names[addr] = val
        for path in args.names:
            names.update(read_names(path))
        part = (0, BANK_SIZE)
        if args.part:
            part = tuple(int(x, 16) for x in args.part.split(":"))
        write_info(args.info, tr, "baserom/simcity.nes", args.bank, names, part)
        print("wrote", args.info)
    return 0


if __name__ == "__main__":
    sys.exit(main())
