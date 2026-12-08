; PRG bank $02 (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK02"
    ROMDATA $04000, $2000
