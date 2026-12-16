# Leads

Things noticed while reading the code that haven't been checked by a second
reading, or in the emulator, yet. Everything here is **Tentative**. When one is
confirmed it moves to the bank page or to
[../wiki/unused-content.md](../wiki/unused-content.md).

## Possible bugs

- **Bank `$09`, `$AAA7`:** branches to itself when a tile is `$FF` or more,
  which would hang. None of the nine packed maps contains tile `$FF`
  (checked with `tools/assets/extract.py maps`), so a scenario's starting
  map can't trigger it.
- **Bank `$09`, `$B389`:** may loop forever when `TrimBudget` can't cover an
  overspend.
- **Bank `$05`, `MoverBit4`:** starts with a 256-step busy wait inside the NMI.
  Its `dec $014A` / `beq` / `cmp #$07` / `bcc` test compares `frame_mod8`
  (always 4 there), so it always branches and the reload of `$014A` with 2
  never runs.
- **Banks `$0F` and `$05`, `$15` during earthquakes:** `IrqEndTicker` calls
  `UpdateScroll`, which uses `$15` as scratch while `quake_timer` is set. The
  NMI runs with interrupts enabled, so an IRQ that lands while mover code
  holds a pointer in `nmi_ptr` (`$15`) would overwrite it. The timing hasn't
  been checked.

- **Bank `$03`, `RunYesNoPrompt` (`$B02A`):** `lda #$80` / `sta $E8AF`
  writes into the code of `LoadPalette` in bank `$0F`, which is ROM, so the
  write does nothing. `$80` is the argument `LoadPalette` takes for sprite
  palette set 0, so this was probably meant as `jsr LoadPalette`. The prompt
  then uploads whatever sprite palette is already in the buffer.

## Dead code inside routines

- Bank `$03`: `$A75C`–`$A75F` (after a `jmp`) and `$BA01`–`$BA06` (after an
  always-taken branch).
- Bank `$09`, `NextMapDrawRow`: after `sta main_thread_busy` / `bne @done`,
  a second `lda #0` / `sta layer_updated` / `sta menu_flags` /
  `sta main_thread_busy` sequence can't be reached. The same routine's
  `lda layer_wait_request` / `and #$FF` / `sta` changes nothing (perhaps
  `#$7F` was meant; the NMI clears bit 7 itself).
- Bank `$09`: `ldx #$C0` at `$A635` in `MapScreenWhileDrawing` follows a
  `bcs` that always branches, so `map_layer_pending` never gets bit 6 and
  `MapScreenFrame`'s `bvc` test always goes to `@switch_layer`.
- Bank `$09`: `$A6E1`–`$A6ED` (after always-taken
  branches).
- Bank `$0B`: a second way into the fire disaster at `$BB48` that nothing uses.
- Bank `$0D`: in `GetToolTileList` (`$AA5C`), the first of two `cpx`
  instructions in a row has no effect.

## Data nobody seems to read

- RAM written but never read: `reset_cleared_09` (`$0009`), `$06CB` (counted
  up by `DrawBudgetTotals`), and `$0037` in bank `$0C`.
- RAM read but never written: the high byte of `cash_flow` (`$0137`), read by
  `ShiftHistory10`, and `$067D`, which is only cleared. `$003B` is read but
  never written.

- Bank `$05`: 8 bytes at `$877B`.
- Bank `$09`: `$A7B7`–`$A7CC` and `$B6E8`–`$B732` (looks like PPU strings).
  Only bank `$09`'s own code was searched.

## Reads past the end of a table

- Bank `$02`: the icon-panel copy reads 240 bytes into each 225-byte grid, so
  it picks up one row of the following data.
- Bank `$0D`: road crossings `$E0`/`$E1` pick pieces 15 and 16, past the end
  of the 15-piece road table. **Checked in FCEUX, no visible effect:** in the
  San Francisco scenario all four road bridges (two `$E0` at (56, 52)–(57, 52),
  two `$E1` at (16, 63)–(16, 64)) are drawn as ordinary grey road over the
  water, so the entries read past the end give usable road tiles. Whether
  that layout was planned isn't known.
- Bank `$05`, `DrawMoverMetasprite`: accepts `mover_index` 0–7 (it hangs
  on 8 or more), but `MoverFrameTablePtrs` has six entries. Entries 6 and 7
  would be read from the start of the helicopter's frame list. Only movers
  0–5 exist, so this can't happen in play.

## Meanings still to confirm

- The simulation's nibble maps (bank `$0B`): `$8000` land value, `$816A`
  pollution, `$80B5` crime, `$821F` density, `$82D4` growth, `$7962` traffic,
  `$8389`/`$83BB` police and fire coverage. The code names them by address
  until this is checked.
- Bank `$07`: one read shows as `city_map+2029` (`$67ED`), but that code runs
  with PRG RAM bank 0 mapped at `$6000`, so it's really reading the graph
  history, not the city map.
