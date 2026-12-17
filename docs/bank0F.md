# Bank $0F: the fixed bank

Bank `$0F` is always mapped at `$E000`–`$FFFF`. It holds the boot code, both
interrupt handlers, bank switching, the shared low-level routines, and a
block of sprite and palette data. Its source is
[`src/bank0F.s`](../src/bank0F.s). Labels below refer to that file.

Everything on this page is **Verified** by reading the code, unless it says
otherwise. Confidence labels are defined in [process.md](process.md).

## Memory map of the bank

| Range | Contents |
|-------|----------|
| `$E000`–`$EEC6` | code (plus a few small tables) |
| `$EEC7`–`$F018` | metasprite pointer tables (`MetaspritePtrLo/Hi`, 169 entries) |
| `$F019`–`$FB7A` | metasprite data used by those pointers |
| `$FB7B`–`$FBF7` | code |
| `$FBF8`–`$FD37` | 20 background palettes (16 bytes each) |
| `$FD38`–`$FDF7` | 12 sprite palettes (16 bytes each) |
| `$FDF8`–`$FFA1` | code (random numbers, multiply, divide) |
| `$FFA2`–`$FFF9` | filler and unexplained words (see below) |
| `$FFFA`–`$FFFF` | NMI, RESET and IRQ vectors |

## Boot (`Reset`)

1. Turns off the PPU, waits for one vblank, and sets the stack.
2. Maps PRG RAM bank 4 at `$6000`.
3. Compares `boot_tag` (`$0740`) with `"ISHI"`. If they differ (a cold
   boot), it calls `ClearWram`, which fills `$6000`–`$768F` with `$90`.
4. Clears all of `$0000`–`$07FF` and writes `"ISHI"` back to `boot_tag`.
5. Waits until A+B+Select+Start are no longer all held on controller 1.
6. Sets PRG mode 3 and maps banks `$0C`/`$0D`/`$0E`/`$0F` into the four
   windows. It then sets up CHR banking, ExRAM, nametable mapping, the
   random number seed (`rng_state` = 1, 2, 3) and the second thread
   (`InitThreads`).
7. Makes a few far calls to set things up, enables NMI and drops into
   `MainThreadLoop`.

## Two threads

The game runs two threads of code and switches between them in the NMI
handler. It does this by swapping the stack pointer, so each thread keeps
its own part of the hardware stack.

- **Main thread.** `MainThreadLoop` calls `RunModeStep` and then
  `WaitForNmi`, forever. `RunModeStep` picks what to run from `$0583`.
- **Second thread.** `InitThreads` builds a fake interrupt frame at
  `$01AD`–`$01AF` that returns to `$A000` with bank `$0B` mapped there.
  It sets that thread's saved stack pointer (`thread_sp+1`) to `$A9`.
- **Saved state.** For each thread, `thread_sp`, `thread_bank_8000`,
  `thread_bank_A000` and `thread_wram_write` hold its stack pointer, its
  two switchable banks and its PRG-RAM write setting. `current_thread`
  says which one is running.
- **Choosing a thread.** Each frame the NMI handler saves the running
  thread, picks one, restores it, and returns into it with `RTI`:
  - If `layer_wait_request` (`$0105`) has bit 7 set, the second thread runs
    until the `sim_busy` bit it names clears; then the bit is dropped and
    the main thread runs. `PostLayerRequest` (bank `$09`) sets it, so a map
    screen waits for that map's data.
  - Otherwise the main thread runs when `main_thread_busy` (`$0106`) is
    nonzero or any button is held on controller 1.
  - Otherwise it runs once the map open on screen (`menu_item`, `$0113`)
    has its bit set in `sim_updated` (`$0108`), and sets `layer_updated`
    so the screen redraws it.
  - Otherwise the second thread runs.

  So the main thread (input and screen) takes priority, and the second
  thread gets the rest of the time. The second thread starts at `SimLoop`
  in bank `$0B` and runs the city simulation (see [bank0B.md](bank0B.md)).

## NMI handler (`Nmi`)

- **Nested NMIs.** If `nmi_busy` is already set, the handler only
  refreshes PPU registers and scroll, then skips to the sound step.
- **During a bank switch.** If `bankswitch_lock` is set (a far call is
  halfway through switching banks), the handler skips everything except
  sprite DMA and register refresh.
- **Normal frame:**
  - sprite DMA from `oam_buffer`
  - palette upload when `$050A` asks for it
  - a color-cycling palette entry (`ColorCycleTable`) when `$40` = 0
  - one step of each update queue (see below)
  - scroll, and the scanline IRQ setup
  - reading the controllers
  - per-frame work in bank `$05`: `UpdateCursorSprite` and `UpdateMovers`
  - the thread switch
  - sound, through `$A003` in bank `$00`
  - the message ticker, `RunTicker` in bank `$03` (see
    [bank03.md](bank03.md))
  - frame and time counters
- **Soft reset.** If A+B+Select+Start are all held on controller 1
  (`pad1_held & $F0 = $F0`), the handler jumps to `Reset` (`$E3B2`).
- **End of frame.** Finally it sets `frame_done` to `$FF`. `WaitForNmi`
  clears that flag and waits for it to come back.

## IRQ handler (`Irq`)

This handles MMC5 scanline IRQs. `SetupScanlineIrq` arms the first IRQ at
scanline `$1E` (30) or `$DE` (222), depending on `$40`. A small state
machine in `$14` then steps through scanlines 30, 38 and 222, changing the
scroll and, at the last one, turning off part of the display. **Tentative:**
this splits off the status bar and menu areas.

## Bank switching

- **`FarCall` / `FarCallXY`.** These map banks for a call and restore them
  afterwards. Four bytes follow the `JSR`: the `$8000` bank, the `$A000`
  bank, and the target address. The source uses the `farcall` and
  `farcall_xy` macros for this. Details are in
  [rom-layout.md](rom-layout.md#far-calls--verified).
- **Bank copies.** `bank_8000` and `bank_A000` always mirror the bank
  registers, so code can save and restore them.
- **PRG RAM protection.** `WramWriteEnable` and `WramWriteDisable`
  unlock and lock writes to PRG RAM (`$5102`/`$5103`).
  `ApplyWramWriteState` restores the setting a thread had.

## Update queues

Two ring buffers let code queue changes that the NMI handler then applies,
at most two entries per frame each:

- **`ppu_queue` (`$0300`).** Entry format: VRAM address (low, high), a
  count byte (bit 7 set = step by 32, i.e. write down a column), then the
  data bytes. `FlushPpuQueue` applies it.
- **`ram_queue` (`$0400`).** The same format, but the address is a CPU
  address and the bytes are stored with `STA`. `FlushRamQueue` applies it.

`ResetUpdateQueues` empties both.

## Graphics helpers

- **Palettes.** `LoadPalette` copies one 16-byte palette from
  `BgPalettes` or `SpritePalettes` into `palette_buffer`. `UploadPalettes`
  sends it to the PPU. `FadeIn` and `FadeOut` step all colors in 4 steps,
  5 frames apart.
- **Metasprites.** `DrawMetaspriteFlip` (data in bank `$02`) and
  `DrawMetaspriteClip` (data in bank `$08`) add a sprite made of several
  hardware sprites to `oam_buffer`. Each piece is 4 bytes (Y, tile,
  attributes, X), and a list ends with `$80`.
- **Packed VRAM data.** `UnpackToVram` decodes a compressed stream into
  VRAM. Each command byte's top three bits pick the mode:
  - `$00`: copy literal bytes
  - `$20`: repeat one byte
  - `$40`: alternate two bytes
  - `$60`: count upwards
  - `$80`, `$A0`, `$C0`: copy data already in VRAM, plain, bit-reversed
    or backwards

  Commands starting with `$E0` use a longer length. A stream ends with
  `$FF`.
- **PPU strings.** `WritePpuStrings` writes a list of strings, each with
  a VRAM address, a flags/length byte (vertical, repeat) and the data. The
  list ends with a zero byte.
- **Other helpers.** `FillNametable`, `RenderingOff`/`RenderingOn`,
  `HideAllSprites`/`HideUnusedSprites`, `CopyNametableToWram`,
  `CopyExramToWram`.

## Controllers

`ReadControllers` reads each controller until two reads in a row agree.
It keeps controller 1's held buttons in `pad1_held`, newly pressed buttons
in `pad1_pressed`, and an auto-repeating version in `pad1_repeat`.
Auto-repeat starts after 8 frames, then repeats every 4 frames, or every
8 frames while A is held. Controller 2 goes to `pad2_held`. Bit layout:
A, B, Select, Start, Up, Down, Left, Right = bits 7 to 0.

## Math

All of these use the MMC5 hardware multiplier (`$5205`/`$5206`):

- **Multiply.** `Multiply8x8`, `Multiply16x8`, `Multiply32x8` and
  `Multiply16x16` take their operands on the stack (pushed by the caller)
  and replace them with the product.
- **`Divide16`.** Divides `$E6`/`$E7` by `$EA`/`$EB`. The quotient ends up
  in `$E6`/`$E7` and the remainder in `$E8`/`$E9`. Carry is set on divide
  by zero.
- **`NextRandom`.** Mixes the three `rng_state` bytes by addition.
- **`RandomBelow`.** Returns a number from 0 to A−1. It multiplies a
  random byte by A and keeps the high byte.

## Odds and ends

- **Uncalled routines.** `WaitForFlag13` (`$E532`) and `AddYToTmp2`
  (`$FBED`) are never the target of a `JSR` or `JMP` anywhere in the ROM.
  They could still be reached through a pointer we haven't found.
- **Filler with one odd byte.** `$FFC0`–`$FFDF` is `$FF` filler, except for
  a single `$FE` at `$FFC4`.
- **Unexplained values.** `$FFE0`–`$FFF9` holds six 16-bit values, each
  after a pair of zero bytes: `$0849`, `$0600`, `$218D`, `$88D0`, `$A40B`
  and `$AEDD` if read little-endian. They aren't plain 16-bit sums of any
  bank or of PRG/CHR as a whole. **Unknown.**
