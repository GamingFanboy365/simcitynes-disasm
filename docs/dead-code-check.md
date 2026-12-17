# Dead code checked in play

Code that reading says can never run was also watched while the game ran in
FCEUX 2.6.5, so the claim doesn't rest on the reading alone. A run that
never executes an address does not prove it can't run; a run that does
execute one disproves the claim.

## Method

- An execute hook was set on each address below. Each hook first compares
  four bytes at the address with the ROM, so it only counts when the right
  bank is mapped there.
- Hooks were also set on live routines next to the dead spots (the
  "control" column), to show the surrounding code really ran.
- 18 runs, about 5.9 million frames in all: a new city, the practice game
  and scenarios 0–6, two random seeds each. Scenarios 0 and 1 ran 600,000
  frames per seed, scenarios 4 and 5 between 100,000 and 150,000, the rest
  300,000.
- Input was random: a button or two held for 4–24 frames, then, one time in
  three, 120–1,500 idle frames. The idle time matters: the simulation thread
  only gets time while no button is held, so a run that holds buttons
  without a break never reaches the end of a year.

## Results

No dead address ran in any run.

| Bank | Address | What it is | Control (calls) |
|------|---------|------------|-----------------|
| `$00` | `$A41F` | `UnusedSweepWrite` | — |
| `$01` | `$A4F1` | `UnusedIncTmp0` | — |
| `$03` | `$A75C` | after a `jmp` in `RunBannerSpriteScripts` | `RunBannerSpriteScripts` (80,223) |
| `$03` | `$AF0C` | unused screen code after `QueueDateText` | `QueueDateText` (15,402) |
| `$03` | `$BA01` | after an always-taken branch in `ConvertRemainingGenValues` | `ConvertRemainingGenValues` (2) |
| `$05` | `$8249` | `MoverBit2`, the boat | `UpdateMovers` (4,656,072) |
| `$05` | `$85BC` | `MoverBit4`'s reload of `mover4_frame_timer` | `MoverBit4` (4,976) |
| `$05` | `$8A46` | `UnusedMoverCode` | — |
| `$05` | `$8CFD` | `UnusedRts` | — |
| `$06` | `$8097` | `Unused8097` | — |
| `$09` | `$A635` | `ldx #$C0` in `MapScreenWhileDrawing` | `MapScreenWhileDrawing` (1,880) |
| `$09` | `$A6E1` | second sequence in `NextMapDrawRow` | `NextMapDrawRow` (418) |
| `$0A` | `$9840`, `$9857` | `SfxUnusedStart` / `SfxUnusedStep`, the unreferenced sound effect | — |
| `$0A` | `$B1D9` | `PracticeGoalCheck` | `CheckPracticeMessages` (9,875) |
| `$0B` | `$B35F` | `UnusedBlockDistance` | — |
| `$0B` | `$BB48` | second way into the fire disaster | `HandleDisasters` (9,856) |
| `$0C` | `$8E36` | `UnusedWindowPosition` | — |
| `$0C` | `$9D0B` | `UnusedCancelMapRedraw` | — |
| `$0C` | `$9D80` | `UnusedSecRts` | — |
| `$0D` | `$A08C` | `SetMusicRequest` | — |
| `$0D` | `$B07D` | `UnusedB07D` | — |
| `$0D` | `$B331` | `UnusedPaletteFragment` | — |
| `$0F` | `$E532` | `WaitForFlag13` | — |
| `$0F` | `$FBED` | `AddYToTmp2` | — |

Other routines that ran, as a check that the runs reached the year-end
code: `ShiftHistory10` and `YearlyBudget` 199 times (all 18 runs),
`ShiftHistory100` 19 times (13 runs), `BudgetFits` 427 times (14 runs),
`GetToolTileList` 274 times (17 runs).

## Limits

- **The two bank `$09` spots are only partly covered.** Random play opened
  the map screen in one run, but it wasn't checked that A was ever pressed
  on a layer icon while the map was drawing, which is the only way to reach
  the instruction before `$A635`. A targeted run that steered the cursor
  onto the icons didn't reach that instruction either. For these two, the
  reading in [leads.md](leads.md) is still the main evidence.
- `ConvertRemainingGenValues` ran only twice (the two new-city runs), so
  `$BA01` was watched for two map generations only.
- `TrimBudget` (bank `$09`, `$B340`) was on the hook list by mistake: it is
  a normal routine. It ran 12 times in 4 runs and returned each time; see
  the closed `TrimBudget` lead.
- The run scripts are not in the repository; FCEUX is a local test tool.
