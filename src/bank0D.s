; PRG bank $0D (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK0D"
    ROMDATA $1A000, $2000
