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

Each mover's start code is in bank `$0B`, together with a banner and an
event-log entry, which tells us what most of them are:

| Bit | Mover | How we know |
|-----|-------|-------------|
| 0 | Helicopter | Its frames are a helicopter seen from above, rotor turning (8 directions × 4 frames). Starts next to the last tile `$64` the map scan found (probably the airport) |
| 1 | Plane | Its frames are a plane in 8 directions, large and small; a propeller plane before 1950 and a jet after (era banks). Starts like the helicopter; the two can collide |
| 2 | Boat, never runs | Its frames are boats: a sailing ship before 1950, a steamship after. No code anywhere sets bit 2 (**Verified**). Its handler would also loop forever, because nothing in its loop changes the result it waits for. |
| 3 | Train | Follows rail tiles (`$9C`–`$A6` and the crossings); its frames are train cars |
| 4 | Monster | Started with banner `$09`, "Monster attack"; sets off a blast on each tile it reaches |
| 5 | Tornado | Started with banner `$23`, "Tornade" |

The identities come from the frames each mover draws, which
`tools/assets/extract.py movers` renders (see [assets.md](assets.md#moving-objects)).

When bits 0 and 1 are both set and the two objects' positions (`$054C`/`$054D`
and `$054E`/`$054F`) are equal, `QueueAirCrash` shows banner `$22`, "Air
crash" (see [bank00.md](bank00.md)).

Each frame it also calls `SetEraChrBanks`.

## Graphics by era

`SetEraChrBanks` (`$8CFE`) picks CHR banks 2 and 3 by `sim_year`:

| Years | CHR bank 2 (bank 3 is one more) |
|-------|------|
| before 1950 | `$38` |
| 1950–1999 | `$3A` |
| 2000–2049 | `$3C` |
| 2050 on | `$3E` |

So some of the graphics change as the city's calendar moves on. These are
the plane's, the boat's and the train's frames (the helicopter uses only CHR
bank 0).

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
