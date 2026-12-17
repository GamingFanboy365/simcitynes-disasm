# Assets: graphics, palettes, metasprites, moving objects, samples, maps and animations

The game's graphics and sound are not in this repository. They are the
original artwork, so like the ROM itself they stay out of a CC0 project.
What is committed are the Python tools that pull them out of your own copy of
the ROM, and turn the graphics back into CHR ROM for the build.

```bash
make assets                               # extract everything into assets/
tools/assets/extract.py chr palettes      # or only some kinds
```

`make` runs the extraction by itself the first time, because CHR ROM is now
built from the extracted pages (see [Graphics](#graphics-chr-rom)).
`assets/` is git-ignored. The tools use only the Python standard library.

| Tool | What it does |
|------|--------------|
| `tools/assets/extract.py` | Extracts every kind of asset below |
| `tools/assets/build_chr.py` | Builds CHR ROM from `assets/chr/` |
| `tools/assets/png.py` | Reads and writes PNG files, and writes animated PNG (APNG) |
| `tools/assets/nespal.py` | Generates the NES colour palette |
| `tools/assets/rom.py` | Reads the base ROM; addresses of the tables used |
| `tools/assets/metasprite_context.txt` | CHR banks and palette of each metasprite, recorded in an emulator |

The table addresses in `rom.py` are checked against the linker's labels on
every `make`, so they can't drift from the source.

## Graphics (CHR ROM)

`assets/chr/chr_00.png` to `chr_19.png` are CHR ROM's first 104 KiB as
26 pages of 4 KiB. Each page is 256 tiles, 16 across, in a 128×128 image with
four greys for colours 0–3 (black, dark grey, light grey, white).

The last 24 KiB (`$1A000`–`$1FFFF`) aren't graphics: they hold the packed
scenario maps, which the game reads through `PPUDATA` (`LoadScenarioCity`,
bank `$01`). They are kept as `assets/chr/scenario_maps.bin`.

`make` builds `build/chr.bin` from these files with
`tools/assets/build_chr.py`, and `src/chr.s` includes it. Edit a page and the
next `make` puts it in the ROM (the checksum check will then report the
difference, as it should). A page saved again by an image editor still
works: any colour is matched to the nearest of the four greys.

### How the game uses CHR

The background is drawn in MMC5 extended-attribute mode: each tile's ExRAM
byte chooses a 4 KiB page and a palette, so a page above is exactly one
choice of background tiles. Sprites are 8×8 and use four 1 KiB banks
(MMC5 registers `$5120`–`$5123`), which change often: the moving objects
switch them every frame.

## Palettes

`assets/palettes/` has a swatch for each of the 20 background and 12 sprite
palette sets in bank `$0F` (`BgPalettes`, `SpritePalettes`; `LoadPalette`
loads background set *n* for *n* and sprite set *n* for `$80` + *n*), and
`palettes.txt` with each set's NES colour numbers and RGB values.

These are the game's only palettes. The other tables
(`MonthPalettes` in bank `$0C`; `MenuBgPalettes`, `MapBgPalettes` and
`MenuSpritePalettes` in bank `$06`; the numbers in `BannerPalette`, bank
`$04`) hold set numbers, not colours. The end of `palettes.txt` lists which set
each of them chooses: the city view uses background set `$0E` in winter,
`$00` in spring, `$0C` in summer and `$0D` in autumn.

NES colour numbers are turned into RGB by `nespal.py`, which generates the
64 colours from the NTSC signal the console outputs, following the method on
the NESdev wiki's NTSC video page: the signal levels, the 12-phase square
wave for each hue, and the YUV decoding. No palette table from another
project is used. `nes_master_palette.png` and `.pal` (192 bytes of RGB) show
the result.

The PPU holds each of the 12 levels of a colour's wave for a whole sample
period, so `nespal.py` demodulates the wave over each period. An earlier
version read it at 12 single points instead. That turned every hue by half a
sample (15 degrees) towards green, so `$28`, the land in the city's winter
palette, came out chartreuse (166,211,0) instead of yellow. Now each hue
matches the name the wiki's PPU palettes page gives it: `$x2` blue, `$x6`
red, `$x7` orange, `$x8` yellow or olive, `$x9` chartreuse, and so on. Two
effects are still not modelled: the emphasis bits, which the game never sets,
and the PPU's differential phase distortion. That is a slight extra hue turn
for brighter rows, which the wiki gives only as an estimate.

Emulators each choose their own palette, so colours differ from any one of
them. FCEUX's default palette, for example, draws `$28` warmer than this, as
orange-yellow (243,190,60) where we draw (200,192,0), and its greys a little
lighter.

## Metasprites

A metasprite is a list of 8×8 sprites ([bank08.md](bank08.md) has the
format). `assets/metasprites/metasprite_NN.png` is metasprite `NN` from
`MetaspritePtrLo`/`MetaspritePtrHi`, built piece by piece from its CHR
tiles: each piece's tile, flip bits, palette bits and X/Y offset are applied
exactly as in the list, and pieces earlier in the list are drawn in front.
Colour 0 is transparent. `metasprites.txt` lists every piece.

The data bank follows from where the pointer points, because each drawing
routine maps a different bank: `DrawMetaspriteClip` maps bank `$08` at
`$8000`, `DrawMetaspriteFlip` maps bank `$02` at `$A000`, and the cursor's
lists are in the fixed bank `$0F`.

The tiles a piece names depend on the CHR banks in use at the time, and its
colours on the sprite palette loaded. Neither is stored with the metasprite,
so they were recorded by running the game in FCEUX: a Lua script logged
every write to the sprite CHR bank registers and, at each call of the three
drawing routines, noted the banks and the game's palette buffer
(`$07D0`–`$07DF`). It played each scenario, the practice game and a new city
with random input, and showed every banner. `metasprite_context.txt` keeps,
for each metasprite seen, the banks and the palette set it was drawn with
most often. Banners with long animations were shown for 2,500 frames
each, and city-name entry was played through, so late frames are seen too.

The power-off screen (`PowerOffScreen`, bank `$03`, reached only after
choosing to quit) was reached by jumping to it from a Lua hook at the main
thread's `WaitForNmi`. The frame interrupt then kept rewriting CHR bank 3, so
that run logged `$03` there; the code itself writes `$53`
(`sta MMC5_CHR_BANK3`), and `$53` is what the file records for `$A2`–`$A8`
(a sleeping crescent moon in a nightcap, with "Z z" letters).

Some metasprites can't be seen in play at all, because only the unused
banner scripts 6–11 draw them (see
[../wiki/unused-content.md](../wiki/unused-content.md)). For those the
context is **inferred** and marked `# inferred` in the file:

- CHR banks 0–2 are `$30 $31 $32`, as `SetBannerChrBanks` (bank `$02`) sets
  for every banner.
- Bank 3 changes from banner to banner. Each frame that uses bank 3 was
  drawn with every bank 3 a banner uses (`$33 $35 $3B $3D $57 $20`), and the
  one that gives a whole picture was kept: `$33` for the door and the
  bandaged frames, `$3B` for the cloud frames.
- The palette is the banner sprite palette seen with that bank 3.
- The yes/no marks `$0C`–`$0E` use only bank 3, which `RunYesNoPrompt` sets
  to `$37` every frame; banks 0–2 and the palette are the city screen's.

Metasprites with neither recorded nor inferred context are drawn with the
banks `InitThreads` sets (`$34 $35 $3A $37`) and sprite palette 0, so they
may look wrong; `metasprites.txt` marks which context each one used.

## Moving objects

The six moving objects (bank `$05`) don't use the metasprite list. Each has
its own list of frames, found through `MoverFrameTablePtrs` (`$8D35`), in the
same 4-byte piece format, drawn by `DrawMoverMetasprite`.
`assets/movers/NAME_FF.png` is frame `FF` of each:

| Mover | Name | Frames | CHR banks |
|-------|------|--------|-----------|
| 0 | helicopter | 32 (8 directions × 4 rotor frames) | `$34` (bank 0 only) |
| 1 | plane | 16 | era banks, one image per era |
| 2 | boat | 16: 8–15 before 1950, 0–7 from 1950 | era banks, only the eras that use each frame |
| 3 | train | 8 | era banks, one image per era |
| 4 | monster | 44 | bank 1 per frame, see below |
| 5 | tornado | 9 | bank 1 = `$4C`, which `MoverBit5` writes |

The palette is sprite set 0, the city's. Banks 0 and 1 are `$34 $35`, as on
the city screen. Banks 2 and 3 come from `EraChrBanks` (`SetEraChrBanks`):
`$38`/`$39` before 1950, then `$3A`, `$3C`, `$3E` for each 50 years; the
file names end in `_1900`, `_1950`, `_2000`, `_2050`.

All of this is read from bank `$05`'s code and tables, not recorded. The
monster's bank 1 changes with its direction. Its frames come from eight
scripts (`Mover4FramePtrs`): scripts 0–3 for normal ground, 4–7 when
`$06CA` is set. Script `d` uses `Mover4ChrBanks[d & 3]`; the frame at
script position `$20` (`$10`–`$13`) uses `Mover4ChrBanksAlt` instead; turn
frames `$14`–`$1B` use `Mover4TurnChrBanks`. Eight frames (`$1E`, `$1F`,
`$22`, `$23`, `$26`, `$27`, `$2A`, `$2B`) are in no script, but each points
at the same pieces as a frame that is, so it takes that frame's bank. An
FCEUX run that forced a monster and a tornado through the disaster request
byte `$33` logged banks that agree with these rules for every frame it saw.

`movers.txt` lists each frame's address, banks and pieces.

## Samples

`assets/samples/` has the DMC samples in bank `$0E`
([bank0E.md](bank0E.md)) as 8-bit mono WAV files, decoded the way the APU
plays them: one bit per step, least significant bit first, each bit moving
the output level up or down by 2 within 0–127, starting from the level
`SoundInit` sets (0). The sample rate is the DMC rate the game selects for
each one ([NESdev wiki: APU DMC](https://www.nesdev.org/wiki/APU_DMC)).

| File | Data | Rate | Played by |
|------|------|------|-----------|
| `sample_traffic.wav` | `$C000`, 4,081 bytes | `$C` (16,884.6 Hz) | `SampleTraffic`: `$F2` bit 1, requested on heavy traffic |
| `sample_monster.wav` | `$D000`, 3,569 bytes | `$D` (21,306.8 Hz) | `SampleMonster`: `$F2` bit 0, requested by the monster |
| `drum_short.wav` | `$DE00`, 49 bytes | `$6` (7,919.35 Hz) | music drum |
| `drum_long.wav` | `$DE00`, 129 bytes | `$F` (33,143.9 Hz) | music drum |

## Scenario maps

`assets/maps/map_N_NAME.bin` is each of the nine packed maps decoded the way
`DecodeMapFromChr` and `PlaceDecodedTile` (bank `$01`) decode them: 76×76
map tile numbers, row by row, as they end up in `city_map` (`$6000`). The
names come from the game's own table: CISCO, BERN, DETROIT, TOKYO, BOSTON,
RIO, LAS VEGAS, FREEDOM and SIMCITY (the practice island).

The packed format: a byte `$8F n t` is *n* copies of tile *t*; `$80`–`$8E`
is a pair of tiles from that map's 15-pair table in bank `$01`; any other byte
is one tile. Each tile goes into the next cell that is still empty (`$90`).
A tile below `$80` is a building's corner: it also fills a 2×2 block (3×3
from `$60`, 4×4 for `$64`) with the part tiles `$80`–`$8E`. Each map's
packed data ends exactly where the next one begins.

`map_N_NAME.png` is a schematic preview, four pixels per tile. Its colours
group tile numbers by what the code does with them (zones, roads, rail, power
lines, water, trees and so on, listed in `extract.py`); they are not the
game's own colours.

`map_N_NAME_tiles.png` is the whole 76×76 map (608×608 pixels) drawn with the
game's own tiles, the way `GetCellGfx` (bank `$0C`) picks them:

- A part of a building (`$80`–`$8F`) stands for its anchor tile, found
  through `PartAnchorOffsets`, as part number + 1.
- Tiles `$41`–`$48`, `$60`, `$61`, `$63`, `$71` and `$72` take their
  graphics from frame tables in bank `$0D` (`AnimTiles41` … `AnimTiles72`,
  `GetAnimatedBuildingTile`).
- Every other tile reads its list through `TileGfxPtrLo`/`Hi` (bank `$0D`):
  one pair per part, an ExRAM byte, then a CHR tile.
- `ApplyTileAnimation` (bank `$0D`) may then put a different frame in its
  place; see [Tile animations](#tile-animations).
- The ExRAM byte's bits 0–5 choose the 4 KiB CHR page and bits 6–7 the
  palette, as in MMC5 extended-attribute mode.

The colours are January's background set (`MonthPalettes`, set `$0E`).
`map_N_NAME_tiles.png` is frame 0; `map_N_NAME_anim.png` is the same map
animated (an APNG, four frames; see below). Traffic and the bolts on unpowered
buildings depend on the simulation, which a starting map hasn't run, so these
two leave them out. The stadium (`$63`) is also drawn still, because it moves
only while residential demand is not negative. Compared with an FCEUX
screenshot of San Francisco at the start of the scenario, the tiles are the
same. The colours differ slightly, because FCEUX uses its own palette (see
[Palettes](#palettes)).

### A city from a RAM dump

```bash
tools/assets/extract.py --ram city.bin [--month N]
```

draws the city in an 8 KiB dump of PRG RAM `$6000`–`$7FFF`, taken with an
emulator's memory viewer or a Lua script while the city screen is up. The
dump holds `city_map`, `power_bitmap` and `traffic_map`, so this drawing
includes traffic and the bolts. It writes `assets/maps/NAME_tiles.png` and
`NAME_anim.png`, with month N's palette (default 0, January).

## Tile animations

`assets/animations/tile_animations.png` shows every animated map tile, one row
each, with its frames from left to right; `tile_animations_anim.png` shows each
row once, moving. `tile_animations.txt` says what each row is. Big buildings
are put together from their parts the way `PartAnchorOffsets` places them.
How the game picks each frame:

| Tiles | Routine (bank `$0D`) | Frame |
|-------|----------------------|-------|
| `$41`–`$48`, `$60`, `$61` | `GetAnimatedBuildingTile` | `anim_frame & 3`, from that tile's `AnimTiles` table, 4 frames per part |
| `$63` (stadium) | the same | as above, but only while `stadium_animating` is set |
| `$71`, `$72` | the same | `anim_frame & 1`, 2 frames per part |
| roads `$91`–`$9B`, crossings `$B7`–`$BA`, `$E0`, `$E1` | `AnimateRoadTile` | Only where the traffic map (`$7962`) reads 5 or more: `RoadAnimTiles` by piece, level (5–10 or 11–15) and `anim_frame & 3`. `$E0`/`$E1` are pieces 15 and 16 and read past the table's end into `AnimTilesBE`. |
| coast `$BE`–`$CD` | `AnimateTileBE` | `AnimTilesBE` by `anim_frame & 1` |
| `$B3`, fire `$E6` | `AnimateTileB3` | `AnimTilesB3` by `anim_frame & 3`; `$B3` adds the cell's `x xor y`, so neighbouring cells are out of step |
| any building tile below `$90` | `ApplyTileAnimation` | On odd frames, if the cell's `power_bitmap` bit is clear, tile `$87` of CHR page `$02` (a lightning bolt) over the anchor cell |

`anim_frame` steps when the main thread redraws the view, which the NMI asks
for every 32 video frames at speeds 1 and 2 and every 128 at speed 0, and not
at all while the game is stopped. Every animation repeats after four steps,
so the APNGs have four frames of 32/60 s each.

**Checked in FCEUX.** San Francisco was captured at eight steps in a row, with
a dump of `$6000`–`$7FFF` beside each screenshot. Each visible map cell was
drawn from that dump with the rules above, at every frame, and compared with
the screenshot by pixel pattern (so palette differences don't count):

- In two of the eight shots every cell matches, traffic and bolts included.
  This leaves out the bottom row and the right-hand column, which the
  screenshot cuts short.
- In the others, the cells that don't match are explained by timing. The
  view is redrawn a few rows at a time, so in some shots a redraw had passed
  a step change, and its upper and lower rows show neighbouring frames. In
  one shot, the power map was rebuilt between the redraw and the dump. The
  rest are a few cells under sprites.
