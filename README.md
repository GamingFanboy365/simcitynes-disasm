# SimCity (NES prototype) disassembly

A disassembly of the unreleased NES version of **SimCity** (Nintendo, dated
1990). The prototype was preserved and released by the
[Video Game History Foundation](https://gamehistory.org/simcity/) in
December 2018. The source here assembles with
[cc65](https://cc65.github.io/) into a byte-identical copy of that ROM.

## Progress

<!-- progress:start -->
**PRG disassembled: 43.75%** (57,344 of 131,072 bytes)

`█████████████░░░░░░░░░░░░░░░░░`

| Bank | Disassembled | Progress |
|------|-------------:|----------|
| $00 | 100.00% | `████████████████████` |
| $01 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $02 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $03 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $04 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $05 | 100.00% | `████████████████████` |
| $06 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $07 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $08 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $09 |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $0A | 100.00% | `████████████████████` |
| $0B | 100.00% | `████████████████████` |
| $0C | 100.00% | `████████████████████` |
| $0D | 100.00% | `████████████████████` |
| $0E |   0.00% | `░░░░░░░░░░░░░░░░░░░░` |
| $0F | 100.00% | `████████████████████` |

_Counts PRG bytes written as source rather than pulled raw from the base ROM. CHR graphics are not counted. Regenerate with `make progress`._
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
