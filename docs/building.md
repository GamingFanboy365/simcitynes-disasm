# Building

## Requirements

- cc65 (for `ca65` and `ld65`; `da65` is useful too)
- GNU Make
- Python 3 (for `make progress`)
- `sha1sum` (GNU coreutils)

On Debian/Ubuntu:

```bash
sudo apt-get install cc65 make python3
```

## Base ROM

The build pulls every byte that hasn't been disassembled yet out of the
original ROM, so you need your own copy:

```
baserom/simcity.nes   SHA-1 6ba9ea7000b2beb1a8ffabd198f4dc1338cb850e
```

The `baserom/` folder is git-ignored. The ROM is never committed.

## Build

```bash
make
```

This assembles `src/*.s`, links them with `cfg/simcity.cfg` into
`build/simcity.nes`, and checks the result against `simcity.sha1`. The
output must match the original exactly. `build/simcity.map` and
`build/simcity.dbg` (a cc65 debug file) are written alongside it.

Other targets:

```bash
make progress   # recount progress and update the README tracker
make clean      # delete build/
```

## Layout

| Path | Contents |
|------|----------|
| `src/header.s` | iNES header |
| `src/bankNN.s` | PRG bank `$NN` (8 KiB each, `$00`–`$0F`) |
| `src/chr.s` | CHR ROM |
| `include/` | shared include files (`baserom.inc` defines `ROMDATA`/`CHRDATA`) |
| `cfg/simcity.cfg` | ld65 memory map: one memory area per bank at its CPU window |
| `tools/` | helper scripts |
| `docs/` | technical notes and process documents |
| `wiki/` | articles about the game |
