; PRG bank $06 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK06"
    ROMDATA $0C000, $2000
