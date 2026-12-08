; PRG bank $04 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK04"
    ROMDATA $08000, $2000
