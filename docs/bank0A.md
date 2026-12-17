# Bank $0A: city evaluation, budget and sound effects

Bank `$0A` is used in **two windows**. Its first 6 KiB run at `$A000` and
hold simulation routines that the simulation thread (bank `$0B`) reaches
through far calls. Its last 2 KiB run at `$8000`, during the NMI, and hold
sound-effect code for the sound driver in bank `$00`. The source is
[`src/bank0A.s`](../src/bank0A.s). The linker config splits the bank into two
memory areas, `PRG0A` (`$A000`, `$1800` bytes) and `PRG0A_SOUND` (`$9800`,
`$0800` bytes), which land one after the other in the ROM.

Everything here is **Verified** by reading the code, unless it says
otherwise. Names describe what the code does; what a value *means* in the
game is marked **Tentative** where we are inferring it.

## How the two parts are reached

| Part | Offset in bank | Runs at | Reached from |
|------|----------------|---------|--------------|
| Simulation | `$0000`–`$17FF` | `$A000`–`$B7FF` | far calls from banks `$0B`, `$05`, `$0F` and `$01` |
| Sound effects | `$1800`–`$1FFF` | `$9800`–`$9FFF` | `JMP`s from bank `$00`, while `Nmi` maps bank `$0A` at `$8000` and bank `$00` at `$A000` |

The far calls all map PRG RAM bank 0 at `$8000` (see
[rom-layout.md](rom-layout.md)), so the simulation part can read and write
the work RAM there.

## Simulation part

### Called from the simulation loop

`SimLoop` in bank `$0B` calls these (see [bank0B.md](bank0B.md)):

| Routine | When | What it does |
|---------|------|--------------|
| `UpdateDemand` (`$A034`) | at start, then every other pass | Recomputes three signed demand values at `$05F3`–`$05F5` (clamped to −128…127) and scaled copies at `$0502`–`$0504`. Uses population counts, `tax_rate` plus a difficulty offset (looked up in `TaxDemandEffect`, capped at 20) and the multiply/divide helpers in bank `$0F`. **Tentative:** residential, commercial and industrial demand. |
| `SpreadPower` (`$A1FD`) | at start, and by speed | Clears `power_bitmap`, works out a capacity from the counts at `$0686` × 700 and `$0687` × 2000, then floods outwards from the plant positions listed in PRG RAM (`$83ED`…), marking each reached tile's bit. A far call to `$B958` in bank `$0B` decides whether a tile carries power. **Tentative:** `$0686` and `$0687` are the coal and nuclear plant counts. |
| `ShiftHistory10` (`$A550`) | yearly | Scrolls the six 10-year graph series (`hist10_res` … `hist10_cashflow`, from `$87ED`) and stores this year's values as entry 9. Scales: residential population ÷ 128, commercial and industrial ÷ 16, crime and funds eased a quarter of the way from last year's value, cash flow ÷ 32 + `$80`. See *Graph history* in `include/ram.inc`. |
| `YearlyBudget` (`$A6CC`) | yearly | Adds an income value (`$063A`) to `funds` and subtracts four costs (`$063F`, `$0641`, `$0643`, `$0645`). While `$0632` counts down, it also subtracts 500 a year. Works out funding ratios at `$0658`–`$065A`. |
| `EvaluateCity` (`$A961`) | at start, then yearly | If the population count at `$0672` is zero, clears the results. Otherwise runs the five routines below. |
| `YearLastDigit` (`$A000`) | yearly | Returns `sim_year` mod 10. When it is 0, the loop also calls `ShiftHistory100`. |
| `ShiftHistory100` (`$A65C`) | once a decade | Scrolls the six 100-year series (`hist100_res` …, from `$8829`) and copies entry 9 of each 10-year series into them. |
| `CheckMessages` (`$AEA1`) | every pass | Scenario end, practice-game messages, advisor checks and milestone checks (below). |

### Yearly evaluation

`EvaluateCity` runs:

1. **`AssessCityValue`**: a weighted sum of counts into `$0663`–`$0665`. The
   weights are 5, 10, 1000, 400, 3000, 5000, 10000, 3000 and 6000.
2. **`UpdatePopulationClass`**: the change in `population` since last
   year (`$0660`), and `city_class` (0–5) from the thresholds 0; 2,000;
   10,000; 50,000; 100,000; 500,000.
3. **`SurveyProblems`**: fills seven problem values, then casts random
   votes against them (`CastProblemVotes`) and keeps the four with the most
   votes in `$066A` (problem numbers) and `$066E` (votes).
4. **`UpdateCityScore`**: starts from the problem values, applies penalties
   (×85% for each of several conditions, and smaller ones for low funding),
   scales by the population change, clamps to 0–1000, and averages with
   last year's `city_score`. The change goes to `$0666`.
5. **`PollApproval`**: 100 random numbers from 0–999 against `city_score`.
   The yes and no counts go to `$065B` and `$065C`.

### New game setup

`InitNewGame` (`$A3BE`) is far-called from bank `$0F`. It clears the
statistics, then branches on `start_type` (`$05A1`):

| `start_type` | Setup |
|--------------|-------|
| 0 | Far-calls `LoadCity` (`$B143`) in bank `$03`: loads the saved city. Checked in FCEUX through Load City. |
| 1 | New city. `funds` from `StartFundsLo/Hi` by difficulty (`$05FE`): 20,000, 10,000 or 5,000. Year 1900. The clear loop at the top of `InitNewGame` (`$05ED`–`$06CB`) has already set `$05FE` to 0, so this is always 20,000. Verified in FCEUX: all three choices start with 20,000. |
| 2 | Scenario number `scenario` (`$059D`): year from `ScenarioYearLo/Hi`, funds 20,000, end year = start + `ScenarioLength`, notice mask from `ScenarioNoticeMask`, speed 2. |
| 3 | Funds 20,000, year 1900, `city_class` 0. **Tentative:** the practice game the Guide calls "SimCity (1900)". |

Then, for every type, `tax_rate` starts at 7, three funding values are set,
and the work RAM tables are cleared.

The scenario tables hold seven entries:

| # | Start year | Length | Win test in `CheckScenarioEnd` |
|---|-----------|--------|--------------------------------|
| 0 | 1906 | 5 | `city_class` ≥ 4 |
| 1 | 1965 | 10 | `$0657` = 0 and `$0656` < 80 |
| 2 | 1972 | 10 | `$05FB` = 0 and `$05FA` < 60 |
| 3 | 1961 | 5 | `city_score` ≥ 500 |
| 4 | 2010 | 5 | `city_score` ≥ 500 |
| 5 | 2047 | 10 | `city_score` ≥ 500 |
| 6 | 2100 | 10 | none (see below) |

The start years and lengths match the Guide's San Francisco (1906),
Bern (1965), Detroit (1972), Tokyo (1961), Boston (2010), Rio de Janeiro
(2047) and Las Vegas scenarios. The Guide gives Las Vegas as 2096; this
ROM's table says 2100.

### Messages

`CheckMessages` runs four groups of checks. A check that fires drops the
return addresses on the stack, so the rest of that group is skipped:

- **`CheckScenarioEnd`**: only for `start_type` 2, in the end year. Sets
  `$059E` to 1 (won) or 2 (lost) and `$059C` to `$0B`.
- **`CheckPracticeMessages`**: only for `start_type` 3, in January: message
  `$1B` in 1900 and `$1C` in 1901. After the 1901 test comes code that
  would, in January 1905, queue `$1D` if `population` is 30,000 or more
  and `$1E` if not. Nothing reaches it: the 1901 test ends in a branch
  that is always taken. That code is labelled `PracticeGoalCheck`.
- **`CheckAdvisors`**: 16 checks (`AdvisorCheckTable`), starting at a random
  one. Examples: tax rate 12% or more; population over 60 with no count at
  `$0683` or `$0684`; `$05ED` over 500 with no `$0685`; `$05F1` over 100
  with no `$0688`; `$05EF` over 150 with no `$0689`. The last three also set
  `$06AE`–`$06B0`, which `UpdateCityScore` uses as penalties. A check that
  fires (`AdvisorRequest`) stores its number in `$053B` and sets `$0539`;
  `RunTicker` (bank `$03`, called by `Nmi`) then scrolls message number
  = check number. Checks 6–10 give "RESIDENTS DEMAND A STADIUM", "INDUSTRY
  REQUIRES A SEA PORT", "COMMERCE REQUIRES AN AIRPORT" and "CITIZENS DEMAND
  A FIRE / POLICE DEPARTMENT"; the full list is in [bank03.md](bank03.md).
- **Milestones**: 27 one-time checks through `MilestoneCheckLo/Hi`. Each one
  is skipped if its bit in `$060C`–`$060F` is set, and sets it when it
  fires. The message number goes to `$D8`, and `$0515` is set. They test population thresholds (`MilestonePop`: 2,000; 10,000;
  50,000; 100,000; 500,000; 150,000; 120,000; 250,000; 200,000; 70,000),
  years (from 1910, from 2000, exactly 1950), counts and the dates in `$0610`–
  `$0615`. A scenario starts with some bits already set, from
  `ScenarioNoticeMask`.

`LogEvent` (`$B072`) keeps a log of up to seven events at `$061A`, three
bytes each (event number, year). When it's full the oldest entry drops out.
It's far-called from banks `$0B` and `$05` and from `MilestoneReached`.

### Data

| Address | Contents |
|---------|----------|
| `$B3C2`, `$B681` | Two packed nametables for `UnpackToVram`, both written to `$2000`. Far-called from bank `$01`. |
| `$B7B4`–`$B7FF` | 76 bytes no code reads. See [../wiki/unused-content.md](../wiki/unused-content.md). |

## Sound-effect part

Bank `$00` jumps to eight entry points here (`Sfx08Start` … `Sfx40Step`) and
calls `SfxDispatch` (`$98E3`). They write the APU registers directly and
call back into bank `$00` (`PlayNoteSq2`, `PlayNoteTri`). `SfxDispatch` looks at the
request bits in `sfx2_request` (`$F2`) and the current effect in `sfx2_current` (`$F5`), and starts or
continues one effect.

Some effects play **DMC samples**. They set `DMC_START` to `$00` or `$40`,
which is sample address `$C000` or `$D000`. Bank `$0E` is always mapped
there, so the samples are in bank `$0E`.

`SilenceForSfx`, `SilenceForSample` and `SfxDone` stop and restart
channels around an effect.

The tables that bank `$00`'s driver reads are here too:

| Address | Name | Contents |
|---------|------|----------|
| `$9C00` | `EnvelopesShort` | seven 24-step volume envelopes for short notes |
| `$9CA8` | `EnvelopesLong` | seven 64-step volume envelopes for longer notes |
| `$9F00` | `NotePeriods` | 60 timer values, high byte then low byte |
| `$9F78` | `NoteLengths` | frames per note, by length code plus the song's tempo offset |

`$9BD3`–`$9BFF`, `$9E68`–`$9EFF` and `$9FFC`–`$9FFF` are `$FF` fill.

`SfxUnusedStart` and `SfxUnusedStep` are the start and continue routines of an effect
that nothing reaches; see "Sound effects" in [bank00.md](bank00.md).

## Rebuilding the listing

[`tools/reimport_sound_banks.sh`](../tools/reimport_sound_banks.sh) regenerates
this bank and bank `$00` from the base ROM, using the entry and names files
in `tools/trace/`. It overwrites both source files.
