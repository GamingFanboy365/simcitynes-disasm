; PRG bank $07 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK07"
    ROMDATA $0E000, $2000
