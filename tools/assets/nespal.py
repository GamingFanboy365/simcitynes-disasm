"""The NES master palette (64 colours), generated rather than copied.

The method follows the NTSC video description on the NESdev wiki
(https://www.nesdev.org/wiki/NTSC_video): each colour is a square wave
between two voltage levels, 12 phases long; the wave is decoded as YUV and
converted to RGB. Emphasis bits are not modelled (the game never sets them),
nor is the PPU's differential phase distortion, a small extra hue turn for
brighter rows whose size and direction the wiki gives only as estimates.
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
    """RGB tuple for NES colour index 0-63.

    The PPU holds each of the 12 levels for a whole sample period, so the
    wave is demodulated over each period, not at 12 single points: sampling
    at points alone turns every hue by half a sample (15 degrees), and $28
    comes out chartreuse instead of yellow."""
    color, level = index & 0x0F, (index >> 4) & 3
    a = math.pi / 6
    y = u = v = 0.0
    for p in range(12):
        s = (_signal(color, level, p) - BLACK) / (WHITE - BLACK)
        # Integrals of sin/cos(a * (t + 3 - 0.5)) for t from p to p + 1
        t0, t1 = a * (p + 3 - 0.5), a * (p + 1 + 3 - 0.5)
        y += s
        u += s * (math.cos(t0) - math.cos(t1)) / a * 2
        v += s * (math.sin(t1) - math.sin(t0)) / a * 2
    y, u, v = y / 12, u / 12, v / 12
    rgb = (y + 1.139883 * v, y - 0.394642 * u - 0.580622 * v, y + 2.032062 * u)
    return tuple(max(0, min(255, round(255 * c))) for c in rgb)


PALETTE = [colour(i) for i in range(64)]
