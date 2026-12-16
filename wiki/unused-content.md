# Unused, hidden and unfinished content

This is a running list of content in the SimCity NES prototype that the game
never uses, hides behind codes, or leaves unfinished. Each entry carries a
confidence label (see [../docs/process.md](../docs/process.md)):

- **Verified**: confirmed by us in the ROM or code, with an address.
- **Observed**: seen in an emulator.
- **Reported**: from a cited outside source, not checked by us yet.

An entry moves up from **Reported** once we've traced it in the code. Sources
are listed in [../docs/sources.md](../docs/sources.md). Short names used here:
*VGHF* is the Video Game History Foundation write-up, *Guide* is Deitering's
guide v1.7, *BFS notes* is CaH4e3's `doc/notes.txt`, and *TCRF* is The
Cutting Room Floor.

## Unused graphics

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Botanical Garden | A complete present (reward building) graphic. No code is left to say how it would have been earned, and neither the NES nor the Super NES game uses it. | Reported | VGHF; Guide §XVI |
| Early present names | VGHF says the Botanical Garden's name sits in an otherwise unused stretch of tile data, among the names of other presents. That would point to an earlier version of the present system. | Reported | VGHF |
| Sports grounds | Tiles for two baseball fields and a racetrack. VGHF thinks the racetrack is for horses, and the Guide calls it a speedway. The only stadium the game uses is the football stadium. VGHF found no palette or animation data for these tiles. The Guide describes them as animated, but that conflicts with VGHF, so it needs checking. | Reported | VGHF; Guide §XVI |
| Mayor's House upgrades | Three larger versions of the Mayor's House, probably meant to replace it as the city grows, as in the Super NES game. The upgrade system isn't implemented. | Reported | VGHF; Guide §XVI |
| Airport variants | Two unused airport designs. What they were for is unknown. | Reported | VGHF; Guide §XVI |
| UFO | UFO tiles, two frames with a tractor beam according to the BFS notes. VGHF found no palette, no animation data and no code that uses them. | Reported | VGHF; BFS notes; Guide §XVI |
| Boats | Most of the boat tiles are in the ROM, but boats never appear in normal play (see *Boats* below). | Reported | VGHF |
| Dr. Wright animations | Four advisor animations the NES game never plays. All four are used in the Super NES version. VGHF notes that two of them would flicker badly on real hardware because of the per-scanline sprite limit. | Reported | VGHF; TCRF |
| Unused banner sprite scripts | Banner sprites are run by 19 scripts in bank `$04` (pointers at `$84A4`/`$84B7`, frame times at `$84CA`/`$84DD`, moves at `$8516`/`$8529`, start positions at `$847E`/`$8491`). The per-banner script lists (`$8429`/`$844D`, counts at `$8401`) only name scripts 0–5 and 12–18, so scripts 6–11 never run. Drawn from their frames: **6** Dr. Wright talking, scratching his head and shrugging; **7** a door with pieces flying off it, starting at x 160; **8** Dr. Wright seen from behind, starting at x 156; **9** Dr. Wright with a bandaged head; **10** Dr. Wright walking and running about, and **11** a black cloud, both starting at x 212, so 11 hangs over his head while 10 plays (frames `$56`/`$57` show him standing under the cloud). Pairing 7 with 8 and 10 with 11 by start position gives four scenes, which likely are the four unused animations VGHF and TCRF report; the two-sprite scenes would be the ones that flicker. Metasprites `$31`–`$34`, `$37`–`$59` are used only by these scripts. Pictures: `tools/assets/extract.py metasprites` (CHR bank 3 for the door, cloud and bandaged frames is inferred; see [../docs/assets.md](../docs/assets.md)). | Verified (code and data); match with the reports likely | bank `$04` tables |
| Metasprites no code draws | `$2C`, `$2D` (Dr. Wright standing), `$35` (pointing), `$36` (bowing), `$7B`/`$7C` (running; both point at the same data, `$08:$9C02`) are in no banner script, and no other code loads those numbers. `$0E` is a highlight frame drawn to match the YES (`$0C`) and NO (`$0D`) marks of the yes/no prompt, but only `$0C` and `$0D` are ever drawn. | Verified (code) | `MetaspritePtrLo` `$EEC7` |

TCRF also lists unused sounds but gives no details. The one unreferenced
sound effect below is the only specific example we have so far.

## Unused or invisible behaviour

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Boats | Part of the code for boat movement exists, but nothing ever starts it, so boats never sail. CaH4e3's modified BFS build partly restores boats. | Reported | VGHF |
| Practice win/lose | The check that would end the practice game is in the ROM but can't be reached, so Practice runs forever. In January 1905 it would queue message `$1D` if the population is 30,000 or more, and `$1E` if not. It sits right after an always-taken branch in `CheckPracticeMessages` (`$B1D9`, bank `$0A`). *Conflict:* the Guide gives the goal as 50,000, and says the Super NES version lowered it to 30,000; this ROM's dead code already says 30,000. | Verified (code); Guide's 50,000 not found | VGHF; Guide §XIII; [bank0A.md](../docs/bank0A.md) |
| Park tree animation | Trees on park tiles go through an animation cycle, but all of its frames are the same tile, so nothing visibly changes. | Reported | BFS notes |
| Unreferenced sound effect | One sound effect is never triggered by the game. Its start and continue routines are `Sfx9840` and `Sfx9857` in bank `$0A`. The jump pair for them (`$A4A9` in bank `$00`) comes after the last request bit the dispatcher tests, so nothing reaches it. The Guide's Game Genie codes patch bit 3's jumps (`$A49E`, `$A4A1`) to point there, and writing `$08` to `$00F1` (`sfx_request` bit 3) then plays it. | Verified | Guide §XVI; [bank00.md](../docs/bank00.md) |
| Stray sweep write (`$A41F`, bank `$00`) | Five bytes of code (`ldy #$7F` / `sty SQ1_SWEEP`) between two sound routines, after an `rts`. Nothing jumps there. | Verified (no references) | [bank00.md](../docs/bank00.md) |
| Spare name buffers | Of five text-name buffers, two are never used. A third, the bank's name, is never filled in and always prints blank. | Reported | Guide §XVI |
| `WaitForFlag13` (`$E532`) | A small routine that waits for `$13` to become nonzero, then clears it. No `JSR` or `JMP` anywhere in the ROM targets it. | Verified (no direct callers; a pointer to it hasn't been ruled out) | [bank0F.md](../docs/bank0F.md) |
| Block distance (`$B35F`, `$B8C7`, bank `$0B`) | A routine in the simulation bank that works out a rough distance (in 8-tile steps, at most 15) between a stored point and the map cursor. The way in, `$B35F`, isn't jumped to, called or pointed at anywhere in the ROM. | Verified (no references at all) | [bank0B.md](../docs/bank0B.md) |
| `AddYToTmp2` (`$FBED`) | Adds Y to the pointer in `$02`/`$03`. It's the unused twin of `AddYToTmp0` just before it. | Verified (no direct callers; a pointer to it hasn't been ruled out) | [bank0F.md](../docs/bank0F.md) |
| Window position routine (`$8E36`, bank `$0C`) | 421 bytes of code that work out a nametable address for a window 10 tiles wide, from the scroll position. Nothing in the ROM refers to it. | Verified (no references) | [bank0C.md](../docs/bank0C.md) |
| Small fragments in banks `$0C` and `$0D` | `$9D0B` (`lda #0` / `sta $53` / `rts`) and `$9D80` (`sec` / `rts`) in bank `$0C`; in bank `$0D`, a stub that sets the music request (`$A08C`), a table lookup routine (`$B07D`–`$B0B1`) and a palette-loading fragment (`$B331`). None of them is referred to. (The two bytes before that fragment, `$B32F`, looked like part of it but are a nibble-mask table the map reader uses.) | Verified (no references) | [bank0C.md](../docs/bank0C.md), [bank0D.md](../docs/bank0D.md) |
| Small fragments in banks `$01` and `$06` | `UnusedIncTmp0` (`$A4F1`, bank `$01`): `inc tmp0` / `bne` / `inc tmp0+1` / `rts`. `Unused8097` (`$8097`–`$80AF`, bank `$06`): 25 bytes of code between two routines. No jump, call or pointer (either byte order, or minus one) reaches either. | Verified (no references) | [bank01.md](../docs/bank01.md), [bank06.md](../docs/bank06.md) |
| Empty metasprite slots | 8 of the 169 metasprite pointers (`$0F` and `$89`–`$8F`) are `$0000`. | Verified (contents only; whether anything asks for them isn't checked) | [bank08.md](../docs/bank08.md) |
| Mover 2 (bank `$05`) | A sixth moving object that never appears: no code anywhere sets its bit (bit 2 of `movers_active`). Its handler would also loop forever if it did run. It follows tiles `$FE`, and its sprite changes from 1950 on. Its frames (bank `$05`, `MoverFrameTablePtrs` entry 2) are boats: a sailing ship in eight directions for before 1950 and a steamship for 1950 on (`tools/assets/extract.py movers`). It is the boat that VGHF and the BFS notes say never sails: while a seaport (tile `$62`) is on the map, the simulation's map scan (bank `$0B`) finds the first `$FE` tile and stores it as mover 2's position (`mover_pos+4`/`+5`), but never sets the active bit. Of the nine packed maps, only Detroit's has `$FE` tiles: 104 of them, a channel of water for the boat to follow. | Verified (never started; seaport sets its position; boat frames) | [bank05.md](../docs/bank05.md) |
| Unused screen code (`$AF0B`, bank `$03`) | 71 bytes of code that queue a run of ExRAM bytes, with the same row wrap as its neighbours. No jump, call or pointer reaches it. | Verified (no references) | [bank03.md](../docs/bank03.md) |
| Mover code (`$8A46`, bank `$05`) | 56 bytes of code in the moving-sprite bank that compare a position with a table at `$9D36`. Nothing refers to it. A lone `rts` at `$8CFD` is also unreferenced. | Verified (no references) | [bank05.md](../docs/bank05.md) |

## Unfinished features

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Bonus scenarios | Two extra scenarios unlock after the six regular ones: "Las Vegas UFO" and a second one the Guide calls "Freeland" and the BFS notes call "Freedom". Both open with blank briefing windows and have no win or lose condition. VGHF calls the Las Vegas one a placeholder in which no UFO ever shows up. We've checked part of this: the scenario tables in bank `$0A` have a seventh entry (start year 2100, 10 years), and `CheckScenarioEnd` (`$B125`) has no test for it, so it can never be won or lost. The tables have no eighth entry. | Partly verified | VGHF; Guide §XVI; BFS notes; [bank0A.md](../docs/bank0A.md) |
| Freedom's map is empty | The ROM has nine packed maps: the six scenarios, Las Vegas, "Freedom" and the practice island (named SIMCITY in the table). Freedom's is 69 bytes long and decodes to 5,776 cells of bare land (tile `$90`): an empty plain with no water, trees or buildings. Checked by decoding all nine maps with `tools/assets/extract.py maps`; each one's packed data ends exactly where the next begins. | Verified (code) | [bank01.md](../docs/bank01.md) |
| Bonus scenario setup | The second bonus scenario has map data but no scenario settings (money, flags and so on), so its starting state isn't set properly. | Reported | BFS notes |
| UFO disaster | No UFO disaster exists in code, even though a scenario is named after it. *Conflict:* the Guide's scenario walkthrough describes UFO attacks, but that text probably carries over from its Super NES source. VGHF and the BFS notes both say no code calls the UFO graphics. | Reported | VGHF; BFS notes; Guide §X, §XVI |
| Presents and land value | Presents don't seem to raise nearby land value as they do on the Super NES, and land value overall doesn't behave properly. | Reported | VGHF |
| Money rollover | If the end-of-year bill is bigger than the money in the bank, the total wraps around to a huge positive amount. VGHF suggests this may have been left in on purpose for the demo. | Reported | VGHF |
| Difficulty select | The difficulty choice seems to have no effect, and every game starts with $20,000. The BFS notes say some code does still read the difficulty setting. *Our findings:* the difficulty screen stores the choice in `$05FE` (`MoveDifficultyCursor`, `$A966` in bank `$01`), and `InitNewGame` (bank `$0A`) would give a new city 20,000, 10,000 or 5,000 by that value; the demand and budget code read it too. But `InitNewGame` first clears `$05ED`–`$06CB` (loop at `$A3D1`), which sets `$05FE` back to 0 before it is read. So every new city plays as the easiest setting. In FCEUX, choosing each of the three settings started the city with 20,000, and the only write to `$05FE` after the choice was that clear loop. Scenarios and the practice game always get 20,000 anyway. | Verified (code and emulator) | Guide §XIII; BFS notes; [bank0A.md](../docs/bank0A.md) |
| Traffic scenario | The Bern traffic scenario can't really be lost, because traffic settles below its failure level. | Reported | BFS notes |

## Hidden codes

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Debug mode | While a banner is on screen, first hold A+B+Up+Down+Left+Right across the two controllers together (`CheckBannerPadCombo`, bank `$03`), then, on a later frame, hold a button on both controllers with controller 1's buttons worth more than controller 2's. When the banner closes, `ApplyBannerPadCombo` toggles bit 4 of `option_flags`. With it set, building costs nothing (`SpendFunds`, bank `$07`) and the placement check is skipped (`$83A7`). The message ticker then shows "I AM GOD   I WISH YOU HAPPY", or "I AM GOD   DEBUG OFF" when it's turned off (text at `$BC84` and `$BCA0`, bank `$03`). | Verified | Guide §XII; BFS notes; TCRF |
| Soft reset | Holding A+B+Select+Start on controller 1 resets the game. The NMI handler checks for it every frame (`$E3B2`), and the boot code waits for those buttons to be released (`$E053`). | Verified | Guide §XII; BFS notes; [bank0F.md](../docs/bank0F.md) |
| Clear save data | Holding A+B+Up+Left on controller 2 at the title screen erases the save. `TitleScreen` (bank `$07`) checks for it every frame and calls `EraseSaveAndReset` (bank `$03`, `$BBD0`). That routine doesn't clear anything itself: it spoils the stored checksum and resets, and the boot check (`CheckSaveRam`) then finds the mismatch and clears save RAM. | Verified | Guide §XII; BFS notes; BFS project README; [bank07.md](../docs/bank07.md), [bank03.md](../docs/bank03.md) |
| Movable windows | The small menu windows can be dragged around by grabbing their top-left corner with A. | Reported | BFS notes |

## Unused RAM

Reset clears all 2 KiB of CPU RAM (`$0000`–`$07FF`) on every boot. Beyond
that, these bytes are never used for anything. Each was checked by listing
every instruction in the source that names the byte, and every indexed access
whose range could reach it.

| Byte | Description | Status | Source |
|------|-------------|--------|--------|
| `$0570` | Never touched at all. It sits between the moving-object tables (`mover_turn_step` at `$056C`–`$056F`, indexed 0–3) and `mover3_hidden` at `$0571`. Perhaps a fifth entry of an earlier, longer table. | Verified (code) | [include/ram.inc](../include/ram.inc) |
| `$0009`, `$0020`–`$0022` | Written once by Reset and never read. `$0020`–`$0022` hold copies of the MMC5 split-screen and ExRAM mode settings; later ExRAM mode changes don't update `$0022`. | Verified (code) | [bank0F.md](../docs/bank0F.md) |
| `$0037` (`display_busy`) | Written at five places with the state of the update queues, never read. | Verified (code) | [bank0C.md](../docs/bank0C.md) |
| `$06B2`–`$06B3`, `$06C7`, `$06C8`, `$06CB` | Values the simulation keeps but never reads back: the population before each demand update, the largest entries of the 10- and 100-year graphs, and a count of negative budget totals. | Verified (code) | [bank0A.md](../docs/bank0A.md) |
| `$003B` (`spare_request`), `$0137` | Read but never written, so always 0. `$003B` is ORed into the main thread's request flags; `$0137` is the top byte of the yearly cash flow. | Verified (code) | [bank0C.md](../docs/bank0C.md), [bank0A.md](../docs/bank0A.md) |

## Related findings (not unused)

| Item | Description | Status |
|------|-------------|--------|
| Values before the vectors | `$FFE0`–`$FFF9` holds six 16-bit values (`$0849`, `$0600`, `$218D`, `$88D0`, `$A40B`, `$AEDD`), each after two zero bytes. They aren't simple checksums. Their purpose is unknown. | Verified (contents only) |
| Leftover bytes in bank `$0A` | `$B7B4`–`$B7FF` (76 bytes, after the second packed nametable) aren't read by any code we've traced. They look like leftover data rather than `$FF` filler. | Verified (contents only) |
| Leftover bytes in bank `$09` | `$BEF3`–`$BFFF` is `$FF` and `$00` runs with stray bits, like bank `$07`'s leftover. No code reads it. | Verified (contents only) |
| Leftover bytes in bank `$07` | `$9803`–`$9FFF` (2,045 bytes) is mostly `$FF` with stray bits set. No code reads it. | Verified (contents only) |
| Leftover bytes in banks `$08` and `$0E` | Bank `$08`'s last 170 bytes (`$9F56`–`$9FFF`) aren't reached by any metasprite pointer. In bank `$0E`, `$DE81`–`$DFFF` comes after the last DMC sample, and `$DDF1`–`$DDFF` sits between two samples and isn't `$FF` filler. | Verified (contents only) |
| Power check reads the wrong bytes | `GetPowerBit` (bank `$0B`) picks a tile's bit in the power map with `and $A3B6,x`. `$A3B6` is where bank `$0A` keeps its bit-mask table (`$80`, `$40` … `$01`), but `GetPowerBit` runs with bank `$0B` mapped there, so it reads eight code bytes (`$10 $DE $60 $AD $C9 $06 $F0 $47`) instead. Whether a zone counts as powered therefore depends on other bits of the power map than its own: the bits of nearby tiles in the same map byte. A zone judged unpowered can't grow and tends to shrink (its growth score is forced to `$48`), and it isn't added to the powered-zone count. *In play:* we ran the San Francisco scenario in FCEUX for 18,000 frames and checked each of the 4,777 calls against the zone's real bit. 324 answers (6.8%) were wrong. Almost all were powered zones read as unpowered, and all of those sat at positions 0 and 6 of a map byte, where the code byte read in place of the mask doesn't include the zone's own bit. 19 unpowered zones were read as powered. | Verified (code and emulator) |
| Bonus-screen marks would write into RAM | On the scenario screen, `MarkWonScenarios` (bank `$01`) draws a mark over each won scenario. Once the bonus scenarios are unlocked it handles slots 6 and 7, but its slot address tables (`ScenarioSlotAddrLo/Hi`) have only 6 entries, so slots 6 and 7 read the next table's bytes and get the addresses `$E020` and `$E120`. The tile writes wrap to the top of the screen, and the colour writes, meant for ExRAM, add `$3C` to the high byte and become `$1C20` and `$1D20`. Those are mirrors of work RAM `$0420` and `$0520`, so the copy would overwrite six 6-byte runs of RAM in each, including front-end state at `$0583` and `$05A1`–`$05A5`. It can't happen in play: the bits for scenarios 6 and 7 are set only by winning them, and neither bonus scenario can be won (see *Bonus scenarios* above). | Verified (code) |
| Map nibble write saves the wrong multiplier | The second thread keeps copies of the two MMC5 multiplier inputs (`mul_b_shadow`, `mul_a_shadow`) so the NMI can put them back when it resumes the thread. `WriteMap19` (bank `$0B`) stores the row to `mul_b_shadow`, then stores the constant `$13` to `mul_b_shadow` again, where every sibling routine (`ReadMap19` and the others) stores it to `mul_a_shadow`. The product it reads is still right unless an NMI switches threads between that store and the read; then the multiplier is restored as `$13` × a stale value, and the nibble is written to the wrong byte of the map. Not seen in play. | Verified (code) |
| Map generator's blobs ignore their random offset | `GenBlobs` (bank `$03`, the new-map generator; **Tentative:** lakes or forests) picks 1–5 centres and stamps a brush 1–7 times near each, choosing a random offset of −3…+3 into `gen_plot_x`/`gen_plot_y` each time. Both brush routines then recompute `gen_plot_x`/`gen_plot_y` from the centre (`gen_walk_x`/`gen_walk_y`), so the offset is thrown away and every stamp of a centre lands on the same cells. Each blob ends up as one brush shape, or the small and wide brushes on top of each other, rather than a cluster. | Verified (code) |
| Air crash position | `QueueAirCrash` (bank `$05`) loads the crash's Y into Y but stores X (`stx event_y`), so the event's Y gets the X value and the view centres on the wrong place. | Verified (code) |
| Store to ROM | `RunYesNoPrompt` (bank `$03`) starts with `lda #$80 / sta LoadPalette`, a store to a ROM address that does nothing. A `jsr LoadPalette` was probably meant. | Verified (code) |
| Write to `$4083` | The sound driver's init writes `$80`, then `$00`, to `$4083`, which isn't an NES APU register. | Verified (contents only) |
| Banner titles | Bank `$00` holds 36 large three-row titles, including "How To Loan", "Sister City" and the four "Practice" titles. Titles `$1D` and `$1E` belong to the practice-game check that can't be reached. We haven't yet checked which of the others are shown. See [bank00.md](../docs/bank00.md). | Verified (contents only) |
| Odd filler byte | `$FFC0`–`$FFDF` is `$FF` filler except for one `$FE` at `$FFC4`. | Verified (contents only) |
| `"ISHI"` RAM signature | An ASCII string at `$E15D` (bank `$0F`) that the reset code compares with RAM at `$0740`. If they differ, it calls `$EA00`. The Guide and BFS notes say this is a soft- vs hard-reset check. See [../docs/rom-layout.md](../docs/rom-layout.md). | Verified |
