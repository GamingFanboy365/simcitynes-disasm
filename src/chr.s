; CHR ROM (graphics), 128 KiB. Kept as binary for now.

.include "baserom.inc"

.segment "CHR"
    CHRDATA $00000, $20000
