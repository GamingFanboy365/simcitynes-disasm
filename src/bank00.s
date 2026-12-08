; PRG bank $00 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK00"
    ROMDATA $00000, $2000
