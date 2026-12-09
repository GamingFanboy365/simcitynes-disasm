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

TCRF also lists unused sounds but gives no details. The one unreferenced
sound effect below is the only specific example we have so far.

## Unused or invisible behaviour

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Boats | Part of the code for boat movement exists, but nothing ever starts it, so boats never sail. CaH4e3's modified BFS build partly restores boats. | Reported | VGHF |
| Practice win/lose | The code that shows Practice mode's win and lose messages exists but is never called, so Practice runs forever. The Guide says the disabled check would have looked for 50,000 people after 5 years. | Reported | VGHF; Guide §XIII |
| Park tree animation | Trees on park tiles go through an animation cycle, but all of its frames are the same tile, so nothing visibly changes. | Reported | BFS notes |
| Unreferenced sound effect | One sound effect is never triggered by the game. The Guide gives a Game Genie code plus a RAM write (`$08` to `$00F1`) to hear it. | Reported | Guide §XVI |
| Spare name buffers | Of five text-name buffers, two are never used. A third, the bank's name, is never filled in and always prints blank. | Reported | Guide §XVI |
| `WaitForFlag13` (`$E532`) | A small routine that waits for `$13` to become nonzero, then clears it. No `JSR` or `JMP` anywhere in the ROM targets it. | Verified (no direct callers; a pointer to it hasn't been ruled out) | [bank0F.md](../docs/bank0F.md) |
| Block distance (`$B35F`, `$B8C7`, bank `$0B`) | A routine in the simulation bank that works out a rough distance (in 8-tile steps, at most 15) between a stored point and the map cursor. The way in, `$B35F`, isn't jumped to, called or pointed at anywhere in the ROM. | Verified (no references at all) | [bank0B.md](../docs/bank0B.md) |
| `AddYToTmp2` (`$FBED`) | Adds Y to the pointer in `$02`/`$03`. It's the unused twin of `AddYToTmp0` just before it. | Verified (no direct callers; a pointer to it hasn't been ruled out) | [bank0F.md](../docs/bank0F.md) |

## Unfinished features

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Bonus scenarios | Two extra scenarios unlock after the six regular ones: "Las Vegas UFO" and a second one the Guide calls "Freeland" and the BFS notes call "Freedom". Both open with blank briefing windows and have no win or lose condition. VGHF calls the Las Vegas one a placeholder in which no UFO ever shows up. | Reported | VGHF; Guide §XVI; BFS notes |
| Bonus scenario setup | The second bonus scenario has map data but no scenario settings (money, flags and so on), so its starting state isn't set properly. | Reported | BFS notes |
| UFO disaster | No UFO disaster exists in code, even though a scenario is named after it. *Conflict:* the Guide's scenario walkthrough describes UFO attacks, but that text probably carries over from its Super NES source. VGHF and the BFS notes both say no code calls the UFO graphics. | Reported | VGHF; BFS notes; Guide §X, §XVI |
| Presents and land value | Presents don't seem to raise nearby land value as they do on the Super NES, and land value overall doesn't behave properly. | Reported | VGHF |
| Money rollover | If the end-of-year bill is bigger than the money in the bank, the total wraps around to a huge positive amount. VGHF suggests this may have been left in on purpose for the demo. | Reported | VGHF |
| Difficulty select | The difficulty choice seems to have no effect, and every game starts with $20,000. The BFS notes say some code does still read the difficulty setting. | Reported | Guide §XIII; BFS notes |
| Traffic scenario | The Bern traffic scenario can't really be lost, because traffic settles below its failure level. | Reported | BFS notes |

## Hidden codes

| Item | Description | Status | Source |
|------|-------------|--------|--------|
| Debug mode | A two-controller button sequence entered while a message window is open turns on a debug mode. It shows "I AM GOD" alerts, makes building free, and turns off placement collision checks. Entering it again turns it off. | Reported | Guide §XII; BFS notes; TCRF |
| Soft reset | Holding A+B+Select+Start on controller 1 resets the game. The NMI handler checks for it every frame (`$E3B2`), and the boot code waits for those buttons to be released (`$E053`). | Verified | Guide §XII; BFS notes; [bank0F.md](../docs/bank0F.md) |
| Clear save data | Holding A+B+Up+Left on controller 2 at the title screen erases SRAM. | Reported | Guide §XII; BFS notes |
| Movable windows | The small menu windows can be dragged around by grabbing their top-left corner with A. | Reported | BFS notes |

## Related findings (not unused)

| Item | Description | Status |
|------|-------------|--------|
| Values before the vectors | `$FFE0`–`$FFF9` holds six 16-bit values (`$0849`, `$0600`, `$218D`, `$88D0`, `$A40B`, `$AEDD`), each after two zero bytes. They aren't simple checksums. Their purpose is unknown. | Verified (contents only) |
| Odd filler byte | `$FFC0`–`$FFDF` is `$FF` filler except for one `$FE` at `$FFC4`. | Verified (contents only) |
| `"ISHI"` RAM signature | An ASCII string at `$E15D` (bank `$0F`) that the reset code compares with RAM at `$0740`. If they differ, it calls `$EA00`. The Guide and BFS notes say this is a soft- vs hard-reset check. See [../docs/rom-layout.md](../docs/rom-layout.md). | Verified |
