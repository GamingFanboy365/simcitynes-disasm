; iNES header. See docs/rom-layout.md.

.segment "HEADER"
    .byte "NES", $1A
    .byte $08           ; PRG ROM: 8 x 16 KiB = 128 KiB
    .byte $10           ; CHR ROM: 16 x 8 KiB = 128 KiB
    .byte $53           ; mapper 5 (low nibble), battery-backed PRG RAM, vertical mirroring
    .byte $00           ; mapper high nibble = 0
    .byte $00, $00, $00, $00, $00, $00, $00, $00
