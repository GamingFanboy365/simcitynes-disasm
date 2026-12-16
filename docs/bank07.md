# Bank $07: title screen and window helpers

Bank `$07` runs at `$8000`, usually with bank `$09` at `$A000`. The source is
[`src/bank07.s`](../src/bank07.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## `TitleScreen` (`$849F`)

`RunModeStep` (bank `$0F`) far-calls this once, while `$0583` is 0. It draws
the packed screen at `$8679` and starts song 1, then runs a small state
machine in `$0142` (four big-endian handlers at `$8546`) once a frame. The
second state waits for A or Start on controller 1 and fades out.

While it runs, holding **A+B+Up+Left on controller 2** far-calls
`EraseSaveAndReset` (bank `$03`), which clears the save and restarts the game.

## Other entry points

21 more routines are far-called, mostly from bank `$09` and a few from banks
`$0C` and `$0D`. `$8A38` dispatches through a 9-entry big-endian table at
`$8A3B`. Both tables use bank `$09`'s `JumpTableBigEndian`, so this code
expects bank `$09` at `$A000`. Not described yet.

## Leftover bytes

`Bank07Leftover` (`$9803`–`$9FFF`, 2,045 bytes) is mostly `$FF` with stray
bits set. No code reads it.

## Rebuilding

`tools/reimport_bank.sh 07`.
