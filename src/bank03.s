; PRG bank $03 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK03"
    ROMDATA $06000, $2000
