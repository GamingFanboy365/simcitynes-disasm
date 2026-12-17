; PRG bank $03 (8 KiB). Messages, banners and game-flow screens.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export DrawFunds, FundsToDigits, NextFundsDigit, FundsPowLo, FundsPowMid
.export FundsPowHi, FundsDisplayAddress, QueueFundsText, ShowBannerScreen
.export BannerMusic, ResumeCityMusic, BannerMusicTable, BannerEndMusic
.export DrawBannerPage, CallDrawBanner, BannerLineAddress, QueueBannerLine
.export RestoreChrBank1, DrawBannerSideSprites, ClearPictureWhenDone
.export PictureRowAddress, QueueBlankPictureRow, AnimatePictureSprites
.export PictureAnimFrames, PictureAnimFrameTimes, PictureAnimDx
.export PictureAnimDy, PictureAnimMoveTimes, PictureAnim2Frames
.export PictureAnim2Times, BannerHasPictureAnim, RunBannerSpriteScripts
.export BannerTextEscape, InsertNameString, SelectNameString, InsertNumber
.export FormatBannerNumber, BannerNumPowLo, BannerNumPowMid, BannerNumPowHi
.export StoreBannerItem, SetBannerFollowUpYear, SimYearPlusA
.export DrawBannerFrame, FrameRowAddress, QueueFrameRow, FrameRowOffsets
.export FrameRowAttrs, FrameRowTiles, BannerQueuesBusy, RunTicker
.export TickerLengths, DrawDate, DateToText, YearToDigits, NextYearDigit
.export MonthToText, YearDigitPowers, MonthNames, DateDisplayAddress
.export QueueDateText, UnusedQueueExramRow, RunSaveMenuChoice
.export SaveCityWithPrompt, SaveCity, AskYesNo, RunYesNoPrompt
.export DrawYesNoCursor, DrawYesChosen, DrawNoChosen, DrawChosenMarkAtX
.export LoadCityWithPrompt, AskYesNoLoad, LoadCity, QuitToPowerOff
.export QuitToTitle, PowerOffScreen, ClearScreenAndExram, DrawPowerOffText
.export DrawPowerOffSprites, PowerOffAnimSteps, GenerateMap, GenBorderedMap
.export SetGenTile, ClearCityMap, PickGenStart, GenWalksFromStart
.export WalkWideBrush, WalkSmallBrush, GenScatterPatches, ScatterWalk
.export GenBlobs, StepPlotPoint, StepWalkPoint, DirectionDx, DirectionDy
.export StampWideBrush, WideBrushValues, WideBrushDx, WideBrushDy
.export StampSmallBrush, SmallBrushValues, SmallBrushDx, SmallBrushDy
.export PlotGenTile, PlotPointInBounds, WalkPointInRange, ShapeScatterEdges
.export ScatterEdgeShapes, ShapeValue3Edges, NeighbourDx, NeighbourDy
.export Value3EdgeShapes, ConvertRemainingGenValues, ConvertGenValues
.export RandomBelowX, DrawPopulation, LoadPopulationTmp, PopulationToDigits
.export NextPopulationDigit, PopDigitPowLo, PopDigitPowMid, PopDigitPowHi
.export PopulationDisplayAddress, QueuePopulationText, CheckBannerPadCombo
.export ApplyBannerPadCombo, EraseSaveAndReset, StoreSaveChecksum
.export CheckSaveRam, ClearSaveRam, SaveChecksum, CrcAddByte, TickerGodOn
.export TickerGodOff, TickerTextLo, TickerTextHi, TickerTexts

; Labels other banks may use (they are auto-imported there).

.segment "BANK03"

; Far-called by bank $0C/$0D when the status line is redrawn: formats funds into tile_buffer and queues it at screen row 28, column 22 (relative to the scroll)
DrawFunds:
        jsr     FundsToDigits
        jsr     FundsDisplayAddress
        jsr     QueueFundsText
        rts

; Writes funds as 7 digit tiles at $0701-$0707 (leading zeros become $DF blanks) and puts tile $30 just before the first digit. tile $30 is the '$' sign (the status bar shows '$20000')
FundsToDigits:
        lda     funds
        ldx     funds+1
        ldy     funds+2
        sta     tmp0
        stx     tmp0+1
        sty     tmp2
        lda     #$00
        sta     tmp2+1
        ldy     #$01
        ldx     #$06
        lda     #$DF
        sta     tile_buffer
@digit_loop:
        jsr     NextFundsDigit
        cmp     #$00
        bne     @store_digit
        lda     tmp2+1
        bne     @inner_zero
        cpx     #$00
        beq     @store_digit
        lda     #$DF
        sta     tile_buffer,y
        bne     @next_digit
@store_digit:
        sta     tile_buffer,y
        lda     tmp2+1
        bne     @next_digit
        lda     #$30
        sta     tile_buffer-1,y
        dec     tmp2+1
@next_digit:
        iny
        dex
        bpl     @digit_loop
        rts

@inner_zero:
        lda     #$00
        sta     tile_buffer,y
        beq     @next_digit
; Digit X of the 24-bit value in tmp0-tmp2: subtracts FundsPow* entry X until it goes negative; A = count, value keeps the remainder
NextFundsDigit:
        lda     #$00
        sta     tmp4
@subtract_loop:
        sec
        lda     tmp0
        sbc     FundsPowLo,x
        sta     tmp0
        lda     tmp0+1
        sbc     FundsPowMid,x
        sta     tmp0+1
        lda     tmp2
        sbc     FundsPowHi,x
        sta     tmp2
        bcc     @undo_subtract
        inc     tmp4
        bne     @subtract_loop
@undo_subtract:
        clc
        lda     tmp0
        adc     FundsPowLo,x
        sta     tmp0
        lda     tmp0+1
        adc     FundsPowMid,x
        sta     tmp0+1
        lda     tmp2
        adc     FundsPowHi,x
        sta     tmp2
        lda     tmp4
        rts

; Low bytes of 1, 10, 100 ... 1,000,000
FundsPowLo:
        .byte   $01,$0A,$64,$E8,$10,$A0,$40
; Middle bytes of the same powers of ten
FundsPowMid:
        .byte   $00,$00,$00,$03,$27,$86,$42
; High bytes of the same powers of ten
FundsPowHi:
        .byte   $00,$00,$00,$00,$00,$01,$0F
; tmp0 = nametable address of the funds field (row 28, column 22 from the scroll); tmp2 = tiles before the row wraps, tmp2+1 = tiles after (8 in all)
FundsDisplayAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1C
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$16
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp0
        clc
        adc     #$07
        cmp     #$20
        bcc     @no_wrap
        sbc     #$1F
        sta     tmp2+1
        lda     #$08
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @calc_address
@no_wrap:
        lda     #$08
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@calc_address:
        lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @no_carry
        inx
@no_carry:
        sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

; Queues tmp2 bytes of tile_buffer to the PPU at tmp0, then tmp2+1 more at the start of the same row
QueueFundsText:
        ldx     ppu_queue_write
        ldy     #$00
        lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
@tile_loop:
        lda     tile_buffer,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @tile_loop
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     tmp0
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        jmp     @tile_loop

@done:  stx     ppu_queue_write
        rts

; Far-called from bank $0C with bank $04 at $8000 (the only mapping of bank $04)
ShowBannerScreen:
        ldx     #$03
        lda     #$00
@clear_loop:
        sta     scroll_step_dir,x
        sta     stripe_start,x
        sta     stripe_vram_addr+1,x
        sta     panel_addr,x
        sta     panel_rows,x
        sta     panel_cols,x
        sta     left_ppu_write,x
        dex
        bpl     @clear_loop
        sta     banner_side_mode
        sta     picture_anim_state
        sta     picture_sprite_x
        sta     picture_sprite_y
        sta     picture_frame_timer
        sta     picture_frame_index
        sta     picture_move_timer
        sta     picture_move_index
        sta     picture2_timer
        sta     picture2_index
        lda     #$05
        sta     display_mode
        jsr     HideAllSprites
        jsr     BannerPalette
        lda     #$01
        sta     palette_upload_request
        jsr     BannerMusic
        jsr     DrawBannerFrame
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall SetBannerChrBanks, $F2, $F2
        lda     #$00
        sta     tmp0
        jsr     DrawBannerPage
        lda     #$00
        sta     frames_in_second
        sta     second_counter
@frame_loop:
        lda     tmp0
        pha
        jsr     WaitForNmi
        lda     #$00
        sta     oam_used
        jsr     DrawBannerSideSprites
        jsr     AnimatePictureSprites
        jsr     RunBannerSpriteScripts
        jsr     HideUnusedSprites
        jsr     ClearPictureWhenDone
        jsr     CheckBannerPadCombo
        pla
        sta     tmp0
        lda     second_counter
        cmp     #$1E
        bcs     @leave_banner
        lda     pad1_pressed
        and     #$C0
        beq     @frame_loop
        lda     tmp0
        clc
        adc     #$01
        ldx     banner_number
        cmp     $8DFE,x
        bcs     @leave_banner
        sta     tmp0
        jsr     DrawBannerPage
        lda     #$00
        sta     frames_in_second
        sta     second_counter
        jmp     @frame_loop

@leave_banner:
        lda     #$20
        sta     input_lock_timer
        jsr     HideAllSprites
        jsr     WaitForNmi
        lda     #$00
        sta     display_mode
        lda     #$80
        jsr     LoadPalette
        lda     #$FF
        sta     palette_upload_request
        jsr     SetDefaultChrBanks
        jsr     RestoreChrBank1
        lda     chr_bank_copy+3
        sta     MMC5_CHR_BANK3
        lda     #$FF
        sta     redraw_rect
        lda     #$00
        sta     redraw_rect+1
        sta     redraw_rect+3
        lda     #$4D
        sta     redraw_rect+2
        sta     redraw_rect+4
        jsr     ResumeCityMusic
        jsr     StoreBannerItem
        jsr     SetBannerFollowUpYear
        jsr     ApplyBannerPadCombo
        lda     #$00
        sta     banner_number
        rts

; Picks music_request for banner_number
BannerMusic:
        ldx     banner_number
        lda     BannerMusicTable,x
        beq     @done
        cmp     #$01
        bne     @music_type_2
        lda     #$60
        sta     music_request
        bne     @done
@music_type_2:
        lda     #$10
        sta     sfx_request
        lda     #$21
        sta     music_request
@done:  rts

; Stops the music, waits a frame, then requests BannerEndMusic for city_class if bit 3 of option_flags (music on) is set
ResumeCityMusic:
        lda     #$80
        sta     music_request
        jsr     WaitForNmi
        ldx     city_class
        ldy     BannerEndMusic,x
        lda     option_flags
        and     #$08
        bne     @set_music
        ldy     #$80
@set_music:
        sty     music_request
        rts

; Per banner_number: 0 = no change, 1 = music $60, 2 = effect $10 plus music $21 (read by BannerMusic)
BannerMusicTable:
        .byte   $01,$01,$01,$01,$01,$01,$02,$02
        .byte   $02,$02,$02,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$02,$01
        .byte   $02,$02,$02,$02
; music_request per city_class after a banner; same values as ClassSoundTable in bank $0A
BannerEndMusic:
        .byte   $08,$20,$41,$42,$44,$48
; tmp0 = page: draws the banner title (DrawBanner), then one text line per frame until the page's line count (bank $04 data), then DrawBanner1CExtras and DrawBannerPicture
DrawBannerPage:
        lda     tmp0
        pha
        jsr     CallDrawBanner
        pla
        sta     tmp0
        lda     #$00
        sta     tmp0+1
@line_loop:
        lda     tmp0
        pha
        lda     tmp0+1
        pha
        jsr     WaitForNmi
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        jsr     BannerLineAddress
        jsr     QueueBannerLine
        inc     tmp0+1
        ldx     banner_number
        lda     $8E22,x
        sta     tmp2
        lda     $8E46,x
        sta     tmp2+1
        ldy     tmp0
        lda     tmp0+1
        cmp     (tmp2),y
        bcc     @line_loop
        jsr     DrawBanner1CExtras
        jsr     DrawBannerPicture
        rts

; Far-calls DrawBanner in bank $00
CallDrawBanner:
        farcall DrawBanner, $F0, $F0
        rts

; For text line tmp0+1: tmp2 = nametable offset of row 4+line, column 8 (from the scroll); tmp4 = tiles before the row wraps, tmp4+1 = tiles after (23 in all)
BannerLineAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$04
        adc     tmp0+1
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp2
        lda     scroll_x
        lsr     a
        clc
        adc     #$08
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp2+1
        lda     #$20
        sec
        sbc     tmp2+1
        cmp     #$17
        bcs     @no_wrap
        sta     tmp4
        lda     #$17
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     @calc_offset
@no_wrap:
        lda     #$17
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@calc_offset:
        lda     tmp2
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2+1
        sta     tmp2
        txa
        adc     #$00
        sta     tmp2+1
        rts

; Queues 23 ExRAM bytes of $0B and the text of page tmp0, line tmp0+1 (pointers in bank $04); $0F pads with spaces, $40 starts a BannerTextEscape
QueueBannerLine:
        ldx     banner_number
        lda     $8E77,x
        ldy     $8E9B,x
        sta     tmp6
        sty     tmp6+1
        lda     tmp0
        asl     a
        tay
        lda     (tmp6),y
        iny
        pha
        lda     (tmp6),y
        sta     tmp6+1
        pla
        sta     tmp6
        lda     tmp0+1
        asl     a
        tay
        lda     (tmp6),y
        iny
        pha
        lda     (tmp6),y
        sta     tmp6+1
        pla
        sta     tmp6
        lda     tmp4
        pha
        lda     tmp4+1
        pha
        ldx     ram_queue_write
        lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        inx
@colour_loop:
        lda     #$0B
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     @colour_loop
        lda     tmp4+1
        beq     @colours_done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        inx
        jmp     @colour_loop

@colours_done:
        stx     ram_queue_write
        pla
        sta     tmp4+1
        pla
        sta     tmp4
        ldx     ppu_queue_write
        ldy     #$00
        lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
@text_loop:
        lda     (tmp6),y
        iny
        cmp     #$40
        beq     @escape
        cmp     #$0F
        bne     @store_char
        dey
        lda     #$20
@store_char:
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @text_loop
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     @text_loop

@done:  stx     ppu_queue_write
        rts

@escape:lda     (tmp6),y
        iny
        jsr     BannerTextEscape
        bcs     @done
        jmp     @text_loop

; Writes the CHR bank 1 copy ($05B1) back to MMC5_CHR_BANK1
RestoreChrBank1:
        lda     chr_bank_copy+1
        sta     MMC5_CHR_BANK1
        rts

; Adds two columns of 7 sprites (tile $BA, behind the background) at x $38 and $F8; $0523 picks the mode per banner: $FA none, $FC no left column, $FD no right column
DrawBannerSideSprites:
        lda     banner_side_mode
        bne     @mode_set
        ldx     banner_number
        lda     $83D9,x
        sta     banner_side_mode
@mode_set:
        cmp     #$FA
        beq     @done
        ldy     #$CF
        ldx     oam_used
        lda     #$07
        sta     tmp0
@sprite_loop:
        lda     #$F4
        sta     oam_buffer,x
        sta     oam_buffer+4,x
        lda     banner_side_mode
        cmp     #$FC
        beq     @left_done
        tya
        sta     oam_buffer,x
@left_done:
        lda     banner_side_mode
        cmp     #$FD
        beq     @right_done
        tya
        sta     oam_buffer+4,x
@right_done:
        lda     #$BA
        sta     oam_buffer+1,x
        sta     oam_buffer+5,x
        lda     #$20
        sta     oam_buffer+2,x
        sta     oam_buffer+6,x
        lda     #$38
        sta     oam_buffer+3,x
        lda     #$F8
        sta     oam_buffer+7,x
        txa
        clc
        adc     #$08
        tax
        tya
        sec
        sbc     #$08
        tay
        dec     tmp0
        bne     @sprite_loop
        stx     oam_used
@done:  rts

; When $0528 is 2 (the picture animation reached its $FE mark), blanks the 3x3 picture area and sets $0528 to 3
ClearPictureWhenDone:
        lda     picture_anim_state
        cmp     #$02
        beq     @clear_picture
        rts

@clear_picture:
        lda     #$02
        sta     tmp0+1
@row_loop:
        jsr     PictureRowAddress
        jsr     QueueBlankPictureRow
        dec     tmp0+1
        bpl     @row_loop
        inc     picture_anim_state
        rts

; Also called from bank $04. For row tmp0+1 of the 3x3 picture: tmp2 = nametable offset of row 12+row, column 17 (from the scroll); tmp4/tmp4+1 = tiles before/after the row wraps
PictureRowAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$0C
        adc     tmp0+1
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp2
        lda     scroll_x
        lsr     a
        clc
        adc     #$11
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp2+1
        lda     #$20
        sec
        sbc     tmp2+1
        cmp     #$03
        bcs     @no_wrap
        sta     tmp4
        lda     #$03
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     @calc_offset
@no_wrap:
        lda     #$03
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@calc_offset:
        lda     tmp2
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2+1
        sta     tmp2
        txa
        adc     #$00
        sta     tmp2+1
        rts

; Queues ExRAM $0B and tile $20 over the 3 tiles at tmp2 (as set by PictureRowAddress)
QueueBlankPictureRow:
        ldx     ram_queue_write
        ldy     #$0B
        lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        sta     tmp6
        lda     tmp4+1
        sta     tmp6+1
        inx
@colour_loop:
        tya
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     @colour_loop
        lda     tmp6+1
        beq     @colours_done
        sta     tmp6
        lda     #$00
        sta     tmp6+1
        lda     tmp2
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp6
        sta     ram_queue,x
        inx
        jmp     @colour_loop

@colours_done:
        stx     ram_queue_write
        ldx     ppu_queue_write
        ldy     #$20
        lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
@tile_loop:
        tya
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @tile_loop
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     @tile_loop

@done:  stx     ppu_queue_write
        rts

; For banners with BannerHasPictureAnim set: steps two fixed metasprite scripts, one moving from (x $98, y $A8) by PictureAnimDx/Dy, one at (x $28, y $A8); state in $0528-$0530
AnimatePictureSprites:
        ldx     banner_number
        lda     BannerHasPictureAnim,x
        bne     @has_anim
        rts

@has_anim:
        lda     #$FF
        sta     tool_label_request
        lda     picture_anim_state
        beq     @start_anim
        bpl     @step_mover
        jmp     @step_second

@start_anim:
        lda     #$98
        sta     picture_sprite_x
        lda     #$A8
        sta     picture_sprite_y
        inc     picture_anim_state
        lda     PictureAnimFrameTimes
        sta     picture_frame_timer
        lda     PictureAnimMoveTimes
        sta     picture_move_timer
        lda     PictureAnim2Times
        sta     picture2_timer
@step_mover:
        ldy     picture_frame_index
        ldx     picture_frame_timer
        cpx     #$00
        bne     @get_frame
        iny
        lda     PictureAnimFrameTimes,y
        tax
        cmp     #$FF
        bne     @not_end
        sta     picture_anim_state
        jmp     @step_second

@not_end:
        cmp     #$FE
        bne     @get_frame
        iny
        lda     PictureAnimFrameTimes,y
        tax
        inc     picture_anim_state
@get_frame:
        lda     PictureAnimFrames,y
        cmp     #$FD
        bne     @draw_mover
        dex
        stx     picture_frame_timer
        sty     picture_frame_index
        jmp     @step_second

@draw_mover:
        sta     sprite_id
        dex
        stx     picture_frame_timer
        sty     picture_frame_index
        ldy     picture_move_index
        ldx     picture_move_timer
        cpx     #$00
        bne     @move_mover
        iny
        ldx     PictureAnimMoveTimes,y
@move_mover:
        lda     PictureAnimDx,y
        clc
        adc     picture_sprite_x
        sta     picture_sprite_x
        sta     sprite_x
        lda     PictureAnimDy,y
        clc
        adc     picture_sprite_y
        sta     picture_sprite_y
        sta     sprite_y
        dex
        stx     picture_move_timer
        sty     picture_move_index
        jsr     DrawMetaspriteFlip
@step_second:
        ldy     picture2_index
        ldx     picture2_timer
        cpx     #$00
        bne     @get_frame2
        iny
        ldx     PictureAnim2Times,y
@get_frame2:
        lda     PictureAnim2Frames,y
        cmp     #$FF
        beq     @done
        cmp     #$FE
        beq     @blank_frame2
        sta     sprite_id
        dex
        stx     picture2_timer
        sty     picture2_index
        lda     #$28
        sta     sprite_x
        lda     #$A8
        sta     sprite_y
        jsr     DrawMetaspriteFlip
@done:  rts

@blank_frame2:
        dex
        stx     picture2_timer
        sty     picture2_index
        rts

; Metasprite numbers for the moving sprite; $FD = draw nothing this step
PictureAnimFrames:
        .byte   $FD,$FD,$90,$91,$92,$93,$94,$95
        .byte   $96,$97,$98,$00,$99,$9D,$FF
; Frames per PictureAnimFrames entry; $FE = next byte is the time and $0528 goes to 2, $FF = end
PictureAnimFrameTimes:
        .byte   $C0,$E0,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$FE,$04,$6E,$FF
; X change per move step (all $FD, i.e. -3)
PictureAnimDx:
        .byte   $00,$FD,$FD,$FD,$FD,$FD,$FD,$FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FF
; Y change per move step (0 or 1)
PictureAnimDy:
        .byte   $00,$00,$01,$00,$01,$00,$01,$00
        .byte   $01,$00,$01,$00,$01,$FF
; Frames per move step
PictureAnimMoveTimes:
        .byte   $60,$05,$01,$05,$01,$05,$01,$05
        .byte   $01,$05,$01,$05,$01,$FF
; Metasprite numbers for the sprite at (x $28, y $A8); $FE = draw nothing, $FF = end
PictureAnim2Frames:
        .byte   $FE,$FE,$FE,$9A,$9B,$9C,$9E,$9F
        .byte   $9A,$A1,$A1,$A1,$A1,$A1,$A1,$FF
; Frames per PictureAnim2Frames entry
PictureAnim2Times:
        .byte   $C0,$94,$AE,$08,$08,$14,$40,$08
        .byte   $08,$E0,$E0,$E0,$E0,$E0,$E0,$FF
; Per banner_number: 1 = run AnimatePictureSprites (banners 2, 11, 13-20, 22-26: the same ones that have a picture)
BannerHasPictureAnim:
        .byte   $00,$00,$01,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$01,$00,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$00,$01,$01
        .byte   $01,$01,$01,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00
; Runs up to two scripted metasprites for banner_number (count, start positions and scripts are tables in bank $04); state per sprite in $70-$83, drawn with DrawMetaspriteClip
RunBannerSpriteScripts:
        ldx     banner_number
        lda     $8401,x
        sta     banner_sprite_count
@sprite_loop:
        ldx     banner_number
        lda     $8429,x
        sta     tmp0
        lda     $844D,x
        sta     tmp0+1
        ldy     banner_sprite_count
        dey
        lda     (tmp0),y
        tax
        lda     scroll_step_dir,y
        beq     @init_sprite
        bpl     @running
        jmp     @next_sprite

@init_sprite:
        lda     $847E,x
        sta     stripe_view_offset,y
        lda     $8491,x
        sta     stripe_nt_col,y
@running:
        lda     stripe_view_offset,y
        sta     sprite_x
        lda     stripe_nt_col,y
        sta     sprite_y
        lda     #$01
        sta     scroll_step_dir,y
        lda     $84A4,x
        sta     tmp0
        lda     $84B7,x
        sta     tmp0+1
        lda     $84CA,x
        sta     tmp2
        lda     $84DD,x
        sta     tmp2+1
        lda     $84F0,x
        sta     tmp4
        lda     $8503,x
        sta     tmp4+1
        lda     $8516,x
        sta     tmp6
        lda     $8529,x
        sta     tmp6+1
        ldx     stripe_start,y
        lda     stripe_vram_addr+1,y
        tay
        cpx     #$00
        bne     @set_frame
@read_frame_time:
        lda     (tmp2),y
        beq     @script_end
        cmp     #$F8
        bcs     @frame_control
        tax
@set_frame:
        lda     (tmp0),y
        sta     sprite_id
        dex
        bne     @save_frame_state
        iny
        jmp     @save_frame_state

        .byte   $B1,$02,$D0,$0C
@script_end:
        ldy     banner_sprite_count
        dey
        lda     #$FF
        sta     scroll_step_dir,y
        jmp     @next_sprite

@frame_control:
        cmp     #$FE
        bne     @not_frame_jump
        iny
        lda     (tmp2),y
        iny
        sta     left_col_run
        tya
        sec
        sbc     left_col_run
        tay
        jmp     @read_frame_time

@not_frame_jump:
        cmp     #$FF
        bne     @set_side_mode
        iny
        lda     (tmp2),y
        iny
        sta     left_col_run
        sty     left_col_rest
        ldy     banner_sprite_count
        dey
        lda     panel_cols,y
        beq     @frame_repeat_start
        sec
        sbc     #$01
        sta     panel_cols,y
        beq     @frame_repeat_done
        lda     left_col_rest
        sec
        sbc     left_col_run
        tay
        jmp     @read_frame_time

@frame_repeat_done:
        ldy     left_col_rest
        iny
        jmp     @read_frame_time

@frame_repeat_start:
        ldy     left_col_rest
        lda     (tmp2),y
        ldy     banner_sprite_count
        dey
        sta     panel_cols,y
        lda     left_col_rest
        sec
        sbc     left_col_run
        tay
        jmp     @read_frame_time

@set_side_mode:
        iny
        sta     banner_side_mode
        jmp     @read_frame_time

@save_frame_state:
        tya
        ldy     banner_sprite_count
        dey
        sta     stripe_vram_addr+1,y
        txa
        sta     stripe_start,y
        ldx     panel_addr,y
        lda     panel_rows,y
        tay
        cpx     #$00
        bne     @move_timer
        lda     (tmp6),y
        tax
@move_timer:
        dex
        bne     @apply_move
        iny
@read_move_time:
        lda     (tmp6),y
        cmp     #$FE
        bne     @not_move_jump
        iny
        lda     (tmp6),y
        iny
        sta     left_col_run
        tya
        sec
        sbc     left_col_run
        tay
        jmp     @read_move_time

@not_move_jump:
        cmp     #$FF
        bne     @new_move_time
        iny
        lda     (tmp6),y
        iny
        sta     left_col_run
        sty     left_col_rest
        ldy     banner_sprite_count
        dey
        lda     left_ppu_write,y
        beq     @move_repeat_start
        sec
        sbc     #$01
        sta     left_ppu_write,y
        beq     @move_repeat_done
        lda     left_col_rest
        sec
        sbc     left_col_run
        tay
        jmp     @read_move_time

@move_repeat_done:
        ldy     left_col_rest
        iny
        jmp     @read_move_time

@move_repeat_start:
        ldy     left_col_rest
        lda     (tmp6),y
        ldy     banner_sprite_count
        dey
        sta     left_ppu_write,y
        lda     left_col_rest
        sec
        sbc     left_col_run
        tay
        jmp     @read_move_time

@new_move_time:
        tax
@apply_move:
        lda     (tmp4),y
        pha
        tya
        ldy     banner_sprite_count
        dey
        sta     panel_rows,y
        txa
        sta     panel_addr,y
        pla
        tax
        and     #$0F
        cmp     #$08
        bcc     @add_dx
        ora     #$F0
@add_dx:clc
        adc     stripe_view_offset,y
        sta     stripe_view_offset,y
        txa
        and     #$F0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$08
        bcc     @add_dy
        ora     #$F0
@add_dy:clc
        adc     stripe_nt_col,y
        sta     stripe_nt_col,y
        jsr     DrawMetaspriteClip
@next_sprite:
        dec     banner_sprite_count
        beq     @done
        jmp     @sprite_loop

@done:  rts

; After a $40 in banner text: '#' runs InsertNumber, '$' runs InsertNameString, anything else is ignored
BannerTextEscape:
        cmp     #$23
        bne     @not_number
        jmp     InsertNumber

@not_number:
        cmp     #$24
        bne     @done
        jmp     InsertNameString

@done:  rts

; '$' + digit in banner text: copies name string N ($05B4 + 11*N) into the PPU queue; carry set if the line ran out of room
InsertNameString:
        lda     (tmp6),y
        iny
        sec
        sbc     #$30
        jsr     SelectNameString
        lda     name_chars_left
        bne     @has_text
        clc
        rts

@has_text:
        tya
        pha
        ldy     #$00
@char_loop:
        lda     (name_text_ptr),y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @next_char
        lda     tmp4+1
        beq     @line_full
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
@next_char:
        dec     name_chars_left
        bne     @char_loop
        pla
        tay
        clc
        rts

@line_full:
        pla
        tay
        sec
        rts

; A = 0-4: points $DA/$DB at the text of name string A ($05B5 + 11*A) and sets $051A to its length
SelectNameString:
        cmp     #$00
        beq     @name0
        cmp     #$01
        beq     @name1
        cmp     #$02
        beq     @name2
        cmp     #$03
        beq     @name3
        bne     @name4
@name0: lda     name_strings
        sec
        sbc     #$01
        sta     name_chars_left
        lda     #$B5
        sta     name_text_ptr
        lda     #$05
        sta     name_text_ptr+1
        rts

@name1: lda     name_strings+11
        sec
        sbc     #$01
        sta     name_chars_left
        lda     #$C0
        sta     name_text_ptr
        lda     #$05
        sta     name_text_ptr+1
        rts

@name2: lda     name_strings+22
        sec
        sbc     #$01
        sta     name_chars_left
        lda     #$CB
        sta     name_text_ptr
        lda     #$05
        sta     name_text_ptr+1
        rts

@name3: lda     name_strings+33
        sec
        sbc     #$01
        sta     name_chars_left
        lda     #$D6
        sta     name_text_ptr
        lda     #$05
        sta     name_text_ptr+1
        rts

@name4: lda     name_strings+44
        sec
        sbc     #$01
        sta     name_chars_left
        lda     #$E1
        sta     name_text_ptr
        lda     #$05
        sta     name_text_ptr+1
        rts

; '#' + digit in banner text: formats the number with FormatBannerNumber and queues it without leading zeros; carry set if the line ran out of room
InsertNumber:
        lda     (tmp6),y
        iny
        sec
        sbc     #$30
        jsr     FormatBannerNumber
        lda     #$01
        sta     banner_num_leading
        tya
        pha
        ldy     #$05
@digit_loop:
        lda     banner_num_digits,y
        dey
        cmp     #$30
        bne     @queue_digit
        lda     banner_num_leading
        beq     @print_zero
        cpy     #$FF
        bne     @digit_loop
@print_zero:
        lda     #$30
@queue_digit:
        sta     ppu_queue,x
        inx
        lda     #$00
        sta     banner_num_leading
        dec     tmp4
        bne     @next_digit
        lda     tmp4+1
        beq     @line_full
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
@next_digit:
        cpy     #$FF
        bne     @digit_loop
        pla
        tay
        clc
        rts

@line_full:
        pla
        tay
        sec
        rts

; A = 0: population, 1: the constant 10,000; writes 6 ASCII digits ($30-$39) to $051C-$0521, most significant last
FormatBannerNumber:
        cmp     #$00
        beq     @population
        cmp     #$01
        beq     @ten_thousand
@population:
        lda     population
        sta     banner_num_value
        lda     population+1
        sta     banner_num_value+1
        lda     population+2
        sta     banner_num_value+2
        jmp     @convert

@ten_thousand:
        lda     #$10
        sta     banner_num_value
        lda     #$27
        sta     banner_num_value+1
        lda     #$00
        sta     banner_num_value+2
@convert:
        tya
        pha
        ldy     #$05
@digit_loop:
        lda     #$00
        sta     banner_num_digits,y
@subtract_loop:
        sec
        lda     banner_num_value
        sbc     BannerNumPowLo,y
        sta     banner_num_value
        lda     banner_num_value+1
        sbc     BannerNumPowMid,y
        sta     banner_num_value+1
        lda     banner_num_value+2
        sbc     BannerNumPowHi,y
        sta     banner_num_value+2
        bcc     @undo_subtract
        lda     banner_num_digits,y
        clc
        adc     #$01
        sta     banner_num_digits,y
        bne     @subtract_loop
@undo_subtract:
        clc
        lda     banner_num_value
        adc     BannerNumPowLo,y
        sta     banner_num_value
        lda     banner_num_value+1
        adc     BannerNumPowMid,y
        sta     banner_num_value+1
        lda     banner_num_value+2
        adc     BannerNumPowHi,y
        sta     banner_num_value+2
        lda     banner_num_digits,y
        clc
        adc     #$30
        sta     banner_num_digits,y
        dey
        bpl     @digit_loop
        pla
        tay
        rts

; Low bytes of 1, 10 ... 100,000
BannerNumPowLo:
        .byte   $01,$0A,$64,$E8,$10,$A0
; Middle bytes of the same powers of ten
BannerNumPowMid:
        .byte   $00,$00,$00,$03,$27,$86
; High bytes of the same powers of ten
BannerNumPowHi:
        .byte   $00,$00,$00,$00,$00,$01
; For banners 2, 11 and 13-26 (not 21) stores an item number ($0F, 1, or 2-14) in the first free slot of $0616-$0619. the slots hold presents waiting to be placed: slot type s becomes map tile $6F+s, placed with tool $0D
StoreBannerItem:
        ldx     #$0F
        lda     banner_number
        cmp     #$02
        beq     @store_item
        ldx     #$01
        cmp     #$0B
        beq     @store_item
        cmp     #$15
        beq     @done
        cmp     #$0D
        bcc     @done
        cmp     #$1B
        bcs     @done
        sec
        sbc     #$0B
        tax
        cpx     #$0B
        bcc     @store_item
        dex
@store_item:
        txa
        pha
        ldx     #$FF
        ldy     #$04
@find_slot:
        inx
        lda     building_slots,x
        beq     @slot_found
        dey
        bne     @find_slot
@slot_found:
        pla
        sta     building_slots,x
@done:  rts

; Banner $0C: $0614/$0615 = sim_year + 10; banner $15: $0612/$0613 = sim_year + 1 (bank $0A milestones compare sim_year with these)
SetBannerFollowUpYear:
        lda     banner_number
        cmp     #$0C
        beq     @banner_0c
        cmp     #$15
        beq     @banner_15
        rts

@banner_0c:
        lda     #$0A
        jsr     SimYearPlusA
        sta     followup0c_year
        stx     followup0c_year+1
        rts

@banner_15:
        lda     #$01
        jsr     SimYearPlusA
        sta     followup15_year
        stx     followup15_year+1
        rts

; A/X = sim_year + A (low/high)
SimYearPlusA:
        ldx     sim_year+1
        clc
        adc     sim_year
        lda     sim_year
        bcc     @done
        inx
@done:  rts

; Waits until BannerQueuesBusy is clear, then queues the 21-row, 25-tile banner box one row per frame
DrawBannerFrame:
        jsr     BannerQueuesBusy
        bcs     DrawBannerFrame
        lda     #$00
        sta     tmp0
@row_loop:
        lda     tmp0
        pha
        jsr     FrameRowAddress
        jsr     QueueFrameRow
        jsr     WaitForNmi
        pla
        sta     tmp0
        inc     tmp0
        lda     tmp0
        cmp     #$15
        bcc     @row_loop
        rts

; For frame row tmp0: tmp0+1/tmp2 = nametable offset of that row, column 7 (from the scroll); tmp2+1/tmp4 = tiles before/after the row wraps
FrameRowAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     tmp0
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$07
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp2
        lda     #$20
        sec
        sbc     tmp2
        cmp     #$19
        bcs     @no_wrap
        sta     tmp2+1
        lda     #$19
        sec
        sbc     tmp2+1
        sta     tmp4
        bne     @calc_offset
@no_wrap:
        lda     #$19
        sta     tmp2+1
        lda     #$00
        sta     tmp4
@calc_offset:
        lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2
        sta     tmp0+1
        txa
        adc     #$00
        sta     tmp2
        rts

; Queues frame row tmp0: tiles from FrameRowTiles and ExRAM bytes from FrameRowAttrs, starting at FrameRowOffsets[tmp0]
QueueFrameRow:
        ldx     tmp0
        ldy     FrameRowOffsets,x
        sty     tmp6+1
        ldx     ppu_queue_write
        lda     tmp2+1
        sta     tmp4+1
        lda     tmp4
        sta     tmp6
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        sta     ppu_queue,x
        inx
@tile_loop:
        lda     FrameRowTiles,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4+1
        bne     @tile_loop
        lda     tmp6
        beq     @tiles_done
        sta     tmp4+1
        lda     #$00
        sta     tmp6
        lda     tmp0+1
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        sta     ppu_queue,x
        inx
        jmp     @tile_loop

@tiles_done:
        ldy     tmp6+1
        stx     tmp6+1
        ldx     ram_queue_write
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     tmp2
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
@attr_loop:
        lda     FrameRowAttrs,y
        iny
        sta     ram_queue,x
        inx
        dec     tmp2+1
        bne     @attr_loop
        lda     tmp4
        beq     @done
        sta     tmp2+1
        lda     #$00
        sta     tmp4
        lda     tmp0+1
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp2
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        jmp     @attr_loop

@done:  ldy     tmp6+1
        sty     ppu_queue_write
        stx     ram_queue_write
        rts

; Per frame row, offset (0, 25, 50, 75, 100) into FrameRowTiles/FrameRowAttrs: top, two plain rows, a divider, 16 inner rows, bottom
FrameRowOffsets:
        .byte   $00,$19,$19,$32,$4B,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$64
; 5 rows of 25 ExRAM bytes for the banner box
FrameRowAttrs:
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$58,$58,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$58,$58,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58
; 5 rows of 25 tiles for the banner box
FrameRowTiles:
        .byte   $C0,$C1,$C1,$C1,$C1,$C1,$C1,$C1
        .byte   $C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1
        .byte   $C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1
        .byte   $C2,$D0,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$D2,$D0,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$D2,$D0,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$D2,$E0,$E1,$E1,$E1
        .byte   $E1,$E1,$E1,$E1,$E1,$E1,$E1,$E1
        .byte   $E1,$E1,$E1,$E1,$E1,$E1,$E1,$E1
        .byte   $E1,$E1,$E1,$E1,$E2
; Carry set if the PPU queue or the RAM queue still holds data (same as QueuesBusy in bank $0C)
BannerQueuesBusy:
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     @busy
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     @busy
        clc
        rts

@busy:  sec
        rts

; Called by Nmi while ticker_active: every 8 pixels of ticker_scroll_x, queues the next character of message ticker_message (or the debug-mode text) on nametable row (scroll_y/2+27) mod 30, a blank once the text's $FF is reached; stops when ticker_count rea
RunTicker:
        lda     display_mode
        beq     @ticker_on
        rts

@ticker_on:
        lda     ticker_count
        bne     @scroll_step
        sta     ticker_text_index
        sta     ticker_scroll_x
@scroll_step:
        lda     ticker_scroll_x
        and     #$07
        beq     @next_char
        lda     ticker_scroll_x
        clc
        adc     #$02
        sta     ticker_scroll_x
        lda     ticker_count
        ldx     ticker_message
        cmp     TickerLengths,x
        bcc     @done
        lda     #$00
        sta     ticker_active
        sta     ticker_count
        sta     banner_pad_combo
@done:  rts

@next_char:
        lda     banner_pad_combo
        cmp     #$03
        bne     @message_text
        lda     option_flags
        and     #$10
        beq     @debug_off_text
        lda     #<TickerGodOn
        ldx     #>TickerGodOn
        bne     @have_text
@debug_off_text:
        lda     #<TickerGodOff
        ldx     #>TickerGodOff
@have_text:
        sta     nmi_ptr
        stx     nmi_ptr+1
        lda     #$01
        sta     ticker_message
        bne     @queue_char
@message_text:
        ldx     ticker_message
        lda     TickerTextLo,x
        sta     nmi_ptr
        lda     TickerTextHi,x
        sta     nmi_ptr+1
@queue_char:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1B
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     nmi_tmp
        lda     ticker_count
        and     #$1F
        clc
        adc     nmi_tmp
        inc     ticker_count
        sta     nmi_tmp
        txa
        adc     #$20
        sta     nmi_tmp+1
        ldx     ppu_queue_read
        dex
        dex
        dex
        dex
        stx     ppu_queue_read
        ldy     ticker_text_index
        lda     nmi_tmp
        sta     ppu_queue,x
        inx
        lda     nmi_tmp+1
        sta     ppu_queue,x
        inx
        lda     #$01
        sta     ppu_queue,x
        inx
        lda     (nmi_ptr),y
        cmp     #$FF
        beq     @past_end
        sta     ppu_queue,x
        inc     ticker_text_index
@advance:
        lda     ticker_scroll_x
        clc
        adc     #$02
        sta     ticker_scroll_x
        rts

@past_end:
        lda     #$DF
        sta     ppu_queue,x
        bne     @advance
; Per message: characters to scroll (the text, then blanks) before the ticker stops
TickerLengths:
        .byte   $3D,$3C,$3C,$33,$36,$33,$3A,$3C
        .byte   $3C,$41,$43,$43,$48,$49,$3D,$3F
        .byte   $33,$32,$2F,$34,$39,$38,$32,$44
        .byte   $36
; Far-called by bank $0C/$0D: formats sim_year and the month into tile_buffer and queues it at row 26, column 22 (from the scroll)
DrawDate:
        jsr     DateToText
        jsr     DateDisplayAddress
        jsr     QueueDateText
        rts

; tile_buffer = 4 year digits, a blank ($DF), and 3 month letters; X = index in tile_buffer
DateToText:
        ldx     #$00
        jsr     YearToDigits
        lda     #$DF
        sta     tile_buffer,x
        inx
        jsr     MonthToText
        rts

; Writes sim_year as 4 digit tiles at tile_buffer+X
YearToDigits:
        lda     sim_year
        ldy     sim_year+1
        sta     tmp0
        sty     tmp0+1
        lda     #$04
        sta     tmp2
        ldy     #$00
@digit_loop:
        jsr     NextYearDigit
        sta     tile_buffer,x
        inx
        iny
        iny
        dec     tmp2
        bne     @digit_loop
        rts

; Digit Y/2 of the 16-bit value in tmp0: subtracts YearDigitPowers entry Y until negative; A = count
NextYearDigit:
        lda     #$00
        sta     tmp2+1
@subtract_loop:
        lda     tmp0
        sec
        sbc     YearDigitPowers,y
        sta     tmp0
        lda     tmp0+1
        sbc     YearDigitPowers+1,y
        sta     tmp0+1
        bcc     @undo_subtract
        inc     tmp2+1
        bne     @subtract_loop
@undo_subtract:
        lda     tmp0
        clc
        adc     YearDigitPowers,y
        sta     tmp0
        lda     tmp0+1
        adc     YearDigitPowers+1,y
        sta     tmp0+1
        lda     tmp2+1
        rts

; Copies the 3 letters for sim_month from MonthNames to tile_buffer+X
MonthToText:
        lda     sim_month
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        tay
        lda     #$03
        sta     tmp0
@letter_loop:
        lda     MonthNames,y
        iny
        sta     tile_buffer,x
        inx
        dec     tmp0
        bne     @letter_loop
        rts

; Interleaved pairs (read as +0 and +1). 16-bit words 1000, 100, 10, 1
YearDigitPowers:
        .byte   $E8,$03,$64,$00,$0A,$00,$01,$00
; JAN FEB ... DEC in the status font (A = $0A)
MonthNames:
        .byte   $13,$0A,$17,$0F,$0E,$0B,$16,$0A
        .byte   $1B,$0A,$19,$1B,$16,$0A,$22,$13
        .byte   $1E,$17,$13,$1E,$15,$0A,$1E,$10
        .byte   $1C,$0E,$19,$18,$0C,$1D,$17,$18
        .byte   $1F,$0D,$0E,$0C
; tmp0 = nametable offset of the date field (row 26, column 22 from the scroll); tmp2/tmp2+1 = tiles before/after the row wraps (8 in all)
DateDisplayAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$16
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp0
        clc
        adc     #$07
        cmp     #$20
        bcc     @no_wrap
        sbc     #$1F
        sta     tmp2+1
        lda     #$08
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @calc_address
@no_wrap:
        lda     #$08
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@calc_address:
        lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @no_carry
        inx
@no_carry:
        sta     tmp0
        stx     tmp0+1
        rts

; Queues the date field from tile_buffer to the PPU, splitting it where the row wraps
QueueDateText:
        ldx     ppu_queue_write
        ldy     #$00
        lda     tmp2
        sta     tmp4
        lda     tmp2+1
        sta     tmp4+1
        lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
@tile_loop:
        lda     tile_buffer,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @tile_loop
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp0
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     @tile_loop

@done:  stx     ppu_queue_write
        rts

; Nothing refers to it. Queues ExRAM byte $02 (CHR page 2) for tmp2 tiles at tmp0 (+$5C00), then tmp2+1 more from the start of the same row, like the date and funds fields do with tiles
UnusedQueueExramRow:
        ldx     ram_queue_write
        lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp2
        sta     ram_queue,x
        inx
@byte_loop:
        lda     #$02
        sta     ram_queue,x
        inx
        dec     tmp2
        bne     @byte_loop
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     tmp0
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp2
        sta     ram_queue,x
        inx
        jmp     @byte_loop

@done:  stx     ram_queue_write
        rts

; Far-called by bank $0C with X = menu item: 0 SaveCityWithPrompt, 1 LoadCityWithPrompt, 2 QuitToTitle, 3 QuitToPowerOff (each far-called with PRG RAM bank 0 at $8000)
RunSaveMenuChoice:
        txa
        pha
        lda     #$01
        sta     display_mode
        jsr     HideAllSprites
        jsr     WaitForNmi
        pla
        tax
        cpx     #$00
        bne     @not_save
        lda     #$01
        sta     sfx_request
        farcall SaveCityWithPrompt, $00, $F3
        jmp     @done

@not_save:
        dex
        bne     @not_load
        farcall LoadCityWithPrompt, $00, $F3
        jmp     @done

@not_load:
        dex
        bne     @power_off
        lda     #$01
        sta     sfx_request
        farcall QuitToTitle, $00, $F3
        jmp     @done

@power_off:
        lda     #$01
        sta     sfx_request
        farcall QuitToPowerOff, $00, $F3
@done:  lda     #$00
        sta     display_mode
        rts

; Asks yes/no; on Yes runs SaveCity, closes the window and returns carry set; otherwise carry clear
SaveCityWithPrompt:
        jsr     AskYesNo
        bcs     @declined
        jsr     SaveCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        sec
        rts

@declined:
        clc
        rts

; Copies city_map to save_city_map, graph_history to save_history and $05B4-$0633 to save_frontend; sets save_exists and save_valid to 1 and stores the checksum
SaveCity:
        dec     bankswitch_lock
        jsr     WramWriteEnable
        lda     #<city_map
        sta     tmp0
        lda     #>city_map
        sta     tmp0+1
        lda     #<save_city_map
        sta     tmp2
        lda     #>save_city_map
        sta     tmp2+1
        ldy     #$00
@map_loop:
        lda     (tmp0),y
        sta     (tmp2),y
        inc     tmp0
        bne     @inc_dest
        inc     tmp0+1
@inc_dest:
        inc     tmp2
        bne     @check_end
        inc     tmp2+1
@check_end:
        lda     tmp0
        cmp     #<(city_map + 5776)
        bne     @map_loop
        lda     tmp0+1
        cmp     #>(city_map + 5776)
        bne     @map_loop
        ldx     #$00
@copy_block2:
        lda     graph_history,x
        sta     save_history,x
        inx
        cpx     #$78
        bne     @copy_block2
        ldx     #$00
@copy_names:
        lda     name_strings,x
        sta     save_frontend,x
        inx
        cpx     #$80
        bne     @copy_names
        lda     #$01
        sta     save_exists
        sta     save_valid
        jsr     StoreSaveChecksum
        jsr     WramWriteDisable
        inc     bankswitch_lock
        rts

; Sets the window parameters ($89, $8B = $0B, $94, $96) and runs RunYesNoPrompt
AskYesNo:
        lda     #$01
        sta     window_slot
        lda     #$0B
        sta     window_type+1
        lda     #$09
        sta     window_x+1
        lda     #$0C
        sta     window_y+1
; Opens the window (bank $0C $943F) and moves a cursor between two choices. A on the first: carry clear, window left open. A on the second or B: window closed, carry set, A = 0 or $FF
RunYesNoPrompt:
        lda     #$80
        sta     LoadPalette
        lda     #$01
        sta     palette_upload_request
        jsr     WaitForNmi
        lda     #$FF
        sta     bankswitch_lock
        lda     #$00
        sta     yes_no_choice
        farcall OpenWindow, $FC, $FD
@input_loop:
        lda     #$00
        sta     oam_used
        jsr     WaitForNmi
        lda     #$37
        sta     MMC5_CHR_BANK3
        jsr     DrawYesNoCursor
        lda     pad1_pressed
        and     #$80
        bne     @a_pressed
        lda     pad1_pressed
        and     #$40
        bne     @b_pressed
        lda     pad1_pressed
        and     #$0F
        beq     @input_loop
        lda     #$40
        sta     sfx2_request
        lda     yes_no_choice
        beq     @select_second
        dec     yes_no_choice
        beq     @input_loop
@select_second:
        inc     yes_no_choice
        bne     @input_loop
@a_pressed:
        lda     yes_no_choice
        bne     @no_chosen
        jsr     HideAllSprites
        jsr     DrawYesChosen
        lda     #$20
        sta     sfx2_request
        lda     #$18
        sta     tmp0
@wait_loop:
        jsr     WaitForNmi
        dec     tmp0
        bne     @wait_loop
        clc
        rts

@no_chosen:
        lda     #$00
        pha
        beq     @close_window
@b_pressed:
        lda     #$FF
        pha
@close_window:
        jsr     HideAllSprites
        jsr     DrawNoChosen
        lda     #$20
        sta     sfx2_request
        jsr     HideAllSprites
        lda     #$00
        sta     bankswitch_lock
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        pla
        sec
        rts

; Draws metasprite 0 at y $90, x $78 or $A8 for yes_no_choice 0 or 1
DrawYesNoCursor:
        lda     #$00
        ldx     yes_no_choice
        beq     @set_x
        lda     #$30
@set_x: clc
        adc     #$78
        sta     sprite_x
        lda     #$90
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

; Draws metasprite $0C at (x $60, y $88)
DrawYesChosen:
        lda     #$0C
        sta     sprite_id
        lda     #$60
        bne     DrawChosenMarkAtX
; Draws metasprite $0D at (x $90, y $88)
DrawNoChosen:
        lda     #$0D
        sta     sprite_id
        lda     #$90
; A = x: draws metasprite sprite_id at (A, y $88) with attributes 0; shared tail of DrawYesChosen/DrawNoChosen
DrawChosenMarkAtX:
        sta     sprite_x
        lda     #$88
        sta     sprite_y
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

; If save_exists is 0 plays effect 2 and returns. Otherwise sets start_type 0, asks (AskYesNoLoad), and on Yes runs LoadCity, fades out and drops 16 bytes of stack. Checked in FCEUX: after Yes the city reloads and play goes on in the city view loaded city
LoadCityWithPrompt:
        lda     save_exists
        bne     @has_save
        lda     #$02
        sta     sfx_request
        bne     @done
@has_save:
        lda     #$00
        sta     start_type
        lda     #$01
        sta     sfx_request
        jsr     AskYesNoLoad
        bcs     @done
        jsr     LoadCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        jsr     FadeOut
        tsx
        txa
        clc
        adc     #$10
        tax
        txs
@done:  clc
        rts

; Like AskYesNo but with $8B = $10 (a different window)
AskYesNoLoad:
        lda     #$01
        sta     window_slot
        lda     #$10
        sta     window_type+1
        lda     #$09
        sta     window_x+1
        lda     #$0C
        sta     window_y+1
        jmp     RunYesNoPrompt

; Far-called by InitNewGame (bank $0A) with PRG RAM bank 0 at $8000: copies save_city_map into city_map, save_history into graph_history and save_frontend into $05B4-$0633
LoadCity:
        dec     bankswitch_lock
        jsr     WramWriteEnable
        lda     #<save_city_map
        sta     tmp0
        lda     #>save_city_map
        sta     tmp0+1
        lda     #<city_map
        sta     tmp2
        lda     #>city_map
        sta     tmp2+1
        ldy     #$00
@map_loop:
        lda     (tmp0),y
        sta     (tmp2),y
        inc     tmp0
        bne     @inc_dest
        inc     tmp0+1
@inc_dest:
        inc     tmp2
        bne     @check_end
        inc     tmp2+1
@check_end:
        lda     tmp2
        cmp     #<(city_map + 5776)
        bne     @map_loop
        lda     tmp2+1
        cmp     #>(city_map + 5776)
        bne     @map_loop
        ldx     #$00
@copy_block2:
        lda     save_history,x
        sta     graph_history,x
        inx
        cpx     #$78
        bne     @copy_block2
        ldx     #$00
@copy_names:
        lda     save_frontend,x
        sta     name_strings,x
        inx
        cpx     #$80
        bne     @copy_names
        jsr     WramWriteDisable
        inc     bankswitch_lock
        rts

; Asks yes/no: B returns; Yes saves first; Yes or No then goes to PowerOffScreen
QuitToPowerOff:
        jsr     AskYesNo
        bcc     @save_first
        cmp     #$FF
        bne     @power_off
        clc
        rts

@save_first:
        jsr     SaveCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        jsr     FadeOut
@power_off:
        jmp     PowerOffScreen

; Asks yes/no: B returns; Yes saves first; then sets $0583 to 0 (title screen), fades out and drops 16 bytes of stack
QuitToTitle:
        jsr     AskYesNo
        bcc     @save_first
        cmp     #$FF
        bne     @to_title
        clc
        rts

@save_first:
        jsr     SaveCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
@to_title:
        lda     #$00
        sta     game_phase
        jsr     FadeOut
        tsx
        txa
        clc
        adc     #$10
        tax
        txs
        rts

; Stops the music, clears the screen, prints 'Turn off power switch / with reset...', fades in and animates sprites forever
PowerOffScreen:
        lda     #$80
        sta     music_request
        lda     #$00
        sta     ppuctrl_shadow
        sta     PPUCTRL
        sta     ppumask_shadow
        sta     PPUMASK
        sta     power_off_anim
        lda     #$80
        sta     fixed_screen
        lda     #$53
        sta     MMC5_CHR_BANK3
        jsr     ClearScreenAndExram
        jsr     DrawPowerOffText
        lda     #$13
        sta     bg_palette
        lda     #$0B
        sta     sprite_palette
        lda     #$80
        sta     ppuctrl_shadow
        sta     PPUCTRL
        lda     #$1E
        sta     ppumask_shadow
        sta     PPUMASK
        jsr     FadeIn
        jsr     DrawPowerOffSprites
@forever:
        lda     #$FF
        sta     main_thread_busy
        jsr     WaitForNmi
        jsr     DrawPowerOffSprites
        jsr     HideUnusedSprites
        jmp     @forever

; Fills the 960 tiles of nametable $2000 with $20 and all of ExRAM ($5C00-$5FFF) with $59
ClearScreenAndExram:
        lda     #$20
        ldx     #$00
        sta     PPUADDR
        stx     PPUADDR
        ldy     #$1E
        lda     #$20
@row_loop:
        ldx     #$20
@tile_loop:
        sta     PPUDATA
        dex
        bne     @tile_loop
        dey
        bne     @row_loop
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp0
        ldy     #$00
        ldx     #$04
        lda     #$59
@exram_loop:
        sta     (tmp0),y
        iny
        bne     @exram_loop
        dex
        beq     @done
        inc     tmp0+1
        bne     @exram_loop
@done:  lda     #$01
        sta     MMC5_EXRAM_MODE
        rts

; Writes the two lines of text at $B2AC to VRAM $21E6 and $2226 (each ends with a byte >= $80)
DrawPowerOffText:
        lda     #$AC
        sta     tmp0
        lda     #$B2
        sta     tmp0+1
        ldy     #$00
        lda     #$21
        ldx     #$E6
        sta     PPUADDR
        stx     PPUADDR
@line1_loop:
        lda     (tmp0),y
        bmi     @line2
        sta     PPUDATA
        iny
        bne     @line1_loop
@line2: iny
        lda     #$22
        ldx     #$26
        sta     PPUADDR
        stx     PPUADDR
@line2_loop:
        lda     (tmp0),y
        bmi     @done
        sta     PPUDATA
        iny
        bne     @line2_loop
@done:  rts

        .byte   $54,$75,$72,$6E,$20,$6F,$66,$66
        .byte   $20,$70,$6F,$77,$65,$72,$20,$73
        .byte   $77,$69,$74,$63,$68,$FF,$77,$69
        .byte   $74,$68,$20,$72,$65,$73,$65,$74
        .byte   $2E,$2E,$2E,$FF
; Draws metasprite $A2 at (x $78, y $40) and a frame from PowerOffAnimSteps at (x $78, y $48); $0582 counts 0-$51 and repeats
DrawPowerOffSprites:
        lda     #$78
        sta     sprite_x
        lda     #$40
        sta     sprite_y
        lda     #$A2
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        lda     power_off_anim
        ldx     #$00
@find_step:
        cmp     PowerOffAnimSteps,x
        bcc     @found_step
        inx
        inx
        bcs     @find_step
@found_step:
        lda     PowerOffAnimSteps+1,x
        cmp     #$FF
        beq     @advance_counter
        sta     sprite_id
        lda     #$78
        sta     sprite_x
        lda     #$48
        sta     sprite_y
        jsr     DrawMetaspriteFlip
@advance_counter:
        ldx     power_off_anim
        inx
        cpx     #$52
        bcc     @store_counter
        ldx     #$00
@store_counter:
        stx     power_off_anim
        rts

; Interleaved pairs (read as +0 and +1). Pairs (limit, metasprite): the first pair whose limit is above $0582 is drawn; $FF = nothing
PowerOffAnimSteps:
        .byte   $0A,$A3,$16,$A4,$24,$A5,$34,$A6
        .byte   $3F,$A7,$42,$A8,$52,$FF
; Far-called by bank $09 for a new city: seeds rng_state from map_number and builds a random map in city_map; about 1 in 6 maps use GenBorderedMap
GenerateMap:
        lda     #$FF
        sta     bankswitch_lock
        lda     map_number
        sta     rng_state
        lda     map_number+1
        sta     rng_state+1
        rol     rng_state
        rol     rng_state+1
        rol     a
        rol     rng_state
        rol     rng_state+1
        rol     a
        rol     rng_state
        rol     rng_state+1
        rol     a
        adc     map_number
        sta     rng_state+2
        jsr     NextRandom
        jsr     NextRandom
        jsr     NextRandom
        cmp     #$2B
        bcs     @normal_map
        jsr     GenBorderedMap
        lda     #$00
        sta     bankswitch_lock
        rts

@normal_map:
        jsr     ClearCityMap
        jsr     PickGenStart
        jsr     GenWalksFromStart
        jsr     GenBlobs
        jsr     ShapeValue3Edges
        jsr     ConvertGenValues
        jsr     GenScatterPatches
        jsr     ConvertRemainingGenValues
        lda     #$00
        sta     bankswitch_lock
        rts

; Fills a 2-tile border of value 2 around a 0 interior, roughens its inner edge with StampSmallBrush, then runs the usual finishing passes. Value 2 becomes open water ($BD), so the map is an island ringed by water
GenBorderedMap:
        lda     #$4B
        sta     gen_x
        sta     gen_y
@fill_loop:
        lda     #$02
        ldx     gen_x
        cpx     #$02
        bcc     @set_value
        cpx     #$4A
        bcs     @set_value
        ldx     gen_y
        cpx     #$02
        bcc     @set_value
        cpx     #$4A
        bcs     @set_value
        lda     #$00
@set_value:
        jsr     SetGenTile
        dec     gen_y
        bpl     @fill_loop
        dec     gen_x
        bmi     @start_roughen
        lda     #$4B
        sta     gen_y
        jmp     @fill_loop

@start_roughen:
        lda     #$00
        sta     gen_x
@top_bottom_loop:
        ldx     #$09
        jsr     RandomBelowX
        sta     gen_walk_y
        lda     gen_x
        sta     gen_walk_x
        jsr     StampSmallBrush
        ldx     #$09
        jsr     RandomBelowX
        sta     tmp0
        lda     #$47
        sec
        sbc     tmp0
        sta     gen_walk_y
        jsr     StampSmallBrush
        lda     #$00
        sta     gen_walk_y
        jsr     StampSmallBrush
        lda     #$48
        sta     gen_walk_y
        jsr     StampSmallBrush
        ldx     gen_x
        inx
        inx
        stx     gen_x
        cpx     #$4C
        bcc     @top_bottom_loop
        lda     #$00
        sta     gen_y
@left_right_loop:
        ldx     #$09
        jsr     RandomBelowX
        sta     gen_walk_x
        lda     gen_y
        sta     gen_walk_y
        jsr     StampSmallBrush
        ldx     #$09
        jsr     RandomBelowX
        sta     tmp0
        lda     #$47
        sec
        sbc     tmp0
        sta     gen_walk_x
        jsr     StampSmallBrush
        lda     #$00
        sta     gen_walk_x
        jsr     StampSmallBrush
        lda     #$48
        sta     gen_walk_x
        jsr     StampSmallBrush
        ldx     gen_y
        inx
        inx
        stx     gen_y
        cpx     #$4C
        bcc     @left_right_loop
        jsr     ShapeValue3Edges
        jsr     ConvertGenValues
        jsr     GenScatterPatches
        jsr     ConvertRemainingGenValues
        rts

; Writes A to city_map at ($0573, $0574)
SetGenTile:
        pha
        lda     gen_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        pla
        sta     (tmp0),y
        rts

; Zeroes city_map and power_bitmap ($6000-$768F)
ClearCityMap:
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
@clear_loop:
        lda     #$00
        sta     (tmp0),y
        inc     tmp0
        bne     @check_end
        inc     tmp0+1
@check_end:
        lda     tmp0+1
        cmp     #$76
        bcc     @clear_loop
        lda     tmp0
        cmp     #$90
        bcc     @clear_loop
        rts

; Sets ($0573, $0574) and ($0575, $0576) to the same random point, each 26-50
PickGenStart:
        ldx     #$19
        jsr     RandomBelowX
        clc
        adc     #$1A
        sta     gen_x
        sta     gen_walk_x
        ldx     #$19
        jsr     RandomBelowX
        clc
        adc     #$1A
        sta     gen_y
        sta     gen_walk_y
        rts

; From the start point: WalkWideBrush in a random direction, then in the opposite one, then WalkSmallBrush in a random direction 0-3. The wide brush makes water and coast with a boat channel ($FE) down its centre: a river
GenWalksFromStart:
        ldx     #$04
        jsr     RandomBelowX
        sta     gen_base_dir
        sta     gen_dir
        jsr     WalkWideBrush
        lda     gen_x
        sta     gen_walk_x
        lda     gen_y
        sta     gen_walk_y
        lda     gen_base_dir
        eor     #$04
        sta     gen_base_dir
        sta     gen_dir
        jsr     WalkWideBrush
        lda     gen_x
        sta     gen_walk_x
        lda     gen_y
        sta     gen_walk_y
        ldx     #$04
        jsr     RandomBelowX
        sta     gen_base_dir
        jsr     WalkSmallBrush
        rts

; Random walk from ($0575, $0576) in direction $057E, running StampWideBrush each step until the point leaves the map; sometimes snaps back to $057F
WalkWideBrush:
        jsr     WalkPointInRange
        bcs     @done
        jsr     StampWideBrush
        jsr     NextRandom
        and     #$01
        beq     @try_turn_left
        inc     gen_dir
@try_turn_left:
        jsr     NextRandom
        and     #$01
        beq     @try_snap_back
        dec     gen_dir
@try_snap_back:
        jsr     NextRandom
        cmp     #$18
        bcs     @step
        lda     gen_base_dir
        sta     gen_dir
@step:  jsr     StepWalkPoint
        jmp     WalkWideBrush

@done:  rts

; Same as WalkWideBrush but with StampSmallBrush
WalkSmallBrush:
        jsr     WalkPointInRange
        bcs     @done
        jsr     StampSmallBrush
        jsr     NextRandom
        and     #$01
        beq     @try_turn_left
        inc     gen_dir
@try_turn_left:
        jsr     NextRandom
        and     #$01
        beq     @try_snap_back
        dec     gen_dir
@try_snap_back:
        jsr     NextRandom
        cmp     #$14
        bcs     @step
        lda     gen_base_dir
        sta     gen_dir
@step:  jsr     StepWalkPoint
        jmp     WalkSmallBrush

@done:  rts

; Runs ScatterWalk at 23-72 random points, then ShapeScatterEdges twice. The patches become tiles $CE-$DF: forests
GenScatterPatches:
        ldx     #$32
        jsr     RandomBelowX
        clc
        adc     #$17
        sta     gen_patches_left
@patch_loop:
        ldx     #$4C
        jsr     RandomBelowX
        sta     gen_walk_x
        ldx     #$4C
        jsr     RandomBelowX
        sta     gen_walk_y
        jsr     ScatterWalk
        dec     gen_patches_left
        bne     @patch_loop
        jsr     ShapeScatterEdges
        jsr     ShapeScatterEdges
        rts

; Random walk of 23-82 steps from ($0575, $0576), writing 5 to each empty (0) cell it visits
ScatterWalk:
        ldx     #$3C
        jsr     RandomBelowX
        clc
        adc     #$17
        sta     gen_steps_left
        lda     gen_walk_x
        sta     gen_plot_x
        lda     gen_walk_y
        sta     gen_plot_y
@step_loop:
        ldx     #$08
        jsr     RandomBelowX
        sta     gen_dir
        jsr     StepPlotPoint
        jsr     PlotPointInBounds
        bcs     @done
        lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        bne     @next_step
        lda     #$05
        sta     (tmp0),y
@next_step:
        dec     gen_steps_left
        bne     @step_loop
@done:  rts

; 1-5 random centres, each with 1-7 stamps (StampSmallBrush or, 20%, StampWideBrush) within 3 cells of it. The stamps make water and coast, so these are lakes
GenBlobs:
        ldx     #$05
        jsr     RandomBelowX
        tax
        inx
        stx     gen_blobs_left
@centre_loop:
        ldx     #$3E
        jsr     RandomBelowX
        clc
        adc     #$03
        sta     gen_walk_x
        ldx     #$3E
        jsr     RandomBelowX
        clc
        adc     #$03
        sta     gen_walk_y
        ldx     #$06
        jsr     RandomBelowX
        adc     #$01
        sta     gen_stamps_left
@stamp_loop:
        ldx     #$07
        jsr     RandomBelowX
        sec
        sbc     #$03
        clc
        adc     gen_walk_x
        sta     gen_plot_x
        ldx     #$07
        jsr     RandomBelowX
        sec
        sbc     #$03
        clc
        adc     gen_walk_y
        sta     gen_plot_y
        jsr     NextRandom
        cmp     #$34
        bcc     @wide_stamp
        jsr     StampSmallBrush
        jmp     @next_stamp

@wide_stamp:
        jsr     StampWideBrush
@next_stamp:
        dec     gen_stamps_left
        bne     @stamp_loop
        dec     gen_blobs_left
        bne     @centre_loop
        rts

; Moves ($0577, $0578) one cell in direction $057E (0-7, masked)
StepPlotPoint:
        lda     gen_dir
        and     #$07
        sta     gen_dir
        ldx     gen_dir
        lda     gen_plot_x
        clc
        adc     DirectionDx,x
        sta     gen_plot_x
        lda     gen_plot_y
        clc
        adc     DirectionDy,x
        sta     gen_plot_y
        rts

; Moves ($0575, $0576) one cell in direction $057E (0-7, masked)
StepWalkPoint:
        lda     gen_dir
        and     #$07
        sta     gen_dir
        ldx     gen_dir
        lda     gen_walk_x
        clc
        adc     DirectionDx,x
        sta     gen_walk_x
        lda     gen_walk_y
        clc
        adc     DirectionDy,x
        sta     gen_walk_y
        rts

; X step for directions 0-7 (0 = up, then clockwise)
DirectionDx:
        .byte   $00,$01,$01,$01,$00,$FF,$FF,$FF
; Y step for directions 0-7
DirectionDy:
        .byte   $FF,$FF,$00,$01,$01,$01,$00,$FF
; Writes the 7x7 pattern WideBrushValues with its top-left at ($0575, $0576) through PlotGenTile (0 entries skipped)
StampWideBrush:
        lda     #$00
        sta     wide_brush_cell
@cell_loop:
        ldx     wide_brush_cell
        lda     gen_walk_x
        clc
        adc     WideBrushDx,x
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     WideBrushDy,x
        sta     gen_plot_y
        lda     WideBrushValues,x
        beq     @next_cell
        jsr     PlotGenTile
@next_cell:
        ldx     wide_brush_cell
        inx
        stx     wide_brush_cell
        cpx     #$31
        bcc     @cell_loop
        rts

; 7x7 pattern: 4 in the centre, 2 around it, 3 at the edge, 0 at the corners
WideBrushValues:
        .byte   $00,$00,$03,$03,$03,$00,$00,$00
        .byte   $03,$02,$02,$02,$03,$00,$03,$02
        .byte   $02,$02,$02,$02,$03,$03,$02,$02
        .byte   $04,$02,$02,$03,$03,$02,$02,$02
        .byte   $02,$02,$03,$00,$03,$02,$02,$02
        .byte   $03,$00,$00,$00,$03,$03,$03,$00
        .byte   $00
; Column (0-6) of each WideBrushValues entry
WideBrushDx:
        .byte   $00,$01,$02,$03,$04,$05,$06,$00
        .byte   $01,$02,$03,$04,$05,$06,$00,$01
        .byte   $02,$03,$04,$05,$06,$00,$01,$02
        .byte   $03,$04,$05,$06,$00,$01,$02,$03
        .byte   $04,$05,$06,$00,$01,$02,$03,$04
        .byte   $05,$06,$00,$01,$02,$03,$04,$05
        .byte   $06
; Row (0-6) of each WideBrushValues entry
WideBrushDy:
        .byte   $00,$00,$00,$00,$00,$00,$00,$01
        .byte   $01,$01,$01,$01,$01,$01,$02,$02
        .byte   $02,$02,$02,$02,$02,$03,$03,$03
        .byte   $03,$03,$03,$03,$04,$04,$04,$04
        .byte   $04,$04,$04,$05,$05,$05,$05,$05
        .byte   $05,$05,$06,$06,$06,$06,$06,$06
        .byte   $06
; Writes the 4x4 pattern SmallBrushValues with its top-left at ($0575, $0576) through PlotGenTile
StampSmallBrush:
        lda     #$00
        sta     small_brush_cell
@cell_loop:
        ldx     small_brush_cell
        lda     gen_walk_x
        clc
        adc     SmallBrushDx,x
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     SmallBrushDy,x
        sta     gen_plot_y
        lda     SmallBrushValues,x
        beq     @next_cell
        jsr     PlotGenTile
@next_cell:
        ldx     small_brush_cell
        inx
        stx     small_brush_cell
        cpx     #$10
        bcc     @cell_loop
        rts

; 4x4 pattern: 2 in the middle, 3 around it, 0 at the corners
SmallBrushValues:
        .byte   $00,$03,$03,$00,$03,$02,$02,$03
        .byte   $03,$02,$02,$03,$00,$03,$03,$00
; Column (0-3) of each SmallBrushValues entry
SmallBrushDx:
        .byte   $00,$01,$02,$03,$00,$01,$02,$03
        .byte   $00,$01,$02,$03,$00,$01,$02,$03
; Row (0-3) of each SmallBrushValues entry
SmallBrushDy:
        .byte   $00,$00,$00,$00,$01,$01,$01,$01
        .byte   $02,$02,$02,$02,$03,$03,$03,$03
; Writes A to city_map at ($0577, $0578) if that is on the map; a cell holding 4 is kept, a cell holding 2 only takes 4
PlotGenTile:
        pha
        jsr     PlotPointInBounds
        bcs     @keep_cell
        lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        beq     @write_value
        cmp     #$04
        beq     @keep_cell
        cmp     #$02
        bne     @write_value
        pla
        cmp     #$04
        beq     @store
        rts

@keep_cell:
        pla
        rts

@write_value:
        pla
@store: sta     (tmp0),y
        rts

; Carry clear if $0577 and $0578 are both below 76
PlotPointInBounds:
        lda     gen_plot_x
        cmp     #$4C
        bcs     @out_of_bounds
        lda     gen_plot_y
        cmp     #$4C
        bcs     @out_of_bounds
        clc
        rts

@out_of_bounds:
        sec
        rts

; Carry clear if $0575 and $0576 are each in -4..73
WalkPointInRange:
        lda     gen_walk_x
        bpl     @x_positive
        cmp     #$FC
        bcc     @out_of_range
        bcs     @check_y
@x_positive:
        cmp     #$4A
        bcs     @out_of_range
@check_y:
        lda     gen_walk_y
        bpl     @y_positive
        cmp     #$FC
        bcc     @out_of_range
        clc
        rts

@y_positive:
        cmp     #$4A
        bcs     @out_of_range
        bcs     @out_of_range
        rts

@out_of_range:
        sec
        rts

; For each cell holding 1-127, builds a mask of which of its 4 neighbours are on the map and hold 1-127, and replaces it with ScatterEdgeShapes[mask] (cells with too few neighbours become 0)
ShapeScatterEdges:
        lda     #$00
        sta     gen_walk_x
        sta     gen_walk_y
@cell_loop:
        lda     gen_walk_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_walk_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        bmi     @next_cell
        beq     @next_cell
        lda     #$00
        sta     gen_edge_mask
        sty     tmp4
@neighbour_loop:
        ldy     tmp4
        cpy     #$04
        bcs     @replace_cell
        lda     gen_walk_x
        clc
        adc     NeighbourDx,y
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     NeighbourDy,y
        sta     gen_plot_y
        jsr     PlotPointInBounds
        bcs     @bit_clear
        lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        bmi     @bit_clear
        beq     @bit_clear
        sec
        bcs     @shift_bit
@bit_clear:
        clc
@shift_bit:
        rol     gen_edge_mask
        inc     tmp4
        bne     @neighbour_loop
@replace_cell:
        ldx     gen_edge_mask
        lda     ScatterEdgeShapes,x
        ldy     #$00
        sta     (tmp0),y
@next_cell:
        inc     gen_walk_x
        lda     gen_walk_x
        cmp     #$4C
        bcs     @next_row
        jmp     @cell_loop

@next_row:
        inc     gen_walk_y
        lda     gen_walk_y
        cmp     #$4C
        bcs     @done
        lda     #$00
        sta     gen_walk_x
        jmp     @cell_loop

@done:  rts

; Replacement value per neighbour mask (bit 3 left, 2 right, 1 down, 0 up)
ScatterEdgeShapes:
        .byte   $00,$00,$00,$00,$00,$16,$10,$13
        .byte   $00,$18,$12,$15,$00,$17,$11,$14
; For each cell holding 3, builds a mask of its non-zero neighbours (off the map: uses the opposite neighbour, inverted) and replaces it with Value3EdgeShapes[mask]
ShapeValue3Edges:
        lda     #$00
        sta     gen_walk_x
        sta     gen_walk_y
@cell_loop:
        lda     gen_walk_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_walk_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        cmp     #$03
        beq     @is_value_3
        jmp     @next_cell

@is_value_3:
        lda     #$00
        sta     gen_edge_mask
        sty     tmp4
@neighbour_loop:
        ldy     tmp4
        cpy     #$04
        bcc     @check_neighbour
        jmp     @replace_cell

@check_neighbour:
        lda     gen_walk_x
        clc
        adc     NeighbourDx,y
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     NeighbourDy,y
        sta     gen_plot_y
        jsr     PlotPointInBounds
        bcc     @on_map
        ldy     tmp4
        lda     NeighbourDx,y
        eor     #$FF
        clc
        adc     #$01
        clc
        adc     gen_walk_x
        sta     gen_plot_x
        lda     NeighbourDy,y
        eor     #$FF
        clc
        adc     #$01
        clc
        adc     gen_walk_y
        sta     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        bne     @bit_clear
        sec
        bcs     @shift_bit
@on_map:lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        beq     @bit_clear
        sec
        bcs     @shift_bit
@bit_clear:
        clc
@shift_bit:
        rol     gen_edge_mask
        inc     tmp4
        beq     @replace_cell
        jmp     @neighbour_loop

@replace_cell:
        ldx     gen_edge_mask
        lda     Value3EdgeShapes,x
        ldy     #$00
        sta     (tmp0),y
@next_cell:
        inc     gen_walk_x
        lda     gen_walk_x
        cmp     #$4C
        bcs     @next_row
        jmp     @cell_loop

@next_row:
        inc     gen_walk_y
        lda     gen_walk_y
        cmp     #$4C
        bcs     @done
        lda     #$00
        sta     gen_walk_x
        jmp     @cell_loop

@done:  rts

; X offsets of the four neighbours: left, right, down, up
NeighbourDx:
        .byte   $FF,$01,$00,$00
; Y offsets of the four neighbours
NeighbourDy:
        .byte   $00,$00,$01,$FF
; Replacement value per neighbour mask for ShapeValue3Edges
Value3EdgeShapes:
        .byte   $00,$00,$00,$07,$00,$15,$10,$13
        .byte   $00,$17,$12,$14,$07,$16,$11,$07
; Last pass: 0 becomes map tile $90 (empty land); 1-127 becomes value + $BE, or + $C7 at random; tiles $80 and up are left alone
ConvertRemainingGenValues:
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
@cell_loop:
        lda     (tmp0),y
        bmi     @next_cell
        beq     @empty_land
        clc
        adc     #$BE
        pha
        jsr     NextRandom
        lsr     a
        pla
        bcs     @store
        adc     #$09
@store: sta     (tmp0),y
@next_cell:
        inc     tmp0
        bne     @check_end
        inc     tmp0+1
@check_end:
        lda     tmp0+1
        cmp     #$76
        bcc     @cell_loop
        lda     tmp0
        cmp     #$90
        bcc     @cell_loop
        rts

@empty_land:
        lda     #$90
        sta     (tmp0),y
        bne     @next_cell
        lda     #$D2
        sta     (tmp0),y
        bne     @next_cell
; 2 and 7 become tile $BD, 4 becomes $FE, other 1-127 become value + $AE (or + $B6 at random); 0 is left alone (the lda #$90 there is never stored)
ConvertGenValues:
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
@cell_loop:
        lda     (tmp0),y
        beq     @leave_zero
        cmp     #$02
        beq     @to_tile_bd
        cmp     #$07
        beq     @to_tile_bd
        cmp     #$04
        beq     @to_tile_fe
        clc
        adc     #$AE
        pha
        jsr     NextRandom
        lsr     a
        pla
        bcs     @store
        adc     #$08
@store: sta     (tmp0),y
@next_cell:
        inc     tmp0
        bne     @check_end
        inc     tmp0+1
@check_end:
        lda     tmp0+1
        cmp     #$76
        bcc     @cell_loop
        lda     tmp0
        cmp     #$90
        bcc     @cell_loop
        rts

@leave_zero:
        lda     #$90
        bne     @next_cell
@to_tile_bd:
        lda     #$BD
        sta     (tmp0),y
        bne     @next_cell
@to_tile_fe:
        lda     #$FE
        sta     (tmp0),y
        bne     @next_cell
; A = random 0..X-1 (NextRandom * X / 256 through the MMC5 multiplier)
RandomBelowX:
        jsr     NextRandom
        sta     MMC5_MUL_B
        stx     MMC5_MUL_A
        ldx     MMC5_MUL_A
        lda     MMC5_MUL_B
        rts

; Far-called by bank $0C/$0D: formats population into tile_buffer and queues it at row 26, column 14 (from the scroll)
DrawPopulation:
        jsr     LoadPopulationTmp
        jsr     PopulationToDigits
        jsr     PopulationDisplayAddress
        jsr     QueuePopulationText
        rts

; tmp0-tmp2 = population (3 bytes)
LoadPopulationTmp:
        lda     population
        sta     tmp0
        lda     population+1
        sta     tmp0+1
        lda     population+2
        sta     tmp2
        rts

; Writes the value in tmp0-tmp2 as 6 digit tiles at tile_buffer, leading zeros as $DF blanks
PopulationToDigits:
        lda     #$00
        sta     tmp2+1
        ldy     #$00
        ldx     #$05
@digit_loop:
        jsr     NextPopulationDigit
        cmp     #$00
        bne     @store_digit
        lda     tmp2+1
        bne     @inner_zero
        cpx     #$00
        beq     @store_digit
        lda     #$DF
        sta     tile_buffer,y
        bne     @next_digit
@store_digit:
        sta     tile_buffer,y
        dec     tmp2+1
@next_digit:
        iny
        dex
        bpl     @digit_loop
        rts

@inner_zero:
        lda     #$00
        sta     tile_buffer,y
        beq     @next_digit
; Digit X of tmp0-tmp2: subtracts PopDigitPow* entry X until negative; A = count
NextPopulationDigit:
        lda     #$00
        sta     tmp4
@subtract_loop:
        sec
        lda     tmp0
        sbc     PopDigitPowLo,x
        sta     tmp0
        lda     tmp0+1
        sbc     PopDigitPowMid,x
        sta     tmp0+1
        lda     tmp2
        sbc     PopDigitPowHi,x
        sta     tmp2
        bcc     @undo_subtract
        inc     tmp4
        bne     @subtract_loop
@undo_subtract:
        clc
        lda     tmp0
        adc     PopDigitPowLo,x
        sta     tmp0
        lda     tmp0+1
        adc     PopDigitPowMid,x
        sta     tmp0+1
        lda     tmp2
        adc     PopDigitPowHi,x
        sta     tmp2
        lda     tmp4
        rts

; Low bytes of 1, 10 ... 100,000
PopDigitPowLo:
        .byte   $01,$0A,$64,$E8,$10,$A0
; Middle bytes of the same powers of ten
PopDigitPowMid:
        .byte   $00,$00,$00,$03,$27,$86
; High bytes of the same powers of ten
PopDigitPowHi:
        .byte   $00,$00,$00,$00,$00,$01
; tmp0 = nametable address of the population field (row 26, column 14 from the scroll); tmp2/tmp2+1 = tiles before/after the row wraps (6 in all)
PopulationDisplayAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$0E
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp0
        clc
        adc     #$05
        cmp     #$20
        bcc     @no_wrap
        sbc     #$1F
        sta     tmp2+1
        lda     #$06
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @calc_address
@no_wrap:
        lda     #$06
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@calc_address:
        lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @no_carry
        inx
@no_carry:
        sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

; Queues tmp2 bytes of tile_buffer to the PPU at tmp0, then tmp2+1 more at the start of the row
QueuePopulationText:
        ldx     ppu_queue_write
        ldy     #$00
        lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
@tile_loop:
        lda     tile_buffer,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @tile_loop
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     tmp0
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        jmp     @tile_loop

@done:  stx     ppu_queue_write
        rts

; Each banner frame: sets bit 0 of banner_pad_combo if the two pads together hold A+B+Up+Down+Left+Right, bit 1 if both pads share a button and pad1_held > pad2_held
CheckBannerPadCombo:
        lda     pad1_held
        ora     pad2_held
        and     #$CF
        cmp     #$CF
        bne     @check_shared
        lda     banner_pad_combo
        ora     #$01
        sta     banner_pad_combo
        rts

@check_shared:
        lda     pad1_held
        and     pad2_held
        beq     @done
        lda     pad1_held
        cmp     pad2_held
        beq     @done
        bcc     @done
        lda     banner_pad_combo
        ora     #$02
        sta     banner_pad_combo
@done:  rts

; If banner_pad_combo is 3, toggles bit 4 of option_flags (with it set, bank $07 $8461 charges nothing for building)
ApplyBannerPadCombo:
        lda     banner_pad_combo
        cmp     #$03
        bne     @done
        lda     option_flags
        eor     #$10
        sta     option_flags
@done:  rts

; Bumps the stored checksum so the next boot fails the check and clears save RAM, then jumps to Reset
EraseSaveAndReset:
        jsr     WramWriteEnable
        inc     save_checksum
        jsr     WramWriteDisable
        jmp     Reset

; Computes SaveChecksum and stores it in save_checksum (PRG RAM bank 0 at $8000)
StoreSaveChecksum:
        jsr     SaveChecksum
        lda     tmp2
        sta     save_checksum
        lda     tmp2+1
        sta     save_checksum+1
        rts

; Called by Reset: if the checksum doesn't match, clears $8000-$9FFF and bumps save_checksum
CheckSaveRam:
        jsr     SaveChecksum
        lda     save_checksum
        cmp     tmp2
        bne     ClearSaveRam
        lda     save_checksum+1
        cmp     tmp2+1
        bne     ClearSaveRam
        lda     save_scenarios_won
        sta     scenarios_won
        lda     save_bonus_unlocked
        sta     bonus_unlocked
        lda     save_valid
        sta     save_exists
        rts

; CheckSaveRam when the checksum fails: zeroes PRG RAM $8000-$9FFF and save_exists, then increments save_checksum
ClearSaveRam:
        lda     #$80
        sta     tmp0+1
        lda     #$00
        sta     tmp0
        sta     save_exists
        tay
@clear_loop:
        sta     (tmp0),y
        iny
        bne     @clear_loop
        inc     tmp0+1
        ldx     tmp0+1
        cpx     #$A0
        bne     @clear_loop
        inc     save_checksum
        rts

; 16-bit CRC-style value (shift right, XOR $C005) over save_history to $9FFF and two zero bytes
SaveChecksum:
        ldy     #$00
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp2
        sty     tmp2+1
        sty     tmp0
        lda     #>save_history
        sta     tmp0+1
        ldy     #<save_history
@byte_loop:
        lda     (tmp0),y
        jsr     CrcAddByte
        iny
        bne     @byte_loop
        inc     tmp0+1
        lda     tmp0+1
        cmp     #$A0
        bne     @byte_loop
        lda     #$00
        jsr     CrcAddByte
        lda     #$00
; Adds A to the running SaveChecksum value in tmp2/tmp2+1 (8 shift-right steps, XOR $C005 when a 1 falls out)
CrcAddByte:
        sta     tmp6
        lda     tmp2
        sta     tmp4
        lda     tmp2+1
        sta     tmp4+1
        ldx     #$00
@bit_loop:
        lsr     tmp6
        ror     tmp4+1
        ror     tmp4
        bcc     @next_bit
        lda     tmp4
        eor     #$05
        sta     tmp4
        lda     tmp4+1
        eor     #$C0
        sta     tmp4+1
@next_bit:
        inx
        cpx     #$08
        bne     @bit_loop
        lda     tmp4
        sta     tmp2
        lda     tmp4+1
        sta     tmp2+1
        rts

; 'I AM GOD   I WISH YOU HAPPY', $FF: shown when debug mode (option_flags bit 4) is turned on
TickerGodOn:
        .byte   $12,$DF,$0A,$16,$DF,$10,$18,$0D
        .byte   $DF,$DF,$DF,$12,$DF,$20,$12,$1C
        .byte   $11,$DF,$22,$18,$1E,$DF,$11,$0A
        .byte   $19,$19,$22,$FF
; 'I AM GOD   DEBUG OFF', $FF: shown when it is turned off
TickerGodOff:
        .byte   $12,$DF,$0A,$16,$DF,$10,$18,$0D
        .byte   $DF,$DF,$DF,$0D,$0E,$0B,$1E,$10
        .byte   $DF,$18,$0F,$0F,$FF
; Low bytes of the 25 ticker message texts, indexed by ticker_message
TickerTextLo:
        .byte   $E7,$05,$22,$3F,$53,$6A,$7E,$99
        .byte   $B6,$D3,$F5,$19,$3D,$66,$90,$AE
        .byte   $CE,$E2,$F5,$05,$1A,$34,$4D,$60
        .byte   $85
; High bytes of the same
TickerTextHi:
        .byte   $BC,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BF,$BF,$BF,$BF,$BF
        .byte   $BF
; The 25 messages, each ended by $FF; letters are $0A-$23 (A-Z), digits $00-$09, $DF a blank. List in docs/bank03.md
TickerTexts:
        .byte   $16,$18,$1B,$0E,$DF,$1B,$0E,$1C
        .byte   $12,$0D,$0E,$17,$1D,$12,$0A,$15
        .byte   $DF,$23,$18,$17,$0E,$1C,$DF,$17
        .byte   $0E,$0E,$0D,$0E,$0D,$FF,$16,$18
        .byte   $1B,$0E,$DF,$0C,$18,$16,$16,$0E
        .byte   $1B,$0C,$12,$0A,$15,$DF,$23,$18
        .byte   $17,$0E,$1C,$DF,$17,$0E,$0E,$0D
        .byte   $0E,$0D,$FF,$16,$18,$1B,$0E,$DF
        .byte   $12,$17,$0D,$1E,$1C,$1D,$1B,$12
        .byte   $0A,$15,$DF,$23,$18,$17,$0E,$1C
        .byte   $DF,$17,$0E,$0E,$0D,$0E,$0D,$FF
        .byte   $16,$18,$1B,$0E,$DF,$1B,$18,$0A
        .byte   $0D,$1C,$DF,$1B,$0E,$1A,$1E,$12
        .byte   $1B,$0E,$0D,$FF,$12,$17,$0A,$0D
        .byte   $0E,$1A,$1E,$0A,$1D,$0E,$DF,$1B
        .byte   $0A,$12,$15,$DF,$1C,$22,$1C,$1D
        .byte   $0E,$16,$FF,$0B,$1E,$12,$15,$0D
        .byte   $DF,$0A,$DF,$19,$18,$20,$0E,$1B
        .byte   $DF,$19,$15,$0A,$17,$1D,$FF,$1B
        .byte   $0E,$1C,$12,$0D,$0E,$17,$1D,$1C
        .byte   $DF,$0D,$0E,$16,$0A,$17,$0D,$DF
        .byte   $0A,$DF,$1C,$1D,$0A,$0D,$12,$1E
        .byte   $16,$FF,$12,$17,$0D,$1E,$1C,$1D
        .byte   $1B,$22,$DF,$1B,$0E,$1A,$1E,$12
        .byte   $1B,$0E,$1C,$DF,$0A,$DF,$1C,$0E
        .byte   $0A,$DF,$19,$18,$1B,$1D,$FF,$0C
        .byte   $18,$16,$16,$0E,$1B,$0C,$0E,$DF
        .byte   $1B,$0E,$1A,$1E,$12,$1B,$0E,$1C
        .byte   $DF,$0A,$17,$DF,$0A,$12,$1B,$19
        .byte   $18,$1B,$1D,$FF,$0C,$12,$1D,$12
        .byte   $23,$0E,$17,$1C,$DF,$0D,$0E,$16
        .byte   $0A,$17,$0D,$DF,$0A,$DF,$0F,$12
        .byte   $1B,$0E,$DF,$0D,$0E,$19,$0A,$1B
        .byte   $1D,$16,$0E,$17,$1D,$FF,$0C,$12
        .byte   $1D,$12,$23,$0E,$17,$1C,$DF,$0D
        .byte   $0E,$16,$0A,$17,$0D,$DF,$0A,$DF
        .byte   $19,$18,$15,$12,$0C,$0E,$DF,$0D
        .byte   $0E,$19,$0A,$1B,$1D,$16,$0E,$17
        .byte   $1D,$FF,$0B,$15,$0A,$0C,$14,$18
        .byte   $1E,$1D,$1C,$DF,$1B,$0E,$19,$18
        .byte   $1B,$1D,$0E,$0D,$DF,$DF,$0C,$11
        .byte   $0E,$0C,$14,$DF,$19,$18,$20,$0E
        .byte   $1B,$DF,$16,$0A,$19,$FF,$0C,$12
        .byte   $1D,$12,$23,$0E,$17,$1C,$DF,$1E
        .byte   $19,$1C,$0E,$1D,$DF,$DF,$1D,$11
        .byte   $0E,$DF,$1D,$0A,$21,$DF,$1B,$0A
        .byte   $1D,$0E,$DF,$12,$1C,$DF,$1D,$18
        .byte   $18,$DF,$11,$12,$10,$11,$FF,$1B
        .byte   $18,$0A,$0D,$1C,$DF,$0D,$0E,$1D
        .byte   $0E,$1B,$12,$18,$1B,$0A,$1D,$12
        .byte   $17,$10,$DF,$DF,$0D,$1E,$0E,$DF
        .byte   $1D,$18,$DF,$15,$0A,$0C,$14,$DF
        .byte   $18,$0F,$DF,$0F,$1E,$17,$0D,$1C
        .byte   $FF,$0F,$12,$1B,$0E,$DF,$0D,$0E
        .byte   $19,$0A,$1B,$1D,$16,$0E,$17,$1D
        .byte   $1C,$DF,$17,$0E,$0E,$0D,$DF,$0F
        .byte   $1E,$17,$0D,$12,$17,$10,$FF,$19
        .byte   $18,$15,$12,$0C,$0E,$DF,$0D,$0E
        .byte   $19,$0A,$1B,$1D,$16,$0E,$17,$1D
        .byte   $1C,$DF,$17,$0E,$0E,$0D,$DF,$0F
        .byte   $1E,$17,$0D,$12,$17,$10,$FF,$0A
        .byte   $DF,$19,$15,$0A,$17,$0E,$DF,$11
        .byte   $0A,$1C,$DF,$0C,$1B,$0A,$1C,$11
        .byte   $0E,$0D,$FF,$1C,$11,$12,$19,$20
        .byte   $1B,$0E,$0C,$14,$DF,$1B,$0E,$19
        .byte   $18,$1B,$1D,$0E,$0D,$FF,$0A,$DF
        .byte   $1D,$1B,$0A,$12,$17,$DF,$0C,$1B
        .byte   $0A,$1C,$11,$0E,$0D,$FF,$0A,$DF
        .byte   $11,$0E,$15,$12,$0C,$18,$19,$1D
        .byte   $0E,$1B,$DF,$0C,$1B,$0A,$1C,$11
        .byte   $0E,$0D,$FF,$1E,$17,$0E,$16,$19
        .byte   $15,$18,$22,$16,$0E,$17,$1D,$DF
        .byte   $1B,$0A,$1D,$0E,$DF,$12,$1C,$DF
        .byte   $11,$12,$10,$11,$FF,$22,$18,$1E
        .byte   $1B,$DF,$0C,$12,$1D,$22,$DF,$11
        .byte   $0A,$1C,$DF,$10,$18,$17,$0E,$DF
        .byte   $0B,$1B,$18,$14,$0E,$FF,$0E,$21
        .byte   $19,$15,$18,$1C,$12,$18,$17,$DF
        .byte   $0D,$0E,$1D,$0E,$0C,$1D,$0E,$0D
        .byte   $FF,$0B,$1B,$18,$20,$17,$18,$1E
        .byte   $1D,$1C,$DF,$DF,$0B,$1E,$12,$15
        .byte   $0D,$DF,$0A,$17,$18,$1D,$11,$0E
        .byte   $1B,$DF,$19,$18,$20,$0E,$1B,$DF
        .byte   $19,$15,$0A,$17,$1D,$FF,$11,$0E
        .byte   $0A,$1F,$22,$DF,$1D,$1B,$0A,$0F
        .byte   $0F,$12,$0C,$DF,$1B,$0E,$19,$18
        .byte   $1B,$1D,$0E,$0D,$FF,$1B,$0E,$19
        .byte   $18,$1B,$1D,$0E,$0D,$FF,$00,$04
        .byte   $08,$00,$00,$14,$C0,$00,$00,$44
        .byte   $0D,$00,$00,$AC,$97,$20,$08,$77
        .byte   $7A,$00,$00,$E3,$6C,$04,$00,$4D
        .byte   $5E,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$7F,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$DF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$21,$CC,$00,$00,$20
        .byte   $B4,$00,$20,$2F,$09,$04,$00,$81
        .byte   $20,$4B,$80,$2A,$76,$98,$50,$27
        .byte   $E0,$15,$B5,$26,$B1,$BA,$EC,$D2
        .byte   $49
