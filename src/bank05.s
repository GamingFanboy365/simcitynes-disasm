; PRG bank $05 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK05"
    ROMDATA $0A000, $2000
