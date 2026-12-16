# Bank $0D: main-thread helpers

Bank `$0D` runs at `$A000` beside bank `$0C` (see [bank0C.md](bank0C.md)).
Its entry points are bank `$0C`'s calls into `$A000`–`$BFFF` and the four
mode handlers there. The source is [`src/bank0D.s`](../src/bank0D.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## Sound request stubs

`$A087`–`$A0AD` are tiny routines that set one sound request bit and return:

| Routine | Sets |
|---------|------|
| `PlaySfx01`, `PlaySfx02`, `PlaySfx04`, `PlaySfx08` | `sfx_request` bit 0, 1, 2, 3 |
| `PlaySfx2_04`, `PlaySfx2_08`, `PlaySfx2_20`, `PlaySfx2_40` | `sfx2_request` |
| `SetSfxRequest`, `SetSfx2Request` | the request byte, from A |
| `SetMusicRequest` | `music_request`, from A (nothing calls it) |

See [bank00.md](bank00.md) for what the bits mean.

## Mode handlers

`$A000`, `$A01C`, `$A02B` and `$A058` are entries in bank `$0C`'s
`ModeHandlers`. They end by jumping back to `FinishModeStep`.

## Data

The largest block, `$B4CA`–`$BEA5` (2,524 bytes), is read as tables; its
contents aren't decoded yet. `$BFA2`–`$BFFF` is `$FF` fill.

## Unused code

| Address | What it does |
|---------|--------------|
| `SetMusicRequest` (`$A08C`) | `sta music_request` / `rts`; no caller |
| `UnusedB07D` (`$B07D`–`$B0B1`) | looks up two values from tables at `$B125`… by `$6C`/`$6D`; no caller |
| `UnusedPaletteFragment` (`$B331`) | loads palettes 0 and `$80`; no caller. The two bytes before it (`$B32F`) are `NibbleMasks`, read by the map code |

## Rebuilding

`tools/reimport_bank.sh 0D`. Bank `$0C`'s names are used here and the other
way round, so after renaming, run both imports twice with `make` between.
