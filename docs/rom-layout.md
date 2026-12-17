# ROM layout

The confidence labels used here are defined in [process.md](process.md).

## iNES header — Verified

| Byte | Value | Meaning |
|------|-------|---------|
| 0–3 | `4E 45 53 1A` | `"NES"` + EOF |
| 4 | `$08` | 8 × 16 KiB = 128 KiB PRG ROM |
| 5 | `$10` | 16 × 8 KiB = 128 KiB CHR ROM |
| 6 | `$53` | mapper low nibble 5; bit 1 battery-backed PRG RAM; bit 0 vertical mirroring |
| 7 | `$00` | mapper high nibble 0, so the mapper is **5 (MMC5)** |
| 8–15 | `$00` | unused |

The mirroring bit doesn't matter in practice, because MMC5 maps nametables
itself through `$5105`.

## MMC5 setup at reset — Verified

The game runs MMC5 in **PRG mode 3**: four separately switchable 8 KiB ROM
windows, plus 8 KiB of PRG RAM at `$6000`. Register meanings come from the
[NESdev Wiki](https://www.nesdev.org/wiki/MMC5).

| Address | Code | Effect |
|---------|------|--------|
| `$E017` | `LDX #$04` / `STX $5113` | PRG RAM bank 4 at `$6000` |
| `$E061` | `LDA #$03` / `STA $5100` | PRG mode 3 (four 8 KiB windows) |
| `$E066` | `LDA #$04` / `STA $5113` | PRG RAM bank 4 at `$6000` again |
| `$E06B` | `LDY #$FC` / `STY $30` / `STY $5114` | bank `$0C` at `$8000` |
| `$E072` | `INY` / `STY $31` / `STY $5115` | bank `$0D` at `$A000` |
| `$E078` | `INY` / `STY $5116` | bank `$0E` at `$C000` |
| `$E07C` | `INY` / `STY $5117` | bank `$0F` at `$E000` |

In each value, bit 7 set means ROM, and the low bits are the bank number.
With 16 banks only the low 4 bits matter, so `$FC` means bank `$0C`.
`$30` and `$31` keep copies of the `$8000` and `$A000` bank numbers. This
looks like a shadow copy for the bank-switching code, but that is not
confirmed yet.

`$5114`–`$5117` select the banks for `$8000`, `$A000`, `$C000` and `$E000`.
`$5117` (`$E000`–`$FFFF`) always holds bank `$0F` when it is mapped, and
that bank contains the vectors.

## Vectors — Verified

Read from the last six bytes of PRG bank `$0F`:

| Vector | Address |
|--------|---------|
| NMI | `$E162` |
| RESET | `$E000` |
| IRQ | `$E4A4` |

## RAM signature — Verified

Bank `$0F` holds the ASCII string `"ISHI"` followed by `$FF` at `$E15D`. On
reset (from `$E023`), the code compares `$0740`–`$0743` against that string:

- If the string doesn't match, it calls `$EA00`. If it matches, that call
  is skipped.
- After that, it clears all of `$0000`–`$07FF` either way, then writes the
  signature back to `$0740`.

So the check only decides whether `$EA00` runs. What `$EA00` does is not
documented yet.

## PRG banks and their CPU windows

The ROM has 16 banks of 8 KiB each. Each bank is linked at the window it
appears to run from (see `cfg/simcity.cfg`).

We used three kinds of evidence:

1. **Far calls (strongest).** Code switches banks through the far-call
   routines in bank `$0F` (see below). Each call names the banks to map and
   the address to call, so it tells us exactly which window the target
   bank runs in. We scanned the whole ROM for calls to `$E797` and `$E801`
   and found 115 (94 and 21). Two of them call `$EC3E` in bank `$0F` with bank `$0A` mapped at `$A000`.
2. **Boot mapping.** The reset code maps banks `$0C`–`$0F` into
   `$8000`–`$E000`.
3. **Call-target heuristic (weakest).** For each bank, we counted where its
   absolute `JSR`/`JMP` operands point (`$20`/`$4C` followed by a target at
   `$8000` or above). Code mostly calls code in its own bank, so the most
   common window is a hint. This scan doesn't know code from data.

| Bank | PRG offset | Window | Status | Far calls into it | `JSR`/`JMP` targets: `$8000` / `$A000` / `$C000` / `$E000` |
|------|-----------|--------|--------|------|------|
| `$00` | `$00000` | `$A000` | Verified (far calls) | 2 at `$A000` | 53 / 37 / 0 / 3 |
| `$01` | `$02000` | `$A000` | Verified (far calls) | 2 at `$A000` | 14 / 74 / 0 / 91 |
| `$02` | `$04000` | `$A000` | Verified (far calls) | 4 at `$A000` | 2 / 6 / 25 / 10 |
| `$03` | `$06000` | `$A000` | Verified (far calls) | 18 at `$A000` | 6 / 173 / 7 / 88 |
| `$04` | `$08000` | `$8000` | Verified (the far call at bank `$0C` `$8519` maps it there) | none | 30 / 4 / 1 / 3 |
| `$05` | `$0A000` | `$8000` | Verified (NMI handler maps it there) | none | 108 / 6 / 1 / 15 |
| `$06` | `$0C000` | `$8000` | Verified (far calls) | 20 at `$8000` | 25 / 5 / 27 / 20 |
| `$07` | `$0E000` | `$8000` | Verified (far calls) | 27 at `$8000` | 106 / 6 / 4 / 40 |
| `$08` | `$10000` | `$8000` | Verified (`DrawMetaspriteClip` maps it there; data only) | none | 1 / 0 / 0 / 32 |
| `$09` | `$12000` | `$A000` | Verified (far calls) | 6 at `$A000` | 2 / 185 / 5 / 75 |
| `$0A` | `$14000` | `$A000`, and `$8000` for its last 2 KiB | Verified (far calls; NMI handler) | 21 at `$A000` | 45 / 98 / 2 / 70 |
| `$0B` | `$16000` | `$A000` | Verified (far calls) | 4 at `$A000` | 0 / 363 / 19 / 102 |
| `$0C` | `$18000` | `$8000` | Verified (boot, far calls) | 9 at `$8000` | 248 / 64 / 2 / 59 |
| `$0D` | `$1A000` | `$A000` | Verified (boot, NMI handler) | none | 24 / 77 / 2 / 35 |
| `$0E` | `$1C000` | `$C000` | Verified (mapped at boot and never changed; the sound code plays DMC samples from `$C000`, `$D000` and `$DE00`, which must be here) | none | 1 / 1 / 1 / 10 |
| `$0F` | `$1E000` | `$E000` | Verified (holds the vectors) | n/a | 14 / 12 / 9 / 153 |

Calls into `$E000` are expected from every bank, because bank `$0F` is
always mapped there. Banks `$05`, `$08`, `$0D` and `$0E` are never far-call
targets, but bank `$0F` maps them directly (see below). Nothing found so far
maps bank `$04`.

### Direct bank switches in bank `$0F`

Besides far calls, bank `$0F` writes the bank registers itself in a few
places:

| Where | `$8000` | `$A000` | Then |
|-------|---------|---------|------|
| `Nmi` (`$E258`) | `$05` | `$0D` | calls `$8CC8` and `$8000` |
| `Nmi` (`$E35B`) | `$0A` | `$00` | calls `$A003` (bank `$00`, the sound driver), which jumps into the sound-effect code in the last 2 KiB of bank `$0A` |
| `Nmi` (`$E38F`) | `$07` | `$03` | calls `RunTicker` (`$ACD6`, bank `$03`) |
| `DrawMetaspriteFlip` (`$E5E9`) | unchanged | `$02` | reads metasprite data from bank `$02` |
| `DrawMetaspriteClip` (`$E64C`) | `$08` | unchanged | reads metasprite data from bank `$08` |

So bank `$0A` is used in both windows. Its first 6 KiB run at `$A000` and
its last 2 KiB at `$8000` (`$9800`–`$9FFF`). The linker config gives the
two parts separate memory areas; see [bank0A.md](bank0A.md).

## Far calls — Verified

`$E797` calls a routine in another bank. Four bytes of data follow the
`JSR` instruction:

| Byte | Meaning |
|------|---------|
| +0 | value for `$5114` (bank at `$8000`) |
| +1 | value for `$5115` (bank at `$A000`) |
| +2, +3 | address to call (low, high) |

The routine works like this:

1. It saves A, X and Y in `$03`–`$05`.
2. It fixes the return address so execution resumes after the four data
   bytes.
3. It pushes the current bank numbers, taken from the copies in `$30` and
   `$31`.
4. It maps the new banks and calls the target. A, X and Y reach the target
   unchanged.
5. When the target returns, it restores the old banks, keeping the
   target's A, X and Y.

It decrements `$1A` while it changes banks and increments it again before
calling or returning. That looks like a guard that stops the NMI handler
from interfering mid-switch, but this isn't confirmed yet.

`$E801` is a second version that keeps its pointer in `$DC`/`$DD` and
passes X/Y through `$EE`/`$EF`.

The byte for the `$8000` slot is often `$00`. That maps PRG RAM bank 0 at
`$8000`, and it's deliberate: the simulation thread keeps a second 8 KiB of
work RAM there (see [bank0B.md](bank0B.md)), so its far calls keep that RAM
in place.

## PRG RAM — Verified

| Window | RAM bank | Set by | Used for |
|--------|----------|--------|----------|
| `$6000`–`$7FFF` | 4 | `Reset` (`$5113` = 4) | the city map (`$6000`–`$768F`) and more |
| `$8000`–`$9FFF` | 0 | `InitThreads` (second thread's `$8000` bank = `$00`) and far calls with `$00` | low-resolution simulation maps |

The `$C000` window is effectively fixed too. `$5116` is written only once,
at boot, so bank `$0E` stays at `$C000` the whole time.

## CHR ROM

There are 128 KiB of CHR. The game writes to `$5101` and `$5120`–`$5127`,
which choose the CHR bank size and the 1 KiB CHR banks (exact modes not
documented yet).
