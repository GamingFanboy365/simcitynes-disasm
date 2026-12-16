# Bank $05: moving sprites and the cursor

Bank `$05` runs at `$8000`. `Nmi` maps it there, with bank `$0D` at `$A000`,
and calls two routines every frame. The source is
[`src/bank05.s`](../src/bank05.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## `UpdateMovers` (`$8000`)

Unless `$0102` is set, this runs one handler for each bit set in `$013E`:

| Bit | Handler |
|-----|---------|
| 0 | `MoverBit0` (`$8203`) |
| 1 | `MoverBit1` (`$80CC`) |
| 2 | `MoverBit2` (`$8249`) |
| 3 | `MoverBit3` (`$8320`) |
| 4 | `MoverBit4` (`$8594`) |
| 5 | `MoverBit5` (`$8783`) |

When bits 0 and 1 are both set and the two objects' positions (`$054C`/`$054D`
and `$054E`/`$054F`) are equal, `QueueAirCrash` shows banner `$22`, "Air
crash" (see [bank00.md](bank00.md)). **Tentative:** bits 0 and 1 are the
plane and the helicopter, and the others are further moving objects such as
the train or disasters.

Each frame it also calls `SetEraChrBanks`.

## Graphics by era

`SetEraChrBanks` (`$8CFE`) picks CHR banks 2 and 3 by `sim_year`:

| Years | CHR bank 2 (bank 3 is one more) |
|-------|------|
| before 1950 | `$38` |
| 1950–1999 | `$3A` |
| 2000–2049 | `$3C` |
| 2050 on | `$3E` |

So some of the graphics change as the city's calendar moves on.
**Tentative:** these are the vehicle sprites.

## `UpdateCursorSprite` (`$8CC8`)

Sets the sprite position `$4E`–`$50` from `$BA`/`$BB`. The tile comes from
the table at `$9EC8`, indexed by `$B7`. **Tentative:** this is the map cursor,
and `$B7` is the selected tool.

## Data

`$8D35`–`$9FFF` is data: pointer tables and object data the handlers read.

## Unused code

| Address | What it is |
|---------|------------|
| `UnusedMoverCode` (`$8A46`–`$8A7D`) | 56 bytes of code that compare positions with a table at `$9D36`; nothing refers to it |
| `UnusedRts` (`$8CFD`) | a lone `rts` between two routines |

## Rebuilding

`tools/reimport_bank.sh 05`.
