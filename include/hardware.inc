; hardware.inc - NES and MMC5 registers.
;
; Register meanings: https://www.nesdev.org/wiki/PPU_registers,
; https://www.nesdev.org/wiki/APU, https://www.nesdev.org/wiki/MMC5

.ifndef HARDWARE_INC
HARDWARE_INC = 1

; ---- PPU -----------------------------------------------------------------
PPUCTRL            = $2000
PPUMASK            = $2001
PPUSTATUS          = $2002
OAMADDR            = $2003
OAMDATA            = $2004
PPUSCROLL          = $2005
PPUADDR            = $2006
PPUDATA            = $2007

; ---- APU and I/O ---------------------------------------------------------
OAMDMA             = $4014
APUSTATUS          = $4015
JOY1               = $4016
JOY2_FRAMECTR      = $4017      ; read: controller 2, write: APU frame counter

; ---- MMC5 ----------------------------------------------------------------
MMC5_PCM_MODE      = $5010
MMC5_PRG_MODE      = $5100      ; 3 = four 8 KiB windows
MMC5_CHR_MODE      = $5101
MMC5_RAM_PROTECT1  = $5102      ; write $02 here and $01 to PROTECT2 to allow PRG RAM writes
MMC5_RAM_PROTECT2  = $5103
MMC5_EXRAM_MODE    = $5104
MMC5_NT_MAPPING    = $5105
MMC5_FILL_TILE     = $5106
MMC5_FILL_COLOR    = $5107
MMC5_PRG_RAM_BANK  = $5113      ; PRG RAM at $6000
MMC5_PRG_BANK_8000 = $5114      ; bit 7 set = ROM
MMC5_PRG_BANK_A000 = $5115
MMC5_PRG_BANK_C000 = $5116
MMC5_PRG_BANK_E000 = $5117
MMC5_CHR_BANK0     = $5120
MMC5_CHR_BANK1     = $5121
MMC5_CHR_BANK2     = $5122
MMC5_CHR_BANK3     = $5123
MMC5_CHR_BANK4     = $5124
MMC5_CHR_BANK5     = $5125
MMC5_CHR_BANK6     = $5126
MMC5_CHR_BANK7     = $5127
MMC5_SPLIT_MODE    = $5200
MMC5_SPLIT_SCROLL  = $5201
MMC5_SPLIT_BANK    = $5202
MMC5_IRQ_SCANLINE  = $5203
MMC5_IRQ_STATUS    = $5204      ; write: bit 7 enables the scanline IRQ; read: bit 6 = in frame
MMC5_MUL_A         = $5205      ; write two factors, read back the 16-bit product
MMC5_MUL_B         = $5206
MMC5_EXRAM         = $5C00

.endif
