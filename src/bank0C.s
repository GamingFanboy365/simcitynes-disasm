; PRG bank $0C (8 KiB). Main thread: mode dispatch, windows, map view, screen updates.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export MainModeStep, MainModeLoop, ModeHandlers, FinishModeStep
.export JumpTableInline, ModeDrawTopPanel, ModeScrollMap, ModeEnterScroll
.export ModeSelectIcon, IsToolDisabled, ToolDisableByte, ToolDisableMask
.export ModeUseTool, UseToolRefused, UseToolDone, UseToolZero
.export RememberCursorTile, ModeRedrawMapRect, ModeRecolorToolbar
.export ModeSimHandshake, ModeTool0BWindow, ModeMenuWindow, ModeShowBanner
.export RunBannerScreen, ModeDemandMeter, ModeDrawDate, ModeAnimateView
.export ModeDrawFunds, ModeBank09Screen, ModeDrawPopulation
.export ModeTool0CWindow, ModeDrawBottomText, ModeIdle, ChooseMode
.export StoreMode, DrawLeftPanel, QueueLeftPanel, HideLeftPanel
.export QueueHideLeftPanel, DrawTopPanel, HideTopPanel, QueueMapOverTopPanel
.export QueueMapRowOverTopPanel, TopPanelAddress, QueueTopPanelTiles
.export QueueTopPanelExram, LeftPanelAddress, QueueLeftPanelTiles
.export QueueLeftPanelExram, QueueMapOverLeftPanel
.export QueueMapColumnOverLeftPanel, DrawToolLabel, Tool0DLabels
.export ToolLabelAddress, QueueToolLabelTiles, QueueToolLabelExram
.export ChooseTool0CVariant, OpenTool0CWindow, ChooseTool0BVariant
.export OpenTool0BWindow, UnusedWindowPosition, UnusedQueueBoxTiles
.export UnusedQueueBoxExram, UnusedBoxTiles, RunMenuWindow
.export SetMenuCursorBounds, MoveMenuCursor, DragWindowOutline
.export StartWindowDrag, WindowCornerTiles, DropWindow, PickMenuItem
.export CityClassSongs, MenuToggleBits, MenuItemCounts, MenuItemBoxesLo
.export MenuItemBoxesHi, DrawMenuMarks, SpeedMarkX, SpeedMarkY, Menu1MarkX
.export Menu1MarkY, Menu2MarkX, Menu2MarkY, OpenWindow, OpenWindowStep
.export CloseWindow, CloseWindowStep, MapBank02, RestoreBankA000
.export LoadWindowShape, CopyWindowLine, WindowRowAddress
.export WindowRowAddressFixed, WindowColumnAddress, WindowColumnAddressFixed
.export RequestWindowSave, QueueWindowRowTiles, QueueWindowColumnTiles
.export QueueWindowRowExram, QueueWindowColumnExram, QueueSavedRowTiles
.export QueueSavedColumnTiles, QueueSavedRowExram, QueueSavedColumnExram
.export DrawDemandMeter, BuildDemandColumn1, BuildDemandColumn2
.export BuildDemandColumn3, BuildDemandColumn, DemandMeterAddress
.export QueueDemandMeter, RecolorToolbar, NextToolStateBits
.export RecolorToolIconNormal, RecolorToolIconAlt, RecolorToolIconDisabled
.export ToolIconExramAddress, TimesFourToY, QueueToolIconExram
.export QueueTwoIconBytes, QueueOneIconByte, RedrawMapRectRow
.export UnusedCancelMapRedraw, QueuesBusy, ClipMapRect, UnusedSecRts
.export MapRectRowAddress, QueueMapRowHeaders, QueueCellGfx, NextMapRectCell
.export GetCellGfx, LookupPartAnchorTile, PartAnchorOffsets, LookupTileGfx
.export NextMapRectRow, FinishMapRect, AutoCenterOnEvent, CenterViewOnEvent
.export InitMapScreen, LoadMonthPalette, MonthPalettes

; Labels other banks may use (they are auto-imported there).

.segment "BANK0C"

; Far-called by RunModeStep: runs the handler for the current mode ($38)
MainModeStep:
        jsr     InitMapScreen
; Loop top of MainModeStep (FinishModeStep jumps back here): while $0583 is 2, waits for NMI, picks a mode with ChooseMode and runs its handler; returns when $0583 changes
MainModeLoop:
        lda     game_phase
        cmp     #$02
        beq     @in_city_mode
        rts

@in_city_mode:
        jsr     WaitForNmi
        jsr     ChooseMode
        lda     movers_active
        and     #$01
        beq     @run_mode
        jsr     CallB906Every256Frames
@run_mode:
        lda     main_mode
        jsr     JumpTableInline
; 24 handler addresses, used by JumpTableInline; some are in bank $0D
ModeHandlers:
        .byte   $C5,$80,$00,$A0,$E0,$80,$56,$82
        .byte   $33,$84,$39,$84,$3F,$84,$5D,$82
        .byte   $1E,$83,$1C,$A0,$75,$84,$85,$84
        .byte   $3B,$85,$4B,$85,$5F,$85,$85,$85
        .byte   $98,$85,$CB,$85,$DF,$85,$09,$85
        .byte   $2B,$A0,$58,$A0,$EF,$85,$03,$86
; Mode handlers end by jumping here
FinishModeStep:
        jsr     MoveCursorWithPad
        jsr     HideUnusedSprites
        jsr     AutoCenterOnEvent
        farcall UpdateToolStates, $F7, $F3
        lda     ppu_queue_read
        sec
        sbc     ppu_queue_write
        sta     tmp0
        lda     ram_queue_read
        sec
        sbc     ram_queue_write
        sta     tmp0+1
        lda     panels_shown
        eor     #$03
        ora     tmp0
        ora     tmp0+1
        ora     top_panel_request
        ora     left_panel_request
        ora     spare_request
        ora     toolbar_recolor
        ora     tool_label_request
        ora     demand_meter_request
        ora     date_redraw
        ora     population_redraw
        ora     bottom_text_redraw
        ora     anim_request
        ora     funds_redraw
        ora     ticker_active
        sta     display_busy
        ora     tool_redraw_pending
        ora     sim_handshake
        ora     menu_request
        ora     budget_due
        sta     main_thread_busy
        jmp     MainModeLoop

; A = index; jumps through the table of words after the JSR (never returns)
JumpTableInline:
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
        sta     tmp0+1
        pla
        sta     tmp0
        jmp     (tmp0)

; Mode $00: DrawTopPanel, then sets $3C bit 0 and asks for the funds, date, population and $0541 readouts ($36, $0513, $0540, $0541 = $FF)
ModeDrawTopPanel:
        jsr     DrawTopPanel
        bcs     @done
        lda     panels_shown
        ora     #$01
        sta     panels_shown
        lda     #$FF
        sta     date_redraw
        sta     funds_redraw
        sta     population_redraw
        sta     bottom_text_redraw
@done:  jmp     FinishModeStep

; Mode $02: hides the top and left panels first, then scrolls the map one half-tile step per frame in the d-pad direction while B is held; clears $40 when B is released on a whole tile
ModeScrollMap:
        lda     panels_shown
        and     #$03
        beq     @panels_hidden
        lsr     a
        bcc     @hide_left_panel
        jsr     HideTopPanel
        bcs     @hide_done
        lda     panels_shown
        and     #$FE
        sta     panels_shown
        jmp     FinishModeStep

@hide_left_panel:
        jsr     HideLeftPanel
        bcs     @hide_done
        lda     panels_shown
        and     #$FD
        sta     panels_shown
@hide_done:
        jmp     FinishModeStep

@panels_hidden:
        lda     #$36
        sta     MMC5_CHR_BANK2
        jsr     DrawViewMarkerSprites
        jsr     DrawEdgeMarkerSprites
        lda     scroll_x
        ora     scroll_y
        and     #$01
        bne     @finish_half_step
        lda     pad1_held
        and     #$40
        bne     @b_held
        lda     #$00
        sta     display_mode
        jsr     StopTicker
        jmp     FinishModeStep

@finish_half_step:
        lda     scroll_step_dir
        and     #$03
        beq     @not_horizontal
        lsr     a
        bcc     @scroll_left
        inc     scroll_x
        lda     scroll_x
        cmp     #$40
        bcc     @step_done
        lda     #$00
        sta     scroll_x
        beq     @step_done
@scroll_left:
        dec     scroll_x
        bpl     @step_done
        lda     #$3F
        sta     scroll_x
        jmp     @step_done

@not_horizontal:
        lda     scroll_step_dir
        and     #$0C
        beq     @step_done
        and     #$04
        beq     @scroll_up
        inc     scroll_y
        lda     scroll_y
        cmp     #$3C
        bcc     @step_done
        lda     #$00
        sta     scroll_y
        beq     @step_done
@scroll_up:
        dec     scroll_y
        bpl     @step_done
        lda     #$3B
        sta     scroll_y
@step_done:
        lda     #$00
        sta     scroll_step_dir
        jmp     FinishModeStep

@b_held:lda     pad1_held
        and     #$0F
        beq     @no_step
        jsr     QueuesBusy
        bcc     @start_step
@no_step:
        jmp     FinishModeStep

@start_step:
        lda     pad1_held
        and     #$0F
        sta     scroll_step_dir
        and     #$03
        beq     @check_vertical
        lsr     a
        bcs     @go_right
        lda     view_x
        beq     @left_done
        lda     cursor_on_map
        beq     @scroll_view_left
        lda     cursor_tile_x
        clc
        adc     tool_size
        cmp     #$19
        bcs     @scroll_view_left
        lda     cursor_x
        clc
        adc     #$08
        sta     cursor_x
@scroll_view_left:
        lda     #$FF
        sta     stripe_is_column
        lda     #$F8
        sta     stripe_view_offset
        lda     #$1F
        sta     stripe_screen_offset
        jsr     QueueMapStripe
        dec     view_x
        dec     scroll_x
        bpl     @left_done
        lda     #$3F
        sta     scroll_x
@left_done:
        jmp     FinishModeStep

@go_right:
        lda     view_x
        cmp     #$35
        bcs     @right_done
        lda     cursor_on_map
        beq     @scroll_view_right
        lda     cursor_x
        cmp     #$40
        bcc     @scroll_view_right
        sbc     #$08
        sta     cursor_x
@scroll_view_right:
        lda     #$FF
        sta     stripe_is_column
        lda     #$19
        sta     stripe_view_offset
        lda     #$00
        sta     stripe_screen_offset
        jsr     QueueMapStripe
        inc     view_x
        inc     scroll_x
@right_done:
        jmp     FinishModeStep

@check_vertical:
        lda     pad1_held
        and     #$0C
        beq     @no_dpad
        lsr     a
        lsr     a
        lsr     a
        bcs     @go_down
        lda     view_y
        beq     @up_done
        lda     cursor_on_map
        beq     @scroll_view_up
        lda     cursor_tile_y
        clc
        adc     tool_size
        cmp     #$15
        bcs     @scroll_view_up
        lda     cursor_y
        clc
        adc     #$08
        sta     cursor_y
@scroll_view_up:
        lda     #$00
        sta     stripe_is_column
        lda     #$F8
        sta     stripe_view_offset
        lda     #$16
        sta     stripe_screen_offset
        jsr     QueueMapStripe
        dec     view_y
        dec     scroll_y
        bpl     @up_done
        lda     #$3B
        sta     scroll_y
@up_done:
        jmp     FinishModeStep

@go_down:
        lda     view_y
        cmp     #$37
        bcs     @down_done
        lda     cursor_on_map
        beq     @scroll_view_down
        lda     cursor_y
        cmp     #$40
        bcc     @scroll_view_down
        sbc     #$08
        sta     cursor_y
@scroll_view_down:
        lda     #$00
        sta     stripe_is_column
        lda     #$15
        sta     stripe_view_offset
        lda     #$15
        sta     stripe_screen_offset
        jsr     QueueMapStripe
        inc     view_y
        inc     scroll_y
@down_done:
        jmp     FinishModeStep

@no_dpad:
        jmp     FinishModeStep

; Mode $03 (B held): sets $40 = 1, which makes ChooseMode pick mode $02
ModeEnterScroll:
        lda     #$01
        sta     display_mode
        jmp     FinishModeStep

; Mode $07 (A pressed on a panel icon): in the top panel sets $0102 to open menu $88; on the left panel selects tool $B8 (or reopens the variant window of tools $0B-$0D), error sound if IsToolDisabled
ModeSelectIcon:
        lda     cursor_y
        cmp     #$38
        bcs     @on_left_panel
        lda     pad1_pressed
        and     #$80
        sta     menu_request
        jmp     FinishModeStep

@on_left_panel:
        lda     tool_under_cursor
        pha
        jsr     IsToolDisabled
        pla
        bcs     @refused
        cmp     tool
        beq     @same_tool
        sta     toolbar_selected
        sta     tool
        tax
        jsr     PlaySfx2_20
        lda     cursor_x
        sta     panel_cursor_x
        lda     cursor_y
        sta     panel_cursor_y
        lda     ToolSizes,x
        sta     tool_size
        lda     #$FF
        sta     tool_label_request
        cpx     #$0B
        bne     @not_tool_0b
        sta     tool0b_window_request
        jmp     FinishModeStep

@not_tool_0b:
        cpx     #$0C
        bne     @not_tool_0c
        sta     tool0c_window_request
        jmp     FinishModeStep

@not_tool_0c:
        cpx     #$0D
        bne     @done
        sta     present_window_request
        farcall DrawPresentIcons, $FC, $F2
        jmp     FinishModeStep

@refused:
        jsr     PlaySfx02
@done:  jmp     FinishModeStep

@same_tool:
        cmp     #$0B
        bne     @same_not_0b
        lda     #$FF
        sta     tool_label_request
        sta     tool0b_window_request
        jmp     FinishModeStep

@same_not_0b:
        cmp     #$0C
        bne     @same_not_0c
        lda     #$FF
        sta     tool_label_request
        sta     tool0c_window_request
        jmp     FinishModeStep

@same_not_0c:
        cmp     #$0D
        bne     @refused
        lda     #$FF
        sta     tool_label_request
        sta     present_window_request
        farcall DrawPresentIcons, $FC, $F2
        jmp     FinishModeStep

; A = tool 0-13. Carry set if the high bit of that tool's 2-bit state in $AD-$B0 is set (the tool can't be picked)
IsToolDisabled:
        asl     a
        tax
        ldy     ToolDisableByte,x
        lda     ToolDisableMask,x
        and     tool_states,y
        beq     @enabled
        sec
        rts

@enabled:
        clc
        rts

; First byte of a 14-pair table read as ToolDisableByte,x / ToolDisableMask,x (x = tool*2): offset 0-3 into $AD-$B0
ToolDisableByte:
        .byte   $03
; Second byte of each pair in the ToolDisableByte table: bit mask of the tool's disable bit
ToolDisableMask:
        .byte   $08,$03,$02,$02,$80,$02,$20,$02
        .byte   $08,$02,$02,$01,$80,$01,$20,$01
        .byte   $08,$01,$02,$00,$80,$00,$20,$00
        .byte   $08,$00,$02
; Mode $08 (A held with the cursor on the map): applies the selected tool $B7 at the cursor through bank $0D/$07 routines, plays a sound and asks for a funds redraw ($36)
ModeUseTool:
        lda     tool_redraw_pending
        beq     @no_pending_redraw
        jmp     FinishModeStep

@no_pending_redraw:
        lda     tool
        bne     @not_bulldozer
        jmp     UseToolZero

@not_bulldozer:
        cmp     #$04
        beq     @tool_4
        bcs     @building_tool
        lda     pad1_held
        cmp     pad1_previous
        bne     @apply_line_tool
        lda     cursor_tile_x
        cmp     last_tool_tile_x
        bne     @apply_line_tool
        lda     cursor_tile_y
        cmp     last_tool_tile_y
        beq     @remember_tile
@apply_line_tool:
        jsr     GetToolCost
        jsr     GetCursorTile
        farcall ChooseLineTile, $F7, $FD
        bcc     @line_ok
        jmp     UseToolRefused

@line_ok:
        jsr     PlaceToolTiles
        jsr     ReconnectAroundTool
        jsr     QueueRedrawAroundTool
        lda     #$FF
        sta     funds_redraw
        lda     cursor_tile_x
        sta     last_tool_tile_x
        lda     cursor_tile_y
        jsr     PlaySfx04
@remember_tile:
        jsr     RememberCursorTile
        jmp     FinishModeStep

@tool_4:lda     pad1_held
        cmp     pad1_previous
        bne     @apply_tool_4
        lda     cursor_tile_x
        cmp     last_tool_tile_x
        bne     @apply_tool_4
        lda     cursor_tile_y
        cmp     last_tool_tile_y
        beq     @remember_tile
@apply_tool_4:
        jsr     GetToolCost
        jsr     GetCursorTile
        farcall CheckBuildSite, $F7, $FD
        bcs     UseToolRefused
        jsr     PlaceToolTiles
        jsr     ReconnectAroundTool
        jsr     QueueRedrawAroundTool
        lda     #$FF
        sta     funds_redraw
        jsr     PlaySfx04
        jsr     RememberCursorTile
        jmp     FinishModeStep

@building_tool:
        lda     pad1_pressed
        bpl     UseToolDone
        lda     tool
        cmp     #$0D
        bne     @check_site
        lda     tool_states
        and     #$02
        bne     UseToolRefused
@check_site:
        jsr     GetToolCost
        jsr     GetCursorTile
        farcall CheckBuildSite, $F7, $FD
        bcs     UseToolRefused
        jsr     PlaceToolTiles
        jsr     ReconnectAroundTool
        jsr     QueueRedrawAroundTool
        lda     #$FF
        sta     funds_redraw
        jsr     PlaySfx08
        jsr     SetPresentYearIfType0F
        jsr     RemovePlacedPresent
        lda     tool
        cmp     #$0D
        bne     UseToolDone
        lda     #$FF
        sta     tool_label_request
        bne     UseToolDone
; Shared tail of ModeUseTool: RememberCursorTile, error sound (PlaySfx02), FinishModeStep
UseToolRefused:
        jsr     RememberCursorTile
        jsr     PlaySfx02
; Shared tail of ModeUseTool: jmp FinishModeStep (reached from UseToolRefused's fall-through and by bpl/bne from ModeUseTool)
UseToolDone:
        jmp     FinishModeStep

; ModeUseTool path for tool 0 (uses bank $0D's $A8BC/$A551 and $CC instead of the placement checks)
UseToolZero:
        jsr     GetToolCost
        jsr     BulldozeAtCursor
        bcs     @refused
        jsr     ReconnectAroundStructure
        jsr     QueueRedrawAroundStructure
        lda     #$FF
        sta     funds_redraw
        ldx     structure_size
        dex
        beq     @single_tile
        inc     tile_anim_pending
        jsr     PlaySfx2_04
        jmp     FinishModeStep

@single_tile:
        jsr     PlaySfx2_08
        jmp     FinishModeStep

@refused:
        lda     bulldoze_refusal
        bne     @done
        jsr     PlaySfx02
@done:  jmp     FinishModeStep

; Copies $BC/$BD to $050D/$050E, so holding A doesn't reapply a tool on the same spot. ($BC/$BD = the cursor's tile in the view)
RememberCursorTile:
        lda     cursor_tile_x
        sta     last_tool_tile_x
        lda     cursor_tile_y
        sta     last_tool_tile_y
        rts

; Mode $04: RedrawMapRectRow
ModeRedrawMapRect:
        jsr     RedrawMapRectRow
        jmp     FinishModeStep

; Mode $05: RecolorToolbar
ModeRecolorToolbar:
        jsr     RecolorToolbar
        jmp     FinishModeStep

; Mode $06 (sim_handshake set): asks for a redraw of the whole map view and all readouts, reloads the month palette and clears sim_handshake
ModeSimHandshake:
        jsr     QueuesBusy
        bcs     @done
        lda     view_x
        sta     redraw_rect+1
        clc
        adc     #$18
        sta     redraw_rect+2
        lda     view_y
        sta     redraw_rect+3
        clc
        adc     #$14
        sta     redraw_rect+4
        lda     #$FF
        sta     redraw_rect
        lda     #$00
        sta     sim_handshake
        lda     #$FF
        sta     demand_meter_request
        sta     date_redraw
        sta     population_redraw
        sta     bottom_text_redraw
        sta     funds_redraw
        jsr     LoadMonthPalette
@done:  jmp     FinishModeStep

; Mode $0A ($053E set): ChooseTool0BVariant, then clears $053E
ModeTool0BWindow:
        jsr     QueuesBusy
        bcs     @done
        jsr     ChooseTool0BVariant
        lda     #$00
        sta     tool0b_window_request
@done:  jmp     FinishModeStep

; Mode $0B ($0102 set): runs top-panel menu $88. 5 = banner screen, 6 = CenterViewOnEvent, else opens window $88 at its saved place and runs it; a pick in window 3 runs bank $09 screen $0117
ModeMenuWindow:
        jsr     HideAllSprites
        lda     #$00
        sta     window_slot
        lda     menu_number
        sta     window_type
        cmp     #$05
        beq     RunBannerScreen
        cmp     #$06
        bne     @open_window
        jsr     CenterViewOnEvent
        lda     #$00
        sta     menu_request
        jmp     FinishModeStep

@open_window:
        asl     a
        tax
        lda     window_positions,x
        sta     window_x
        inx
        lda     window_positions,x
        sta     window_y
        jsr     SetMenuIconExram83
        jsr     OpenWindow
        jsr     RunMenuWindow
        bcs     @item_picked
        jsr     CloseWindow
        jsr     SetMenuIconExram82
        lda     #$00
        sta     menu_request
        jmp     FinishModeStep

@item_picked:
        ldx     window_type
        cpx     #$03
        beq     @run_menu_screen
        lda     #$00
        sta     menu_request
        jsr     SetDefaultChrBanks
        jmp     FinishModeStep

@run_menu_screen:
        sta     menu_screen
        lda     #$02
        sta     display_mode
        jsr     FadeOut
        farcall RunMenuScreen, $00, $F9
        lda     #$00
        sta     menu_request
        jsr     SetDefaultChrBanks
        jsr     RebuildScreen
        jsr     StopTicker
        lda     #$00
        sta     display_mode
        sta     sprite_palette
        jsr     LoadMonthPalette
        jsr     FadeIn
        jmp     FinishModeStep

; Mode $13 ($0515 set): increments $0102 and falls into RunBannerScreen
ModeShowBanner:
        inc     menu_request
; Blanks a row, far-calls ShowBannerScreen (bank $03 with bank $04), restores the screen, clears $0102 and $0515
RunBannerScreen:
        jsr     QueueTileRowDF
        jsr     WaitForNmi
        lda     #$05
        sta     menu_number
        jsr     SetMenuIconExram83
        farcall ShowBannerScreen, $F4, $F3
        jsr     SetMenuIconExram82
        jsr     StopTicker
        lda     banner_pad_combo
        cmp     #$03
        bne     @clear_requests
        sta     ticker_active
@clear_requests:
        lda     #$00
        sta     menu_request
        sta     banner_request
        jmp     FinishModeStep

; Mode $0C ($0501 set): DrawDemandMeter, then clears $0501
ModeDemandMeter:
        jsr     QueuesBusy
        bcs     @done
        jsr     DrawDemandMeter
        lda     #$00
        sta     demand_meter_request
@done:  jmp     FinishModeStep

; Mode $0D ($0513 set): far-calls bank $03 $ADBE (builds digits from sim_year), then clears $0513
ModeDrawDate:
        jsr     QueuesBusy
        bcs     @done
        farcall DrawDate, $F7, $F3
        lda     #$00
        sta     date_redraw
@done:  jmp     FinishModeStep

; Mode $0E ($0532 set): increments $0535 and asks for a redraw of the whole map view. $0535 is anim_frame, the step ApplyTileAnimation (bank $0D) uses; checked in FCEUX
ModeAnimateView:
        jsr     QueuesBusy
        bcs     @done
        inc     anim_frame
        lda     view_x
        sta     redraw_rect+1
        clc
        adc     #$18
        sta     redraw_rect+2
        lda     view_y
        sta     redraw_rect+3
        clc
        adc     #$14
        sta     redraw_rect+4
        lda     #$FF
        sta     redraw_rect
        lda     #$00
        sta     anim_request
@done:  jmp     FinishModeStep

; Mode $0F ($36 set): far-calls bank $03 $A000 (builds digits from funds), then clears $36
ModeDrawFunds:
        jsr     QueuesBusy
        bcs     @done
        farcall DrawFunds, $FC, $F3
        lda     #$00
        sta     funds_redraw
@done:  jmp     FinishModeStep

; Mode $10 ($0639 set): fades out, runs bank $09 at $A000 with $0117 = 2, then rebuilds the city screen and fades in; clears $0639 and $B9
ModeBank09Screen:
        jsr     QueuesBusy
        bcs     @done
        lda     #$02
        sta     menu_screen
        sta     display_mode
        jsr     FadeOut
        farcall RunMenuScreen, $00, $F9
        jsr     RebuildScreen
        lda     #$00
        sta     display_mode
        sta     sprite_palette
        jsr     LoadMonthPalette
        jsr     FadeIn
        jsr     StopTicker
        lda     #$00
        sta     budget_due
        sta     cursor_on_map
@done:  jmp     FinishModeStep

; Mode $11 ($0540 set): far-calls bank $03 $BA63 (builds digits from population), then clears $0540
ModeDrawPopulation:
        jsr     QueuesBusy
        bcs     @done
        farcall DrawPopulation, $F7, $F3
        lda     #$00
        sta     population_redraw
@done:  jmp     FinishModeStep

; Mode $12 ($053F set): ChooseTool0CVariant, then clears $053F
ModeTool0CWindow:
        jsr     QueuesBusy
        bcs     @done
        jsr     ChooseTool0CVariant
        lda     #$00
        sta     tool0c_window_request
@done:  jmp     FinishModeStep

; Mode $16 ($0541 set): far-calls Bank07Start, which queues the $05B4-byte text at $05B5 on a row near the bottom; then clears $0541
ModeDrawBottomText:
        jsr     QueuesBusy
        bcs     @done
        farcall Bank07Start, $F7, $F3
        lda     #$00
        sta     bottom_text_redraw
@done:  jmp     FinishModeStep

; Mode $17: nothing to do this frame
ModeIdle:
        jmp     FinishModeStep

; Picks this frame's mode from the request flags and buttons, in a fixed priority order, and stores it in $38
ChooseMode:
        lda     budget_due
        beq     @check_scroll_mode
        lda     #$10
        jmp     StoreMode

@check_scroll_mode:
        lda     display_mode
        cmp     #$01
        bne     @check_menu
        lda     #$02
        jmp     StoreMode

@check_menu:
        lda     menu_request
        beq     @check_pending_redraw
        lda     #$0B
        jmp     StoreMode

@check_pending_redraw:
        lda     tool_redraw_pending
        beq     @check_top_panel
        lda     #$04
        jmp     StoreMode

@check_top_panel:
        lda     top_panel_request
        beq     @check_left_panel
        lda     #$00
        jmp     StoreMode

@check_left_panel:
        lda     left_panel_request
        beq     @check_panels_shown
        lda     #$01
        jmp     StoreMode

@check_panels_shown:
        lda     panels_shown
        and     #$03
        cmp     #$03
        beq     @check_toolbar_recolor
        lsr     a
        bcs     @need_left_panel
        lda     #$FF
        sta     top_panel_request
        lda     #$00
        jmp     StoreMode

@need_left_panel:
        lda     #$FF
        sta     left_panel_request
        lda     #$01
        jmp     StoreMode

@check_toolbar_recolor:
        lda     toolbar_recolor
        beq     @check_tool0b_window
        lda     #$05
        jmp     StoreMode

@check_tool0b_window:
        lda     tool0b_window_request
        beq     @check_tool0c_window
        lda     #$0A
        jmp     StoreMode

@check_tool0c_window:
        lda     tool0c_window_request
        beq     @check_present_choice
        lda     #$12
        jmp     StoreMode

@check_present_choice:
        lda     present_window_request
        beq     @check_banner
        lda     #$14
        jmp     StoreMode

@check_banner:
        lda     banner_request
        beq     @check_select_start
        lda     #$13
        jmp     StoreMode

@check_select_start:
        lda     pad1_pressed
        and     #$30
        beq     @check_bottom_text
        lda     #$15
        jmp     StoreMode

@check_bottom_text:
        lda     bottom_text_redraw
        beq     @check_funds
        lda     #$16
        jmp     StoreMode

@check_funds:
        lda     funds_redraw
        beq     @check_date
        lda     #$0F
        jmp     StoreMode

@check_date:
        lda     date_redraw
        beq     @check_population
        lda     #$0D
        jmp     StoreMode

@check_population:
        lda     population_redraw
        beq     @check_tool_label
        lda     #$11
        jmp     StoreMode

@check_tool_label:
        lda     tool_label_request
        beq     @check_b_held
        lda     #$09
        jmp     StoreMode

@check_b_held:
        lda     pad1_held
        and     #$40
        beq     @check_a_on_icon
        lda     #$03
        jmp     StoreMode

@check_a_on_icon:
        lda     pad1_pressed
        and     #$80
        beq     @check_a_on_map
        jsr     FindMenuItemAtCursor
        bcs     @check_a_on_map
        lda     #$07
        jmp     StoreMode

@check_a_on_map:
        lda     pad1_repeat
        and     #$80
        beq     @check_redraw_rect
        lda     cursor_on_map
        beq     @check_redraw_rect
        lda     #$08
        jmp     StoreMode

@check_redraw_rect:
        lda     redraw_rect
        beq     @check_demand_meter
        lda     #$04
        jmp     StoreMode

@check_demand_meter:
        lda     demand_meter_request
        beq     @check_sim_handshake
        lda     #$0C
        jmp     StoreMode

@check_sim_handshake:
        lda     sim_handshake
        beq     @check_animation
        lda     #$06
        jmp     StoreMode

@check_animation:
        lda     anim_request
        beq     @idle
        lda     #$0E
        jmp     StoreMode

@idle:  lda     #$17
; Shared tail of ChooseMode: sta $38 / rts
StoreMode:
        sta     main_mode
        rts

; If the queues are free: queues the 7x21-tile left panel (QueueLeftPanel), clears $3A, asks for a full map redraw ($53) and a toolbar recolor ($AC). Carry set if it had to wait
DrawLeftPanel:
        jsr     QueuesBusy
        bcs     @busy
        jsr     QueueLeftPanel
        lda     #$00
        sta     left_panel_request
        lda     view_x
        sta     redraw_rect+1
        clc
        adc     #$18
        sta     redraw_rect+2
        lda     view_y
        sta     redraw_rect+3
        clc
        adc     #$14
        sta     redraw_rect+4
        lda     #$FF
        sta     redraw_rect
        jsr     SetFlagAC
        clc
@busy:  rts

; LeftPanelAddress, then queues the panel's tiles and ExRAM bytes
QueueLeftPanel:
        jsr     LeftPanelAddress
        jsr     QueueLeftPanelTiles
        jsr     QueueLeftPanelExram
        rts

; If the queues are free, draws map tiles over the left panel (QueueHideLeftPanel). Carry set if it had to wait
HideLeftPanel:
        jsr     QueuesBusy
        bcs     @busy
        jsr     QueueHideLeftPanel
        clc
@busy:  rts

; LeftPanelAddress, then QueueMapOverLeftPanel
QueueHideLeftPanel:
        jsr     LeftPanelAddress
        jsr     QueueMapOverLeftPanel
        rts

; If the queues are free: queues the 32x7-tile top panel from bank $0D templates and clears $39. Carry set if it had to wait
DrawTopPanel:
        jsr     QueuesBusy
        bcs     @busy
        jsr     TopPanelAddress
        jsr     QueueTopPanelTiles
        jsr     QueueTopPanelExram
        lda     #$00
        sta     top_panel_request
        clc
@busy:  rts

; If the queues are free, draws the map rows above the view over the top panel
HideTopPanel:
        jsr     QueuesBusy
        bcs     @busy
        jsr     TopPanelAddress
        jsr     QueueMapOverTopPanel
@busy:  rts

; Queues 7 rows of map tiles (from map row $52-7, column $51-7) over the top panel, wrapping at the nametable bottom
QueueMapOverTopPanel:
        lda     ppu_queue_write
        sta     top_ppu_write
        lda     ram_queue_write
        sta     top_ram_write
        lda     view_x
        sec
        sbc     #$07
        sta     top_map_x
        lda     view_y
        sec
        sbc     #$07
        sta     top_map_y
@next_row:
        jsr     QueueMapRowOverTopPanel
        inc     top_map_y
        lda     panel_addr
        clc
        adc     #$20
        sta     panel_addr
        lda     panel_addr+1
        adc     #$00
        sta     panel_addr+1
        dec     panel_rows
        bne     @next_row
        lda     panel_rows_rest
        beq     @done
        sta     panel_rows
        lda     panel_addr
        and     #$1F
        sta     panel_addr
        lda     #$20
        sta     panel_addr+1
        lda     #$00
        sta     panel_rows_rest
        beq     @next_row
@done:  lda     top_ppu_write
        ldx     top_ram_write
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Queues one 32-tile row of map graphics (tiles and ExRAM) at $7A/$7B, wrapping at the nametable's right edge
QueueMapRowOverTopPanel:
        ldx     top_ppu_write
        lda     panel_addr
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     panel_addr+1
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        stx     top_ppu_write
        ldx     top_ram_write
        lda     panel_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        stx     top_ram_write
        sta     top_cells_left
        lda     top_map_x
        clc
        adc     panel_cols
        sta     tile_x
        lda     top_map_y
        sta     tile_y
        lda     #$20
        sec
        sbc     panel_cols
        sta     top_cells_to_edge
        sec
@next_cell:
        jsr     GetCellGfx
        ldx     top_ppu_write
        lda     tile_chr
        sta     ppu_queue,x
        inx
        stx     top_ppu_write
        ldx     top_ram_write
        lda     tile_exram
        sta     ram_queue,x
        inx
        stx     top_ram_write
        dec     top_cells_left
        beq     @done
        inc     tile_x
        dec     top_cells_to_edge
        bne     @next_cell
        lda     #$20
        sta     top_cells_to_edge
        lda     top_map_x
        sta     tile_x
        sec
        bcs     @next_cell
@done:  rts

; Nametable address of the top panel ($7A/$7B, 7 rows above the scroll row) and its split at the bottom/right edges ($7C/$7D rows, $7E columns)
TopPanelAddress:
        lda     scroll_y
        lsr     a
        sec
        sbc     #$07
        bcs     @row_ok
        adc     #$1E
@row_ok:pha
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     scroll_x
        lsr     a
        clc
        adc     tmp0
        sta     panel_addr
        txa
        adc     #$20
        sta     panel_addr+1
        cmp     #$23
        bne     @address_ok
        lda     panel_addr
        cmp     #$C0
        bcc     @address_ok
        sbc     #$C0
        sta     panel_addr
        lda     #$20
        sta     panel_addr+1
@address_ok:
        pla
        cmp     #$18
        bcc     @no_bottom_split
        sbc     #$17
        sta     panel_rows_rest
        lda     #$07
        sbc     panel_rows_rest
        sta     panel_rows
        bcs     @columns_to_edge
@no_bottom_split:
        lda     #$07
        sta     panel_rows
        lda     #$00
        sta     panel_rows_rest
@columns_to_edge:
        lda     panel_addr
        and     #$1F
        eor     #$FF
        sec
        adc     #$20
        cmp     #$20
        bcc     @store_columns
        lda     #$00
@store_columns:
        sta     panel_cols
        rts

; Queues the top panel's 7 rows of tiles from bank $0D's $B4D6 template
QueueTopPanelTiles:
        lda     #$D6
        sta     tmp0
        lda     #$B4
        sta     tmp0+1
        lda     panel_addr
        and     #$E0
        sta     tmp2
        lda     panel_addr+1
        sta     tmp2+1
        lda     panel_rows
        sta     tmp4
        lda     panel_rows_rest
        sta     tmp4+1
        ldx     ppu_queue_write
        ldy     panel_cols
@next_row:
        lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        sta     tmp6
@next_tile:
        lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        cpy     #$20
        bcc     @no_wrap
        ldy     #$00
@no_wrap:
        dec     tmp6
        bne     @next_tile
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        beq     @part_done
        lda     tmp2
        clc
        adc     #$20
        sta     tmp2
        lda     tmp2+1
        adc     #$00
        sta     tmp2+1
        bne     @next_row
@part_done:
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        sta     tmp2
        lda     #$20
        sta     tmp2+1
        bne     @next_row
@done:  stx     ppu_queue_write
        rts

; Queues the top panel's ExRAM bytes from bank $0D's $B5B7 template
QueueTopPanelExram:
        lda     #$B7
        sta     tmp0
        lda     #$B5
        sta     tmp0+1
        lda     panel_addr
        and     #$E0
        sta     tmp2
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     tmp2+1
        lda     panel_rows
        sta     tmp4
        lda     panel_rows_rest
        sta     tmp4+1
        ldx     ram_queue_write
        ldy     panel_cols
@next_row:
        lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        sta     tmp6
@next_byte:
        lda     (tmp0),y
        sta     ram_queue,x
        inx
        iny
        cpy     #$20
        bcc     @no_wrap
        ldy     #$00
@no_wrap:
        dec     tmp6
        bne     @next_byte
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        beq     @part_done
        lda     tmp2
        clc
        adc     #$20
        sta     tmp2
        lda     tmp2+1
        adc     #$00
        sta     tmp2+1
        bne     @next_row
@part_done:
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        sta     tmp2
        lda     #$5C
        sta     tmp2+1
        bne     @next_row
@done:  stx     ram_queue_write
        rts

; Nametable address of the left panel ($7A/$7B, at the scroll position) and its splits ($7C/$7D rows of 21, $7E/$7F columns of 7)
LeftPanelAddress:
        lda     scroll_y
        lsr     a
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     scroll_x
        lsr     a
        clc
        adc     tmp0
        sta     panel_addr
        txa
        adc     #$20
        sta     panel_addr+1
        cmp     #$23
        bne     @address_ok
        lda     panel_addr
        cmp     #$C0
        bcc     @address_ok
        sbc     #$C0
        sta     panel_addr
        lda     #$20
        sta     panel_addr+1
@address_ok:
        lda     scroll_y
        lsr     a
        cmp     #$0A
        bcc     @no_bottom_split
        sbc     #$09
        sta     panel_rows_rest
        lda     #$15
        sbc     panel_rows_rest
        sta     panel_rows
        bcs     @check_right_split
@no_bottom_split:
        lda     #$15
        sta     panel_rows
        lda     #$00
        sta     panel_rows_rest
@check_right_split:
        lda     panel_addr
        and     #$1F
        cmp     #$1A
        bcc     @no_right_split
        sbc     #$19
        sta     panel_cols_rest
        lda     #$07
        sbc     panel_cols_rest
        sta     panel_cols
        rts

@no_right_split:
        lda     #$07
        sta     panel_cols
        lda     #$00
        sta     panel_cols_rest
        rts

; Queues the left panel's tiles column by column from bank $0D's LeftPanelTiles (7 x 21)
QueueLeftPanelTiles:
        ldy     #$00
        ldx     ppu_queue_read
        lda     panel_addr
        sta     tmp0
        lda     panel_addr+1
        sta     tmp0+1
        lda     panel_cols
        sta     tmp2
        lda     panel_cols_rest
        sta     tmp2+1
@next_column:
        lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     panel_rows
        sta     tmp4
        ora     #$80
        sta     ppu_queue,x
        inx
        lda     panel_rows_rest
        sta     tmp4+1
@next_tile:
        lda     LeftPanelTiles,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @next_tile
        lda     tmp4+1
        beq     @column_done
        lda     tmp0
        and     #$1F
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        sta     tmp4
        ora     #$80
        sta     ppu_queue,x
        inx
        lda     #$00
        sta     tmp4+1
        beq     @next_tile
@column_done:
        inc     tmp0
        dec     tmp2
        bne     @next_column
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        dec     tmp0
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     @next_column

@done:  stx     ppu_queue_write
        rts

; Queues the left panel's ExRAM bytes column by column from bank $0D's LeftPanelExram
QueueLeftPanelExram:
        ldy     #$00
        ldx     ram_queue_read
        lda     panel_addr
        sta     tmp0
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     tmp0+1
        lda     panel_cols
        sta     tmp2
        lda     panel_cols_rest
        sta     tmp2+1
@next_column:
        lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     panel_rows
        sta     tmp4
        ora     #$80
        sta     ram_queue,x
        inx
        lda     panel_rows_rest
        sta     tmp4+1
@next_byte:
        lda     LeftPanelExram,y
        iny
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     @next_byte
        lda     tmp4+1
        beq     @column_done
        lda     tmp0
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4+1
        sta     tmp4
        ora     #$80
        sta     ram_queue,x
        inx
        lda     #$00
        sta     tmp4+1
        beq     @next_byte
@column_done:
        inc     tmp0
        dec     tmp2
        bne     @next_column
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        dec     tmp0
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     @next_column

@done:  stx     ram_queue_write
        rts

; Queues the 7 map columns left of the view ($51-7 to $51-1) over the left panel
QueueMapOverLeftPanel:
        lda     ppu_queue_write
        sta     left_ppu_write
        lda     ram_queue_write
        sta     left_ram_write
        lda     view_x
        sta     redraw_rect+2
        sec
        sbc     #$07
        sta     redraw_rect+1
        lda     view_y
        sta     redraw_rect+3
        clc
        adc     #$15
        sta     redraw_rect+4
@next_column:
        lda     redraw_rect+1
        cmp     redraw_rect+2
        beq     @done
        sta     tile_x
        lda     redraw_rect+3
        sta     tile_y
        jsr     QueueMapColumnOverLeftPanel
        inc     redraw_rect+1
        dec     panel_cols
        beq     @wrap_to_left_edge
        inc     panel_addr
        bne     @next_column
@wrap_to_left_edge:
        lda     panel_addr
        and     #$E0
        sta     panel_addr
        lda     panel_cols_rest
        beq     @done
        sta     panel_cols
        lda     #$00
        sta     panel_cols_rest
        jmp     @next_column

@done:  lda     left_ppu_write
        ldx     left_ram_write
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Queues one column of map graphics (tiles and ExRAM) at $7A/$7B, written downwards, wrapping at the nametable bottom
QueueMapColumnOverLeftPanel:
        ldx     left_ppu_write
        lda     panel_addr
        sta     ppu_queue,x
        inx
        lda     panel_addr+1
        sta     ppu_queue,x
        inx
        lda     panel_rows
        ora     #$80
        sta     ppu_queue,x
        inx
        stx     left_ppu_write
        ldx     left_ram_write
        lda     panel_addr
        sta     ram_queue,x
        inx
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     panel_rows
        sta     left_col_run
        ora     #$80
        sta     ram_queue,x
        inx
        stx     left_ram_write
        lda     panel_rows_rest
        sta     left_col_rest
@next_cell:
        sec
        jsr     GetCellGfx
        ldx     left_ppu_write
        lda     tile_chr
        sta     ppu_queue,x
        inx
        stx     left_ppu_write
        ldx     left_ram_write
        lda     tile_exram
        sta     ram_queue,x
        inx
        stx     left_ram_write
        inc     tile_y
        clc
        dec     left_col_run
        bne     @next_cell
        lda     left_col_rest
        beq     @done
        sta     left_col_run
        lda     #$00
        sta     left_col_rest
        ldx     left_ppu_write
        lda     panel_addr
        and     #$1F
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        lda     left_col_run
        ora     #$80
        sta     ppu_queue,x
        inx
        stx     left_ppu_write
        ldx     left_ram_write
        lda     panel_addr
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
        lda     left_col_run
        ora     #$80
        sta     ram_queue,x
        inx
        stx     left_ram_write
        jmp     @next_cell

@done:  rts

; Maps bank $02 and queues the 12-tile label for the selected tool $B7 (variant from $C8/$C9, or slot $0527 for tool $0D) on the last row of the top panel. The tool's name, e.g. 'BullDozeArea'
DrawToolLabel:
        lda     bank_A000
        pha
        lda     #$F2
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     ppu_queue_write
        sta     tmp0
        lda     ram_queue_write
        sta     tmp0+1
        jsr     ToolLabelAddress
        lda     tool
        cmp     #$0B
        bne     @not_tool_0b
        ldx     tool0B_variant
        beq     @have_label
        clc
        adc     #$03
        bcc     @have_label
@not_tool_0b:
        cmp     #$0C
        bne     @not_tool_0c
        ldx     tool0C_variant
        beq     @have_label
        clc
        adc     #$03
@not_tool_0c:
        cmp     #$0D
        bne     @have_label
        ldx     chosen_slot
        ldy     building_slots,x
        dey
        bpl     @have_label_index
        ldy     #$0F
@have_label_index:
        lda     Tool0DLabels,y
@have_label:
        ldx     #$0C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tool_label_offset
        jsr     QueueToolLabelTiles
        jsr     QueueToolLabelExram
        lda     tmp0
        sta     ppu_queue_write
        lda     tmp0+1
        sta     ram_queue_write
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        rts

; Label number for tool $0D, indexed by the slot value $0616,x minus 1 (0 uses the last entry)
Tool0DLabels:
        .byte   $0D,$0D,$0D,$0D,$0D,$0D,$0D,$0D
        .byte   $0D,$0D,$0D,$0D,$0D,$0D,$0D,$10
; Nametable address of the tool label ($7A/$7B) and its split at the right edge ($7E/$7F)
ToolLabelAddress:
        lda     scroll_y
        lsr     a
        sec
        sbc     #$01
        bcs     @row_ok
        adc     #$1E
@row_ok:ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     panel_addr
        txa
        clc
        adc     #$20
        sta     panel_addr+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$12
        and     #$1F
        pha
        clc
        adc     panel_addr
        sta     panel_addr
        pla
        cmp     #$15
        bcc     @no_right_split
        sec
        sbc     #$14
        sta     panel_cols_rest
        lda     #$0C
        sec
        sbc     panel_cols_rest
        sta     panel_cols
        rts

@no_right_split:
        lda     #$0C
        sta     panel_cols
        lda     #$00
        sta     panel_cols_rest
        rts

; Queues 12 label tiles from bank $02's $A6CF + $D7
QueueToolLabelTiles:
        ldx     tmp0
        lda     panel_cols
        sta     tmp2
        lda     panel_cols_rest
        sta     tmp2+1
        lda     panel_addr
        sta     ppu_queue,x
        inx
        lda     panel_addr+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        ldy     tool_label_offset
@next_tile:
        lda     $A6CF,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp2
        bne     @next_tile
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     panel_addr
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     panel_addr+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        jmp     @next_tile

@done:  stx     tmp0
        rts

; Queues 12 label ExRAM bytes from bank $02's $A79B + $D7
QueueToolLabelExram:
        ldx     tmp0+1
        lda     panel_addr
        sta     ram_queue,x
        inx
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     panel_cols
        sta     ram_queue,x
        inx
        ldy     tool_label_offset
@next_byte:
        lda     $A79B,y
        sta     ram_queue,x
        inx
        iny
        dec     panel_cols
        bne     @next_byte
        lda     panel_cols_rest
        beq     @done
        sta     panel_cols
        lda     #$00
        sta     panel_cols_rest
        lda     panel_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     panel_cols
        sta     ram_queue,x
        inx
        jmp     @next_byte

@done:  stx     tmp0+1
        rts

; Opens window $0A; Left/Right/Up/Down flips $C9 between 0 and 1 (tool size $C0 becomes 3 or 4) and redraws the label; A or B closes it
ChooseTool0CVariant:
        jsr     HideAllSprites
        jsr     OpenTool0CWindow
        lda     #$FF
        sta     display_busy
        jsr     DrawToolLabel
@loop:  jsr     WaitForNmi
        jsr     HideAllSprites
        lda     tool0C_variant
        asl     a
        asl     a
        asl     a
        asl     a
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        adc     #$3B
        sta     sprite_x
        lda     #$C2
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        lda     pad1_pressed
        and     #$0F
        bne     @flip_variant
        lda     pad1_pressed
        and     #$C0
        beq     @loop
        bne     @close
@flip_variant:
        jsr     PlaySfx2_40
        lda     tool0C_variant
        beq     @set_variant_1
        lda     #$03
        sta     tool_size
        lda     #$00
        sta     tool0C_variant
        jsr     DrawToolLabel
        jmp     @loop

@set_variant_1:
        lda     #$04
        sta     tool_size
        inc     tool0C_variant
        jsr     DrawToolLabel
        jmp     @loop

@close: jsr     HideAllSprites
        jsr     CloseWindow
        rts

; Opens window type $0A at tile (4,16) in slot 0
OpenTool0CWindow:
        lda     #$00
        sta     window_slot
        lda     #$0A
        sta     window_type
        lda     #$04
        sta     window_x
        lda     #$10
        sta     window_y
        jmp     OpenWindow

; Opens window 6; the d-pad flips $C8 between 0 and 1 and redraws the label; A or B closes it
ChooseTool0BVariant:
        jsr     HideAllSprites
        jsr     OpenTool0BWindow
        lda     #$FF
        sta     display_busy
        jsr     DrawToolLabel
@loop:  jsr     WaitForNmi
        jsr     HideAllSprites
        lda     tool0B_variant
        asl     a
        asl     a
        asl     a
        asl     a
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        adc     #$4B
        sta     sprite_x
        lda     #$B2
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        lda     pad1_pressed
        and     #$0F
        bne     @flip_variant
        lda     pad1_pressed
        and     #$C0
        beq     @loop
        bne     @close
@flip_variant:
        jsr     PlaySfx2_40
        lda     tool0B_variant
        beq     @set_variant_1
        lda     #$00
        sta     tool0B_variant
        jsr     DrawToolLabel
        jmp     @loop

@set_variant_1:
        inc     tool0B_variant
        jsr     DrawToolLabel
        jmp     @loop

@close: jsr     HideAllSprites
        jsr     CloseWindow
        rts

; Opens window type 6 at tile (6,14) in slot 0
OpenTool0BWindow:
        lda     #$00
        sta     window_slot
        lda     #$06
        sta     window_type
        sta     window_x
        lda     #$0E
        sta     window_y
        jmp     OpenWindow

; Nothing refers to it. Works out a nametable address from the scroll position for a 10-tile-wide window
UnusedWindowPosition:
        lda     scroll_y
        lsr     a
        sta     tmp0
        clc
        adc     #$0A
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     panel_addr
        txa
        clc
        adc     #$20
        sta     panel_addr+1
        lda     scroll_x
        lsr     a
        sta     tmp0+1
        clc
        adc     #$07
        cmp     #$20
        bcc     @column_ok
        sbc     #$20
@column_ok:
        clc
        adc     panel_addr
        sta     panel_addr
        and     #$1F
        cmp     #$17
        bcc     @no_right_split
        sbc     #$16
        sta     panel_cols_rest
        lda     #$0A
        sec
        sbc     panel_cols_rest
        sta     panel_cols
        jmp     @check_bottom_split

@no_right_split:
        lda     #$0A
        sta     panel_cols
        lda     #$00
        sta     panel_cols_rest
@check_bottom_split:
        lda     tmp0
        cmp     #$11
        bcc     @no_bottom_split
        cmp     #$14
        bcs     @no_bottom_split
        sec
        sbc     #$10
        sta     panel_rows_rest
        lda     #$04
        sec
        sbc     panel_rows_rest
        sta     panel_rows
        rts

@no_bottom_split:
        lda     #$04
        sta     panel_rows
        lda     #$00
        sta     panel_rows_rest
        rts

; Nothing refers to it. Queues the 10x4 tiles of UnusedBoxTiles at panel_addr (as UnusedWindowPosition sets it), wrapping at the nametable's right and bottom edges
UnusedQueueBoxTiles:
        lda     panel_addr
        pha
        lda     panel_addr+1
        pha
        ldx     tmp0
        ldy     #$00
        lda     panel_rows
        sta     tmp2
        lda     panel_rows_rest
        sta     tmp2+1
@row_loop:
        lda     panel_cols
        sta     tmp4
        lda     panel_cols_rest
        sta     tmp4+1
        lda     panel_addr
        sta     ppu_queue,x
        inx
        lda     panel_addr+1
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
@tile_loop:
        lda     UnusedBoxTiles,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp4
        bne     @tile_loop
        lda     tmp4+1
        beq     @next_row
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     panel_addr
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     panel_addr+1
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     @tile_loop

@next_row:
        lda     panel_addr
        clc
        adc     #$20
        sta     panel_addr
        lda     panel_addr+1
        adc     #$00
        sta     panel_addr+1
        dec     tmp2
        bne     @row_loop
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     panel_addr
        and     #$1F
        sta     panel_addr
        lda     #$20
        sta     panel_addr+1
        bne     @row_loop
@done:  stx     tmp0
        pla
        sta     panel_addr+1
        pla
        sta     panel_addr
        rts

; Nothing refers to it. Queues ExRAM byte $41 (CHR page 1, palette 1) for the same 10x4 area
UnusedQueueBoxExram:
        ldx     tmp0+1
        lda     panel_addr+1
        clc
        adc     #$3C
        sta     panel_addr+1
        lda     panel_rows
        sta     tmp2
        lda     panel_rows_rest
        sta     tmp2+1
@row_loop:
        lda     panel_cols
        sta     tmp4
        lda     panel_cols_rest
        sta     tmp4+1
        lda     panel_addr
        sta     ram_queue,x
        inx
        lda     panel_addr+1
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        inx
@byte_loop:
        lda     #$41
        sta     ram_queue,x
        inx
        iny
        dec     tmp4
        bne     @byte_loop
        lda     tmp4+1
        beq     @next_row
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     panel_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     panel_addr+1
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        inx
        jmp     @byte_loop

@next_row:
        lda     panel_addr
        clc
        adc     #$20
        sta     panel_addr
        lda     panel_addr+1
        adc     #$00
        sta     panel_addr+1
        dec     tmp2
        bne     @row_loop
        lda     tmp2+1
        beq     @done
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     panel_addr
        and     #$1F
        sta     panel_addr
        lda     #$5C
        sta     panel_addr+1
        bne     @row_loop
@done:  stx     tmp0+1
        rts

; 10x4 tiles: a frame ($70-$78) around two rows of 8 ($79-$80, $DC blanks). On CHR page 1, which UnusedQueueBoxExram picks, they form no frame, so the graphics they were drawn for are gone
UnusedBoxTiles:
        .byte   $70,$74,$74,$74,$74,$74,$74,$74
        .byte   $74,$76,$71,$DC,$79,$7A,$7B,$7C
        .byte   $DC,$DC,$DC,$77,$72,$DC,$7D,$7E
        .byte   $79,$7C,$7F,$7B,$80,$77,$73,$75
        .byte   $75,$75,$75,$75,$75,$75,$75,$78
; Moves a hand cursor in the open menu window until A picks an item that closes it (carry set, A = item) or B cancels (carry clear). A on the window's top-left corner drags the window
RunMenuWindow:
        lda     #$36
        sta     MMC5_CHR_BANK3
        jsr     SetMenuCursorBounds
        lda     menu_number
        cmp     #$03
        bne     @start_at_corner
        lda     menu3_cursor_x
        sta     menu_cursor_x
        lda     menu3_cursor_y
        sta     menu_cursor_y
        bne     @loop
@start_at_corner:
        lda     menu_cursor_min_x
        sta     menu_cursor_x
        lda     menu_cursor_min_y
        sta     menu_cursor_y
@loop:  jsr     WaitForNmi
        jsr     MoveMenuCursor
        lda     menu_number
        cmp     #$03
        bne     @check_a_released
        lda     menu_cursor_x
        sta     menu3_cursor_x
        lda     menu_cursor_y
        sta     menu3_cursor_y
@check_a_released:
        lda     pad1_held
        and     #$80
        bne     @check_buttons
        jsr     DropWindow
@check_buttons:
        lda     pad1_held
        beq     @next_frame
        lda     pad1_pressed
        beq     @check_drag
        and     #$80
        beq     @check_b
        lda     menu_cursor_y
        lsr     a
        lsr     a
        lsr     a
        cmp     window_y
        beq     @check_corner_column
        jsr     PickMenuItem
        bcc     @next_frame
        pha
        lda     menu_number
        cmp     #$04
        beq     @menu4_close
        jsr     HideAllSprites
        jsr     WaitForNmi
        jsr     SetDefaultChrBanks
        lda     #$00
        sta     menu_cursor_blink
        pla
        sec
        rts

@menu4_close:
        pla
        jmp     @cancel

@check_b:
        lda     pad1_pressed
        and     #$40
        beq     @check_drag
@cancel:jsr     HideAllSprites
        jsr     WaitForNmi
        jsr     SetDefaultChrBanks
        lda     #$00
        sta     menu_cursor_blink
        clc
        rts

@check_drag:
        lda     pad1_held
        and     #$80
        beq     @next_frame
        lda     menu_cursor_y
        lsr     a
        lsr     a
        lsr     a
        cmp     window_y
        bne     @next_frame
@check_corner_column:
        lda     menu_cursor_x
        lsr     a
        lsr     a
        lsr     a
        cmp     window_x
        bne     @next_frame
        jsr     StartWindowDrag
@next_frame:
        jsr     DrawMenuMarks
        jsr     HideUnusedSprites
        jmp     @loop

; Cursor limits in pixels from the window's position and size: $A5/$A6 minimum, $A7/$A8 maximum
SetMenuCursorBounds:
        lda     window_x
        asl     a
        asl     a
        asl     a
        sta     menu_cursor_min_x
        lda     window_y
        asl     a
        asl     a
        asl     a
        sta     menu_cursor_min_y
        lda     window_width
        asl     a
        asl     a
        asl     a
        clc
        adc     menu_cursor_min_x
        bcc     @store_max_x
        lda     #$FF
@store_max_x:
        sta     menu_cursor_max_x
        lda     window_height
        asl     a
        asl     a
        asl     a
        clc
        adc     menu_cursor_min_y
        sta     menu_cursor_max_y
        rts

; Moves the menu cursor $A1/$A2 two pixels per frame with the d-pad, inside the window; blinks it via $0514. While dragging, DragWindowOutline instead
MoveMenuCursor:
        lda     window_dragging
        beq     @not_dragging
        jmp     DragWindowOutline

@not_dragging:
        lda     pad1_held
        and     #$0F
        lsr     a
        bcc     @check_left
        pha
        lda     menu_cursor_x
        clc
        adc     #$02
        bcs     @clamp_right
        cmp     menu_cursor_max_x
        bcc     @store_right
@clamp_right:
        lda     menu_cursor_max_x
        sec
        sbc     #$01
@store_right:
        sta     menu_cursor_x
        pla
@check_left:
        lsr     a
        bcc     @check_down
        pha
        lda     menu_cursor_x
        sec
        sbc     #$02
        bcc     @clamp_left
        cmp     menu_cursor_min_x
        bcs     @store_left
@clamp_left:
        lda     menu_cursor_min_x
@store_left:
        sta     menu_cursor_x
        pla
@check_down:
        lsr     a
        bcc     @check_up
        pha
        lda     menu_cursor_y
        clc
        adc     #$02
        bcs     @clamp_down
        cmp     menu_cursor_max_y
        bcc     @store_down
@clamp_down:
        lda     menu_cursor_max_y
        sec
        sbc     #$01
@store_down:
        sta     menu_cursor_y
        pla
@check_up:
        lsr     a
        bcc     @check_held
        lda     menu_cursor_y
        sec
        sbc     #$02
        bcc     @clamp_up
        cmp     menu_cursor_min_y
        bcs     @store_up
@clamp_up:
        lda     menu_cursor_min_y
@store_up:
        sta     menu_cursor_y
@check_held:
        lda     pad1_held
        beq     @check_blink
        lda     #$FF
        sta     menu_cursor_blink
@check_blink:
        lda     menu_cursor_blink
        bmi     @draw_cursor
        and     #$0F
        cmp     #$0A
        bcs     @advance_blink
@draw_cursor:
        lda     #$00
        sta     sprite_id
        sta     sprite_attr
        lda     menu_cursor_x
        sta     sprite_x
        lda     menu_cursor_y
        sta     sprite_y
        jsr     DrawMetaspriteFlip
@advance_blink:
        ldx     menu_cursor_blink
        bmi     @done
        inx
        cpx     #$20
        bcc     @store_blink
        ldx     #$00
@store_blink:
        stx     menu_cursor_blink
@done:  rts

; Moves $A1/$A2 with the d-pad (kept on screen) and draws the window's four corner sprites there
DragWindowOutline:
        lda     window_width
        asl     a
        asl     a
        asl     a
        eor     #$FF
        clc
        adc     #$01
        sta     tmp0
        lda     window_height
        asl     a
        asl     a
        asl     a
        eor     #$FF
        sec
        sbc     #$1F
        sta     tmp0+1
        lda     pad1_held
        and     #$0F
        lsr     a
        bcc     @check_left
        pha
        lda     menu_cursor_x
        clc
        adc     #$02
        bcs     @clamp_right
        cmp     tmp0
        bcc     @store_right
@clamp_right:
        lda     tmp0
@store_right:
        sta     menu_cursor_x
        pla
@check_left:
        lsr     a
        bcc     @check_down
        pha
        lda     menu_cursor_x
        sec
        sbc     #$02
        bcs     @store_left
        lda     #$00
@store_left:
        sta     menu_cursor_x
        pla
@check_down:
        lsr     a
        bcc     @check_up
        pha
        lda     menu_cursor_y
        clc
        adc     #$02
        bcs     @clamp_down
        cmp     tmp0+1
        bcc     @store_down
@clamp_down:
        lda     tmp0+1
@store_down:
        sta     menu_cursor_y
        pla
@check_up:
        lsr     a
        bcc     @draw_outline
        lda     menu_cursor_y
        sec
        sbc     #$02
        cmp     #$28
        bcs     @store_up
        lda     #$28
@store_up:
        sta     menu_cursor_y
@draw_outline:
        lda     #$00
        sta     sprite_id
        sta     sprite_attr
        lda     menu_cursor_x
        sta     sprite_x
        lda     menu_cursor_y
        sta     sprite_y
        jsr     DrawMetaspriteFlip
        lda     window_width
        sec
        sbc     #$01
        asl     a
        asl     a
        asl     a
        clc
        adc     menu_cursor_x
        sta     tmp0
        lda     window_height
        sec
        sbc     #$01
        asl     a
        asl     a
        asl     a
        clc
        adc     menu_cursor_y
        sta     tmp0+1
        ldx     oam_used
        ldy     #$00
        lda     menu_cursor_y
        sta     oam_buffer,x
        inx
        lda     WindowCornerTiles,y
        iny
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     menu_cursor_x
        sta     oam_buffer,x
        inx
        lda     menu_cursor_y
        sta     oam_buffer,x
        inx
        lda     WindowCornerTiles,y
        iny
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     tmp0
        sta     oam_buffer,x
        inx
        lda     tmp0+1
        sta     oam_buffer,x
        inx
        lda     WindowCornerTiles,y
        iny
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     menu_cursor_x
        sta     oam_buffer,x
        inx
        lda     tmp0+1
        sta     oam_buffer,x
        inx
        lda     WindowCornerTiles,y
        iny
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     tmp0
        sta     oam_buffer,x
        inx
        stx     oam_used
        rts

; $A9 = $FF
StartWindowDrag:
        lda     #$FF
        sta     window_dragging
        rts

; Sprite tiles for the four corners of a dragged window
WindowCornerTiles:
        .byte   $E0,$E1,$E2,$E3
; When a drag ends: if the place changed, closes the window, stores its new tile position in $0744 and reopens it there; clears $A9
DropWindow:
        lda     window_dragging
        bne     @dragging
        rts

@dragging:
        jsr     HideAllSprites
        lda     menu_cursor_x
        and     #$F8
        cmp     menu_cursor_min_x
        bne     @moved
        lda     menu_cursor_y
        and     #$F8
        cmp     menu_cursor_min_y
        beq     @done
@moved: jsr     CloseWindow
        lda     window_type
        asl     a
        tax
        lda     menu_cursor_x
        and     #$F8
        sta     menu_cursor_x
        lsr     a
        lsr     a
        lsr     a
        sta     window_positions,x
        sta     window_x
        inx
        lda     menu_cursor_y
        and     #$F8
        sta     menu_cursor_y
        lsr     a
        lsr     a
        lsr     a
        sta     window_positions,x
        sta     window_y
        jsr     OpenWindow
        jsr     SetMenuCursorBounds
@done:  lda     #$00
        sta     window_dragging
        rts

; Hit-tests the cursor against the window's 3x3-tile item boxes. Window 0 sets game_speed, 1 toggles a $060A bit, 2 toggles a $33 bit, 4 far-calls bank $03 $AF52; others return carry set with A = item
PickMenuItem:
        lda     menu_cursor_x
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     window_x
        sta     tmp0
        lda     menu_cursor_y
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     window_y
        sta     tmp0+1
        ldy     window_type
        ldx     MenuItemCounts,y
        lda     MenuItemBoxesLo,y
        sta     tmp2
        lda     MenuItemBoxesHi,y
        sta     tmp2+1
        ldy     #$00
        sty     tmp4+1
@next_box:
        lda     (tmp2),y
        clc
        adc     #$03
        sta     tmp4
        lda     tmp0
        cmp     (tmp2),y
        bcc     @miss_x
        cmp     tmp4
        bcs     @miss_x
        iny
        lda     (tmp2),y
        clc
        adc     #$03
        sta     tmp4
        lda     tmp0+1
        cmp     (tmp2),y
        bcc     @miss_y
        cmp     tmp4
        bcs     @miss_y
        ldx     window_type
        cpx     #$04
        beq     @save_menu
        pha
        jsr     PlaySfx01
        pla
        cpx     #$00
        beq     @set_speed
        dex
        beq     @toggle_option
        dex
        beq     @toggle_disaster
        lda     tmp4+1
        sec
        rts

@miss_x:iny
@miss_y:iny
        inc     tmp4+1
        dex
        bne     @next_box
        clc
        rts

@set_speed:
        lda     tmp4+1
        sta     game_speed
        clc
        rts

@toggle_option:
        ldx     tmp4+1
        lda     option_flags
        eor     MenuToggleBits,x
        sta     option_flags
        and     #$08
        bne     @music_on
        lda     #$80
        bne     @request_song
@music_on:
        ldy     city_class
        lda     CityClassSongs,y
@request_song:
        cmp     current_song
        beq     @done
        sta     music_request
@done:  clc
        rts

@toggle_disaster:
        ldx     tmp4+1
        lda     disaster_request
        eor     MenuToggleBits,x
        sta     disaster_request
        clc
        rts

@save_menu:
        ldx     tmp4+1
        farcall RunSaveMenuChoice, $F7, $F3
        lda     #$00
        sta     window_slot
        rts

; music_request value for each city_class, used when the music option is switched back on
CityClassSongs:
        .byte   $08,$20,$41,$42,$44,$48
; Bit masks $01-$20 toggled by the items of menu windows 1 and 2
MenuToggleBits:
        .byte   $01,$02,$04,$08,$10,$20
; Number of item boxes in menu windows 0-5
MenuItemCounts:
        .byte   $04,$04,$06,$06,$04,$01
; Low bytes of pointers to each menu window's item boxes (x,y pairs at $935D-$938E)
MenuItemBoxesLo:
        .byte   $5D,$65,$6D,$79,$85,$8D
; High bytes of the same pointers; the 50 bytes of item boxes follow
MenuItemBoxesHi:
        .byte   $93,$93,$93,$93,$93,$93,$02,$04
        .byte   $08,$04,$02,$09,$08,$09,$02,$04
        .byte   $08,$04,$02,$0A,$08,$0A,$02,$04
        .byte   $06,$04,$0A,$04,$02,$09,$06,$09
        .byte   $0A,$09,$02,$04,$0A,$04,$02,$09
        .byte   $06,$04,$06,$09,$0A,$09,$03,$04
        .byte   $08,$04,$03,$09,$08,$09,$01,$01
; Draws a mark sprite on each item that is on: menu 0 the current game_speed, menu 1 the set bits 0-3 of $060A, menu 2 the set bits 0-5 of $33
DrawMenuMarks:
        lda     window_x
        asl     a
        asl     a
        asl     a
        sta     mark_base_x
        lda     window_y
        asl     a
        asl     a
        asl     a
        sta     mark_base_y
        ldx     window_type
        beq     @menu0_speed
        dex
        beq     @menu1_options
        dex
        beq     @menu2_disasters
        rts

@menu0_speed:
        ldx     game_speed
        lda     SpeedMarkX,x
        clc
        adc     mark_base_x
        sta     sprite_x
        lda     SpeedMarkY,x
        clc
        adc     mark_base_y
        sta     sprite_y
        lda     #$05
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

@menu1_options:
        lda     option_flags
        ldx     #$00
@next_option_bit:
        lsr     a
        bcc     @next_option
        pha
        txa
        pha
        lda     Menu1MarkX,x
        clc
        adc     mark_base_x
        sta     sprite_x
        lda     Menu1MarkY,x
        clc
        adc     mark_base_y
        sta     sprite_y
        lda     #$05
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jsr     DrawMetaspriteFlip
        pla
        tax
        pla
@next_option:
        inx
        cpx     #$04
        bcc     @next_option_bit
        rts

@menu2_disasters:
        lda     disaster_request
        ldx     #$00
@next_disaster_bit:
        lsr     a
        bcc     @next_disaster
        pha
        txa
        pha
        lda     Menu2MarkX,x
        clc
        adc     mark_base_x
        sta     sprite_x
        lda     Menu2MarkY,x
        clc
        adc     mark_base_y
        sta     sprite_y
        lda     #$05
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jsr     DrawMetaspriteFlip
        pla
        tax
        pla
@next_disaster:
        inx
        cpx     #$06
        bcc     @next_disaster_bit
        rts

; Mark X offsets for menu 0, by game_speed
SpeedMarkX:
        .byte   $14,$44,$14,$44
; Mark Y offsets for menu 0
SpeedMarkY:
        .byte   $18,$18,$40,$40
; Mark X offsets for menu 1, by bit of $060A
Menu1MarkX:
        .byte   $14,$44,$14,$44
; Mark Y offsets for menu 1
Menu1MarkY:
        .byte   $18,$18,$48,$48
; Mark X offsets for menu 2, by bit of $33
Menu2MarkX:
        .byte   $14,$34,$54,$14,$34,$54
; Mark Y offsets for menu 2
Menu2MarkY:
        .byte   $18,$18,$18,$40,$40,$40
; Opens window $8A,x at tile ($93,x, $95,x) in slot $89 one line per frame, saving what it covers. Sets sfx_request $40 and maps bank $02 while it runs
OpenWindow:
        lda     #$40
        sta     sfx_request
        jsr     MapBank02
@loop:  jsr     OpenWindowStep
        jsr     WaitForNmi
        lda     window_opening
        bne     @loop
        jsr     RestoreBankA000
        rts

; Queues the next line of the opening window; clears $85 after the last one
OpenWindowStep:
        lda     #$00
        sta     window_save_request
        lda     window_opening
        bne     @started
        lda     #$FF
        sta     window_opening
        lda     #$00
        sta     window_line
@started:
        jsr     QueuesBusy
        bcc     @queues_free
        rts

@queues_free:
        ldx     window_slot
        jsr     LoadWindowShape
        bcs     @bad_shape
        lda     window_by_columns,x
        bne     @by_columns
        lda     window_line
        cmp     window_height,x
        bcc     @queue_row
        lda     #$00
        sta     window_opening
        rts

@queue_row:
        jsr     CopyWindowLine
        jsr     WindowRowAddress
        jsr     RequestWindowSave
        jsr     QueueWindowRowTiles
        jsr     QueueWindowRowExram
        rts

@by_columns:
        lda     window_line
        cmp     window_width,x
        bcc     @queue_column
        lda     #$00
        sta     window_opening
        rts

@queue_column:
        jsr     CopyWindowLine
        jsr     WindowColumnAddress
        jsr     RequestWindowSave
        jsr     QueueWindowColumnTiles
        jsr     QueueWindowColumnExram
        rts

@bad_shape:
        brk
; Closes the window in slot $89 one line per frame, putting back the saved background. Sets sfx_request $20 and maps bank $02 while it runs
CloseWindow:
        lda     #$20
        sta     sfx_request
        jsr     MapBank02
@loop:  jsr     CloseWindowStep
        jsr     WaitForNmi
        lda     window_closing
        bne     @loop
        jsr     RestoreBankA000
        rts

; Queues the next saved line (last line first); clears $86 after the first one
CloseWindowStep:
        ldx     window_slot
        lda     #$00
        sta     window_save_request
        lda     window_closing
        bne     @started
        lda     #$FF
        sta     window_closing
        lda     window_height,x
        ldy     window_by_columns,x
        beq     @set_last_line
        lda     window_width,x
@set_last_line:
        sec
        sbc     #$01
        sta     window_line
@started:
        jsr     QueuesBusy
        bcc     @queues_free
        rts

@queues_free:
        lda     window_by_columns,x
        bne     @by_columns
        jsr     WindowRowAddress
        jsr     QueueSavedRowTiles
        jsr     QueueSavedRowExram
        dec     window_line
        bpl     @more_rows
        lda     #$00
        sta     window_closing
@more_rows:
        rts

@by_columns:
        jsr     WindowColumnAddress
        jsr     QueueSavedColumnTiles
        jsr     QueueSavedColumnExram
        dec     window_line
        bpl     @more_columns
        lda     #$00
        sta     window_closing
@more_columns:
        rts

; Maps bank $02 at $A000, keeping the old bank in $84
MapBank02:
        lda     #$FF
        sta     bankswitch_lock
        lda     bank_A000
        sta     saved_bank_A000
        lda     #$F2
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     #$00
        sta     bankswitch_lock
        rts

; Undoes MapBank02
RestoreBankA000:
        lda     #$FF
        sta     bankswitch_lock
        lda     saved_bank_A000
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     #$00
        sta     bankswitch_lock
        rts

; From bank $02 tables by window type: width $8F,x, height $91,x, direction $8D,x and line length $97,x. Carry set if the size is over 16
LoadWindowShape:
        ldy     window_type,x
        lda     $A867,y
        sta     window_width,x
        cmp     #$11
        bcs     @too_big
        lda     $A87A,y
        sta     window_height,x
        cmp     #$11
        bcs     @too_big
        lda     $A88D,y
        sta     window_by_columns,x
        lda     PartOriginOffsetWords+4,y
        sta     window_line_length,x
        rts

@too_big:
        sec
        rts

; Copies line $8C of the window's tiles and ExRAM bytes from bank $02 to $0700/$0720
CopyWindowLine:
        ldy     window_type,x
        lda     $A8B3,y
        sta     tmp0
        lda     $A8C6,y
        sta     tmp0+1
        lda     $A8D9,y
        sta     tmp2
        lda     $A8EC,y
        sta     tmp2+1
        lda     window_line_length,x
        sta     tmp4
        ldy     window_line
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        tay
        txa
        pha
        ldx     #$00
@loop:  lda     (tmp0),y
        sta     tile_buffer,x
        lda     (tmp2),y
        iny
        sta     row_exram,x
        inx
        dec     tmp4
        bne     @loop
        pla
        tax
        rts

; Nametable address $99/$9A of window row $8C, relative to the scroll, and its split at the right edge ($9D/$9E)
WindowRowAddress:
        lda     fixed_screen
        beq     @scrolled
        jmp     WindowRowAddressFixed

@scrolled:
        lda     scroll_x
        lsr     a
        clc
        adc     window_x,x
        cmp     #$20
        bcc     @column_ok
        sbc     #$20
@column_ok:
        sta     tmp0
        lda     scroll_y
        lsr     a
        sec
        sbc     #$07
        bcs     @top_row_ok
        adc     #$1E
@top_row_ok:
        clc
        adc     window_y,x
        adc     window_line
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     window_line_addr
        sty     window_line_addr+1
        and     #$1F
        sta     tmp0
        adc     window_line_length,x
        cmp     #$20
        bcc     @no_split
        lda     #$20
        sbc     tmp0
        sta     window_line_run
        lda     window_line_length,x
        sec
        sbc     window_line_run
        sta     window_line_rest
        rts

@no_split:
        lda     window_line_length,x
        sta     window_line_run
        lda     #$00
        sta     window_line_rest
        rts

; Like WindowRowAddress but for the unscrolled nametable at $2400 (used when $012D is set)
WindowRowAddressFixed:
        lda     window_x,x
        sta     tmp0
        lda     window_y,x
        clc
        adc     window_line
        ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     window_line_addr
        tya
        ora     #$04
        sta     window_line_addr+1
        lda     window_line_length,x
        sta     window_line_run
        lda     #$00
        sta     window_line_rest
        rts

; Nametable address $99/$9A of window column $8C, relative to the scroll, and its split at the bottom edge ($9D/$9E)
WindowColumnAddress:
        lda     fixed_screen
        beq     @scrolled
        jmp     WindowColumnAddressFixed

@scrolled:
        lda     scroll_x
        lsr     a
        clc
        adc     window_x,x
        cmp     #$20
        bcc     @column_ok
        sbc     #$20
@column_ok:
        clc
        adc     window_line
        cmp     #$20
        bcc     @line_column_ok
        sbc     #$20
@line_column_ok:
        sta     tmp0
        lda     scroll_y
        lsr     a
        sec
        sbc     #$07
        bcs     @top_row_ok
        adc     #$1E
@top_row_ok:
        clc
        adc     window_y,x
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:pha
        ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     window_line_addr
        sty     window_line_addr+1
        pla
        sta     tmp0
        lda     #$1E
        sec
        sbc     tmp0
        cmp     window_line_length,x
        bcs     @no_split
        sta     window_line_run
        lda     window_line_length,x
        sec
        sbc     window_line_run
        sta     window_line_rest
        rts

@no_split:
        lda     window_line_length,x
        sta     window_line_run
        lda     #$00
        sta     window_line_rest
        rts

; Like WindowColumnAddress but for the unscrolled nametable at $2400 (used when $012D is set)
WindowColumnAddressFixed:
        lda     window_x,x
        clc
        adc     window_line
        sta     tmp0
        lda     window_y,x
        ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     window_line_addr
        tya
        ora     #$04
        sta     window_line_addr+1
        lda     window_line_length,x
        sta     window_line_run
        lda     #$00
        sta     window_line_rest
        rts

; $87 = $FF: the next NMI and IRQ copy the nametable and ExRAM line about to be covered to work RAM ($7C40.. / $7E20..) and advance $8C
RequestWindowSave:
        lda     #$FF
        sta     window_save_request
        rts

; Queues $0700 as a row at $99/$9A
QueueWindowRowTiles:
        ldy     ppu_queue_write
        ldx     #$00
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ppu_queue,y
        iny
        lda     window_line_addr+1
        ora     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        sta     ppu_queue,y
        iny
@next_tile:
        lda     tile_buffer,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp0
        bne     @next_tile
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     window_line_addr
        and     #$E0
        sta     ppu_queue,y
        iny
        lda     window_line_addr+1
        ora     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        sta     ppu_queue,y
        iny
        lda     #$00
        sta     tmp0+1
        beq     @next_tile
@done:  sty     ppu_queue_write
        rts

; Queues $0700 as a column at $99/$9A
QueueWindowColumnTiles:
        ldy     ppu_queue_write
        ldx     #$00
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ppu_queue,y
        iny
        lda     window_line_addr+1
        ora     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        ora     #$80
        sta     ppu_queue,y
        iny
@next_tile:
        lda     tile_buffer,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp0
        bne     @next_tile
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     window_line_addr
        and     #$1F
        sta     ppu_queue,y
        iny
        lda     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        ora     #$80
        sta     ppu_queue,y
        iny
        lda     #$00
        sta     tmp0+1
        beq     @next_tile
@done:  sty     ppu_queue_write
        rts

; Queues $0720 as a row of ExRAM bytes at $99/$9A
QueueWindowRowExram:
        ldy     ram_queue_write
        ldx     #$00
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ram_queue,y
        iny
        lda     window_line_addr+1
        ora     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        sta     ram_queue,y
        iny
@next_byte:
        lda     row_exram,x
        inx
        sta     ram_queue,y
        iny
        dec     tmp0
        bne     @next_byte
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     window_line_addr
        and     #$E0
        sta     ram_queue,y
        iny
        lda     window_line_addr+1
        ora     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        sta     ram_queue,y
        iny
        lda     #$00
        sta     tmp0+1
        beq     @next_byte
@done:  sty     ram_queue_write
        rts

; Queues $0720 as a column of ExRAM bytes at $99/$9A
QueueWindowColumnExram:
        ldy     ram_queue_write
        ldx     #$00
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ram_queue,y
        iny
        lda     window_line_addr+1
        ora     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        ora     #$80
        sta     ram_queue,y
        iny
@next_byte:
        lda     row_exram,x
        inx
        sta     ram_queue,y
        iny
        dec     tmp0
        bne     @next_byte
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     window_line_addr
        and     #$1F
        sta     ram_queue,y
        iny
        lda     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        ora     #$80
        sta     ram_queue,y
        iny
        lda     #$00
        sta     tmp0+1
        beq     @next_byte
@done:  sty     ram_queue_write
        rts

; Queues saved line $8C (16 bytes a line, $7C40 or $7D40 by slot) as a row of tiles
QueueSavedRowTiles:
        ldx     ppu_queue_write
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ppu_queue,x
        inx
        lda     window_line_addr+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        sta     ppu_queue,x
        inx
@next_tile:
        lda     window_slot
        beq     @slot0
        lda     $7D40,y
        jmp     @queue_tile

@slot0: lda     window_save_tiles,y
@queue_tile:
        iny
        sta     ppu_queue,x
        inx
        dec     tmp0
        bne     @next_tile
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     window_line_addr
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     window_line_addr+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        sta     ppu_queue,x
        inx
        jmp     @next_tile

@done:  stx     ppu_queue_write
        rts

; Same as QueueSavedRowTiles, written as a column
QueueSavedColumnTiles:
        ldx     ppu_queue_write
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ppu_queue,x
        inx
        lda     window_line_addr+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        ora     #$80
        sta     ppu_queue,x
        inx
@next_tile:
        lda     window_slot
        beq     @slot0
        lda     $7D40,y
        jmp     @queue_tile

@slot0: lda     window_save_tiles,y
@queue_tile:
        iny
        sta     ppu_queue,x
        inx
        dec     tmp0
        bne     @next_tile
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     window_line_addr
        and     #$1F
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        ora     #$80
        sta     ppu_queue,x
        inx
        jmp     @next_tile

@done:  stx     ppu_queue_write
        rts

; Queues saved ExRAM line $8C ($7E20 or $7F20 by slot) as a row
QueueSavedRowExram:
        ldx     ram_queue_write
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ram_queue,x
        inx
        lda     window_line_addr+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        sta     ram_queue,x
        inx
@next_byte:
        lda     window_slot
        beq     @slot0
        lda     $7F20,y
        jmp     @queue_byte

@slot0: lda     window_save_exram,y
@queue_byte:
        iny
        sta     ram_queue,x
        inx
        dec     tmp0
        bne     @next_byte
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     window_line_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     window_line_addr+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        sta     ram_queue,x
        inx
        jmp     @next_byte

@done:  stx     ram_queue_write
        rts

; Same as QueueSavedRowExram, written as a column
QueueSavedColumnExram:
        ldx     ram_queue_write
        lda     window_line
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     window_line_run
        sta     tmp0
        lda     window_line_rest
        sta     tmp0+1
        lda     window_line_addr
        sta     ram_queue,x
        inx
        lda     window_line_addr+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        ora     #$80
        sta     ram_queue,x
        inx
@next_byte:
        lda     window_slot
        beq     @slot0
        lda     $7F20,y
        jmp     @queue_byte

@slot0: lda     window_save_exram,y
@queue_byte:
        iny
        sta     ram_queue,x
        inx
        dec     tmp0
        bne     @next_byte
        lda     tmp0+1
        beq     @done
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     window_line_addr
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        ora     #$80
        sta     ram_queue,x
        inx
        jmp     @next_byte

@done:  stx     ram_queue_write
        rts

; Reads the three scaled demand values at $0502-$0504 (see bank $0A)
DrawDemandMeter:
        ldx     #$00
        jsr     BuildDemandColumn1
        jsr     BuildDemandColumn2
        jsr     BuildDemandColumn3
        jsr     DemandMeterAddress
        jsr     QueueDemandMeter
        rts

; Puts the 5 tiles for $0502 in $0700,x (label tile $80, tile base $80)
BuildDemandColumn1:
        lda     demand_meter_values
        ldy     #$80
        sty     tmp0+1
        ldy     #$80
        bne     BuildDemandColumn
; Puts the 5 tiles for $0503 in $0700,x (label tile $81, tile base $80)
BuildDemandColumn2:
        lda     demand_meter_values+1
        ldy     #$80
        sty     tmp0+1
        ldy     #$81
        bne     BuildDemandColumn
; Puts the 5 tiles for $0504 in $0700,x (label tile $82, tile base 0); positive values fill the two tiles above the label, negative the two below
BuildDemandColumn3:
        lda     demand_meter_values+2
        ldy     #$00
        sty     tmp0+1
        ldy     #$82
; Shared tail of BuildDemandColumn1-3: A = signed demand, Y = label tile, tmp0+1 = tile base. Puts 5 tiles at $0700,x: two bar tiles above the label for a positive value, the label, two bar tiles below it for a negative one
BuildDemandColumn:
        sty     tmp0
        and     #$FF
        bmi     @negative
        pha
        sec
        sbc     #$08
        bcs     @top_tile
        lda     #$00
@top_tile:
        tay
        lda     DemandBarOuterUp,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        pla
        cmp     #$09
        bcc     @upper_tile
        lda     #$08
@upper_tile:
        tay
        lda     DemandBarInnerUp,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     tmp0
        sta     tile_buffer,x
        inx
        ldy     #$00
        lda     DemandBarInnerDown,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     DemandBarOuterDown,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        rts

@negative:
        eor     #$FF
        clc
        adc     #$01
        pha
        pha
        ldy     #$00
        lda     DemandBarOuterUp,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     DemandBarInnerUp,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     tmp0
        sta     tile_buffer,x
        inx
        pla
        sec
        sbc     #$08
        bcs     @bottom_tile
        lda     #$00
@bottom_tile:
        tay
        lda     DemandBarOuterDown,y
        clc
        adc     tmp0+1
        sta     tile_buffer+1,x
        pla
        cmp     #$09
        bcc     @lower_tile
        lda     #$08
@lower_tile:
        tay
        lda     DemandBarInnerDown,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        inx
        rts

; Nametable address (tmp0) of the 3x5-tile meter in the left panel (15 rows down, 2 columns in) and its splits (tmp2 rows, tmp4 columns)
DemandMeterAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$0F
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp0+1
        clc
        adc     #$04
        cmp     #$1E
        bcc     @no_bottom_split
        sbc     #$1D
        sta     tmp2+1
        lda     #$05
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @calc_column
@no_bottom_split:
        lda     #$05
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@calc_column:
        lda     scroll_x
        lsr     a
        clc
        adc     #$02
        cmp     #$20
        bcc     @column_ok
        sbc     #$20
@column_ok:
        sta     tmp0
        clc
        adc     #$02
        cmp     #$20
        bcc     @no_right_split
        sbc     #$1F
        sta     tmp4+1
        lda     #$03
        sec
        sbc     tmp4+1
        sta     tmp4
        bne     @calc_address
@no_right_split:
        lda     #$03
        sta     tmp4
        lda     #$00
        sta     tmp4+1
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

; Queues the meter from $0700 as three 5-tile columns
QueueDemandMeter:
        ldx     #$00
        ldy     ppu_queue_write
@next_column:
        lda     tmp2+1
        sta     tmp6+1
        lda     tmp0
        sta     ppu_queue,y
        iny
        lda     tmp0+1
        sta     ppu_queue,y
        iny
        lda     tmp2
        sta     tmp6
        ora     #$80
        sta     ppu_queue,y
        iny
@next_tile:
        lda     tile_buffer,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp6
        bne     @next_tile
        lda     tmp6+1
        beq     @column_done
        sta     tmp6
        lda     #$00
        sta     tmp6+1
        lda     tmp0
        and     #$1F
        sta     ppu_queue,y
        iny
        lda     #$20
        sta     ppu_queue,y
        iny
        lda     tmp6
        ora     #$80
        sta     ppu_queue,y
        iny
        jmp     @next_tile

@column_done:
        dec     tmp4
        beq     @wrap_to_left_edge
        inc     tmp0
        jmp     @next_column

@wrap_to_left_edge:
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     @next_column

@done:  sty     ppu_queue_write
        rts

; While $AC is set and the queues are free: queues the ExRAM bytes of all 14 tool icons by their 2-bit state in $AD-$B0, then clears $AC
RecolorToolbar:
        lda     toolbar_recolor
        beq     @done
        jsr     QueuesBusy
        bcs     @done
        lda     tool_states
        sta     tmp4
        lda     tool_states+1
        sta     tmp4+1
        lda     tool_states+2
        sta     tmp6
        lda     tool_states+3
        sta     tmp6+1
        lda     #$0D
        sta     tmp2+1
@next_tool:
        jsr     NextToolStateBits
        bcc     @not_disabled
        jsr     RecolorToolIconDisabled
        jmp     @tool_done

@not_disabled:
        and     #$FF
        bpl     @normal
        jsr     RecolorToolIconAlt
        jmp     @tool_done

@normal:jsr     RecolorToolIconNormal
@tool_done:
        dec     tmp2+1
        bpl     @next_tool
        lda     #$00
        sta     toolbar_recolor
@done:  rts

; Shifts the next tool's two state bits out of tmp4/tmp6: carry = high bit, A bit 7 = low bit
NextToolStateBits:
        lsr     tmp6+1
        ror     tmp6
        ror     tmp4+1
        ror     tmp4
        ror     a
        lsr     tmp6+1
        ror     tmp6
        ror     tmp4+1
        ror     tmp4
        rts

; Tool state 00: ExRAM set at bank $0D $B698
RecolorToolIconNormal:
        lda     tmp2+1
        jsr     ToolIconExramAddress
        lda     tmp2+1
        jsr     TimesFourToY
        lda     #$98
        sta     icon_exram_ptr
        lda     #$B6
        sta     icon_exram_ptr+1
        jsr     QueueToolIconExram
        rts

; Tool state 01: ExRAM set at bank $0D $B6D0
RecolorToolIconAlt:
        lda     tmp2+1
        jsr     ToolIconExramAddress
        lda     tmp2+1
        jsr     TimesFourToY
        lda     #$D0
        sta     icon_exram_ptr
        lda     #$B6
        sta     icon_exram_ptr+1
        jsr     QueueToolIconExram
        rts

; Tool state 1x (the bit IsToolDisabled tests): ExRAM set at bank $0D $B708
RecolorToolIconDisabled:
        lda     tmp2+1
        jsr     ToolIconExramAddress
        lda     tmp2+1
        jsr     TimesFourToY
        lda     #$08
        sta     icon_exram_ptr
        lda     #$B7
        sta     icon_exram_ptr+1
        jsr     QueueToolIconExram
        rts

; ExRAM address $B4/$B5 of tool icon A (2x2 tiles, two icons per row) and edge-wrap flags in $B6
ToolIconExramAddress:
        ldy     #$00
        pha
        and     #$FE
        sta     tmp0
        lda     scroll_y
        lsr     a
        sec
        adc     tmp0
        cmp     #$1E
        bcc     @row_ok
        sec
        sbc     #$1E
@row_ok:ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0+1
        pla
        and     #$01
        asl     a
        adc     #$02
        sta     tmp2
        lda     scroll_x
        lsr     a
        clc
        adc     tmp2
        and     #$1F
        cmp     #$1F
        bne     @check_bottom_edge
        iny
        iny
@check_bottom_edge:
        clc
        adc     tmp0+1
        sta     icon_exram_addr
        txa
        ora     #$5C
        sta     icon_exram_addr+1
        cmp     #$5F
        bne     @store_wrap_flags
        lda     icon_exram_addr
        cmp     #$A0
        bcc     @store_wrap_flags
        iny
@store_wrap_flags:
        sty     icon_wrap_flags
        rts

; Y = A * 4 (offset of a tool's 4 bytes in an ExRAM set)
TimesFourToY:
        asl     a
        asl     a
        tay
        rts

; Queues the four ExRAM bytes ($B2),y at $B4/$B5, handling the right and bottom wrap
QueueToolIconExram:
        ldx     ram_queue_write
        lda     icon_exram_addr
        sta     ram_queue,x
        inx
        lda     icon_exram_addr+1
        sta     ram_queue,x
        inx
        lda     icon_wrap_flags
        and     #$02
        bne     @split_at_right_edge
        lda     #$02
        sta     ram_queue,x
        inx
        jsr     QueueTwoIconBytes
        lda     icon_wrap_flags
        lsr     a
        bcs     @second_row_wraps
        lda     icon_exram_addr
        clc
        adc     #$20
        sta     ram_queue,x
        inx
        lda     icon_exram_addr+1
        adc     #$00
        sta     ram_queue,x
        inx
        jmp     @second_row

@second_row_wraps:
        lda     icon_exram_addr
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
@second_row:
        lda     #$02
        sta     ram_queue,x
        inx
        jsr     QueueTwoIconBytes
        stx     ram_queue_write
        rts

@split_at_right_edge:
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        lda     icon_exram_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     icon_exram_addr+1
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        lda     icon_wrap_flags
        lsr     a
        bcs     @split_second_row_wraps
        lda     icon_exram_addr
        clc
        adc     #$20
        sta     icon_exram_addr
        lda     icon_exram_addr+1
        adc     #$00
        sta     icon_exram_addr+1
        bne     @split_second_row
@split_second_row_wraps:
        lda     icon_exram_addr
        and     #$1F
        sta     icon_exram_addr
        lda     #$5C
        sta     icon_exram_addr+1
@split_second_row:
        lda     icon_exram_addr
        sta     ram_queue,x
        inx
        lda     icon_exram_addr+1
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        lda     icon_exram_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     icon_exram_addr+1
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        stx     ram_queue_write
        rts

; Copies ($B2),y and the next byte to ram_queue,x
QueueTwoIconBytes:
        lda     (icon_exram_ptr),y
        iny
        sta     ram_queue,x
        inx
; Copies ($B2),y to ram_queue,x
QueueOneIconByte:
        lda     (icon_exram_ptr),y
        iny
        sta     ram_queue,x
        inx
        rts

; While $53 is set and the queues are free: queues one row of the map rectangle $54-$57 (tiles and ExRAM); after the last row swaps in the waiting rectangle (bank $0D $A11A)
RedrawMapRectRow:
        jsr     QueuesBusy
        bcs     @done
        lda     redraw_rect
        beq     @done
        jsr     ClipMapRect
        lda     ppu_queue_write
        sta     rect_ppu_write
        lda     ram_queue_write
        sta     rect_ram_write
@next_row:
        jsr     MapRectRowAddress
        jsr     QueueMapRowHeaders
        sec
@next_cell:
        jsr     GetCellGfx
        jsr     QueueCellGfx
        jsr     NextMapRectCell
        bcc     @next_cell
        jsr     NextMapRectRow
        bcc     @next_row
        jsr     FinishMapRect
        lda     rect_ppu_write
        sta     ppu_queue_write
        lda     rect_ram_write
        sta     ram_queue_write
@done:  rts

; lda #0 / sta $53 / rts: would clear the redraw_rect flag. Nothing refers to it
UnusedCancelMapRedraw:
        lda     #$00
        sta     redraw_rect
        rts

; Carry set if the PPU queue or the RAM queue still holds data
QueuesBusy:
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

; Clips $54-$57 to the map view and works out its screen column $58 and row $59; $64 = rows this call (at most 1), $65 = $FF if more remain
ClipMapRect:
        lda     redraw_rect+3
        bpl     @clamp_top_to_view
        lda     #$00
@clamp_top_to_view:
        cmp     view_y
        bcs     @store_top
        lda     view_y
@store_top:
        sta     redraw_rect+3
        sec
        sbc     view_y
        sta     rect_screen_y
        lda     redraw_rect+4
        sec
        sbc     view_y
        cmp     #$15
        bcc     @clip_left
        lda     #$14
        clc
        adc     view_y
        sta     redraw_rect+4
@clip_left:
        lda     redraw_rect+1
        bpl     @clamp_left_to_view
        lda     #$00
@clamp_left_to_view:
        cmp     view_x
        bcs     @store_left
        lda     view_x
@store_left:
        sta     redraw_rect+1
        sec
        sbc     view_x
        clc
        adc     #$07
        sta     rect_screen_x
        lda     redraw_rect+2
        sec
        sbc     view_x
        cmp     #$19
        bcc     @count_rows
        lda     #$18
        clc
        adc     view_x
        sta     redraw_rect+2
@count_rows:
        ldx     #$00
        lda     redraw_rect+4
        sec
        sbc     redraw_rect+3
        adc     #$00
        cmp     #$02
        bcc     @store_row_count
        lda     #$01
        ldx     #$FF
@store_row_count:
        sta     rect_rows
        stx     rect_more_rows
        clc
        rts

; sec / rts. Nothing refers to it
UnusedSecRts:
        sec
        rts

; Nametable ($66/$67) and ExRAM ($68/$69) address of the rectangle's current row, its split at the right edge ($6A/$6B), and the map cell $5A/$5B
MapRectRowAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     rect_screen_y
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     scroll_x
        lsr     a
        clc
        adc     rect_screen_x
        and     #$1F
        pha
        clc
        adc     tmp0
        sta     rect_nt_addr
        sta     rect_exram_addr
        txa
        ora     #$20
        sta     rect_nt_addr+1
        txa
        ora     #$5C
        sta     rect_exram_addr+1
        pla
        eor     #$FF
        sec
        adc     #$20
        sta     tmp0
        lda     redraw_rect+2
        sec
        sbc     redraw_rect+1
        clc
        adc     #$01
        cmp     tmp0
        beq     @no_split
        bcc     @no_split
        sbc     tmp0
        sta     rect_run_rest
        lda     tmp0
        sta     rect_run
        jmp     @set_first_cell

@no_split:
        sta     rect_run
        lda     #$00
        sta     rect_run_rest
@set_first_cell:
        lda     redraw_rect+1
        sta     tile_x
        lda     redraw_rect+3
        sta     tile_y
        rts

; Starts a run in both queues at $66/$67 and $68/$69 with length $6A
QueueMapRowHeaders:
        ldx     rect_ppu_write
        lda     rect_nt_addr
        sta     ppu_queue,x
        inx
        lda     rect_nt_addr+1
        sta     ppu_queue,x
        inx
        lda     rect_run
        sta     ppu_queue,x
        inx
        stx     rect_ppu_write
        ldx     rect_ram_write
        lda     rect_exram_addr
        sta     ram_queue,x
        inx
        lda     rect_exram_addr+1
        sta     ram_queue,x
        inx
        lda     rect_run
        sta     ram_queue,x
        inx
        stx     rect_ram_write
        rts

; Appends $6C to the PPU run and $6D to the RAM run
QueueCellGfx:
        ldx     rect_ppu_write
        lda     tile_chr
        sta     ppu_queue,x
        inx
        stx     rect_ppu_write
        ldx     rect_ram_write
        lda     tile_exram
        sta     ram_queue,x
        inx
        stx     rect_ram_write
        rts

; Steps to the next cell; starts a new run at the left edge when the row wraps. Carry set at the end of the row
NextMapRectCell:
        inc     tile_x
        dec     rect_run
        bne     @more
        lda     rect_run_rest
        beq     @row_done
        sta     rect_run
        lda     #$00
        sta     rect_run_rest
        ldx     rect_ppu_write
        lda     rect_nt_addr
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     rect_nt_addr+1
        sta     ppu_queue,x
        inx
        lda     rect_run
        sta     ppu_queue,x
        inx
        stx     rect_ppu_write
        ldx     rect_ram_write
        lda     rect_exram_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     rect_exram_addr+1
        sta     ram_queue,x
        inx
        lda     rect_run
        sta     ram_queue,x
        inx
        stx     rect_ram_write
@more:  clc
        rts

@row_done:
        sec
        rts

; Map cell $5A/$5B -> tile $6C and ExRAM byte $6D. Carry clear continues from the last cell's pointer $6E. Cells off the map give $DF/$01
GetCellGfx:
        lda     tile_ptr+1
        beq     @compute_pointer
        bcs     @compute_pointer
        lda     tile_x
        cmp     #$4C
        bcs     @off_map
        bcc     @next_pointer
@compute_pointer:
        lda     tile_x
        cmp     #$4C
        bcs     @off_map
        ora     tile_y
        bpl     @on_map
@off_map:
        lda     #$00
        sta     tile_ptr+1
        lda     #$DF
        sta     tile_chr
        lda     #$01
        sta     tile_exram
        rts

@on_map:lda     tile_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tile_x
        sta     tile_ptr
        txa
        adc     #$60
        sta     tile_ptr+1
        bne     @read_tile
@next_pointer:
        inc     tile_ptr
        bne     @read_tile
        inc     tile_ptr+1
@read_tile:
        ldx     #$00
        ldy     #$00
        lda     (tile_ptr),y
        bpl     @check_building_anim
        cmp     #$90
        bcs     @classify_animated
        jsr     LookupPartAnchorTile
@check_building_anim:
        ldy     #$01
        sty     anim_group
        stx     anim_index
        jsr     GetAnimatedBuildingTile
        bcc     @lookup_gfx
        bcs     @apply_animation
@classify_animated:
        jsr     ClassifyAnimatedTile
@lookup_gfx:
        jsr     LookupTileGfx
@apply_animation:
        jsr     ApplyTileAnimation
        rts

; For a map tile $80-$8F: reads the tile at the offset PartAnchorOffsets gives (cells above/left), X = part number 1-15
LookupPartAnchorTile:
        and     #$0F
        tax
        lda     PartAnchorOffsets,x
        tay
        dec     tile_ptr+1
        lda     (tile_ptr),y
        inc     tile_ptr+1
        inx
        rts

; Offsets minus 256 from a $80-$8F tile's cell to the cell it belongs to (e.g. $B4 = one row up, $FF = one cell left)
PartAnchorOffsets:
        .byte   $B4,$B3,$FF,$68,$67,$66,$B2,$FE
        .byte   $1C,$1B,$1A,$19,$65,$B1,$FD
; A = map tile, X = part: reads tile $6C and ExRAM byte $6D from the list TileGfxPtrLo/Hi (bank $0D) give for that tile
LookupTileGfx:
        stx     tmp2
        tax
        lda     TileGfxPtrLo,x
        sta     tmp0
        lda     TileGfxPtrHi,x
        sta     tmp0+1
        lda     tmp2
        asl     a
        tay
        lda     (tmp0),y
        sta     tile_exram
        iny
        lda     (tmp0),y
        sta     tile_chr
        rts

; Next row of the rectangle; carry set when this call's rows are done
NextMapRectRow:
        inc     redraw_rect+3
        inc     rect_screen_y
        dec     rect_rows
        beq     @rows_done
        clc
        rts

@rows_done:
        sec
        rts

; If no rows remain ($65 = 0), swaps in the waiting rectangle (bank $0D $A11A)
FinishMapRect:
        lda     rect_more_rows
        bne     @rows_remain
        jsr     SwapRedrawRectAndClear
@rows_remain:
        rts

; CenterViewOnEvent, but only when bit 2 of $060A is set
AutoCenterOnEvent:
        lda     option_flags
        and     #$04
        bne     CenterViewOnEvent
        rts

; If $0634 is set and $0635 is 0: moves the map view so $0636/$0637 is near the middle, asks for a full redraw and sets $0635 = 30
CenterViewOnEvent:
        lda     event_pending
        beq     @done
        lda     event_flash_timer
        bne     @done
        lda     event_x
        sec
        sbc     #$0C
        bcs     @clamp_right
        lda     #$00
        beq     @store_view_x
@clamp_right:
        cmp     #$35
        bcc     @store_view_x
        lda     #$35
@store_view_x:
        sta     view_x
        sta     redraw_rect+1
        clc
        adc     #$18
        sta     redraw_rect+2
        lda     event_y
        sec
        sbc     #$0A
        bcs     @clamp_bottom
        lda     #$00
        beq     @store_view_y
@clamp_bottom:
        cmp     #$37
        bcc     @store_view_y
        lda     #$37
@store_view_y:
        sta     view_y
        sta     redraw_rect+3
        clc
        adc     #$14
        sta     redraw_rect+4
        lda     #$1E
        sta     event_flash_timer
        lda     #$FF
        sta     redraw_rect
@done:  rts

; Run once by MainModeStep: sets the view origin ($51/$52; 25,27 for start_type 3), the cursor and tool size, builds the screen (bank $0D $BF1F), loads the month palette and fades in
InitMapScreen:
        lda     start_type
        cmp     #$03
        bne     @origin_zero
        lda     #$19
        sta     view_x
        lda     #$1B
        sta     view_y
        bne     @set_up_screen
@origin_zero:
        lda     #$00
        sta     view_x
        sta     view_y
@set_up_screen:
        jsr     SetFlagAC
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     fixed_screen
        sta     display_mode
        sta     banner_number
        sta     sprite_palette
        sta     bg_palette
        sta     saved_map_cursor_x
        sta     saved_map_cursor_y
        sta     menu_request
        lda     #$18
        sta     cursor_x
        sta     panel_cursor_x
        lda     #$48
        sta     cursor_y
        sta     panel_cursor_y
        lda     #$01
        sta     tool_size
        jsr     RebuildScreen
        jsr     LoadMonthPalette
        jsr     FadeIn
        jsr     StopTicker
        rts

; Loads the background palette for sim_month from MonthPalettes (kept in $050C) and asks the NMI to upload it
LoadMonthPalette:
        ldx     sim_month
        lda     MonthPalettes,x
        sta     bg_palette
        jsr     LoadPalette
        lda     #$02
        sta     palette_upload_request
        rts

; Background palette number for each month (months 0-1 and 11: $0E, 2-4: $00, 5-7: $0C, 8-10: $0D); 18 bytes of $FF follow to the end of the bank
MonthPalettes:
        .byte   $0E,$0E,$00,$00,$00,$0C,$0C,$0C
        .byte   $0D,$0D,$0D,$0E,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF
