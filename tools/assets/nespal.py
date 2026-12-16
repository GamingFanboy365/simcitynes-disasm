"""The NES master palette (64 colours), generated rather than copied.

The method follows the NTSC video description on the NESdev wiki
(https://www.nesdev.org/wiki/NTSC_video): each colour is a square wave
between two voltage levels, 12 phases long; the wave is decoded as YUV and
converted to RGB. Emphasis bits are not modelled (the game never sets them).
No palette table from another project is used.
"""

import math

# Terminated voltage levels for luma levels 0-3, low and high side of the wave.
LOW = (0.228, 0.312, 0.552, 0.880)
HIGH = (0.616, 0.840, 1.100, 1.100)
BLACK, WHITE = 0.312, 1.100


def _signal(color, level, phase):
    if color > 13:
        level = 1
    low, high = LOW[level], HIGH[level]
    if color == 0:
        low = high
    if color > 12:
        high = low
    return high if (color + phase) % 12 < 6 else low


def colour(index):
    """RGB tuple for NES colour index 0-63."""
    color, level = index & 0x0F, (index >> 4) & 3
    y = u = v = 0.0
    for p in range(12):
        s = (_signal(color, level, p) - BLACK) / (WHITE - BLACK)
        y += s
        u += s * math.sin(math.pi * (p + 3 - 0.5) / 6) * 2
        v += s * math.cos(math.pi * (p + 3 - 0.5) / 6) * 2
    y, u, v = y / 12, u / 12, v / 12
    rgb = (y + 1.139883 * v, y - 0.394642 * u - 0.580622 * v, y + 2.032062 * u)
    return tuple(max(0, min(255, round(255 * c))) for c in rgb)


PALETTE = [colour(i) for i in range(64)]
