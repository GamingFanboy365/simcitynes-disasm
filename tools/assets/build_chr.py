#!/usr/bin/env python3
"""Build CHR ROM from the extracted pages: assets/chr/chr_XX.png + scenario_maps.bin.

    tools/assets/build_chr.py [--assets DIR] OUT

Each page is a 128x128 image of 256 tiles. Pixels are read as one of the four
greys extract.py writes (black, dark grey, light grey, white = colours 0-3);
other colours are matched to the nearest grey by brightness, so a page saved
again by an image editor still works.
"""

import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from rom import ROOT, CHR_SIZE, CHR_GFX_END  # noqa: E402

PAGE = 0x1000


def grey_level(rgb):
    r, g, b = rgb[:3]
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    return min(3, max(0, round(lum / 85)))


def page_bytes(path):
    width, height, rows, palette = png.read(path)
    if (width, height) != (128, 128):
        sys.exit(f"{path}: must be 128x128 pixels, not {width}x{height}")
    if palette is not None:
        levels = [grey_level(c) for c in palette]
        rows = [[levels[i] for i in row] for row in rows]
    else:
        rows = [[grey_level(px) for px in row] for row in rows]
    out = bytearray()
    for t in range(256):
        tx, ty = (t % 16) * 8, (t // 16) * 8
        lo, hi = bytearray(8), bytearray(8)
        for y in range(8):
            for x in range(8):
                c = rows[ty + y][tx + x]
                lo[y] |= (c & 1) << (7 - x)
                hi[y] |= (c >> 1) << (7 - x)
        out += lo + hi
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--assets", default=str(ROOT / "assets"), type=pathlib.Path)
    ap.add_argument("out", type=pathlib.Path)
    args = ap.parse_args()
    d = args.assets / "chr"
    chr_ = bytearray()
    for page in range(CHR_GFX_END // PAGE):
        chr_ += page_bytes(d / f"chr_{page:02X}.png")
    chr_ += (d / "scenario_maps.bin").read_bytes()
    if len(chr_) != CHR_SIZE:
        sys.exit(f"CHR ROM came out {len(chr_)} bytes, expected {CHR_SIZE}")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_bytes(chr_)


if __name__ == "__main__":
    main()
