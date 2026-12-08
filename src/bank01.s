; PRG bank $01 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK01"
    ROMDATA $02000, $2000
