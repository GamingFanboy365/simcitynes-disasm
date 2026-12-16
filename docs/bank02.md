# Bank $02: banner graphics and disaster icons

Bank `$02` runs at `$A000`. The source is [`src/bank02.s`](../src/bank02.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## Routines

| Address | Called from | What it does |
|---------|-------------|--------------|
| `SetBannerChrBanks` (`$A000`) | bank `$03` (`$A18E`) | Sets CHR banks 0–3 for `banner_number` from four 36-entry tables (`BannerChr0`–`BannerChr3`, `$A01B`–`$A0AA`) |
| `DrawPresentIcons` (`$A0AB`) | bank `$0C` (`$82B0`, `$82E7`) | Copies icon graphics into work RAM (`$7D2F`, `$7F0F`), then one icon for each present waiting to be placed (`$0616`–`$0619`; see below) |
| `$A63F` | bank `$0D` (`$A046`) | A screen loop that calls bank `$0C`'s `$8BF9` and moves sprites by the low bits of `$0527`. **Tentative:** a selection screen. |

## Data

Most of the rest of the bank is data that the routines above and the
metasprite code read. 27 of the 169 metasprite pointers in bank `$0F` point
into `$A000`–`$BFFF`; which bank they read depends on the caller and is not
traced yet.

## Rebuilding

`tools/reimport_bank.sh 02`.
