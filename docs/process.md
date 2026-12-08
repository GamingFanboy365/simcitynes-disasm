# How this disassembly is made

This page explains how the project works, so anyone can check what we did
and how sure we are about it.

## Who does the work

The disassembly is written by an AI coding assistant (Claude, running in
Claude Code). The project owner directs it and reviews the results. Commits
made by the assistant carry a `Co-Authored-By` trailer that says so. All labels,
comments and documentation are written fresh for this project, and nothing
is copied from any other disassembly.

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
2. **Replace raw bytes with source, one piece at a time.** We find code with
   `da65` and by following jumps and calls by hand. Each piece goes in as
   instructions or as `.byte`/`.word` data, with our own labels and comments,
   and its `ROMDATA` range shrinks to match.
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

See [building.md](building.md) to set up a build yourself.
