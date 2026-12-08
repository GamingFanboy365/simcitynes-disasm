; PRG bank $0F (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK0F"
    ROMDATA $1E000, $2000
