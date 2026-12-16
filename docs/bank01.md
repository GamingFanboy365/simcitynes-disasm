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
**Tentative:** the states are the menu screens: new city, scenario select,
load city, name entry and so on.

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
