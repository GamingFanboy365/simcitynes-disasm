; baserom.inc - pull bytes straight out of the original ROM image.
;
; Every byte of the game that has not been disassembled yet is pulled in
; with one of these macros. tools/progress.py finds ROMDATA lines to work
; out how much of PRG is still raw, so keep both arguments as plain hex
; literals ($xxxx), one macro per line.

.ifndef BASEROM_INC
BASEROM_INC = 1

BASEROM_HEADER_SIZE = $10
BASEROM_PRG_SIZE    = $20000

; ROMDATA prg_offset, size
;   prg_offset: offset into PRG ROM (0 = first byte after the iNES header)
.macro ROMDATA prg_offset, size
    .incbin "baserom/simcity.nes", BASEROM_HEADER_SIZE + (prg_offset), (size)
.endmacro

; CHRDATA chr_offset, size
;   chr_offset: offset into CHR ROM
.macro CHRDATA chr_offset, size
    .incbin "baserom/simcity.nes", BASEROM_HEADER_SIZE + BASEROM_PRG_SIZE + (chr_offset), (size)
.endmacro

.endif
