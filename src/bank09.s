; PRG bank $09 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK09"
    ROMDATA $12000, $2000
