# Bank $08: metasprites

Bank `$08` holds only data. `DrawMetaspriteClip` (bank `$0F`) maps it at
`$8000` itself, so nothing else needs to. The source is
[`src/bank08.s`](../src/bank08.s), written by
[`tools/gen_data_banks.py`](../tools/gen_data_banks.py).

Everything here is **Verified**.

## Format

A metasprite is a list of sprites, four bytes each, ended by a `$80` byte:

| Byte | Meaning |
|------|---------|
| 0 | Y offset, added to `$4C` |
| 1 | Tile |
| 2 | Attributes |
| 3 | X offset, added to `$4B`; sprites that land outside X `$38`–`$F7` are hidden |

`MetaspritePtrLo`/`MetaspritePtrHi` in bank `$0F` (169 entries) give each
metasprite's start. 96 of them point into this bank, at 94 different
addresses (entries `$7B`, `$7C` and `$7D` share one). The 94 metasprites
are packed end to end from `$8000` to `$9F55`. Labels in the source are named
after the first pointer entry that uses them.

Of the other pointer entries, 38 point into bank `$0F`, 27 into `$A000`–`$BFFF`,
and 8 (`$0F` and `$89`–`$8F`) are `$0000`.

## Leftover bytes

`Bank08Leftover` (`$9F56`–`$9FFF`, 170 bytes): no pointer reaches it, and 90
of the bytes are `$FF`.
