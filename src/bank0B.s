; PRG bank $0B (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK0B"
    ROMDATA $16000, $2000
