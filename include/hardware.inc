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
SQ1_VOL            = $4000
SQ1_SWEEP          = $4001
SQ1_LO             = $4002
SQ1_HI             = $4003
SQ2_VOL            = $4004
SQ2_SWEEP          = $4005
SQ2_LO             = $4006
SQ2_HI             = $4007
TRI_LINEAR         = $4008
TRI_LO             = $400A
TRI_HI             = $400B
NOISE_VOL          = $400C
NOISE_LO           = $400E
NOISE_HI           = $400F
DMC_FREQ           = $4010
DMC_RAW            = $4011
DMC_START          = $4012      ; sample address = $C000 + value * 64
DMC_LEN            = $4013      ; sample length = value * 16 + 1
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
