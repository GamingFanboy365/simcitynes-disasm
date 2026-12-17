; PRG bank $07 (8 KiB). Window and sprite helpers, far-called mostly from bank $09.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Bank07Start, SetNameTextPtr, CalcWindowRowAddr, QueueNameRow
.export UpdateToolStates, CannotAfford, AffordToolCosts, ChooseLineTile
.export Tool1JoinsSideways, Tool1NoJoin, Tool1DoesJoin, Tool1JoinsUpDown
.export Tool3JoinsSideways, Tool3NoJoin, Tool3DoesJoin, Tool3JoinsUpDown
.export Tool2JoinsSideways, Tool2NoJoin, Tool2DoesJoin, Tool2JoinsUpDown
.export CheckBuildSite, CanBuildOver, SpendFunds, TitleScreen, RunTitleState
.export TitleNextState, TitleWaitForPress, TitleDrawStartMenu
.export TitleStartMenu, StartTypeToRow, RowToStartType, DrawStartMenuCursor
.export StartMenuCursorY, LoanScreenInit, LoanScreenStep, RunLoanState
.export LoanClearChoice, LoanAskYesNo, DrawSpriteList, LoanGrant
.export LoanAnimate, DrawLoanChoiceSprites, LoanDeclined, LoanWait
.export DrawLoanPaymentsLeft, BigDigitTop, BigDigitBottom, LoanWaitForButton
.export DrawLoanSpritesAtRest, LoanExitState, QueuePpuAndRamData
.export DrawLoanSprites, LoanExtraSprites, LoanAnimY, GraphScreenInit
.export GraphScreenStep, DrawStartYearSprites, StartYearSprites
.export GraphButtonPress, DrawNextGraphColumn, GraphBarHeight
.export GraphSeriesTiles, GraphBarTiles, GraphBarAttrs, QueueGraphBar
.export DrawGraphYearLabels, GraphLabelAttrHeader, GraphLabelHeader
.export GraphStartYear, AddToGraphYear, AddToDecimalDigit
.export GraphYearOnesTiles, ToDecimal, DecPowersHi, DecPowersMid
.export DecPowersLo, WaitQueuesEmptyLoop, WaitQueuesEmpty, BudgetScreenStep
.export OpenLoanScreen, CompareBudgetTotals, StoreBudgetValues
.export MoveBudgetCursor, SetBudgetCursor, BudgetCursorY, BudgetCursorX
.export DrawIdleTimerSprites, BudgetTimerSprites, BudgetTickSprites
.export UpdateHoldCount, BlinkBudgetSprite, BlinkPalettes, DrawCornerSprites
.export DrawMarkerSprites, DrawSpriteListCopy, DrawValueList, ValueListRows
.export ClearNameBuffers, SetOptionCursor, OptionCursorX, OptionCursorY
.export OptionGroupOfItem, DrawFixedSprites, FixedSprites, SetDigitArrowTile
.export DigitArrowSlots, DrawYear, QueueYearDigitsMapped, QueueYearDigits
.export QueueRamData, ToDecimalCopy, DecPowersHiCopy, DecPowersMidCopy
.export DecPowersLoCopy, HideFirstFourSprites, Bank07Leftover

; Labels other banks may use (they are auto-imported there).

.segment "BANK07"

; Far-called from banks $0C and $0D with bank $03 at $A000
Bank07Start:
        jsr     SetNameTextPtr
        jsr     CalcWindowRowAddr
        jsr     QueueNameRow
        rts

; Points $DA/$DB at the first name string ($05B5) and sets $051A to its length (from $05B4)
SetNameTextPtr:
        ldx     name_strings
        dex
        stx     name_chars_left
        lda     #$B5
        sta     name_text_ptr
        lda     #$05
        sta     name_text_ptr+1
        rts

; From the scroll position ($3D,$3E) works out the nametable address (tmp0) of a 10-tile row near the bottom of the view; tmp2 = tiles before the wrap, tmp2+1 = tiles after it
CalcWindowRowAddr:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     @have_row
        sbc     #$1E
@have_row:
        sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$02
        cmp     #$20
        bcc     @have_col
        sbc     #$20
@have_col:
        sta     tmp0
        clc
        adc     #$09
        cmp     #$20
        bcc     @no_col_wrap
        sbc     #$1F
        sta     tmp2+1
        lda     #$0A
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @calc_addr
@no_col_wrap:
        lda     #$0A
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@calc_addr:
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

; Queues the 10-tile row at tmp0: $051A characters from ($DA), then spaces; splits the write where the row wraps
QueueNameRow:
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
@next_tile:
        lda     name_chars_left
        bne     @take_char
        lda     #$20
        bne     @store_tile
@take_char:
        lda     (name_text_ptr),y
        dec     name_chars_left
        iny
@store_tile:
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @next_tile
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
        jmp     @next_tile

@done:  stx     ppu_queue_write
        rts

; For tools 0-13 builds 2 bits each (can't afford; is the selected tool $B1) into $AD-$B0, bit 1 set when $0616-$0619 are all 0; sets $AC to $FF if anything changed
UpdateToolStates:
        lda     #$00
        sta     tmp0
        sta     tmp0+1
        sta     tmp2
        sta     tmp2+1
        tax
@next_tool:
        jsr     CannotAfford
        php
        rol     tmp0
        rol     tmp0+1
        rol     tmp2
        rol     tmp2+1
        plp
        bcc     @affordable
        clc
        bcc     @shift_bit
@affordable:
        cpx     toolbar_selected
        bne     @not_selected
        sec
        bcs     @shift_bit
@not_selected:
        clc
@shift_bit:
        rol     tmp0
        rol     tmp0+1
        rol     tmp2
        rol     tmp2+1
        inx
        cpx     #$0E
        bcc     @next_tool
        lda     building_slots
        ora     building_slots+1
        ora     building_slots+2
        ora     building_slots+3
        beq     @no_buildings
        lda     tmp0
        and     #$FD
        sta     tmp0
        jmp     @compare_old

@no_buildings:
        lda     tmp0
        ora     #$02
        sta     tmp0
@compare_old:
        lda     tmp0
        cmp     tool_states
        bne     @changed
        lda     tmp0+1
        cmp     tool_states+1
        bne     @changed
        lda     tmp2
        cmp     tool_states+2
        bne     @changed
        lda     tmp2+1
        cmp     tool_states+3
        bne     @changed
        rts

@changed:
        lda     tmp0
        sta     tool_states
        lda     tmp0+1
        sta     tool_states+1
        lda     tmp2
        sta     tool_states+2
        lda     tmp2+1
        sta     tool_states+3
        lda     #$FF
        sta     toolbar_recolor
        rts

; Carry set if funds is less than AffordToolCosts entry X; keeps X
CannotAfford:
        lda     funds+2
        bne     @can_afford
        txa
        pha
        asl     a
        tax
        lda     AffordToolCosts+1,x
        cmp     funds+1
        bcc     @can_afford_pop
        bne     @cannot_afford
        lda     AffordToolCosts,x
        cmp     funds
        bcc     @can_afford_pop
        bne     @cannot_afford
@can_afford_pop:
        pla
        tax
@can_afford:
        clc
        rts

@cannot_afford:
        pla
        tax
        sec
        rts

; Used only by CannotAfford. 16 little-endian costs indexed by tool: 1, 10, 5, 20, 10, 100, 100, 100, 500, 500, 3000, 3000, 5000, 0, 5000, 10000
AffordToolCosts:
        .byte   $01,$00,$0A,$00,$05,$00,$14,$00
        .byte   $0A,$00,$64,$00,$64,$00,$64,$00
        .byte   $F4,$01,$F4,$01,$B8,$0B,$B8,$0B
        .byte   $88,$13,$00,$00,$88,$13,$10,$27
; Picks the tile ($CA) for line tool $B7 laid over tile $C7 (crossings $B7-$BC, $E0-$EC by neighbours), adds bulldozing to $34 and charges with SpendFunds; carry set if not allowed. Tool 1 is road, 2 power line, 3 rail (each crosses the other two)wer lines
ChooseLineTile:
        lda     cursor_tile
        cmp     #$90
        beq     @spend
        cmp     #$BD
        beq     @to_join_neighbours
        cmp     #$FE
        bne     @check_bulldoze
        sec
        bcs     @to_join_neighbours
@check_bulldoze:
        lda     option_flags
        lsr     a
        bcc     @cross_by_tool
        lda     cursor_tile
        cmp     #$B2
        bcc     @cross_by_tool
        cmp     #$B5
        bcc     @add_bulldoze_cost
        cmp     #$BE
        bcc     @cross_by_tool
        cmp     #$E0
        bcc     @add_bulldoze_cost
        cmp     #$E7
        bcc     @cross_by_tool
        cmp     #$EB
        bcs     @cross_by_tool
@add_bulldoze_cost:
        inc     tool_cost
        bne     @spend
        inc     tool_cost+1
@spend: jsr     SpendFunds
        bcs     @return
        lda     #$FF
        sta     place_tile
        clc
@return:rts

@to_join_neighbours:
        jmp     @join_neighbours

@cross_by_tool:
        lda     tool
        cmp     #$01
        bne     @not_tool1
        jmp     @tool1_cross

@not_tool1:
        cmp     #$03
        bne     @not_tool3
        jmp     @tool3_cross

@not_tool3:
        jmp     @tool2_cross

@tool1_cross:
        lda     cursor_tile
        cmp     #$9C
        bne     @t1_not_9c
        lda     #$B8
        bne     @set_tile_and_spend
@t1_not_9c:
        cmp     #$9D
        bne     @t1_not_9d
        lda     #$B7
        bne     @set_tile_and_spend
@t1_not_9d:
        cmp     #$A7
        bne     @t1_not_a7
        lda     #$B9
        bne     @set_tile_and_spend
@t1_not_a7:
        cmp     #$A8
        beq     @t1_over_a8
        jmp     @not_allowed

@t1_over_a8:
        lda     #$BA
        bne     @set_tile_and_spend
@tool3_cross:
        lda     cursor_tile
        cmp     #$91
        bne     @t3_not_91
        lda     #$B7
        bne     @set_tile_and_spend
@t3_not_91:
        cmp     #$92
        bne     @t3_not_92
        lda     #$B8
        bne     @set_tile_and_spend
@t3_not_92:
        cmp     #$A7
        bne     @t3_not_a7
        lda     #$BB
        bne     @set_tile_and_spend
@t3_not_a7:
        cmp     #$A8
        beq     @t3_over_a8
        jmp     @not_allowed

@t3_over_a8:
        lda     #$BC
        bne     @set_tile_and_spend
@tool2_cross:
        lda     cursor_tile
        cmp     #$91
        bne     @t2_not_91
        lda     #$BA
        bne     @set_tile_and_spend
@t2_not_91:
        cmp     #$92
        bne     @t2_not_92
        lda     #$B9
        bne     @set_tile_and_spend
@t2_not_92:
        cmp     #$9C
        bne     @t2_not_9c
        lda     #$BC
        bne     @set_tile_and_spend
@t2_not_9c:
        cmp     #$9D
        bne     @not_allowed
        lda     #$BB
@set_tile_and_spend:
        sta     place_tile
        jsr     SpendFunds
        rts

@join_neighbours:
        dec     cursor_map_ptr+1
        ldy     #$B4
        lda     (cursor_map_ptr),y
        pha
        ldy     #$FF
        lda     (cursor_map_ptr),y
        tax
        inc     cursor_map_ptr+1
        ldy     #$4C
        lda     (cursor_map_ptr),y
        pha
        txa
        pha
        ldy     #$01
        lda     (cursor_map_ptr),y
        pha
        lda     tool
        cmp     #$01
        bne     @not_tool1_join
        pla
        jsr     Tool1JoinsSideways
        bcs     @t1_side_drop3
        pla
        jsr     Tool1JoinsSideways
        bcs     @t1_side_drop2
        pla
        jsr     Tool1JoinsUpDown
        bcs     @t1_updown_drop1
        pla
        jsr     Tool1JoinsUpDown
        bcs     @t1_updown
@not_allowed:
        sec
        rts

@not_tool1_join:
        cmp     #$03
        bne     @tool2_join
        pla
        jsr     Tool3JoinsSideways
        bcs     @t3_side_drop3
        pla
        jsr     Tool3JoinsSideways
        bcs     @t3_side_drop2
        pla
        jsr     Tool3JoinsUpDown
        bcs     @t3_updown_drop1
        pla
        jsr     Tool3JoinsUpDown
        bcs     @t3_updown
        bcc     @not_allowed
@tool2_join:
        pla
        jsr     Tool2JoinsSideways
        bcs     @t2_side_drop3
        pla
        jsr     Tool2JoinsSideways
        bcs     @t2_side_drop2
        pla
        jsr     Tool2JoinsUpDown
        bcs     @t2_updown_drop1
        pla
        jsr     Tool2JoinsUpDown
        bcs     @t2_updown
        bcc     @not_allowed
@t1_side_drop3:
        pla
@t1_side_drop2:
        pla
        pla
        lda     cursor_tile
        cmp     #$FE
        bne     @t1_side_not_fe
        lda     #$EB
        bne     @t1_side_set
@t1_side_not_fe:
        lda     #$E0
@t1_side_set:
        sta     place_tile
        jsr     SpendFunds
        rts

@t1_updown_drop1:
        pla
@t1_updown:
        lda     cursor_tile
        cmp     #$FE
        bne     @t1_updown_not_fe
        lda     #$EC
        bne     @t1_updown_set
@t1_updown_not_fe:
        lda     #$E1
@t1_updown_set:
        sta     place_tile
        jsr     SpendFunds
        rts

@t3_side_drop3:
        pla
@t3_side_drop2:
        pla
        pla
        lda     #$E2
        sta     place_tile
        jsr     SpendFunds
        rts

@t3_updown_drop1:
        pla
@t3_updown:
        lda     #$E3
        sta     place_tile
        jsr     SpendFunds
        rts

@t2_side_drop3:
        pla
@t2_side_drop2:
        pla
        pla
        lda     #$E4
        sta     place_tile
        jsr     SpendFunds
        rts

@t2_updown_drop1:
        pla
@t2_updown:
        lda     #$E5
        sta     place_tile
        jsr     SpendFunds
        rts

; Carry set if tile A joins a tool-1 line from the left or right ($91-$9B, $B7, $BA, $E0, $EB)
Tool1JoinsSideways:
        cmp     #$91
        bcc     Tool1NoJoin
        cmp     #$9C
        bcc     Tool1DoesJoin
        cmp     #$B7
        beq     Tool1DoesJoin
        cmp     #$BA
        beq     Tool1DoesJoin
        cmp     #$E0
        beq     Tool1DoesJoin
        cmp     #$EB
        beq     Tool1DoesJoin
; shared tail of Tool1JoinsSideways/Tool1JoinsUpDown: clc, rts
Tool1NoJoin:
        clc
        rts

; shared tail of Tool1JoinsSideways/Tool1JoinsUpDown: sec, rts
Tool1DoesJoin:
        sec
        rts

; Carry set if tile A joins a tool-1 line from above or below ($91-$9B, $B8, $B9, $E1, $EC)
Tool1JoinsUpDown:
        cmp     #$91
        bcc     Tool1NoJoin
        cmp     #$9C
        bcc     Tool1DoesJoin
        cmp     #$B8
        beq     Tool1DoesJoin
        cmp     #$B9
        beq     Tool1DoesJoin
        cmp     #$E1
        beq     Tool1DoesJoin
        cmp     #$EC
        beq     Tool1DoesJoin
        bne     Tool1NoJoin
; Carry set if tile A joins a tool-3 line from the left or right ($9C-$A6, $B8, $BC, $E2)
Tool3JoinsSideways:
        cmp     #$9C
        bcc     Tool3NoJoin
        cmp     #$A7
        bcc     Tool3DoesJoin
        cmp     #$B8
        beq     Tool3DoesJoin
        cmp     #$BC
        beq     Tool3DoesJoin
        cmp     #$E2
        beq     Tool3DoesJoin
; shared tail of Tool3JoinsSideways/Tool3JoinsUpDown: clc, rts
Tool3NoJoin:
        clc
        rts

; shared tail of Tool3JoinsSideways/Tool3JoinsUpDown: sec, rts
Tool3DoesJoin:
        sec
        rts

; Carry set if tile A joins a tool-3 line from above or below ($9C-$A6, $B7, $BB, $E3)
Tool3JoinsUpDown:
        cmp     #$9C
        bcc     Tool3NoJoin
        cmp     #$A7
        bcc     Tool3DoesJoin
        cmp     #$B7
        beq     Tool3DoesJoin
        cmp     #$BB
        beq     Tool3DoesJoin
        cmp     #$E3
        beq     Tool3DoesJoin
        bne     Tool3NoJoin
; Carry set if tile A joins a tool-2 line from the left or right (below $90, $A7-$B1, $B9, $BB, $E4)
Tool2JoinsSideways:
        cmp     #$90
        bcc     Tool2DoesJoin
        cmp     #$A7
        bcc     Tool2NoJoin
        cmp     #$B2
        bcc     Tool2DoesJoin
        cmp     #$B9
        beq     Tool2DoesJoin
        cmp     #$BB
        beq     Tool2DoesJoin
        cmp     #$E4
        beq     Tool2DoesJoin
; shared tail of Tool2JoinsSideways/Tool2JoinsUpDown: clc, rts
Tool2NoJoin:
        clc
        rts

; shared tail of Tool2JoinsSideways/Tool2JoinsUpDown: sec, rts
Tool2DoesJoin:
        sec
        rts

; Carry set if tile A joins a tool-2 line from above or below (below $90, $A7-$B1, $BA, $BC, $E5)
Tool2JoinsUpDown:
        cmp     #$90
        bcc     Tool2DoesJoin
        cmp     #$A7
        bcc     Tool2NoJoin
        cmp     #$B2
        bcc     Tool2DoesJoin
        cmp     #$BA
        beq     Tool2DoesJoin
        cmp     #$BC
        beq     Tool2DoesJoin
        cmp     #$E5
        beq     Tool2DoesJoin
        bne     Tool2NoJoin
; Checks each footprint tile listed at ($C5) (offsets from ($C1), $80 ends) with CanBuildOver, then charges $34/$35 with SpendFunds; carry set if blocked or too dear. Skips all checks when $060A bit 4 is set
CheckBuildSite:
        lda     #$FF
        sta     place_tile
        lda     option_flags
        and     #$10
        beq     @check_tiles
        clc
        rts

@check_tiles:
        ldy     #$00
@next_tile:
        sty     tmp0
        lda     (footprint_ptr),y
        cmp     #$80
        beq     @all_clear
        tay
        lda     (cursor_map_ptr),y
        jsr     CanBuildOver
        ldy     tmp0
        iny
        bcc     @next_tile
@return:rts

@all_clear:
        jsr     SpendFunds
        bcs     @return
        rts

; A = map tile. Carry set if the selected tool ($B7) can't be placed over it; adds 1 to $34/$35 for tiles that need bulldozing (only allowed when $060A bit 0 is set)
CanBuildOver:
        pha
        lda     tool
        cmp     #$0D
        bne     @check_tile
        ldy     chosen_slot
        lda     building_slots,y
        cmp     #$05
        beq     @slot_type5
@check_tile:
        pla
        cmp     #$90
        bcc     @blocked
        cmp     #$90
        beq     @allowed
        pha
        lda     option_flags
        lsr     a
        bcc     @drop_blocked
        lda     tool
        cmp     #$0D
        bne     @restore_tile
        ldy     chosen_slot
        lda     building_slots,y
        cmp     #$0E
        beq     @slot_type_e
@restore_tile:
        pla
@check_range:
        ldy     tool
        cpy     #$04
        beq     @check_upper
        cmp     #$A7
        bcc     @blocked
        cmp     #$B2
        bcc     @tool2_tile
@check_upper:
        cmp     #$B4
        bcc     @below_b4
        beq     @bulldoze
        cmp     #$BE
        bcc     @blocked
        cmp     #$E0
        bcc     @bulldoze
        cmp     #$E7
        bcc     @blocked
        cmp     #$EB
        bcs     @blocked
@bulldoze:
        inc     tool_cost
        bne     @allowed
        inc     tool_cost+1
@allowed:
        clc
        rts

@below_b4:
        lda     tool
        cmp     #$04
        bne     @bulldoze
        beq     @blocked
@tool2_tile:
        lda     tool
        cmp     #$02
        bne     @bulldoze
        beq     @blocked
@drop_blocked:
        pla
@blocked:
        sec
        rts

@slot_type5:
        pla
        cmp     #$BD
        bcc     @slot_type5_other
        cmp     #$CE
        bcc     @slot_type5_ok
        cmp     #$FE
        bne     @slot_type5_other
@slot_type5_ok:
        clc
        rts

@slot_type5_other:
        jmp     @check_range

@slot_type_e:
        pla
        cmp     #$9C
        bcc     @slot_type_e_other
        cmp     #$A7
        bcs     @slot_type_e_other
        clc
        rts

@slot_type_e_other:
        jmp     @check_range

; Subtracts $34/$35 from funds; if that would go below 0, restores funds and sets carry. Free (carry clear) when $060A bit 4 is set
SpendFunds:
        lda     option_flags
        and     #$10
        bne     @paid
        sec
        lda     funds
        sbc     tool_cost
        sta     funds
        lda     funds+1
        sbc     tool_cost+1
        sta     funds+1
        lda     funds+2
        sbc     #$00
        sta     funds+2
        bcc     @too_dear
@paid:  clc
        rts

@too_dear:
        lda     funds
        adc     tool_cost
        sta     funds
        lda     funds+1
        adc     tool_cost+1
        sta     funds+1
        lda     funds+2
        adc     #$00
        sta     funds+2
        sec
        rts

; Run once by RunModeStep (bank $0F) while $0583 is 0: draws the packed screen at $8679, starts song 1, waits for A or Start on controller 1. A+B+Up+Left held on controller 2 calls EraseSaveAndReset
TitleScreen:
        lda     menu_state
        cmp     #$02
        beq     @frame_loop
        inc     menu_tmp
        dec     bankswitch_lock
        lda     #$FF
        sta     main_thread_busy
        jsr     RenderingOff
        jsr     HideAllSprites
        lda     #$08
        sta     MMC5_NT_MAPPING
        sta     nt_mapping_copy
        ldx     #$79
        ldy     #$86
        jsr     UnpackToVram
        jsr     WaitForNmi
        jsr     ResetScroll
        ldx     #$00
        stx     fixed_screen
        stx     menu_tmp
        stx     menu_state
        stx     start_type
        inx
        stx     music_request
        ldx     #$03
        stx     display_mode
        lda     #$07
        sta     bg_palette
        lda     #$03
        sta     palette_upload_request
        jsr     WaitForNmi
        lda     #$83
        jsr     LoadPalette
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     nt_mapping_copy
        lda     #$03
        sta     MMC5_CHR_BANK3
        sta     chr_bank_copy+3
        lda     #$90
        sta     ppuctrl_shadow
        lda     ppumask_shadow
        and     #$FC
        sta     ppumask_shadow
        inc     bankswitch_lock
        jsr     RenderingOn
        jsr     FadeIn
@frame_loop:
        jsr     WaitForNmi
        lda     pad2_held
        and     #$CA
        cmp     #$CA
        bne     @no_erase
        farcall EraseSaveAndReset, $00, $F3
@no_erase:
        jsr     RunTitleState
        bit     menu_state
        bmi     @done
        jsr     HideUnusedSprites
        jmp     @frame_loop

@done:  jsr     ClearNameBuffers
        jsr     HideAllSprites
        lda     #$00
        sta     MMC5_NT_MAPPING
        rts

; Jumps through the four title-screen handlers by $0142
RunTitleState:
        lda     menu_state
        jsr     JumpTableBigEndian
        .byte   $85,$4E,$85,$52,$85,$5F,$85,$DD
; Title state 0: moves on to state 1
TitleNextState:
        inc     menu_state
        rts

; Title state 1: on A or Start moves on and fades out
TitleWaitForPress:
        lda     pad1_pressed
        and     #$90
        beq     @no_press
        inc     menu_state
        jmp     FadeOut

@no_press:
        rts

; Title state 2: draws the start menu (one version with Load, one without, by $05A8), loads palettes, may start song 1, fades in
TitleDrawStartMenu:
        inc     menu_state
        dec     bankswitch_lock
        lda     #$01
        sta     main_thread_busy
        jsr     RenderingOff
        jsr     HideAllSprites
        lda     #$08
        sta     MMC5_NT_MAPPING
        sta     nt_mapping_copy
        lda     #$03
        sta     MMC5_CHR_BANK3
        sta     chr_bank_copy+3
        ldx     #$8F
        ldy     #$86
        lda     save_exists
        bne     @unpack
        ldx     #$84
        ldy     #$86
@unpack:jsr     UnpackToVram
        lda     save_exists
        bne     @type_ok
        lda     start_type
        bne     @type_ok
        ldx     #$03
        stx     start_type
@type_ok:
        jsr     DrawStartMenuCursor
        ldx     #$03
        stx     display_mode
        ldx     #$05
        stx     sprite_palette
        lda     #$07
        sta     bg_palette
        lda     #$83
        jsr     LoadPalette
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     nt_mapping_copy
        lda     current_song
        cmp     #$01
        beq     @skip_music
        cmp     #$02
        beq     @skip_music
        lda     #$01
        sta     music_request
@skip_music:
        lda     #$90
        sta     ppuctrl_shadow
        lda     ppumask_shadow
        and     #$FC
        sta     ppumask_shadow
        inc     bankswitch_lock
        jsr     RenderingOn
        jmp     FadeIn

; Title state 3: Up/Down moves start_type through the menu rows (skipping Load if no save); A or Start sets $0142 to $80 to finish
TitleStartMenu:
        lda     pad1_pressed
        and     #$90
        bne     @chosen
        lda     pad1_pressed
        and     #$0C
        beq     @draw_cursor
        lda     #$01
        sta     sfx_request
        ldx     start_type
        lda     StartTypeToRow,x
        tax
        lda     pad1_pressed
        and     #$0C
        beq     @draw_cursor
        cmp     #$08
        bne     @move_down
        lda     save_exists
        bne     @move_up
        dex
        bne     @set_type
        ldx     #$04
@move_up:
        dex
        bpl     @set_type
        ldx     #$03
        bne     @set_type
@move_down:
        inx
        cpx     #$04
        bcc     @set_type
        ldx     #$00
        lda     save_exists
        bne     @set_type
        inx
@set_type:
        lda     RowToStartType,x
        sta     start_type
        bpl     @draw_cursor
@chosen:lda     #$01
        sta     sfx_request
        jsr     DrawStartMenuCursor
        lda     #$80
        sta     menu_state
        rts

@draw_cursor:
        jsr     DrawStartMenuCursor
        rts

        .byte   $03,$04
; Menu row for each start_type
StartTypeToRow:
        .byte   $00,$02,$03,$01
; start_type for each menu row
RowToStartType:
        .byte   $00,$03,$01,$02
; Draws the sprite list at $8660 at the row for start_type (16 pixels higher when there is no save)
DrawStartMenuCursor:
        ldx     start_type
        lda     StartMenuCursorY,x
        ldx     save_exists
        bne     @have_y
        sec
        sbc     #$10
@have_y:sta     tmp2
        lda     #$00
        sta     tmp2+1
        sta     tmp4
        lda     #$60
        sta     tmp0
        lda     #$86
        sta     tmp0+1
        jmp     DrawSpriteList

        .byte   $00,$F4,$03,$20,$00,$F5,$03,$28
        .byte   $00,$F6,$03,$30,$08,$F7,$03,$20
        .byte   $08,$F8,$03,$28,$FF
; Cursor Y for each start_type
StartMenuCursorY:
        .byte   $68,$A8,$C8,$88,$00,$20,$04,$9A
        .byte   $86,$EB,$86,$7C,$88,$B3,$88,$00
        .byte   $20,$04,$9A,$86,$93,$87,$7C,$88
        .byte   $76,$89,$00,$20,$04,$9A,$86,$F6
        .byte   $87,$7C,$88,$B8,$89,$E4,$44,$FF
        .byte   $67,$02,$23,$FF,$01,$0E,$0F,$65
        .byte   $80,$03,$FF,$FF,$7A,$7B,$27,$FF
        .byte   $67,$12,$22,$FF,$62,$1D,$66,$90
        .byte   $02,$FF,$7C,$7D,$26,$FF,$6E,$21
        .byte   $69,$A0,$25,$FF,$6F,$30,$69,$B0
        .byte   $25,$FF,$6F,$40,$69,$C0,$25,$FF
        .byte   $6F,$50,$68,$D0,$26,$FF,$6F,$60
        .byte   $67,$E0,$28,$FF,$63,$71,$2F,$FF
        .byte   $62,$F5,$3B,$FF,$63,$8B,$3C,$FF
        .byte   $01,$9C,$9D,$25,$FF,$FF,$2F,$FF
        .byte   $00,$9E,$83,$00,$0D,$27,$FF,$00
        .byte   $04,$2A,$FF,$64,$00,$02,$FF,$9F
        .byte   $AB,$62,$BA,$00,$AA,$63,$AC,$64
        .byte   $CB,$8A,$00,$1A,$64,$09,$03,$FF
        .byte   $9F,$AA,$AC,$62,$BD,$66,$D9,$2C
        .byte   $FF,$65,$19,$00,$FF,$66,$E8,$01
        .byte   $9A,$9B,$8F,$00,$55,$65,$29,$03
        .byte   $FF,$FF,$21,$22,$30,$FF,$84,$00
        .byte   $1D,$65,$39,$03,$FF,$FF,$31,$32
        .byte   $24,$FF,$62,$28,$24,$FF,$00,$40
        .byte   $27,$FF,$65,$49,$03,$FF,$FF,$41
        .byte   $42,$84,$00,$1B,$62,$48,$24,$FF
        .byte   $01,$50,$51,$22,$FF,$62,$55,$00
        .byte   $FF,$65,$59,$00,$FF,$62,$50,$24
        .byte   $FF,$62,$58,$01,$FF,$FF,$64,$5D
        .byte   $00,$FF,$6C,$63,$64,$60,$00,$FF
        .byte   $64,$66,$01,$FF,$FF,$72,$6D,$7F
        .byte   $70,$7F,$80,$7F,$90,$7F,$A0,$7F
        .byte   $B0,$7F,$C0,$7F,$D0,$72,$E0,$23
        .byte   $FF,$03,$F7,$F8,$FF,$FF,$64,$FB
        .byte   $6D,$F0,$E4,$41,$FF,$FF,$E4,$6A
        .byte   $FF,$07,$8E,$AD,$AC,$C1,$AB,$C2
        .byte   $C1,$AF,$37,$FF,$07,$9E,$BD,$BC
        .byte   $D1,$BB,$D2,$D1,$BF,$E4,$54,$FF
        .byte   $63,$AA,$09,$AB,$FF,$AE,$AF,$C0
        .byte   $FF,$C1,$C2,$AB,$7B,$31,$FF,$63
        .byte   $BA,$09,$BB,$FF,$BE,$BF,$D0,$FF
        .byte   $D1,$D2,$BB,$8B,$3E,$FF,$00,$9B
        .byte   $E4,$31,$FF,$0E,$AA,$AF,$C9,$AF
        .byte   $C1,$AB,$FF,$AA,$C1,$AF,$8C,$AC
        .byte   $AD,$C2,$8D,$30,$FF,$0E,$BA,$BF
        .byte   $D9,$BF,$D1,$BB,$FF,$BA,$D1,$BF
        .byte   $9C,$BC,$BD,$D2,$9D,$E4,$E8,$FF
        .byte   $FF,$E4,$26,$FF,$01,$C3,$AF,$62
        .byte   $C4,$0B,$AF,$FF,$AA,$AC,$C7,$AF
        .byte   $C8,$FF,$C1,$C2,$AB,$7B,$2E,$FF
        .byte   $01,$D3,$BF,$62,$D4,$0B,$BF,$FF
        .byte   $BA,$BC,$D7,$BF,$D8,$FF,$D1,$D2
        .byte   $BB,$8B,$3E,$FF,$00,$9B,$E4,$32
        .byte   $FF,$07,$8E,$AD,$AC,$C1,$AB,$C2
        .byte   $C1,$AF,$37,$FF,$07,$9E,$BD,$BC
        .byte   $D1,$BB,$D2,$D1,$BF,$E4,$54,$FF
        .byte   $63,$AA,$04,$AB,$FF,$AE,$AF,$C0
        .byte   $93,$00,$33,$22,$FF,$63,$BA,$04
        .byte   $BB,$FF,$BE,$BF,$D0,$F0,$56,$00
        .byte   $53,$0E,$AA,$AF,$C9,$AF,$C1,$AB
        .byte   $FF,$AA,$C1,$AF,$8C,$AC,$AD,$C2
        .byte   $8D,$30,$FF,$0E,$BA,$BF,$D9,$BF
        .byte   $D1,$BB,$FF,$BA,$D1,$BF,$9C,$BC
        .byte   $BD,$D2,$9D,$E4,$A8,$FF,$FF,$E4
        .byte   $50,$14,$27,$54,$03,$14,$14,$94
        .byte   $94,$32,$14,$29,$54,$9F,$00,$5A
        .byte   $02,$54,$54,$54,$32,$14,$9F,$00
        .byte   $90,$F0,$2B,$00,$90,$33,$14,$9E
        .byte   $00,$F1,$08,$14,$14,$14,$14,$14
        .byte   $14,$14,$14,$14,$9F,$01,$18,$F0
        .byte   $21,$01,$18,$25,$14,$FF,$2F,$14
        .byte   $00,$D4,$83,$00,$0D,$27,$14,$00
        .byte   $D7,$2A,$14,$24,$D7,$00,$14,$2E
        .byte   $D4,$03,$14,$14,$14,$D7,$99,$00
        .byte   $22,$0D,$14,$14,$14,$14,$14,$14
        .byte   $14,$14,$14,$14,$14,$14,$14,$D7
        .byte   $94,$00,$29,$00,$D4,$8F,$00,$60
        .byte   $02,$14,$D6,$D6,$30,$14,$00,$D7
        .byte   $92,$00,$85,$00,$D6,$86,$00,$91
        .byte   $00,$97,$93,$00,$81,$00,$D7,$8A
        .byte   $00,$B6,$00,$D7,$85,$00,$26,$08
        .byte   $14,$D7,$D7,$D7,$D7,$D7,$D7,$14
        .byte   $D6,$8B,$00,$B1,$22,$D6,$02,$97
        .byte   $97,$14,$2B,$D7,$00,$97,$24,$D6
        .byte   $02,$14,$96,$96,$87,$00,$F8,$02
        .byte   $D7,$D7,$D7,$91,$01,$03,$07,$D6
        .byte   $96,$96,$D6,$D6,$D6,$D6,$D6,$91
        .byte   $01,$1D,$05,$D7,$D6,$D6,$D6,$96
        .byte   $96,$93,$01,$35,$22,$97,$9F,$01
        .byte   $4C,$F0,$29,$01,$4C,$01,$D6,$D6
        .byte   $9A,$01,$58,$2C,$D6,$83,$01,$69
        .byte   $2B,$97,$02,$96,$96,$96,$85,$01
        .byte   $36,$26,$96,$92,$01,$40,$01,$D6
        .byte   $D6,$8D,$01,$B5,$85,$00,$25,$01
        .byte   $14,$14,$92,$02,$0B,$E4,$41,$14
        .byte   $FF,$E4,$6A,$14,$00,$81,$26,$80
        .byte   $37,$14,$9F,$00,$6B,$E4,$3C,$14
        .byte   $85,$00,$6E,$83,$00,$70,$22,$80
        .byte   $00,$81,$31,$14,$9F,$00,$E8,$0C
        .byte   $14,$14,$14,$14,$14,$14,$14,$14
        .byte   $14,$14,$14,$14,$14,$9F,$01,$15
        .byte   $32,$14,$00,$80,$88,$00,$E8,$00
        .byte   $81,$94,$00,$F2,$9F,$01,$68,$E4
        .byte   $D7,$14,$FF,$E4,$26,$14,$25,$80
        .byte   $85,$00,$26,$83,$00,$26,$00,$81
        .byte   $9F,$00,$18,$3E,$14,$9F,$00,$57
        .byte   $33,$14,$00,$81,$26,$80,$37,$14
        .byte   $9F,$00,$AB,$E4,$3C,$14,$05,$80
        .byte   $80,$80,$80,$80,$14,$99,$00,$50
        .byte   $9F,$01,$28,$F0,$3F,$00,$6A,$89
        .byte   $00,$27,$00,$81,$94,$00,$54,$9F
        .byte   $01,$A8,$E4,$97,$14,$FF
; Sets $011A to 0, or to 7 after drawing the payments left when a loan is already out ($062F bit 6)
LoanScreenInit:
        lda     #$80
        sta     menu_counters
        lda     #$00
        bit     loan_flags
        bvc     @set_state
        lda     #$3F
        jsr     DrawLoanSprites
        jsr     DrawLoanPaymentsLeft
        lda     #$07
@set_state:
        sta     menu_substate
        lda     #$80
        sta     main_thread_busy
        rts

; Runs one loan-screen step; when $011A bit 7 is set, asks bank $09 for screen 2 and fades out
LoanScreenStep:
        jsr     RunLoanState
        bit     menu_substate
        bpl     @stay
        lda     #$40
        sta     menu_flags
        lda     #$02
        sta     menu_screen
        lda     #$10
        sta     menu_flags
        jmp     FadeOut

@stay:  rts

; Jumps through the 9 loan-screen handlers by $011A
RunLoanState:
        lda     menu_substate
        jsr     JumpTableBigEndian
        .byte   $8A,$4D,$8A,$4D,$8A,$56,$8A,$D9
        .byte   $8B,$17,$8B,$F7,$8B,$FF,$8C,$17
        .byte   $8C,$CF
; Loan states 0-1: sets the choice $011C to 0 and moves on
LoanClearChoice:
        lda     #$00
        sta     screen_item
        inc     menu_substate
        rts

; Loan state 2: draws the choice cursor; Left/Right toggle $011C, B picks no; A on yes sets $0632 to 21 and $058F/$0590 to 500
LoanAskYesNo:
        lda     #$A0
        ldy     screen_item
        beq     @have_cursor_x
        lda     #$D0
@have_cursor_x:
        sta     sprite_x
        lda     #$D9
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        bit     pad1_pressed
        bmi     @pressed_a
        bvc     @not_b
        lda     #$01
        sta     screen_item
        bne     @decline
@not_b: lda     pad1_pressed
        and     #$03
        beq     @done
        lda     screen_item
        eor     #$01
        sta     screen_item
        jmp     @done

@pressed_a:
        lda     screen_item
        bne     @decline
        lda     #$15
        sta     loan_payments_left
        lda     #$F4
        sta     loan_budget_value
        lda     #$01
        sta     loan_budget_value+1
        inc     menu_substate
        rts

@decline:
        lda     #$05
        sta     menu_substate
@done:  rts

; Copies the sprite list at (tmp0) (Y, tile, attr, X; $FF ends) to oam_buffer, adding tmp2 to Y and tmp4 to X and ORing tmp2+1 into the attributes
DrawSpriteList:
        ldx     oam_used
        ldy     #$00
@next_sprite:
        lda     (tmp0),y
        cmp     #$FF
        beq     @done
        clc
        adc     tmp2
        sta     oam_buffer,x
        inx
        iny
        lda     (tmp0),y
        sta     oam_buffer,x
        inx
        iny
        lda     (tmp0),y
        ora     tmp2+1
        sta     oam_buffer,x
        inx
        iny
        lda     (tmp0),y
        clc
        adc     tmp4
        sta     oam_buffer,x
        inx
        iny
        bne     @next_sprite
@done:  stx     oam_used
        rts

; Loan state 3: sets $062F bits 6 and 7, adds 10000 to funds and queues the first text
LoanGrant:
        lda     loan_flags
        ora     #$C0
        sta     loan_flags
        lda     funds
        clc
        adc     #$10
        sta     funds
        lda     funds+1
        adc     #$27
        sta     funds+1
        bcc     @no_carry
        inc     funds+2
@no_carry:
        lda     #$00
        sta     menu_tmp
        lda     #$58
        jsr     DrawLoanSprites
        inc     menu_substate
        lda     #$C8
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$FF
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

; Loan state 4: moves the sprites along LoanAnimY and queues more text at set frames
LoanAnimate:
        jsr     DrawLoanChoiceSprites
        inc     menu_tmp
        lda     menu_tmp
        lsr     a
        tax
        lda     LoanAnimY,x
        bmi     @anim_done
        jsr     DrawLoanSprites
        ldx     menu_tmp
        cpx     #$12
        beq     @frame_12
        cpx     #$22
        beq     @frame_22
        cpx     #$32
        beq     @frame_32
        cpx     #$42
        bne     @done
        lda     #$D3
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$0A
        sta     tmp2
        lda     #$8E
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@frame_32:
        lda     #$BD
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$F4
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@frame_12:
        lda     #$A7
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$DE
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@frame_22:
        lda     #$B2
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$E9
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@anim_done:
        lda     #$3F
        jsr     DrawLoanSprites
        inc     menu_substate
@done:  rts

; Draws the 8-sprite list at $8BB5 (choice 0) or $8BD6 (choice 1) by $011C
DrawLoanChoiceSprites:
        lda     #$00
        sta     tmp2
        sta     tmp4
        sta     tmp2+1
        lda     screen_item
        bne     @choice1
        lda     #$B5
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jmp     DrawSpriteList

@choice1:
        lda     #$D6
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jmp     DrawSpriteList

        .byte   $CF,$D0,$02,$88,$CF,$D1,$02,$90
        .byte   $CF,$D2,$02,$98,$CF,$D3,$02,$A0
        .byte   $D7,$D4,$02,$88,$D7,$D5,$02,$90
        .byte   $D7,$D6,$02,$98,$D7,$D7,$02,$A0
        .byte   $FF,$CF,$D8,$02,$B8,$CF,$D9,$02
        .byte   $C0,$CF,$DA,$02,$C8,$CF,$DB,$02
        .byte   $D0,$D7,$DC,$02,$B8,$D7,$DD,$02
        .byte   $C0,$D7,$DE,$02,$C8,$D7,$DF,$02
        .byte   $D0,$FF
; Loan state 5: starts a 64-frame wait in $011F
LoanDeclined:
        lda     #$40
        sta     menu_counters
        inc     menu_substate
; Loan state 6: counts $011F down, then sets $011A to $80 to leave
LoanWait:
        jsr     DrawLoanChoiceSprites
        lda     screen_item
        bne     @count_down
        lda     #$3F
        jsr     DrawLoanSprites
@count_down:
        dec     menu_counters
        bne     @done
        lda     #$80
        sta     menu_substate
@done:  rts

; Queues $0632 as two big digits at $26F6/$2716 and their ExRAM attributes, then moves on
DrawLoanPaymentsLeft:
        ldx     #$00
        lda     loan_payments_left
@tens_loop:
        cmp     #$0A
        bcc     @have_digits
        sbc     #$0A
        inx
        bne     @tens_loop
@have_digits:
        sta     tmp0
        stx     tmp0+1
        ldx     ppu_queue_write
        lda     #$F6
        sta     ppu_queue,x
        inx
        lda     #$26
        sta     ppu_queue,x
        inx
        lda     #$02
        sta     ppu_queue,x
        inx
        ldy     tmp0+1
        lda     BigDigitTop,y
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     BigDigitTop,y
        sta     ppu_queue,x
        inx
        lda     #$16
        sta     ppu_queue,x
        inx
        lda     #$27
        sta     ppu_queue,x
        inx
        lda     #$02
        sta     ppu_queue,x
        inx
        ldy     tmp0+1
        lda     BigDigitBottom,y
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     BigDigitBottom,y
        sta     ppu_queue,x
        inx
        stx     ppu_queue_write
        inc     menu_substate
        ldx     ram_queue_write
        lda     #$F6
        sta     ram_queue,x
        inx
        lda     #$5E
        sta     ram_queue,x
        inx
        lda     #$02
        sta     ram_queue,x
        inx
        lda     #$D8
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        lda     #$16
        sta     ram_queue,x
        inx
        lda     #$5F
        sta     ram_queue,x
        inx
        lda     #$02
        sta     ram_queue,x
        inx
        lda     #$D8
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        stx     ram_queue_write
        jmp     DrawLoanSpritesAtRest

; Top-half tile of each big digit
BigDigitTop:
        .byte   $CA,$CB,$CC,$CD,$CE,$CF,$EA,$EB
        .byte   $EC,$ED,$EE,$EF
; Bottom-half tile of each big digit
BigDigitBottom:
        .byte   $DA,$DB,$DC,$DD,$DE,$DF,$FA,$FB
        .byte   $FC,$FD,$FE,$FF
; Loan state 8: waits for A or B, then sets $011A to $80
LoanWaitForButton:
        lda     pad1_pressed
        and     #$C0
        bne     LoanExitState
; draws the loan sprites at Y offset $3F (where LoanAnimY ends); also the tail of DrawLoanPaymentsLeft
DrawLoanSpritesAtRest:
        lda     #$3F
        jmp     DrawLoanSprites

; sets $011A to $80 so LoanScreenStep leaves the loan screen
LoanExitState:
        lda     #$80
        sta     menu_substate
        rts

; Copies (tmp0) to ppu_queue and (tmp2) to ram_queue; a single 0 is data, two 0s end each list
QueuePpuAndRamData:
        ldy     #$00
        ldx     ppu_queue_write
@ppu_loop:
        lda     (tmp0),y
        bne     @ppu_store
        iny
        lda     (tmp0),y
        beq     @ppu_done
        dey
        lda     (tmp0),y
@ppu_store:
        sta     ppu_queue,x
        inx
        iny
        bne     @ppu_loop
@ppu_done:
        stx     ppu_queue_write
        ldy     #$00
        ldx     ram_queue_write
@ram_loop:
        lda     (tmp2),y
        bne     @ram_store
        iny
        lda     (tmp2),y
        beq     @ram_done
        dey
        lda     (tmp2),y
@ram_store:
        sta     ram_queue,x
        inx
        iny
        bne     @ram_loop
@ram_done:
        stx     ram_queue_write
        rts

; A = Y offset: draws the sprite lists at $8D5C and $8D75 (behind the background when A < $49), and LoanExtraSprites when A < $47
DrawLoanSprites:
        sta     tmp2
        ldx     #$00
        stx     tmp4
        cmp     #$49
        bcs     @set_attr
        ldx     #$20
@set_attr:
        stx     tmp2+1
        lda     #$5C
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        jsr     DrawSpriteList
        lda     #$00
        sta     tmp2+1
        lda     #$75
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        jsr     DrawSpriteList
        lda     tmp2
        cmp     #$47
        bcs     @done
        ldx     oam_used
        ldy     #$00
@extra_loop:
        lda     LoanExtraSprites,y
        sta     oam_buffer,x
        inx
        iny
        cpy     #$08
        bcc     @extra_loop
@done:  stx     oam_used
        rts

; Two sprites (Y, tile, attr, X)
LoanExtraSprites:
        .byte   $37,$F4,$00,$80,$37,$F5,$00,$88
        .byte   $F0,$FD,$23,$68,$F0,$FD,$03,$70
        .byte   $F0,$FD,$03,$78,$F0,$FD,$03,$80
        .byte   $F0,$FD,$03,$88,$F0,$FD,$23,$90
        .byte   $FF,$F8,$FB,$00,$78,$F8,$FC,$00
        .byte   $80,$FF
; Y offsets for DrawLoanSprites, one per two frames; $FF ends
LoanAnimY:
        .byte   $58,$59,$5A,$5B,$5C,$5D,$5E,$5F
        .byte   $5F,$5E,$5D,$5C,$5B,$5A,$59,$58
        .byte   $57,$56,$55,$54,$53,$52,$51,$50
        .byte   $4F,$4E,$4D,$4C,$4B,$4A,$49,$48
        .byte   $47,$46,$45,$44,$43,$42,$41,$40
        .byte   $FF,$4D,$25,$06,$DF,$DF,$C9,$CA
        .byte   $CB,$5A,$00,$00,$2D,$25,$06,$DF
        .byte   $B8,$B9,$BA,$BB,$DF,$00,$00,$0D
        .byte   $25,$06,$DF,$A8,$A9,$AA,$AB,$DF
        .byte   $00,$00,$0D,$25,$06,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$00,$00,$ED,$24,$06
        .byte   $35,$DF,$DF,$DF,$DF,$3A,$00,$00
        .byte   $4D,$5D,$06,$01,$01,$C8,$C8,$C8
        .byte   $08,$00,$00,$2D,$5D,$06,$01,$C8
        .byte   $C8,$C8,$C8,$01,$00,$00,$0D,$5D
        .byte   $06,$01,$C8,$C8,$C8,$C8,$01,$00
        .byte   $00,$0D,$5D,$06,$C8,$C8,$C8,$C8
        .byte   $C8,$C8,$00,$00,$ED,$5C,$06,$48
        .byte   $01,$01,$01,$01,$48,$00,$00
; Draws the start-year sprites and the year labels under the graph
GraphScreenInit:
        jsr     DrawStartYearSprites
        jmp     DrawGraphYearLabels

; Draws the start-year sprites; while $0116 bit 7 is set draws graph columns; A checks the cursor against the buttons, B leaves
GraphScreenStep:
        jsr     DrawStartYearSprites
        bit     menu_flags
        bmi     @drawing
        bit     pad1_pressed
        bvs     @pressed_b
        bpl     @done
        lda     #$20
        sta     sfx2_request
        jmp     GraphButtonPress

@drawing:
        jsr     WaitQueuesEmpty
        jmp     DrawNextGraphColumn

@pressed_b:
        lda     #$20
        sta     sfx2_request
        lda     #$40
        sta     menu_flags
@done:  rts

; Draws the graph's first year (GraphStartYear) as four digit sprites
DrawStartYearSprites:
        jsr     GraphStartYear
        lda     oam_used
        sta     tmp4+1
        lda     #$03
        sta     tmp4
        ldy     #$00
@next_byte:
        lda     StartYearSprites,y
        cmp     #$B0
        bne     @store
        ldx     tmp4
        clc
        adc     tmp0,x
        dec     tmp4
@store: ldx     tmp4+1
        sta     oam_buffer,x
        inc     tmp4+1
        iny
        cpy     #$10
        bcc     @next_byte
        ldx     tmp4+1
        stx     oam_used
        rts

; Four sprites; $B0 in the tile is replaced by $B0 + digit
StartYearSprites:
        .byte   $C7,$B0,$00,$3D,$C7,$B0,$00,$41
        .byte   $C7,$B0,$00,$45,$C7,$B0,$00,$49
; Works out which button the cursor ($BA,$BB) is on: 0-5 select a series ($0598, old one to $0599), 6-7 set the range $059A; then redraws via bank $06
GraphButtonPress:
        lda     cursor_x
        cmp     #$18
        bcc     @done
        cmp     #$28
        bcs     @done
        lda     cursor_y
        cmp     #$48
        bcc     @done
        cmp     #$A8
        bcc     @series_rows
        ldx     #$06
        cmp     #$B0
        bcc     @done
        cmp     #$B8
        bcc     @have_button
        cmp     #$C0
        bcc     @done
        cmp     #$C8
        bcs     @done
        inx
        bcc     @have_button
@series_rows:
        ldx     #$00
        sec
        sbc     #$48
        beq     @have_button
        dex
@find_series:
        inx
        sbc     #$10
        beq     @have_button
        bcs     @find_series
@have_button:
        cpx     #$06
        bcc     @pick_series
        txa
        sec
        sbc     #$06
        cmp     graph_range
        beq     @done
        lda     graph_range
        eor     #$01
        sta     graph_range
        lda     #$80
        sta     menu_flags
        farcall HighlightGraphRange, $F6, $F7
        jmp     DrawGraphYearLabels

@pick_series:
        cpx     graph_series
        beq     @done
        ldy     graph_series+1
        lda     graph_series
        sta     graph_series+1
        stx     graph_series
        lda     #$80
        sta     menu_flags
        farcall HighlightGraphButton, $F6, $F7
        lda     #$00
        sta     graph_column
@done:  rts

; Draws one bar of a selected series each frame (alternating the two in $0598/$0599); after 20 frames clears $0116
DrawNextGraphColumn:
        lda     graph_column
        and     #$01
        tax
        lda     graph_series,x
        bmi     @next_column
        jsr     GraphBarHeight
        pha
        lda     graph_column
        and     #$01
        tay
        ldx     graph_series,y
        jsr     GraphSeriesTiles
        pla
        jsr     QueueGraphBar
@next_column:
        inc     graph_column
        lda     graph_column
        cmp     #$14
        bcc     @done
        lda     #$00
        sta     menu_flags
        sta     graph_column
@done:  rts

; A = series. Returns in A the scaled value for column $059B/2 from graph_history_6000 (PRG RAM bank 0 seen at $6000); series 0-5 are the 10-year set, graph_range adds 60 for the 100-year set, shifted right 1-3 by the series' maximum (always 3 for series 4)
GraphBarHeight:
        tay
        lda     graph_column
        lsr     a
        sta     tmp2
        tya
        sta     tmp2+1
        ldx     graph_range
        beq     @have_range_offset
        ldx     #$3C
@have_range_offset:
        stx     tmp0+1
        asl     a
        sta     tmp0
        asl     a
        asl     a
        clc
        adc     tmp0
        adc     tmp0+1
        tay
        pha
        ldx     #$03
        lda     tmp2+1
        cmp     #$04
        beq     @have_shift
        lda     #$00
        sta     tmp0
        ldx     #$0A
@max_loop:
        lda     graph_history_6000,y
        cmp     tmp0
        bcc     @not_bigger
        sta     tmp0
@not_bigger:
        iny
        dex
        bne     @max_loop
        ldx     #$01
        lda     tmp0
        cmp     #$40
        bcc     @have_shift
        inx
        cmp     #$80
        bcc     @have_shift
        inx
@have_shift:
        pla
        clc
        adc     tmp2
        tay
        lda     graph_history_6000,y
@shift_loop:
        lsr     a
        dex
        bne     @shift_loop
        rts

; X = series, Y = height remainder: tmp2 = bar tile, tmp2+1 = ExRAM attribute
GraphSeriesTiles:
        sty     tmp0
        lda     GraphBarTiles,x
        clc
        adc     tmp0
        sta     tmp2
        lda     GraphBarAttrs,x
        sta     tmp2+1
        rts

; Base bar tile for each series
GraphBarTiles:
        .byte   $C8,$C8,$C8,$B8,$C8,$A8
; ExRAM attribute for each series
GraphBarAttrs:
        .byte   $81,$01,$41,$C1,$C1,$01
; A = height: queues one vertical column (blank, half tile, full tiles) and its attributes at column $059B; adds a marker row when series 4 is selected
QueueGraphBar:
        sta     tmp0
        lda     #$20
        sec
        sbc     tmp0
        lsr     a
        sta     tmp0+1
        ldx     ppu_queue_write
        lda     graph_column
        clc
        adc     #$08
        sta     tmp4
        sta     ppu_queue,x
        inx
        lda     #$25
        sta     ppu_queue,x
        inx
        lda     #$90
        sta     ppu_queue,x
        inx
        ldy     tmp0+1
        beq     @no_blank
        lda     #$DD
@blank_loop:
        sta     ppu_queue,x
        inx
        dey
        bne     @blank_loop
@no_blank:
        lda     tmp0
        lsr     a
        bcc     @even_height
        tay
        lda     tmp2
        clc
        adc     #$02
        sta     ppu_queue,x
        inx
        tya
        bne     @full_tiles
@even_height:
        beq     @tiles_done
        tay
@full_tiles:
        lda     tmp2
@full_loop:
        sta     ppu_queue,x
        inx
        dey
        bne     @full_loop
@tiles_done:
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     tmp4
        sta     ram_queue,x
        inx
        lda     #$5D
        sta     ram_queue,x
        inx
        lda     #$90
        sta     ram_queue,x
        inx
        ldy     tmp0+1
        beq     @no_blank_attrs
        lda     #$81
@blank_attr_loop:
        sta     ram_queue,x
        inx
        dey
        bne     @blank_attr_loop
@no_blank_attrs:
        lda     tmp0
        lsr     a
        bcc     @have_attr_count
        clc
        adc     #$01
@have_attr_count:
        beq     @attrs_done
        tay
        lda     tmp2+1
@attr_loop:
        sta     ram_queue,x
        inx
        dey
        bne     @attr_loop
@attrs_done:
        stx     ram_queue_write
        lda     graph_series
        cmp     #$04
        beq     @marker_row
        lda     graph_series+1
        cmp     #$04
        bne     @done
@marker_row:
        lda     tmp0+1
        cmp     #$09
        ldx     #$B7
        ldy     #$81
        bcs     @have_marker
        lda     tmp2
        clc
        adc     #$04
        tax
        ldy     tmp2+1
@have_marker:
        sty     tmp2+1
        stx     tmp2
        ldx     ppu_queue_write
        lda     tmp4
        sta     ppu_queue,x
        inx
        lda     #$26
        sta     ppu_queue,x
        inx
        lda     #$01
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     tmp4
        sta     ram_queue,x
        inx
        lda     #$5E
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        stx     ram_queue_write
@done:  rts

; Queues the 9 year labels under the graph (every 2 years, or 20 for the long range) and their attributes
DrawGraphYearLabels:
        jsr     GraphStartYear
        ldx     ppu_queue_write
        ldy     #$02
@header_loop:
        lda     GraphLabelHeader,y
        sta     ppu_queue,x
        inx
        dey
        bpl     @header_loop
        lda     #$09
        sta     tmp4
        lda     graph_range
        bne     @blank_pair
        lda     sim_year
        lsr     a
        bcc     @blank_pair
        lda     #$01
        ldy     #$00
        jsr     AddToDecimalDigit
        jmp     @year_pair

@blank_pair:
        lda     #$DD
        sta     ppu_queue,x
        inx
        sta     ppu_queue,x
        inx
        lda     #$02
        jsr     AddToGraphYear
        dec     tmp4
        beq     @tiles_done
@year_pair:
        lda     tmp0+1
        clc
        adc     #$B0
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     GraphYearOnesTiles,y
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @blank_pair
@tiles_done:
        stx     ppu_queue_write
        ldx     ram_queue_write
        ldy     #$02
@attr_header_loop:
        lda     GraphLabelAttrHeader,y
        sta     ram_queue,x
        inx
        dey
        bpl     @attr_header_loop
        lda     #$09
        sta     tmp4
        lda     graph_range
        bne     @blank_attr_pair
        lda     sim_year
        lsr     a
        bcs     @year_attr_pair
@blank_attr_pair:
        lda     #$81
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        dec     tmp4
        beq     @done
@year_attr_pair:
        lda     #$06
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     @blank_attr_pair
@done:  stx     ram_queue_write
        rts

; ram_queue header, stored backwards: $5F2A, 18 bytes
GraphLabelAttrHeader:
        .byte   $12,$5F,$2A
; ppu_queue header, stored backwards: $272A, 18 bytes
GraphLabelHeader:
        .byte   $12,$27,$2A
; Puts the decimal digits of sim_year - 10 (or - 100, ones digit cleared, when $059A is set) in tmp0 (ones) to tmp0+3
GraphStartYear:
        lda     #$0A
        ldx     graph_range
        beq     @have_span
        lda     #$64
@have_span:
        sta     tmp0
        lda     sim_year
        sec
        sbc     tmp0
        tay
        lda     sim_year+1
        sbc     #$00
        bcs     @not_negative
        lda     #$00
        tay
@not_negative:
        sta     tmp0+1
        sty     tmp0
        jsr     ToDecimal
        lda     graph_range
        beq     @done
        lda     #$00
        sta     tmp0
@done:  rts

; AddToDecimalDigit with Y = $059A (ones or tens)
AddToGraphYear:
        ldy     graph_range
; Adds A to the decimal digit tmp0+Y, carrying into the higher digits up to tmp0+3
AddToDecimalDigit:
        clc
        adc     tmp0,y
        cmp     #$0A
        bcc     @store_digit
        lda     #$00
        sta     tmp0,y
        lda     #$01
        iny
        cpy     #$04
        bcc     AddToDecimalDigit
        rts

@store_digit:
        sta     tmp0,y
        rts

; Tile for the ones digit of a year label, indexed by the digit
GraphYearOnesTiles:
        .byte   $BA,$DD,$BB,$DD,$BC,$DD,$BD,$DD
        .byte   $BE,$DD
; Turns the 24-bit tmp0-tmp2 (below 100000) into decimal digits: tmp0 = ones up to tmp0+4 = ten-thousands
ToDecimal:
        ldy     #$00
        sty     tmp2
        ldx     #$03
        ldy     #$00
        sty     tmp2+1
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp6+1
@next_power:
        ldy     #$00
@subtract_loop:
        lda     tmp0
        cmp     DecPowersLo,x
        lda     tmp0+1
        sbc     DecPowersMid,x
        lda     tmp2
        sbc     DecPowersHi,x
        bcc     @store_digit
        lda     tmp0
        sbc     DecPowersLo,x
        sta     tmp0
        lda     tmp0+1
        sbc     DecPowersMid,x
        sta     tmp0+1
        lda     tmp2
        sbc     DecPowersHi,x
        sta     tmp2
        iny
        bne     @subtract_loop
@store_digit:
        sty     tmp2,x
        dex
        bpl     @next_power
        ldx     #$00
@move_digits:
        lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     @move_digits
        rts

; Top bytes of the 24-bit powers 10, 100, ... 10000000 (ToDecimal uses the first 4)
DecPowersHi:
        .byte   $00,$00,$00,$00,$01,$0F,$98
; Middle bytes
DecPowersMid:
        .byte   $00,$00,$03,$27,$86,$42,$96
; Low bytes
DecPowersLo:
        .byte   $0A,$64,$E8,$10,$A0,$40,$80
; waits one frame, then falls into WaitQueuesEmpty's check again
WaitQueuesEmptyLoop:
        jsr     WaitForNmi
; Waits whole frames until ppu_queue and ram_queue are both empty
WaitQueuesEmpty:
        lda     ram_queue_write
        cmp     ram_queue_read
        bne     WaitQueuesEmptyLoop
        lda     ppu_queue_write
        cmp     ppu_queue_read
        bne     WaitQueuesEmptyLoop
        rts

; Budget screen, once a frame: D-pad moves the cursor; A changes a value, opens the loan screen (row $0A) or tries to leave (row $0B, also after about 15 s with no button held)
BudgetScreenStep:
        jsr     UpdateHoldCount
        lda     pad1_held
        bne     @button_held
        lda     budget_idle
        clc
        adc     #$01
        and     #$7F
        sta     budget_idle
        beq     @idle_tick
        jmp     @draw

@idle_tick:
        lda     budget_idle+1
        clc
        adc     #$01
        sta     budget_idle+1
        cmp     #$07
        bcc     @draw
        lda     #$80
        sta     pad1_held
        bne     @try_leave
@button_held:
        lda     #$00
        sta     budget_idle
        sta     budget_idle+1
        jsr     DrawIdleTimerSprites
        lda     pad1_repeat
        and     #$0F
        beq     @no_dpad
        jsr     MoveBudgetCursor
        jmp     @draw

@no_dpad:
        bit     pad1_repeat
        bpl     @draw
        lda     #$01
        sta     sfx_request
        lda     budget_cursor
        cmp     #$0A
        bcs     @row_a_or_b
        farcall ChangeBudgetItem, $F7, $F9
        rts

@row_a_or_b:
        bne     @try_leave
        bit     loan_flags
        bpl     @try_leave
        jsr     OpenLoanScreen
        rts

@try_leave:
        lda     #$00
        sta     budget_idle
        sta     budget_idle+1
        jsr     CompareBudgetTotals
        bcc     @draw
        lda     budget_from_map
        beq     @leave
        jsr     FadeOut
        lda     #$00
        sta     menu_screen
        sta     budget_due
        sta     budget_from_map
        lda     #$48
        sta     cursor_y
        lda     #$28
        sta     cursor_x
        lda     #$10
        sta     menu_flags
        rts

@leave: lda     #$00
        sta     budget_due
        lda     #$40
        sta     menu_flags
        rts

@draw:  jsr     SetBudgetCursor
        jsr     BlinkBudgetSprite
        jmp     DrawIdleTimerSprites

; Asks bank $09 for screen 6 (the loan screen) and fades out
OpenLoanScreen:
        lda     #$06
        sta     menu_screen
        lda     #$10
        sta     menu_flags
        jsr     FadeOut
        rts

; Carry set if the 3-byte $064D is at least the 3-byte $0647
CompareBudgetTotals:
        ldy     #$00
        ldx     #$03
        sec
@byte_loop:
        lda     budget_available,y
        sbc     budget_total,y
        iny
        dex
        bne     @byte_loop
        rts

; Copies the edited values $0585-$058E into tax_rate and $063F-$0646
StoreBudgetValues:
        lda     budget_values
        sta     tax_rate
        lda     budget_values+2
        sta     fire_payment
        lda     budget_values+3
        sta     fire_payment+1
        lda     budget_values+4
        sta     police_payment
        lda     budget_values+5
        sta     police_payment+1
        lda     budget_values+6
        sta     road_payment
        lda     budget_values+7
        sta     road_payment+1
        lda     budget_values+8
        sta     budget_row4_paid
        lda     budget_values+9
        sta     budget_row4_paid+1
        rts

; Moves $0584 with the D-pad (rows 0-9 in pairs, plus row $0A/$0B when $062F bit 7 is set); plays a sound
MoveBudgetCursor:
        bit     loan_flags
        bpl     @grid_move
        lda     pad1_repeat
        and     #$0C
        beq     @grid_move
        ldx     budget_cursor
        cmp     #$08
        bne     @loan_rows_down
        cpx     #$02
        bcc     @wrap_to_row_b
        cpx     #$0A
        bcc     @grid_move
        dec     budget_cursor
        rts

@wrap_to_row_b:
        lda     #$0B
        sta     budget_cursor
        rts

@loan_rows_down:
        cpx     #$08
        bcc     @grid_move
        beq     @to_row_a
        cpx     #$0B
        beq     @grid_move
        inc     budget_cursor
        rts

@to_row_a:
        lda     #$0A
        sta     budget_cursor
        rts

@grid_move:
        lda     pad1_repeat
        and     #$0F
        cmp     #$04
        and     #$05
        bcs     @vertical
        bne     @right
        lda     budget_cursor
        and     #$01
        beq     @done
        lda     #$FF
        bne     @add_step
@right: lda     budget_cursor
        and     #$01
        bne     @done
        lda     #$01
        bne     @add_step
@vertical:
        bne     @down
        lda     budget_cursor
        cmp     #$02
        bcs     @up_step
        and     #$01
        clc
        adc     #$0C
        sta     budget_cursor
@up_step:
        lda     #$FE
        bne     @add_step
@down:  lda     budget_cursor
        cmp     #$0A
        bcc     @down_step
        and     #$01
        clc
        adc     #$FE
        sta     budget_cursor
@down_step:
        lda     #$02
@add_step:
        clc
        adc     budget_cursor
        sta     budget_cursor
        ldx     #$40
        stx     sfx2_request
@done:  rts

; Sets the cursor ($BA,$BB) for $0584 from BudgetCursorY/X
SetBudgetCursor:
        bit     loan_flags
        bpl     @grid_pos
        lda     budget_cursor
        cmp     #$0A
        bcc     @grid_pos
        bne     @grid_pos
        lda     #$B8
        sta     cursor_y
        lda     #$D4
        sta     cursor_x
        rts

@grid_pos:
        ldx     #$00
        lda     budget_cursor
        lsr     a
        bcc     @have_side
        inx
@have_side:
        tay
        lda     BudgetCursorY,y
        sta     cursor_y
        lda     BudgetCursorX,x
        sta     cursor_x
        rts

; Cursor Y for each row ($0584/2)
BudgetCursorY:
        .byte   $3C,$6C,$74,$7C,$84,$D4,$00
; Cursor X for each side ($0584 bit 0)
BudgetCursorX:
        .byte   $AC,$B4
; Draws 4 sprites picked by $0597 (BudgetTimerSprites) and one by $0596 bits 4-5. The budget screen shows an hourglass marked 'waiting...'; it leaves by itself when budget_idle reaches 7
DrawIdleTimerSprites:
        ldx     #$10
        stx     tmp0
        ldx     oam_used
        lda     budget_idle+1
        asl     a
        asl     a
        asl     a
        asl     a
        tay
@timer_loop:
        lda     BudgetTimerSprites,y
        sta     oam_buffer,x
        iny
        inx
        dec     tmp0
        bne     @timer_loop
        lda     budget_idle+1
        cmp     #$06
        beq     @done
        lda     #$04
        sta     tmp0
        lda     budget_idle
        and     #$30
        lsr     a
        lsr     a
        tay
@tick_loop:
        lda     BudgetTickSprites,y
        sta     oam_buffer,x
        iny
        inx
        dec     tmp0
        bne     @tick_loop
@done:  stx     oam_used
        rts

; Seven 4-sprite groups, indexed by $0597
BudgetTimerSprites:
        .byte   $38,$B0,$02,$18,$38,$B0,$42,$1F
        .byte   $02,$FA,$02,$FA,$02,$FA,$42,$FA
        .byte   $38,$B1,$02,$18,$38,$B1,$42,$1F
        .byte   $42,$B2,$02,$18,$42,$B2,$42,$1F
        .byte   $38,$B3,$02,$18,$38,$B3,$42,$1F
        .byte   $42,$B4,$02,$18,$42,$B4,$42,$1F
        .byte   $38,$B5,$02,$18,$38,$B5,$42,$1F
        .byte   $42,$B6,$02,$18,$42,$B6,$42,$1F
        .byte   $38,$B7,$02,$18,$38,$B7,$42,$1F
        .byte   $42,$B8,$02,$18,$42,$B8,$42,$1F
        .byte   $38,$B9,$02,$18,$38,$B9,$42,$1F
        .byte   $42,$BA,$02,$18,$42,$BA,$42,$1F
        .byte   $02,$FA,$02,$FA,$02,$FA,$42,$FA
        .byte   $42,$BB,$02,$18,$42,$BB,$42,$1F
; Four single sprites, indexed by $0596 bits 4-5
BudgetTickSprites:
        .byte   $40,$BC,$02,$18,$41,$BC,$02,$18
        .byte   $42,$BC,$02,$18,$43,$BC,$02,$18
; While A is held counts its repeats in $0132 (up to $3F); clears it when A is up
UpdateHoldCount:
        lda     pad1_held
        bmi     @a_held
        lda     #$00
        sta     hold_count
        rts

@a_held:lda     pad1_repeat
        bpl     @done
        inc     hold_count
        lda     hold_count
        cmp     #$40
        bcc     @done
        dec     hold_count
@done:  rts

; When $062F is nonzero, cycles $011A through 48 frames and draws one of two sprite lists with a palette from BlinkPalettes
BlinkBudgetSprite:
        lda     loan_flags
        beq     @done
        lda     #$00
        sta     tmp2
        sta     tmp4
        inc     menu_substate
        lda     menu_substate
        cmp     #$30
        bcc     @phase_ok
        lda     #$00
@phase_ok:
        sta     menu_substate
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     BlinkPalettes,x
        sta     tmp2+1
        cpx     #$03
        beq     @other_list
        cpx     #$06
        beq     @other_list
        lda     #$B5
        sta     tmp0
        lda     #$94
        sta     tmp0+1
        jmp     DrawSpriteListCopy

@other_list:
        lda     #$BE
        sta     tmp0
        lda     #$94
        sta     tmp0+1
        jmp     DrawSpriteListCopy

@done:  rts

        .byte   $A0,$43,$00,$BB,$A0,$44,$00,$C3
        .byte   $FF,$A0,$41,$00,$BB,$A0,$42,$00
        .byte   $C3,$FF
; Attribute (palette) for each 8-frame phase
BlinkPalettes:
        .byte   $02,$02,$02,$00,$00,$02
; Draws the 4 corner sprites at $952D at X $0139, Y $0138. The red box on the Maps screen that marks the area the city view shows
DrawCornerSprites:
        lda     #$00
        sta     tmp2+1
        lda     map_frame_y
        sta     tmp2
        lda     map_frame_x
        sta     tmp4
        lda     #$2D
        sta     tmp0
        lda     #$95
        sta     tmp0+1
        jmp     DrawSpriteListCopy

; Draws the 12-sprite list at $953E at X $0139, Y $0138
DrawMarkerSprites:
        lda     map_frame_y
        sta     tmp2
        lda     map_frame_x
        sta     tmp4
        lda     #$00
        sta     tmp2+1
        lda     #$3E
        sta     tmp0
        lda     #$95
        sta     tmp0+1
; Same code as DrawSpriteList
DrawSpriteListCopy:
        ldy     #$00
        ldx     oam_used
@next_sprite:
        lda     (tmp0),y
        cmp     #$FF
        beq     @done
        clc
        adc     tmp2
        sta     oam_buffer,x
        inx
        iny
        lda     (tmp0),y
        sta     oam_buffer,x
        inx
        iny
        lda     (tmp0),y
        ora     tmp2+1
        sta     oam_buffer,x
        inx
        iny
        lda     (tmp0),y
        clc
        adc     tmp4
        sta     oam_buffer,x
        inx
        iny
        bne     @next_sprite
@done:  stx     oam_used
        rts

        .byte   $00,$04,$00,$00,$00,$05,$00,$2F
        .byte   $28,$06,$00,$00,$28,$07,$00,$2F
        .byte   $FF,$F0,$8B,$03,$14,$F0,$8C,$03
        .byte   $1C,$F8,$8D,$03,$18,$38,$8B,$83
        .byte   $14,$38,$8C,$83,$1C,$30,$8D,$83
        .byte   $18,$10,$8F,$03,$3F,$18,$9F,$03
        .byte   $3F,$14,$8E,$03,$37,$10,$8F,$43
        .byte   $F0,$18,$9F,$43,$F0,$14,$8E,$43
        .byte   $F8,$FF
; On screen $0A only: for each record (id, 16-bit value) at $061A, up to 7, draws the id's text and value in a row, flushing the queues as it goes
DrawValueList:
        lda     menu_screen
        cmp     #$0A
        bne     @done
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$48
        sta     menu_counters
        lda     #$00
        sta     menu_counters+1
        sta     log_row_addr_index
        sta     log_row
@next_record:
        ldx     menu_counters+1
        cpx     #$15
        bcs     @list_done
        lda     event_log,x
        beq     @list_done
        inc     menu_counters+1
        tax
        dex
        lda     log_row
        clc
        adc     #$06
        farcall DrawTextItem, $F7, $F9
        farcall DrawNextLogYear, $F7, $F9
        jsr     FlushQueuesNow
        ldx     ppu_queue_write
        ldy     log_row_addr_index
        lda     ValueListRows,y
        sta     ppu_queue,x
        inx
        iny
        lda     ValueListRows,y
        sta     ppu_queue,x
        inx
        iny
        lda     #$01
        sta     ppu_queue,x
        inx
        lda     #$3A
        sta     ppu_queue,x
        inx
        stx     ppu_queue_write
        sty     log_row_addr_index
        inc     menu_counters
        inc     log_row
        bne     @next_record
@list_done:
        inc     menu_screen
        jsr     FlushQueuesNow
        lda     #$01
        sta     MMC5_EXRAM_MODE
@done:  rts

; ppu_queue address (low, high) of each of the 7 rows; the last 8 bytes are not read
ValueListRows:
        .byte   $C8,$24,$28,$25,$88,$25,$E8,$25
        .byte   $48,$26,$A8,$26,$08,$27,$00,$06
        .byte   $07,$08,$09,$0A,$0B,$0C
; Empties the five 11-byte name strings at $05B4 (length byte 1, rest $7C) and clears $06DE
ClearNameBuffers:
        ldy     #$0A
        lda     #$7C
@fill_loop:
        sta     name_strings,y
        sta     name_strings+11,y
        sta     name_strings+22,y
        sta     name_strings+33,y
        sta     name_strings+44,y
        dey
        bne     @fill_loop
        ldy     #$01
        sty     name_strings
        sty     name_strings+11
        sty     name_strings+22
        sty     name_strings+33
        sty     name_strings+44
        dey
        sty     name_entry_index
        rts

; Puts the cursor ($BA,$BB) on the current choice ($012E,y) of the group for menu item $0113
SetOptionCursor:
        ldy     menu_item
        lda     OptionGroupOfItem,y
        tay
        lda     layer_options,y
        sta     tmp0
        tya
        asl     a
        asl     a
        clc
        adc     tmp0
        tax
        lda     OptionCursorY,x
        sta     cursor_y
        lda     OptionCursorX,x
        sta     cursor_x
        rts

; Four X positions per group
OptionCursorX:
        .byte   $60,$90,$60,$90,$60,$98,$60,$98
        .byte   $60,$90,$60,$90
; Four Y positions per group
OptionCursorY:
        .byte   $50,$50,$78,$78,$80,$80,$80,$80
        .byte   $B8,$B8,$B8,$B8
; Group for each menu item; $FF = none
OptionGroupOfItem:
        .byte   $00,$FF,$01,$FF,$FF,$FF,$FF,$FF
        .byte   $02
; Copies the 8 sprites in FixedSprites to oam_buffer at $60
DrawFixedSprites:
        ldy     #$00
        ldx     #$60
@copy_loop:
        lda     FixedSprites,y
        sta     oam_buffer,x
        inx
        iny
        cpy     #$20
        bcc     @copy_loop
        stx     oam_used
        rts

; 8 sprites in a row (tiles $90-$94, $A0-$A2)
FixedSprites:
        .byte   $80,$90,$00,$40,$80,$91,$00,$48
        .byte   $80,$92,$00,$50,$80,$93,$00,$58
        .byte   $80,$94,$00,$60,$80,$A0,$00,$68
        .byte   $80,$A1,$00,$70,$80,$A2,$00,$78
; A = tile: stores it in one of 6 sprites picked by the lowest set bit of $015E (bit 7 picks the second three). The red up/down arrows beside the budget values you can change
SetDigitArrowTile:
        pha
        ldy     #$FF
        bit     digit_roll_flags
        bpl     @have_base
        ldy     #$02
@have_base:
        lda     digit_roll_flags
@find_bit:
        lsr     a
        iny
        bcc     @find_bit
        lda     DigitArrowSlots,y
        tax
        pla
        sta     oam_buffer,x
        rts

; oam_buffer offsets of those sprites' tile bytes
DigitArrowSlots:
        .byte   $1D,$21,$25,$11,$15,$19
; Queues sim_year as two rows of 4 digits (font depends on screen 2 or not) and their ExRAM attributes
DrawYear:
        lda     sim_year
        sta     tmp0
        lda     sim_year+1
        sta     tmp0+1
        jsr     ToDecimalCopy
        ldx     ppu_queue_write
        lda     menu_screen
        and     #$FE
        cmp     #$04
        bne     @not_screen2
        lda     #$A1
        sta     tmp4
        lda     #$67
        jsr     QueueYearDigits
        lda     #$B1
        sta     tmp4
        lda     #$87
        jsr     QueueYearDigits
        stx     ppu_queue_write
        lda     #$74
        sta     tmp2
        lda     #$97
        sta     tmp2+1
        jsr     QueueRamData
        rts

@not_screen2:
        lda     #$00
        sta     tmp4
        lda     #$66
        jsr     QueueYearDigitsMapped
        lda     #$40
        sta     tmp4
        lda     #$86
        jsr     QueueYearDigitsMapped
        stx     ppu_queue_write
        lda     #$45
        sta     tmp2
        lda     #$97
        sta     tmp2+1
        jsr     QueueRamData
        rts

; Queues tmp0+3..tmp0 at $24xx (A = low byte) as tile digit+$1B (digits 5-9 + $51) + tmp4
QueueYearDigitsMapped:
        sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     #$04
        sta     ppu_queue,x
        inx
        ldy     #$03
@digit_loop:
        lda     tmp0,y
        clc
        adc     #$1B
        cmp     #$20
        bcc     @add_base
        lda     tmp0,y
        clc
        adc     #$36
@add_base:
        adc     tmp4
        sta     ppu_queue,x
        inx
        dey
        bpl     @digit_loop
        rts

        .byte   $66,$5C,$04,$98,$98,$98,$98,$86
        .byte   $5C,$04,$98,$98,$98,$98,$00
; Queues tmp0+3..tmp0 at $24xx (A = low byte) as tile digit + tmp4
QueueYearDigits:
        sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     #$04
        sta     ppu_queue,x
        inx
        ldy     #$03
@digit_loop:
        lda     tmp0,y
        clc
        adc     tmp4
        sta     ppu_queue,x
        inx
        dey
        bpl     @digit_loop
        rts

        .byte   $67,$5C,$04,$4B,$4B,$4B,$4B,$87
        .byte   $5C,$04,$4B,$4B,$4B,$4B,$00
; Copies the 0-terminated bytes at (tmp2) to ram_queue
QueueRamData:
        ldx     ram_queue_write
        ldy     #$00
@copy_loop:
        lda     (tmp2),y
        beq     @done
        sta     ram_queue,x
        inx
        iny
        bne     @copy_loop
@done:  stx     ram_queue_write
        rts

; Same code as ToDecimal
ToDecimalCopy:
        ldy     #$00
        sty     tmp2
        ldx     #$03
        ldy     #$00
        sty     tmp2+1
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp6+1
@next_power:
        ldy     #$00
@subtract_loop:
        lda     tmp0
        cmp     DecPowersLoCopy,x
        lda     tmp0+1
        sbc     DecPowersMidCopy,x
        lda     tmp2
        sbc     DecPowersHiCopy,x
        bcc     @store_digit
        lda     tmp0
        sbc     DecPowersLoCopy,x
        sta     tmp0
        lda     tmp0+1
        sbc     DecPowersMidCopy,x
        sta     tmp0+1
        lda     tmp2
        sbc     DecPowersHiCopy,x
        sta     tmp2
        iny
        bne     @subtract_loop
@store_digit:
        sty     tmp2,x
        dex
        bpl     @next_power
        ldx     #$00
@move_digits:
        lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     @move_digits
        rts

; Same bytes as DecPowersHi
DecPowersHiCopy:
        .byte   $00,$00,$00,$00,$01,$0F,$98
; Same bytes as DecPowersMid
DecPowersMidCopy:
        .byte   $00,$00,$03,$27,$86,$42,$96
; Same bytes as DecPowersLo
DecPowersLoCopy:
        .byte   $0A,$64,$E8,$10,$A0,$40,$80
; Writes $FA to the first 16 bytes of oam_buffer
HideFirstFourSprites:
        ldx     #$0F
        lda     #$FA
@loop:  sta     oam_buffer,x
        dex
        bpl     @loop
        rts

; Not code or referenced data: mostly $FF with stray bits, like unerased EPROM
Bank07Leftover:
        .byte   $FF,$FF,$FF,$F7,$BF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$7F,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$BF,$FF,$FF,$EF
        .byte   $DF,$FF,$FF,$FF,$FF,$02,$00,$24
        .byte   $02,$00,$00,$00,$04,$00,$00,$00
        .byte   $01,$00,$00,$00,$20,$00,$00,$00
        .byte   $04,$00,$02,$0C,$00,$00,$00,$44
        .byte   $C9,$40,$00,$A1,$1C,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FE,$FF,$FD,$FF,$FF
        .byte   $FF,$FF,$FF,$FB,$FF,$FF,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $EF,$FF,$FF,$FF,$FF,$00,$88,$01
        .byte   $00,$00,$00,$10,$00,$00,$00,$11
        .byte   $80,$00,$00,$00,$00,$00,$04,$11
        .byte   $00,$00,$00,$48,$A0,$00,$00,$81
        .byte   $08,$00,$10,$90,$78,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$DD,$FF,$FF,$FF,$FF
        .byte   $EF,$FF,$FF,$DF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$BF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$02
        .byte   $10,$00,$00,$80,$81,$00,$00,$00
        .byte   $80,$00,$00,$10,$00,$00,$00,$00
        .byte   $00,$00,$00,$13,$09,$00,$00,$41
        .byte   $09,$80,$00,$93,$00,$FF,$FF,$FF
        .byte   $7F,$FF,$FF,$DF,$FF,$FE,$FF,$FF
        .byte   $FF,$BF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$02,$00,$20
        .byte   $01,$00,$00,$00,$01,$00,$00,$20
        .byte   $00,$00,$00,$00,$00,$04,$40,$14
        .byte   $00,$10,$40,$0C,$08,$00,$10,$08
        .byte   $40,$00,$01,$11,$18,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$7B,$BF,$FF,$FF,$FF
        .byte   $BF,$FE,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $00,$00,$00,$80,$01,$00,$00,$02
        .byte   $04,$00,$00,$00,$20,$00,$00,$10
        .byte   $00,$08,$02,$00,$2D,$80,$00,$A1
        .byte   $C2,$02,$00,$91,$24,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $EF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $E6,$FF,$FF,$FF,$FF,$FF,$FF,$EF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$24
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $01,$00,$00,$00,$00,$00,$00,$95
        .byte   $00,$00,$00,$00,$08,$00,$00,$00
        .byte   $09,$02,$00,$00,$18,$FF,$FF,$FF
        .byte   $F7,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FB,$BE,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$02,$00,$01
        .byte   $40,$00,$00,$00,$04,$00,$00,$50
        .byte   $00,$00,$00,$01,$20,$00,$80,$11
        .byte   $00,$00,$00,$48,$00,$00,$00,$20
        .byte   $52,$00,$00,$00,$70,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$F7,$BF,$FF,$FF,$F7
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$01
        .byte   $40,$10,$00,$00,$03,$00,$00,$00
        .byte   $08,$00,$00,$00,$28,$02,$00,$84
        .byte   $04,$00,$08,$98,$84,$00,$00,$68
        .byte   $00,$00,$00,$83,$3C,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$EF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$F1,$FF,$FF,$FF,$F5
        .byte   $FD,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$22
        .byte   $02,$00,$00,$00,$00,$00,$00,$00
        .byte   $80,$00,$00,$10,$20,$80,$00,$14
        .byte   $04,$20,$02,$C8,$A8,$00,$00,$01
        .byte   $00,$00,$00,$20,$3C,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$DF,$FF,$BF,$7F
        .byte   $FF,$FF,$FF,$FF,$FB,$FF,$FF,$F7
        .byte   $FF,$FF,$FE,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $10,$00,$20,$50,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $20,$00,$80,$41,$09,$00,$00,$01
        .byte   $08,$00,$00,$82,$40,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$EF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$7F,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$02
        .byte   $00,$00,$00,$80,$01,$00,$00,$40
        .byte   $04,$00,$00,$50,$00,$00,$00,$00
        .byte   $00,$00,$44,$44,$05,$00,$00,$81
        .byte   $01,$08,$01,$81,$68,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$DF,$CF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FB,$7F,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$DF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $00,$00,$00,$80,$08,$00,$00,$00
        .byte   $00,$00,$00,$10,$00,$00,$80,$00
        .byte   $00,$40,$00,$10,$A0,$00,$00,$29
        .byte   $42,$80,$00,$31,$60,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$F7,$FF,$FF,$FF,$FF
        .byte   $EF,$FF,$FF,$FF,$3E,$FF,$FF,$FF
        .byte   $BE,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$02,$10,$00
        .byte   $00,$00,$00,$00,$00,$28,$10,$80
        .byte   $04,$00,$00,$00,$08,$00,$00,$40
        .byte   $00,$00,$00,$02,$21,$FF,$FF,$FF
        .byte   $FB,$FF,$FF,$F7,$FF,$FF,$FF,$77
        .byte   $FF,$FF,$FF,$DF,$FF,$FF,$FF,$FF
        .byte   $BF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$80,$10,$02
        .byte   $00,$00,$00,$00,$00,$00,$00,$41
        .byte   $00,$00,$00,$10,$20,$40,$00,$04
        .byte   $40,$00,$00,$00,$80,$00,$00,$2C
        .byte   $02,$08,$00,$83,$7C,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$D5,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$BF,$FD,$FF,$DF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$05
        .byte   $00,$00,$00,$00,$00,$00,$41,$00
        .byte   $00,$00,$00,$40,$00,$00,$00,$00
        .byte   $00,$00,$00,$48,$00,$00,$00,$64
        .byte   $40,$40,$01,$00,$04,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FB,$FF,$FF,$FF,$FF,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$20,$01,$67
        .byte   $13,$00,$00,$91,$8D,$00,$00,$42
        .byte   $CF,$00,$10,$53,$3A,$00,$00,$94
        .byte   $24,$00,$00,$DF,$ED,$00,$00,$E5
        .byte   $EB,$00,$00,$BB,$04,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FB,$FF,$FF,$FF,$EF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $80,$01,$60,$00,$80,$00,$00,$00
        .byte   $00,$00,$00,$00,$04,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$80,$00
        .byte   $02,$00,$04,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$BF,$BB
        .byte   $DF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $DF,$FF,$FF,$FF,$FF,$00,$20,$00
        .byte   $00,$40,$00,$00,$34,$80,$00,$00
        .byte   $42,$20,$00,$00,$02,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$01,$01,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FE,$DF,$F6,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$80,$00,$40
        .byte   $00,$00,$00,$00,$01,$00,$00,$80
        .byte   $22,$08,$00,$40,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FD
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$14,$00
        .byte   $00,$10,$00,$00,$20,$00,$40,$00
        .byte   $00,$01,$00,$00,$00,$80,$00,$00
        .byte   $00,$00,$00,$00,$00,$80,$00,$00
        .byte   $20,$00,$40,$40,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $BF,$FD,$FF,$FF,$F7,$FF,$FF,$BF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$01,$00
        .byte   $00,$00,$00,$20,$00,$00,$00,$40
        .byte   $00,$00,$00,$20,$00,$00,$00,$00
        .byte   $00,$40,$00,$00,$00,$00,$00,$00
        .byte   $00,$08,$00,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FD,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$7A,$F7,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$10,$00
        .byte   $10,$00,$08,$00,$00,$40,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$10
        .byte   $00,$00,$00,$04,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $DF,$FF,$FF,$FF,$FF,$FB,$FF,$FD
        .byte   $FD,$FF,$DF,$FF,$FF,$EF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $14,$00,$10,$04,$00,$00,$20,$05
        .byte   $60,$00,$00,$28,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$40,$80,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $AD,$FF,$FF,$FF,$DF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$50,$00,$00
        .byte   $04,$00,$08,$00,$02,$10,$00,$82
        .byte   $00,$60,$80,$00,$08,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$40,$00,$02
        .byte   $00,$00,$04,$08,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$BF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$00,$21
        .byte   $00,$00,$00,$00,$00,$00,$24,$00
        .byte   $00,$20,$00,$00,$00,$00,$00,$00
        .byte   $00,$10,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$20,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FB,$FB,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$01,$08,$01
        .byte   $08,$60,$01,$08,$00,$00,$00,$00
        .byte   $48,$00,$00,$00,$02,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$08
        .byte   $08,$00,$40,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$BF,$FF,$FF,$FF,$FF,$FF,$BF
        .byte   $FE,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$02,$05,$00
        .byte   $00,$00,$10,$00,$20,$00,$00,$00
        .byte   $00,$00,$00,$88,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$08,$00,$00
        .byte   $10,$00,$00,$20,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$BF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FB
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$08,$00
        .byte   $88,$08,$81,$00,$02,$50,$10,$04
        .byte   $08,$80,$00,$20,$10,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$EF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$02,$00
        .byte   $00,$00,$00,$00,$00,$02,$00,$04
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$DF,$FF,$FF,$FF,$FF,$EF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$24,$00,$08
        .byte   $04,$00,$00,$00,$00,$01,$00,$00
        .byte   $00,$00,$14,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$40,$00,$00
        .byte   $00,$00,$04,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$7F,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$00,$08,$01
        .byte   $00,$40,$00,$00,$01,$00,$40,$00
        .byte   $48,$00,$00,$20,$00,$00,$80,$00
        .byte   $00,$00,$00,$00,$00,$00,$20,$00
        .byte   $00,$00,$00,$00,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FB,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$02,$00,$62
        .byte   $3E,$00,$00,$BF,$8F,$00,$01,$26
        .byte   $BF,$00,$00,$2A,$55,$00,$00,$58
        .byte   $36,$00,$00,$6A,$0B,$00,$00,$64
        .byte   $E9,$00,$00,$F3,$40
