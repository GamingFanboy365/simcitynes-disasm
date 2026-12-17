; PRG bank $0F (8 KiB).
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Reset, MainThreadLoop, RunModeStep, BootTagText, Nmi
.export NmiScrollAndThreads, NmiReleaseBusy, NmiTail, ColorCycleTable
.export BitMasks, UpdateScroll, ApplyPpuShadows, SetupScanlineIrq
.export ArmScanlineIrq, DisableScanlineIrq, Irq, IrqReturn, IrqStartTicker
.export WasteTime, WasteTimeRts, IrqEndTicker, IrqBottomSplit, WaitForNmi
.export WaitForInFrame, WaitForFlag13, StoreFlag13, ReadControllers
.export ReadJoypad, DrawMetaspriteFlip, DrawMetaspriteClip, FlushPpuQueue
.export FlushRamQueue, ResetUpdateQueues, HideUnusedSprites, HideAllSprites
.export HideSpritesFromX, ApplyWramWriteState, WramWriteEnable
.export WramWriteDisable, FarCall, JumpToTmp0, FarCallXY, FarCallXYBody
.export JumpToFarcallPtr, AdvanceRamQueuePtr, UploadPalettes
.export UploadPaletteHalf, LoadPalette, FadeIn, FadeInLoop, FadeInLoopEnd
.export DarkenPaletteBuffer, FadeInStep, BrightenTowards, FadeOut
.export FadeOutStep, RenderingOff, RenderingOn, PpuIncrementBy1
.export PpuIncrementBy32, ClearWram, ResetScroll, CopyNametableToWram
.export CopyExramToWram, InitWindowPositions, DefaultWindowPositions
.export SetDefaultChrBanks, InitThreads, SoundSuspend, SoundResume
.export UnpackToVram, UnpackStream, UnpackNextCommand, UnpackAdvance
.export UnpackRepeatByte, UnpackAlternateBytes, UnpackCountUp
.export UnpackVramCopy, VramCopyChunkSize, ReadVramChunk, WriteVramChunk
.export ReverseChunkBits, ReadVramChunkBackward, DrawEventIndicator
.export MetaspritePtrLo, MetaspritePtrHi, MetaspriteData, NextRandom
.export FillNametable, SetPpuIncrement, WriteOnePpuString, WritePpuStrings
.export AddYToTmp0, AddYToTmp2, BgPalettes, SpritePalettes, RandomBelow
.export PopProductHigh, Divide16, Multiply8x8, Multiply16x8, Multiply32x8
.export Multiply16x16, Unused_FFA2, UnknownWords_FFE0, Vectors

; Addresses in other banks
Bank05_8000 = $8000
Bank05_8CC8 = $8CC8
Bank03_ACD6 = $ACD6

; Labels other banks may use (they are auto-imported there).

.segment "BANK0F"

; Power-on and soft reset entry: clears RAM (WRAM too on a cold boot), sets up the MMC5, sound, threads and save RAM, then MainThreadLoop
Reset:  sei
        cld
        ldx     #$00
        stx     PPUCTRL
        stx     PPUMASK
        inx
@wait_vblank:  inc     frame_counter
        lda     PPUSTATUS
        bpl     @wait_vblank
        dex
        bne     @wait_vblank
        dex
        txs
        ldx     #$04
        stx     MMC5_PRG_RAM_BANK
        ldx     #$00
        stx     APUSTATUS
        stx     ppumask_shadow
@check_boot_tag:  lda     BootTagText,x
        bmi     @clear_ram
        cmp     boot_tag,x
        bne     @cold_boot
        inx
        bne     @check_boot_tag
@cold_boot:  jsr     ClearWram
@clear_ram:  ldy     #$07
        sty     tmp0+1
        ldy     #$00
        sty     tmp0
        tya
@clear_loop:  sta     (tmp0),y
        dey
        bne     @clear_loop
        dec     tmp0+1
        bpl     @clear_loop
        ldx     #$00
        ldy     #$04
@write_boot_tag:  lda     BootTagText,x
        sta     boot_tag,x
        inx
        dey
        bne     @write_boot_tag
@wait_reset_combo_released:  jsr     ReadControllers
        lda     pad1_held
        and     #$F0
        cmp     #$F0
        beq     @wait_reset_combo_released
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
        sta     reset_cleared_09
        lda     #$C0
        sta     JOY2_FRAMECTR
        lda     #$00
        sta     MMC5_PCM_MODE
        farcall SoundInitEntry, $00, $F0
        lda     #$80
        sta     music_request
        ldx     #$1F
        lda     #$0F
@black_palette_loop:  sta     palette_buffer,x
        dex
        bpl     @black_palette_loop
        lda     #$03
        sta     MMC5_CHR_MODE
        lda     #$00
        sta     MMC5_CHR_BANK7
        lda     #$02
        sta     MMC5_EXRAM_MODE
        sta     exram_mode_copy
        lda     #$00
        sta     split_mode_copy
        sta     MMC5_SPLIT_MODE
        lda     #$00
        sta     MMC5_SPLIT_SCROLL
        sta     split_scroll_copy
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
@init_budget_loop:  sta     budget_percent,x
        dex
        bpl     @init_budget_loop
        jsr     WramWriteEnable
        farcall CheckSaveRam, $00, $F3
        jsr     WramWriteDisable
        lda     #$FF
        sta     main_thread_busy
        sta     display_busy
        lda     #$01
        sta     MMC5_EXRAM_MODE
        sta     exram_mode_copy
        lda     #$80
        sta     ppuctrl_shadow
        sta     PPUCTRL
        cli
; Main thread: run one step of the current mode, then wait for NMI
MainThreadLoop:
        jsr     RunModeStep
        jsr     WaitForNmi
        jmp     MainThreadLoop

; Called by MainThreadLoop: game_phase 0 runs TitleScreen, 1 runs FrontEndLoop, else InitNewGame, InitThreads and MainModeStep
RunModeStep:
        ldx     game_phase
        bne     @not_title
        lda     #$00
        sta     menu_screen
        jsr     ResetUpdateQueues
        farcall TitleScreen, $F7, $F9
        inc     game_phase
        rts

@not_title:  dex
        bne     @start_game
        jsr     ResetUpdateQueues
        farcall FrontEndLoop, $00, $F1
        rts

@start_game:  jsr     ResetUpdateQueues
        farcall InitNewGame, $00, $FA
        jsr     InitThreads
        farcall MainModeStep, $FC, $FD
        rts

; 'ISHI' + $FF; compared with boot_tag to tell a warm boot from a cold one
BootTagText:
        .byte   $49,$53,$48,$49,$FF
; NMI: sprite DMA, palette upload or colour cycle, window line save, PPU queue, then NmiScrollAndThreads; nested or mid-far-call NMIs do less
Nmi:    pha
        txa
        pha
        tya
        pha
        lda     nmi_busy
        beq     @not_nested
        cli
        jsr     ApplyPpuShadows
        jsr     UpdateScroll
        jsr     SetupScanlineIrq
        jmp     NmiTail

@not_nested:  inc     nmi_busy
        lda     bankswitch_lock
        beq     @normal_frame
        lda     ppumask_shadow
        and     #$18
        beq     @release_busy
        lda     #$02
        sta     OAMDMA
        cli
        jsr     ApplyPpuShadows
        jsr     UpdateScroll
        jsr     SetupScanlineIrq
@release_busy:  jmp     NmiReleaseBusy

@normal_frame:  lda     #$02
        sta     OAMDMA
        cli
        lda     palette_upload_request
        beq     @no_palette_upload
        jsr     UploadPalettes
        lda     #$00
        sta     palette_upload_request
        jsr     ApplyPpuShadows
        lda     window_save_request
        beq     NmiScrollAndThreads
        jsr     CopyNametableToWram
        inc     window_line
        jmp     NmiScrollAndThreads

@no_palette_upload:  lda     display_mode
        bne     @apply_shadows
        ldx     color_cycle_index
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
@apply_shadows:  jsr     ApplyPpuShadows
        lda     window_save_request
        beq     @check_ppu_queue
        jsr     CopyNametableToWram
        inc     window_line
@check_ppu_queue:  lda     ppu_queue_read
        cmp     ppu_queue_write
        beq     NmiScrollAndThreads
        jsr     FlushPpuQueue
; Rest of a normal NMI after the VRAM writes: scroll, title-screen CHR banks, IRQ setup, saves the running thread, reads the pads, then picks the next thread
NmiScrollAndThreads:  jsr     UpdateScroll
        lda     game_phase
        bne     @setup_irq
        lda     chr_bank_copy
        sta     MMC5_CHR_BANK0
        lda     chr_bank_copy+1
        sta     MMC5_CHR_BANK1
        lda     chr_bank_copy+2
        sta     MMC5_CHR_BANK2
        lda     chr_bank_copy+3
        sta     MMC5_CHR_BANK3
@setup_irq:  jsr     SetupScanlineIrq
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
        beq     @run_bank05_sprites
        lda     menu_screen
        cmp     #$01
        bne     @speed_timer
        lda     menu_item
        bne     @speed_timer
@run_bank05_sprites:  lda     bank_8000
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
        beq     @after_movers
        pha
        jsr     Bank05_8CC8
        pla
        bne     @check_movers
        jsr     DrawEventIndicator
@check_movers:  lda     movers_active
        beq     @after_movers
        jsr     Bank05_8000
@after_movers:  lda     display_mode
        beq     @maybe_hide_sprites
        lda     movers_active
        bne     @maybe_hide_sprites
@maybe_hide_sprites:  lda     menu_screen_on
        bne     @restore_banks
        jsr     HideUnusedSprites
@restore_banks:  pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
@speed_timer:  lda     fixed_screen
        bne     @pick_thread
        lda     game_speed
        cmp     #$03
        bne     @not_stopped
        lda     #$00
        sta     anim_request
        beq     @pick_thread
@not_stopped:  lda     anim_request
        bne     @check_tick
        inc     sim_tick_counter
@check_tick:  lda     sim_tick_counter
        ldx     game_speed
        bne     @fast_speed_mask
        and     #$7F
        bne     @pick_thread
        beq     @tick_due
@fast_speed_mask:  and     #$1F
        bne     @pick_thread
@tick_due:  lda     #$FF
        sta     anim_request
        sta     main_thread_busy
@pick_thread:  lda     layer_wait_request
        bpl     @no_pending_wait
        and     #$7F
        tay
        ldx     #$00
        cmp     #$08
        bcc     @test_sim_busy_bit
        inx
@test_sim_busy_bit:  lda     BitMasks,y
        and     sim_busy,x
        bne     @pick_second
        lda     layer_wait_request
        and     #$7F
        sta     layer_wait_request
        lda     #$01
        sta     main_thread_busy
        bne     @pick_main
@no_pending_wait:  lda     main_thread_busy
        ora     pad1_held
        bne     @pick_main
        ldx     #$00
        ldy     menu_item
        cpy     #$08
        bcc     @test_updated_bit
        inx
@test_updated_bit:  lda     BitMasks,y
        and     sim_updated,x
        beq     @pick_second
        ldy     #$00
        sty     sim_updated
        sty     sim_updated+1
        iny
        sty     layer_updated
        sty     main_thread_busy
@pick_main:  ldx     #$00
        beq     @switch_thread
@pick_second:  ldx     #$00
        stx     main_thread_busy
        inx
@switch_thread:  stx     current_thread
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
        beq     @flush_ram_queue
        jsr     WaitForInFrame
@flush_ram_queue:  jsr     FlushRamQueue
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
        beq     @check_ticker
        lda     mul_b_shadow
        sta     MMC5_MUL_B
        lda     mul_a_shadow
        sta     MMC5_MUL_A
@check_ticker:  lda     quake_timer
        ora     input_lock_timer
        bne     @advance_color_cycle
        lda     ticker_active
        beq     @advance_color_cycle
        lda     #$F3
        sta     MMC5_PRG_BANK_A000
        lda     #$F7
        sta     MMC5_PRG_BANK_8000
        jsr     Bank03_ACD6
        lda     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     bank_8000
        sta     MMC5_PRG_BANK_8000
@advance_color_cycle:  inc     color_cycle_index
        lda     color_cycle_index
        cmp     #$28
        bcc     @check_soft_reset
        lda     #$00
        sta     color_cycle_index
@check_soft_reset:  lda     pad1_held
        and     #$F0
        cmp     #$F0
        bne     @count_seconds
        jmp     Reset

@count_seconds:  inc     frames_in_second
        lda     frames_in_second
        cmp     #$3C
        bcc     @frame_done
        inc     second_counter
        lda     #$00
        sta     frames_in_second
@frame_done:  lda     #$FF
        sta     frame_done
        pla
        tay
        pla
        tax
        pla
        rti

; Colour Nmi writes to palette entry $3F11 when display_mode is 0, indexed by color_cycle_index 0-39
ColorCycleTable:
        .byte   $36,$36,$36,$36,$36,$36,$26,$26
        .byte   $26,$26,$26,$26,$16,$16,$16,$16
        .byte   $16,$16,$16,$16,$06,$06,$06,$06
        .byte   $06,$06,$16,$16,$16,$16,$16,$16
        .byte   $16,$16,$26,$26,$26,$26,$26,$26
; $01 up to $80, then $01, $02, $04 again, so Nmi can index bits 0-10 of a 2-byte flag word
BitMasks:
        .byte   $01,$02,$04,$08,$10,$20,$40,$80
        .byte   $01,$02,$04
; Writes PPUSCROLL, including the screen shake
UpdateScroll:
        lda     fixed_screen
        ldx     #$00
        asl     a
        bcs     @write_scroll
        lda     display_mode
        cmp     #$03
        bne     @map_scroll
        lda     #$00
        tax
        beq     @write_scroll
@map_scroll:  lda     scroll_x
        asl     a
        asl     a
        ldx     menu_request
        bne     @set_x
        ldx     quake_timer
        beq     @set_x
        sta     nmi_ptr
        lda     frame_counter
        and     #$03
        bne     @no_quake_tick
        dec     quake_timer
@no_quake_tick:  lda     frame_counter
        and     #$0F
        cmp     #$08
        lda     nmi_ptr
        bcs     @shake_right
        sec
        sbc     #$02
        jmp     @set_x

@shake_right:  clc
        adc     #$02
@set_x:  tax
        lda     scroll_y
        asl     a
        asl     a
        sec
        sbc     #$38
        bcs     @reset_latch
        adc     #$F0
@reset_latch:  ldy     PPUSTATUS
@write_scroll:  stx     PPUSCROLL
        sta     PPUSCROLL
        rts

; Copies ppuctrl_shadow/ppumask_shadow to the PPU
ApplyPpuShadows:
        lda     ppuctrl_shadow
        sta     PPUCTRL
        lda     ppumask_shadow
        sta     PPUMASK
        rts

; Called by Nmi: IRQ at scanline 30 (ticker split) in display mode 0, at 222 in others; none in mode 3 or on a fixed screen with menu_screen 2 or more
SetupScanlineIrq:
        lda     fixed_screen
        beq     @check_display_mode
        lda     menu_screen
        and     #$FE
        bne     DisableScanlineIrq
@check_display_mode:  lda     display_mode
        bne     @bottom_split_only
        lda     #$00
        sta     irq_state
        lda     #$1E
        sta     MMC5_IRQ_SCANLINE
        lda     #$80
        sta     MMC5_IRQ_STATUS
        rts

@bottom_split_only:  cmp     #$03
        beq     DisableScanlineIrq
        lda     #$02
        sta     irq_state
        lda     #$DE
        sta     MMC5_IRQ_SCANLINE
; Tail of SetupScanlineIrq: writes $80 to MMC5_IRQ_STATUS to enable the scanline IRQ
ArmScanlineIrq:
        lda     #$80
        sta     MMC5_IRQ_STATUS
        rts

; writes 0 to MMC5_IRQ_STATUS (no split on this screen); tail of SetupScanlineIrq
DisableScanlineIrq:  lda     #$00
        sta     MMC5_IRQ_STATUS
        rts

; MMC5 scanline IRQ: status-bar split
Irq:    pha
        txa
        pha
        tya
        pha
        lda     MMC5_IRQ_STATUS
        lda     irq_state
        beq     IrqStartTicker
        cmp     #$01
        beq     IrqEndTicker
        cmp     #$02
        beq     IrqBottomSplit
; Restores Y, X, A and does RTI
IrqReturn:  pla
        tay
        pla
        tax
        pla
        rti

; IRQ state 0 (scanline 30): sets the ticker line's scroll (ticker_scroll_x), arms the next IRQ at scanline 38
IrqStartTicker:  jsr     WasteTime
        jsr     WasteTime
        lda     ticker_scroll_x
        ldx     #$00
        sta     PPUSCROLL
        stx     PPUSCROLL
        lda     #$01
        sta     irq_state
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

; IRQ state 1 (scanline 38): restores the map scroll (UpdateScroll), arms the next IRQ at scanline 222
IrqEndTicker:  jsr     WasteTime
        jsr     UpdateScroll
        lda     #$02
        sta     irq_state
        lda     #$DE
        sta     MMC5_IRQ_SCANLINE
        lda     #$80
        sta     MMC5_IRQ_STATUS
        jmp     IrqReturn

; IRQ state 2 (scanline 222): stops IRQs, waits a fixed time, hides the background (PPUMASK bit 3), then CopyExramToWram if window_save_request
IrqBottomSplit:  lda     #$00
        sta     MMC5_IRQ_STATUS
        lda     APUSTATUS
        and     #$10
        bne     @delay
        nop
        cmp     ppuctrl_shadow
@delay:  ldx     #$15
@delay_loop:  dex
        nop
        bne     @delay_loop
        lda     ppumask_shadow
        and     #$F7
        sta     PPUMASK
        lda     window_save_request
        beq     @done
        jsr     CopyExramToWram
@done:  jmp     IrqReturn

; Clears frame_done and spins until NmiTail sets it
WaitForNmi:
        lda     #$00
        sta     frame_done
@wait:  lda     frame_done
        beq     @wait
        rts

; Spins until MMC5_IRQ_STATUS reports in-frame
WaitForInFrame:
        lda     MMC5_IRQ_STATUS
        and     #$40
        beq     WaitForInFrame
        rts

; Not called from anywhere found so far
WaitForFlag13:
        lda     wait_flag
        beq     WaitForFlag13
        lda     #$00
; Stores A in wait_flag; tail of WaitForFlag13
StoreFlag13:
        sta     wait_flag
        rts

; Called by Nmi: reads both pads until two reads agree; sets pad1_held, pad1_pressed, pad1_repeat; pad 1 is 0 while input_lock_timer runs or in a quake
ReadControllers:
        lda     display_mode
        bne     @check_input_lock
        lda     fixed_screen
        bmi     @check_input_lock
        lda     menu_request
        bne     @check_input_lock
        lda     quake_timer
        bne     @clear_pads
@check_input_lock:  ldx     input_lock_timer
        beq     @read_pad2
        dex
        stx     input_lock_timer
@clear_pads:  lda     #$00
        sta     pad1_held
        sta     pad1_pressed
        sta     pad1_repeat
        rts

@read_pad2:  ldx     #$01
        jsr     ReadJoypad
        sta     nmi_ptr
        jsr     ReadJoypad
        cmp     nmi_ptr
        bne     @read_pad2
        sta     pad2_held
        ldx     #$00
        lda     pad1_held
        sta     pad1_previous
        jsr     ReadJoypad
        sta     nmi_ptr
@read_pad1_again:  jsr     ReadJoypad
        cmp     nmi_ptr
        beq     @pad1_stable
        sta     nmi_ptr
        jmp     @read_pad1_again

@pad1_stable:  tax
        bpl     @normal_repeat_rate
        ldx     #$08
        bne     @set_repeat_rate
@normal_repeat_rate:  ldx     #$04
@set_repeat_rate:  stx     pad1_repeat_rate
        cmp     #$00
        beq     @nothing_held
        cmp     pad1_held
        beq     @same_as_before
        eor     pad1_held
        and     nmi_ptr
        sta     pad1_pressed
        sta     pad1_repeat
        cmp     #$00
        beq     @store_held
        lda     #$08
        sta     pad1_repeat_timer
        jmp     @store_held

@same_as_before:  lda     #$00
        sta     pad1_pressed
        dec     pad1_repeat_timer
        bne     @store_repeat
        lda     pad1_repeat_rate
        sta     pad1_repeat_timer
        lda     nmi_ptr
@store_repeat:  sta     pad1_repeat
        jmp     @store_held

@nothing_held:  lda     #$00
        sta     pad1_pressed
        sta     pad1_repeat
@store_held:  lda     nmi_ptr
        sta     pad1_held
        rts

; X = port (0 or 1); returns buttons in A: A,B,Sel,Start,Up,Down,Left,Right = bits 7..0
ReadJoypad:
        ldy     #$08
        lda     #$01
        sta     JOY1
        lda     #$00
        sta     JOY1
@bit_loop:  pha
        lda     JOY1,x
        sta     joypad_bit
        lsr     a
        ora     joypad_bit
        lsr     a
        pla
        rol     a
        dey
        bne     @bit_loop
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
@piece_loop:  lda     (tmp0),y
        cmp     #$80
        beq     @done
        lda     sprite_attr
        asl     a
        lda     (tmp0),y
        iny
        bcc     @add_y
        eor     #$FF
        sbc     #$06
@add_y:  clc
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
        bcc     @add_x
        eor     #$FF
        sbc     #$06
@add_x:  clc
        adc     sprite_x
        sta     oam_buffer,x
        inx
        jmp     @piece_loop

@done:  stx     oam_used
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
@piece_loop:  lda     (tmp0),y
        cmp     #$80
        beq     @done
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
        bcc     @hide_piece
        cmp     #$F8
        bcc     @store_x
@hide_piece:  lda     #$F4
        dex
        dex
        dex
        sta     oam_buffer,x
        jmp     @piece_loop

@store_x:  sta     oam_buffer,x
        inx
        jmp     @piece_loop

@done:  stx     oam_used
        pla
        sta     bank_8000
        sta     MMC5_PRG_BANK_8000
        rts

; Sends up to two queued PPU writes from ppu_queue
FlushPpuQueue:
        lda     display_mode
        bne     @start
        lda     fixed_screen
        bmi     @start
        lda     menu_request
        bne     @start
        lda     quake_timer
        beq     @start
        rts

@start:  ldx     ppu_queue_read
        lda     #$02
        sta     nmi_ptr
@entry_loop:  cpx     ppu_queue_write
        beq     @done
        dec     nmi_ptr
        bmi     @done
        lda     ppu_queue,x
        inx
        ldy     ppu_queue,x
        inx
        sty     PPUADDR
        sta     PPUADDR
        lda     ppu_queue,x
        bmi     @vertical
        jsr     PpuIncrementBy1
        jmp     @set_count

@vertical:  jsr     PpuIncrementBy32
        and     #$7F
@set_count:  tay
        inx
@byte_loop:  lda     ppu_queue,x
        inx
        sta     PPUDATA
        dey
        bne     @byte_loop
        beq     @entry_loop
@done:  stx     ppu_queue_read
        jmp     ResetScroll

; Applies up to two queued memory writes from ram_queue
FlushRamQueue:
        lda     display_mode
        bne     @start
        lda     fixed_screen
        bmi     @start
        lda     menu_request
        bne     @start
        lda     quake_timer
        beq     @start
        rts

@start:  ldx     ram_queue_read
        lda     #$02
        sta     nmi_tmp
@entry_loop:  cpx     ram_queue_write
        beq     @done
        dec     nmi_tmp
        bmi     @done
        lda     ram_queue,x
        inx
        ldy     ram_queue,x
        inx
        sta     nmi_ptr
        sty     nmi_ptr+1
        ldy     #$00
        lda     ram_queue,x
        bpl     @set_step
        and     #$7F
        ldy     #$FF
@set_step:  inx
        sty     nmi_tmp+2
        sta     nmi_tmp+1
        ldy     #$00
@byte_loop:  lda     ram_queue,x
        inx
        sta     (nmi_ptr),y
        jsr     AdvanceRamQueuePtr
        dec     nmi_tmp+1
        bne     @byte_loop
        beq     @entry_loop
@done:  stx     ram_queue_read
        rts

; Empties the PPU and RAM update queues (all four indexes to 0)
ResetUpdateQueues:
        lda     #$00
        sta     ppu_queue_read
        sta     ppu_queue_write
        sta     ram_queue_read
        sta     ram_queue_write
        rts

; Moves the OAM entries from oam_used on off screen
HideUnusedSprites:
        ldx     oam_used
        bne     HideSpritesFromX
; Moves all 64 OAM entries off screen (Y = $F4)
HideAllSprites:
        ldx     #$00
; moves OAM entries from X to the end off screen (Y=$F4); shared tail of HideUnusedSprites/HideAllSprites
HideSpritesFromX:  lda     #$F4
@loop:  sta     oam_buffer,x
        inx
        inx
        inx
        inx
        bne     @loop
        rts

; Called by Nmi when it switches threads: PRG RAM writes on or off to match wram_write_enabled
ApplyWramWriteState:
        lda     wram_write_enabled
        bne     WramWriteEnable
        beq     WramWriteDisable
; Allows PRG RAM writes (MMC5 protect registers 2, 1) and sets wram_write_enabled to $FF; keeps A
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

; Blocks PRG RAM writes (MMC5 protect registers 1, 2) and clears wram_write_enabled; keeps A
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

; jmp (tmp0): FarCall JSRs here to call its target
JumpToTmp0:
        jmp     (tmp0)

; Like FarCall, but passes X/Y through $EE/$EF
FarCallXY:
        stx     nibble_ptr
        sty     nibble_ptr+1
        dec     bankswitch_lock
; inside FarCallXY after it saves X/Y and locks banking; no JSR/JMP reaches it (see notes)
FarCallXYBody:  pla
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
        ldx     nibble_ptr
        ldy     nibble_ptr+1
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

; Re-enables bank switching and jumps to farcall_ptr; FarCallXYBody JSRs here
JumpToFarcallPtr:
        inc     bankswitch_lock
        jmp     (farcall_ptr)

; FlushRamQueue: moves nmi_ptr on by 1, or by 32 when nmi_tmp+2 is set
AdvanceRamQueuePtr:
        lda     nmi_tmp+2
        bne     @step_32
        inc     nmi_ptr
        bne     @done
        inc     nmi_ptr+1
@done:  rts

@step_32:  lda     nmi_ptr
        clc
        adc     #$20
        sta     nmi_ptr
        lda     nmi_ptr+1
        adc     #$00
        sta     nmi_ptr+1
        rts

; A bit 0: sprite half, bit 1: background half
UploadPalettes:
        jsr     PpuIncrementBy1
        lsr     a
        bcc     @check_bg
        pha
        ldy     #$10
        jsr     UploadPaletteHalf
        pla
@check_bg:  lsr     a
        bcc     @done
        ldy     #$00
        jsr     UploadPaletteHalf
@done:  rts

; Y = 0 (background) or $10 (sprites): writes those 16 bytes of palette_buffer to $3F00+Y, then sets the PPU address to 0
UploadPaletteHalf:
        ldx     #$3F
        stx     PPUADDR
        sty     PPUADDR
        ldx     #$10
@loop:  lda     palette_buffer,y
        sta     PPUDATA
        iny
        dex
        bne     @loop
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
        bmi     @sprite_palette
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
        bne     @copy
@sprite_palette:  ldx     #$10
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
@copy:  lda     #$10
        sta     tmp2
        ldy     #$00
@loop:  lda     (tmp0),y
        iny
        sta     palette_buffer,x
        inx
        dec     tmp2
        bne     @loop
        rts

; Loads palettes bg_palette and sprite_palette darkened, then brightens them in 4 steps of 5 frames; holds main_thread_busy meanwhile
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
; loop top of FadeIn: request upload, wait 5 frames, FadeInStep
FadeInLoop:  lda     #$05
        sta     tmp0+1
        lda     #$03
        sta     palette_upload_request
@wait_frames:  jsr     WaitForNmi
        dec     tmp0+1
        bne     @wait_frames
        jsr     FadeInStep
; FadeIn's step counter (dec tmp0); no JSR/JMP reaches it from outside (see notes)
FadeInLoopEnd:  dec     tmp0
        bne     FadeInLoop
        pla
        sta     main_thread_busy
        rts

; Keeps only the low nibble of all 32 palette_buffer colours (the darkest shade of each)
DarkenPaletteBuffer:
        ldx     #$1F
@loop:  lda     palette_buffer,x
        and     #$0F
        sta     palette_buffer,x
        dex
        bpl     @loop
        rts

; One FadeIn step: brightens both halves of palette_buffer by $10 toward palettes bg_palette and sprite_palette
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

; Adds $10 to each of 16 colours at (tmp4) that differs from the colour at (tmp2)
BrightenTowards:
        ldx     #$10
        ldy     #$00
@loop:  lda     (tmp4),y
        cmp     (tmp2),y
        beq     @next
        clc
        adc     #$10
        sta     (tmp4),y
@next:  iny
        dex
        bne     @loop
        rts

; Darkens palette_buffer to black in 5 steps, 5 frames apart; holds main_thread_busy meanwhile
FadeOut:
        lda     main_thread_busy
        pha
        lda     #$01
        sta     main_thread_busy
        jsr     FadeOutStep
        lda     #$04
        sta     tmp0
@step_loop:  lda     #$05
        sta     tmp0+1
        lda     #$03
        sta     palette_upload_request
@wait_frames:  jsr     WaitForNmi
        dec     tmp0+1
        bne     @wait_frames
        jsr     FadeOutStep
        dec     tmp0
        bne     @step_loop
        pla
        sta     main_thread_busy
        rts

; Subtracts $10 from all 32 palette_buffer colours; one that goes below 0 becomes black ($0F)
FadeOutStep:
        ldx     #$1F
@loop:  lda     palette_buffer,x
        sec
        sbc     #$10
        bcc     @clamp_black
        sta     palette_buffer,x
        bcs     @next
@clamp_black:  lda     #$0F
        sta     palette_buffer,x
@next:  dex
        bpl     @loop
        rts

; Clears PPUMASK bits 1-4 (background and sprites) in ppumask_shadow, waits for NMI, then writes PPUMASK; keeps A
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

; Sets PPUMASK bits 1-4 (background and sprites) in ppumask_shadow and waits for NMI to apply it; keeps A
RenderingOn:
        pha
        lda     ppumask_shadow
        ora     #$1E
        sta     ppumask_shadow
        jsr     WaitForNmi
        pla
        rts

; Writes ppuctrl_shadow with bit 2 clear to PPUCTRL (VRAM address step 1); keeps A
PpuIncrementBy1:
        pha
        lda     ppuctrl_shadow
        and     #$FB
        sta     PPUCTRL
        pla
        rts

; Writes ppuctrl_shadow with bit 2 set to PPUCTRL (VRAM address step 32); keeps A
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
@loop:  sta     (tmp0),y
        iny
        bne     @count
        inc     tmp0+1
@count:  dec     tmp2
        bne     @loop
        dec     tmp2+1
        bpl     @loop
        jmp     WramWriteDisable

; Reads PPUSTATUS to reset the address latch, then writes scroll 0, 0
ResetScroll:
        lda     PPUSTATUS
        lda     #$00
        sta     PPUSCROLL
        sta     PPUSCROLL
        rts

; Nmi while window_save_request is set: saves the nametable line under a window to window_save_tiles (slot 1: $7D40)
CopyNametableToWram:
        jsr     WramWriteEnable
        lda     window_line_run
        sta     window_save_count
        lda     window_line_rest
        sta     window_save_wrap_count
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tax
        ldy     window_slot
        lda     window_by_columns,y
        bne     @by_column
        jsr     PpuIncrementBy1
        ldy     window_line_addr
        lda     fixed_screen
        beq     @nt_2000
        lda     window_line_addr+1
        ora     #$24
        bne     @set_addr
@nt_2000:  lda     window_line_addr+1
        ora     #$20
@set_addr:  sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
@row_loop:  lda     window_slot
        beq     @to_slot0
        lda     PPUDATA
        sta     $7D40,x
        jmp     @next_tile

@to_slot0:  lda     PPUDATA
        sta     window_save_tiles,x
@next_tile:  inx
        dec     window_save_count
        bne     @row_loop
        lda     window_save_wrap_count
        beq     @done
        sta     window_save_count
        lda     #$00
        sta     window_save_wrap_count
        lda     window_line_addr
        and     #$E0
        tay
        lda     fixed_screen
        beq     @wrap_nt_2000
        lda     window_line_addr+1
        ora     #$24
        bne     @set_wrap_addr
@wrap_nt_2000:  lda     window_line_addr+1
        ora     #$20
@set_wrap_addr:  sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
        jmp     @row_loop

@done:  jsr     WramWriteDisable
        jmp     UpdateScroll

@by_column:  jsr     PpuIncrementBy32
        ldy     window_line_addr
        lda     fixed_screen
        beq     @col_nt_2000
        lda     window_line_addr+1
        ora     #$24
        bne     @col_set_addr
@col_nt_2000:  lda     window_line_addr+1
        ora     #$20
@col_set_addr:  sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
@col_loop:  lda     window_slot
        beq     @col_to_slot0
        lda     PPUDATA
        sta     $7D40,x
        jmp     @col_next_tile

@col_to_slot0:  lda     PPUDATA
        sta     window_save_tiles,x
@col_next_tile:  inx
        dec     window_save_count
        bne     @col_loop
        lda     window_save_wrap_count
        beq     @done
        sta     window_save_count
        lda     #$00
        sta     window_save_wrap_count
        lda     fixed_screen
        beq     @col_wrap_nt_2000
        lda     window_line_addr
        and     #$1F
        ldy     #$24
        bne     @col_set_wrap_addr
@col_wrap_nt_2000:  lda     window_line_addr
        and     #$1F
        ldy     #$20
@col_set_wrap_addr:  sty     PPUADDR
        sta     PPUADDR
        lda     PPUDATA
        jmp     @col_loop

; IrqBottomSplit while window_save_request is set: saves the ExRAM line under a window to window_save_exram (slot 1: $7F20)
CopyExramToWram:
        jsr     WramWriteEnable
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     window_line_run
        sta     window_save_count
        lda     window_line_rest
        sta     window_save_wrap_count
        lda     window_line_addr
        sta     window_exram_ptr
        lda     window_line_addr+1
        ora     #$5C
        sta     window_exram_ptr+1
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tax
        ldy     window_slot
        lda     window_by_columns,y
        bne     @by_column
        ldy     #$00
@row_loop:  lda     window_slot
        beq     @to_slot0
        lda     (window_exram_ptr),y
        sta     $7F20,x
        jmp     @next

@to_slot0:  lda     (window_exram_ptr),y
        sta     window_save_exram,x
@next:  inx
        inc     window_exram_ptr
        bne     @no_carry
        inc     window_exram_ptr+1
@no_carry:  dec     window_save_count
        bne     @row_loop
        lda     window_save_wrap_count
        beq     @done
        sta     window_save_count
        lda     #$00
        sta     window_save_wrap_count
        lda     window_line_addr
        and     #$E0
        sta     window_exram_ptr
        lda     window_line_addr+1
        ora     #$5C
        sta     window_exram_ptr+1
        bne     @row_loop
@done:  lda     #$01
        sta     MMC5_EXRAM_MODE
        jmp     WramWriteDisable

@by_column:  ldy     #$00
@col_loop:  lda     window_slot
        beq     @col_to_slot0
        lda     (window_exram_ptr),y
        sta     $7F20,x
        jmp     @col_next

@col_to_slot0:  lda     (window_exram_ptr),y
        sta     window_save_exram,x
@col_next:  inx
        lda     window_exram_ptr
        clc
        adc     #$20
        sta     window_exram_ptr
        bcc     @col_no_carry
        inc     window_exram_ptr+1
@col_no_carry:  dec     window_save_count
        bne     @col_loop
        lda     window_save_wrap_count
        beq     @done
        sta     window_save_count
        lda     #$00
        sta     window_save_wrap_count
        lda     window_line_addr
        and     #$1F
        sta     window_exram_ptr
        lda     #$5C
        sta     window_exram_ptr+1
        jmp     @col_loop

; Called by Reset: copies DefaultWindowPositions to window_positions
InitWindowPositions:
        ldx     #$0B
@loop:  lda     DefaultWindowPositions,x
        sta     window_positions,x
        dex
        bpl     @loop
        rts

; Starting tile x, y of menu windows 0-5: (2,7), (4,7), (6,7), (8,7), (10,7), (12,7)
DefaultWindowPositions:
        .byte   $02,$07,$04,$07,$06,$07,$08,$07
        .byte   $0A,$07,$0C,$07
; Sets CHR banks 0, 2 and 3 (and chr_bank_copy) to $34, $3A and $37; bank 1 is left as it is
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
        sta     thread2_start_frame+2
        lda     #$00
        sta     thread_bank_8000+1
        sta     thread2_start_frame+1
        sta     thread2_start_frame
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

; Stops the DMC (APUSTATUS bit 4) and sets sound_flags bit 7 so no sample starts; UnpackToVram calls it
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

; Clears sound_flags bit 7 so samples may play again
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
        sta     unpack_streams_left
@stream_loop:  iny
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
        dec     unpack_streams_left
        bne     @stream_loop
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
        bne     @not_end
        rts

@not_end:  and     #$E0
        cmp     #$E0
        bne     @short_command
        lda     (tmp6),y
        asl     a
        asl     a
        asl     a
        and     #$E0
        pha
        lda     (tmp6),y
        iny
        and     #$03
        sta     unpack_count+1
        lda     (tmp6),y
        iny
        sta     unpack_count
        inc     unpack_count
        bne     @have_long_count
        inc     unpack_count+1
@have_long_count:  bne     @dispatch
@short_command:  pha
        lda     (tmp6),y
        iny
        and     #$1F
        clc
        adc     #$01
        sta     unpack_count
        lda     #$00
        sta     unpack_count+1
@dispatch:  pla
        bpl     @write_command
        jmp     UnpackVramCopy

@write_command:  ldx     tmp2+1
        stx     PPUADDR
        ldx     tmp2
        stx     PPUADDR
        ldx     unpack_count+1
        stx     unpack_tmp
        ldx     unpack_count
        bne     @pick_mode
        dec     unpack_tmp
@pick_mode:  cmp     #$20
        beq     UnpackRepeatByte
        cmp     #$40
        beq     UnpackAlternateBytes
        cmp     #$60
        beq     UnpackCountUp
@literal_loop:  lda     (tmp6),y
        iny
        bne     @literal_store
        inc     tmp6+1
@literal_store:  sta     PPUDATA
        dex
        bne     @literal_loop
        dec     unpack_tmp
        bpl     @literal_loop
; Shared tail of the write commands: moves tmp6 past the data and tmp2 past the bytes written
UnpackAdvance:  tya
        clc
        adc     tmp6
        sta     tmp6
        bcc     @advance_dest
        inc     tmp6+1
@advance_dest:  lda     tmp2
        clc
        adc     unpack_count
        sta     tmp2
        lda     tmp2+1
        adc     unpack_count+1
        sta     tmp2+1
        jmp     UnpackNextCommand

; command $20: writes one data byte count times
UnpackRepeatByte:  lda     (tmp6),y
        iny
@loop:  sta     PPUDATA
        dex
        bne     @loop
        dec     unpack_tmp
        bpl     @loop
        jmp     UnpackAdvance

; command $40: writes two data bytes in turn, count pairs
UnpackAlternateBytes:  lda     (tmp6),y
        iny
        sta     PPUDATA
        lda     (tmp6),y
        dey
        sta     PPUDATA
        dex
        bne     UnpackAlternateBytes
        dec     unpack_tmp
        bpl     UnpackAlternateBytes
        iny
        iny
        asl     unpack_count
        rol     unpack_count+1
        jmp     UnpackAdvance

; command $60: writes the data byte, adding 1 each time
UnpackCountUp:  lda     (tmp6),y
        iny
@loop:  sta     PPUDATA
        clc
        adc     #$01
        dex
        bne     @loop
        dec     unpack_tmp
        bpl     @loop
        jmp     UnpackAdvance

; Commands $80/$A0/$C0: copies earlier VRAM (tmp4 + offset) to tmp2 in chunks of up to 256, plain, bit-reversed or backwards
UnpackVramCopy:  pha
        lda     (tmp6),y
        iny
        sta     unpack_src+1
        lda     (tmp6),y
        iny
        clc
        adc     tmp4
        sta     unpack_src
        lda     tmp4+1
        adc     unpack_src+1
        sta     unpack_src+1
        tya
        clc
        adc     tmp6
        sta     tmp6
        bcc     @adjust_count
        inc     tmp6+1
@adjust_count:  lda     unpack_count
        bne     @pick_mode
        dec     unpack_count+1
@pick_mode:  pla
        cmp     #$80
        beq     @plain_copy
        cmp     #$A0
        beq     @reversed_copy
        cmp     #$C0
        beq     @backward_copy
@plain_copy:  jsr     VramCopyChunkSize
        jsr     ReadVramChunk
        jsr     WriteVramChunk
        inc     unpack_src+1
        dec     unpack_count+1
        bpl     @plain_copy
        jmp     UnpackNextCommand

@reversed_copy:  jsr     VramCopyChunkSize
        jsr     ReadVramChunk
        jsr     ReverseChunkBits
        jsr     WriteVramChunk
        inc     unpack_src+1
        dec     unpack_count+1
        bpl     @reversed_copy
        jmp     UnpackNextCommand

@backward_copy:  jsr     VramCopyChunkSize
        jsr     ReadVramChunkBackward
        jsr     WriteVramChunk
        dec     unpack_count+1
        bpl     @backward_copy
        jmp     UnpackNextCommand

; $05AF = bytes in this chunk: the low count if the high count is 0, else 0 (256)
VramCopyChunkSize:  ldx     unpack_count
        lda     unpack_count+1
        beq     @store
        ldx     #$00
@store:  stx     unpack_chunk_size
        rts

; Reads $05AF bytes of VRAM at $05AC/$05AB into ppu_queue (used as scratch), last byte at the lowest index
ReadVramChunk:  lda     unpack_src+1
        sta     PPUADDR
        lda     unpack_src
        sta     PPUADDR
        lda     PPUDATA
@loop:  lda     PPUDATA
        sta     ppu_queue,x
        dex
        bne     @loop
        rts

; Writes the chunk in ppu_queue to VRAM at tmp2 and advances tmp2
WriteVramChunk:  ldx     unpack_chunk_size
        lda     tmp2+1
        sta     PPUADDR
        lda     tmp2
        sta     PPUADDR
@loop:  lda     ppu_queue,x
        sta     PPUDATA
        dex
        bne     @loop
        dec     unpack_chunk_size
        lda     unpack_chunk_size
        sec
        adc     tmp2
        sta     tmp2
        bcc     @done
        inc     tmp2+1
@done:  rts

; Mirrors the bit order of every byte in the ppu_queue chunk
ReverseChunkBits:  ldx     unpack_chunk_size
@byte_loop:  lda     ppu_queue,x
        sta     unpack_tmp
        ldy     #$08
@bit_loop:  asl     unpack_tmp
        ror     a
        dey
        bne     @bit_loop
        sta     ppu_queue,x
        dex
        bne     @byte_loop
        rts

; Moves the source $05AB/$05AC back by X bytes and reads that much VRAM into ppu_queue, so WriteVramChunk writes it reversed
ReadVramChunkBackward:  stx     unpack_tmp
        dec     unpack_tmp
        lda     unpack_src
        clc
        sbc     unpack_tmp
        sta     unpack_src
        tay
        lda     unpack_src+1
        sbc     #$00
        sta     unpack_src+1
        sta     PPUADDR
        sty     PPUADDR
        lda     PPUDATA
        lda     PPUDATA
        ldx     #$00
@loop:  inx
        lda     PPUDATA
        sta     ppu_queue,x
        cpx     unpack_chunk_size
        bne     @loop
        rts

; While event_pending is set, adds a 2x2 sprite marker (tiles $1F $2F $3E $3F; attributes left as they are) at x $80-$88, y $28-$30 on the top panel
DrawEventIndicator:
        lda     event_pending
        bne     @draw
        rts

@draw:  ldx     oam_used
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
        lda     event_flash_timer
        bne     @flash
        lda     #$00
        beq     @set_palette
@flash:  lda     #$02
        dec     event_flash_timer
        bne     @set_palette
        lda     #$00
        sta     event_pending
@set_palette:  sta     oam_buffer+2,x
        sta     oam_buffer+6,x
        sta     oam_buffer+10,x
        sta     oam_buffer+14,x
        txa
        clc
        adc     #$10
        sta     oam_used
        rts

; Low bytes of the address of metasprites 0-168 (format in docs/bank08.md)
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
; High bytes of the address of metasprites 0-168; 0 for the 8 unused entries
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
; The metasprites kept in this bank: 4-byte sprites (Y, tile, attributes, X), each list ended by $80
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
@loop:  sta     PPUDATA
        dey
        bne     @loop
        dex
        bne     @loop
        jmp     ResetScroll

; Carry set = +32, clear = +1
SetPpuIncrement:
        pha
        lda     ppuctrl_shadow
        ora     #$04
        bcs     @store
        and     #$FB
@store:  sta     PPUCTRL
        pla
        rts

; body of WritePpuStrings: address, flags byte (bit 7 = step 32, bit 6 = repeat one byte, low 6 bits = length), data; then advances tmp0
WriteOnePpuString:  sta     PPUADDR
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
        bcc     @byte_loop
        iny
@byte_loop:  bcs     @write_byte
        iny
@write_byte:  lda     (tmp0),y
        sta     PPUDATA
        dex
        bne     @byte_loop
        iny
        jsr     AddYToTmp0
; tmp0 = pointer to PPU string list
WritePpuStrings:
        ldy     #$00
        lda     (tmp0),y
        bne     WriteOnePpuString
        jmp     ResetScroll

; tmp0 = tmp0 + Y; WriteOnePpuString uses it to step past the string it wrote
AddYToTmp0:
        tya
        clc
        adc     tmp0
        sta     tmp0
        bcc     @done
        inc     tmp0+1
@done:  rts

; Not called from anywhere found so far
AddYToTmp2:
        tya
        clc
        adc     tmp2
        sta     tmp2
        bcc     @done
        inc     tmp2+1
@done:  rts

; 20 background palette sets of 16 colours; LoadPalette copies set A to palette_buffer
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
; 12 sprite palette sets of 16 colours; LoadPalette copies set A - $80 to palette_buffer + $10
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
; tail of RandomBelow: pulls the 16-bit product Multiply8x8 left on the stack, returns its high byte; no JSR/JMP reaches it (see notes)
PopProductHigh:  pla
        pla
        rts

; ($E6) / ($EA); carry set on divide by zero
Divide16:
        lda     sim_tmp+5
        ora     sim_tmp+4
        bne     @divide
        sec
        rts

@divide:  ldy     #$10
@bit_loop:  rol     sim_tmp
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
        bcs     @next_bit
        lda     sim_tmp+2
        clc
        adc     sim_tmp+4
        sta     sim_tmp+2
        lda     sim_tmp+3
        adc     sim_tmp+5
        sta     sim_tmp+3
        clc
@next_bit:  dey
        bne     @bit_loop
        rol     sim_tmp
        rol     sim_tmp+1
        clc
        rts

; The stack page: after tsx, STACK+3,x is the first byte above the return address
STACK = $0100

; Operands and result on the stack
Multiply8x8:
        stx     mul_saved_x
        tsx
        lda     STACK+3,x
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     STACK+4,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     STACK+3,x
        lda     MMC5_MUL_B
        sta     STACK+4,x
        ldx     mul_saved_x
        rts

; Operands and result on the stack
Multiply16x8:
        stx     mul_saved_x
        tsx
        lda     STACK+3,x
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     STACK+4,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     STACK+3,x
        lda     MMC5_MUL_B
        sta     mul_carry
        lda     STACK+5,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry
        sta     STACK+4,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     STACK+5,x
        ldx     mul_saved_x
        rts

; Operands and result on the stack
Multiply32x8:
        stx     mul_saved_x
        tsx
        lda     STACK+3,x
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     STACK+4,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     STACK+3,x
        lda     MMC5_MUL_B
        sta     mul_carry
        lda     STACK+5,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry
        sta     STACK+4,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     mul_carry
        lda     STACK+6,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry
        sta     STACK+5,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     mul_carry
        lda     STACK+7,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry
        sta     STACK+6,x
        lda     MMC5_MUL_B
        adc     #$00
        sta     STACK+7,x
        ldx     mul_saved_x
        rts

; Operands and result on the stack
Multiply16x16:
        stx     mul_saved_x
        tsx
        lda     STACK+3,x
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     STACK+5,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        sta     STACK+3,x
        lda     MMC5_MUL_B
        sta     mul_carry
        lda     STACK+6,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry
        sta     mul_carry
        lda     MMC5_MUL_B
        adc     #$00
        sta     mul_carry+1
        lda     STACK+4,x
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     STACK+5,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry
        sta     STACK+4,x
        lda     MMC5_MUL_B
        adc     mul_carry+1
        sta     mul_carry+1
        lda     #$00
        adc     #$00
        sta     mul_carry+2
        lda     STACK+6,x
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     mul_carry+1
        sta     STACK+5,x
        lda     MMC5_MUL_B
        adc     mul_carry+2
        sta     STACK+6,x
        ldx     mul_saved_x
        rts

; Unused: 30 zero bytes, then $FF filler to $FFDF with one $FE at $FFC4
Unused_FFA2:
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FE,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF
; Unknown: six 16-bit values, each after two zero bytes ($0849, $0600, $218D, $88D0, $A40B, $AEDD read little-endian)
UnknownWords_FFE0:
        .byte   $00,$00,$49,$08,$00,$00,$00,$06
        .byte   $00,$00,$8D,$21,$00,$00,$D0,$88
        .byte   $00,$00,$0B,$A4,$00,$00,$DD,$AE
        .byte   $00,$00
; CPU vectors at $FFFA: NMI, reset and IRQ
Vectors:
        .word   Nmi
        .word   Reset
        .word   Irq
