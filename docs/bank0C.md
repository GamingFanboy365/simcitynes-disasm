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

## Modes

The handler for each number is **Verified** from the table. The one-line
descriptions come from a first reading of each handler.
`ChooseMode` checks the requests in a fixed order and picks the first one set:
`$10`, `$02`, `$0B`, `$04`, `$00`, `$01`, `$05`, `$0A`, `$12`, `$14`, `$13`,
`$15`, `$16`, `$0F`, `$0D`, `$11`, `$09`, `$03`, `$07`, `$08`, `$04`, `$0C`,
`$06`, `$0E`, then `$17`.

| Mode | Handler | What it does |
|------|---------|--------------|
| `$00` | `$80C5` | Draws the top panel frame, then asks for every readout |
| `$01` | `$A000` (bank `$0D`) | Draws the left panel: tool icons and demand meter |
| `$02` | `$80E0` | Scrolling with B: hides the panels and scrolls half a tile a frame |
| `$03` | `$8256` | B held: enters scroll mode |
| `$04` | `$8433` | Redraws one row of the map area waiting to be redrawn |
| `$05` | `$8439` | Recolours the tool icons |
| `$06` | `$843F` | Answers the simulation thread's handshake: redraws the view, the readouts and the month's palette |
| `$07` | `$825D` | A on a panel icon: opens a top-panel menu or picks a tool |
| `$08` | `$831E` | A (with auto-repeat) on the map: uses the selected tool |
| `$09` | `$A01C` (bank `$0D`) | Redraws the tool label |
| `$0A` | `$8475` | Variant window for tool `$0B` |
| `$0B` | `$8485` | Runs the top-panel menu (bank `$09`) |
| `$0C` | `$853B` | Demand meter |
| `$0D` | `$854B` | Date readout |
| `$0E` | `$855F` | Advances the tile animation and redraws the view |
| `$0F` | `$8585` | Funds readout |
| `$10` | `$8598` | Full-screen bank `$09` screen 1 (graphs) |
| `$11` | `$85CB` | Population readout |
| `$12` | `$85DF` | Variant window for tool `$0C` |
| `$13` | `$8509` | Banner screen (`ShowBannerScreen`, bank `$03`) |
| `$14` | `$A02B` (bank `$0D`) | Choosing which waiting present to place (tool `$0D`) |
| `$15` | `$A058` (bank `$0D`) | Select or Start: moves the cursor between the map and the panels |
| `$16` | `$85EF` | A text row drawn by bank `$07` |
| `$17` | `$8603` | Nothing |

The screen is a 32×7 top panel, a 7×21 left panel and the scrolled map view.
Menu windows can be dragged by their top-left corner; their positions are kept
at `$0744` (`InitWindowPositions` in bank `$0F` sets the defaults).

## Bank switching

Apart from bank `$0F`, this is the only bank that writes the PRG ROM bank registers
itself. `MapBank02` and the routine at `$8BF9` map bank `$02` at `$A000` for
a while to read its tables.

## Other routines

- `DrawDemandMeter` (`$9980`) reads the scaled demand values that bank `$0A`
  stores at `$0502`–`$0504`, and draws the R C I meter in the left panel.

## Unused code

Nothing in the ROM refers to these. They are traced as code so they
disassemble cleanly:

| Address | Size | What it does |
|---------|------|--------------|
| `UnusedWindowPosition` (`$8E36`) | 115 bytes | works out a nametable address from the scroll position (`$3D`, `$3E`) for a window 10 tiles wide and 4 high, like the banner code in bank `$00` |
| `UnusedQueueBoxTiles` (`$8EA9`) | 137 bytes | queues the 10×4 tiles of `UnusedBoxTiles` there, wrapping at the nametable's edges |
| `UnusedQueueBoxExram` (`$8F32`) | 129 bytes | queues ExRAM byte `$41` for the same area |
| `UnusedBoxTiles` (`$8FB3`) | 40 bytes | the box: a frame (tiles `$70`–`$78`) around two rows of eight (`$79`–`$80`, `$DC` blanks) |

The last three were found by `tools/find_untraced.py`: they sat in the source
as bytes because nothing reaches them. The ExRAM byte picks CHR page 1, where
these tiles make no frame; on no page do they make a frame with readable
text. So the box's graphics were moved or dropped before this build.
| `UnusedCancelMapRedraw` (`$9D0B`) | 5 bytes | `lda #0` / `sta $53` / `rts` |
| `UnusedSecRts` (`$9D80`) | 2 bytes | `sec` / `rts` |

## Rebuilding

`tools/reimport_bank.sh 0C` regenerates the source from
`tools/trace/bank0C.args`, `.entries` and `.names`.
