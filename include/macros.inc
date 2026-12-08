; macros.inc - shared macros.

.ifndef MACROS_INC
MACROS_INC = 1

; farcall target, bank8000, bankA000
;   Calls 'target' with the given banks mapped at $8000 and $A000, then puts
;   the previous banks back. A, X and Y are passed through both ways.
;   The bank values are written to the MMC5 registers as-is (bit 7 = ROM).
.macro farcall target, bank8000, bankA000
    jsr FarCall
    .byte bank8000, bankA000
    .word target
.endmacro

; farcall_xy target, bank8000, bankA000
;   Same as farcall, using the FarCallXY routine.
.macro farcall_xy target, bank8000, bankA000
    jsr FarCallXY
    .byte bank8000, bankA000
    .word target
.endmacro

.endif
