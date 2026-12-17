# Bank $0E: DMC samples

Bank `$0E` holds only data. `Reset` maps it at `$C000` and it never changes.
No code anywhere refers to `$C000`–`$DFFF`; the only reader is the APU's
delta-modulation channel (DMC), which fetches sample bytes by itself. The
source is [`src/bank0E.s`](../src/bank0E.s), written by
[`tools/gen_data_banks.py`](../tools/gen_data_banks.py).

Everything here is **Verified**.

## Samples

A DMC sample starts at `$C000 + DMC_START × 64` and is `DMC_LEN × 16 + 1`
bytes long.

| Label | Range | Played by |
|-------|-------|-----------|
| `SampleTraffic` | `$C000`–`$CFF0` (4,081 bytes) | `$F2` bit 1, sound effect in bank `$0A` (`$9959`). Requested by the simulation bank (`$0B`, `$B93A`) together with advisor message `$18`. |
| `SampleMonster` | `$D000`–`$DDF0` (3,569 bytes) | `$F2` bit 0, sound effect in bank `$0A` (`$998F`). Requested by bank `$05` (`$86C1`). |
| `DrumSample` | `$DE00`–`$DE80` (129 bytes) | The music driver's drum (bank `$00`, `$A355` plays the first 49 bytes, `$A366` all 129) |

`SampleTraffic`'s last kilobyte (`$CC00` on) is all `$FF`. The DMC plays it,
but a run of `$FF` only pushes the output level up to its limit.

## Bytes that are never played

- `$CFF1`–`$CFFF` and `$DDF1`–`$DDFF`: between the end of one sample and the
  next sample start. The second range isn't `$FF` filler, so the sample there
  may once have been longer.
- `Bank0ELeftover` (`$DE81`–`$DFFF`, 383 bytes).
