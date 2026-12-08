; PRG bank $08 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK08"
    ROMDATA $10000, $2000
