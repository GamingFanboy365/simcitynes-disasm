# Leads

Things noticed while reading the code that haven't been checked by a second
reading, or in the emulator, yet. Everything here is **Tentative**. When one is
confirmed it moves to the bank page or to
[../wiki/unused-content.md](../wiki/unused-content.md).

## Possible bugs

- **Bank `$01`, `MarkWonScenarios`:** on the bonus screen it marks slots 6 and
  7, but its address tables have 6 entries, so it would read the next
  table's bytes.
- **Bank `$09`, `$AAA7`:** branches to itself when a tile is `$FF` or more,
  which would hang.
- **Bank `$09`, `$B389`:** may loop forever when `TrimBudget` can't cover an
  overspend.
- **Bank `$05`, `MoverBit4`:** starts with a 256-step busy wait inside the NMI.

## Dead code inside routines

- Bank `$03`: `$A75C`–`$A75F` (after a `jmp`) and `$BA01`–`$BA06` (after an
  always-taken branch).
- Bank `$09`: `$A6E1`–`$A6ED` and `ldx #$C0` at `$A635` (after always-taken
  branches).
- Bank `$0B`: a second way into the fire disaster at `$BB48` that nothing uses.
- Bank `$0D`: in `GetToolTileList` (`$AA5C`), the first of two `cpx`
  instructions in a row has no effect.

## Data nobody seems to read

- Bank `$05`: 8 bytes at `$877B`.
- Bank `$09`: `$A7B7`–`$A7CC` and `$B6E8`–`$B732` (looks like PPU strings).
  Only bank `$09`'s own code was searched.

## Reads past the end of a table

- Bank `$02`: the icon-panel copy reads 240 bytes into each 225-byte grid, so
  it picks up one row of the following data.
- Bank `$0D`: road crossings `$E0`/`$E1` pick pieces 15 and 16, past the end
  of the 15-piece road table.

## Meanings still to confirm

- The simulation's nibble maps (bank `$0B`): `$8000` land value, `$816A`
  pollution, `$80B5` crime, `$821F` density, `$82D4` growth, `$7962` traffic,
  `$8389`/`$83BB` police and fire coverage. The code names them by address
  until this is checked.
- Bank `$07`: one read shows as `city_map+2029` (`$67ED`), but that code runs
  with PRG RAM bank 0 mapped at `$6000`, so it's really reading the graph
  history, not the city map.
