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
| `Bank09StateTable` (`$A09A`) | 16 | `$0117` |
| `Bank09Table2` (`$A73D`) | 10 | `$0113` |

**Tentative:** `$0117` is the current menu screen.

## PRG RAM bank switch

`WithRamBank0` (`$AEB6`) and `$AED2` map PRG RAM bank 0 at `$6000` (writing
`MMC5_PRG_RAM_BANK`), far-call into banks `$06` and `$07`, then map bank 4
back. It's the only code outside bank `$0F` that changes the PRG RAM bank.

## Rebuilding

`tools/reimport_bank.sh 09`.
