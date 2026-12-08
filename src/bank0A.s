; PRG bank $0A (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK0A"
    ROMDATA $14000, $2000
