# Bank $09: menu screens

Bank `$09` runs at `$A000`. It's far-called by main-thread modes `$0B` and
`$10` (bank `$0C`, `$84E4`, `$85A7`) and by the front end (bank `$01`,
`$A9E2`), and it calls banks `$06` and `$07` at `$8000` heavily. The source is
[`src/bank09.s`](../src/bank09.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## Dispatch

`JumpTableBigEndian` (`$B503`) takes an index in A and jumps through the
table of **big-endian** addresses (high byte first) right after the `JSR`. It
never returns to its caller. Banks `$06` and `$07` use it too.

| Table | Entries | Index |
|-------|---------|-------|
| `MenuStateTable` (`$A09A`) | 16 | `$0117` |
| `MapCellHandlers` (`$A73D`) | 10 | `$0113` |

`InitMenuScreen` (bank `$06`) doubles `$0117`, so screen *n* starts at
state 2*n*. The screens, from a first reading of their handlers:

| Screen | What it is |
|--------|------------|
| 0 | The map, with menu items that pick a layer: plain, power, and the nibble maps the simulation keeps (bank `$0B`) |
| 1 | Graphs (`GraphScreenSetup` is its setup state) |
| 2 | Budget |
| 3 | Evaluation |
| 4 | Statistics |
| 5 | Event log ("Become Town", "Fire", "Monster Attack", "Melt Down" and others, stored as plain ASCII) |
| 6 | Loan |
| 7 | Map-number select, used by the front end |

`MapCellHandlers` has one handler per map layer; each returns the tile and
ExRAM byte for one map cell.

## PRG RAM bank switch

`GraphScreenSetup` (`$AEB6`) and `$AED2` map PRG RAM bank 0 at `$6000` (writing
`MMC5_PRG_RAM_BANK`), far-call into banks `$06` and `$07`, then map bank 4
back. It's the only code outside bank `$0F` that changes the PRG RAM bank.

## Rebuilding

`tools/reimport_bank.sh 09`.
