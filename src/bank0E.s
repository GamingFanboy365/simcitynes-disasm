; PRG bank $0E (8 KiB). See docs/rom-layout.md for its CPU window.

.include "baserom.inc"

.segment "BANK0E"
    ROMDATA $1C000, $2000
