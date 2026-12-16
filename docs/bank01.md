# Bank $01: the front end

Bank `$01` runs at `$A000`. The source is [`src/bank01.s`](../src/bank01.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## `FrontEndLoop` (`$A000`)

`RunModeStep` (bank `$0F`) far-calls this while `$0583` is 1, after the title
screen and before a game starts. It starts song 4, picks a starting state for
`$059C` from `start_type` (or keeps the one already set when `$059E` is
nonzero), then calls `RunFrontEndState` once a frame until `$0583` stops being
1.

`RunFrontEndState` (`$A03C`) jumps through two 17-entry tables,
`FrontEndStateLo`/`FrontEndStateHi` (`$A04C`, `$A05D`), indexed by `$059C`.
The handler for each number is **Verified** from the table. The one-line
descriptions come from a first reading of each handler.

| State | Handler | What it does |
|-------|---------|--------------|
| `$00` | `StateNewCity` | Runs bank `$09`'s map-number screen (screen 7); back to the title, or on to `$01` |
| `$01` | `StateNameEntryInit` | Draws the name-entry keyboard |
| `$02` | `StateNameEntry` | Types two names (`name_strings`, `$05B4` then `$05BF`); END goes to `$0D`, B on the first name back to `$00` |
| `$03` | `StateLoadCity` | Goes straight to `$04` |
| `$04` | `StateStartGame` | Adds 1 to `$0583`, stops the music and fades out, leaving the front end |
| `$05` | `StateScenarioSelectInit` | Draws scenario select (the bonus layout once `$05EC` is set), with marks on won scenarios |
| `$06` | `StateScenarioSelect` | A picks a scenario (`$07`); B goes back to the title |
| `$07` | `StateScenarioInfoInit` | Draws the scenario's screen and starts its text |
| `$08` | `StateScenarioInfo` | Types the text; A loads the map and starts the game, B goes back to `$05` |
| `$09` | `StatePracticeInit` | Draws practice text page 1 or 2 (`$06D5`) |
| `$0A` | `StatePractice` | Types the text; A turns to page 2, then loads map 8 and starts; B goes back to the title |
| `$0B` | `StateResultInit` | A scenario ended (`$059E`: 1 won, 2 lost; bank `$0A` sets this state); saves the won bit |
| `$0C` | `StateResult` | Types the won or lost text; A or B goes to `$05`, or to `$0F` the first time all six are won |
| `$0D` | `StateDifficultyInit` | Draws the difficulty screen |
| `$0E` | `StateDifficulty` | Up/Down chooses `$05FE`; A fills empty names with "SIMCITY" and starts; B goes back to `$01` |
| `$0F` | `StateBonusInit` | The "all scenarios cleared" text; sets and saves `$05EC` |
| `$10` | `StateBonus` | Types the text; A or B goes to `$05` |

The scenario maps are stored packed in CHR ROM and read back through
`PPUDATA` when a scenario or the practice game starts.

`$0E` stores the player's choice in `$05FE`, but it never takes effect:
`InitNewGame` in bank `$0A` clears `$05ED`–`$06CB`, `$05FE` included, before
it reads the value. See [bank0A.md](bank0A.md).

## Other entry point

`$A60B` is far-called from bank `$09` (`$A1AD`). It toggles `$06D1` on a timer
and stops once any controller 1 button is pressed. **Tentative:** a blinking
prompt.

## Data

`KeyboardText` (`$A7C3`) holds the characters of the on-screen keyboard: the
digits, then the letter rows in QWERTY order.

## Unused code

| Address | What it is |
|---------|------------|
| `UnusedIncTmp0` (`$A4F1`) | `inc tmp0` / `bne` / `inc tmp0+1` / `rts`, 7 bytes. Nothing jumps to it or points to it. |

## Rebuilding

`tools/reimport_bank.sh 01`.
