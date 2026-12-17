# Leads

Things noticed while reading the code that haven't been checked by a second
reading, or in the emulator, yet. Everything here is **Tentative**. When one is
confirmed it moves to the bank page or to
[../wiki/unused-content.md](../wiki/unused-content.md).

## Possible bugs

- **Bank `$0A`, `ShiftHistory10`, residential value:** it loads `res_pop`
  into `sim_tmp`, then overwrites `sim_tmp` with `res_pop+1` before the
  `asl sim_tmp` / `rol a`. So the stored value is the high byte rotated left
  by one, not `res_pop` ÷ 128: bit 7 of the low byte is lost (off by at most
  1), and from 32,768 upwards the top bit comes back in at the bottom
  instead of the value overflowing. Seen only in the code; whether
  `res_pop` gets that large in play isn't checked.

- **Bank `$09`, `$AAA7`:** branches to itself when a tile is `$FF` or more,
  which would hang. None of the nine packed maps contains tile `$FF`
  (checked with `tools/assets/extract.py maps`), so a scenario's starting
  map can't trigger it.
- **Bank `$05`, `MoverBit4`:** starts with a 256-step busy wait inside the NMI.
  Its `dec $014A` / `beq` / `cmp #$07` / `bcc` test compares `frame_mod8`
  (always 4 there), so it always branches and the reload of `$014A` with 2
  never runs.

## Dead code inside routines

None of these ran in about 5.9 million frames of random play in FCEUX (see
[dead-code-check.md](dead-code-check.md)). The two bank `$09` spots were
only partly covered there.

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

- None open.

## Checked and closed

Leads that have been checked, with what was found. Each is kept here so the
reasoning stays visible.

- **What several map tiles are:** settled by drawing them with the game's own
  tiles (`tools/assets/extract.py`) and, for the counters, by the order of
  the statistics screen.
  - **Drawings:** `$50` is a "P" building (police station), `$51` an "F"
    building (fire station), `$62` has an anchor sign (seaport), `$63` an
    oval field (stadium), `$64` a runway with planes (airport) and `$19` a
    red cross (hospital). `$B2`/`$B3` are park, `$BD` open water,
    `$BE`–`$CD` coast and `$CE`–`$DF` forest. `$E2`/`$E3` are rail drawn as
    a dashed line over water, where the train isn't drawn.
  - **Statistics screen:** `DrawStatLine` (bank `$09`) draws items 7–`$0E`
    in consecutive fields, from `$0681`, `$067F`, the stadium, fire, police,
    airport and seaport counts, then the power plants. The guide lists that
    column as School, Hospitals, Stadium, Fire Station, Police Station, Air
    Port, Sea Port, Power Plants. The six counts the drawings already identify
    line up, so `$0681` counts schools (tile `$1A`) and `$067F` hospitals.
  - **Area counts:** items `$13`–`$1A` show the four words at `$0698`
    (park, forest, open land, water), the order the guide gives. Milestone
    check 25 wants 200 park tiles, as the guide's Large Park present does.
  - **Renames:** `hospital_count`, `school_count`, `hospital_need`,
    `school_need`, `UpdateHospital`, `UpdateSchool`, `PlaceHospitalOrSchool`,
    `park_count`, `forest_count`, `water_count`, `airport_pos`.
  - **Train Station:** `$7D` is a 3×3 building the train disappears
    into. Milestone check 26 wants 150 rail tiles, as the guide's Train
    Station does, and gives banner `$1A`; that banner stores slot type 14,
    which is placed as tile `$6F`+14 = `$7D`. Check 25 (200 parks) likewise
    gives tile `$7C`, the Large Park.

- **Bank `$07`, `city_map+2029`:** it is the graph history. `GraphBarHeight`
  runs with PRG RAM bank 0 mapped at `$6000`, so `$67ED` is the same byte
  the simulation sees as `$87ED`. It is now written `graph_history_6000`.

- **Bank `$09`, `TrimBudget` hang (`$B389`):** can't be reached. It hangs
  only if the overspend is larger than all the rows it may cut, which needs
  income plus funds below zero. Funds can go below zero (see *Loan repayment
  can wrap funds* in the wiki), but then the 3-byte value looks huge to
  `BudgetFits`, which reads it unsigned, so `TrimBudget` is never called.
  When one row is raised, the budget fitted before, so the overspend is at
  most that row's own increase, which the first step covers. In random play
  in FCEUX, `TrimBudget` ran 12 times in 4 runs and returned each time
  ([dead-code-check.md](dead-code-check.md)).
- **`$15` during earthquakes:** no clash seen. In FCEUX, San Francisco with
  earthquakes forced through `disaster_request` (`$33`) and the monster
  running: the scanline-38 IRQ wrote `$15` 512 times, and the code it
  interrupted (read from the stack) was always bank `$07`, `$0B`, `$0C` or
  `$0F` main- or simulation-thread code, never the NMI's mover code: in
  those runs the NMI had always finished its mover work by scanline 38.
- **Bank `$02`, icon-panel copy reads 240 bytes of each 225-byte grid:**
  harmless. Window type `$0C` (the presents panel, 15 × 15) is drawn from
  `$7D30` and `$7F10`, inside window slot 1's save area. The 15 extra bytes
  of each copy land at `$7E11`–`$7E1F` and `$7FF1`–`$7FFF`, still inside
  that area, which the panel already uses in full.
- **The simulation's nibble maps:** confirmed from the map screen's titles
  and named in `include/ram.inc`; see [bank0B.md](bank0B.md#memory-used-by-this-thread).
- **Bank `$03`, `RunYesNoPrompt` store to `$E8AF`:** a store to ROM; listed
  in the wiki under *Store to ROM*.
- **The last Tentative notes in the source:** each was settled by the code,
  by FCEUX screenshots, or both, and the comments now say what was found:
  - **Screens:** the `$` sign, the tool's name ("BullDozeArea"), the city
    name, the budget screen's "waiting..." hourglass and its red up/down
    arrows, "Education Fund" as budget row 4, "Assessed Value" on the
    evaluation screen, the red view box on the Maps screen, the "MAP" box
    shown while scrolling, and the open menu's icon (ExRAM `$83`/`$82`
    switch its graphics page, not its palette).
  - **Code:** the map generator's passes (island, river with a boat
    channel, lakes, forests, from the tiles each value becomes); the line
    tools (1 road, 2 power line, 3 rail, from the crossings each makes);
    the plane's landing and take-off frames; the funding levels; the loan
    flags; `PostLayerRequest` (from `Nmi`'s thread pick); the row
    `QueueTileRowDF` blanks (the ticker's own row); the mask sprites;
    and the explosion's callers (air crash, monster, tornado).
  - **Advisor messages:** every check queues the message with its own
    number, and the texts match (stadium, sea port, airport, fire and
    police department, low fire and police funding).
- **Untraced code at bank `$03` `$ACD6`:** the message ticker. Only bank
  `$0F` called it, through a raw address, so the tracer never started there
  and it sat in the source as bytes. It is now traced as `RunTicker`, with
  its length table and texts named. The progress tracker counted those
  bytes as "in source" all along, so it could not have caught this.
- **Search for untraced code:** `tools/find_untraced.py` decodes every run of
  data bytes as 6502 code and lists blocks that look like real routines
  (rules in the script's header). Two were code:
  - bank `$0C` `$8EA9` and `$8F32`: two routines that draw an unused 10×4
    box, with its 40 tiles at `$8FB3`. Now traced as `UnusedQueueBoxTiles`,
    `UnusedQueueBoxExram` and `UnusedBoxTiles`.
  - bank `$03` `$AF0C`: the unused screen code already in the wiki, still
    written as bytes. Now traced as `UnusedQueueExramRow`.

  The other hits were tables whose bytes happen to decode: a music note
  stream in bank `$00` (`PatternData`, `$A986`), `Bank04Data` (`$95E1`),
  a metasprite in bank `$08` (`$8785`), and, before the scan learned bank
  `$0A`'s second segment, the sound engine counted twice. No `jsr`, `jmp`
  or far call in traced code targets a label in data. Neither bank `$0C`
  routine was in the dead-code emulator check; nothing refers to them.
