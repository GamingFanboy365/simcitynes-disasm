; PRG bank $0F (8 KiB).
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Reset, MainThreadLoop, RunModeStep, BootTagText, Nmi
.export NmiScrollAndThreads, NmiReleaseBusy, NmiTail, ColorCycleTable
.export BitMasks, UpdateScroll, ApplyPpuShadows, SetupScanlineIrq
.export ArmScanlineIrq, Irq, IrqReturn, WasteTime, WasteTimeRts, WaitForNmi
.export WaitForInFrame, WaitForFlag13, StoreFlag13, ReadControllers
.export ReadJoypad, DrawMetaspriteFlip, DrawMetaspriteClip, FlushPpuQueue
.export FlushRamQueue, ResetUpdateQueues, HideUnusedSprites, HideAllSprites
.export ApplyWramWriteState, WramWriteEnable, WramWriteDisable, FarCall
.export JumpToTmp0, FarCallXY, JumpToFarcallPtr, AdvanceRamQueuePtr
.export UploadPalettes, UploadPaletteHalf, LoadPalette, FadeIn
.export DarkenPaletteBuffer, FadeInStep, BrightenTowards, FadeOut
.export FadeOutStep, RenderingOff, RenderingOn, PpuIncrementBy1
.export PpuIncrementBy32, ClearWram, ResetScroll, CopyNametableToWram
.export CopyExramToWram, InitWindowPositions, DefaultWindowPositions
.export SetDefaultChrBanks, InitThreads, SoundSuspend, SoundResume
.export UnpackToVram, UnpackStream, UnpackNextCommand, UnpackAdvance
.export UnpackVramCopy, VramCopyChunkSize, ReadVramChunk, WriteVramChunk
.export ReverseChunkBits, ReadVramChunkBackward, DrawIndicator0634
.export MetaspritePtrLo, MetaspritePtrHi, MetaspriteData, NextRandom
.export FillNametable, SetPpuIncrement, WritePpuStrings, AddYToTmp0
.export AddYToTmp2, BgPalettes, SpritePalettes, RandomBelow, Divide16
.export Multiply8x8, Multiply16x8, Multiply32x8, Multiply16x16, Unused_FFA2
.export UnknownWords_FFE0, Vectors

; Addresses in other banks
Bank05_8000 = $8000
Bank05_8CC8 = $8CC8
Bank03_ACD6 = $ACD6

; Labels other banks may use (they are auto-imported there).

.segment "BANK0F"

Reset:  sei
        cld
        ldx     #$00
        stx     PPUCTRL
        stx     PPUMASK
        inx
@LE00B:  inc     frame_counter
        lda     PPUSTATUS
        bpl     @LE00B
        dex
        bne     @LE00B
        dex
        txs
        ldx     #$04
        stx     MMC5_PRG_RAM_BANK
        ldx     #$00
        stx     APUSTATUS
        stx     ppumask_shadow
@LE023:  lda     BootTagText,x
        bmi     @LE033
        cmp     boot_tag,x
        bne     @LE030
        inx
        bne     @LE023
@LE030:  jsr     ClearWram
@LE033:  ldy     #$07
        sty     tmp0+1
        ldy     #$00
        sty     tmp0
        tya
@LE03C:  sta     (tmp0),y
        dey
        bne     @LE03C
        dec     tmp0+1
        bpl     @LE03C
        ldx     #$00
        ldy     #$04
@LE049:  lda     BootTagText,x
        sta     boot_tag,x
        inx
        dey
        bne     @LE049
@LE053:  jsr     ReadControllers
        lda     pad1_held
        and     #$F0
        cmp     #$F0
        beq     @LE053
        jsr     InitWindowPositions
        lda     #$03
        sta     MMC5_PRG_MODE
        lda     #$04
        sta     MMC5_PRG_RAM_BANK
        ldy     #$FC
        sty     bank_8000
        sty     MMC5_PRG_BANK_8000
        iny
        sty     bank_A000
        sty     MMC5_PRG_BANK_A000
        iny
        sty     MMC5_PRG_BANK_C000
        iny
        sty     MMC5_PRG_BANK_E000
        lda     #$00
        sta     $09
        lda     #$C0
        sta     JOY2_FRAMECTR
        lda     #$00
        sta     MMC5_PCM_MODE
        farcall SoundInitEntry, $00, $F0
        lda     #$80
        sta     music_request
        ldx     #$1F
        lda     #$0F
@LE09D:  sta     palette_buffer,x
        dex
        bpl     @LE09D
        lda     #$03
        sta     MMC5_CHR_MODE
        lda     #$00
        sta     MMC5_CHR_BANK7
        lda     #$02
        sta     MMC5_EXRAM_MODE
        sta     $22
        lda     #$00
        sta     $20
        sta     MMC5_SPLIT_MODE
        lda     #$00
        sta     MMC5_SPLIT_SCROLL
        sta     $21
        sta     MMC5_SPLIT_BANK
        lda     #$00
        sta     MMC5_NT_MAPPING
        lda     #$FF
        sta     MMC5_FILL_TILE
        lda     #$00
        sta     MMC5_FILL_COLOR
        lda     #$00
        sta     MMC5_IRQ_STATUS
        sta     menu_state
        jsr     HideAllSprites
        ldy     #$01
        sty     rng_state
        iny
        sty     rng_state+1
        iny
        sty     rng_state+2
        jsr     InitThreads
        ldx     #$04
        lda     #$64
@LE0F0:  sta     budget_percent,x
        dex
        bpl     @LE0F0
        jsr     WramWriteEnable
        farcall CheckSaveRam, $00, $F3
        jsr     WramWriteDisable
        lda     #$FF
        sta     main_thread_busy
        sta     $37
        lda     #$01
        sta     MMC5_EXRAM_MODE
        sta     $22
        lda     #$80
        sta     ppuctrl_shadow
        sta     PPUCTRL
        cli
; Main thread: run one step of the current mode, then wait for NMI
MainThreadLoop:
        jsr     RunModeStep
        jsr     WaitForNmi
        jmp     MainThreadLoop

RunModeStep:
        ldx     $0583
        bne     @LE13A
        lda     #$00
        sta     menu_screen
        jsr     ResetUpdateQueues
        farcall TitleScreen, $F7, $F9
        inc     $0583
        rts

@LE13A:  dex
        bne     @LE148
        jsr     ResetUpdateQueues
        farcall FrontEndLoop, $00, $F1
        rts

@LE148:  jsr     ResetUpdateQueues
        farcall InitNewGame, $00, $FA
        jsr     InitThreads
        farcall MainModeStep, $FC, $FD
        rts

; 'ISHI' + $FF; compared with boot_tag to tell a warm boot from a cold one
BootTagText:
        .byte   $49,$53,$48,$49,$FF
Nmi:    pha
        txa
        pha
        tya
        pha
        lda     nmi_busy
        beq     @LE178
        cli
        jsr     ApplyPpuShadows
        jsr     UpdateScroll
        jsr     SetupScanlineIrq
        jmp     NmiTail

@LE178:  inc     nmi_busy
        lda     bankswitch_lock
        beq     @LE196
        lda     ppumask_shadow
        and     #$18
        beq     @LE193
        lda     #$02
        sta     OAMDMA
        cli
        jsr     ApplyPpuShadows
        jsr     UpdateScroll
        jsr     SetupScanlineIrq
@LE193:  jmp     NmiReleaseBusy

@LE196:  lda     #$02
        sta     OAMDMA
        cli
        lda     palette_upload_request
        beq     @LE1B8
        jsr     UploadPalettes
        lda     #$00
        sta     palette_upload_request
        jsr     ApplyPpuShadows
        lda     window_save_request
        beq     NmiScrollAndThreads
        jsr     CopyNametableToWram
        inc     window_line
        jmp     NmiScrollAndThreads

@LE1B8:  lda     display_mode
        bne     @LE1DE
        ldx     $BE
        lda     ColorCycleTable,x
        ldy     #$11
        ldx     #$3F
        stx     PPUADDR
        sty     PPUADDR
        sta     PPUDATA
        lda     #$3F
        sta     PPUADDR
        lda     #$00
        sta     PPUADDR
        sta     PPUADDR
        sta     PPUADDR
@LE1DE:  jsr     ApplyPpuShadows
        lda     window_save_request
        beq     @LE1EA
        jsr     CopyNametableToWram
        inc     window_line
@LE1EA:  lda     ppu_queue_read
        cmp     ppu_queue_write
        beq     NmiScrollAndThreads
        jsr     FlushPpuQueue
; Rest of a normal NMI after the VRAM writes: scroll, title-screen CHR banks, IRQ setup, saves the running thread, reads the pads, then picks the next thread
NmiScrollAndThreads:  jsr     UpdateScroll
        lda     $0583
        bne     @LE213
        lda     chr_bank_copy
        sta     MMC5_CHR_BANK0
        lda     chr_bank_copy+1
        sta     MMC5_CHR_BANK1
        lda     chr_bank_copy+2
        sta     MMC5_CHR_BANK2
        lda     chr_bank_copy+3
        sta     MMC5_CHR_BANK3
@LE213:  jsr     SetupScanlineIrq
        tsx
        ldy     current_thread
        txa
        sta     thread_sp,y
        lda     bank_8000
        sta     thread_bank_8000,y
        lda     bank_A000
        sta     thread_bank_A000,y
        lda     wram_write_enabled
        sta     thread_wram_write,y
        jsr     ReadControllers
        inc     frame_counter
        inc     frame_mod8
        lda     frame_mod8
        and     #$07
        sta     frame_mod8
        inc     frame_mod16
        lda     frame_mod16
        and     #$0F
        sta     frame_mod16
        lda     #$00
        sta     oam_used
        lda     display_mode
        beq     @LE258
        lda     menu_screen
        cmp     #$01
        bne     @LE2A1
        lda     menu_item
        bne     @LE2A1
@LE258:  lda     bank_8000
        pha
        lda     bank_A000
        pha
        lda     #$F5
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        lda     #$FD
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     display_mode
        cmp     #$01
        beq     @LE284
        pha
        jsr     Bank05_8CC8
        pla
        bne     @LE27C
        jsr     DrawIndicator0634
@LE27C:  lda     movers_active
        beq     @LE284
        jsr     Bank05_8000
@LE284:  lda     display_mode
        beq     @LE28D
        lda     movers_active
        bne     @LE28D
@LE28D:  lda     $0115
        bne     @LE295
        jsr     HideUnusedSprites
@LE295:  pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
@LE2A1:  lda     $012D
        bne     @LE2D6
        lda     game_speed
        cmp     #$03
        bne     @LE2B4
        lda     #$00
        sta     $0532
        beq     @LE2D6
@LE2B4:  lda     $0532
        bne     @LE2BC
        inc     $0536
@LE2BC:  lda     $0536
        ldx     game_speed
        bne     @LE2CA
        and     #$7F
        bne     @LE2D6
        beq     @LE2CE
@LE2CA:  and     #$1F
        bne     @LE2D6
@LE2CE:  lda     #$FF
        sta     $0532
        sta     main_thread_busy
@LE2D6:  lda     $0105
        bpl     @LE2FC
        and     #$7F
        tay
        ldx     #$00
        cmp     #$08
        bcc     @LE2E5
        inx
@LE2E5:  lda     BitMasks,y
        and     sim_busy,x
        bne     @LE328
        lda     $0105
        and     #$7F
        sta     $0105
        lda     #$01
        sta     main_thread_busy
        bne     @LE324
@LE2FC:  lda     main_thread_busy
        ora     pad1_held
        bne     @LE324
        ldx     #$00
        ldy     menu_item
        cpy     #$08
        bcc     @LE30D
        inx
@LE30D:  lda     BitMasks,y
        and     sim_updated,x
        beq     @LE328
        ldy     #$00
        sty     sim_updated
        sty     sim_updated+1
        iny
        sty     $0107
        sty     main_thread_busy
@LE324:  ldx     #$00
        beq     @LE32E
@LE328:  ldx     #$00
        stx     main_thread_busy
        inx
@LE32E:  stx     current_thread
        ldy     current_thread
        lda     thread_wram_write,y
        sta     wram_write_enabled
        jsr     ApplyWramWriteState
        lda     thread_bank_8000,y
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        lda     thread_bank_A000,y
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        ldx     thread_sp,y
        txs
        lda     ppumask_shadow
        and     #$18
        beq     @LE356
        jsr     WaitForInFrame
@LE356:  jsr     FlushRamQueue
; dec nmi_busy, then NmiTail
NmiReleaseBusy:  dec     nmi_busy
; End of every NMI: sound (bank $0A/$00), the second thread's multiplier operands, bank $03 $ACD6 when due, color-cycle index $BE, soft reset, $0524/$0525 counters, frame_done
NmiTail:  lda     #$FA
        sta     MMC5_PRG_BANK_8000
        lda     #$F0
        sta     MMC5_PRG_BANK_A000
        jsr     SoundFrame
        lda     bank_8000
        sta     MMC5_PRG_BANK_8000
        lda     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     current_thread
        beq     @LE382
        lda     $05A2
        sta     MMC5_MUL_B
        lda     $05A3
        sta     MMC5_MUL_A
@LE382:  lda     quake_timer
        ora     $0531
        bne     @LE3A6
        lda     ticker_active
        beq     @LE3A6
        lda     #$F3
        sta     MMC5_PRG_BANK_A000
        lda     #$F7
        sta     MMC5_PRG_BANK_8000
        jsr     Bank03_ACD6
        lda     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     bank_8000
        sta     MMC5_PRG_BANK_8000
@LE3A6:  inc     $BE
        lda     $BE
        cmp     #$28
        bcc     @LE3B2
        lda     #$00
        sta     $BE
@LE3B2:  lda     pad1_held
        and     #$F0
        cmp     #$F0
        bne     @LE3BD
        jmp     Reset

@LE3BD:  inc     frames_in_second
        lda     frames_in_second
        cmp     #$3C
        bcc     @LE3CF
        inc     second_counter
        lda     #$00
        sta     frames_in_second
@LE3CF:  lda     #$FF
        sta     frame_done
        pla
        tay
        pla
        tax
        pla
        rti

ColorCycleTable:
        .byte   $36,$36,$36,$36,$36,$36,$26,$26
        .byte   $26,$26,$26,$26,$16,$16,$16,$16
        .byte   $16,$16,$16,$16,$06,$06,$06,$06
        .byte   $06,$06,$16,$16,$16,$16,$16,$16
        .byte   $16,$16,$26,$26,$26,$26,$26,$26
BitMasks:
        .byte   $01,$02,$04,$08,$10,$20,$40,$80
        .byte   $01,$02,$04
; Writes PPUSCROLL, including the screen shake
UpdateScroll:
        lda     $012D
        ldx     #$00
        asl     a
        bcs     @LE45A
        lda     display_mode
        cmp     #$03
        bne     @LE41F
        lda     #$00
        tax
        beq     @LE45A
@LE41F:  lda     scroll_x
        asl     a
        asl     a
        ldx     menu_request
        bne     @LE44B
        ldx     quake_timer
        beq     @LE44B
        sta     $15
        lda     frame_counter
        and     #$03
        bne     @LE438
        dec     quake_timer
@LE438:  lda     frame_counter
        and     #$0F
        cmp     #$08
        lda     $15
        bcs     @LE448
        sec
        sbc     #$02
        jmp     @LE44B

@LE448:  clc
        adc     #$02
@LE44B:  tax
        lda     scroll_y
        asl     a
        asl     a
        sec
        sbc     #$38
        bcs     @LE457
        adc     #$F0
@LE457:  ldy     PPUSTATUS
@LE45A:  stx     PPUSCROLL
        sta     PPUSCROLL
        rts

; Copies ppuctrl_shadow/ppumask_shadow to the PPU
ApplyPpuShadows:
        lda     ppuctrl_shadow
        sta     PPUCTRL
        lda     ppumask_shadow
        sta     PPUMASK
        rts

SetupScanlineIrq:
        lda     $012D
        beq     @LE478
        lda     menu_screen
        and     #$FE
        bne     LE49E
@LE478:  lda     display_mode
        bne     @LE48B
        lda     #$00
        sta     $14
        lda     #$1E
        sta     MMC5_IRQ_SCANLINE
        lda     #$80
        sta     MMC5_IRQ_STATUS
        rts

@LE48B:  cmp     #$03
        beq     LE49E
        lda     #$02
        sta     $14
        lda     #$DE
        sta     MMC5_IRQ_SCANLINE
ArmScanlineIrq:
        lda     #$80
        sta     MMC5_IRQ_STATUS
        rts

LE49E:  lda     #$00
        sta     MMC5_IRQ_STATUS
        rts

; MMC5 scanline IRQ: status-bar split
Irq:    pha
        txa
        pha
        tya
        pha
        lda     MMC5_IRQ_STATUS
        lda     $14
        beq     LE4BE
        cmp     #$01
        beq     LE4E4
        cmp     #$02
        beq     LE4FB
; Restores Y, X, A and does RTI
IrqReturn:  pla
        tay
        pla
        tax
        pla
        rti

LE4BE:  jsr     WasteTime
        jsr     WasteTime
        lda     ticker_scroll_x
        ldx     #$00
        sta     PPUSCROLL
        stx     PPUSCROLL
        lda     #$01
        sta     $14
        lda     #$26
        sta     MMC5_IRQ_SCANLINE
        lda     #$80
        sta     MMC5_IRQ_STATUS
        jmp     IrqReturn

; JSR here burns 24 cycles
WasteTime:
        jsr     WasteTimeRts
; Just RTS; WasteTime JSRs here to burn 12 more cycles
WasteTimeRts:  rts

LE4E4:  jsr     WasteTime
        jsr     UpdateScroll
        lda     #$02
        sta     $14
        lda     #$DE
        sta     MMC5_IRQ_SCANLINE
        lda     #$80
        sta     MMC5_IRQ_STATUS
        jmp     IrqReturn

LE4FB:  lda     #$00
        sta     MMC5_IRQ_STATUS
        lda     APUSTATUS
        and     #$10
        bne     @LE50A
        nop
        cmp     ppuctrl_shadow
@LE50A:  ldx     #$15
@LE50C:  dex
        nop
        bne     @LE50C
        lda     ppumask_shadow
        and     #$F7
        sta     PPUMASK
        lda     window_save_request
        beq     @LE51E
        jsr     CopyExramToWram
@LE51E:  jmp     IrqReturn

WaitForNmi:
        lda     #$00
        sta     frame_done
@LE525:  lda     frame_done
        beq     @LE525
        rts

; Spins until MMC5_IRQ_STATUS reports in-frame
WaitForInFrame:
        lda     MMC5_IRQ_STATUS
        and     #$40
        beq     WaitForInFrame
        rts

; Not called from anywhere found so far
WaitForFlag13:
        lda     $13
        beq     WaitForFlag13
        lda     #$00
StoreFlag13:
        sta     $13
        rts

ReadControllers:
        lda     display_mode
        bne     @LE54E
        lda     $012D
        bmi     @LE54E
        lda     menu_request
        bne     @LE54E
        lda     quake_timer
        bne     @LE557
@LE54E:  ldx     $0531
        beq     @LE560
        dex
        stx     $0531
@LE557:  lda     #$00
        sta     pad1_held
        sta     pad1_pressed
        sta     pad1_repeat
        rts

@LE560:  ldx     #$01
        jsr     ReadJoypad
        sta     $15
        jsr     ReadJoypad
        cmp     $15
        bne     @LE560
        sta     pad2_held
        ldx     #$00
        lda     pad1_held
        sta     pad1_previous
        jsr     ReadJoypad
        sta     $15
@LE57B:  jsr     ReadJoypad
        cmp     $15
        beq     @LE587
        sta     $15
        jmp     @LE57B

@LE587:  tax
        bpl     @LE58E
        ldx     #$08
        bne     @LE590
@LE58E:  ldx     #$04
@LE590:  stx     $0500
        cmp     #$00
        beq     @LE5C2
        cmp     pad1_held
        beq     @LE5AE
        eor     pad1_held
        and     $15
        sta     pad1_pressed
        sta     pad1_repeat
        cmp     #$00
        beq     @LE5C8
        lda     #$08
        sta     pad1_repeat_timer
        jmp     @LE5C8

@LE5AE:  lda     #$00
        sta     pad1_pressed
        dec     pad1_repeat_timer
        bne     @LE5BD
        lda     $0500
        sta     pad1_repeat_timer
        lda     $15
@LE5BD:  sta     pad1_repeat
        jmp     @LE5C8

@LE5C2:  lda     #$00
        sta     pad1_pressed
        sta     pad1_repeat
@LE5C8:  lda     $15
        sta     pad1_held
        rts

; X = port (0 or 1); returns buttons in A: A,B,Sel,Start,Up,Down,Left,Right = bits 7..0
ReadJoypad:
        ldy     #$08
        lda     #$01
        sta     JOY1
        lda     #$00
        sta     JOY1
@LE5D9:  pha
        lda     JOY1,x
        sta     $41
        lsr     a
        ora     $41
        lsr     a
        pla
        rol     a
        dey
        bne     @LE5D9
        rts

; Metasprite from the bank $02 set, with flipping
DrawMetaspriteFlip:
        lda     bank_A000
        pha
        lda     #$F2
        sta     MMC5_PRG_BANK_A000
        ldx     sprite_id
        lda     MetaspritePtrLo,x
        sta     tmp0
        lda     MetaspritePtrHi,x
        sta     tmp0+1
        dec     sprite_y
        ldx     oam_used
        ldy     #$00
@LE603:  lda     (tmp0),y
        cmp     #$80
        beq     @LE643
        lda     sprite_attr
        asl     a
        lda     (tmp0),y
        iny
        bcc     @LE615
        eor     #$FF
        sbc     #$06
@LE615:  clc
        adc     sprite_y
        sta     oam_buffer,x
        inx
        lda     (tmp0),y
        iny
        sta     oam_buffer,x
        inx
        lda     (tmp0),y
        iny
        ora     sprite_attr
        sta     oam_buffer,x
        inx
        lda     sprite_attr
        asl     a
        asl     a
        lda     (tmp0),y
        iny
        bcc     @LE639
        eor     #$FF
        sbc     #$06
@LE639:  clc
        adc     sprite_x
        sta     oam_buffer,x
        inx
        jmp     @LE603

@LE643:  stx     oam_used
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        rts

; Metasprite from the bank $08 set, clipped to the play area
DrawMetaspriteClip:
        lda     bank_8000
        pha
        lda     #$F8
        sta     MMC5_PRG_BANK_8000
        ldx     sprite_id
        lda     MetaspritePtrLo,x
        sta     tmp0
        lda     MetaspritePtrHi,x
        sta     tmp0+1
        dec     sprite_y
        ldx     oam_used
        ldy     #$00
@LE666:  lda     (tmp0),y
        cmp     #$80
        beq     @LE6A4
        lda     (tmp0),y
        iny
        clc
        adc     sprite_y
        sta     oam_buffer,x
        inx
        lda     (tmp0),y
        iny
        sta     oam_buffer,x
        inx
        lda     (tmp0),y
        iny
        sta     oam_buffer,x
        inx
        lda     (tmp0),y
        iny
        clc
        adc     sprite_x
        cmp     #$38
        bcc     @LE692
        cmp     #$F8
        bcc     @LE69D
@LE692:  lda     #$F4
        dex
        dex
        dex
        sta     oam_buffer,x
        jmp     @LE666

@LE69D:  sta     oam_buffer,x
        inx
        jmp     @LE666

@LE6A4:  stx     oam_used
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        rts

; Sends up to two queued PPU writes from ppu_queue
FlushPpuQueue:
        lda     display_mode
        bne     @LE6C1
        lda     $012D
        bmi     @LE6C1
        lda     menu_request
        bne     @LE6C1
        lda     quake_timer
        beq     @LE6C1
        rts

@LE6C1:  ldx     ppu_queue_read
        lda     #$02
        sta     $15
@LE6C7:  cpx     ppu_queue_write
        beq     @LE6FB
        dec     $15
        bmi     @LE6FB
        lda     ppu_queue,x
        inx
        ldy     ppu_queue,x
        inx
        sty     PPUADDR
        sta     PPUADDR
        lda     ppu_queue,x
        bmi     @LE6E8
        jsr     PpuIncrementBy1
        jmp     @LE6ED

@LE6E8:  jsr     PpuIncrementBy32
        and     #$7F
@LE6ED:  tay
        inx
@LE6EF:  lda     ppu_queue,x
        inx
        sta     PPUDATA
        dey
        bne     @LE6EF
        beq     @LE6C7
@LE6FB:  stx     ppu_queue_read
        jmp     ResetScroll

; Applies up to two queued memory writes from ram_queue
FlushRamQueue:
        lda     display_mode
        bne     @LE714
        lda     $012D
        bmi     @LE714
        lda     menu_request
        bne     @LE714
        lda     quake_timer
        beq     @LE714
        rts

@LE714:  ldx     ram_queue_read
        lda     #$02
        sta     $17
@LE71A:  cpx     ram_queue_write
        beq     @LE74F
        dec     $17
        bmi     @LE74F
        lda     ram_queue,x
        inx
        ldy     ram_queue,x
        inx
        sta     $15
        sty     $16
        ldy     #$00
        lda     ram_queue,x
        bpl     @LE739
        and     #$7F
        ldy     #$FF
@LE739:  inx
        sty     $19
        sta     $18
        ldy     #$00
@LE740:  lda     ram_queue,x
        inx
        sta     ($15),y
        jsr     AdvanceRamQueuePtr
        dec     $18
        bne     @LE740
        beq     @LE71A
@LE74F:  stx     ram_queue_read
        rts

ResetUpdateQueues:
        lda     #$00
        sta     ppu_queue_read
        sta     ppu_queue_write
        sta     ram_queue_read
        sta     ram_queue_write
        rts

HideUnusedSprites:
        ldx     oam_used
        bne     LE763
HideAllSprites:
        ldx     #$00
LE763:  lda     #$F4
@LE765:  sta     oam_buffer,x
        inx
        inx
        inx
        inx
        bne     @LE765
        rts

ApplyWramWriteState:
        lda     wram_write_enabled
        bne     WramWriteEnable
        beq     WramWriteDisable
WramWriteEnable:
        pha
        lda     #$02
        sta     MMC5_RAM_PROTECT1
        lda     #$01
        sta     MMC5_RAM_PROTECT2
        lda     #$FF
        sta     wram_write_enabled
        pla
        rts

WramWriteDisable:
        pha
        lda     #$01
        sta     MMC5_RAM_PROTECT1
        lda     #$02
        sta     MMC5_RAM_PROTECT2
        lda     #$00
        sta     wram_write_enabled
        pla
        rts

; JSR FarCall / .byte bank8000, bankA000 / .word target
FarCall:
        dec     bankswitch_lock
        sta     tmp2+1
        stx     tmp4
        sty     tmp4+1
        pla
        sta     tmp0
        clc
        adc     #$04
        sta     tmp2
        pla
        sta     tmp0+1
        adc     #$00
        pha
        lda     tmp2
        pha
        lda     bank_8000
        pha
        lda     bank_A000
        pha
        ldy     #$01
        lda     (tmp0),y
        iny
        pha
        lda     (tmp0),y
        iny
        pha
        lda     (tmp0),y
        iny
        tax
        lda     (tmp0),y
        sta     tmp0+1
        stx     tmp0
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        lda     tmp2+1
        ldx     tmp4
        ldy     tmp4+1
        inc     bankswitch_lock
        jsr     JumpToTmp0
        dec     bankswitch_lock
        sta     tmp2+1
        stx     tmp4
        sty     tmp4+1
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        lda     tmp2+1
        ldx     tmp4
        ldy     tmp4+1
        inc     bankswitch_lock
        rts

JumpToTmp0:
        jmp     (tmp0)

; Like FarCall, but passes X/Y through $EE/$EF
FarCallXY:
        stx     $EE
        sty     $EF
        dec     bankswitch_lock
LE807:  pla
        sta     farcall_ptr
        clc
        adc     #$04
        tax
        pla
        sta     farcall_ptr+1
        adc     #$00
        pha
        txa
        pha
        lda     bank_8000
        pha
        lda     bank_A000
        pha
        cmp     #$FB
        ldy     #$01
        lda     (farcall_ptr),y
        iny
        pha
        lda     (farcall_ptr),y
        iny
        pha
        lda     (farcall_ptr),y
        iny
        tax
        lda     (farcall_ptr),y
        sta     farcall_ptr+1
        stx     farcall_ptr
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        ldx     $EE
        ldy     $EF
        jsr     JumpToFarcallPtr
        dec     bankswitch_lock
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        inc     bankswitch_lock
        rts

JumpToFarcallPtr:
        inc     bankswitch_lock
        jmp     (farcall_ptr)

AdvanceRamQueuePtr:
        lda     $19
        bne     @LE866
        inc     $15
        bne     @LE865
        inc     $16
@LE865:  rts

@LE866:  lda     $15
        clc
        adc     #$20
        sta     $15
        lda     $16
        adc     #$00
        sta     $16
        rts

; A bit 0: sprite half, bit 1: background half
UploadPalettes:
        jsr     PpuIncrementBy1
        lsr     a
        bcc     @LE881
        pha
        ldy     #$10
        jsr     UploadPaletteHalf
        pla
@LE881:  lsr     a
        bcc     @LE889
        ldy     #$00
        jsr     UploadPaletteHalf
@LE889:  rts

UploadPaletteHalf:
        ldx     #$3F
        stx     PPUADDR
        sty     PPUADDR
        ldx     #$10
@LE894:  lda     palette_buffer,y
        sta     PPUDATA
        iny
        dex
        bne     @LE894
        lda     #$3F
        sta     PPUADDR
        lda     #$00
        sta     PPUADDR
        sta     PPUADDR
        sta     PPUADDR
        rts

; A = palette number; bit 7 set = sprite palette
LoadPalette:
        and     #$FF
        bmi     @LE8CA
        ldx     #$00
        stx     tmp0+1
        asl     a
        asl     a
        asl     a
        asl     a
        rol     tmp0+1
        clc
        adc     #$F8
        sta     tmp0
        lda     #$FB
        adc     tmp0+1
        sta     tmp0+1
        bne     @LE8DD
@LE8CA:  ldx     #$10
        and     #$7F
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$38
        sta     tmp0
        lda     #$FD
        adc     #$00
        sta     tmp0+1
@LE8DD:  lda     #$10
        sta     tmp2
        ldy     #$00
@LE8E3:  lda     (tmp0),y
        iny
        sta     palette_buffer,x
        inx
        dec     tmp2
        bne     @LE8E3
        rts

FadeIn: lda     main_thread_busy
        pha
        lda     #$01
        sta     main_thread_busy
        lda     bg_palette
        jsr     LoadPalette
        lda     sprite_palette
        ora     #$80
        jsr     LoadPalette
        jsr     DarkenPaletteBuffer
        lda     #$04
        sta     tmp0
LE90D:  lda     #$05
        sta     tmp0+1
        lda     #$03
        sta     palette_upload_request
@LE916:  jsr     WaitForNmi
        dec     tmp0+1
        bne     @LE916
        jsr     FadeInStep
LE920:  dec     tmp0
        bne     LE90D
        pla
        sta     main_thread_busy
        rts

DarkenPaletteBuffer:
        ldx     #$1F
@LE92B:  lda     palette_buffer,x
        and     #$0F
        sta     palette_buffer,x
        dex
        bpl     @LE92B
        rts

FadeInStep:
        lda     #$00
        sta     tmp2+1
        lda     bg_palette
        asl     a
        asl     a
        asl     a
        asl     a
        rol     tmp2+1
        clc
        adc     #$F8
        sta     tmp2
        lda     #$FB
        adc     tmp2+1
        sta     tmp2+1
        lda     #$C0
        sta     tmp4
        lda     #$07
        sta     tmp4+1
        jsr     BrightenTowards
        lda     sprite_palette
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$38
        sta     tmp2
        lda     #$FD
        adc     #$00
        sta     tmp2+1
        lda     #$D0
        sta     tmp4
        lda     #$07
        sta     tmp4+1
        jmp     BrightenTowards

BrightenTowards:
        ldx     #$10
        ldy     #$00
@LE97B:  lda     (tmp4),y
        cmp     (tmp2),y
        beq     @LE986
        clc
        adc     #$10
        sta     (tmp4),y
@LE986:  iny
        dex
        bne     @LE97B
        rts

FadeOut:
        lda     main_thread_busy
        pha
        lda     #$01
        sta     main_thread_busy
        jsr     FadeOutStep
        lda     #$04
        sta     tmp0
@LE99B:  lda     #$05
        sta     tmp0+1
        lda     #$03
        sta     palette_upload_request
@LE9A4:  jsr     WaitForNmi
        dec     tmp0+1
        bne     @LE9A4
        jsr     FadeOutStep
        dec     tmp0
        bne     @LE99B
        pla
        sta     main_thread_busy
        rts

FadeOutStep:
        ldx     #$1F
@LE9B9:  lda     palette_buffer,x
        sec
        sbc     #$10
        bcc     @LE9C6
        sta     palette_buffer,x
        bcs     @LE9CB
@LE9C6:  lda     #$0F
        sta     palette_buffer,x
@LE9CB:  dex
        bpl     @LE9B9
        rts

RenderingOff:
        pha
        lda     ppumask_shadow
        and     #$E1
        sta     ppumask_shadow
        jsr     WaitForNmi
        lda     ppumask_shadow
        sta     PPUMASK
        pla
        rts

RenderingOn:
        pha
        lda     ppumask_shadow
        ora     #$1E
        sta     ppumask_shadow
        jsr     WaitForNmi
        pla
        rts

PpuIncrementBy1:
        pha
        lda     ppuctrl_shadow
        and     #$FB
        sta     PPUCTRL
        pla
        rts

PpuIncrementBy32:
        pha
        lda     ppuctrl_shadow
        ora     #$04
        sta     PPUCTRL
        pla
        rts

; Fills $6000-$768F with $90 (on cold boot, and from one call in another bank)
ClearWram:
        jsr     WramWriteEnable
        ldx     #$00
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        lda     #$90
        ldx     #$16
        sta     tmp2
        stx     tmp2+1
        lda     #$90
        ldy     #$00
@LEA19:  sta     (tmp0),y
        iny
        bne     @LEA20
        inc     tmp0+1
@LEA20:  dec     tmp2
        bne     @LEA19
        dec     tmp2+1
        bpl     @LEA19
        jmp     WramWriteDisable

ResetScroll:
        lda     PPUSTATUS
        lda     #$00
        sta     PPUSCROLL
        sta     PPUSCROLL
        rts

CopyNametableToWram:
        jsr     WramWriteEnable
        lda     $9D
        sta     $9F
        lda     $9E
        sta     $A0
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tax
        ldy     window_slot
        lda     window_by_columns,y
        bne     @LEAB5
        jsr     PpuIncrementBy1
        ldy     window_line_addr
        lda     $012D
        beq     @LEA60
        lda     window_line_addr+1
        ora     #$24
        bne     @LEA64
@LEA60:  lda     window_line_addr+1
        ora     #$20
@LEA64:  sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
@LEA6D:  lda     window_slot
        beq     @LEA7A
        lda     PPUDATA
        sta     $7D40,x
        jmp     @LEA80

@LEA7A:  lda     PPUDATA
        sta     window_save_tiles,x
@LEA80:  inx
        dec     $9F
        bne     @LEA6D
        lda     $A0
        beq     @LEAAF
        sta     $9F
        lda     #$00
        sta     $A0
        lda     window_line_addr
        and     #$E0
        tay
        lda     $012D
        beq     @LEA9F
        lda     window_line_addr+1
        ora     #$24
        bne     @LEAA3
@LEA9F:  lda     window_line_addr+1
        ora     #$20
@LEAA3:  sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
        jmp     @LEA6D

@LEAAF:  jsr     WramWriteDisable
        jmp     UpdateScroll

@LEAB5:  jsr     PpuIncrementBy32
        ldy     window_line_addr
        lda     $012D
        beq     @LEAC5
        lda     window_line_addr+1
        ora     #$24
        bne     @LEAC9
@LEAC5:  lda     window_line_addr+1
        ora     #$20
@LEAC9:  sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
@LEAD2:  lda     window_slot
        beq     @LEADF
        lda     PPUDATA
        sta     $7D40,x
        jmp     @LEAE5

@LEADF:  lda     PPUDATA
        sta     window_save_tiles,x
@LEAE5:  inx
        dec     $9F
        bne     @LEAD2
        lda     $A0
        beq     @LEAAF
        sta     $9F
        lda     #$00
        sta     $A0
        lda     $012D
        beq     @LEB01
        lda     window_line_addr
        and     #$1F
        ldy     #$24
        bne     @LEB07
@LEB01:  lda     window_line_addr
        and     #$1F
        ldy     #$20
@LEB07:  sty     PPUADDR
        sta     PPUADDR
        lda     PPUDATA
        jmp     @LEAD2

CopyExramToWram:
        jsr     WramWriteEnable
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     $9D
        sta     $9F
        lda     $9E
        sta     $A0
        lda     window_line_addr
        sta     $9B
        lda     window_line_addr+1
        ora     #$5C
        sta     $9C
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tax
        ldy     window_slot
        lda     window_by_columns,y
        bne     @LEB79
        ldy     #$00
@LEB3D:  lda     window_slot
        beq     @LEB49
        lda     ($9B),y
        sta     $7F20,x
        jmp     @LEB4E

@LEB49:  lda     ($9B),y
        sta     window_save_exram,x
@LEB4E:  inx
        inc     $9B
        bne     @LEB55
        inc     $9C
@LEB55:  dec     $9F
        bne     @LEB3D
        lda     $A0
        beq     @LEB71
        sta     $9F
        lda     #$00
        sta     $A0
        lda     window_line_addr
        and     #$E0
        sta     $9B
        lda     window_line_addr+1
        ora     #$5C
        sta     $9C
        bne     @LEB3D
@LEB71:  lda     #$01
        sta     MMC5_EXRAM_MODE
        jmp     WramWriteDisable

@LEB79:  ldy     #$00
@LEB7B:  lda     window_slot
        beq     @LEB87
        lda     ($9B),y
        sta     $7F20,x
        jmp     @LEB8C

@LEB87:  lda     ($9B),y
        sta     window_save_exram,x
@LEB8C:  inx
        lda     $9B
        clc
        adc     #$20
        sta     $9B
        bcc     @LEB98
        inc     $9C
@LEB98:  dec     $9F
        bne     @LEB7B
        lda     $A0
        beq     @LEB71
        sta     $9F
        lda     #$00
        sta     $A0
        lda     window_line_addr
        and     #$1F
        sta     $9B
        lda     #$5C
        sta     $9C
        jmp     @LEB7B

InitWindowPositions:
        ldx     #$0B
@LEBB5:  lda     DefaultWindowPositions,x
        sta     window_positions,x
        dex
        bpl     @LEBB5
        rts

DefaultWindowPositions:
        .byte   $02,$07,$04,$07,$06,$07,$08,$07
        .byte   $0A,$07,$0C,$07
SetDefaultChrBanks:
        lda     #$34
        sta     chr_bank_copy
        sta     MMC5_CHR_BANK0
        lda     #$3A
        sta     chr_bank_copy+2
        sta     MMC5_CHR_BANK2
        lda     #$37
        sta     chr_bank_copy+3
        sta     MMC5_CHR_BANK3
        rts

; Sets up the second thread to start at $A000 in bank $0B
InitThreads:
        lda     #$A9
        sta     thread_sp+1
        lda     #$FB
        sta     thread_bank_A000+1
        lda     #$A0
        sta     $01AF
        lda     #$00
        sta     thread_bank_8000+1
        sta     $01AE
        sta     $01AD
        sta     main_thread_busy
        lda     #$80
        sta     ppuctrl_shadow
        lda     #$34
        sta     MMC5_CHR_BANK0
        sta     chr_bank_copy
        lda     #$35
        sta     MMC5_CHR_BANK1
        sta     chr_bank_copy+1
        lda     #$3A
        sta     MMC5_CHR_BANK2
        sta     chr_bank_copy+2
        lda     #$37
        sta     MMC5_CHR_BANK3
        sta     chr_bank_copy+3
        rts

SoundSuspend:
        lda     APUSTATUS
        cmp     APUSTATUS
        bne     SoundSuspend
        and     #$0F
        sta     APUSTATUS
        lda     sound_flags
        ora     #$80
        sta     sound_flags
        rts

SoundResume:
        lda     sound_flags
        and     #$7F
        sta     sound_flags
        rts

; X/Y = pointer to a packed VRAM data header
UnpackToVram:
        jsr     SoundSuspend
        lda     PPUSTATUS
        stx     tmp0
        sty     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        sta     tmp2
        iny
        lda     (tmp0),y
        sta     tmp2+1
        iny
        lda     (tmp0),y
        sta     $05AE
@LEC59:  iny
        lda     (tmp0),y
        sta     tmp6
        iny
        lda     (tmp0),y
        sta     tmp6+1
        tya
        pha
        jsr     UnpackStream
        pla
        tay
        dec     $05AE
        bne     @LEC59
        jmp     SoundResume

; Decodes one packed stream at tmp6 into VRAM at tmp2 until a $FF command; tmp4 = base for the copy-from-VRAM commands
UnpackStream:  lda     tmp2
        sta     tmp4
        lda     tmp2+1
        sta     tmp4+1
; Loop top of UnpackStream: reads the next command byte
UnpackNextCommand:  ldy     #$00
        lda     (tmp6),y
        cmp     #$FF
        bne     @LEC83
        rts

@LEC83:  and     #$E0
        cmp     #$E0
        bne     @LECA9
        lda     (tmp6),y
        asl     a
        asl     a
        asl     a
        and     #$E0
        pha
        lda     (tmp6),y
        iny
        and     #$03
        sta     $05AA
        lda     (tmp6),y
        iny
        sta     $05A9
        inc     $05A9
        bne     @LECA7
        inc     $05AA
@LECA7:  bne     @LECBA
@LECA9:  pha
        lda     (tmp6),y
        iny
        and     #$1F
        clc
        adc     #$01
        sta     $05A9
        lda     #$00
        sta     $05AA
@LECBA:  pla
        bpl     @LECC0
        jmp     UnpackVramCopy

@LECC0:  ldx     tmp2+1
        stx     PPUADDR
        ldx     tmp2
        stx     PPUADDR
        ldx     $05AA
        stx     $05AD
        ldx     $05A9
        bne     @LECD8
        dec     $05AD
@LECD8:  cmp     #$20
        beq     LED12
        cmp     #$40
        beq     LED23
        cmp     #$60
        beq     LED42
@LECE4:  lda     (tmp6),y
        iny
        bne     @LECEB
        inc     tmp6+1
@LECEB:  sta     PPUDATA
        dex
        bne     @LECE4
        dec     $05AD
        bpl     @LECE4
; Shared tail of the write commands: moves tmp6 past the data and tmp2 past the bytes written
UnpackAdvance:  tya
        clc
        adc     tmp6
        sta     tmp6
        bcc     @LED00
        inc     tmp6+1
@LED00:  lda     tmp2
        clc
        adc     $05A9
        sta     tmp2
        lda     tmp2+1
        adc     $05AA
        sta     tmp2+1
        jmp     UnpackNextCommand

LED12:  lda     (tmp6),y
        iny
@LED15:  sta     PPUDATA
        dex
        bne     @LED15
        dec     $05AD
        bpl     @LED15
        jmp     UnpackAdvance

LED23:  lda     (tmp6),y
        iny
        sta     PPUDATA
        lda     (tmp6),y
        dey
        sta     PPUDATA
        dex
        bne     LED23
        dec     $05AD
        bpl     LED23
        iny
        iny
        asl     $05A9
        rol     $05AA
        jmp     UnpackAdvance

LED42:  lda     (tmp6),y
        iny
@LED45:  sta     PPUDATA
        clc
        adc     #$01
        dex
        bne     @LED45
        dec     $05AD
        bpl     @LED45
        jmp     UnpackAdvance

; Commands $80/$A0/$C0: copies earlier VRAM (tmp4 + offset) to tmp2 in chunks of up to 256, plain, bit-reversed or backwards
UnpackVramCopy:  pha
        lda     (tmp6),y
        iny
        sta     $05AC
        lda     (tmp6),y
        iny
        clc
        adc     tmp4
        sta     $05AB
        lda     tmp4+1
        adc     $05AC
        sta     $05AC
        tya
        clc
        adc     tmp6
        sta     tmp6
        bcc     @LED78
        inc     tmp6+1
@LED78:  lda     $05A9
        bne     @LED80
        dec     $05AA
@LED80:  pla
        cmp     #$80
        beq     @LED8D
        cmp     #$A0
        beq     @LEDA1
        cmp     #$C0
        beq     @LEDB8
@LED8D:  jsr     VramCopyChunkSize
        jsr     ReadVramChunk
        jsr     WriteVramChunk
        inc     $05AC
        dec     $05AA
        bpl     @LED8D
        jmp     UnpackNextCommand

@LEDA1:  jsr     VramCopyChunkSize
        jsr     ReadVramChunk
        jsr     ReverseChunkBits
        jsr     WriteVramChunk
        inc     $05AC
        dec     $05AA
        bpl     @LEDA1
        jmp     UnpackNextCommand

@LEDB8:  jsr     VramCopyChunkSize
        jsr     ReadVramChunkBackward
        jsr     WriteVramChunk
        dec     $05AA
        bpl     @LEDB8
        jmp     UnpackNextCommand

; $05AF = bytes in this chunk: the low count if the high count is 0, else 0 (256)
VramCopyChunkSize:  ldx     $05A9
        lda     $05AA
        beq     @LEDD3
        ldx     #$00
@LEDD3:  stx     $05AF
        rts

; Reads $05AF bytes of VRAM at $05AC/$05AB into ppu_queue (used as scratch), last byte at the lowest index
ReadVramChunk:  lda     $05AC
        sta     PPUADDR
        lda     $05AB
        sta     PPUADDR
        lda     PPUDATA
@LEDE6:  lda     PPUDATA
        sta     ppu_queue,x
        dex
        bne     @LEDE6
        rts

; Writes the chunk in ppu_queue to VRAM at tmp2 and advances tmp2
WriteVramChunk:  ldx     $05AF
        lda     tmp2+1
        sta     PPUADDR
        lda     tmp2
        sta     PPUADDR
@LEDFD:  lda     ppu_queue,x
        sta     PPUDATA
        dex
        bne     @LEDFD
        dec     $05AF
        lda     $05AF
        sec
        adc     tmp2
        sta     tmp2
        bcc     @LEE15
        inc     tmp2+1
@LEE15:  rts

; Mirrors the bit order of every byte in the ppu_queue chunk
ReverseChunkBits:  ldx     $05AF
@LEE19:  lda     ppu_queue,x
        sta     $05AD
        ldy     #$08
@LEE21:  asl     $05AD
        ror     a
        dey
        bne     @LEE21
        sta     ppu_queue,x
        dex
        bne     @LEE19
        rts

; Moves the source $05AB/$05AC back by X bytes and reads that much VRAM into ppu_queue, so WriteVramChunk writes it reversed
ReadVramChunkBackward:  stx     $05AD
        dec     $05AD
        lda     $05AB
        clc
        sbc     $05AD
        sta     $05AB
        tay
        lda     $05AC
        sbc     #$00
        sta     $05AC
        sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
        lda     PPUDATA
        ldx     #$00
@LEE56:  inx
        lda     PPUDATA
        sta     ppu_queue,x
        cpx     $05AF
        bne     @LEE56
        rts

DrawIndicator0634:
        lda     event_pending
        bne     @LEE69
        rts

@LEE69:  ldx     oam_used
        lda     #$27
        sta     oam_buffer,x
        sta     oam_buffer+4,x
        lda     #$2F
        sta     oam_buffer+8,x
        sta     oam_buffer+12,x
        lda     #$80
        sta     oam_buffer+3,x
        sta     oam_buffer+11,x
        lda     #$88
        sta     oam_buffer+7,x
        sta     oam_buffer+15,x
        lda     #$1F
        sta     oam_buffer+1,x
        lda     #$2F
        sta     oam_buffer+5,x
        lda     #$3E
        sta     oam_buffer+9,x
        lda     #$3F
        sta     oam_buffer+13,x
        lda     $0635
        bne     @LEEA8
        lda     #$00
        beq     @LEEB4
@LEEA8:  lda     #$02
        dec     $0635
        bne     @LEEB4
        lda     #$00
        sta     event_pending
@LEEB4:  sta     oam_buffer+2,x
        sta     oam_buffer+6,x
        sta     oam_buffer+10,x
        sta     oam_buffer+14,x
        txa
        clc
        adc     #$10
        sta     oam_used
        rts

MetaspritePtrLo:
        .byte   $19,$2A,$3B,$4C,$5D,$6E,$77,$18
        .byte   $29,$36,$43,$50,$1E,$3F,$60,$00
        .byte   $5D,$A2,$EB,$58,$C5,$32,$AF,$1C
        .byte   $A1,$0E,$7B,$E8,$55,$C2,$47,$B4
        .byte   $2D,$A6,$13,$6C,$F9,$52,$83,$DC
        .byte   $21,$00,$55,$BE,$43,$B0,$1D,$96
        .byte   $1B,$A8,$15,$72,$DF,$4C,$C5,$1E
        .byte   $8B,$BC,$FD,$3E,$8F,$FC,$69,$D2
        .byte   $3B,$B0,$19,$72,$B7,$00,$55,$8E
        .byte   $C7,$20,$65,$AE,$03,$4C,$95,$FE
        .byte   $6B,$E4,$61,$9A,$D7,$54,$BD,$26
        .byte   $97,$F0,$49,$A2,$E7,$30,$85,$EE
        .byte   $57,$B0,$F5,$3E,$93,$FC,$69,$D6
        .byte   $43,$B8,$E5,$12,$47,$7C,$E9,$46
        .byte   $7B,$B0,$E1,$12,$43,$74,$A1,$CE
        .byte   $1F,$64,$AD,$02,$02,$02,$53,$98
        .byte   $E1,$36,$7B,$B8,$FD,$46,$8B,$C8
        .byte   $0D,$00,$00,$00,$00,$00,$00,$00
        .byte   $61,$82,$A3,$C4,$E5,$06,$27,$48
        .byte   $69,$8E,$B3,$C4,$D5,$E6,$EB,$FC
        .byte   $6A,$0D,$A1,$C2,$C7,$D0,$D9,$E2
        .byte   $E7
MetaspritePtrHi:
        .byte   $F0,$F0,$F0,$F0,$F0,$F0,$F0,$F1
        .byte   $F1,$F1,$F1,$F1,$BD,$BD,$BD,$00
        .byte   $F1,$F1,$F1,$F2,$F2,$F3,$F3,$F4
        .byte   $F4,$F5,$F5,$F5,$F6,$F6,$F7,$F7
        .byte   $F8,$F8,$F9,$F9,$F9,$FA,$FA,$FA
        .byte   $FB,$80,$80,$80,$81,$81,$82,$82
        .byte   $83,$83,$84,$84,$84,$85,$85,$86
        .byte   $86,$86,$86,$87,$87,$87,$88,$88
        .byte   $89,$89,$8A,$8A,$8A,$8B,$8B,$8B
        .byte   $8B,$8C,$8C,$8C,$8D,$8D,$8D,$8D
        .byte   $8E,$8E,$8F,$8F,$8F,$90,$90,$91
        .byte   $91,$91,$92,$92,$92,$93,$93,$93
        .byte   $94,$94,$94,$95,$95,$95,$96,$96
        .byte   $97,$97,$97,$98,$98,$98,$98,$99
        .byte   $99,$99,$99,$9A,$9A,$9A,$9A,$9A
        .byte   $9B,$9B,$9B,$9C,$9C,$9C,$9C,$9C
        .byte   $9C,$9D,$9D,$9D,$9D,$9E,$9E,$9E
        .byte   $9F,$00,$00,$00,$00,$00,$00,$00
        .byte   $BB,$BB,$BB,$BB,$BB,$BC,$BC,$BC
        .byte   $BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC
        .byte   $FB,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD
MetaspriteData:
        .byte   $00,$00,$01,$00,$00,$01,$01,$08
        .byte   $08,$02,$01,$00,$08,$03,$01,$08
        .byte   $80,$FC,$04,$00,$FD,$FC,$05,$00
        .byte   $04,$03,$06,$00,$FD,$03,$07,$00
        .byte   $04,$80,$FC,$04,$00,$FD,$FC,$05
        .byte   $00,$0C,$0B,$06,$00,$FD,$0B,$07
        .byte   $00,$0C,$80,$FC,$04,$00,$FD,$FC
        .byte   $05,$00,$14,$13,$06,$00,$FD,$13
        .byte   $07,$00,$14,$80,$FC,$04,$00,$FD
        .byte   $FC,$05,$00,$1C,$1B,$06,$00,$FD
        .byte   $1B,$07,$00,$1C,$80,$00,$E5,$00
        .byte   $00,$00,$E6,$00,$08,$80,$00,$90
        .byte   $01,$08,$00,$91,$01,$10,$00,$92
        .byte   $01,$18,$00,$93,$01,$20,$08,$94
        .byte   $01,$00,$08,$95,$01,$08,$08,$96
        .byte   $01,$10,$08,$97,$01,$18,$08,$98
        .byte   $01,$20,$08,$99,$01,$28,$10,$9A
        .byte   $01,$00,$10,$9B,$01,$08,$10,$9B
        .byte   $01,$10,$10,$9B,$01,$18,$10,$9B
        .byte   $01,$20,$10,$9C,$01,$28,$18,$9A
        .byte   $01,$00,$18,$9B,$01,$08,$18,$9B
        .byte   $01,$10,$18,$9B,$01,$18,$18,$9B
        .byte   $01,$20,$18,$9C,$01,$28,$20,$9A
        .byte   $01,$00,$20,$9B,$01,$08,$20,$9B
        .byte   $01,$10,$20,$9B,$01,$18,$20,$9B
        .byte   $01,$20,$20,$9C,$01,$28,$28,$9A
        .byte   $01,$00,$28,$9B,$01,$08,$28,$9B
        .byte   $01,$10,$28,$9B,$01,$18,$28,$9B
        .byte   $01,$20,$28,$9C,$01,$28,$30,$9D
        .byte   $01,$00,$30,$A4,$01,$08,$30,$A4
        .byte   $01,$10,$30,$A4,$01,$18,$30,$A4
        .byte   $01,$20,$30,$A7,$01,$28,$80,$FE
        .byte   $9E,$01,$00,$FE,$9E,$41,$07,$06
        .byte   $9E,$81,$00,$06,$9E,$C1,$07,$80
        .byte   $00,$8B,$03,$00,$00,$8C,$03,$08
        .byte   $08,$8D,$03,$04,$80,$00,$8D,$83
        .byte   $04,$08,$8B,$83,$00,$08,$8C,$83
        .byte   $08,$80,$00,$8F,$43,$00,$08,$9F
        .byte   $43,$00,$04,$8E,$43,$08,$80,$04
        .byte   $8E,$03,$00,$00,$8F,$03,$08,$08
        .byte   $9F,$03,$08,$80,$F8,$1B,$01,$08
        .byte   $F8,$1A,$01,$00,$F8,$19,$01,$F8
        .byte   $F0,$18,$01,$08,$F0,$17,$01,$00
        .byte   $F0,$16,$01,$F8,$10,$24,$00,$06
        .byte   $10,$23,$00,$FE,$10,$22,$00,$F6
        .byte   $08,$21,$00,$06,$08,$20,$00,$FE
        .byte   $08,$1F,$00,$F6,$00,$1E,$01,$06
        .byte   $00,$1D,$01,$FE,$00,$1C,$01,$F6
        .byte   $18,$26,$02,$FE,$18,$25,$02,$F6
        .byte   $80,$E8,$00,$01,$FE,$00,$0A,$01
        .byte   $09,$00,$09,$01,$01,$00,$08,$01
        .byte   $F9,$00,$07,$01,$F1,$F8,$06,$01
        .byte   $09,$F8,$05,$01,$01,$F8,$04,$01
        .byte   $F9,$F0,$03,$01,$09,$F0,$02,$01
        .byte   $01,$F0,$01,$01,$F9,$10,$2A,$00
        .byte   $00,$10,$29,$00,$F8,$08,$28,$00
        .byte   $00,$08,$27,$00,$F8,$18,$2D,$02
        .byte   $01,$18,$2C,$02,$F9,$18,$2B,$02
        .byte   $F1,$80,$10,$96,$40,$08,$10,$96
        .byte   $00,$F0,$08,$95,$40,$08,$08,$95
        .byte   $00,$F0,$F8,$40,$01,$00,$F8,$3F
        .byte   $01,$F8,$00,$45,$01,$00,$00,$44
        .byte   $01,$F8,$00,$6A,$41,$08,$18,$4C
        .byte   $42,$08,$18,$4D,$42,$00,$18,$4D
        .byte   $02,$F8,$18,$4C,$02,$F0,$10,$4B
        .byte   $42,$00,$10,$4B,$02,$F8,$08,$6E
        .byte   $40,$00,$08,$6E,$00,$F8,$00,$6A
        .byte   $01,$F0,$F8,$69,$01,$08,$F8,$66
        .byte   $01,$F0,$F0,$65,$01,$08,$F0,$64
        .byte   $01,$00,$F0,$63,$01,$F8,$F0,$62
        .byte   $01,$F0,$E8,$61,$01,$08,$E8,$60
        .byte   $01,$00,$E8,$5F,$01,$F8,$80,$00
        .byte   $6C,$00,$00,$00,$6B,$00,$F8,$10
        .byte   $6F,$40,$08,$10,$6F,$00,$F0,$08
        .byte   $6D,$40,$08,$08,$6D,$00,$F0,$F8
        .byte   $40,$01,$00,$F8,$3F,$01,$F8,$00
        .byte   $6A,$41,$08,$18,$4C,$42,$08,$18
        .byte   $4D,$42,$00,$18,$4D,$02,$F8,$18
        .byte   $4C,$02,$F0,$10,$4B,$42,$00,$10
        .byte   $4B,$02,$F8,$08,$6E,$40,$00,$08
        .byte   $6E,$00,$F8,$00,$6A,$01,$F0,$F8
        .byte   $69,$01,$08,$F8,$66,$01,$F0,$F0
        .byte   $65,$01,$08,$F0,$64,$01,$00,$F0
        .byte   $63,$01,$F8,$F0,$62,$01,$F0,$E8
        .byte   $61,$01,$08,$E8,$60,$01,$00,$E8
        .byte   $5F,$01,$F8,$80,$00,$45,$01,$00
        .byte   $00,$44,$01,$F8,$10,$6F,$40,$08
        .byte   $10,$6F,$00,$F0,$08,$6D,$40,$08
        .byte   $08,$6D,$00,$F0,$F8,$40,$01,$00
        .byte   $F8,$3F,$01,$F8,$00,$6A,$41,$08
        .byte   $18,$4C,$42,$08,$18,$4D,$42,$00
        .byte   $18,$4D,$02,$F8,$18,$4C,$02,$F0
        .byte   $10,$4B,$42,$00,$10,$4B,$02,$F8
        .byte   $08,$6E,$40,$00,$08,$6E,$00,$F8
        .byte   $00,$6A,$01,$F0,$F8,$69,$01,$08
        .byte   $F8,$66,$01,$F0,$F0,$65,$01,$08
        .byte   $F0,$64,$01,$00,$F0,$63,$01,$F8
        .byte   $F0,$62,$01,$F0,$E8,$61,$01,$08
        .byte   $E8,$60,$01,$00,$E8,$5F,$01,$F8
        .byte   $80,$10,$4B,$42,$00,$10,$4B,$02
        .byte   $F8,$08,$57,$40,$F0,$08,$58,$40
        .byte   $E8,$10,$5C,$40,$E8,$10,$5B,$40
        .byte   $F0,$08,$6E,$40,$00,$08,$58,$00
        .byte   $10,$08,$57,$00,$08,$10,$5C,$00
        .byte   $10,$10,$5B,$00,$08,$00,$6C,$00
        .byte   $00,$00,$6B,$00,$F8,$F8,$40,$01
        .byte   $00,$F8,$3F,$01,$F8,$00,$6A,$41
        .byte   $08,$18,$4C,$42,$08,$18,$4D,$42
        .byte   $00,$18,$4D,$02,$F8,$18,$4C,$02
        .byte   $F0,$08,$6E,$00,$F8,$00,$6A,$01
        .byte   $F0,$F8,$69,$01,$08,$F8,$66,$01
        .byte   $F0,$F0,$65,$01,$08,$F0,$64,$01
        .byte   $00,$F0,$63,$01,$F8,$F0,$62,$01
        .byte   $F0,$E8,$61,$01,$08,$E8,$60,$01
        .byte   $00,$E8,$5F,$01,$F8,$80,$F8,$68
        .byte   $01,$00,$F8,$67,$01,$F8,$00,$45
        .byte   $01,$00,$00,$44,$01,$F8,$10,$6F
        .byte   $40,$08,$10,$6F,$00,$F0,$08,$6D
        .byte   $40,$08,$08,$6D,$00,$F0,$00,$6A
        .byte   $41,$08,$18,$4C,$42,$08,$18,$4D
        .byte   $42,$00,$18,$4D,$02,$F8,$18,$4C
        .byte   $02,$F0,$10,$4B,$42,$00,$10,$4B
        .byte   $02,$F8,$08,$6E,$40,$00,$08,$6E
        .byte   $00,$F8,$00,$6A,$01,$F0,$F8,$69
        .byte   $01,$08,$F8,$66,$01,$F0,$F0,$65
        .byte   $01,$08,$F0,$64,$01,$00,$F0,$63
        .byte   $01,$F8,$F0,$62,$01,$F0,$E8,$61
        .byte   $01,$08,$E8,$60,$01,$00,$E8,$5F
        .byte   $01,$F8,$80,$F8,$40,$01,$00,$F8
        .byte   $3F,$01,$F8,$08,$48,$40,$00,$08
        .byte   $48,$00,$F8,$00,$6C,$00,$00,$00
        .byte   $6B,$00,$F8,$E8,$61,$01,$08,$E8
        .byte   $60,$01,$00,$E8,$5F,$01,$F8,$00
        .byte   $6A,$41,$08,$00,$6A,$01,$F0,$F8
        .byte   $69,$01,$08,$F8,$66,$01,$F0,$F0
        .byte   $65,$01,$08,$F0,$64,$01,$00,$F0
        .byte   $63,$01,$F8,$F0,$62,$01,$F0,$10
        .byte   $49,$40,$10,$10,$49,$00,$E8,$10
        .byte   $4A,$00,$F0,$08,$46,$40,$10,$00
        .byte   $42,$41,$10,$08,$47,$40,$08,$08
        .byte   $47,$00,$F0,$08,$46,$00,$E8,$00
        .byte   $42,$01,$E8,$10,$4A,$40,$08,$18
        .byte   $4C,$42,$08,$18,$4D,$42,$00,$18
        .byte   $4D,$02,$F8,$18,$4C,$02,$F0,$10
        .byte   $4B,$42,$00,$10,$4B,$02,$F8,$80
        .byte   $10,$6F,$00,$F0,$08,$6D,$00,$F0
        .byte   $10,$4A,$40,$08,$08,$9C,$00,$08
        .byte   $08,$9B,$00,$00,$00,$6B,$00,$F8
        .byte   $00,$9A,$00,$08,$00,$99,$00,$00
        .byte   $F8,$98,$01,$08,$F8,$97,$01,$00
        .byte   $F8,$3F,$01,$F8,$18,$4C,$42,$08
        .byte   $18,$4D,$42,$00,$18,$4D,$02,$F8
        .byte   $18,$4C,$02,$F0,$10,$4B,$42,$00
        .byte   $10,$4B,$02,$F8,$08,$6E,$00,$F8
        .byte   $00,$6A,$01,$F0,$F8,$66,$01,$F0
        .byte   $F0,$65,$01,$08,$F0,$64,$01,$00
        .byte   $F0,$63,$01,$F8,$F0,$62,$01,$F0
        .byte   $E8,$61,$01,$08,$E8,$60,$01,$00
        .byte   $E8,$5F,$01,$F8,$80,$10,$4B,$42
        .byte   $00,$F8,$BF,$01,$00,$F8,$3F,$01
        .byte   $F8,$10,$6F,$00,$F0,$08,$6D,$00
        .byte   $F0,$08,$A2,$00,$08,$08,$A1,$00
        .byte   $00,$00,$A0,$00,$08,$00,$9F,$01
        .byte   $00,$F8,$9E,$01,$08,$00,$44,$01
        .byte   $F8,$10,$4A,$40,$08,$18,$4C,$42
        .byte   $08,$18,$4D,$42,$00,$18,$4D,$02
        .byte   $F8,$18,$4C,$02,$F0,$10,$4B,$02
        .byte   $F8,$08,$6E,$00,$F8,$00,$6A,$01
        .byte   $F0,$F8,$66,$01,$F0,$F0,$65,$01
        .byte   $08,$F0,$64,$01,$00,$F0,$63,$01
        .byte   $F8,$F0,$62,$01,$F0,$E8,$61,$01
        .byte   $08,$E8,$60,$01,$00,$E8,$5F,$01
        .byte   $F8,$80,$10,$6F,$00,$F0,$08,$6D
        .byte   $00,$F0,$F8,$67,$01,$F8,$08,$A2
        .byte   $00,$08,$08,$A1,$00,$00,$00,$A0
        .byte   $00,$08,$00,$9F,$01,$00,$F8,$9E
        .byte   $01,$08,$F8,$9D,$01,$00,$00,$44
        .byte   $01,$F8,$10,$4A,$40,$08,$18,$4C
        .byte   $42,$08,$18,$4D,$42,$00,$18,$4D
        .byte   $02,$F8,$18,$4C,$02,$F0,$10,$4B
        .byte   $42,$00,$10,$4B,$02,$F8,$08,$6E
        .byte   $00,$F8,$00,$6A,$01,$F0,$F8,$66
        .byte   $01,$F0,$F0,$65,$01,$08,$F0,$64
        .byte   $01,$00,$F0,$63,$01,$F8,$F0,$62
        .byte   $01,$F0,$E8,$61,$01,$08,$E8,$60
        .byte   $01,$00,$E8,$5F,$01,$F8,$80,$10
        .byte   $6F,$40,$08,$08,$6D,$40,$08,$10
        .byte   $6F,$00,$F0,$08,$6E,$00,$F8,$08
        .byte   $6D,$00,$F0,$08,$6E,$40,$00,$10
        .byte   $4B,$02,$F8,$00,$6A,$41,$08,$F8
        .byte   $40,$01,$00,$F8,$3F,$01,$F8,$00
        .byte   $45,$01,$00,$00,$44,$01,$F8,$18
        .byte   $4C,$42,$08,$18,$4D,$42,$00,$18
        .byte   $4D,$02,$F8,$18,$4C,$02,$F0,$10
        .byte   $4B,$42,$00,$00,$6A,$01,$F0,$F8
        .byte   $69,$01,$08,$F8,$66,$01,$F0,$F0
        .byte   $65,$01,$08,$F0,$64,$01,$00,$F0
        .byte   $63,$01,$F8,$F0,$62,$01,$F0,$E8
        .byte   $61,$01,$08,$E8,$60,$01,$00,$E8
        .byte   $5F,$01,$F8,$80,$00,$6C,$00,$00
        .byte   $00,$6B,$00,$F8,$F8,$68,$01,$00
        .byte   $F8,$67,$01,$F8,$10,$6F,$40,$08
        .byte   $08,$6D,$40,$08,$10,$6F,$00,$F0
        .byte   $08,$6E,$00,$F8,$08,$6D,$00,$F0
        .byte   $08,$6E,$40,$00,$10,$4B,$02,$F8
        .byte   $00,$6A,$41,$08,$18,$4C,$42,$08
        .byte   $18,$4D,$42,$00,$18,$4D,$02,$F8
        .byte   $18,$4C,$02,$F0,$10,$4B,$42,$00
        .byte   $00,$6A,$01,$F0,$F8,$69,$01,$08
        .byte   $F8,$66,$01,$F0,$F0,$65,$01,$08
        .byte   $F0,$64,$01,$00,$F0,$63,$01,$F8
        .byte   $F0,$62,$01,$F0,$E8,$61,$01,$08
        .byte   $E8,$60,$01,$00,$E8,$5F,$01,$F8
        .byte   $80,$F8,$40,$01,$00,$F8,$3F,$01
        .byte   $F8,$00,$45,$01,$00,$00,$44,$01
        .byte   $F8,$10,$49,$40,$10,$10,$49,$00
        .byte   $E8,$10,$4A,$40,$08,$10,$4B,$02
        .byte   $F8,$10,$4A,$00,$F0,$00,$42,$41
        .byte   $10,$08,$48,$40,$00,$08,$47,$40
        .byte   $08,$08,$46,$40,$10,$00,$6A,$41
        .byte   $08,$00,$42,$01,$E8,$08,$48,$00
        .byte   $F8,$08,$47,$00,$F0,$08,$46,$00
        .byte   $E8,$18,$4C,$42,$08,$18,$4D,$42
        .byte   $00,$18,$4D,$02,$F8,$18,$4C,$02
        .byte   $F0,$10,$4B,$42,$00,$00,$6A,$01
        .byte   $F0,$F8,$69,$01,$08,$F8,$66,$01
        .byte   $F0,$F0,$65,$01,$08,$F0,$64,$01
        .byte   $00,$F0,$63,$01,$F8,$F0,$62,$01
        .byte   $F0,$E8,$61,$01,$08,$E8,$60,$01
        .byte   $00,$E8,$5F,$01,$F8,$80,$F8,$40
        .byte   $01,$00,$F8,$3F,$01,$F8,$00,$6C
        .byte   $00,$00,$00,$6B,$00,$F8,$10,$6F
        .byte   $40,$08,$08,$6D,$40,$08,$10,$6F
        .byte   $00,$F0,$08,$6E,$00,$F8,$08,$6D
        .byte   $00,$F0,$08,$6E,$40,$00,$10,$4B
        .byte   $02,$F8,$00,$6A,$41,$08,$18,$4C
        .byte   $42,$08,$18,$4D,$42,$00,$18,$4D
        .byte   $02,$F8,$18,$4C,$02,$F0,$10,$4B
        .byte   $42,$00,$00,$6A,$01,$F0,$F8,$69
        .byte   $01,$08,$F8,$66,$01,$F0,$F0,$65
        .byte   $01,$08,$F0,$64,$01,$00,$F0,$63
        .byte   $01,$F8,$F0,$62,$01,$F0,$E8,$61
        .byte   $01,$08,$E8,$60,$01,$00,$E8,$5F
        .byte   $01,$F8,$80,$18,$4D,$02,$F8,$18
        .byte   $4C,$02,$F0,$18,$5E,$02,$07,$18
        .byte   $5D,$02,$FF,$10,$5C,$00,$0F,$10
        .byte   $5B,$00,$07,$10,$4B,$42,$FF,$10
        .byte   $5A,$02,$F7,$10,$59,$00,$EF,$08
        .byte   $48,$40,$FF,$08,$58,$00,$0F,$08
        .byte   $57,$00,$07,$08,$56,$00,$F7,$08
        .byte   $55,$00,$EF,$F8,$4E,$00,$E7,$F8
        .byte   $50,$01,$FF,$F8,$4F,$01,$F7,$00
        .byte   $54,$00,$FF,$00,$53,$00,$F7,$00
        .byte   $52,$00,$EF,$00,$51,$01,$E7,$00
        .byte   $43,$41,$07,$F8,$41,$01,$07,$F8
        .byte   $3E,$01,$EF,$F0,$3D,$01,$07,$F0
        .byte   $3C,$01,$FF,$F0,$3B,$01,$F7,$F0
        .byte   $3A,$01,$EF,$E8,$39,$01,$FF,$E8
        .byte   $38,$01,$F7,$80,$00,$72,$00,$FF
        .byte   $00,$71,$00,$F7,$18,$4D,$02,$F8
        .byte   $18,$4C,$02,$F0,$18,$5E,$02,$07
        .byte   $18,$5D,$02,$FF,$10,$5C,$00,$0F
        .byte   $10,$5B,$00,$07,$10,$4B,$42,$FF
        .byte   $10,$5A,$02,$F7,$10,$59,$00,$EF
        .byte   $08,$48,$40,$FF,$08,$58,$00,$0F
        .byte   $08,$57,$00,$07,$08,$56,$00,$F7
        .byte   $08,$55,$00,$EF,$F8,$4E,$00,$E7
        .byte   $F8,$50,$01,$FF,$F8,$4F,$01,$F7
        .byte   $00,$52,$00,$EF,$00,$51,$01,$E7
        .byte   $00,$43,$41,$07,$F8,$41,$01,$07
        .byte   $F8,$3E,$01,$EF,$F0,$3D,$01,$07
        .byte   $F0,$3C,$01,$FF,$F0,$3B,$01,$F7
        .byte   $F0,$3A,$01,$EF,$E8,$39,$01,$FF
        .byte   $E8,$38,$01,$F7,$80,$08,$74,$00
        .byte   $00,$08,$73,$00,$F8,$E8,$00,$01
        .byte   $FD,$F8,$06,$01,$08,$F8,$05,$01
        .byte   $00,$F8,$04,$01,$F8,$F0,$03,$01
        .byte   $08,$F0,$02,$01,$00,$F0,$01,$01
        .byte   $F8,$00,$0A,$01,$08,$00,$09,$01
        .byte   $00,$00,$08,$01,$F8,$00,$07,$01
        .byte   $F0,$10,$4B,$02,$F8,$10,$5B,$40
        .byte   $F0,$10,$5C,$40,$E8,$08,$58,$40
        .byte   $E8,$08,$57,$40,$F0,$08,$58,$00
        .byte   $10,$08,$57,$00,$08,$10,$5C,$00
        .byte   $10,$10,$5B,$00,$08,$10,$4B,$42
        .byte   $00,$18,$4C,$42,$08,$18,$4D,$42
        .byte   $00,$18,$4D,$02,$F8,$18,$4C,$02
        .byte   $F0,$80,$18,$84,$42,$08,$18,$85
        .byte   $42,$00,$18,$85,$02,$F8,$18,$84
        .byte   $02,$F0,$08,$7F,$40,$08,$10,$83
        .byte   $40,$00,$10,$82,$40,$08,$08,$81
        .byte   $00,$00,$08,$80,$00,$F8,$10,$83
        .byte   $00,$F8,$10,$82,$00,$F0,$08,$7F
        .byte   $00,$F0,$00,$7E,$01,$08,$00,$7D
        .byte   $01,$00,$00,$7C,$01,$F8,$00,$7B
        .byte   $01,$F0,$F8,$7A,$01,$08,$F8,$79
        .byte   $01,$00,$F8,$78,$01,$F8,$F0,$77
        .byte   $01,$08,$F0,$76,$01,$00,$F0,$75
        .byte   $01,$F8,$80,$F0,$87,$01,$00,$F0
        .byte   $86,$01,$F8,$10,$94,$42,$00,$10
        .byte   $93,$42,$08,$10,$92,$42,$10,$08
        .byte   $8F,$42,$10,$08,$90,$42,$08,$08
        .byte   $91,$42,$00,$08,$91,$02,$F8,$08
        .byte   $90,$02,$F0,$10,$94,$02,$F8,$10
        .byte   $93,$02,$F0,$10,$92,$02,$E8,$08
        .byte   $8F,$02,$E8,$00,$8E,$40,$00,$00
        .byte   $8D,$40,$08,$00,$8C,$40,$10,$F8
        .byte   $89,$41,$08,$F8,$88,$41,$10,$00
        .byte   $8E,$00,$F8,$00,$8D,$00,$F0,$00
        .byte   $8C,$00,$E8,$F8,$8B,$00,$00,$F8
        .byte   $8A,$00,$F8,$F8,$89,$01,$F0,$F8
        .byte   $88,$01,$E8,$F0,$69,$01,$08,$F0
        .byte   $66,$01,$F0,$E8,$65,$01,$08,$E8
        .byte   $64,$01,$00,$E8,$63,$01,$F8,$E8
        .byte   $62,$01,$F0,$E0,$61,$01,$08,$E0
        .byte   $60,$01,$00,$E0,$5F,$01,$F8,$80
        .byte   $18,$84,$02,$F0,$18,$85,$02,$F8
        .byte   $18,$85,$42,$00,$18,$84,$42,$08
        .byte   $08,$7F,$00,$F0,$10,$83,$00,$F8
        .byte   $10,$82,$00,$F0,$08,$81,$40,$F8
        .byte   $08,$80,$40,$00,$10,$83,$40,$00
        .byte   $10,$82,$40,$08,$08,$7F,$40,$08
        .byte   $00,$7E,$41,$F0,$00,$7D,$41,$F8
        .byte   $00,$7C,$41,$00,$00,$7B,$41,$08
        .byte   $F8,$7A,$41,$F0,$F8,$79,$41,$F8
        .byte   $F8,$78,$41,$00,$F0,$77,$41,$F0
        .byte   $F0,$76,$41,$F8,$F0,$75,$41,$00
        .byte   $80,$10,$B9,$03,$18,$10,$B8,$03
        .byte   $10,$08,$B7,$03,$18,$08,$B6,$03
        .byte   $10,$10,$B9,$00,$00,$10,$B8,$00
        .byte   $F8,$08,$B7,$00,$00,$08,$B6,$00
        .byte   $F8,$10,$B9,$01,$E8,$10,$B8,$01
        .byte   $E0,$08,$B7,$01,$E8,$08,$B6,$01
        .byte   $E0,$80,$E8,$00,$01,$FD,$10,$12
        .byte   $02,$08,$10,$11,$00,$00,$10,$10
        .byte   $02,$F8,$10,$0F,$00,$F0,$08,$0E
        .byte   $00,$08,$08,$0D,$00,$00,$08,$0C
        .byte   $00,$F8,$08,$0B,$00,$F0,$00,$0A
        .byte   $01,$08,$00,$09,$01,$00,$00,$08
        .byte   $01,$F8,$00,$07,$01,$F0,$F8,$06
        .byte   $01,$08,$F8,$05,$01,$00,$F8,$04
        .byte   $01,$F8,$F0,$03,$01,$08,$F0,$02
        .byte   $01,$00,$F0,$01,$01,$F8,$18,$15
        .byte   $02,$04,$18,$14,$02,$FC,$18,$13
        .byte   $02,$F4,$80,$F8,$1B,$01,$08,$F8
        .byte   $1A,$01,$00,$F8,$19,$01,$F8,$F0
        .byte   $18,$01,$08,$F0,$17,$01,$00,$F0
        .byte   $16,$01,$F8,$10,$24,$00,$06,$10
        .byte   $23,$00,$FE,$10,$22,$00,$F6,$08
        .byte   $21,$00,$06,$08,$20,$00,$FE,$08
        .byte   $1F,$00,$F6,$00,$1E,$01,$06,$00
        .byte   $1D,$01,$FE,$00,$1C,$01,$F6,$18
        .byte   $26,$02,$FE,$18,$25,$02,$F6,$80
        .byte   $E8,$00,$01,$FE,$00,$0A,$01,$09
        .byte   $00,$09,$01,$01,$00,$08,$01,$F9
        .byte   $00,$07,$01,$F1,$F8,$06,$01,$09
        .byte   $F8,$05,$01,$01,$F8,$04,$01,$F9
        .byte   $F0,$03,$01,$09,$F0,$02,$01,$01
        .byte   $F0,$01,$01,$F9,$10,$2A,$00,$00
        .byte   $10,$29,$00,$F8,$08,$28,$00,$00
        .byte   $08,$27,$00,$F8,$18,$2D,$02,$01
        .byte   $18,$2C,$02,$F9,$18,$2B,$02,$F1
        .byte   $80,$F8,$DD,$00,$FF,$00,$DC,$00
        .byte   $00,$00,$00,$00,$00,$00,$C0,$00
        .byte   $FF,$80
; Advances rng_state, result in A
NextRandom:
        lda     rng_state
        sta     rng_state+2
        adc     rng_state+1
        sta     rng_state
        adc     rng_state+2
        sta     rng_state+1
        rts

; A = tile, X = nametable high byte
FillNametable:
        jsr     PpuIncrementBy1
        stx     PPUADDR
        ldx     #$00
        stx     PPUADDR
        ldx     #$04
        ldy     #$00
@LFB97:  sta     PPUDATA
        dey
        bne     @LFB97
        dex
        bne     @LFB97
        jmp     ResetScroll

; Carry set = +32, clear = +1
SetPpuIncrement:
        pha
        lda     ppuctrl_shadow
        ora     #$04
        bcs     @LFBAC
        and     #$FB
@LFBAC:  sta     PPUCTRL
        pla
        rts

LFBB1:  sta     PPUADDR
        iny
        lda     (tmp0),y
        sta     PPUADDR
        iny
        lda     (tmp0),y
        asl     a
        jsr     SetPpuIncrement
        asl     a
        lda     (tmp0),y
        and     #$3F
        tax
        bcc     @LFBCA
        iny
@LFBCA:  bcs     @LFBCD
        iny
@LFBCD:  lda     (tmp0),y
        sta     PPUDATA
        dex
        bne     @LFBCA
        iny
        jsr     AddYToTmp0
; tmp0 = pointer to PPU string list
WritePpuStrings:
        ldy     #$00
        lda     (tmp0),y
        bne     LFBB1
        jmp     ResetScroll

AddYToTmp0:
        tya
        clc
        adc     tmp0
        sta     tmp0
        bcc     @LFBEC
        inc     tmp0+1
@LFBEC:  rts

; Not called from anywhere found so far
AddYToTmp2:
        tya
        clc
        adc     tmp2
        sta     tmp2
        bcc     @LFBF7
        inc     tmp2+1
@LFBF7:  rts

BgPalettes:
        .byte   $0F,$36,$10,$12,$0F,$30,$10,$27
        .byte   $0F,$36,$00,$16,$0F,$12,$28,$2A
        .byte   $0F,$3C,$21,$12,$0F,$30,$10,$37
        .byte   $0F,$36,$10,$16,$0F,$26,$39,$2B
        .byte   $0F,$30,$14,$12,$0F,$39,$19,$29
        .byte   $0F,$30,$28,$17,$0F,$30,$27,$08
        .byte   $30,$3C,$25,$0F,$30,$3C,$11,$12
        .byte   $30,$34,$24,$14,$30,$3C,$27,$06
        .byte   $0F,$35,$30,$13,$0F,$35,$30,$28
        .byte   $0F,$35,$30,$16,$0F,$35,$30,$1A
        .byte   $0F,$3C,$10,$12,$0F,$30,$10,$37
        .byte   $0F,$36,$10,$16,$0F,$12,$37,$29
        .byte   $0F,$38,$27,$17,$0F,$0F,$27,$30
        .byte   $0F,$2C,$19,$2A,$0F,$30,$16,$06
        .byte   $0F,$30,$16,$34,$0F,$30,$11,$34
        .byte   $0F,$30,$35,$14,$0F,$38,$28,$02
        .byte   $0F,$30,$26,$17,$0F,$37,$2A,$12
        .byte   $0F,$30,$1B,$16,$0F,$30,$15,$05
        .byte   $0F,$30,$26,$17,$0F,$26,$0F,$15
        .byte   $0F,$30,$2B,$12,$0F,$35,$23,$03
        .byte   $0F,$30,$25,$0F,$0F,$30,$22,$26
        .byte   $0F,$30,$23,$15,$0F,$12,$37,$29
        .byte   $30,$0F,$37,$0A,$30,$35,$25,$15
        .byte   $30,$24,$38,$0F,$30,$0F,$02,$12
        .byte   $0F,$36,$10,$12,$0F,$30,$10,$27
        .byte   $0F,$36,$00,$16,$0F,$12,$27,$0A
        .byte   $0F,$36,$10,$12,$0F,$30,$10,$27
        .byte   $0F,$36,$00,$16,$0F,$12,$27,$17
        .byte   $0F,$36,$10,$12,$0F,$30,$10,$27
        .byte   $0F,$36,$00,$16,$0F,$12,$28,$3C
        .byte   $0F,$30,$26,$13,$0F,$30,$24,$0F
        .byte   $0F,$30,$26,$28,$0F,$24,$16,$30
        .byte   $0F,$30,$26,$17,$0F,$37,$2A,$12
        .byte   $0F,$30,$2B,$16,$0F,$35,$23,$03
        .byte   $0F,$30,$30,$08,$0F,$0F,$0F,$0F
        .byte   $0F,$30,$1B,$16,$0F,$36,$26,$17
        .byte   $0F,$30,$2A,$14,$0F,$32,$22,$02
        .byte   $0F,$30,$26,$0F,$0F,$30,$16,$2C
        .byte   $0F,$30,$30,$30,$0F,$30,$30,$30
        .byte   $0F,$30,$30,$30,$0F,$30,$30,$30
SpritePalettes:
        .byte   $0F,$16,$00,$0F,$0F,$30,$35,$0F
        .byte   $0F,$26,$18,$0F,$0F,$3C,$12,$0F
        .byte   $0F,$15,$35,$0F,$0F,$1A,$35,$0F
        .byte   $0F,$15,$27,$0F,$0F,$36,$16,$0F
        .byte   $0F,$30,$15,$02,$0F,$30,$36,$0F
        .byte   $0F,$26,$37,$05,$0F,$30,$30,$0F
        .byte   $0F,$16,$10,$0F,$0F,$30,$35,$0F
        .byte   $0F,$3C,$12,$0F,$0F,$35,$15,$0F
        .byte   $0F,$30,$27,$15,$0F,$30,$27,$0F
        .byte   $0F,$30,$0F,$22,$0F,$30,$22,$26
        .byte   $0F,$30,$16,$34,$0F,$30,$36,$0F
        .byte   $0F,$32,$17,$0F,$0F,$25,$36,$17
        .byte   $0F,$0F,$16,$26,$0F,$30,$35,$0F
        .byte   $0F,$26,$16,$06,$0F,$30,$16,$06
        .byte   $0F,$30,$0F,$17,$0F,$30,$35,$0F
        .byte   $0F,$30,$0F,$12,$0F,$0F,$0F,$0F
        .byte   $0F,$0F,$30,$0F,$0F,$30,$35,$0F
        .byte   $0F,$30,$0F,$12,$0F,$0F,$0F,$0F
        .byte   $0F,$15,$35,$0F,$0F,$1A,$35,$0F
        .byte   $0F,$15,$27,$0F,$0F,$1A,$23,$0F
        .byte   $0F,$15,$35,$0F,$0F,$1A,$35,$0F
        .byte   $0F,$15,$27,$0F,$0F,$23,$39,$0F
        .byte   $0F,$16,$30,$28,$0F,$16,$30,$28
        .byte   $0F,$16,$30,$28,$0F,$16,$30,$28
; Returns a random number from 0 to A-1
RandomBelow:
        pha
        jsr     NextRandom
        pha
        jsr     Multiply8x8
LFE00:  pla
        pla
        rts

; ($E6) / ($EA); carry set on divide by zero
Divide16:
        lda     sim_tmp+5
        ora     sim_tmp+4
        bne     @LFE0B
        sec
        rts

@LFE0B:  ldy     #$10
@LFE0D:  rol     sim_tmp
        rol     sim_tmp+1
        rol     sim_tmp+2
        rol     sim_tmp+3
        lda     sim_tmp+2
        sec
        sbc     sim_tmp+4
        sta     sim_tmp+2
        lda     sim_tmp+3
        sbc     sim_tmp+5
        sta     sim_tmp+3
        bcs     @LFE32
        lda     sim_tmp+2
        clc
        adc     sim_tmp+4
        sta     sim_tmp+2
        lda     sim_tmp+3
        adc     sim_tmp+5
        sta     sim_tmp+3
        clc
@LFE32:  dey
        bne     @LFE0D
        rol     sim_tmp
        rol     sim_tmp+1
        clc
        rts

; Operands and result on the stack
Multiply8x8:
        stx     $05A4
        tsx
        lda     sim_busy,x
        sta     $05A2
        sta     MMC5_MUL_B
        lda     sim_busy+1,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     sim_busy,x
        lda     MMC5_MUL_B
        sta     sim_busy+1,x
        ldx     $05A4
        rts

; Operands and result on the stack
Multiply16x8:
        stx     $05A4
        tsx
        lda     sim_busy,x
        sta     $05A2
        sta     MMC5_MUL_B
        lda     sim_busy+1,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     sim_busy,x
        lda     MMC5_MUL_B
        sta     $05A5
        lda     $0105,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A5
        sta     sim_busy+1,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     $0105,x
        ldx     $05A4
        rts

; Operands and result on the stack
Multiply32x8:
        stx     $05A4
        tsx
        lda     sim_busy,x
        sta     $05A2
        sta     MMC5_MUL_B
        lda     sim_busy+1,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     sim_busy,x
        lda     MMC5_MUL_B
        sta     $05A5
        lda     $0105,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A5
        sta     sim_busy+1,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     $05A5
        lda     main_thread_busy,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A5
        sta     $0105,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     $05A5
        lda     $0107,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A5
        sta     main_thread_busy,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     $0107,x
        ldx     $05A4
        rts

; Operands and result on the stack
Multiply16x16:
        stx     $05A4
        tsx
        lda     sim_busy,x
        sta     $05A2
        sta     MMC5_MUL_B
        lda     $0105,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     sim_busy,x
        lda     MMC5_MUL_B
        sta     $05A5
        lda     main_thread_busy,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A5
        sta     $05A5
        lda     MMC5_MUL_B
        adc     #$00
        sta     $05A6
        lda     sim_busy+1,x
        sta     $05A2
        sta     MMC5_MUL_B
        lda     $0105,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A5
        sta     sim_busy+1,x
        lda     MMC5_MUL_B
        adc     $05A6
        sta     $05A6
        lda     #$00
        adc     #$00
        sta     $05A7
        lda     main_thread_busy,x
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     $05A6
        sta     $0105,x
        lda     MMC5_MUL_B
        adc     $05A7
        sta     main_thread_busy,x
        ldx     $05A4
        rts

Unused_FFA2:
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FE,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF
UnknownWords_FFE0:
        .byte   $00,$00,$49,$08,$00,$00,$00,$06
        .byte   $00,$00,$8D,$21,$00,$00,$D0,$88
        .byte   $00,$00,$0B,$A4,$00,$00,$DD,$AE
        .byte   $00,$00
Vectors:
        .word   Nmi
        .word   Reset
        .word   Irq
