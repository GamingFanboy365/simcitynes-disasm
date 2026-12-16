#!/usr/bin/env python3
"""Turn labels that are only branched to from inside one routine into ca65
cheap local labels (@name), in src/bank*.s.

A label becomes local when:
  - it is da65's automatic name (Lxxxx) or already local (@...), and
  - every reference to it is a branch or a plain JMP, and
  - every reference is in the same scope as the label: between the same two
    normal (non-@) labels, which is how ca65 scopes @ labels.
Automatic names become @Lxxxx; names from a names file that start with @ are
kept as they are. Keeping one label normal can split a scope, so the check
repeats until nothing changes. A local name that cannot be local (referenced
from another scope, or used twice in one scope) is reported as an error.

Usage: tools/localize_labels.py [FILE ...]   (default: every src/bank*.s)
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEF_RE = re.compile(r"^(@?[A-Za-z_]\w*):")
AUTO_RE = re.compile(r"^@?L[0-9A-F]{4}$")
INSN_RE = re.compile(r"^(?:@?[A-Za-z_]\w*:)?\s+([a-z]{3}|\.\w+|farcall(?:_xy)?)\b\s*(.*)$")
FLOW = {"bpl", "bmi", "bvc", "bvs", "bcc", "bcs", "bne", "beq", "jmp"}
NAME_RE = re.compile(r"@?[A-Za-z_]\w*")


def localize(lines):
    # Normal labels and automatic labels (Lxxxx / @Lxxxx) are unique in a
    # file, so they are keyed by name. Named locals (@loop ...) repeat from
    # routine to routine, so they are kept as a list and checked per scope.
    defs, named_locals = {}, []
    for i, line in enumerate(lines):
        m = DEF_RE.match(line)
        if m:
            n = m.group(1)
            if n.startswith("@") and not AUTO_RE.match(n):
                named_locals.append((n, i))
            else:
                defs[n] = i
    refs = {n: [] for n in defs}                  # name -> [(line, is_flow)]
    local_refs = []                               # (name, line, is_flow)
    local_names = {n for n, _ in named_locals}
    for i, line in enumerate(lines):
        code = line.split(";", 1)[0]
        m = INSN_RE.match(code)
        if not m:
            continue
        op, arg = m.groups()
        indirect = op == "jmp" and arg.lstrip().startswith("(")
        for tok in NAME_RE.findall(arg):
            flow = op in FLOW and not indirect
            if tok in refs:
                refs[tok].append((i, flow))
            elif tok in local_names:
                local_refs.append((tok, i, flow))

    cand = {n for n in defs if AUTO_RE.match(n)
            and refs[n] and all(flow for _, flow in refs[n])}
    while True:
        starts = sorted(i for n, i in defs.items() if n not in cand)

        def scope(i):
            s = -1
            for st in starts:
                if st <= i:
                    s = st
                else:
                    break
            return s

        bad = {n for n in cand
               if any(scope(r) != scope(defs[n]) for r, _ in refs[n])}
        if not bad:
            break
        cand -= bad

    errors = []
    seen = {}
    for n in cand:
        new = n if n.startswith("@") else "@" + n
        seen[(scope(defs[n]), new)] = defs[n]
    for n in defs:
        if n.startswith("@") and n not in cand:
            errors.append(f"{n} (line {defs[n] + 1}) cannot be a local label here")
    for n, i in named_locals:
        key = (scope(i), n)
        if key in seen:
            errors.append(f"{n} used twice in one routine (lines {seen[key] + 1} and {i + 1})")
        seen[key] = i
    for n, i, flow in local_refs:
        if (scope(i), n) not in seen:
            errors.append(f"{n} at line {i + 1} has no label of that name in its routine")
        elif not flow:
            errors.append(f"{n} at line {i + 1} is used as data; it needs a normal label")

    rename = {n: "@" + n for n in cand if not n.startswith("@")}
    if rename:
        pat = re.compile(r"(?<![\w@])(" + "|".join(map(re.escape, rename)) + r")\b")
        lines = [pat.sub(lambda m: rename[m.group(1)], l) for l in lines]
    return lines, errors


def main():
    files = [pathlib.Path(a) for a in sys.argv[1:]] or sorted((ROOT / "src").glob("bank*.s"))
    failed = False
    for path in files:
        text = path.read_text()
        lines, errors = localize(text.splitlines())
        for e in errors:
            print(f"{path}: {e}", file=sys.stderr)
            failed = True
        new = "\n".join(lines) + "\n"
        if new != text:
            path.write_text(new)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
