# How this disassembly is made

This page explains how the project works, so anyone can check what we did
and how sure we are about it.

## Who does the work

The disassembly is written by an AI coding assistant (Claude, running in
Claude Code). The project owner directs it and reviews the results. Commits
made by the assistant carry a `Co-Authored-By` trailer that says so. All labels,
comments and documentation are written fresh for this project, and nothing
is copied from any other disassembly.

### Naming in parallel

Most label names were first proposed by several instances of the assistant
working at the same time, each on a few banks. Each one:

- read only this project's own source, includes, docs and names files, and
  never the third-party reference disassembly;
- named what the code shows, using a name that says what a routine *does*
  when its purpose wasn't clear, and marking guesses **Tentative**;
- wrote its proposals to a scratch file instead of the repository.

The proposals were then merged into the repository with these steps:

1. A merge script rejects any proposal whose name is already used anywhere in
   the ROM, or that doesn't match an automatic label at that address. It also
   rejects two different names for one RAM address.
2. Clashes between groups were settled by reading the code. For example,
   `$06CC` turned out to be scratch shared by unrelated code, so it got a
   neutral name rather than either group's.
3. Every bank is regenerated and the ROM must still match.
4. A sample of names was checked against the code by hand.
5. Findings that go into the wiki (bugs, hidden codes, unused code) were each
   checked again before being written up.

Leads that haven't had that second check are kept in [leads.md](leads.md).

A second round named the branch targets inside routines as local labels
(`@loop`, `@too_dear`, `@not_road`), which only need to be unique within
their routine. `tools/localize_labels.py` checks that every local name is
defined once per routine and only branched to from inside it.

A third round named CPU RAM. Each agent got every raw address used mostly
by its banks, with each instruction that touches it. Where two groups named
overlapping ranges (scratch bytes that different screens reuse), the range
was split so each name covers only the bytes used for that role. Code that
reads its operands off the stack (`tsx`, then `$0103,x`...) is written as
`STACK+3,x` rather than with the names of the variables that happen to live
at those addresses. Rejected proposals are not recorded; one reported bug
was dropped after a second reading showed the code was correct.

The emulator is used to settle questions the code alone leaves open. FCEUX
runs headless with a Lua script that presses buttons, reads RAM and logs
writes to an address with the program counter. The scripts are not part of
the repository; each finding they settled says in the wiki what was run.

"Every label has a name" is not the same as "every name is proven". Names
come from one reading of the code; comments mark guesses **Tentative**, and
a name can still be corrected when a later reading or a test in the emulator
shows something else.

## Inputs

| Input | Where it came from | Committed? |
|-------|-------------------|------------|
| ROM image `simcity.nes` | Video Game History Foundation release (see [sources.md](sources.md)) | **No**, you provide your own copy |
| Commented disassembly `sims_latest_06.11.18.rar` | Same release | **No**, used only for reference |
| Strategy guide PDF v1.7 | Same release | **No**, used only for reference |

The build only accepts the exact ROM we work from:

```
SHA-1  6ba9ea7000b2beb1a8ffabd198f4dc1338cb850e   (262,160 bytes, iNES header included)
```

`make` checks this hash before it builds and again on the output.

## Method

1. **Start from a byte-exact shell.** Each 8 KiB PRG bank starts as a single
   `ROMDATA` line, which copies its bytes straight out of the base ROM. The
   build already produces the original ROM exactly, so the project never
   starts from a broken state.
2. **Replace raw bytes with source, one bank at a time.**
   - `tools/trace6502.py` follows the code from known entry points
     (vectors, and calls from other banks, filtered by hand) and marks what
     is code and what is data. It understands the game's far calls.
   - Entry points and our names for each bank are kept in
     `tools/trace/bankNN.entries` and `tools/trace/bankNN.names`.
   - `da65` disassembles using the tracer's map, and `tools/import_bank.py`
     turns that into `src/bankNN.s`, using the shared includes and macros.
   - Every bank exports its named labels, and the build auto-imports them
     (`ca65 -U`), so other banks can call their routines by name.
   - Most banks are generated entirely from their files in `tools/trace/`
     (`.args`, `.entries`, `.names`) by `tools/reimport_bank.sh NN`, or for
     banks `$00` and `$0A` by `tools/reimport_sound_banks.sh`. Names and
     comments are changed in those files and the script is re-run. Banks
     `$0B` and `$0F` were imported earlier and are edited by hand.
   - `tools/link_names.py` (run by both reimport scripts) keeps every bank's
     `.export` block complete and writes far calls with the target's name
     (`farcall LoadCity, $00, $F3`), looking the name up in whichever bank
     the call maps at the target address.
   - `tools/localize_labels.py` (also run by the reimport scripts) turns a
     branch target that is only reached from inside its own routine into a
     ca65 local label: `@Lxxxx` until it has a name, `@name` after. Labels
     reached from anywhere else stay global.
   - `tools/apply_fixups.py` (run last) applies `tools/trace/bankNN.fixups`:
     operands da65 can't write the way we want. Its `symbol` rules name PRG
     RAM bank 0 where the code sees it at `$8000`, a window that in other
     banks holds ROM; the tracer leaves RAM names in `$8000`–`$BFFF` out so
     they can't clash with code labels.
   - Banks `$08` (metasprites) and `$0E` (DMC samples) hold no code, so
     `tools/gen_data_banks.py` lays them out by structure instead of going
     through da65.
3. **Rebuild and compare after every change.** The output must still match
   the SHA-1 above. A change that breaks the match does not get committed.
4. **Document what we learn.** Technical findings go in `docs/`, and
   game-facing articles go in `wiki/`.

## Measuring progress

`tools/progress.py` (run with `make progress`) adds up how many PRG bytes are
still pulled in raw through `ROMDATA` lines. Everything else counts as
disassembled, and the result is written into the README's tracker.

- Only PRG ROM (128 KiB) is counted. CHR ROM (graphics) stays binary and is
  left out.
- "Disassembled" means "written out as source". It does not mean every label
  is understood. Code can be in source and still be poorly understood.
- So the tracker also counts **named labels**: labels in each bank's source
  that have a real name rather than da65's automatic `Lxxxx` name. This is
  the better measure of how much is understood, though a name can still be
  Tentative.

Byte coverage can't tell code that was never traced from real data: both
are written out as source. `tools/find_untraced.py` looks for that. It decodes
every run of data bytes as 6502 code and lists the blocks that look like real
routines; each hit is read by hand before it is traced. Its rules are in the
script's header.

## How sure we are: confidence labels

Every claim in `docs/` and `wiki/` carries one of these labels:

| Label | Meaning |
|-------|---------|
| **Verified** | We confirmed it ourselves in the ROM or code. An address is given so you can check it too. |
| **Observed** | Seen while running the game in an emulator, but not traced in code yet. |
| **Reported** | Comes from an outside source (cited) and we have not checked it yet. |
| **Tentative** | Our own best guess. It still needs proof. |

When an outside source and our own findings disagree, we write down both and
say which one the code supports.

## Tools

| Tool | Version used | Purpose |
|------|--------------|---------|
| cc65 (`ca65`, `ld65`, `da65`) | 2.19 (Ubuntu package; reports V2.18) | assembling, linking, raw disassembly |
| GNU Make | 4.3 | build |
| Python | 3.13 | `tools/` scripts |
| unar | 1.10.1 | opening the reference archive |
| FCEUX | 2.6.5 | checking behaviour in an emulator (for **Observed** claims); not part of the build |

See [building.md](building.md) to set up a build yourself.
