# Bank $00: sound driver and banner titles

Bank `$00` runs at `$A000`. It holds the game's sound driver (music and one
set of sound effects) and, separately, the routine and text that draw the
large three-row titles such as "Town" or "Earthquake". The source is
[`src/bank00.s`](../src/bank00.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## How it's reached

| Entry | From | Mapping |
|-------|------|---------|
| `SoundInitEntry` (`$A000`) | `Reset`, far call | bank `$00` at `$A000` |
| `SoundFrame` (`$A003`) | `Nmi`, every frame | bank `$0A` at `$8000`, bank `$00` at `$A000` |
| `DrawBanner` (`$BB80`) | far call from bank `$03` | bank `$00` in both windows |

The driver depends on the last 2 KiB of bank `$0A`, which `Nmi` maps at
`$8000` at the same time: the second set of sound effects and the note,
length and envelope tables live there (see [bank0A.md](bank0A.md)). Each
bank exports its named labels, so the two sources refer to each other by
name.

## Requests

Other code asks for sound by setting bits in three zero-page bytes, which
`SoundFrame` clears after each frame:

| Byte | Name | Meaning |
|------|------|---------|
| `$F0` | `music_request` | Starts a song. `$80` (bit 7) stops the music; `Reset` writes it. |
| `$F1` | `sfx_request` | One bit per effect in this bank (bits 0–6). |
| `$F2` | `sfx2_request` | One bit per effect in bank `$0A` (`SfxDispatch`). |

`sfx_current` (`$F4`) and `sfx2_current` (`$F5`) hold the request bit of
the effect that is still playing. While one is set, the music leaves the
channels that effect uses alone. `sound_flags` (`$FC`) bit 7, set by
`SoundSuspend` in bank `$0F`, keeps DMC samples off.

## Music

`UpdateMusic` starts a song when `music_request` is nonzero, or keeps the
current one going. A few songs (`$01`, `$04`, `$21`, `$60`) start at once;
any other request while a song is playing first fades it out over 192
frames (`$07FB`, applied by `ApplyFade`).

- **`SongStarts`** (`$A600`, 15 bytes): `FindSongStart` turns the request
  bits into an index here, which gives the song's first position in
  `SongOrder`.
- **`SongOrder`** (`$A60F`): a list of pattern header offsets. `$00` stops
  the music, `$FF` starts the same song again and `$FE` changes the request
  bits and starts again.
- **`PatternHeaders`** (`$A650`): 35 headers of seven bytes, at offsets
  1, 8, 15 … from `$A650`:

  | Byte | Meaning |
  |------|---------|
  | +0 | offset into `NoteLengths` (the song's tempo) |
  | +1, +2 | pointer to the pattern data |
  | +3 | where the second pulse channel's notes start (0 = silent) |
  | +4 | where the triangle channel's notes start |
  | +5 | envelope numbers for the two pulse channels (bits 4–6 and 0–2) and triangle flags (bits 7, 3) |
  | +6 | where the drum (DMC) part starts (0 = none) |

- **`PatternData`** (`$A746`–`$BB2D`): the notes, one stream per channel.
  A byte below `$80` is a note, played with the last length. Notes are
  even numbers that index `NotePeriods` in bank `$0A` (high byte, then low
  byte); note 2 has period 0 and is a rest. A byte from `$80` up sets a new
  length from its low nibble, plus the header's tempo offset, and the note
  follows it. If bit 6 is set, the length comes from the next byte instead
  and the note slides in pitch (`PitchSlide`) rather than wobbling
  (`PitchWobble`). A `$00` in the first channel's stream ends the pattern.

`MusicStep` plays one frame on all four channels. Volume comes from
`GetEnvelope`: short notes use the 24-step envelopes, longer ones the
64-step envelopes. The drum part plays the DMC sample at `$DE00` (bank `$0E`),
49 or 129 bytes long.

## Sound effects

`UpdateSfx` tests `sfx_request` bits 0 to 6 in turn. For each bit there is
a pair of jumps: one to start the effect and one to continue it on later
frames. Four effects are in this bank (`Sfx01…`, `Sfx02…`, `Sfx04…`,
`Sfx10…`, named after their request bit) and three jump to bank `$0A`.

The jump table has an **eighth pair** (`UnusedSfxJumps`, `$A4A9`: `jmp
$9840` / `jmp $9857`) after the last tested bit, so nothing ever reaches
it. The Game Genie codes in the Guide that let you hear the "unreferenced"
effect patch `$A49E` and `$A4A1`, which turns bit 3's pair into this one.
See [../wiki/unused-content.md](../wiki/unused-content.md).

`UnusedSweepWrite` (`$A41F`, 5 bytes) is `ldy #$7F` / `sty SQ1_SWEEP`
between two routines, where nothing can reach it.

`SoundInit` also writes `$80`, then `$00`, to `$4083`. That address isn't
an NES APU register. **Tentative:** a leftover from another sound setup.

## Banner titles

`DrawBanner` draws title `banner_number` (`$D8`) as three rows of tiles,
placed next to the current scroll position and wrapping across nametables.
Each row goes through the PPU queue (`QueueBannerRow`).

| Table | Size | Contents |
|-------|------|----------|
| `BannerColumn` (`$BC4C`) | 36 | starting column |
| `BannerLength` (`$BC70`) | 36 | width in tiles |
| `BannerRowLo/Hi` (`$BC94`, `$BD00`) | 108 | pointers to the three rows of each title |
| `BannerText` (`$BD6C`) | 438 | the tiles; the middle row is plain ASCII |

The 36 titles, by number (spelling as in the ROM):

| # | Title | # | Title |
|---|-------|---|-------|
| `$00` | Good job | `$0C` | Sister City |
| `$01` | Town | `$0D`–`$1A` | Present (14 copies) |
| `$02` | City | `$1B`–`$1E` | Practice |
| `$03` | Capital | `$1F` | How To Loan |
| `$04` | Metropolis | `$20` | Fire |
| `$05` | Megaropolis | `$21` | Flood |
| `$06`, `$07` | Traffic jam | `$22` | Air crash |
| `$08` | Crime | `$23` | Tornade |
| `$09` | Monster attack | | |
| `$0A` | Earthquake | | |
| `$0B` | Present | | |

These numbers are the same message numbers that bank `$0A`'s checks put in
`$D8`. For example, milestones 1–5 compare the population with the city
class thresholds and match "Town" … "Megaropolis", and `$1D`/`$1E` are the
practice-game results that can never be shown.

## Filler

`$A5A7`–`$A5FF`, `$A641`–`$A64F`, `$BB2E`–`$BB7F` and `$BF22`–`$BFFF` are
`$FF`.

## Rebuilding the listing

[`tools/reimport_sound_banks.sh`](../tools/reimport_sound_banks.sh)
regenerates this bank and bank `$0A`. It overwrites both source files.
