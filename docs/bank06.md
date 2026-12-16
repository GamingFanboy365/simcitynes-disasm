# Bank $06: helpers for bank $09

Bank `$06` runs at `$8000`. Every far call into it comes from bank `$09`,
with bank `$09` at `$A000`, except `$81BF` and `$821E`. Bank `$07` calls those
two (`$8EEE`, `$8ECE`) with **bank `$07` itself** mapped at `$A000`. **Tentative:** so that
bank `$06` code can read bank `$07`'s data there. The source is [`src/bank06.s`](../src/bank06.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## Entry points

`$8000`, `$806B`, `$80B9`, `$80F6`, `$8183`, `$81BF`, `$8215`, `$821E`,
`$8251`, `$8316`, `$834E` and `$8A69`. Not described yet. `$8215` is called
by bank `$09`'s `GraphScreenSetup`, which maps PRG RAM bank 0 at `$6000` around
the call.

## Data

The code takes 1,086 bytes; the rest of the bank is data it reads.

## Unused code

| Address | What it is |
|---------|------------|
| `Unused8097` (`$8097`–`$80AF`) | 25 bytes of code between two routines. Nothing jumps to it or points to it. |

## Rebuilding

`tools/reimport_bank.sh 06`.
