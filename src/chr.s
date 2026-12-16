; CHR ROM (graphics), 128 KiB.
;
; Built from assets/chr/: 26 PNG pages of tiles plus the packed scenario maps
; (tools/assets/build_chr.py). Those files are extracted from the base ROM by
; tools/assets/extract.py and are not committed; see docs/assets.md.

.segment "CHR"
    .incbin "build/chr.bin"
