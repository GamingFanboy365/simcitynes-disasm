# Bank $0B: the simulation thread

Bank `$0B` runs at `$A000`. The game's second thread starts here (see
"Two threads" in [bank0F.md](bank0F.md)). This bank holds the main loop that
advances the city: it walks the map, updates the game clock, and calls
helpers in bank `$0A` through far calls. Its source is
[`src/bank0B.s`](../src/bank0B.s).

Everything here is **Verified** by reading the code, unless it says
otherwise. Many routines still have automatic `Lxxxx` names because what
they compute isn't pinned down yet.

## Memory used by this thread

The second thread runs with PRG RAM bank 0 mapped at `$8000` and PRG RAM
bank 4 at `$6000`, so it has 16 KiB of work RAM:

| Address | Contents |
|---------|----------|
| `$6000`–`$768F` | `city_map`: 76 × 76 tiles, one byte each, row by row |
| `$7962`… | `traffic_map`: 38 × 38 values (one per 2 × 2 tiles), read by `ReadTrafficMap` |
| `$8000`, `$80B5`, `$816A`, `$821F`, `$82D4` | five 19 × 19 maps (one per 4 × 4 tiles), 181 bytes each: `land_value_map`, `crime_map`, `pollution_map`, `pop_density_map`, `growth_map` |
| `$8389`, `$83BB` | `police_map`, `fire_map`: 10 × 10 (one per 8 × 8 tiles), chosen by `$06C4` |
| `$83ED`… | `SpreadPower`'s list of tiles to visit |

The 4-bit maps pack two values per byte. `ReadMapNibble` picks the high or
low half.

Which map holds what is **Verified** from the map screen (bank `$09`). Each
layer's cell handler reads `LayerMapPtr[menu_item]`, and `QueueMapTitle`
(bank `$06`) shows `MapTitleText[menu_item + 3]` as the screen's title:

| Layer | Title | Map |
|-------|-------|-----|
| 1 | Power Grid | `power_bitmap` (`$7690`) |
| 2 | Population Density | `$821F` |
| 3 | Population Rate of Growth | `$82D4` |
| 4 | Traffic Density | `$7962` |
| 5 | Pollution Density | `$816A` |
| 6 | Crime Rate | `$80B5` |
| 7 | Land Value | `$8000` |
| 8 | City Service Fire Radius | `$83BB` |
| 9 | City Service Police Radius | `$8389` |

## The map cursor

Most routines work on one tile at a time, at (`map_x`, `map_y`):

- `GetMapTile` and `SetMapTile` read and write `city_map` at the cursor.
  Writes are wrapped in `WramWriteEnable`/`WramWriteDisable`.
- `CursorUp`, `CursorRight`, `CursorDown` and `CursorLeft` move the cursor
  one tile and set carry if the map edge stops them. `StepCursor` and
  `StepCursorOpposite` do the same for a direction number in X.
- `SaveCursor` and `RestoreCursor` keep up to three cursor positions.
- `SnapToBuildingCorner` handles a tile whose high nibble is `$8`. It reads
  the low nibble as a position inside a building and moves the cursor back
  to the building's corner, using `BuildingCornerDX/DY`.

## Main loop

`SimThreadStart` runs a set of first-time passes, then drops into `SimLoop`.
Each time round, `SimLoop`:

1. **Yields to the main thread.** `YieldToMainThread` sets `sim_handshake`
   (`$0101`) and `$0106`, then waits until `$0101` is cleared again. Code in
   banks `$06`, `$09` and `$0C` writes `$0101`, but that isn't traced yet.
2. **Counts the pass.** It increments `sim_pass` and, on every other pass,
   makes a far call to bank `$0A` (`$A034`).
3. **Scans the whole map.** `ClearScanTotals` zeroes the counters,
   `ScanWholeMap` visits all 5,776 tiles, and more passes follow. Every few
   steps it calls `AdvanceTileAnimation` (below), which also yields.
4. **Advances the clock every fourth pass.** `sim_month` counts 0–11. When
   it wraps, `sim_year` goes up, stopping at 9999, and a series of yearly
   far calls into bank `$0A` follows.
5. **Runs extra steps depending on the speed.** Some steps run more or
   less often depending on `game_speed`, using the masks in
   `SpeedSkipMask`, `SpeedPhaseMask` and `SpeedPhaseA/B/C`. While
   `game_speed` is 3 (stopped), the loop only yields.

## Zone power check

`UpdateZone` asks `GetPowerBit` whether the zone's tile is set in
`power_bitmap` (`$7690`), stores the answer in `zone_powered` and counts
powered zones. The residential, commercial and industrial updates force an
unpowered zone's growth score down to `$48`, below the `$7F` it needs to
grow.

`GetPowerBit` masks the map byte with `$A3B6,x`. That is the address of
bank `$0A`'s `BitMaskTable`, but with bank `$0B` mapped at `$A000` it reads
the code bytes `$10 $DE $60 $AD $C9 $06 $F0 $47` (`CodeReadAsBitMasks`)
instead. The correct table, `BitMasksMsbFirst`, is in this bank at `$B9DC`.
Only positions 1, 2, 4, 5 and 7 of a byte get a mask that includes their own
bit, and even those also test other tiles' bits. In an FCEUX run of the San
Francisco scenario, 6.8% of 4,777 checks gave the wrong answer: see
[unused-content.md](../wiki/unused-content.md).

## Animated tiles

`AdvanceTileAnimation` looks for tiles `$E7`–`$EA` anywhere on the map and
moves each one on a step (`$E7`→`$E8`→`$E9`→`$EA`→`$B4`), using
`TileAnimationNext`. It repeats, yielding between sweeps, until none are
left. `ExplodeTileAt` starts them (1 in 4 as a fire, `$E6`) for the air
crash, the monster and the tornado, through `StartBlastAtXY` in bank `$05`.

## Data

- **`TileFlags`** (`$B9E4`, 256 bytes): one flag byte per map tile value.
  Bit 2 is counted by the routine at `$B74B`. The meaning of the bits
  isn't worked out yet.
- **`BitMasksMsbFirst`** (`$B9DC`): `$80`, `$40`, … `$01`.

## Unused code

- **`UnusedBlockDistance` (`$B35F`)** is a single `JMP` to `BlockDistance`
  (`$B8C7`). That routine works out a rough distance between
  (`$06BF`, `$06C0`) and the cursor: the absolute x difference ÷ 8 plus
  the absolute y difference ÷ 8, at most 15. Nothing in the ROM jumps to,
  calls or points at `$B35F`, and `BlockDistance` is reached only from
  there, so both are unused.
- **A stray `RTS` at `$A457`** directly follows another `RTS`, so it can
  never run.
