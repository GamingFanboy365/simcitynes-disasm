# SimCity (NES prototype) disassembly

A disassembly of the unreleased NES version of **SimCity** (Nintendo, dated
1990). The prototype was preserved and released by the
[Video Game History Foundation](https://gamehistory.org/simcity/) in
December 2018. The source here assembles with
[cc65](https://cc65.github.io/) into a byte-identical copy of that ROM.

## Progress

<!-- progress:start -->
**PRG disassembled: 100.00%** (131,072 of 131,072 bytes)

`██████████████████████████████`

**Labels named: 100.00%** (3,861 of 3,861)

`██████████████████████████████`

**RAM named: 100.00%** (527 named in `include/ram.inc`, 0 addresses still raw)

`██████████████████████████████`

| Bank | Disassembled | Named labels | Named |
|------|-------------:|-------------:|-------|
| $00 | 100.00% |  134 of 134  | `████████████████████` |
| $01 | 100.00% |  197 of 197  | `████████████████████` |
| $02 | 100.00% |   35 of 35   | `████████████████████` |
| $03 | 100.00% |  406 of 406  | `████████████████████` |
| $04 | 100.00% |   37 of 37   | `████████████████████` |
| $05 | 100.00% |  242 of 242  | `████████████████████` |
| $06 | 100.00% |   85 of 85   | `████████████████████` |
| $07 | 100.00% |  337 of 337  | `████████████████████` |
| $08 | 100.00% |   95 of 95   | `████████████████████` |
| $09 | 100.00% |  393 of 393  | `████████████████████` |
| $0A | 100.00% |  339 of 339  | `████████████████████` |
| $0B | 100.00% |  495 of 495  | `████████████████████` |
| $0C | 100.00% |  463 of 463  | `████████████████████` |
| $0D | 100.00% |  326 of 326  | `████████████████████` |
| $0E | 100.00% |    4 of 4    | `████████████████████` |
| $0F | 100.00% |  273 of 273  | `████████████████████` |

_Disassembled: PRG bytes written as source rather than pulled raw from the base ROM (CHR graphics are not counted). Named: labels with a real name rather than da65's automatic `Lxxxx` (local `@Lxxxx` labels inside routines count as unnamed). RAM: CPU RAM addresses with a name, against distinct addresses still written as raw numbers. Regenerate with `make progress`._
<!-- progress:end -->

## Building

You need cc65, GNU Make and Python 3, plus your own copy of the ROM at
`baserom/simcity.nes` (SHA-1 `6ba9ea7000b2beb1a8ffabd198f4dc1338cb850e`).
The ROM is not included.

```bash
make
```

`make` builds `build/simcity.nes` and checks that it matches the original.
See [docs/building.md](docs/building.md) for details.

## Assets

`make assets` (run automatically by the first `make`) uses the Python tools
in `tools/assets/` to extract the graphics as PNG pages, the palettes, every
metasprite built from its tiles in its own colours, the moving objects
(helicopter, plane, boat, train, monster, tornado), the DMC samples as WAV,
the scenario maps (still and animated) and every animated map tile from your
ROM into `assets/`. CHR ROM is built back from those pages, so edited
graphics end up in the ROM. The extracted files
are the game's own artwork and are never committed. See
[docs/assets.md](docs/assets.md).

## Documentation

- [docs/](docs/README.md): technical notes and how the project works
  ([process](docs/process.md), [sources](docs/sources.md),
  [ROM layout](docs/rom-layout.md))
- [wiki/](wiki/README.md): articles about the game, including the
  [unused content list](wiki/unused-content.md)

## License

Everything in this repository is dedicated to the public domain under
[CC0 1.0](LICENSE). That covers only work written for this project. The game
itself is not included.
