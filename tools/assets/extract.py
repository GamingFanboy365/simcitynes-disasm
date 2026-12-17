#!/usr/bin/env python3
"""Extract the game's assets from the base ROM into assets/ (not committed).

    tools/assets/extract.py [--rom FILE] [--out DIR] [what ...]

`what` is any of: chr, palettes, metasprites, movers, samples, maps,
animations (default: all).

  chr          CHR ROM as 4 KiB pages (256 tiles each, 128x128 PNG, 4 greys),
               which tools/assets/build_chr.py turns back into CHR ROM; the
               packed scenario-map area is kept as scenario_maps.bin.
  palettes     The background and sprite palette tables as colour swatches,
               plus palettes.txt with the NES colour numbers and RGB.
  metasprites  Every metasprite in MetaspritePtrLo/Hi, built from its CHR
               tiles piece by piece (tile, attributes, offsets) with the CHR
               banks and sprite palette recorded in metasprite_context.txt.
  movers       The moving objects' frames (helicopter, plane, train, monster,
               tornado and the boat that never sails) from bank $05's own frame
               lists, with the CHR banks bank $05 sets; vehicles once per era.
  samples      The three DMC samples (four ways the game plays them) as WAV.
  maps         The nine packed scenario maps decoded as the game decodes them:
               raw 76x76 tile numbers (.bin), a schematic preview PNG, the
               map drawn with the game's tiles, and that drawing animated
               (APNG; buildings, coast, fire).
  animations   Every animated map tile, frame by frame (PNG) and moving
               (APNG): buildings, roads at both traffic levels, coast, fire,
               tile $B3 and the bolt on unpowered buildings.

The output is the game's own artwork and sound, so it stays out of the
repository (assets/ is in .gitignore). Only these tools are committed.

    tools/assets/extract.py --check-labels build/simcity.lbl

checks the table addresses in rom.py against the linker's labels, and

    tools/assets/extract.py --ram DUMP [--month N]

draws the city in an 8 KiB dump of PRG RAM $6000-$7FFF (from an emulator's
memory viewer or a Lua script) as the game would: still and animated, with
traffic and the bolts on unpowered buildings, which a starting map lacks.
"""

import argparse
import pathlib
import re
import sys
import wave

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png      # noqa: E402
import nespal   # noqa: E402
from rom import Rom, ROOT, TABLES, CHR_GFX_END  # noqa: E402

GREYS = [(0, 0, 0), (85, 85, 85), (170, 170, 170), (255, 255, 255)]
PAGE = 0x1000


def tile_pixels(chr_, offset):
    """8x8 colour numbers (0-3) of the tile at a CHR offset."""
    rows = []
    for y in range(8):
        lo, hi = chr_[offset + y], chr_[offset + 8 + y]
        rows.append([((lo >> (7 - x)) & 1) | (((hi >> (7 - x)) & 1) << 1) for x in range(8)])
    return rows


# ---------------------------------------------------------------- CHR pages

def extract_chr(rom, out):
    d = out / "chr"
    d.mkdir(parents=True, exist_ok=True)
    for page in range(CHR_GFX_END // PAGE):
        pixels = [[0] * 128 for _ in range(128)]
        for t in range(256):
            tp = tile_pixels(rom.chr, page * PAGE + t * 16)
            for y in range(8):
                pixels[(t // 16) * 8 + y][(t % 16) * 8:(t % 16) * 8 + 8] = tp[y]
        png.write_indexed(d / f"chr_{page:02X}.png", pixels, GREYS)
    (d / "scenario_maps.bin").write_bytes(rom.chr[CHR_GFX_END:])
    print(f"chr: {CHR_GFX_END // PAGE} pages, scenario_maps.bin "
          f"({len(rom.chr) - CHR_GFX_END} bytes)")


# ---------------------------------------------------------------- palettes

def palette_sets(rom):
    bg = rom.table("BgPalettes")
    sp = rom.table("SpritePalettes")
    return ([bg[i:i + 16] for i in range(0, len(bg), 16)],
            [sp[i:i + 16] for i in range(0, len(sp), 16)])


def extract_palettes(rom, out):
    d = out / "palettes"
    d.mkdir(parents=True, exist_ok=True)
    rgb = nespal.PALETTE
    lines = ["# NES colour numbers of each 16-byte palette set, then RGB.",
             "# Background set n is LoadPalette n; sprite set n is LoadPalette $80+n.", ""]
    bg, sp = palette_sets(rom)
    for kind, sets in (("bg", bg), ("sprite", sp)):
        for n, s in enumerate(sets):
            pixels = [[s[x // 16] & 0x3F for x in range(256)] for _ in range(16)]
            png.write_indexed(d / f"{kind}_{n:02X}.png", pixels, rgb)
            lines.append(f"{kind} {n:02X}: " + " ".join(f"{c:02X}" for c in s))
            lines.append("        " + " ".join("%02X%02X%02X" % rgb[c & 0x3F] for c in s))
    # Which screen loads which set: these tables hold set numbers, not colours
    months = ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
    lines += ["", "# Which set each screen loads (the tables hold set numbers)",
              "# MonthPalettes (bank $0C), city view by sim_month: "
              + " ".join(f"{m}={s:02X}" for m, s in zip(months, rom.table("MonthPalettes"))),
              "# MenuBgPalettes (bank $06), bank $09 screens 1-7 by screen: "
              + " ".join(f"{i}={s:02X}" for i, s in enumerate(rom.table("MenuBgPalettes")) if i),
              "# MapBgPalettes (bank $06), map screen (screen 0) by menu_item: "
              + " ".join(f"{i}={s:02X}" for i, s in enumerate(rom.table("MapBgPalettes"))),
              "# MenuSpritePalettes (bank $06), sprite set by screen: "
              + " ".join(f"{i}={s:02X}" for i, s in enumerate(rom.table("MenuSpritePalettes"))),
              "# BannerPalette (bank $04): sprite set 01, 09 for banner 8, 0A for banner 9"]
    # the full master palette too
    pixels = [[(y // 16) * 16 + x // 16 for x in range(256)] for y in range(64)]
    png.write_indexed(d / "nes_master_palette.png", pixels, rgb)
    (d / "palettes.txt").write_text("\n".join(lines) + "\n")
    with open(d / "nes_master_palette.pal", "wb") as f:
        f.write(bytes(v for c in rgb for v in c))
    print(f"palettes: {len(bg)} background, {len(sp)} sprite")


# ---------------------------------------------------------------- metasprites

# Which bank holds a metasprite's pieces depends on where its pointer points:
# DrawMetaspriteClip maps bank $08 at $8000, DrawMetaspriteFlip bank $02 at
# $A000, and the cursor's lists are in the fixed bank $0F.
DATA_BANK = ((0x8000, 0x08), (0xA000, 0x02), (0xE000, 0x0F))
DEFAULT_BANKS = (0x34, 0x35, 0x3A, 0x37)   # set by InitThreads / SetDefaultChrBanks


def read_context():
    """metasprite_context.txt: id -> (chr banks, palette set or raw bytes, source)."""
    ctx = {}
    path = pathlib.Path(__file__).with_name("metasprite_context.txt")
    for line in path.read_text().splitlines():
        line = line.split("#")[0].split()
        if not line:
            continue
        mid = int(line[0], 16)
        banks = tuple(int(b, 16) for b in line[1:5])
        pal = line[5]
        ctx[mid] = (banks, pal)
    return ctx


def metasprite_pieces(rom, mid):
    lo, hi = rom.table("MetaspritePtrLo"), rom.table("MetaspritePtrHi")
    addr = lo[mid] | hi[mid] << 8
    if addr == 0:
        return None, None
    bank = next(b for base, b in reversed(DATA_BANK) if addr >= base)
    pieces, i = [], 0
    while True:
        y = rom.read(bank, addr + i, 1)[0]
        if y == 0x80:
            break
        tile, attr, x = rom.read(bank, addr + i + 1, 3)
        pieces.append((y - 256 if y >= 128 else y, tile, attr, x - 256 if x >= 128 else x))
        i += 4
    return (bank, addr), pieces


def render_metasprite(rom, pieces, banks, palette16):
    xs = [p[3] for p in pieces] or [0]
    ys = [p[0] for p in pieces] or [0]
    x0, y0 = min(xs), min(ys)
    w, h = max(xs) - x0 + 8, max(ys) - y0 + 8
    canvas = [[None] * w for _ in range(h)]
    # Earlier pieces sit in front, so draw from the last to the first.
    for y, tile, attr, x in reversed(pieces):
        off = banks[tile >> 6] * 0x400 + (tile & 0x3F) * 16
        tp = tile_pixels(rom.chr, off)
        pal = attr & 3
        for ty in range(8):
            for tx in range(8):
                sx = 7 - tx if attr & 0x40 else tx
                sy = 7 - ty if attr & 0x80 else ty
                c = tp[sy][sx]
                if c:
                    canvas[y - y0 + ty][x - x0 + tx] = palette16[pal * 4 + c] & 0x3F
    rgb = nespal.PALETTE
    return [[(rgb[c] + (255,)) if c is not None else (0, 0, 0, 0) for c in row] for row in canvas], (x0, y0)


def extract_metasprites(rom, out):
    d = out / "metasprites"
    d.mkdir(parents=True, exist_ok=True)
    ctx = read_context()
    _, sp_sets = palette_sets(rom)
    lines = ["# id  data      context   pieces (y, tile, attributes, x; offsets from the sprite position)"]
    count = 0
    for mid in range(len(rom.table("MetaspritePtrLo"))):
        where, pieces = metasprite_pieces(rom, mid)
        if where is None:
            lines.append(f"{mid:02X}  null pointer")
            continue
        if mid in ctx:
            banks, pal = ctx[mid]
            source = "recorded"
        else:
            banks, pal = DEFAULT_BANKS, "spr:00"
            source = "default"
        if pal.startswith("spr:"):
            palette16 = sp_sets[int(pal[4:], 16)]
        else:
            palette16 = bytes.fromhex(pal[4:])
        if pieces:
            pixels, origin = render_metasprite(rom, pieces, banks, palette16)
            png.write_rgba(d / f"metasprite_{mid:02X}.png", pixels)
            count += 1
        desc = " ".join(f"({y:+d},{t:02X},{a:02X},{x:+d})" for y, t, a, x in pieces)
        lines.append(f"{mid:02X}  ${where[0]:02X}:{where[1]:04X}  {source:8s} chr "
                     + " ".join(f"{b:02X}" for b in banks) + f" {pal}  {desc}")
    (d / "metasprites.txt").write_text("\n".join(lines) + "\n")
    print(f"metasprites: {count} images ({sum(1 for m in range(169) if m in ctx)} with recorded context)")


# ---------------------------------------------------------------- samples

# DMC rates in Hz for NTSC (NESdev wiki, APU DMC).
DMC_HZ = (4181.71, 4709.93, 5264.04, 5593.04, 6257.95, 7046.35, 7919.35, 8363.42,
          9419.86, 11186.1, 12604.0, 13982.6, 16884.6, 21306.8, 24858.0, 33143.9)

# name, $4012 value, $4013 value, $4010 rate, who plays it
SAMPLES = (
    ("sample_traffic", 0x00, 0xFF, 0x0C, "SampleTraffic: sfx2_request bit 1 (bank $0A), heavy traffic"),
    ("sample_monster", 0x40, 0xDF, 0x0D, "SampleMonster: sfx2_request bit 0 (bank $0A), monster frames $10-$13"),
    ("drum_short", 0x78, 0x03, 0x06, "music drum, short form (bank $00)"),
    ("drum_long", 0x78, 0x08, 0x0F, "music drum, long form (bank $00)"),
)


def dmc_decode(data, level=0):
    """1-bit delta samples, least significant bit first, steps of 2 within 0-127.
    SoundInit sets the starting level ($4011) to 0."""
    out = bytearray()
    for byte in data:
        for bit in range(8):
            if (byte >> bit) & 1:
                if level <= 125:
                    level += 2
            elif level >= 2:
                level -= 2
            out.append(level * 2)
    return bytes(out)


def extract_samples(rom, out):
    d = out / "samples"
    d.mkdir(parents=True, exist_ok=True)
    lines = []
    for name, start, length, rate, who in SAMPLES:
        addr, size = 0xC000 + start * 64, length * 16 + 1
        pcm = dmc_decode(rom.read(0x0E, addr, size))
        hz = round(DMC_HZ[rate])
        with wave.open(str(d / f"{name}.wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(1)
            w.setframerate(hz)
            w.writeframes(pcm)
        lines.append(f"{name}.wav  ${addr:04X}, {size} bytes, rate ${rate:X} ({DMC_HZ[rate]} Hz): {who}")
    (d / "samples.txt").write_text("\n".join(lines) + "\n")
    print(f"samples: {len(SAMPLES)} WAV files")


# ---------------------------------------------------------------- maps

MAP_W = 76
EMPTY = 0x90


def decode_map(rom, n):
    """Decode packed map n as DecodeMapFromChr/PlaceDecodedTile do."""
    bank = rom.table("MapChrBank")[n]
    start = (bank * PAGE) + ((rom.table("MapChrAddrHi")[n] & 0x0F) << 8 | rom.table("MapChrAddrLo")[n])
    pairs_addr = rom.table("MapPairsLo")[n] | rom.table("MapPairsHi")[n] << 8
    pairs = rom.read(0x01, pairs_addr, 30)
    cells = bytearray([EMPTY] * (MAP_W * MAP_W))
    state = {"pos": 0, "src": start}

    def next_byte():
        b = rom.chr[state["src"]]
        state["src"] += 1
        return b

    def put(t):
        pos = state["pos"]
        while pos < len(cells) and cells[pos] != EMPTY:
            pos += 1
        if pos >= len(cells):
            raise StopIteration
        if t < 0x80:
            fills = [(0, t), (1, 0x82), (0x4C, 0x80), (0x4D, 0x81)]
            if t >= 0x60:
                fills += [(2, 0x87), (0x4E, 0x86), (0x98, 0x83), (0x99, 0x84), (0x9A, 0x85)]
            if t == 0x64:
                fills += [(3, 0x8E), (0x4F, 0x8D), (0x9B, 0x8C),
                          (0xE4, 0x88), (0xE5, 0x89), (0xE6, 0x8A), (0xE7, 0x8B)]
            for off, v in fills:
                if pos + off < len(cells):
                    cells[pos + off] = v
        else:
            cells[pos] = t
        state["pos"] = pos + 1
        if state["pos"] >= len(cells):
            raise StopIteration

    try:
        while True:
            b = next_byte()
            if b & 0xF0 != 0x80:
                put(b)
            elif b == 0x8F:
                count, t = next_byte(), next_byte()
                for _ in range(count or 256):
                    put(t)
            else:
                i = (b - 0x80) * 2
                put(pairs[i])
                put(pairs[i + 1])
    except StopIteration:
        pass
    return bytes(cells), start, state["src"] - start


def city_name(rom, n):
    offs, names = rom.table("CityNameOffsets"), rom.table("CityNames")
    s, i = "", offs[n]
    while names[i] < 0x80:
        s += chr(names[i])
        i += 1
    return s


# Schematic colours for a quick look at a map. They group tile numbers by what
# the simulation code does with them; they are not the game's own colours.
SCHEMATIC = (
    (0x00, 0x1F, (80, 200, 80)),     # residential zones
    (0x20, 0x3F, (80, 120, 230)),    # commercial zones
    (0x40, 0x4F, (230, 210, 60)),    # industrial zones
    (0x50, 0x7F, (230, 120, 40)),    # special buildings
    (0x80, 0x8F, (200, 200, 200)),   # parts of a building
    (0x90, 0x90, (150, 110, 70)),    # bare land
    (0x91, 0x9B, (60, 60, 60)),      # road pieces
    (0x9C, 0xA6, (120, 70, 40)),     # rail pieces
    (0xA7, 0xB1, (220, 200, 0)),     # power line pieces
    (0xB2, 0xB3, (110, 190, 110)),   # tool 4's tiles (Tentative: parks)
    (0xB4, 0xB4, (130, 110, 90)),    # rubble
    (0xB5, 0xB5, (90, 150, 255)),    # flood water
    (0xB6, 0xB6, (150, 150, 150)),   # other
    (0xB7, 0xBC, (90, 90, 90)),      # road, rail and wire crossings
    (0xBD, 0xBD, (30, 70, 180)),     # open water (Tentative)
    (0xBE, 0xCD, (90, 140, 210)),    # coast tiles a flood can spread from (Tentative)
    (0xCE, 0xDF, (20, 120, 40)),     # trees (Tentative)
    (0xE0, 0xE5, (160, 160, 200)),   # road, rail and wire crossings over water
    (0xE6, 0xE6, (255, 60, 0)),      # fire
    (0xE7, 0xEA, (255, 160, 0)),     # explosion
    (0xFE, 0xFE, (0, 220, 220)),     # boat channel (only in Detroit's map)
)


def schematic_colour(t):
    for lo, hi, c in SCHEMATIC:
        if lo <= t <= hi:
            return c
    return (255, 0, 255)


# How the main thread draws one map cell (GetCellGfx, bank $0C): a part of a
# big building ($80-$8F) stands for the anchor tile PartAnchorOffsets points
# back to, with X = part + 1. Tiles $41-$48, $60, $61, $63, $71 and $72 take
# their ExRAM byte and CHR tile from a frame table (GetAnimatedBuildingTile,
# bank $0D); every other tile from its TileGfxPtrLo/Hi list at X * 2.
# ApplyTileAnimation then swaps in a frame for roads, coast, fire and $B3, and
# a lightning bolt over unpowered buildings. The ExRAM byte gives the 4 KiB
# CHR page (bits 0-5) and palette (bits 6-7). anim_frame steps every 32 video
# frames at speeds 1 and 2 (128 at speed 0); everything repeats every 4 steps.

# tile: (frame table, bytes per part, frame mask)
BUILDING_ANIM = {0x60: ("AnimTiles60", 8, 3), 0x61: ("AnimTiles61", 8, 3),
                 0x63: ("AnimTiles63", 8, 3), 0x71: ("AnimTiles71", 4, 1),
                 0x72: ("AnimTiles72", 4, 1),
                 **{0x41 + i: (f"AnimTiles{0x41 + i:02X}", 8, 3) for i in range(8)}}
ANIM_FRAMES = 4
ANIM_DELAY = (32, 60)   # seconds per step, as a fraction


def road_piece(t):
    """ClassifyAnimatedTile's index for a road or crossing tile, or None."""
    if 0x91 <= t <= 0x9B:
        return t - 0x91
    if 0xB7 <= t <= 0xBA:
        return t - 0xAC
    if t in (0xE0, 0xE1):
        return t - 0xD1     # 15 and 16: past the end of RoadAnimTiles
    return None


def road_frame(rom, piece, level, frame):
    """RoadAnimTiles entry for a piece at traffic level 0 (5-10) or 1 (11-15).
    Read from the ROM rather than the table so pieces 15 and 16 read on into
    AnimTilesBE as the game does."""
    bank, addr, _ = TABLES["RoadAnimTiles"]
    e, c = rom.read(bank, addr + ((piece * 2 + level) * 8) + (frame & 3) * 2, 2)
    return e, c


def anim_override(rom, t, part, frame, x=0, y=0):
    """(ExRAM, CHR) ApplyTileAnimation gives for groups 4 and 8 (coast, $B3,
    fire), which don't depend on the simulation; None for other tiles."""
    if part == 0 and 0xBE <= t <= 0xCD:
        i = (t - 0xBE) * 4 + (frame & 1) * 2
        return tuple(rom.table("AnimTilesBE")[i:i + 2])
    if part == 0 and t in (0xB3, 0xE6):
        index = 0 if t == 0xB3 else 1
        f = (frame & 3) * 2
        if index == 0:
            f = ((x ^ y) * 2 + f) & 6
        i = index * 8 + f
        return tuple(rom.table("AnimTilesB3")[i:i + 2])
    return None


def traffic_level(ram, x, y):
    """ReadMap7962Level: None below 5, else 0 (5-10) or 1 (11-15), from the
    38x38 nibble traffic map ($7962) in a dump of $6000-$7FFF."""
    b = ram[0x7962 - 0x6000 + (y >> 1) * 19 + (x >> 2)]
    v = b & 0x0F if (x >> 1) & 1 else b >> 4
    if v < 5:
        return None
    return 0 if v < 11 else 1


def unpowered(ram, pos):
    """IsTileUnpowered: the tile's power_bitmap ($7690) bit is clear."""
    return not ram[0x7690 - 0x6000 + (pos >> 3)] & (0x80 >> (pos & 7))


def tile_gfx(rom, t, part, frame=0, x=0, y=0, stadium=True, ram=None):
    """(ExRAM byte, CHR tile) for map tile t (an anchor tile) and part, at
    anim_frame `frame`; None if the tile has no graphics. With `ram`, a dump
    of $6000-$7FFF, roads show traffic and unpowered buildings their bolt."""
    if t < 0x90 and ram is not None and frame & 1 and part == 0 and unpowered(ram, y * MAP_W + x):
        return 0x02, 0x87
    if t in BUILDING_ANIM and (t != 0x63 or stadium):
        name, size, mask = BUILDING_ANIM[t]
        i = part * size + (frame & mask) * 2
        return tuple(rom.table(name)[i:i + 2])
    g = anim_override(rom, t, part, frame, x, y)
    if g is not None:
        return g
    if part == 0 and ram is not None and road_piece(t) is not None:
        level = traffic_level(ram, x, y)
        if level is not None:
            return road_frame(rom, road_piece(t), level, frame)
    if t >= 255:
        return None
    ptr = rom.table("TileGfxPtrLo")[t] | rom.table("TileGfxPtrHi")[t] << 8
    if ptr == 0:
        return None
    e, c = rom.read(0x0D, ptr + part * 2, 2)
    return e, c


def cell_gfx(rom, cells, pos, frame=0, stadium=True, ram=None):
    """(ExRAM byte, CHR tile) for the cell at pos, or None if it has none."""
    t, part = cells[pos], 0
    if 0x80 <= t < 0x90:
        off = rom.table("PartAnchorOffsets")[t & 0x0F] - 256
        if not 0 <= pos + off < len(cells):
            return None
        t, part = cells[pos + off], (t & 0x0F) + 1
        pos += off
    return tile_gfx(rom, t, part, frame, pos % MAP_W, pos // MAP_W, stadium, ram)


def draw_tile(rom, rows, x0, y0, gfx, palette, scale=1):
    """Draw one background tile into RGB rows at pixel (x0, y0)."""
    rgb = nespal.PALETTE
    exram, tile = gfx
    pix = tile_pixels(rom.chr, (exram & 0x3F) * PAGE + tile * 16)
    pal = exram >> 6
    colours = [rgb[palette[0] & 0x3F]] + [rgb[palette[pal * 4 + i] & 0x3F] for i in (1, 2, 3)]
    for y in range(8 * scale):
        line = [colours[c] for c in pix[y // scale] for _ in range(scale)]
        rows[y0 + y][x0:x0 + 8 * scale] = line


def render_map(rom, cells, palette, frame=0, stadium=False, ram=None):
    """RGB rows of a whole map drawn with the game's tiles and one
    background palette set, at anim_frame `frame`. Traffic and the bolts on
    unpowered buildings need the simulation's maps: they are drawn only
    with `ram`, a dump of $6000-$7FFF. The stadium moves only while
    residential demand is not negative, so it is still unless `stadium`."""
    size = MAP_W * 8
    rows = [[(255, 0, 255)] * size for _ in range(size)]
    for pos in range(len(cells)):
        g = cell_gfx(rom, cells, pos, frame, stadium, ram)
        if g is not None:
            draw_tile(rom, rows, (pos % MAP_W) * 8, (pos // MAP_W) * 8, g, palette)
    return rows


def extract_ram_city(rom, out, path, month):
    """Draw a city from a dump of PRG RAM $6000-$7FFF (8 KiB: city_map,
    power_bitmap, traffic_map), with traffic and bolts, still and animated."""
    ram = pathlib.Path(path).read_bytes()
    if len(ram) != 0x2000:
        sys.exit(f"{path}: expected an 8 KiB dump of $6000-$7FFF, got {len(ram)} bytes")
    d = out / "maps"
    d.mkdir(parents=True, exist_ok=True)
    bg, _ = palette_sets(rom)
    palette = bg[rom.table("MonthPalettes")[month]]
    stem = pathlib.Path(path).stem
    frames = [[[c + (255,) for c in row]
               for row in render_map(rom, ram[:MAP_W * MAP_W], palette, f, True, ram)]
              for f in range(ANIM_FRAMES)]
    png.write_rgba(d / f"{stem}_tiles.png", frames[0])
    png.write_apng(d / f"{stem}_anim.png", frames, *ANIM_DELAY)
    print(f"ram: {stem}_tiles.png and {stem}_anim.png in {d}")


# ---------------------------------------------------------------- tile animations

def part_positions(rom, parts):
    """(dx, dy) of each part from the anchor: part p sits where its $80+p-1
    tile's PartAnchorOffsets entry points back to the anchor from."""
    pos = [(0, 0)]
    for p in range(1, parts):
        back = 256 - rom.table("PartAnchorOffsets")[p - 1]
        pos.append((back % MAP_W, back // MAP_W))
    return pos


def animation_entries(rom):
    """[(description, width, height, frames, fn(frame) -> {(x, y): gfx})]
    for every animated tile, as the sheet lays them out."""
    entries = []
    for t, (name, size, mask) in sorted(BUILDING_ANIM.items()):
        parts = len(rom.table(name)) // size
        pos = part_positions(rom, parts)
        w = max(dx for dx, _ in pos) + 1
        h = max(dy for _, dy in pos) + 1
        note = " (only while residential demand is not negative)" if t == 0x63 else ""
        entries.append((f"tile ${t:02X}, {w}x{h} building, {name}{note}", w, h, mask + 1,
                        lambda f, t=t, pos=pos: {p: tile_gfx(rom, t, i, f)
                                                 for i, p in enumerate(pos)}))
    for level, band in ((0, "5-10"), (1, "11-15")):
        entries.append((f"roads $91-$9B, crossings $B7-$BA and $E0/$E1, traffic {band}"
                        " (RoadAnimTiles; $E0/$E1 read past its end)", 17, 1, 4,
                        lambda f, level=level: {(p, 0): road_frame(rom, p, level, f)
                                                for p in range(17)}))
    entries.append(("coast $BE-$CD (AnimTilesBE)", 16, 1, 2,
                    lambda f: {(i, 0): anim_override(rom, 0xBE + i, 0, f) for i in range(16)}))
    entries.append(("tile $B3 (each cell starts at frame (x xor y) & 3) and fire $E6"
                    " (AnimTilesB3)", 2, 1, 4,
                    lambda f: {(0, 0): anim_override(rom, 0xB3, 0, f),
                               (1, 0): anim_override(rom, 0xE6, 0, f)}))
    entries.append(("unpowered building: tile $87 of page $02 over the anchor on odd steps",
                    1, 1, 2, lambda f: {(0, 0): (0x02, 0x87)} if f & 1 else {}))
    return entries


def extract_animations(rom, out):
    d = out / "animations"
    d.mkdir(parents=True, exist_ok=True)
    bg, _ = palette_sets(rom)
    jan = bg[rom.table("MonthPalettes")[0]]
    scale, gap, back = 2, 8, (40, 40, 40)
    entries = animation_entries(rom)
    tile = 8 * scale
    width = gap + max(e[1] for e in entries) * tile * ANIM_FRAMES + gap * (ANIM_FRAMES + 1)
    height = gap + sum(e[2] * tile + gap for e in entries)

    def sheet(frame_of):
        rows = [[back] * width for _ in range(height)]
        y = gap
        for _, w, h, n, fn in entries:
            for col, f in frame_of(n):
                x = gap + col * (w * tile + gap)
                for (cx, cy), g in fn(f).items():
                    if g is not None:
                        draw_tile(rom, rows, x + cx * tile, y + cy * tile, g, jan, scale)
            y += h * tile + gap
        return [[c + (255,) for c in row] for row in rows]

    # Every frame side by side, and one copy of each animating
    png.write_rgba(d / "tile_animations.png", sheet(lambda n: [(f, f) for f in range(n)]))
    png.write_apng(d / "tile_animations_anim.png",
                   [sheet(lambda n, s=s: [(0, s % n)]) for s in range(ANIM_FRAMES)], *ANIM_DELAY)
    lines = [f"row {i}: {e[0]}, {e[3]} frames" for i, e in enumerate(entries)]
    (d / "tile_animations.txt").write_text(
        "Rows of tile_animations.png (frames left to right) and tile_animations_anim.png,\n"
        "drawn with January's palette set; one step every 32 video frames at speeds 1-2.\n\n"
        + "\n".join(lines) + "\n")
    print(f"animations: {len(entries)} rows")


def extract_maps(rom, out):
    d = out / "maps"
    d.mkdir(parents=True, exist_ok=True)
    lines = []
    for n in range(9):
        cells, start, used = decode_map(rom, n)
        name = city_name(rom, n)
        (d / f"map_{n}_{name.lower().replace(' ', '_')}.bin").write_bytes(cells)
        pixels = []
        for y in range(MAP_W):
            row = [schematic_colour(cells[y * MAP_W + x]) + (255,) for x in range(MAP_W)]
            pixels += [[c for c in row for _ in range(4)]] * 4
        png.write_rgba(d / f"map_{n}_{name.lower().replace(' ', '_')}.png", pixels)
        # As the game draws it, in January's colours (MonthPalettes[0])
        bg, _ = palette_sets(rom)
        jan = bg[rom.table("MonthPalettes")[0]]
        rows = render_map(rom, cells, jan)
        png.write_rgba(d / f"map_{n}_{name.lower().replace(' ', '_')}_tiles.png",
                       [[c + (255,) for c in row] for row in rows])
        frames = [[[c + (255,) for c in row] for row in render_map(rom, cells, jan, f)]
                  for f in range(ANIM_FRAMES)]
        png.write_apng(d / f"map_{n}_{name.lower().replace(' ', '_')}_anim.png", frames, *ANIM_DELAY)
        filled = sum(1 for c in cells if c != EMPTY)
        lines.append(f"map {n} {name}: CHR ${start:05X}, {used} packed bytes, "
                     f"{filled} of {len(cells)} cells set")
    (d / "maps.txt").write_text("\n".join(lines) + "\n")
    print("maps: " + "; ".join(lines))


# ---------------------------------------------------------------- movers

# The moving objects (bank $05) have their own frame lists: MoverFrameTablePtrs
# points at one list of piece-list pointers per mover, in the same 4-byte piece
# format as the metasprites. DrawMoverMetasprite draws them with the city's
# sprite palette (set 0) and these CHR banks, all set by bank $05's code:
#   slots 0-1  $34 $35, as on the city screen
#   slots 2-3  EraChrBanks by year (SetEraChrBanks): one image per era
#   mover 4    slot 1 from Mover4ChrBanks/Alt/TurnChrBanks, see mover4_banks()
#   mover 5    slot 1 = $4C (MoverBit5)
# Mover 2 (the boat) draws frames 8-15 before 1950 and 0-7 from 1950 on, so
# each of its frames is drawn only in the eras that use it.
MOVER_NAMES = ("helicopter", "plane", "boat", "train", "monster", "tornado")
ERA_NAMES = ("1900", "1950", "2000", "2050")


def mover_tables(rom):
    """[(table address, [piece-list pointer per frame])] for movers 0-5."""
    w = lambda a: rom.read(0x05, a, 2)[0] | rom.read(0x05, a, 2)[1] << 8
    ptrs = rom.table("MoverFrameTablePtrs")
    starts = [ptrs[2 * i] | ptrs[2 * i + 1] << 8 for i in range(6)]
    # The frame lists sit end to end; the last one ends where the piece lists
    # begin, which is the lowest piece-list pointer read so far.
    out = []
    for s in starts:
        end = min([x for x in starts if x > s] + [0x10000])
        frames, a = [], s
        while a < end and a < min(frames + [0x10000]):
            frames.append(w(a))
            a += 2
        out.append((s, frames))
    return out


def mover_pieces(rom, addr):
    pieces = []
    while True:
        y = rom.read(0x05, addr, 1)[0]
        if y == 0x80:
            return pieces
        tile, attr, x = rom.read(0x05, addr + 1, 3)
        pieces.append((y - 256 if y >= 128 else y, tile, attr, x - 256 if x >= 128 else x))
        addr += 4


def mover4_banks(rom, frames):
    """CHR slot 1 for each monster frame, following SetMover4Chr and
    SetMover4TurnChr: script d (Mover4FramePtrs, 0-3 normal, 4-7 when $06CA is
    set) uses Mover4ChrBanks[d & 3], except at script position $20, which uses
    Mover4ChrBanksAlt; turn frames $14+i use Mover4TurnChrBanks[i]. A frame no
    script reaches takes the bank of a reached frame with the same pieces."""
    normal, alt = rom.table("Mover4ChrBanks"), rom.table("Mover4ChrBanksAlt")
    turn = rom.table("Mover4TurnChrBanks")
    fp = rom.table("Mover4FramePtrs")
    starts = [fp[2 * i] << 8 | fp[2 * i + 1] for i in range(8)]
    ends = starts[1:] + [starts[-1] + 32]
    bank = {}
    for d, (s, e) in enumerate(zip(starts, ends)):
        for pos, f in enumerate(rom.read(0x05, s, e - s)):
            bank.setdefault(f, alt[d & 3] if pos == 0x20 and d < 4 else normal[d & 3])
    for i, b in enumerate(turn):
        bank.setdefault(0x14 + i, b)
    for f in range(len(frames)):
        if f not in bank:
            same = [g for g in bank if frames[g] == frames[f]]
            if same:
                bank[f] = bank[same[0]]
    return bank


def extract_movers(rom, out):
    d = out / "movers"
    d.mkdir(parents=True, exist_ok=True)
    _, sp_sets = palette_sets(rom)
    palette16 = sp_sets[0]
    eras = rom.table("EraChrBanks")
    tables = mover_tables(rom)
    lines = ["# mover frame  data   chr banks   pieces (y, tile, attributes, x)"]
    count = 0
    for m, (table, frames) in enumerate(tables):
        m4 = mover4_banks(rom, frames) if m == 4 else {}
        for f, addr in enumerate(frames):
            pieces = mover_pieces(rom, addr)
            slots = {t >> 6 for _, t, _, _ in pieces}
            if m == 4:
                variants = [("", (0x34, m4.get(f, 0x35), eras[0], eras[0] + 1))]
            elif m == 5:
                variants = [("", (0x34, 0x4C, eras[0], eras[0] + 1))]
            elif slots & {2, 3}:
                variants = [(f"_{n}", (0x34, 0x35, e, e + 1)) for n, e in zip(ERA_NAMES, eras)]
                if m == 2:
                    variants = variants[:1] if f >= 8 else variants[1:]
            else:
                variants = [("", (0x34, 0x35, eras[0], eras[0] + 1))]
            for suffix, banks in variants:
                if pieces:
                    pixels, _ = render_metasprite(rom, pieces, banks, palette16)
                    png.write_rgba(d / f"{MOVER_NAMES[m]}_{f:02X}{suffix}.png", pixels)
                    count += 1
                desc = " ".join(f"({y:+d},{t:02X},{a:02X},{x:+d})" for y, t, a, x in pieces)
                lines.append(f"{m} {f:02X}{suffix:5s}  $05:{addr:04X}  "
                             + " ".join(f"{b:02X}" for b in banks) + f"  {desc}")
    (d / "movers.txt").write_text("\n".join(lines) + "\n")
    print(f"movers: {count} images ({', '.join(f'{n} {len(t[1])}' for n, t in zip(MOVER_NAMES, tables))} frames)")


# ---------------------------------------------------------------- label check

def check_labels(path):
    labels = {}
    for line in pathlib.Path(path).read_text().splitlines():
        m = re.match(r"al 00([0-9A-F]{4}) \.(\w+)$", line)
        if m:
            labels.setdefault(m.group(2), set()).add(int(m.group(1), 16))
    bad = [f"{n}: rom.py says ${a:04X}, labels say "
           + ", ".join(f"${x:04X}" for x in sorted(labels.get(n, ())))
           for n, (_, a, _) in TABLES.items() if a not in labels.get(n, ())]
    if bad:
        sys.exit("asset table addresses are out of date:\n  " + "\n  ".join(bad))
    print(f"asset table addresses match {path}")


EXTRACTORS = {"chr": extract_chr, "palettes": extract_palettes,
              "metasprites": extract_metasprites, "movers": extract_movers,
              "samples": extract_samples,
              "maps": extract_maps, "animations": extract_animations}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--rom", default=None, help="base ROM (default baserom/simcity.nes)")
    ap.add_argument("--out", default=str(ROOT / "assets"), type=pathlib.Path)
    ap.add_argument("--check-labels", metavar="LBL")
    ap.add_argument("--ram", metavar="DUMP",
                    help="draw the city in an 8 KiB dump of $6000-$7FFF instead")
    ap.add_argument("--month", type=int, default=0, choices=range(12),
                    help="month whose palette --ram uses (0 = January)")
    ap.add_argument("what", nargs="*", help="any of: " + ", ".join(EXTRACTORS))
    args = ap.parse_args()
    for w in args.what:
        if w not in EXTRACTORS:
            ap.error(f"unknown asset kind {w!r}")
    if args.check_labels:
        check_labels(args.check_labels)
        return
    rom = Rom(args.rom) if args.rom else Rom()
    if args.ram:
        extract_ram_city(rom, args.out, args.ram, args.month)
        return
    for name in args.what or EXTRACTORS:
        EXTRACTORS[name](rom, args.out)


if __name__ == "__main__":
    main()
