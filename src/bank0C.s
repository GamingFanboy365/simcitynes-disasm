; PRG bank $0C (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK0C"
    ROMDATA $18000, $2000
