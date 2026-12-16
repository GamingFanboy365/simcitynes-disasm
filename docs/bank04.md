# Bank $04: banner screen helpers

Bank `$04` runs at `$8000`, and only while `ShowBannerScreen` (bank `$03`)
runs: the far call from bank `$0C` (`$8519`) is the only place that maps it.
The source is [`src/bank04.s`](../src/bank04.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## Routines

All three are called from bank `$03`.

| Address | What it does |
|---------|--------------|
| `BannerPalette` (`$8000`) | Loads palette `$81`, or `$89` for banner 8 and `$8A` for banner 9, through `LoadPalette` |
| `$8017` | Does extra work only for banner `$1C` |
| `$81C9` | Not described yet |

## Data

`$82CB`–`$9FFF` is data for the banner screens. Not decoded yet.

## Rebuilding

`tools/reimport_bank.sh 04`.
