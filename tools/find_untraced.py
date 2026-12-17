#!/usr/bin/env python3
"""Look for code that is still written as .byte data.

The tracer only finds code it can reach from its entry points. A routine
that nothing calls, or that is only reached through a raw address or a
pointer table the tracer was not told about, stays as .byte lines, and the
progress tracker counts those bytes as disassembled all the same.

This assembles every bank with a listing, marks each byte as code or data,
and then, inside every run of data bytes, tries to decode 6502 code from
each byte. A start is reported when it decodes into a block that:
  - has at least 8 instructions and ends in RTS, RTI or JMP;
  - uses only official opcodes and no (zp,X) mode (this game hardly uses it);
  - never repeats an instruction with the same operand back to back;
  - has every branch that lands inside the block land on an instruction;
  - has no absolute operand below $0100 or outside RAM, PPU, APU, MMC5 and
    $6000-$FFFF.
It also reports any JSR, JMP or far call in traced code whose target label
is in data.

Hits are candidates, not proof: table bytes sometimes decode cleanly. Read
each one before tracing it (add it to tools/trace/bankNN.entries).

Usage:
    tools/find_untraced.py
"""

import pathlib
import re
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
BASEROM = ROOT / "baserom" / "simcity.nes"

BASE = {0x0: 0xA000, 0x1: 0xA000, 0x2: 0xA000, 0x3: 0xA000, 0x4: 0x8000,
        0x5: 0x8000, 0x6: 0x8000, 0x7: 0x8000, 0x8: 0x8000, 0x9: 0xA000,
        0xA: 0xA000, 0xB: 0xA000, 0xC: 0x8000, 0xD: 0xA000, 0xE: 0xC000,
        0xF: 0xE000}
# Segments that do not start at the bank's first byte: bank offset of each
SEGMENT_OFFSET = {"BANK0A_SOUND": 0x1800}

MNEMONICS = set("""adc and asl bcc bcs beq bit bmi bne bpl brk bvc bvs clc cld
cli clv cmp cpx cpy dec dex dey eor inc inx iny jmp jsr lda ldx ldy lsr nop
ora pha php pla plp rol ror rti rts sbc sec sed sei sta stx sty tax tay tsx
txa txs tya farcall farcall_xy""".split())
DATA_DIRECTIVES = {".byte", ".word", ".addr", ".incbin", ".res", ".dbyt"}

# Official opcodes: opcode -> (mnemonic, mode)
OPCODES = {}
for entry in """00 brk imp|01 ora izx|05 ora zp|06 asl zp|08 php imp|09 ora imm
|0A asl acc|0D ora abs|0E asl abs|10 bpl rel|11 ora izy|15 ora zpx|16 asl zpx
|18 clc imp|19 ora aby|1D ora abx|1E asl abx|20 jsr abs|21 and izx|24 bit zp
|25 and zp|26 rol zp|28 plp imp|29 and imm|2A rol acc|2C bit abs|2D and abs
|2E rol abs|30 bmi rel|31 and izy|35 and zpx|36 rol zpx|38 sec imp|39 and aby
|3D and abx|3E rol abx|40 rti imp|41 eor izx|45 eor zp|46 lsr zp|48 pha imp
|49 eor imm|4A lsr acc|4C jmp abs|4D eor abs|4E lsr abs|50 bvc rel|51 eor izy
|55 eor zpx|56 lsr zpx|58 cli imp|59 eor aby|5D eor abx|5E lsr abx|60 rts imp
|61 adc izx|65 adc zp|66 ror zp|68 pla imp|69 adc imm|6A ror acc|6C jmp ind
|6D adc abs|6E ror abs|70 bvs rel|71 adc izy|75 adc zpx|76 ror zpx|78 sei imp
|79 adc aby|7D adc abx|7E ror abx|81 sta izx|84 sty zp|85 sta zp|86 stx zp
|88 dey imp|8A txa imp|8C sty abs|8D sta abs|8E stx abs|90 bcc rel|91 sta izy
|94 sty zpx|95 sta zpx|96 stx zpy|98 tya imp|99 sta aby|9A txs imp|9D sta abx
|A0 ldy imm|A1 lda izx|A2 ldx imm|A4 ldy zp|A5 lda zp|A6 ldx zp|A8 tay imp
|A9 lda imm|AA tax imp|AC ldy abs|AD lda abs|AE ldx abs|B0 bcs rel|B1 lda izy
|B4 ldy zpx|B5 lda zpx|B6 ldx zpy|B8 clv imp|B9 lda aby|BA tsx imp|BC ldy abx
|BD lda abx|BE ldx aby|C0 cpy imm|C1 cmp izx|C4 cpy zp|C5 cmp zp|C6 dec zp
|C8 iny imp|C9 cmp imm|CA dex imp|CC cpy abs|CD cmp abs|CE dec abs|D0 bne rel
|D1 cmp izy|D5 cmp zpx|D6 dec zpx|D8 cld imp|D9 cmp aby|DD cmp abx|DE dec abx
|E0 cpx imm|E1 sbc izx|E4 cpx zp|E5 sbc zp|E6 inc zp|E8 inx imp|E9 sbc imm
|EA nop imp|EC cpx abs|ED sbc abs|EE inc abs|F0 beq rel|F1 sbc izy|F5 sbc zpx
|F6 inc zpx|F8 sed imp|F9 sbc aby|FD sbc abx|FE inc abx""".split("|"):
    op, mnem, mode = entry.split()
    OPCODES[int(op, 16)] = (mnem, mode)
SIZE = {"imp": 1, "acc": 1, "imm": 2, "zp": 2, "zpx": 2, "zpy": 2, "izx": 2,
        "izy": 2, "rel": 2, "abs": 3, "abx": 3, "aby": 3, "ind": 3}
SHIFTS = {"inx", "iny", "dex", "dey", "asl", "lsr", "rol", "ror", "pha", "pla"}

LINE_RE = re.compile(r"^([0-9A-F]{6})r\s+(\d+)\s{2}(?:[0-9A-Frr]{2} ?)*\s*(.*)$")
LABEL_RE = re.compile(r"^(@?[A-Za-z_]\w*):\s*(.*)$")
CALL_RE = re.compile(r"^(jsr|jmp|farcall|farcall_xy)\s+\(?([A-Za-z_]\w*)")


def listing(bank, outdir):
    src = ROOT / "src" / f"bank{bank:02X}.s"
    lst = outdir / f"bank{bank:02X}.lst"
    subprocess.run(["ca65", "-U", "-I", "include", "--bin-include-dir", ".",
                    "-l", str(lst), "-o", str(outdir / f"bank{bank:02X}.o"),
                    str(src)], cwd=ROOT, check=True)
    return lst


def read_listing(bank, lst):
    """Returns ({offset: 'C' or 'D'}, {offset: label}, [(offset, statement)])."""
    stmts, labels, lines, seg = [], {}, [], 0
    for raw in lst.read_text(errors="replace").splitlines():
        m = LINE_RE.match(raw)
        if not m or m.group(2) != "1":
            continue
        src = re.sub(r";.*", "", m.group(3)).strip()
        seg_m = re.match(r'^\.segment\s+"(\w+)"', src)
        if seg_m:
            seg = SEGMENT_OFFSET.get(seg_m.group(1), 0)
            continue
        off = int(m.group(1), 16) + seg
        lab = LABEL_RE.match(src)
        if lab:
            if not lab.group(1).startswith("@"):
                labels[off] = lab.group(1)
            src = lab.group(2).strip()
        if not src:
            continue
        word = src.split()[0].lower()
        if word in MNEMONICS:
            stmts.append((off, "C"))
            lines.append((off, src))
        elif word in DATA_DIRECTIVES:
            stmts.append((off, "D"))
    stmts.sort()
    kind = {}
    for i, (off, k) in enumerate(stmts):
        end = stmts[i + 1][0] if i + 1 < len(stmts) else 0x2000
        for a in range(off, min(end, 0x2000)):
            kind[a] = k
    return kind, labels, lines


def plausible_address(v):
    return (v < 0x0800 or 0x2000 <= v <= 0x2007 or 0x4000 <= v <= 0x4017
            or 0x5100 <= v <= 0x5FFF or v >= 0x6000)


def decode_block(prg, start, end):
    """The instructions from start to an RTS/RTI/JMP inside [start, end), or None."""
    a, ins = start, []
    while a < end:
        op = prg[a]
        if op not in OPCODES:
            return None
        mnem, mode = OPCODES[op]
        size = SIZE[mode]
        if a + size > end or mnem in ("brk", "sed", "clv") or mode == "izx":
            return None
        operand = prg[a + 1:a + size]
        if mode in ("abs", "abx", "aby"):
            v = operand[0] | operand[1] << 8
            if v < 0x100 or not plausible_address(v):
                return None
        if ins and ins[-1][1] == mnem and ins[-1][3] == operand and mnem not in SHIFTS:
            return None
        ins.append((a, mnem, mode, operand))
        a += size
        if mnem in ("rts", "rti", "jmp"):
            break
    else:
        return None
    starts = {i[0] for i in ins}
    for at, mnem, mode, operand in ins:
        if mode == "rel":
            d = operand[0]
            target = at + 2 + (d - 256 if d > 127 else d)
            if start <= target < a and target not in starts:
                return None
    return ins


def main():
    rom = BASEROM.read_bytes()[16:16 + 0x20000]
    banks = {}
    with tempfile.TemporaryDirectory() as tmp:
        for b in range(16):
            banks[b] = read_listing(b, listing(b, pathlib.Path(tmp)))
    by_name = {}
    for b, (_, labels, _) in banks.items():
        for off, name in labels.items():
            by_name.setdefault(name, (b, off))

    hits = 0
    print("Code-like blocks inside data:")
    for b, (kind, labels, _) in banks.items():
        prg = rom[b * 0x2000:(b + 1) * 0x2000]
        a = 0
        while a < 0x2000:
            if kind.get(a) != "D":
                a += 1
                continue
            run_start = a
            while a < 0x2000 and kind.get(a) == "D":
                a += 1
            pos = run_start
            while pos < a:
                ins = decode_block(prg, pos, a)
                if ins and len(ins) >= 8:
                    stop = ins[-1][0] + SIZE[ins[-1][2]]
                    owner = max((o for o in labels if o <= pos), default=None)
                    where = f" (in {labels[owner]})" if owner is not None else ""
                    print(f"  bank ${b:02X} ${BASE[b] + pos:04X}-${BASE[b] + stop - 1:04X}: "
                          f"{len(ins)} instructions{where}")
                    hits += 1
                    pos = stop
                else:
                    pos += 1
    if not hits:
        print("  none")

    print("Calls and jumps whose target label is data:")
    bad = 0
    for b, (_, _, lines) in banks.items():
        for off, src in lines:
            m = CALL_RE.match(src)
            if m and m.group(2) in by_name:
                tb, to = by_name[m.group(2)]
                if banks[tb][0].get(to) == "D":
                    print(f"  bank ${b:02X} ${BASE[b] + off:04X}: {src}")
                    bad += 1
    if not bad:
        print("  none")


if __name__ == "__main__":
    main()
