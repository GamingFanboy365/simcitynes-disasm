"""Minimal PNG reading and writing with the Python standard library only.

Writes 8-bit indexed (palette) images, 8-bit RGBA images and animated
RGBA images (APNG). Reads any non-interlaced PNG with bit depth 8, plus
palette and greyscale images at bit depth 1, 2 or 4: enough for files
written here and for files saved again by ordinary image editors.
"""

import struct
import zlib

SIGNATURE = b"\x89PNG\r\n\x1a\n"


def _chunk(kind, data):
    body = kind + data
    return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)


def _write(path, width, height, color_type, rows, extra=b""):
    raw = b"".join(b"\x00" + bytes(row) for row in rows)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, color_type, 0, 0, 0)
    with open(path, "wb") as f:
        f.write(SIGNATURE + _chunk(b"IHDR", ihdr) + extra
                + _chunk(b"IDAT", zlib.compress(raw, 9)) + _chunk(b"IEND", b""))


def write_indexed(path, pixels, palette, transparent=None):
    """pixels: list of rows of palette indexes. palette: list of (r, g, b).
    transparent: optional palette index to mark fully transparent."""
    plte = _chunk(b"PLTE", b"".join(bytes(c) for c in palette))
    if transparent is not None:
        alpha = [255] * len(palette)
        alpha[transparent] = 0
        plte += _chunk(b"tRNS", bytes(alpha))
    _write(path, len(pixels[0]), len(pixels), 3, pixels, plte)


def write_rgba(path, pixels):
    """pixels: list of rows of (r, g, b, a)."""
    rows = [[v for px in row for v in px] for row in pixels]
    _write(path, len(pixels[0]), len(pixels), 6, rows)


def write_apng(path, frames, delay_num, delay_den):
    """Animated PNG: frames is a list of RGBA images (rows of (r, g, b, a)),
    all the same size; each is shown for delay_num / delay_den seconds and
    the animation loops. Viewers without APNG support show the first frame."""
    width, height = len(frames[0][0]), len(frames[0])
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    out = [SIGNATURE, _chunk(b"IHDR", ihdr),
           _chunk(b"acTL", struct.pack(">II", len(frames), 0))]
    seq = 0
    for n, pixels in enumerate(frames):
        raw = b"".join(b"\x00" + bytes(v for px in row for v in px) for row in pixels)
        data = zlib.compress(raw, 9)
        # fcTL: sequence, size, offset 0,0, delay, dispose none, blend source
        out.append(_chunk(b"fcTL", struct.pack(">IIIIIHHBB", seq, width, height, 0, 0,
                                               delay_num, delay_den, 0, 0)))
        seq += 1
        if n == 0:
            out.append(_chunk(b"IDAT", data))
        else:
            out.append(_chunk(b"fdAT", struct.pack(">I", seq) + data))
            seq += 1
    out.append(_chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(b"".join(out))


def _unfilter(data, width, height, bpp, stride):
    out, prev, pos = [], bytearray(stride), 0
    for _ in range(height):
        ftype = data[pos]
        line = bytearray(data[pos + 1:pos + 1 + stride])
        pos += 1 + stride
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if ftype == 1:
                line[i] = (line[i] + a) & 0xFF
            elif ftype == 2:
                line[i] = (line[i] + b) & 0xFF
            elif ftype == 3:
                line[i] = (line[i] + ((a + b) >> 1)) & 0xFF
            elif ftype == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pred = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[i] = (line[i] + pred) & 0xFF
            elif ftype != 0:
                raise ValueError(f"bad PNG filter type {ftype}")
        out.append(line)
        prev = line
    return out


def read(path):
    """Return (width, height, rows, palette). For palette images rows hold
    indexes and palette is a list of (r, g, b); otherwise rows hold (r, g, b, a)
    tuples and palette is None."""
    data = open(path, "rb").read()
    if not data.startswith(SIGNATURE):
        raise ValueError(f"{path}: not a PNG file")
    pos, idat, palette, trns = len(SIGNATURE), b"", None, None
    while pos < len(data):
        length, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if kind == b"IHDR":
            width, height, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
        elif kind == b"PLTE":
            palette = [tuple(body[i:i + 3]) for i in range(0, len(body), 3)]
        elif kind == b"tRNS":
            trns = body
        elif kind == b"IDAT":
            idat += body
        elif kind == b"IEND":
            break
    if interlace:
        raise ValueError(f"{path}: interlaced PNGs are not supported")
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]
    if depth != 8 and not (ctype in (0, 3) and depth in (1, 2, 4)):
        raise ValueError(f"{path}: unsupported bit depth {depth} for colour type {ctype}")
    bits = depth * channels
    stride = (width * bits + 7) // 8
    lines = _unfilter(zlib.decompress(idat), width, height, max(1, bits // 8), stride)
    rows = []
    for line in lines:
        if depth < 8:
            per = 8 // depth
            mask = (1 << depth) - 1
            vals = [(line[x // per] >> (8 - depth * (x % per + 1))) & mask for x in range(width)]
        else:
            vals = list(line)
        if ctype == 3:
            rows.append(vals[:width])
        elif ctype == 0:
            scale = 255 // ((1 << depth) - 1)
            rows.append([(v * scale,) * 3 + (255,) for v in vals[:width]])
        elif ctype == 4:
            rows.append([(vals[i],) * 3 + (vals[i + 1],) for i in range(0, width * 2, 2)])
        elif ctype == 2:
            rows.append([tuple(vals[i:i + 3]) + (255,) for i in range(0, width * 3, 3)])
        else:
            rows.append([tuple(vals[i:i + 4]) for i in range(0, width * 4, 4)])
    if ctype != 3:
        palette = None
    return width, height, rows, palette
