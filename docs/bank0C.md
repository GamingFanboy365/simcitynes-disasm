# Bank $0C: main-thread mode dispatch

Bank `$0C` runs at `$8000`. `Reset` maps it there with bank `$0D` at `$A000`,
and the main thread keeps that pair for most of its work; the two banks call
each other directly. The source is [`src/bank0C.s`](../src/bank0C.s).

Everything here is **Verified** by reading the code, unless it says
otherwise. Most routines still have automatic `Lxxxx` names.

## Entry points

| Address | Reached from | Notes |
|---------|--------------|-------|
| `MainModeStep` (`$8000`) | far call from `RunModeStep` (bank `$0F`) | Runs once a frame. Waits for the NMI, then calls the handler for the current mode (`$38`) through `ModeHandlers`. |
| `$943F`, `$94AC` | far calls from banks `$03` and `$09`; calls from `$0D` | Each sets a sound request (`$40` or `$20`), maps bank `$02` at `$A000` with `MapBank02`, loops once a frame until `$85` or `$86` reaches 0, then restores the bank. They read tables in bank `$02`. |
| `$8050`, `$871F`, `$8761`, `$8BF9`, `$9980`, `$9B20`, `$9CD4`, `QueuesBusy`, `$9E6E` | bank `$0D` | |

## Mode dispatch

`MainModeStep` calls `JumpTableInline` with the mode number. That routine
reads the table of words that follows the `JSR` (it never returns there) and
jumps to the entry. `ModeHandlers` has 24 entries. 20 are in this bank and
four (`$A000`, `$A01C`, `$A02B`, `$A058`) are in bank `$0D`. Handlers finish
by jumping to `FinishModeStep` (`$8050`).

Many handlers first call `QueuesBusy`, which sets carry while the PPU or RAM
update queue still holds data, and do nothing that frame if it does.

## Bank switching

Apart from bank `$0F`, this is the only bank that writes the PRG ROM bank registers
itself. `MapBank02` and the routine at `$8BF9` map bank `$02` at `$A000` for
a while to read its tables.

## Other routines

- `DrawDemandMeter` (`$9980`) reads the scaled demand values that bank `$0A`
  stores at `$0502`–`$0504`. **Tentative:** it draws the demand indicator.

## Unused code

Nothing in the ROM refers to these. They are traced as code so they
disassemble cleanly:

| Address | Size | What it does |
|---------|------|--------------|
| `UnusedWindowPosition` (`$8E36`) | 421 bytes | works out a nametable address from the scroll position (`$3D`, `$3E`) for a window 10 tiles wide, like the banner code in bank `$00` |
| `UnusedClear53` (`$9D0B`) | 5 bytes | `lda #0` / `sta $53` / `rts` |
| `UnusedSecRts` (`$9D80`) | 2 bytes | `sec` / `rts` |

## Rebuilding

`tools/reimport_bank.sh 0C` regenerates the source from
`tools/trace/bank0C.args`, `.entries` and `.names`.
