; PRG bank $09 (8 KiB). Menus and city screens; calls banks $06 and $07.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export RunMenuScreen, MenuStartFlags, CallMenuState, MenuStateTable
.export MapSelectInit, MapSelectFrame, MapSelectReadDpad, MapSelectDigitWrap
.export PlaceMapSelectCursor, MapSelectCursorY, MapSelectAccept
.export MapSelectStepDigit, MapSelectNewPreview, TimesHundredLo, TimesTen
.export MapSelectDigitMask, MapSelectNext, QueueStringPair, ShowMapNumber
.export CopyMapSelectSprites, RollMapNumberDigits, RollDigitOamOffset
.export RollDigitMask, PutDigitSprite, PutNextDigitSprite, MapScreenInit
.export MapScreenFrame, BeginMapRedraw, BeginMapRedrawNoHighlight
.export MarkBusyIfPadHeld, StoreViewFromFrame, SwitchToBudgetScreen
.export MapScreenWhileDrawing, MapIconUnderCursor, NextMapDrawRow
.export StartMapRowQueue, GetMapCell, MapCellHandlers, MapCellFromTiles
.export MapCellPower, MapCellFromMap19, Map19LevelTile, Map19LevelAttr
.export Map19Layer3Tile, Map19Layer3Attr, MapCellFromMap38, MapCellFromMap10
.export CountPoweredInBlock, AddLowNibbleBits, CountPoweredOddCol
.export AddHighNibbleBits, SumNibbles2x2, AddBothNibbles
.export PickCellTileFromKinds, QuadrantCountsToIndex, QuadrantIndexWeights
.export ReadKindPairTable, TakeLargestKindCount, CountBlockTileKinds
.export ReadBuildingCornerTile, DrawMapCells, RunLayerOptionWindow
.export CloseLayerOptionWindow, DpadOptionStep, OpenLayerOptionWindow
.export ClearMapAreaUnlessKept, ClearMapArea, UpdateDateIfTicked
.export DrawMenuDate, DrawMenuDateDone, DrawMenuPopulation
.export DrawMapFrameSprites, ClearSprites8To19, MoveMapFrame, StepMapFrame
.export DrawCityName, QuadrantCountStep, QuadrantOffset, TileKindLimits
.export TileKindCodes, GraphScreenSetup, GraphScreenFrame, SetupBudgetScreen
.export BudgetScreenFrame, FlushQueuesNow, DrawEvaluationScreen, ExitOnB
.export StatsScreenInit, StatsScreenFrame, DrawStatLine, DrawStatLowByte
.export DrawStatWord, DrawPowerPlantCount, DrawStatWithTenths
.export DrawStatPercentOfStat6, DrawStatPercent, ReadStatWord, StatPtrs
.export SetupEventLogScreen, DrawNextLogYear, ExitOnBCopy, SetupLoanScreen
.export LoanScreenFrame, ChangeBudgetItem, DrawBudgetItem, BudgetFits
.export TrimBudget, SumBudgetAmounts, BudgetExtra, RecomputeBudgetPercents
.export DrawBudgetTotals, WaitQueuesDrained, WaitQueuesDrainedCheckFirst
.export PostLayerRequest, ComputeBudgetAmounts, ComputeBudgetPercent
.export JumpTableBigEndian, AddAToTmp0, StatIsWord, StatField
.export Map10LevelTile, Map10LevelAttr, MapRowTimes38, LayerMapPtr
.export BuildingCornerOffset, CityMapBandPtr, MapRowPpuAddr, Map19RowOffset
.export Map10RowOffset, LayerWindowId, LayerIconPos, LayerOptionSlot
.export LayerWindowPos, MenuMonthNames, NibbleBitCount, MapIconFlags
.export MapFrameMin, MapFrameMax, MapChunkLength, MapChunkEnd
.export BudgetAmountField, BudgetPercentField, DigitSpriteX
.export MapSelectSprites, DrawTextItem, DrawNumberField, MakeFieldAttrs
.export BlankLeadingZeros, BudgetAmountToDecimal, ToDecimal5, ToDecimal6
.export ToDecimal8, ToDecimal7, ToDecimalN, DecimalPlaceHi, DecimalPlaceMid
.export DecimalPlaceLo, MultiplyByX, DrawBudgetSign, DivideRounded, Divide24
.export Divide24Continue, TextSlotPpuAddr, TextSlotLength, TextSlotStride
.export TextSlotText, TextSlotAttr, FieldBlankTile, FieldDigitBase
.export FieldPpuAddr, FieldDigitCount, FieldDigitAttr, FieldBlankAttr
.export EvalValueSize, EvalValuePtrs, BudgetRequestPtrs

; Labels other banks may use (they are auto-imported there).

.segment "BANK09"

; Far-call entry: InitMenuScreen doubles screen $0117 into a state, the setup routines draw it, then runs its state handler once a frame until the handler sets bit 6 of $0116; $0116 = $10 runs the setup again
RunMenuScreen:
        jsr     PostLayerRequest
        jsr     RenderingOff
        dec     bankswitch_lock
        jsr     HideAllSprites
        farcall InitMenuScreen, $F6, $F9
        jsr     WaitForNmi
        farcall LoadMenuBgPalette, $F6, $F9
        jsr     WaitForNmi
        farcall DrawMenuScreen, $F6, $F9
        jsr     SetupBudgetScreen
        jsr     DrawEvaluationScreen
        jsr     SetupEventLogScreen
        jsr     SetupLoanScreen
        lda     menu_screen
        lsr     a
        tay
        lda     MenuStartFlags,y
        sta     menu_flags
        jsr     ResetScroll
        jsr     WaitForNmi
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$01
        sta     menu_screen_on
        jsr     FadeIn
@frame_loop:
        jsr     WaitForNmi
        farcall HideFirstFourSprites, $F7, $F9
        jsr     HideUnusedSprites
        farcall MoveCursorInMenu, $F6, $F9
        farcall DrawMenuCursor, $F6, $F9
        jsr     CallMenuState
        bit     menu_flags
        bvc     @check_restart
        lda     #$01
        sta     sfx_request
        farcall LeaveMenuScreen, $F6, $F9
        rts

@check_restart:
        lda     menu_flags
        cmp     #$10
        bne     @no_restart
        jmp     RunMenuScreen

@no_restart:
        jmp     @frame_loop

; Starting $0116 for each pair of states ($0117 / 2)
MenuStartFlags:
        .byte   $00,$00,$20,$08,$08,$08,$08,$A8
; Jumps to the MenuStateTable handler for $0117
CallMenuState:
        lda     menu_screen
        jsr     JumpTableBigEndian
; 16 big-endian handler addresses, indexed by $0117 (screen number times 2, plus a step)
MenuStateTable:
        .byte   $A5,$10,$A5,$40,$AE,$B6,$AE,$D2
        .byte   $B0,$38,$B0,$38,$B1,$16,$B1,$16
        .byte   $B1,$20,$B1,$3C,$B2,$B5,$B2,$B5
        .byte   $B2,$BF,$B2,$D1,$A0,$BA,$A0,$DC
; State 14: clears the map-select variables ($0140, $0141, $0113, $012E ...), moves to state 15 and starts the preview of map $012B
MapSelectInit:
        lda     #$00
        sta     map_draw_col
        sta     map_draw_row
        sta     map_select_item
        sta     map_select_digit
        sta     menu_item
        sta     layer_options
        sta     menu_cursor_shown
        inc     menu_screen
        lda     #$10
        sta     menu_cursor_timer
        jmp     MapSelectNewPreview

; State 15: map-number screen. D-pad moves the cursor, A acts on the item, B leaves with $0142 = 2; redraws the preview while bit 7 of $0116 is set
MapSelectFrame:
        lda     #$80
        sta     main_thread_busy
        jsr     PlaceMapSelectCursor
        bit     menu_flags
        bpl     @not_drawing
        jsr     ShowMapNumber
@draw_map_loop:
        jsr     WaitForNmi
        jsr     DrawMapCells
        bit     menu_flags
        bmi     @draw_map_loop
        lda     #$20
        sta     menu_flags
        rts

@not_drawing:
        bit     pad1_pressed
        bvc     @not_b
        lda     #$40
        sta     menu_flags
        lda     #$02
        sta     menu_state
        rts

@not_b: bmi     @act_on_item
        bit     pad1_repeat
        bmi     @act_on_item
        jsr     MapSelectReadDpad
        bcs     @show_number
        lda     map_preview_pending
        beq     @show_number
        dec     map_preview_delay
        bne     @show_number
        jmp     MapSelectNewPreview

@act_on_item:
        lda     map_select_item
        bne     @not_next_item
        jmp     MapSelectNext

@not_next_item:
        cmp     #$01
        bne     @digit_arrow
        lda     #$00
        sta     menu_state
        jmp     MapSelectAccept

@digit_arrow:
        jmp     MapSelectStepDigit

@show_number:
        jmp     ShowMapNumber

; Up/Down step $0140 through 0-3; on the arrow rows (2, 3) Left/Right step $0141 through 0-2. Carry set if a direction was pressed
MapSelectReadDpad:
        lda     pad1_pressed
        and     #$0F
        beq     @no_move
        ldx     #$40
        stx     sfx2_request
        and     #$03
        bne     @left_right
        lda     pad1_repeat
        cmp     #$08
        bne     @inc_item
        dec     map_select_item
        dec     map_select_item
@inc_item:
        inc     map_select_item
        lda     map_select_item
        and     #$03
        sta     map_select_item
        bpl     @moved
@left_right:
        lda     map_select_item
        cmp     #$02
        bcc     @no_move
        lda     pad1_repeat
        lsr     a
        bcc     @inc_digit
        dec     map_select_digit
        dec     map_select_digit
@inc_digit:
        inc     map_select_digit
        ldy     map_select_digit
        bpl     @wrap_digit
        ldy     #$02
@wrap_digit:
        lda     MapSelectDigitWrap,y
        sta     map_select_digit
@moved: sec
        rts

@no_move:
        clc
        rts

; Wraps $0141 after a step: 0-2 stay, 3 becomes 0 (the code turns -1 into 2)
MapSelectDigitWrap:
        .byte   $00,$01,$02,$00
; Sets the blinking cursor position ($06CE, $06CC) for item $0140 / digit $0141 and far-calls bank $00 $A60B
PlaceMapSelectCursor:
        lda     map_select_item
        cmp     #$02
        bcc     @read_pos
        beq     @add_digit
        clc
        adc     #$02
@add_digit:
        clc
        adc     map_select_digit
@read_pos:
        asl     a
        tay
        lda     MapSelectCursorY,y
        sta     shared_tmp_b
        lda     MapSelectCursorY+1,y
        sta     shared_tmp_a
        farcall DrawBlinkingCursor, $00, $F1
        rts

; Interleaved pairs (read as +0 and +1). 8 (Y, X) pairs: NEXT, accept, three up arrows, three down arrows
MapSelectCursorY:
        .byte   $48,$E0,$68,$E0,$D2,$E2,$D2,$DA
        .byte   $D2,$D2,$DA,$E2,$DA,$DA,$DA,$D2
; Item 1: unless a preview is pending ($015B), shows the text at $A3D8/$A3EE, waits 8 frames and leaves ($0116 = $40)
MapSelectAccept:
        lda     #$40
        sta     sfx2_request
        lda     map_preview_pending
        bne     @done
        lda     #$D8
        sta     tmp0
        lda     #$A3
        sta     tmp0+1
        lda     #$EE
        sta     tmp2
        lda     #$A3
        sta     tmp2+1
        lda     #$00
        jsr     QueueStringPair
        jsr     ShowMapNumber
        ldx     #$08
@wait:  jsr     WaitForNmi
        dex
        bne     @wait
        lda     #$40
        sta     menu_flags
@done:  rts

; Items 2/3: steps digit $0141 of $012B up (item 2) or down (item 3), wrapping 0-9, rolls its sprite, sets the arrow tiles (SetDigitArrowTile) and schedules a new preview ($015B, $015C)
MapSelectStepDigit:
        lda     #$04
        sta     sfx_request
        ldx     #$00
        lda     map_select_item
        cmp     #$02
        beq     @set_direction
        ldx     #$80
@set_direction:
        stx     digit_roll_flags
        ldy     map_select_digit
        lda     MapSelectDigitMask,y
        ora     digit_roll_flags
        sta     digit_roll_flags
        lda     #$80
        sta     map_preview_delay
        sta     map_preview_pending
        farcall SetDigitArrowTile, $F7, $F9
        lda     map_number
        sta     tmp0
        lda     map_number+1
        sta     tmp0+1
        jsr     ToDecimal5
        ldy     map_select_digit
        bit     digit_roll_flags
        bpl     @step_up
        lda     tmp0,y
        bne     @dec_digit
        lda     #$0A
@dec_digit:
        sec
        sbc     #$01
        bpl     @store_digit
@step_up:
        lda     tmp0,y
        cmp     #$09
        bne     @inc_digit
        lda     #$FF
@inc_digit:
        clc
        adc     #$01
@store_digit:
        sta     tmp0,y
        lda     tmp2
        asl     a
        tay
        lda     TimesHundredLo,y
        clc
        adc     tmp0
        sta     tmp0
        lda     TimesHundredLo+1,y
        adc     #$00
        sta     tmp2+1
        ldy     tmp0+1
        lda     TimesTen,y
        clc
        adc     tmp0
        sta     tmp0
        sta     map_number
        lda     tmp2+1
        adc     #$00
        sta     tmp0+1
        sta     map_number+1
        jsr     ToDecimal5
        jsr     CopyMapSelectSprites
        lda     #$F2
        bit     digit_roll_flags
        bpl     @roll
        lda     #$F7
@roll:  jsr     RollMapNumberDigits
        lda     #$F1
        bit     digit_roll_flags
        bpl     @restore_arrow
        lda     #$F6
@restore_arrow:
        farcall SetDigitArrowTile, $F7, $F9
        rts

; Redraws the number, clears the map area, far-calls DrawFixedSprites (bank $07) and GenerateMap (bank $03), then sets $0116 = $80 so MapSelectFrame draws the new map
MapSelectNewPreview:
        jsr     ShowMapNumber
        jsr     ClearMapArea
        farcall DrawFixedSprites, $F7, $F9
        jsr     WaitForNmi
        jsr     WramWriteEnable
        farcall GenerateMap, $00, $F3
        lda     #$80
        sta     menu_flags
        lda     #$00
        sta     map_preview_pending
        jmp     ShowMapNumber

; Interleaved pairs (read as +0 and +1). Words 0, 100 ... 900, used to rebuild the map number from its digits
TimesHundredLo:
        .byte   $00,$00,$64,$00,$C8,$00,$2C,$01
        .byte   $90,$01,$F4,$01,$58,$02,$BC,$02
        .byte   $20,$03,$84,$03
; 0, 10 ... 90
TimesTen:
        .byte   $00,$0A,$14,$1E,$28,$32,$3C,$46
        .byte   $50,$5A
; $015E bit for digit 0, 1, 2
MapSelectDigitMask:
        .byte   $01,$02,$04
; Item 0: adds 1 to $012B (999 wraps to 0), rolls the digits that change and starts a new preview; swaps the button text ($A392, then $A3B5 'NEXT MAP')
MapSelectNext:
        lda     #$40
        sta     sfx2_request
        lda     map_preview_pending
        bne     @preview_pending
        lda     #$92
        sta     tmp0
        lda     #$A3
        sta     tmp0+1
        lda     #$A7
        sta     tmp2
        lda     #$A3
        sta     tmp2+1
        lda     #$00
        jsr     QueueStringPair
        jsr     WaitForNmi
        lda     map_number
        clc
        adc     #$01
        sta     tmp0
        lda     map_number+1
        adc     #$00
        sta     tmp0+1
        cmp     #$03
        bcc     @store_number
        bne     @wrap_to_zero
        lda     tmp0
        cmp     #$E8
        bcc     @store_number
@wrap_to_zero:
        lda     #$00
        sta     tmp0+1
        sta     tmp0
@store_number:
        lda     tmp0
        sta     map_number
        lda     tmp0+1
        sta     map_number+1
        jsr     ToDecimal5
        lda     #$01
        ldx     tmp0
        bne     @set_roll_mask
        lda     #$03
        ldx     tmp0+1
        bne     @set_roll_mask
        lda     #$07
@set_roll_mask:
        sta     digit_roll_flags
        jsr     CopyMapSelectSprites
        jsr     RollMapNumberDigits
        jsr     MapSelectNewPreview
        lda     #$B5
        sta     tmp0
        lda     #$A3
        sta     tmp0+1
        lda     #$CA
        sta     tmp2
        lda     #$A3
        sta     tmp2+1
        lda     #$00
        jmp     QueueStringPair

@preview_pending:
        jmp     ShowMapNumber

; Copies bytes from (tmp0) to ppu_queue and from (tmp2) to ram_queue, each up to the terminator byte in A
QueueStringPair:
        sta     queue_string_end
        ldx     ppu_queue_write
        ldy     #$00
@ppu_loop:
        lda     (tmp0),y
        cmp     queue_string_end
        beq     @ppu_done
        sta     ppu_queue,x
        inx
        iny
        bne     @ppu_loop
@ppu_done:
        stx     ppu_queue_write
        ldx     ram_queue_write
        ldy     #$00
@ram_loop:
        lda     (tmp2),y
        cmp     queue_string_end
        beq     @ram_done
        sta     ram_queue,x
        inx
        iny
        bne     @ram_loop
@ram_done:
        stx     ram_queue_write
        rts

        .byte   $F9,$24,$04,$AF,$AF,$AF,$AF,$19
        .byte   $25,$04,$ED,$DE,$EE,$FD,$39,$25
        .byte   $03,$FE,$AD,$B9,$00,$19,$5D,$04
        .byte   $0A,$0A,$0A,$0A,$39,$5D,$03,$0A
        .byte   $0A,$0A,$00,$F9,$24,$04,$A9,$A9
        .byte   $A9,$A9,$19,$25,$04,$4E,$45,$58
        .byte   $54,$39,$25,$03,$4D,$41,$50,$00
        .byte   $19,$5D,$04,$8B,$8B,$8B,$8B,$39
        .byte   $5D,$03,$8B,$8B,$8B,$00,$79,$25
        .byte   $04,$AF,$AF,$AF,$AF,$99,$25,$04
        .byte   $AB,$AC,$AD,$AE,$B9,$25,$04,$9E
        .byte   $AD,$9F,$DE,$00,$99,$5D,$04,$0A
        .byte   $0A,$0A,$0A,$B9,$5D,$04,$0A,$0A
        .byte   $0A,$0A,$00,$01,$00,$0A,$00,$64
        .byte   $00,$64,$00
; Loads the map-select sprites and draws $012B as three digit sprites at Y $BE
ShowMapNumber:
        jsr     CopyMapSelectSprites
        lda     map_number
        sta     tmp0
        lda     map_number+1
        sta     tmp0+1
        jsr     ToDecimal5
        ldx     #$50
        ldy     #$02
@digit_loop:
        lda     #$BE
        jsr     PutDigitSprite
        dey
        bpl     @digit_loop
        rts

; Copies MapSelectSprites (reversed) to oam_buffer+$10 and sets oam_used
CopyMapSelectSprites:
        ldx     #$10
        ldy     #$3B
@copy_loop:
        lda     MapSelectSprites,y
        sta     oam_buffer,x
        inx
        dey
        bpl     @copy_loop
        stx     oam_used
        rts

; Animates the digits flagged in $015E rolling up or down (bit 7 picks which) until they settle
RollMapNumberDigits:
        lda     #$BE
        sta     digit_roll_y
        ldy     #$02
        ldx     #$50
@digit_loop:
        lda     digit_roll_flags
        and     RollDigitMask,y
        bne     @rolling_digit
        lda     digit_roll_y
        jsr     PutDigitSprite
        lda     digit_roll_y
        bne     @put_sprite
@rolling_digit:
        lda     tmp0,y
        pha
        jsr     PutNextDigitSprite
        pla
        sta     tmp0,y
        bit     digit_roll_flags
        bpl     @start_above
        lda     digit_roll_y
        sec
        sbc     #$0C
        bne     @put_sprite
@start_above:
        lda     digit_roll_y
        clc
        adc     #$0C
@put_sprite:
        jsr     PutDigitSprite
        dey
        bpl     @digit_loop
        stx     oam_used
        bit     digit_roll_flags
        bpl     @frame_up
@frame_down:
        jsr     WaitForNmi
        inc     digit_roll_y
        lda     digit_roll_y
        cmp     #$CB
        beq     @done
        bne     @move_sprites
@frame_up:
        jsr     WaitForNmi
        dec     digit_roll_y
        lda     digit_roll_y
        cmp     #$B1
        beq     @done
@move_sprites:
        lda     digit_roll_flags
        ldy     #$02
        ldx     #$10
@move_loop:
        lsr     a
        bcc     @next_digit
        bit     digit_roll_flags
        bmi     @move_down
        dec     oam_buffer+80,x
        dec     oam_buffer+84,x
        bne     @next_digit
@move_down:
        inc     oam_buffer+80,x
        inc     oam_buffer+84,x
@next_digit:
        pha
        lda     RollDigitOamOffset,y
        tax
        pla
        dey
        bpl     @move_loop
        bit     digit_roll_flags
        bpl     @frame_up
        bmi     @frame_down
@done:  ldx     #$68
        sta     oam_used
        rts

; oam_buffer offset of each digit's sprite pair while rolling
RollDigitOamOffset:
        .byte   $00,$00,$08
; $015E bit for digit 0, 1, 2
RollDigitMask:
        .byte   $01,$02,$04
; Writes a sprite at oam_buffer+X: Y = A, tile = $E0 + digit tmp0+Y, X from DigitSpriteX; advances X by 4
PutDigitSprite:
        sta     oam_buffer,x
        inx
        lda     tmp0,y
        clc
        adc     #$E0
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     DigitSpriteX,y
        sta     oam_buffer,x
        inx
        rts

; Steps digit tmp0+Y by one (direction from $015E bit 7, wrapping 0-9) and draws it at Y $015D; the caller restores the digit
PutNextDigitSprite:
        bit     digit_roll_flags
        bpl     @dec
        lda     tmp0,y
        cmp     #$09
        bne     @inc
        lda     #$FF
@inc:   clc
        adc     #$01
        bpl     @draw
@dec:   lda     tmp0,y
        sec
        sbc     #$01
        bpl     @draw
        lda     #$09
@draw:  sta     tmp0,y
        lda     digit_roll_y
        jmp     PutDigitSprite

; State 0: sets the frame ($0138, $0139) from the view ($52, $51), draws city name, date and population, moves to state 1 and starts drawing the map
MapScreenInit:
        lda     view_y
        asl     a
        clc
        adc     #$3C
        sta     map_frame_y
        lda     view_x
        asl     a
        clc
        adc     #$45
        sta     map_frame_x
        jsr     DrawCityName
        jsr     DrawMenuDate
        jsr     DrawMenuPopulation
        lda     #$00
        sta     map_layer_pending
        inc     menu_screen
        lda     #$80
        sta     menu_flags
        lda     #$0B
        sta     menu_item_prev
        jmp     BeginMapRedraw

; State 1: map screen. Updates date and population, handles the layer icons (A), moving the frame (B held + D-pad), and switches to screen 2 (budget) when $0639 is set
MapScreenFrame:
        jsr     UpdateDateIfTicked
        jsr     DrawMenuPopulation
        jsr     DrawMapFrameSprites
        jsr     ClearSprites8To19
        bit     menu_flags
        bpl     @not_drawing
        jmp     MapScreenWhileDrawing

@not_drawing:
        bit     map_layer_pending
        bpl     @no_pending
        bvc     @switch_layer
        lda     #$40
        sta     menu_flags
        jmp     StoreViewFromFrame

@switch_layer:
        lda     map_layer_pending
        and     #$0F
        tax
        lda     MapIconFlags,x
        sta     menu_flags
        lda     #$00
        sta     map_layer_pending
        lda     menu_item
        sta     menu_item_prev
        stx     menu_item
        jmp     BeginMapRedrawNoHighlight

@no_pending:
        lda     budget_due
        beq     @budget_not_due
        jmp     SwitchToBudgetScreen

@budget_not_due:
        lda     layer_updated
        bne     @layer_data_changed
        bit     pad1_held
        bvc     @b_not_held
        jmp     MoveMapFrame

@b_not_held:
        lda     #$00
        sta     menu_flags
        sta     main_thread_busy
        bit     pad1_pressed
        bpl     MarkBusyIfPadHeld
        lda     #$20
        sta     sfx2_request
        lda     #$80
        sta     main_thread_busy
        jsr     MapIconUnderCursor
        bcc     StoreViewFromFrame
        lda     menu_item
        sta     menu_item_prev
        stx     menu_item
        jmp     BeginMapRedraw

@layer_data_changed:
        lda     #$A0
        sta     menu_flags
; Shared tail: far-calls HighlightMenuItem (bank $06), posts the layer request, runs the option window if $0116 is 0, then clears the map area and draws the first cells
BeginMapRedraw:
        farcall HighlightMenuItem, $F6, $F9
; BeginMapRedraw without the HighlightMenuItem far call: posts the layer request, runs the option window, clears and redraws the map
BeginMapRedrawNoHighlight:
        jsr     PostLayerRequest
        jsr     RunLayerOptionWindow
        lda     menu_flags
        beq     MarkBusyIfPadHeld
        jsr     ClearMapAreaUnlessKept
        jsr     WaitForNmi
        farcall LoadMenuBgPalette, $F6, $F9
        farcall QueueMapTitle, $F6, $F9
        jmp     DrawMapCells

; sets main_thread_busy = $80 if any controller 1 button is held
MarkBusyIfPadHeld:
        lda     pad1_held
        beq     @done
        lda     #$80
        sta     main_thread_busy
@done:  rts

; Sets the view from the frame: $52 = ($0138 - $3C) / 2, $51 = ($0139 - $45) / 2
StoreViewFromFrame:
        lda     map_frame_y
        sec
        sbc     #$3C
        lsr     a
        sta     view_y
        lda     map_frame_x
        sec
        sbc     #$45
        lsr     a
        sta     view_x
        rts

; $013B = $80, $0117 = 2 (budget screen), $0116 = $10 so RunMenuScreen sets up again; fades out
SwitchToBudgetScreen:
        lda     #$80
        sta     budget_from_map
        lda     #$02
        sta     menu_screen
        lda     #$10
        sta     menu_flags
        jmp     FadeOut

; state 1 while the map is still being drawn: A on an icon stores the layer in $013C (bit 7 = pending) and highlights it, then keeps drawing cells
MapScreenWhileDrawing:
        bit     pad1_pressed
        bpl     @draw_cells
        lda     map_layer_pending
        bne     @draw_cells
        lda     #$20
        sta     sfx2_request
        lda     menu_flags
        pha
        jsr     MapIconUnderCursor
        pla
        bcc     @draw_cells
        sta     menu_flags
        stx     tmp0
        bcs     @set_pending
        ldx     #$C0
@set_pending:
        txa
        ora     #$80
        sta     map_layer_pending
        lda     menu_item
        pha
        lda     menu_item_prev
        pha
        lda     menu_item
        sta     menu_item_prev
        lda     tmp0
        sta     menu_item
        farcall HighlightMenuItem, $F6, $F9
        pla
        sta     menu_item_prev
        pla
        sta     menu_item
@draw_cells:
        jmp     DrawMapCells

; Finds the icon under the cursor ($BA, $BB) and sets $0116 from MapIconFlags; carry set with X = layer, carry clear for no icon or a leave icon
MapIconUnderCursor:
        ldy     cursor_y
        cpy     #$40
        bcc     @no_icon
        cpy     #$C0
        bcs     @no_icon
        ldx     cursor_x
        cpx     #$30
        bcs     @no_icon
        cpx     #$10
        bcc     @no_icon
        tya
        sec
        sbc     #$40
        cpx     #$20
        ldx     #$FF
        bcs     @row_loop
        cmp     #$20
        bcs     @no_icon
        ldx     #$07
        sec
@row_loop:
        inx
        sbc     #$10
        bcs     @row_loop
        cpx     #$03
        bcc     @lookup_flags
        inx
        cpx     #$09
        bcc     @lookup_flags
        inx
@lookup_flags:
        lda     MapIconFlags,x
        sta     menu_flags
        cmp     #$40
        beq     @no_icon
        sec
        rts

@no_icon:
        clc
        rts

; Moves map drawing to the next of the 19 rows; after the last row clears $0116, $010D and $010E
NextMapDrawRow:
        inc     map_draw_row
        lda     map_draw_row
        cmp     #$13
        bne     @done
        lda     #$00
        sta     menu_flags
        sta     map_draw_row
        sta     map_draw_col
        ldx     menu_screen
        cpx     #$0A
        bcs     @skip_busy_clear
        sta     main_thread_busy
@skip_busy_clear:
        lda     layer_wait_request
        and     #$FF
        sta     layer_wait_request
        lda     layer_updated
        bne     @done
        lda     map_layer_pending
        beq     @done
        lda     #$00
        sta     menu_flags
        lda     #$80
        sta     main_thread_busy
        bne     @done
        lda     #$00
        sta     layer_updated
        lda     #$80
        sta     menu_flags
        sta     main_thread_busy
@done:  rts

; Starts ppu_queue and ram_queue (ExRAM, PPU address + $3800) entries of A bytes at map cell ($010D, $010E); leaves the write indexes in tmp2 and tmp2+1
StartMapRowQueue:
        pha
        lda     map_draw_row
        asl     a
        tay
        lda     MapRowPpuAddr,y
        ldx     menu_screen
        cpx     #$0A
        bcc     @have_row_addr
        sbc     #$06
        clc
@have_row_addr:
        adc     map_draw_col
        sta     tmp2
        lda     MapRowPpuAddr+1,y
        sta     tmp2+1
        ldx     ppu_queue_write
        ldy     ram_queue_write
        lda     tmp2
        sta     ppu_queue,x
        sta     ram_queue,y
        inx
        iny
        lda     tmp2+1
        sta     ppu_queue,x
        clc
        adc     #$38
        sta     ram_queue,y
        inx
        iny
        pla
        sta     ppu_queue,x
        sta     ram_queue,y
        sta     tmp4
        inx
        iny
        stx     tmp2
        sty     tmp2+1
        rts

; Jumps through MapCellHandlers by layer $0113; each handler returns the tile in tmp4 and the ExRAM byte in tmp4+1 for cell row $010D, column $010E
GetMapCell:
        lda     menu_item
        jsr     JumpTableBigEndian
; 10 big-endian handlers, one per map layer (menu_item $0113): each returns a map cell's tile and ExRAM byte
MapCellHandlers:
        .byte   $A7,$51,$A7,$6D,$A7,$CD,$A7,$CD
        .byte   $A8,$5D,$A7,$CD,$A7,$CD,$A7,$CD
        .byte   $A8,$94,$A8,$94
; Layer 0, and the fallback for the others: classifies the 4x4 city_map tiles under the cell and picks a tile from the two commonest kinds
MapCellFromTiles:
        lda     map_draw_row
        asl     a
        tay
        lda     map_draw_col
        asl     a
        asl     a
        adc     CityMapBandPtr,y
        sta     tmp0
        lda     CityMapBandPtr+1,y
        adc     #$00
        sta     tmp0+1
        jsr     CountBlockTileKinds
        jmp     PickCellTileFromKinds

; Layer 1: as MapCellFromTiles, but for kinds $5C-$5E uses ExRAM $90 when every conducting tile of the block is set in power_bitmap, else $10
MapCellPower:
        jsr     MapCellFromTiles
        lda     tmp4
        cmp     #$5C
        bcc     @done
        cmp     #$5F
        bcs     @done
        ldx     top_kinds
        cpx     top_kinds+1
        bne     @mixed_kinds
        lda     #$58
        bne     @store_tile
@mixed_kinds:
        sec
        sbc     #$03
@store_tile:
        sta     tmp4
        lda     map_draw_row
        asl     a
        tay
        clc
        lda     #$90
        adc     MapRowTimes38,y
        sta     tmp0
        lda     #$76
        adc     MapRowTimes38+1,y
        sta     tmp0+1
        lda     map_draw_col
        lsr     a
        jsr     AddAToTmp0
        jsr     CountPoweredInBlock
        ldy     #$90
        lda     block_flagged_count
        cmp     tmp4+1
        beq     @store_attr
        ldy     #$10
@store_attr:
        sty     tmp4+1
@done:  rts

        .byte   $66,$67,$68,$70,$71,$72,$76,$77
        .byte   $78,$AC,$DC,$D9,$DA,$DB,$D9,$DA
        .byte   $DB,$D9,$DA,$DB,$D8,$D8
; Layers 2, 3, 5, 6, 7: reads the cell's value from a 19x19 nibble map (LayerMapPtr); half-value 0 (layer 3: 4) shows the plain cell, else Map19LevelTile/Attr (layer 3: Map19Layer3Tile/Attr)
MapCellFromMap19:
        ldy     #$00
        lda     menu_item
        asl     a
        tay
        ldx     map_draw_row
        clc
        lda     LayerMapPtr,y
        adc     Map19RowOffset,x
        sta     tmp0
        lda     LayerMapPtr+1,y
        adc     #$00
        sta     tmp0+1
        ldx     map_draw_col
        lda     map_draw_row
        and     #$01
        sta     tmp6
        beq     @add_col
        inx
@add_col:
        txa
        lsr     a
        jsr     AddAToTmp0
        ldy     #$00
        lda     map_draw_col
        and     #$01
        cmp     tmp6
        bne     @low_nibble
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jmp     @have_value

@low_nibble:
        lda     (tmp0),y
        and     #$0F
@have_value:
        sta     tmp6
        ldx     menu_item
        cpx     #$03
        bne     @not_layer3
        lsr     a
        cmp     #$04
        beq     @plain_cell
        tax
        lda     Map19Layer3Tile,x
        sta     tmp4
        lda     Map19Layer3Attr,x
        sta     tmp4+1
        rts

@not_layer3:
        lsr     a
        bne     @level_tile
@plain_cell:
        jmp     MapCellFromTiles

@level_tile:
        tax
        lda     Map19LevelTile,x
        sta     tmp4
        lda     Map19LevelAttr,x
        sta     tmp4+1
        rts

; Tile for each half-value of the 19x19 and 38x38 maps
Map19LevelTile:
        .byte   $5F,$28,$00,$50,$28,$50,$00,$50
; ExRAM byte for each half-value
Map19LevelAttr:
        .byte   $10,$10,$10,$D0,$D0,$50,$D0,$90
; Layer 3's tile for each half-value
Map19Layer3Tile:
        .byte   $50,$50,$28,$28,$00,$00,$50,$50
; Layer 3's ExRAM byte for each half-value
Map19Layer3Attr:
        .byte   $D0,$D0,$D0,$D0,$D0,$D0,$90,$90
; Layer 4: averages the 2x2 values of the 38x38 nibble map at $7962 under the cell; below 2 shows the plain cell, else Map19LevelTile/Attr
MapCellFromMap38:
        lda     map_draw_row
        asl     a
        tay
        clc
        lda     #$62
        adc     MapRowTimes38,y
        sta     tmp0
        lda     #$79
        adc     MapRowTimes38+1,y
        sta     tmp0+1
        lda     map_draw_col
        jsr     AddAToTmp0
        jsr     SumNibbles2x2
        lsr     tmp4+1
        lsr     tmp4+1
        lda     tmp4+1
        sta     tmp6
        lsr     a
        bne     @level_tile
        jmp     MapCellFromTiles

@level_tile:
        tay
        lda     Map19LevelTile,y
        sta     tmp4
        lda     Map19LevelAttr,y
        sta     tmp4+1
        rts

; Layers 8, 9: reads the cell's value from a 10x10 nibble map; 0 shows the plain cell, else Map10LevelTile/Attr
MapCellFromMap10:
        ldy     #$00
        lda     menu_item
        asl     a
        tay
        ldx     map_draw_row
        clc
        lda     LayerMapPtr,y
        adc     Map10RowOffset,x
        sta     tmp0
        lda     LayerMapPtr+1,y
        adc     #$00
        sta     tmp0+1
        lda     map_draw_col
        lsr     a
        lsr     a
        jsr     AddAToTmp0
        ldy     #$00
        lda     map_draw_col
        and     #$02
        bne     @low_nibble
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jmp     @have_value

@low_nibble:
        lda     (tmp0),y
        and     #$0F
@have_value:
        sta     tmp6
        tax
        bne     @level_tile
        jmp     MapCellFromTiles

@level_tile:
        lda     Map10LevelTile,x
        sta     tmp4
        lda     Map10LevelAttr,x
        sta     tmp4+1
        rts

; tmp4+1 = number of power_bitmap bits set for the 4x4 tiles under the cell (row pointer in tmp0)
CountPoweredInBlock:
        lda     #$00
        sta     tmp4+1
        lda     map_draw_col
        and     #$01
        bne     CountPoweredOddCol
        ldy     #$00
        jsr     AddHighNibbleBits
        ldy     #$09
        jsr     AddLowNibbleBits
        ldy     #$13
        jsr     AddHighNibbleBits
        ldy     #$1C
; tmp4+1 += number of set bits in the low nibble of (tmp0),Y
AddLowNibbleBits:
        lda     (tmp0),y
        and     #$0F
        tax
        lda     NibbleBitCount,x
        clc
        adc     tmp4+1
        sta     tmp4+1
        rts

; CountPoweredInBlock for an odd cell column: the same four rows, nibbles in the other order
CountPoweredOddCol:
        ldy     #$00
        jsr     AddLowNibbleBits
        ldy     #$0A
        jsr     AddHighNibbleBits
        ldy     #$13
        jsr     AddLowNibbleBits
        ldy     #$1D
; tmp4+1 += number of set bits in the high nibble of (tmp0),Y
AddHighNibbleBits:
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     NibbleBitCount,x
        clc
        adc     tmp4+1
        sta     tmp4+1
        rts

; tmp4+1 = sum of both nibbles of (tmp0),0 and (tmp0),$13
SumNibbles2x2:
        lda     #$00
        sta     tmp4+1
        ldy     #$00
        jsr     AddBothNibbles
        ldy     #$13
; tmp4+1 += both nibbles of (tmp0),Y
AddBothNibbles:
        lda     (tmp0),y
        and     #$0F
        clc
        adc     tmp4+1
        sta     tmp4+1
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     tmp4+1
        sta     tmp4+1
        rts

; rest of MapCellFromTiles: takes the two largest kind counts ($0127/$0128, kinds $0129/$012A), picks a table at $B5C3 or $B5E3, and returns tile/ExRAM in tmp4/tmp4+1
PickCellTileFromKinds:
        ldy     #$00
        jsr     TakeLargestKindCount
        iny
        jsr     TakeLargestKindCount
        lda     menu_tmp
        beq     @kind0_few
        cmp     #$02
        bcc     @kind0_few
        lda     #$00
        sta     top_kinds+1
        jmp     @swap_kinds

@kind0_few:
        lda     top_kind_counts+1
        cmp     #$02
        bcc     @single_kind
        lda     top_kind_counts
        cmp     top_kind_counts+1
        beq     @use_table_b5e3
        lsr     a
        sta     tmp0
        lda     top_kind_counts
        sec
        sbc     top_kind_counts+1
        cmp     tmp0
        bcc     @use_table_b5c3
        lsr     tmp0
        lda     top_kind_counts+1
        cmp     tmp0
        bcc     @swap_kinds
@use_table_b5e3:
        lda     #$E3
        sta     tmp0
        lda     #$B5
        bne     @read_table
@swap_kinds:
        lda     top_kinds
        ldx     top_kinds+1
        stx     top_kinds
        sta     top_kinds+1
        jmp     @use_table_b5c3

@single_kind:
        ldx     top_kinds
        stx     top_kinds+1
@use_table_b5c3:
        lda     #$C3
        sta     tmp0
        lda     #$B5
@read_table:
        jsr     ReadKindPairTable
        cmp     #$FF
        bne     @have_table_tile
        jsr     QuadrantCountsToIndex
        ldx     #$D0
        lda     tmp0
        ldy     menu_item
        beq     @store_cell
        ldx     #$50
        clc
        adc     #$60
@store_cell:
        sta     tmp4
        stx     tmp4+1
        rts

@have_table_tile:
        sta     tmp4
        lda     #$03
        sta     tmp0
        lda     #$B6
        sta     tmp0+1
        lda     (tmp0),y
        sta     tmp4+1
        rts

; Builds a base-3 number in tmp0 from the per-quadrant kind counts at $011F-$0126 (weights in QuadrantIndexWeights); sets $0118 = 2
QuadrantCountsToIndex:
        lda     #$02
        sta     menu_tmp
        lda     #$00
        sta     tmp0
        sta     tmp0+1
@quadrant_loop:
        ldx     tmp0+1
        cpx     #$08
        bcs     @done
        ldy     #$00
        lda     menu_counters+1,x
        and     #$0F
        cmp     menu_tmp
        bcs     @add_weight
        ldy     #$02
        lda     menu_counters+1,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     menu_tmp
        bcs     @add_weight
@check_first_low:
        ldy     #$01
        lda     menu_counters,x
        and     #$0F
        cmp     menu_tmp
        bcs     @add_weight
        dec     menu_tmp
        bne     @check_first_low
@use_first_high:
        lda     menu_counters,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        beq     @use_first_high
        sta     menu_counters,x
        lda     #$02
        sta     menu_tmp
        bne     @check_first_low
@add_weight:
        cpy     #$00
        beq     @next_quadrant
        dey
        tya
        clc
        adc     tmp0+1
        tay
        lda     QuadrantIndexWeights,y
        clc
        adc     tmp0
        sta     tmp0
@next_quadrant:
        inc     tmp0+1
        inc     tmp0+1
        bne     @quadrant_loop
@done:  rts

; 27, 54, 9, 18, 3, 6, 1, 2
QuadrantIndexWeights:
        .byte   $1B,$36,$09,$12,$03,$06,$01,$02
; A = table high byte, tmp0 = low byte: returns entry $0129 * 4 + $012A (+16 when $0113 is not 0)
ReadKindPairTable:
        sta     tmp0+1
        lda     top_kinds
        asl     a
        asl     a
        adc     top_kinds+1
        ldy     menu_item
        beq     @no_layer_offset
        adc     #$10
@no_layer_offset:
        tay
        lda     (tmp0),y
        rts

; Finds the largest of the counts $0118-$011B, stores it at $0127+Y and its index at $0129+Y, then zeroes that count
TakeLargestKindCount:
        lda     menu_flag
        sta     top_kind_counts,y
        ldx     #$03
        txa
        sta     top_kinds,y
        dex
@scan_loop:
        lda     top_kind_counts,y
        beq     @take_this
        cmp     menu_tmp,x
        bcs     @next_count
@take_this:
        lda     menu_tmp,x
        sta     top_kind_counts,y
        txa
        sta     top_kinds,y
@next_count:
        dex
        bpl     @scan_loop
        lda     #$00
        ldx     top_kinds,y
        sta     menu_tmp,x
        rts

; Sorts the 16 city_map tiles of the 4x4 block at tmp0 into kinds (TileKindLimits, TileKindCodes): counts in $0118-$011E, per quadrant in $011F-$0126, flagged kinds in $0131
CountBlockTileKinds:
        lda     #$00
        ldy     #$0E
@clear_loop:
        sta     menu_tmp,y
        dey
        bpl     @clear_loop
        sta     block_flagged_count
        tay
@tile_loop:
        lda     (tmp0),y
@classify:
        ldx     #$00
@limit_loop:
        cmp     TileKindLimits,x
        bcc     @found_kind
        inx
        cpx     #$12
        bcc     @limit_loop
@hang:  bcs     @hang
@found_kind:
        lda     TileKindCodes,x
        cmp     #$0E
        bne     @not_building
        jsr     ReadBuildingCornerTile
        jmp     @classify

@not_building:
        cmp     #$80
        bcc     @count_kind
        inc     block_flagged_count
        and     #$0F
@count_kind:
        tax
        lda     menu_tmp,x
        clc
        adc     #$01
        sta     menu_tmp,x
        txa
        and     #$03
        tax
        lda     QuadrantCountStep,x
        pha
        txa
        pha
        tya
        and     #$0F
        lsr     a
        tax
        lda     QuadrantOffset,x
        tax
        pla
        lsr     a
        beq     @add_quadrant
        inx
@add_quadrant:
        pla
        clc
        adc     menu_counters,x
        sta     menu_counters,x
        iny
        cpy     #$E8
        beq     @block_done
        lda     #$E4
        cpy     #$9C
        beq     @next_row
        lda     #$98
        cpy     #$50
        beq     @next_row
        lda     #$4C
        cpy     #$04
        bne     @tile_loop
@next_row:
        tay
        jmp     @tile_loop

@block_done:
        lda     menu_item
        bne     @sum_all
        ldx     layer_options
        beq     @sum_all
        dex
        beq     @option_1
        dex
        beq     @option_2
        clc
        lda     screen_item
        adc     menu_tmp
        adc     block_kind6_count
        adc     menu_tmp+1
        sta     menu_tmp+1
        lda     block_kind5_count
        bpl     @store_total
@option_2:
        clc
        lda     block_kind5_count
        adc     menu_tmp
        adc     screen_item
        adc     menu_tmp+1
        sta     menu_tmp+1
        lda     block_kind6_count
        bpl     @store_total
@option_1:
        clc
        lda     block_kind5_count
        adc     menu_tmp
        adc     block_kind6_count
        adc     menu_tmp+1
        sta     menu_tmp+1
        lda     screen_item
        bpl     @store_total
@sum_all:
        lda     menu_tmp
        clc
        adc     screen_item
        adc     block_kind5_count
        adc     block_kind6_count
@store_total:
        sta     menu_tmp
        rts

; Returns the tile at the corner of the building that tile (tmp0),Y is part of, stepping back by BuildingCornerOffset for its low nibble (address in tmp4)
ReadBuildingCornerTile:
        lda     (tmp0),y
        and     #$0F
        tax
        lda     tmp0
        sec
        sbc     BuildingCornerOffset,x
        sta     tmp4
        lda     tmp0+1
        sbc     #$00
        sta     tmp4+1
        lda     (tmp4),y
        rts

; Queues the next few cells of the current map row (up to MapChunkEnd); at the row's end moves on with NextMapDrawRow
DrawMapCells:
        jsr     WaitQueuesDrainedCheckFirst
        dec     bankswitch_lock
        lda     map_draw_col
        lsr     a
        lsr     a
        tay
        lda     MapChunkLength,y
        jsr     StartMapRowQueue
@cell_loop:
        jsr     GetMapCell
        ldx     tmp2
        lda     tmp4
        sta     ppu_queue,x
        inc     tmp2
        ldx     tmp2+1
        lda     tmp4+1
        sta     ram_queue,x
        inc     tmp2+1
        inc     map_draw_col
        ldy     map_draw_col
        tya
        cmp     MapChunkEnd,y
        bcc     @cell_loop
        cmp     #$13
        bne     @chunk_done
        lda     #$00
        sta     map_draw_col
        jsr     NextMapDrawRow
@chunk_done:
        ldx     tmp2
        stx     ppu_queue_write
        ldx     tmp2+1
        stx     ram_queue_write
        inc     bankswitch_lock
        rts

; If $0116 is 0: opens the option window for layer $0113 and loops until A (accept) or B (cancel); the D-pad changes the option in $012E+
RunLayerOptionWindow:
        lda     menu_flags
        beq     @open
        rts

@open:  jsr     OpenLayerOptionWindow
        jmp     @redraw_option

@wait_loop:
        jsr     WaitForNmi
        bit     pad1_pressed
        bmi     @accept
        bvs     @cancel
        lda     pad1_pressed
        and     #$0F
        beq     @wait_loop
        tax
        lda     #$01
        sta     sfx_request
        ldy     menu_item
        lda     LayerOptionSlot,y
        tay
        lda     layer_options,y
        clc
        adc     DpadOptionStep,x
        and     #$03
        sta     layer_options,y
@redraw_option:
        farcall SetOptionCursor, $F7, $F9
        farcall DrawMenuCursor, $F6, $F9
        jsr     HideUnusedSprites
        jmp     @wait_loop

@cancel:ldy     menu_item
        lda     LayerOptionSlot,y
        tay
        lda     layer_option_saved
        sta     layer_options,y
        jsr     CloseLayerOptionWindow
        ldy     menu_item_prev
        lda     menu_item
        sta     menu_item_prev
        sty     menu_item
        farcall HighlightMenuItem, $F6, $F9
        farcall LoadMenuBgPalette, $F6, $F9
        farcall QueueMapTitle, $F6, $F9
        rts

@accept:ldy     menu_item
        beq     @start_redraw
        lda     LayerOptionSlot,y
        tay
        lda     layer_options,y
        and     #$01
        clc
        adc     menu_item
        sta     menu_item
@start_redraw:
        lda     #$80
        sta     menu_flags
; Plays a sound, far-calls CloseWindow (bank $0C) to close the window and puts the cursor ($BA, $BB) back on the layer's icon
CloseLayerOptionWindow:
        lda     #$20
        sta     sfx_request
        farcall CloseWindow, $FC, $F9
        lda     menu_item
        and     #$FE
        tay
        lda     LayerIconPos,y
        sta     cursor_x
        lda     LayerIconPos+1,y
        sta     cursor_y
        lda     #$00
        sta     menu_request
        jmp     WaitForNmi

; Option change by D-pad bits: Right +1, Left -1, Down +2, Up -2
DpadOptionStep:
        .byte   $00,$01,$FF,$00,$02,$00,$00,$00
        .byte   $FE
; Saves the current option in $013A, sets the window ($8A, $93, $95) from LayerWindowId/LayerWindowPos and far-calls OpenWindow (bank $0C)
OpenLayerOptionWindow:
        lda     #$40
        sta     sfx_request
        sta     menu_request
        lda     #$10
        sta     oam_used
        jsr     HideUnusedSprites
        farcall LoadMenuBgPalette, $F6, $F9
        lda     menu_item
        pha
        lda     #$0D
        sta     menu_item
        farcall QueueMapTitle, $F6, $F9
        pla
        sta     menu_item
        ldy     menu_item
        lda     LayerOptionSlot,y
        tay
        lda     layer_options,y
        sta     layer_option_saved
        lda     #$00
        sta     window_slot
        ldy     menu_item
        lda     LayerWindowId,y
        sta     window_type
        ldx     LayerWindowId+1,y
        lda     LayerWindowPos,x
        sta     window_x
        lda     LayerWindowPos+1,x
        sta     window_y
        farcall OpenWindow, $FC, $F9
        rts

; If $0107 is set, clears it; otherwise ClearMapArea
ClearMapAreaUnlessKept:
        lda     layer_updated
        beq     ClearMapArea
        lda     #$00
        sta     layer_updated
        rts

; Fills the 19x19 map area with tile $DF (ExRAM $01), one row a frame; from state $0D on also far-calls DrawFixedSprites (bank $07) for rows 8 and later
ClearMapArea:
        lda     #$00
        sta     map_draw_row
@row_loop:
        ldx     ppu_queue_write
        lda     map_draw_row
        asl     a
        pha
        tay
        lda     MapRowPpuAddr,y
        ldy     menu_screen
        cpy     #$0A
        bcc     @have_addr
        sbc     #$06
@have_addr:
        sta     ppu_queue,x
        sta     tmp0
        pla
        tay
        inx
        lda     MapRowPpuAddr+1,y
        sta     ppu_queue,x
        sta     tmp0+1
        inx
        lda     #$13
        sta     ppu_queue,x
        inx
        tay
        lda     #$DF
@tile_loop:
        sta     ppu_queue,x
        inx
        dey
        bne     @tile_loop
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        clc
        adc     #$38
        sta     ram_queue,x
        inx
        lda     #$13
        sta     ram_queue,x
        inx
        tay
        lda     #$01
@attr_loop:
        sta     ram_queue,x
        inx
        dey
        bne     @attr_loop
        stx     ram_queue_write
        lda     menu_screen
        cmp     #$0D
        bcc     @wait_frame
        lda     map_draw_row
        cmp     #$08
        bcc     @wait_frame
        farcall DrawFixedSprites, $F7, $F9
@wait_frame:
        jsr     WaitForNmi
        inc     map_draw_row
        lda     map_draw_row
        cmp     #$13
        bcc     @row_loop
        lda     #$00
        sta     map_draw_row
        rts

; If sim_handshake is set, clears it and runs DrawMenuDate
UpdateDateIfTicked:
        lda     sim_handshake
        beq     DrawMenuDateDone
        lda     #$00
        sta     sim_handshake
; Draws sim_year (field $15) and the month name from MenuMonthNames at $247B
DrawMenuDate:
        lda     sim_year
        sta     tmp0
        lda     sim_year+1
        sta     tmp0+1
        jsr     ToDecimal5
        lda     #$15
        jsr     DrawNumberField
        ldx     ppu_queue_write
        lda     #$7B
        sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     #$03
        sta     ppu_queue,x
        inx
        lda     sim_month
        asl     a
        asl     a
        tay
@month_loop:
        lda     MenuMonthNames,y
        cmp     #$80
        beq     @month_done
        sta     ppu_queue,x
        inx
        iny
        bne     @month_loop
@month_done:
        stx     ppu_queue_write
; shared RTS: end of DrawMenuDate, and UpdateDateIfTicked's exit when sim_handshake is 0
DrawMenuDateDone:
        rts

; Draws population as 8 digits (field $16)
DrawMenuPopulation:
        lda     population
        sta     tmp0
        lda     population+1
        sta     tmp0+1
        lda     population+2
        sta     tmp2
        jsr     ToDecimal8
        lda     #$16
        jmp     DrawNumberField

; Sets oam_used = $10 and far-calls DrawCornerSprites (bank $07)
DrawMapFrameSprites:
        ldx     #$10
        stx     oam_used
        farcall DrawCornerSprites, $F7, $F9
        rts

; Zeroes oam_buffer+$20 to +$4F
ClearSprites8To19:
        ldx     #$2F
@clear_loop:
        lda     #$00
        sta     oam_buffer+32,x
        dex
        bpl     @clear_loop
        rts

; B held on the map screen: moves the frame with the D-pad (auto-repeat through $46), sets $0116 = $28 and far-calls DrawMarkerSprites (bank $07)
MoveMapFrame:
        lda     #$28
        sta     menu_flags
        sta     main_thread_busy
        lda     pad1_pressed
        and     #$0F
        beq     @check_held
        ldx     #$04
        stx     frame_move_delay
        bne     @step
@check_held:
        lda     pad1_held
        and     #$0F
        beq     @draw_markers
        ldx     frame_move_delay
        beq     @step
        dec     frame_move_delay
        bne     @draw_markers
@step:  jsr     StepMapFrame
@draw_markers:
        farcall DrawMarkerSprites, $F7, $F9
        rts

; A = D-pad bits: moves $0138 (Up/Down) or $0139 (Left/Right) by 2 within MapFrameMin/MapFrameMax
StepMapFrame:
        ldx     #$01
        lsr     a
        bcs     @increase
        lsr     a
        bcs     @decrease
        dex
        lsr     a
        bcc     @decrease
@increase:
        lda     map_frame_y,x
        cmp     MapFrameMax,x
        bcs     @done
        clc
        adc     #$02
        sta     map_frame_y,x
        rts

@decrease:
        lda     map_frame_y,x
        cmp     MapFrameMin,x
        beq     @done
        sec
        sbc     #$02
        sta     map_frame_y,x
@done:  rts

; Queues the $05B4 - 1 bytes from $05B5 at $2462 with ExRAM $59. The city name ('CISCO' in San Francisco) shown on the city and map screens
DrawCityName:
        ldy     name_strings
        dey
        beq     @done
        sty     tmp0
        sty     tmp0+1
        ldy     #$01
        ldx     ppu_queue_write
        lda     #$62
        sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     tmp0
        sta     ppu_queue,x
        inx
@copy_loop:
        lda     name_strings,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp0
        bne     @copy_loop
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     #$62
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     #$59
@attr_loop:
        sta     ram_queue,x
        inx
        dec     tmp0+1
        bne     @attr_loop
        stx     ram_queue_write
@done:  rts

; Added to a quadrant count byte for kind & 3: $10 (high nibble) or $01 (low nibble)
QuadrantCountStep:
        .byte   $10,$01,$10,$01
; Offset of a quadrant's count bytes in $011F-$0126, by (tile offset & $0F) / 2
QuadrantOffset:
        .byte   $00,$02,$04,$06,$04,$06,$00,$02
; Upper limits of city_map tile ranges; a tile gets the TileKindCodes entry of the first limit it is below
TileKindLimits:
        .byte   $20,$40,$50,$80,$90,$91,$A7,$B2
        .byte   $B4,$B5,$B6,$B9,$BD,$CE,$E0,$E2
        .byte   $E6,$FF
; Kind of each range: low nibble = count slot, bit 7 = also count in $0131, $0E = building piece (look up its corner)
TileKindCodes:
        .byte   $84,$86,$85,$80,$0E,$01,$00,$80
        .byte   $02,$01,$03,$00,$80,$03,$02,$00
        .byte   $03,$01
; Menu state 2 (graphs screen setup): maps PRG RAM bank 0 at $6000 while far-calling banks $06 and $07, then bank 4 again; moves to state 3
GraphScreenSetup:
        lda     #$00
        sta     MMC5_PRG_RAM_BANK
        inc     menu_screen
        farcall ClearGraphSeries, $F6, $F9
        farcall GraphScreenInit, $F7, $F9
        lda     #$04
        sta     MMC5_PRG_RAM_BANK
        rts

; State 3: far-calls GraphScreenStep (bank $07) with PRG RAM bank 0 at $6000, then maps bank 4 back
GraphScreenFrame:
        lda     #$00
        sta     MMC5_PRG_RAM_BANK
        farcall GraphScreenStep, $F7, $F9
        lda     #$04
        sta     MMC5_PRG_RAM_BANK
        rts

; For state 4 only: draws income, funds and the four requested amounts, the loan text if loan_flags bit 7, works out allocations from the percentages, draws each budget item and moves to state 5
SetupBudgetScreen:
        lda     menu_screen
        cmp     #$04
        beq     @setup
        rts

@setup: lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$80
        sta     budget_due
        sta     main_thread_busy
        lda     #$AC
        sta     cursor_x
        lda     #$34
        sta     cursor_y
        lda     #$00
        sta     budget_cursor
        sta     pad1_pressed
        sta     menu_substate
        lda     #$A0
        sta     menu_flags
        lda     budget_income
        sta     tmp0
        lda     budget_income+1
        sta     tmp0+1
        lda     budget_income+2
        sta     tmp2
        jsr     ToDecimal6
        lda     #$01
        jsr     DrawNumberField
        lda     funds
        sta     tmp0
        lda     funds+1
        sta     tmp0+1
        lda     funds+2
        sta     tmp2
        jsr     ToDecimal8
        lda     #$12
        jsr     DrawNumberField
        lda     fire_request
        sta     tmp0
        lda     fire_request+1
        sta     tmp0+1
        jsr     ToDecimal5
        lda     #$02
        jsr     DrawNumberField
        lda     police_request
        sta     tmp0
        lda     police_request+1
        sta     tmp0+1
        jsr     ToDecimal5
        lda     #$03
        jsr     DrawNumberField
        lda     road_request
        sta     tmp0
        lda     road_request+1
        sta     tmp0+1
        jsr     ToDecimal5
        lda     #$04
        jsr     DrawNumberField
        lda     budget_row4_request
        sta     tmp0
        lda     budget_row4_request+1
        sta     tmp0+1
        jsr     ToDecimal5
        lda     #$05
        jsr     DrawNumberField
        bit     loan_flags
        bpl     @no_loan
        lda     #$C3
        sta     tmp0
        lda     #$B7
        sta     tmp0+1
        lda     #$0C
        sta     tmp2
        lda     #$B8
        sta     tmp2+1
        lda     #$FF
        jsr     QueueStringPair
        jsr     FlushQueuesNow
        bit     loan_flags
        bvc     @repay_text
        lda     #$01
        sta     tmp0
        lda     #$B8
        sta     tmp0+1
        lda     #$4A
        sta     tmp2
        lda     #$B8
        sta     tmp2+1
        jmp     @queue_loan_line

@repay_text:
        lda     #$FC
        sta     tmp0
        lda     #$B7
        sta     tmp0+1
        lda     #$45
        sta     tmp2
        lda     #$B8
        sta     tmp2+1
@queue_loan_line:
        lda     #$FF
        jsr     QueueStringPair
@no_loan:
        ldy     #$00
        ldx     #$03
        clc
@add_loop:
        lda     budget_income,y
        adc     funds,y
        sta     budget_available,y
        iny
        dex
        bne     @add_loop
        jsr     ComputeBudgetAmounts
        jsr     SumBudgetAmounts
        jsr     BudgetFits
        bcs     @fits
        lda     #$08
        jsr     TrimBudget
        jsr     SumBudgetAmounts
        jsr     RecomputeBudgetPercents
@fits:  ldy     #$00
        sty     budget_cursor
@draw_items_loop:
        jsr     DrawBudgetItem
        ldy     budget_cursor
        iny
        iny
        sty     budget_cursor
        cpy     #$0A
        bcc     @draw_items_loop
        jsr     FlushQueuesNow
        lda     #$01
        sta     MMC5_EXRAM_MODE
        farcall DrawYear, $F7, $F9
        inc     menu_screen
        lda     #$00
        sta     budget_idle
        sta     budget_idle+1
        sta     budget_cursor
        farcall SetBudgetCursor, $F7, $F9
        farcall DrawIdleTimerSprites, $F7, $F9
        rts

; States 4 and 5: far-calls BudgetScreenStep (bank $07)
BudgetScreenFrame:
        farcall BudgetScreenStep, $F7, $F9
        rts

; Calls FlushPpuQueue and FlushRamQueue until both queues are empty
FlushQueuesNow:
        jsr     FlushPpuQueue
@ram_loop:
        jsr     FlushRamQueue
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     FlushQueuesNow
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     @ram_loop
        rts

; For state 6 only: draws city class, game level, the values in EvalValuePtrs and up to four problems with their percentages, then moves to state 7
DrawEvaluationScreen:
        lda     menu_screen
        cmp     #$06
        beq     @draw
        rts

@draw:  lda     #$02
        sta     MMC5_EXRAM_MODE
        farcall DrawYear, $F7, $F9
        lda     #$00
        sta     eval_item
        lda     #$80
        sta     menu_flags
        inc     menu_screen
        ldx     city_class
        lda     #$04
        jsr     DrawTextItem
        ldx     difficulty
        lda     #$05
        jsr     DrawTextItem
@value_loop:
        lda     #$00
        sta     tmp0+1
        sta     tmp2
        lda     eval_item
        asl     a
        tax
        lda     EvalValuePtrs,x
        sta     tmp4
        lda     EvalValuePtrs+1,x
        sta     tmp4+1
        ldy     eval_item
        ldx     EvalValueSize,y
        ldy     #$00
        cpx     #$01
        bne     @copy_bytes
        lda     (tmp4),y
        bmi     @problems
@copy_bytes:
        lda     (tmp4),y
        sta     tmp0,y
        iny
        dex
        bne     @copy_bytes
        dey
        lda     (tmp4),y
        bpl     @draw_value
        ldy     eval_item
        cpy     #$03
        beq     @negate
        cpy     #$06
        bne     @draw_value
@negate:ldx     EvalValueSize,y
        ldy     #$00
        sec
@negate_loop:
        lda     #$00
        sbc     tmp0,y
        sta     tmp0,y
        iny
        dex
        bne     @negate_loop
@draw_value:
        jsr     ToDecimal7
        lda     eval_item
        clc
        adc     #$17
        jsr     DrawNumberField
        inc     eval_item
        lda     eval_item
        cmp     #$0B
        bcc     @value_loop
@problems:
        lda     #$0B
        sta     eval_item
@problem_loop:
        lda     eval_item
        sec
        sbc     #$0B
        sta     tmp6+1
        tax
        lda     top_problems,x
        bmi     @done
        tax
        lda     tmp6+1
        jsr     DrawTextItem
        inc     eval_item
        lda     eval_item
        cmp     #$0F
        bcc     @problem_loop
@done:  jsr     FlushQueuesNow
        lda     #$01
        sta     MMC5_EXRAM_MODE
        rts

; States 6 and 7: sets $0116 = $40 (leave) when B is pressed
ExitOnB:
        bit     pad1_pressed
        bvc     @done
        lda     #$40
        sta     menu_flags
@done:  rts

; State 8: posts layer request $0B, increments $0106, clears $011C and moves to state 9
StatsScreenInit:
        lda     menu_item
        pha
        lda     #$0B
        sta     menu_item
        jsr     PostLayerRequest
        pla
        sta     menu_item
        inc     main_thread_busy
        lda     #$00
        sta     screen_item
        inc     menu_screen
        rts

; State 9: draws one statistic a frame ($011C = 0-$20) with DrawStatLine, then leaves on B
StatsScreenFrame:
        lda     screen_item
        cmp     #$21
        bcs     @all_drawn
        jsr     DrawStatLine
        lda     screen_item
        clc
        adc     #$01
        sta     screen_item
        cmp     #$21
        bcc     @done
@all_drawn:
        bit     pad1_pressed
        bvc     @done
        lda     #$40
        sta     menu_flags
        lda     #$00
        sta     main_thread_busy
@done:  rts

; A = item: draws one statistic (values through StatPtrs, $0686 + $0687, or $0698 words as /8 or as a percentage of 5776 tiles or of $0696)
DrawStatLine:
        cmp     #$0E
        bcc     @ptr_item
        beq     DrawPowerPlantCount
        cmp     #$0F
        beq     @nothing
        cmp     #$13
        bcc     DrawStatWithTenths
        cmp     #$1B
        bcc     @word_table_item
        jmp     DrawStatPercentOfStat6

@nothing:
        rts

@word_table_item:
        lda     screen_item
        sec
        sbc     #$13
        and     #$FE
        tax
        lda     park_count,x
        sta     tmp0
        lda     park_count+1,x
        sta     tmp0+1
        lda     screen_item
        lsr     a
        bcc     @divide_by_8
        lda     #$90
        ldy     #$16
        jmp     DrawStatPercent

@divide_by_8:
        lsr     tmp0+1
        ror     tmp0
        lsr     tmp0+1
        ror     tmp0
        lsr     tmp0+1
        ror     tmp0
        jmp     DrawStatWord

@ptr_item:
        lda     screen_item
        jsr     ReadStatWord
        ldx     screen_item
        lda     StatIsWord,x
        bne     DrawStatWord
; clears tmp0+1, then DrawStatWord: draws the low byte of tmp0 in statistic $011C's field
DrawStatLowByte:
        lda     #$00
        sta     tmp0+1
; ToDecimal5 of tmp0, drawn in StatField for statistic $011C
DrawStatWord:
        jsr     ToDecimal5
        ldx     screen_item
        lda     StatField,x
        jmp     DrawNumberField

; statistic $0E: coal_plant_count + nuclear_plant_count in field $36
DrawPowerPlantCount:
        lda     coal_plant_count
        clc
        adc     nuclear_plant_count
        sta     tmp0
        lda     #$00
        adc     #$00
        sta     tmp0+1
        jsr     ToDecimal5
        lda     #$36
        jmp     DrawNumberField

; statistics $10-$12: draws value / 10 in the item's field and the last digit in field + 3
DrawStatWithTenths:
        lda     screen_item
        jsr     ReadStatWord
        jsr     ToDecimal5
        lda     tmp0
        pha
        ldy     #$03
        ldx     #$00
@shift_digits:
        lda     tmp0+1,x
        sta     tmp0,x
        inx
        dey
        bne     @shift_digits
        ldx     screen_item
        lda     StatField,x
        jsr     DrawNumberField
        pla
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        sta     tmp2
        sta     tmp2+1
        ldx     screen_item
        lda     StatField,x
        clc
        adc     #$03
        jmp     DrawNumberField

; statistics $1B-$20: StatPtrs entry (item - $1B) as a percentage of the word at $0696 (StatPtrs entry 6)
DrawStatPercentOfStat6:
        lda     screen_item
        sec
        sbc     #$1B
        jsr     ReadStatWord
        lda     zone_total
        ldy     zone_total+1
        jmp     DrawStatPercent

; Draws round(tmp0 * 100 / divisor) in item $011C's field; divisor low byte in A, high in Y (0 gives 0)
DrawStatPercent:
        pha
        tya
        pha
        ldx     #$64
        jsr     MultiplyByX
        ldx     #$02
@save_product:
        lda     tmp0,x
        sta     tmp2+1,x
        dex
        bpl     @save_product
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        bne     @divide
        lda     tmp0
        bne     @divide
        ldx     #$00
        beq     @store_result
@divide:lda     #$00
        sta     tmp2
        jsr     DivideRounded
@store_result:
        stx     tmp0
        jmp     DrawStatLowByte

; A = item: tmp0 = the 16-bit value its StatPtrs entry points to
ReadStatWord:
        asl     a
        tax
        lda     StatPtrs,x
        sta     tmp0
        lda     StatPtrs+1,x
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0+1
        stx     tmp0
        rts

; Interleaved pairs (read as +0 and +1). Address of each statistic's value (19 words)
StatPtrs:
        .byte   $77,$06,$7B,$06,$79,$06,$90,$06
        .byte   $92,$06,$94,$06,$96,$06,$81,$06
        .byte   $7F,$06,$85,$06,$84,$06,$83,$06
        .byte   $89,$06,$88,$06,$8A,$06,$8A,$06
        .byte   $8A,$06,$8C,$06,$8E,$06
; Far-calls DrawValueList (bank $07), which draws the event log ($061A) when $0117 is $0A
SetupEventLogScreen:
        farcall DrawValueList, $F7, $F9
        rts

; Far-called by bank $07: draws the word at $061A+$0120 in field $011F and advances $0120 by 2. LogEvent stores sim_year after each event byte; this draws it
DrawNextLogYear:
        ldx     menu_counters+1
        lda     event_log,x
        inx
        sta     tmp0
        lda     event_log,x
        inx
        stx     menu_counters+1
        sta     tmp0+1
        jsr     ToDecimal5
        lda     menu_counters
        jmp     DrawNumberField

; States 10 and 11: same code as ExitOnB
ExitOnBCopy:
        bit     pad1_pressed
        bvc     @done
        lda     #$40
        sta     menu_flags
@done:  rts

; For state $0C only: far-calls LoanScreenInit (bank $07) and moves to state $0D
SetupLoanScreen:
        lda     menu_screen
        cmp     #$0C
        bne     @done
        farcall LoanScreenInit, $F7, $F9
        inc     menu_screen
@done:  rts

; State $0D: far-calls LoanScreenStep (bank $07)
LoanScreenFrame:
        farcall LoanScreenStep, $F7, $F9
        rts

; Far-called by bank $07 when A is pressed on budget entry $0584: far-calls AdjustBudgetValue (bank $06), re-totals, trims if over (TrimBudget), then DrawBudgetItem
ChangeBudgetItem:
        farcall AdjustBudgetValue, $F6, $F9
        jsr     SumBudgetAmounts
        jsr     BudgetFits
        bcs     DrawBudgetItem
        lda     budget_cursor
        jsr     TrimBudget
        jsr     SumBudgetAmounts
        jsr     ComputeBudgetPercent
; Draws the value of budget row $0584 / 2; for rows 1-4 also its percentage and the totals; then far-calls StoreBudgetValues (bank $07)
DrawBudgetItem:
        jsr     BudgetAmountToDecimal
        ldy     budget_cursor
        lda     BudgetAmountField,y
        jsr     DrawNumberField
        lda     budget_cursor
        and     #$FE
        beq     @no_percent
        jsr     ComputeBudgetPercent
        lda     #$00
        sta     tmp0+1
        lda     budget_cursor
        lsr     a
        tay
        dey
        lda     budget_percent,y
        sta     tmp0
        jsr     ToDecimal5
        ldy     budget_cursor
        lda     BudgetPercentField,y
        jsr     DrawNumberField
        jsr     DrawBudgetTotals
@no_percent:
        farcall StoreBudgetValues, $F7, $F9
        rts

; Carry set if $064D (money available) >= $0647 (total), 3-byte compare
BudgetFits:
        ldy     #$00
        ldx     #$03
        sec
@compare_loop:
        lda     budget_available,y
        sbc     budget_total,y
        iny
        dex
        bne     @compare_loop
        rts

; A = $0584: takes the overspend ($0647 - $064D) out of the values from that row down until it fits (hangs if it cannot)
TrimBudget:
        and     #$FE
        pha
        ldx     #$03
        ldy     #$00
        sec
@overspend_loop:
        lda     budget_total,y
        sbc     budget_available,y
        sta     tmp0,y
        iny
        dex
        bne     @overspend_loop
        pla
        tay
@row_loop:
        lda     budget_values,y
        sec
        sbc     tmp0
        lda     budget_values+1,y
        sbc     tmp0+1
        lda     #$00
        sbc     tmp2
        bcs     @take_from_row
        lda     tmp0
        sec
        sbc     budget_values,y
        sta     tmp0
        lda     tmp0+1
        sbc     budget_values+1,y
        sta     tmp0+1
        lda     tmp2
        sbc     #$00
        sta     tmp2
        lda     #$00
        sta     budget_values,y
        sta     budget_values+1,y
        dey
        dey
        bne     @row_loop
@hang:  beq     @hang
@take_from_row:
        lda     budget_values,y
        sec
        sbc     tmp0
        sta     budget_values,y
        lda     budget_values+1,y
        sbc     tmp0+1
        sta     budget_values+1,y
        rts

; Adds the values of budget rows 1-4 into $0647 and $064A; $064A gets 500 more while a loan is repaid (loan_flags bit 6)
SumBudgetAmounts:
        lda     #$00
        sta     tmp0
        sta     tmp0+1
        sta     tmp2
        ldy     #$02
@add_loop:
        lda     budget_values,y
        clc
        adc     tmp0
        sta     tmp0
        lda     budget_values+1,y
        adc     tmp0+1
        sta     tmp0+1
        lda     #$00
        adc     tmp2
        sta     tmp2
        iny
        iny
        cpy     #$0A
        bcc     @add_loop
        ldy     #$02
@store_loop:
        lda     tmp0,y
        sta     budget_total,y
        sta     budget_outgoings,y
        dey
        bpl     @store_loop
        bit     loan_flags
        bvc     @done
        ldx     #$03
        ldy     #$00
        clc
@add_extra_loop:
        lda     tmp0,y
        adc     BudgetExtra,y
        sta     budget_outgoings,y
        iny
        dex
        bne     @add_extra_loop
@done:  rts

; 500 as a 3-byte number
BudgetExtra:
        .byte   $F4,$01,$00
; Budget rows 1-4: ComputeBudgetPercent for each, one a frame
RecomputeBudgetPercents:
        lda     #$02
        sta     budget_cursor
@row_loop:
        jsr     ComputeBudgetPercent
        jsr     WaitForNmi
        inc     budget_cursor
        inc     budget_cursor
        lda     budget_cursor
        cmp     #$0A
        bcc     @row_loop
        rts

; Draws |$063A - $0647| with a sign tile (field $11) and $064D - $064A (field $13); increments $06CB if the latter is negative
DrawBudgetTotals:
        jsr     DrawBudgetSign
        jsr     ToDecimal8
        lda     #$11
        jsr     DrawNumberField
        ldx     #$03
        ldy     #$00
        sec
@subtract_loop:
        lda     budget_available,y
        sbc     budget_outgoings,y
        sta     tmp0,y
        iny
        dex
        bne     @subtract_loop
        lda     tmp2
        bpl     @draw_balance
        inc     budget_negative_count
@draw_balance:
        jsr     ToDecimal8
        lda     #$13
        jmp     DrawNumberField

; Waits for NMIs until ppu_queue and ram_queue are both empty
WaitQueuesDrained:
        jsr     WaitForNmi
; As WaitQueuesDrained, but returns at once if they already are
WaitQueuesDrainedCheckFirst:
        lda     ram_queue_write
        cmp     ram_queue_read
        bne     WaitQueuesDrained
        lda     ppu_queue_write
        cmp     ppu_queue_read
        bne     WaitQueuesDrained
        rts

; Sets $0105 = $0113 | $80 and waits for NMI. Nmi then keeps running the second thread until that map's sim_busy bit clears, so the screen waits for the layer's data
PostLayerRequest:
        lda     menu_item
        ora     #$80
        sta     layer_wait_request
        jmp     WaitForNmi

; Budget rows 1-4: amount = round(requested * percentage / 100), one a frame
ComputeBudgetAmounts:
        lda     #$02
        sta     budget_cursor
@row_loop:
        and     #$FE
        tay
        lda     BudgetRequestPtrs,y
        sta     tmp0
        lda     BudgetRequestPtrs+1,y
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0+1
        stx     tmp0
        lda     budget_cursor
        lsr     a
        tay
        dey
        lda     budget_percent,y
        tax
        jsr     MultiplyByX
        ldy     #$02
@copy_product:
        lda     tmp0,y
        sta     tmp2+1,y
        dey
        bpl     @copy_product
        lda     #$00
        sta     tmp2
        sta     tmp0+1
        lda     #$64
        sta     tmp0
        jsr     DivideRounded
        lda     budget_cursor
        and     #$FE
        tay
        txa
        sta     budget_values,y
        lda     tmp6
        sta     budget_values+1,y
        jsr     WaitForNmi
        inc     budget_cursor
        inc     budget_cursor
        lda     budget_cursor
        cmp     #$0A
        bcc     @row_loop
        rts

; Row $0584 / 2: percentage ($0591) = round(amount * 100 / requested), or 100 when nothing is requested
ComputeBudgetPercent:
        lda     budget_cursor
        and     #$FE
        tay
        pha
        lda     budget_values,y
        sta     tmp0
        lda     budget_values+1,y
        sta     tmp0+1
        ldx     #$64
        jsr     MultiplyByX
        ldy     #$02
@copy_product:
        lda     tmp0,y
        sta     tmp2+1,y
        dey
        bpl     @copy_product
        pla
        tay
        lda     BudgetRequestPtrs,y
        sta     tmp0
        lda     BudgetRequestPtrs+1,y
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0+1
        bne     @divide
        cpx     #$00
        bne     @divide
        ldx     #$64
        bne     @store_percent
@divide:stx     tmp0
        lda     #$00
        sta     tmp2
        jsr     DivideRounded
@store_percent:
        lda     budget_cursor
        lsr     a
        tay
        dey
        txa
        sta     budget_percent,y
        rts

; A = index; jumps through the big-endian words after the JSR (never returns)
JumpTableBigEndian:
        asl     a
        sta     tmp0
        sec
        pla
        adc     tmp0
        sta     tmp0
        pla
        adc     #$00
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        pha
        iny
        lda     (tmp0),y
        sta     tmp0
        pla
        sta     tmp0+1
        jmp     (tmp0)

; tmp0 (16-bit) += A
AddAToTmp0:
        clc
        adc     tmp0
        sta     tmp0
        bcc     @done
        inc     tmp0+1
@done:  rts

; For statistics 0-13: 1 = draw all 16 bits, 0 = low byte only
StatIsWord:
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$00,$00,$00,$00,$00
; Number field for each statistic
StatField:
        .byte   $22,$24,$26,$28,$2A,$2C,$2E,$2F
        .byte   $30,$31,$32,$33,$34,$35,$36,$3F
        .byte   $40,$41,$42,$37,$38,$39,$3A,$3B
        .byte   $3C,$3D,$3E,$23,$25,$27,$29,$2B
        .byte   $2D
; Tile for each value of a 10x10 map
Map10LevelTile:
        .byte   $5F,$5F,$28,$28,$00,$00,$50,$50
        .byte   $28,$28,$50,$50,$00,$00,$50,$50
; ExRAM byte for each value of a 10x10 map
Map10LevelAttr:
        .byte   $10,$10,$10,$10,$10,$10,$D0,$D0
        .byte   $D0,$D0,$50,$50,$D0,$D0,$90,$90
; Interleaved pairs (read as +0 and +1). Words row * 38: a map row's offset in power_bitmap and in the $7962 map
MapRowTimes38:
        .byte   $00,$00,$26,$00,$4C,$00,$72,$00
        .byte   $98,$00,$BE,$00,$E4,$00,$0A,$01
        .byte   $30,$01,$56,$01,$7C,$01,$A2,$01
        .byte   $C8,$01,$EE,$01,$14,$02,$3A,$02
        .byte   $60,$02,$86,$02,$AC,$02
; Interleaved pairs (read as +0 and +1). Address of each layer's data, by $0113: power_bitmap, the $7962 map and the nibble maps at $8000-$83ED
LayerMapPtr:
        .byte   $ED,$83,$90,$76,$1F,$82,$D4,$82
        .byte   $62,$79,$6A,$81,$B5,$80,$00,$80
        .byte   $BB,$83,$89,$83
; Bytes to step back from a building piece (by its low nibble) to the building's corner tile
BuildingCornerOffset:
        .byte   $4C,$4D,$01,$98,$99,$9A,$4E,$02
        .byte   $E4,$E5,$E6,$E7,$9B,$4F,$03,$51
        .byte   $52,$55,$B1,$54,$FF,$FF,$FF,$57
        .byte   $FF,$FF,$FF,$B3,$FF,$FF,$FF,$5C
        .byte   $5C,$5C,$5C,$5E,$FF,$FF,$FF,$5E
        .byte   $FF,$FF,$FF,$5E,$FF,$FF,$FF,$00
        .byte   $53,$56,$B2,$53,$FF,$FF,$FF,$56
        .byte   $FF,$FF,$FF,$B2,$FF,$FF,$FF,$00
        .byte   $5D,$5D,$5D,$5D,$FF,$FF,$FF,$5D
        .byte   $FF,$FF,$FF,$5D,$FF,$FF,$FF,$50
        .byte   $50,$D0,$10,$50,$FF,$FF,$FF,$D0
        .byte   $FF,$FF,$FF,$10,$FF,$FF,$FF,$50
        .byte   $50,$50,$50,$50,$FF,$FF,$FF,$50
        .byte   $FF,$FF,$FF,$50,$FF,$FF,$FF
; Interleaved pairs (read as +0 and +1). city_map address of each map row: $6000 + row * 304 (4 tile rows)
CityMapBandPtr:
        .byte   $00,$60,$30,$61,$60,$62,$90,$63
        .byte   $C0,$64,$F0,$65,$20,$67,$50,$68
        .byte   $80,$69,$B0,$6A,$E0,$6B,$10,$6D
        .byte   $40,$6E,$70,$6F,$A0,$70,$D0,$71
        .byte   $00,$73,$30,$74,$60,$75
; Interleaved pairs (read as +0 and +1). PPU address of each of the 19 map rows ($2509 + row * $20); 6 less when $0117 >= $0A
MapRowPpuAddr:
        .byte   $09,$25,$29,$25,$49,$25,$69,$25
        .byte   $89,$25,$A9,$25,$C9,$25,$E9,$25
        .byte   $09,$26,$29,$26,$49,$26,$69,$26
        .byte   $89,$26,$A9,$26,$C9,$26,$E9,$26
        .byte   $09,$27,$29,$27,$49,$27
; Byte offset of each row in a 19x19 nibble map (9.5 bytes a row)
Map19RowOffset:
        .byte   $00,$09,$13,$1C,$26,$2F,$39,$42
        .byte   $4C,$55,$5F,$68,$72,$7B,$85,$8E
        .byte   $98,$A1,$AB
; Byte offset in a 10x10 nibble map for each map row (two map rows per map10 row)
Map10RowOffset:
        .byte   $00,$00,$05,$05,$0A,$0A,$0F,$0F
        .byte   $14,$14,$19,$19,$1E,$1E,$23,$23
        .byte   $28,$28,$2D
; Interleaved pairs (read as +0 and +1). Window number ($8A) for each layer's option window; the next byte is read as its LayerWindowPos index
LayerWindowId:
        .byte   $09,$00,$07,$02,$00,$00,$00,$00
        .byte   $08,$04
; Interleaved pairs (read as +0 and +1). Cursor (X, Y) on the icon of layers 0, 2, 4, 6, 8 (index $0113 & $FE)
LayerIconPos:
        .byte   $24,$48,$24,$68,$00,$00,$00,$00
        .byte   $24,$B8
; Which $012E byte holds each layer's option ($FF = none)
LayerOptionSlot:
        .byte   $00,$FF,$01,$FF,$FF,$FF,$FF,$FF
        .byte   $02
; Interleaved pairs (read as +0 and +1). Window position pairs ($93, $95)
LayerWindowPos:
        .byte   $07,$04,$07,$0A,$07,$11
; 12 three-letter month names, each ended by $80
MenuMonthNames:
        .byte   $13,$0A,$17,$80,$0F,$0E,$0B,$80
        .byte   $16,$0A,$1B,$80,$0A,$19,$1B,$80
        .byte   $16,$0A,$22,$80,$13,$1E,$17,$80
        .byte   $13,$1E,$15,$80,$0A,$1E,$10,$80
        .byte   $1C,$0E,$19,$80,$18,$0C,$1D,$80
        .byte   $17,$18,$1F,$80,$0D,$0E,$0C,$80
        .byte   $00,$07,$0E,$26,$25,$06,$35,$DF
        .byte   $58,$AC,$AD,$3A,$46,$25,$06,$DF
        .byte   $A8,$A9,$AA,$AB,$DF,$66,$25,$06
        .byte   $DF,$B8,$B9,$BA,$BB,$DF,$86,$25
        .byte   $06,$DF,$C8,$C9,$CA,$CB,$32,$26
        .byte   $5D,$06,$08,$01,$08,$C8,$C8,$08
        .byte   $46,$5D,$06,$01,$C8,$C8,$C8,$C8
        .byte   $01,$66,$5D,$06,$01,$C8,$C8,$C8
        .byte   $C8,$01,$86,$5D,$06,$01,$C8,$C8
        .byte   $C8,$C8,$08
; Number of set bits in 0-15
NibbleBitCount:
        .byte   $00,$01,$01,$02,$01,$02,$02,$03
        .byte   $01,$02,$02,$03,$02,$03,$03,$04
; $0116 for each layer icon: 0 opens the option window first, $80 draws at once, $40 leaves
MapIconFlags:
        .byte   $00,$80,$00,$00,$80,$80,$80,$80
        .byte   $00,$00,$40,$40
; Smallest $0138, $0139
MapFrameMin:
        .byte   $3C,$45
; Largest $0138, $0139
MapFrameMax:
        .byte   $AA,$AB
; Cells queued by one DrawMapCells call, by column / 4
MapChunkLength:
        .byte   $04,$04,$04,$04,$03
; Column where DrawMapCells stops, by column
MapChunkEnd:
        .byte   $04,$04,$04,$04,$04,$08,$08,$08
        .byte   $08,$0C,$0C,$0C,$0C,$10,$10,$10
        .byte   $10,$13,$13,$13
; Number field for each budget row's value (index $0584)
BudgetAmountField:
        .byte   $00,$00,$07,$07,$08,$08,$09,$09
        .byte   $0A,$0A,$0B,$0B
; Number field for each budget row's percentage
BudgetPercentField:
        .byte   $00,$00,$0C,$0C,$0D,$0D,$0E,$0E
        .byte   $0F,$0F,$10,$10
; X of the three map-number digit sprites
DigitSpriteX:
        .byte   $E0,$D8,$D0
; 15 sprites, stored reversed, for the map-number screen
MapSelectSprites:
        .byte   $D0,$02,$EA,$AE,$D8,$02,$EB,$AE
        .byte   $E0,$02,$EC,$AE,$D0,$01,$ED,$B6
        .byte   $D8,$01,$ED,$B6,$E0,$01,$EE,$B6
        .byte   $D0,$01,$EF,$C6,$D8,$01,$EF,$C6
        .byte   $E0,$01,$F0,$C6,$D0,$03,$F1,$CE
        .byte   $D8,$03,$F1,$CE,$E0,$03,$F1,$CE
        .byte   $D0,$03,$F6,$D6,$D8,$03,$F6,$D6
        .byte   $E0,$03,$F6,$D6,$84,$26,$04,$7B
        .byte   $7C,$7D,$7E,$90,$26,$01,$24,$79
        .byte   $26,$03,$10,$11,$12,$99,$26,$03
        .byte   $20,$21,$22,$B9,$26,$03,$30,$31
        .byte   $32,$D8,$26,$06,$13,$14,$15,$16
        .byte   $17,$18,$F8,$26,$06,$23,$24,$25
        .byte   $26,$27,$28,$18,$27,$06,$33,$34
        .byte   $35,$36,$37,$38,$FF,$96,$26,$01
        .byte   $00,$FF,$8F,$26,$01,$7F,$94,$26
        .byte   $03,$05,$00,$00,$FF,$84,$5E,$04
        .byte   $45,$45,$45,$45,$90,$5E,$01,$0B
        .byte   $79,$5E,$03,$D7,$D7,$D7,$99,$5E
        .byte   $03,$D7,$D7,$D7,$B9,$5E,$03,$D7
        .byte   $D7,$D7,$D8,$5E,$06,$17,$17,$17
        .byte   $17,$17,$17,$F8,$5E,$06,$17,$17
        .byte   $17,$17,$17,$17,$18,$5F,$06,$17
        .byte   $17,$17,$17,$17,$17,$FF,$96,$5E
        .byte   $01,$05,$FF,$8F,$5E,$01,$05,$94
        .byte   $5E,$03,$05,$05,$05,$FF
; A = slot (0-12), X = item: queues text X of that slot at the slot's PPU address (TextSlot tables); slots 0-5 also queue ExRAM bytes, with bit 7 set when $013D is $0B
DrawTextItem:
        sta     tmp6+1
        stx     tmp6
        ldx     ppu_queue_write
        asl     a
        tay
        lda     TextSlotPpuAddr,y
        sta     ppu_queue,x
        inx
        lda     TextSlotPpuAddr+1,y
        sta     ppu_queue,x
        inx
        ldy     tmp6+1
        lda     TextSlotLength,y
        sta     ppu_queue,x
        sta     tmp4+1
        inx
        lda     tmp6+1
        asl     a
        tay
        lda     TextSlotText,y
        sta     tmp0
        lda     TextSlotText+1,y
        sta     tmp0+1
        ldy     tmp6+1
        lda     tmp6
        beq     @have_offset
        sta     tmp4
        lda     #$00
        clc
@stride_loop:
        adc     TextSlotStride,y
        dec     tmp4
        bne     @stride_loop
@have_offset:
        tay
@text_loop:
        lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp4+1
        bne     @text_loop
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     tmp6+1
        cmp     #$06
        bcs     @done
        asl     a
        tay
        lda     TextSlotPpuAddr,y
        sta     ram_queue,x
        inx
        lda     TextSlotPpuAddr+1,y
        clc
        adc     #$38
        sta     ram_queue,x
        inx
        ldy     tmp6+1
        lda     TextSlotLength,y
        sta     ram_queue,x
        sta     tmp4+1
        inx
        lda     tmp6+1
        asl     a
        tay
        lda     TextSlotAttr,y
        sta     tmp0
        lda     TextSlotAttr+1,y
        sta     tmp0+1
        ldy     tmp6
        lda     eval_item
        cmp     #$0B
        bne     @plain_attr
        lda     (tmp0),y
        ora     #$80
        bne     @attr_loop
@plain_attr:
        lda     (tmp0),y
@attr_loop:
        sta     ram_queue,x
        inx
        dec     tmp4+1
        bne     @attr_loop
        stx     ram_queue_write
@done:  rts

; A = field (0-78): queues the digits in tmp0 (lowest first) at the field's PPU address with leading zeros blanked, and ExRAM bytes for fields below $22; fields 6, $0B and $10 draw nothing
DrawNumberField:
        sta     menu_tmp
        cmp     #$06
        beq     @skip_field
        cmp     #$0B
        beq     @skip_field
        cmp     #$10
        bne     @draw
@skip_field:
        rts

@draw:  tay
        ldx     FieldBlankTile,y
        jsr     BlankLeadingZeros
        ldx     menu_tmp
@tile_loop:
        lda     tmp0,y
        clc
        adc     FieldDigitBase,x
        sta     tmp0,y
        dey
        bpl     @tile_loop
        ldx     ppu_queue_write
        lda     menu_tmp
        asl     a
        tay
        lda     FieldPpuAddr,y
        sta     ppu_queue,x
        inx
        lda     FieldPpuAddr+1,y
        sta     ppu_queue,x
        inx
        ldy     menu_tmp
        lda     FieldDigitCount,y
        sta     ppu_queue,x
        inx
        tay
        dey
@ppu_loop:
        lda     tmp0,y
        sta     ppu_queue,x
        inx
        dey
        bpl     @ppu_loop
        stx     ppu_queue_write
        jsr     MakeFieldAttrs
        ldx     ram_queue_write
        lda     menu_tmp
        cmp     #$22
        bcs     @done
        asl     a
        tay
        lda     FieldPpuAddr,y
        sta     ram_queue,x
        inx
        lda     FieldPpuAddr+1,y
        clc
        adc     #$38
        sta     ram_queue,x
        inx
        ldy     menu_tmp
        lda     FieldDigitCount,y
        sta     ram_queue,x
        inx
        tay
        dey
@attr_loop:
        lda     tmp0,y
        sta     ram_queue,x
        inx
        dey
        bpl     @attr_loop
        stx     ram_queue_write
@done:  rts

; Replaces the field's characters in tmp0 with ExRAM bytes from FieldDigitAttr or FieldBlankAttr ($0B for a leading $24 or $2D)
MakeFieldAttrs:
        lda     #$00
        sta     menu_flag
        ldx     menu_tmp
        lda     FieldDigitCount,x
        tay
        dey
@char_loop:
        lda     tmp0,y
        bmi     @blank_attr
        ldx     menu_flag
        bne     @digit_attr
        cpy     #$00
        beq     @digit_attr
        inc     menu_flag
        tax
        lda     #$0B
        cpx     #$24
        beq     @store_attr
        cpx     #$2D
        beq     @store_attr
@digit_attr:
        ldx     menu_tmp
        lda     FieldDigitAttr,x
        jmp     @store_attr

@blank_attr:
        ldx     menu_tmp
        lda     FieldBlankAttr,x
@store_attr:
        sta     tmp0,y
        dey
        bpl     @char_loop
        rts

; Replaces leading zero digits in tmp0 with X (keeps the last), then puts tile $24 in front for field $1B, or $2D for fields $1A/$1D when $0662/$0667 is negative
BlankLeadingZeros:
        lda     #$00
        sta     tmp6+1
        ldy     menu_tmp
        lda     FieldDigitCount,y
        tay
        dey
@zero_loop:
        lda     tmp0,y
        bne     @prefix
        stx     tmp0,y
        dey
        bpl     @zero_loop
        iny
        ldx     #$00
        stx     tmp0,y
@prefix:ldx     menu_tmp
        lda     #$24
        cpx     #$1B
        beq     @put_prefix
        lda     #$2D
        cpx     #$1A
        beq     @check_0662
        cpx     #$1D
        bne     @done
        ldx     score_change+1
        bpl     @done
        bmi     @put_prefix
@check_0662:
        ldx     population_change+2
        bpl     @done
@put_prefix:
        iny
        sta     tmp0,y
        dey
@done:  rts

; Loads the value of budget row $0584 / 2 into tmp0 and falls into ToDecimal5
BudgetAmountToDecimal:
        lda     budget_cursor
        and     #$FE
        tay
        lda     budget_values,y
        sta     tmp0
        lda     budget_values+1,y
        sta     tmp0+1
; tmp0 (16-bit) to 5 decimal digits, lowest first, in tmp0-tmp4
ToDecimal5:
        ldy     #$00
        sty     tmp2
        ldx     #$03
        bne     ToDecimalN
; tmp0-tmp2 (24-bit) to 6 decimal digits, lowest first
ToDecimal6:
        ldx     #$04
        bne     ToDecimalN
; tmp0-tmp2 (24-bit) to 8 decimal digits, lowest first
ToDecimal8:
        ldx     #$06
        bne     ToDecimalN
; tmp0-tmp2 (24-bit) to 7 decimal digits, lowest first
ToDecimal7:
        ldx     #$05
; shared body of ToDecimal5/6/7/8: X = index of the highest place in DecimalPlace*; digits lowest first in tmp0+
ToDecimalN:
        ldy     #$00
        sty     tmp2+1
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp6+1
@place_loop:
        ldy     #$00
@subtract_loop:
        lda     tmp0
        cmp     DecimalPlaceLo,x
        lda     tmp0+1
        sbc     DecimalPlaceMid,x
        lda     tmp2
        sbc     DecimalPlaceHi,x
        bcc     @store_digit
        lda     tmp0
        sbc     DecimalPlaceLo,x
        sta     tmp0
        lda     tmp0+1
        sbc     DecimalPlaceMid,x
        sta     tmp0+1
        lda     tmp2
        sbc     DecimalPlaceHi,x
        sta     tmp2
        iny
        bne     @subtract_loop
@store_digit:
        sty     tmp2,x
        dex
        bpl     @place_loop
        ldx     #$00
@shift_loop:
        lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     @shift_loop
        rts

; Bits 16-23 of 10, 100 ... 10,000,000
DecimalPlaceHi:
        .byte   $00,$00,$00,$00,$01,$0F,$98
; Bits 8-15 of the same
DecimalPlaceMid:
        .byte   $00,$00,$03,$27,$86,$42,$96
; Bits 0-7 of the same
DecimalPlaceLo:
        .byte   $0A,$64,$E8,$10,$A0,$40,$80
; tmp0-tmp2 = tmp0 (16-bit) * X, using the MMC5 multiplier
MultiplyByX:
        lda     tmp0+1
        sta     MMC5_MUL_A
        stx     MMC5_MUL_B
        lda     MMC5_MUL_A
        sta     tmp2
        lda     MMC5_MUL_B
        sta     tmp2+1
        lda     tmp0
        sta     MMC5_MUL_A
        lda     #$64
        lda     MMC5_MUL_A
        sta     tmp0
        lda     MMC5_MUL_B
        clc
        adc     tmp2
        sta     tmp0+1
        lda     tmp2+1
        adc     #$00
        sta     tmp2
        rts

; tmp0-tmp2 = |$063A - $0647|; queues tile $DC at $26AF if $063A is the larger or equal, else $7F
DrawBudgetSign:
        lda     #$DC
        sta     tmp6
        ldy     #$00
        ldx     #$03
        sec
@sub_loop:
        lda     budget_income,y
        sbc     budget_total,y
        sta     tmp0,y
        iny
        dex
        bne     @sub_loop
        bcs     @queue_sign
        lda     #$7F
        sta     tmp6
        ldy     #$00
        ldx     #$03
        sec
@reverse_sub_loop:
        lda     budget_total,y
        sbc     budget_income,y
        sta     tmp0,y
        iny
        dex
        bne     @reverse_sub_loop
@queue_sign:
        ldx     ppu_queue_write
        lda     #$AF
        sta     ppu_queue,x
        inx
        lda     #$26
        sta     ppu_queue,x
        inx
        lda     #$01
        sta     ppu_queue,x
        inx
        lda     tmp6
        sta     ppu_queue,x
        inx
        stx     ppu_queue_write
        rts

; X (low) and tmp6 (high) = round(tmp2+1..tmp4+1 / tmp0..tmp2), 24-bit, by repeated subtraction
DivideRounded:
        jsr     Divide24
        asl     tmp2+1
        rol     tmp4
        rol     tmp4+1
        jmp     Divide24Continue

; X (low) and tmp6 (high) = tmp2+1..tmp4+1 / tmp0..tmp2 (24-bit); the remainder stays in tmp2+1..tmp4+1
Divide24:
        ldx     #$00
        stx     tmp6
; Divide24's subtract loop; DivideRounded enters here after doubling the remainder, so X gains 1 when the remainder is at least half the divisor
Divide24Continue:
        lda     tmp2+1
        cmp     tmp0
        lda     tmp4
        sbc     tmp0+1
        lda     tmp4+1
        sbc     tmp2
        bcc     @done
        inx
        bne     @no_carry
        inc     tmp6
@no_carry:
        sec
        lda     tmp2+1
        sbc     tmp0
        sta     tmp2+1
        lda     tmp4
        sbc     tmp0+1
        sta     tmp4
        lda     tmp4+1
        sbc     tmp2
        sta     tmp4+1
        bcs     Divide24Continue
@done:  rts

; Interleaved pairs (read as +0 and +1). PPU address of each DrawTextItem slot (13 words)
TextSlotPpuAddr:
        .byte   $87,$26,$C7,$26,$07,$27,$47,$27
        .byte   $36,$26,$78,$26,$CA,$24,$2A,$25
        .byte   $8A,$25,$EA,$25,$4A,$26,$AA,$26
        .byte   $0A,$27
; Characters per text, by slot
TextSlotLength:
        .byte   $09,$09,$09,$09,$08,$04,$12,$12
        .byte   $12,$12,$12,$12,$12
; Bytes from one text to the next, by slot
TextSlotStride:
        .byte   $09,$09,$09,$09,$08,$04,$12,$12
        .byte   $12,$12,$12,$12,$12
; Interleaved pairs (read as +0 and +1). Address of each slot's texts: problem names (0-3), city classes (4), levels (5), event names in ASCII (6-12)
TextSlotText:
        .byte   $CE,$BB,$CE,$BB,$CE,$BB,$CE,$BB
        .byte   $89,$BB,$BF,$BB,$14,$BC,$14,$BC
        .byte   $14,$BC,$14,$BC,$14,$BC,$14,$BC
        .byte   $14,$BC
; Interleaved pairs (read as +0 and +1). Address of the ExRAM bytes for slots 0-5
TextSlotAttr:
        .byte   $0D,$BC,$0D,$BC,$0D,$BC,$0D,$BC
        .byte   $B9,$BB,$CB,$BB,$1F,$12,$15,$15
        .byte   $0A,$10,$0E,$DC,$1D,$18,$20,$17
        .byte   $DC,$DC,$DC,$DC,$0C,$12,$1D,$22
        .byte   $DC,$DC,$DC,$DC,$0C,$0A,$19,$12
        .byte   $1D,$0A,$15,$DC,$09,$0A,$0B,$0C
        .byte   $0D,$0E,$10,$11,$09,$12,$13,$14
        .byte   $15,$16,$17,$18,$05,$05,$05,$05
        .byte   $06,$06,$AD,$AE,$AF,$DC,$27,$28
        .byte   $29,$2A,$24,$25,$26,$DC,$04,$05
        .byte   $05,$0C,$1B,$12,$16,$0E,$DC,$DC
        .byte   $DC,$DC,$19,$18,$15,$15,$1E,$1D
        .byte   $12,$18,$17,$D0,$D1,$D2,$D3,$D4
        .byte   $D5,$D6,$D7,$D8,$1D,$0A,$21,$0E
        .byte   $1C,$DC,$DC,$DC,$DC,$1D,$1B,$0A
        .byte   $0F,$0F,$12,$0C,$DC,$DC,$00,$01
        .byte   $02,$03,$04,$05,$06,$07,$08,$0F
        .byte   $12,$1B,$0E,$1C,$DC,$DC,$DC,$DC
        .byte   $05,$05,$04,$05,$05,$06,$05,$42
        .byte   $65,$63,$6F,$6D,$65,$20,$54,$6F
        .byte   $77,$6E,$20,$20,$20,$20,$20,$20
        .byte   $20,$42,$65,$63,$6F,$6D,$65,$20
        .byte   $43,$69,$74,$79,$20,$20,$20,$20
        .byte   $20,$20,$20,$42,$65,$63,$6F,$6D
        .byte   $65,$20,$43,$61,$70,$69,$74,$61
        .byte   $6C,$20,$20,$20,$20,$42,$65,$63
        .byte   $6F,$6D,$65,$20,$4D,$65,$74,$72
        .byte   $6F,$70,$6F,$6C,$69,$73,$20,$42
        .byte   $65,$63,$6F,$6D,$65,$20,$4D,$65
        .byte   $67,$61,$72,$6F,$70,$6F,$6C,$69
        .byte   $73,$46,$69,$72,$65,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$46,$6C,$6F,$6F,$64
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$41,$69,$72
        .byte   $20,$43,$72,$61,$73,$68,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$54
        .byte   $6F,$72,$6E,$61,$64,$6F,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$45,$61,$72,$74,$68,$71,$75
        .byte   $61,$6B,$65,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$4D,$6F,$6E,$73,$74
        .byte   $65,$72,$20,$41,$74,$74,$61,$63
        .byte   $6B,$20,$20,$20,$20,$4D,$65,$6C
        .byte   $74,$20,$44,$6F,$77,$6E,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20
; Tile for a blanked leading zero, by field
FieldBlankTile:
        .byte   $DF,$DC,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DC,$DC,$DC,$20,$DF,$DF,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $20,$20,$20,$20,$20,$20,$20
; Added to each digit to make its tile, by field
FieldDigitBase:
        .byte   $30,$00,$30,$30,$30,$30,$30,$30
        .byte   $30,$30,$30,$30,$30,$30,$30,$30
        .byte   $30,$00,$00,$00,$30,$00,$00,$00
        .byte   $00,$30,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $30,$30,$30,$30,$30,$30,$30
; Interleaved pairs (read as +0 and +1). PPU address of each field (79 words)
FieldPpuAddr:
        .byte   $F1,$24,$35,$25,$AA,$25,$CA,$25
        .byte   $EA,$25,$0A,$26,$00,$00,$B0,$25
        .byte   $D0,$25,$F0,$25,$10,$26,$00,$00
        .byte   $B8,$25,$D8,$25,$F8,$25,$18,$26
        .byte   $00,$00,$B1,$26,$D1,$26,$11,$27
        .byte   $98,$24,$76,$24,$6E,$24,$64,$25
        .byte   $A4,$25,$38,$25,$78,$25,$F6,$25
        .byte   $1A,$27,$5A,$27,$82,$26,$C2,$26
        .byte   $02,$27,$42,$27,$09,$25,$0D,$25
        .byte   $29,$25,$2D,$25,$49,$25,$4D,$25
        .byte   $A9,$25,$AD,$25,$C9,$25,$CD,$25
        .byte   $09,$26,$0D,$26,$49,$26,$FA,$24
        .byte   $1A,$25,$3A,$25,$5A,$25,$7A,$25
        .byte   $9A,$25,$BA,$25,$DA,$25,$5A,$26
        .byte   $38,$26,$9A,$26,$78,$26,$DA,$26
        .byte   $B8,$26,$1A,$27,$F8,$26,$38,$27
        .byte   $A9,$26,$C9,$26,$E9,$26,$AD,$26
        .byte   $CD,$26,$ED,$26,$CA,$26,$AD,$26
        .byte   $C4,$24,$24,$25,$84,$25,$E4,$25
        .byte   $44,$26,$A4,$26,$04,$27
; Digits drawn, by field
FieldDigitCount:
        .byte   $02,$05,$04,$04,$04,$04,$04,$04
        .byte   $04,$04,$04,$04,$03,$03,$03,$03
        .byte   $03,$06,$06,$06,$03,$04,$06,$03
        .byte   $03,$06,$06,$08,$04,$04,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$01,$01,$01,$01,$01
        .byte   $04,$04,$04,$04,$04,$04,$04
; ExRAM byte for a digit, by field
FieldDigitAttr:
        .byte   $59,$05,$19,$19,$19,$19,$00,$59
        .byte   $59,$59,$59,$00,$19,$19,$19,$19
        .byte   $00,$05,$05,$05,$8B,$42,$42,$85
        .byte   $05,$8B,$05,$05,$05,$05,$85,$05
        .byte   $05,$05,$15,$15,$15,$15,$15,$15
; ExRAM byte for a character with bit 7 set, by field
FieldBlankAttr:
        .byte   $05,$05,$05,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$8B,$01,$01,$05
        .byte   $05,$05,$05,$05,$05,$05,$02,$02
        .byte   $02,$02,$14,$14,$14,$14,$14,$14
; Size in bytes of each EvalValuePtrs value
EvalValueSize:
        .byte   $01,$01,$03,$03,$03,$02,$02,$01
        .byte   $01,$01,$01,$01
; Interleaved pairs (read as +0 and +1). Address of each of the 11 evaluation values: $065B, $065C, population, $0660, $0663, city_score, $0666, $066E-$0671
EvalValuePtrs:
        .byte   $5B,$06,$5C,$06,$5D,$06,$60,$06
        .byte   $63,$06,$00,$06,$66,$06,$6E,$06
        .byte   $6F,$06,$70,$06,$71,$06
; Interleaved pairs (read as +0 and +1). Address of the requested amount for budget rows 1-4 (index $0584 & $FE) ($0652, $0650, $063D, $0654); row 0 (tax rate) has 0
BudgetRequestPtrs:
        .byte   $00,$00,$52,$06,$50,$06,$3D,$06
        .byte   $54,$06,$FF,$DB,$FF,$FF,$F7,$FF
        .byte   $DF,$FF,$FF,$FF,$FF,$FF,$FF,$00
        .byte   $00,$40,$02,$00,$04,$00,$00,$10
        .byte   $00,$00,$80,$00,$80,$11,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $02,$00,$00,$10,$00,$00,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FE,$FF,$FF,$FB,$57,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$00
        .byte   $04,$08,$00,$00,$00,$08,$10,$00
        .byte   $00,$00,$41,$00,$00,$20,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$10,$00,$00,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $EF,$FD,$FF,$FF,$FF,$FF,$FF,$BF
        .byte   $FB,$FF,$DF,$FF,$FF,$FF,$FF,$00
        .byte   $00,$00,$09,$00,$08,$00,$00,$00
        .byte   $00,$40,$00,$00,$04,$00,$04,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$20,$00,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$7B
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$F7,$FF,$FF,$14
        .byte   $00,$00,$02,$10,$00,$00,$00,$00
        .byte   $00,$08,$00,$40,$00,$00,$02,$00
        .byte   $00,$00,$00,$02,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FB,$FF,$FF,$FF,$FF
        .byte   $7B,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FD,$FF,$F7,$FF,$FF,$FF,$FE
