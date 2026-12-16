; PRG bank $0C (8 KiB). Main thread: mode dispatch, windows, map view, screen updates.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export MainModeStep, MainModeLoop, ModeHandlers, FinishModeStep
.export JumpTableInline, ModeDrawTopPanel, ModeScrollMap, ModeEnterScroll
.export ModeSelectIcon, IsToolDisabled, ToolDisableByte, ToolDisableMask
.export ModeUseTool, UseToolRefused, UseToolZero, RememberCursorTile
.export ModeRedrawMapRect, ModeRecolorToolbar, ModeSimHandshake
.export ModeTool0BWindow, ModeMenuWindow, ModeShowBanner, RunBannerScreen
.export ModeDemandMeter, ModeDrawDate, ModeAnimateView, ModeDrawFunds
.export ModeBank09Screen, ModeDrawPopulation, ModeTool0CWindow
.export ModeDrawBottomText, ModeIdle, ChooseMode, StoreMode, DrawLeftPanel
.export QueueLeftPanel, HideLeftPanel, QueueHideLeftPanel, DrawTopPanel
.export HideTopPanel, QueueMapOverTopPanel, QueueMapRowOverTopPanel
.export TopPanelAddress, QueueTopPanelTiles, QueueTopPanelExram
.export LeftPanelAddress, QueueLeftPanelTiles, QueueLeftPanelExram
.export QueueMapOverLeftPanel, QueueMapColumnOverLeftPanel, DrawToolLabel
.export Tool0DLabels, ToolLabelAddress, QueueToolLabelTiles
.export QueueToolLabelExram, ChooseTool0CVariant, OpenTool0CWindow
.export ChooseTool0BVariant, OpenTool0BWindow, UnusedWindowPosition
.export RunMenuWindow, SetMenuCursorBounds, MoveMenuCursor
.export DragWindowOutline, StartWindowDrag, WindowCornerTiles, DropWindow
.export PickMenuItem, CityClassSongs, MenuToggleBits, MenuItemCounts
.export MenuItemBoxesLo, MenuItemBoxesHi, DrawMenuMarks, SpeedMarkX
.export SpeedMarkY, Menu1MarkX, Menu1MarkY, Menu2MarkX, Menu2MarkY
.export OpenWindow, OpenWindowStep, CloseWindow, CloseWindowStep, MapBank02
.export RestoreBankA000, LoadWindowShape, CopyWindowLine, WindowRowAddress
.export WindowRowAddressFixed, WindowColumnAddress, WindowColumnAddressFixed
.export RequestWindowSave, QueueWindowRowTiles, QueueWindowColumnTiles
.export QueueWindowRowExram, QueueWindowColumnExram, QueueSavedRowTiles
.export QueueSavedColumnTiles, QueueSavedRowExram, QueueSavedColumnExram
.export DrawDemandMeter, BuildDemandColumn1, BuildDemandColumn2
.export BuildDemandColumn3, DemandMeterAddress, QueueDemandMeter
.export RecolorToolbar, NextToolStateBits, RecolorToolIconNormal
.export RecolorToolIconAlt, RecolorToolIconDisabled, ToolIconExramAddress
.export TimesFourToY, QueueToolIconExram, QueueTwoIconBytes
.export QueueOneIconByte, RedrawMapRectRow, UnusedCancelMapRedraw
.export QueuesBusy, ClipMapRect, UnusedSecRts, MapRectRowAddress
.export QueueMapRowHeaders, QueueCellGfx, NextMapRectCell, GetCellGfx
.export LookupPartAnchorTile, PartAnchorOffsets, LookupTileGfx
.export NextMapRectRow, FinishMapRect, AutoCenterOnEvent, CenterViewOnEvent
.export InitMapScreen, LoadMonthPalette, MonthPalettes

; Labels other banks may use (they are auto-imported there).

.segment "BANK0C"

@LE00B          := $E00B
@LE023          := $E023
@LE030          := $E030
@LE033          := $E033
@LE03C          := $E03C
@LE049          := $E049
@LE053          := $E053
@LE09D          := $E09D
@LE0F0          := $E0F0
@LE13A          := $E13A
@LE148          := $E148
@LE178          := $E178
@LE193          := $E193
@LE196          := $E196
@LE1B8          := $E1B8
@LE1DE          := $E1DE
@LE1EA          := $E1EA
@LE213          := $E213
@LE258          := $E258
@LE27C          := $E27C
@LE284          := $E284
@LE28D          := $E28D
@LE295          := $E295
@LE2A1          := $E2A1
@LE2B4          := $E2B4
@LE2BC          := $E2BC
@LE2CA          := $E2CA
@LE2CE          := $E2CE
@LE2D6          := $E2D6
@LE2E5          := $E2E5
@LE2FC          := $E2FC
@LE30D          := $E30D
@LE324          := $E324
@LE328          := $E328
@LE32E          := $E32E
@LE356          := $E356
@LE382          := $E382
@LE3A6          := $E3A6
@LE3B2          := $E3B2
@LE3BD          := $E3BD
@LE3CF          := $E3CF
@LE41F          := $E41F
@LE438          := $E438
@LE448          := $E448
@LE44B          := $E44B
@LE457          := $E457
@LE45A          := $E45A
@LE478          := $E478
@LE48B          := $E48B
@LE50A          := $E50A
@LE50C          := $E50C
@LE51E          := $E51E
@LE525          := $E525
@LE54E          := $E54E
@LE557          := $E557
@LE560          := $E560
@LE57B          := $E57B
@LE587          := $E587
@LE58E          := $E58E
@LE590          := $E590
@LE5AE          := $E5AE
@LE5BD          := $E5BD
@LE5C2          := $E5C2
@LE5C8          := $E5C8
@LE5D9          := $E5D9
@LE603          := $E603
@LE615          := $E615
@LE639          := $E639
@LE643          := $E643
@LE666          := $E666
@LE692          := $E692
@LE69D          := $E69D
@LE6A4          := $E6A4
@LE6C1          := $E6C1
@LE6C7          := $E6C7
@LE6E8          := $E6E8
@LE6ED          := $E6ED
@LE6EF          := $E6EF
@LE6FB          := $E6FB
@LE714          := $E714
@LE71A          := $E71A
@LE739          := $E739
@LE740          := $E740
@LE74F          := $E74F
@LE765          := $E765
@LE865          := $E865
@LE866          := $E866
@LE881          := $E881
@LE889          := $E889
@LE894          := $E894
@LE8CA          := $E8CA
@LE8DD          := $E8DD
@LE8E3          := $E8E3
@LE916          := $E916
@LE92B          := $E92B
@LE97B          := $E97B
@LE986          := $E986
@LE99B          := $E99B
@LE9A4          := $E9A4
@LE9B9          := $E9B9
@LE9C6          := $E9C6
@LE9CB          := $E9CB
@LEA19          := $EA19
@LEA20          := $EA20
@LEA60          := $EA60
@LEA64          := $EA64
@LEA6D          := $EA6D
@LEA7A          := $EA7A
@LEA80          := $EA80
@LEA9F          := $EA9F
@LEAA3          := $EAA3
@LEAAF          := $EAAF
@LEAB5          := $EAB5
@LEAC5          := $EAC5
@LEAC9          := $EAC9
@LEAD2          := $EAD2
@LEADF          := $EADF
@LEAE5          := $EAE5
@LEB01          := $EB01
@LEB07          := $EB07
@LEB3D          := $EB3D
@LEB49          := $EB49
@LEB4E          := $EB4E
@LEB55          := $EB55
@LEB71          := $EB71
@LEB79          := $EB79
@LEB7B          := $EB7B
@LEB87          := $EB87
@LEB8C          := $EB8C
@LEB98          := $EB98
@LEBB5          := $EBB5
@LEC59          := $EC59
@LEC83          := $EC83
@LECA7          := $ECA7
@LECA9          := $ECA9
@LECBA          := $ECBA
@LECC0          := $ECC0
@LECD8          := $ECD8
@LECE4          := $ECE4
@LECEB          := $ECEB
@LED00          := $ED00
@LED15          := $ED15
@LED45          := $ED45
@LED78          := $ED78
@LED80          := $ED80
@LED8D          := $ED8D
@LEDA1          := $EDA1
@LEDB8          := $EDB8
@LEDD3          := $EDD3
@LEDE6          := $EDE6
@LEDFD          := $EDFD
@LEE15          := $EE15
@LEE19          := $EE19
@LEE21          := $EE21
@LEE56          := $EE56
@LEE69          := $EE69
@LEEA8          := $EEA8
@LEEB4          := $EEB4
@LFB97          := $FB97
@LFBAC          := $FBAC
@LFBCA          := $FBCA
@LFBCD          := $FBCD
@LFBEC          := $FBEC
@LFBF7          := $FBF7
@LFE0B          := $FE0B
@LFE0D          := $FE0D
@LFE32          := $FE32
; Far-called by RunModeStep: runs the handler for the current mode ($38)
MainModeStep:
        jsr     InitMapScreen
; Loop top of MainModeStep (FinishModeStep jumps back here): while $0583 is 2, waits for NMI, picks a mode with ChooseMode and runs its handler; returns when $0583 changes
MainModeLoop:
        lda     $0583
        cmp     #$02
        beq     @L800B
        rts

@L800B:  jsr     WaitForNmi
        jsr     ChooseMode
        lda     movers_active
        and     #$01
        beq     @L801B
        jsr     CallB906Every256Frames
@L801B:  lda     main_mode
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
        ora     $3B
        ora     toolbar_recolor
        ora     tool_label_request
        ora     demand_meter_request
        ora     date_redraw
        ora     population_redraw
        ora     bottom_text_redraw
        ora     $0532
        ora     funds_redraw
        ora     ticker_active
        sta     $37
        ora     $5C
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
        bcs     @L80DD
        lda     panels_shown
        ora     #$01
        sta     panels_shown
        lda     #$FF
        sta     date_redraw
        sta     funds_redraw
        sta     population_redraw
        sta     bottom_text_redraw
@L80DD:  jmp     FinishModeStep

; Mode $02: hides the top and left panels first, then scrolls the map one half-tile step per frame in the d-pad direction while B is held; clears $40 when B is released on a whole tile
ModeScrollMap:
        lda     panels_shown
        and     #$03
        beq     @L8105
        lsr     a
        bcc     @L80F7
        jsr     HideTopPanel
        bcs     @L8102
        lda     panels_shown
        and     #$FE
        sta     panels_shown
        jmp     FinishModeStep

@L80F7:  jsr     HideLeftPanel
        bcs     @L8102
        lda     panels_shown
        and     #$FD
        sta     panels_shown
@L8102:  jmp     FinishModeStep

@L8105:  lda     #$36
        sta     MMC5_CHR_BANK2
        jsr     DrawViewMarkerSprites
        jsr     DrawEdgeMarkerSprites
        lda     scroll_x
        ora     scroll_y
        and     #$01
        bne     @L8128
        lda     pad1_held
        and     #$40
        bne     @L8171
        lda     #$00
        sta     display_mode
        jsr     ResetState0539
        jmp     FinishModeStep

@L8128:  lda     $70
        and     #$03
        beq     @L814A
        lsr     a
        bcc     @L813F
        inc     scroll_x
        lda     scroll_x
        cmp     #$40
        bcc     @L816A
        lda     #$00
        sta     scroll_x
        beq     @L816A
@L813F:  dec     scroll_x
        bpl     @L816A
        lda     #$3F
        sta     scroll_x
        jmp     @L816A

@L814A:  lda     $70
        and     #$0C
        beq     @L816A
        and     #$04
        beq     @L8162
        inc     scroll_y
        lda     scroll_y
        cmp     #$3C
        bcc     @L816A
        lda     #$00
        sta     scroll_y
        beq     @L816A
@L8162:  dec     scroll_y
        bpl     @L816A
        lda     #$3B
        sta     scroll_y
@L816A:  lda     #$00
        sta     $70
        jmp     FinishModeStep

@L8171:  lda     pad1_held
        and     #$0F
        beq     @L817C
        jsr     QueuesBusy
        bcc     @L817F
@L817C:  jmp     FinishModeStep

@L817F:  lda     pad1_held
        and     #$0F
        sta     $70
        and     #$03
        beq     @L81EA
        lsr     a
        bcs     @L81C0
        lda     view_x
        beq     @L81BD
        lda     cursor_on_map
        beq     @L81A4
        lda     cursor_tile_x
        clc
        adc     tool_size
        cmp     #$19
        bcs     @L81A4
        lda     cursor_x
        clc
        adc     #$08
        sta     cursor_x
@L81A4:  lda     #$FF
        sta     $71
        lda     #$F8
        sta     $72
        lda     #$1F
        sta     $73
        jsr     QueueMapStripe
        dec     view_x
        dec     scroll_x
        bpl     @L81BD
        lda     #$3F
        sta     scroll_x
@L81BD:  jmp     FinishModeStep

@L81C0:  lda     view_x
        cmp     #$35
        bcs     @L81E7
        lda     cursor_on_map
        beq     @L81D4
        lda     cursor_x
        cmp     #$40
        bcc     @L81D4
        sbc     #$08
        sta     cursor_x
@L81D4:  lda     #$FF
        sta     $71
        lda     #$19
        sta     $72
        lda     #$00
        sta     $73
        jsr     QueueMapStripe
        inc     view_x
        inc     scroll_x
@L81E7:  jmp     FinishModeStep

@L81EA:  lda     pad1_held
        and     #$0C
        beq     @L8253
        lsr     a
        lsr     a
        lsr     a
        bcs     @L8229
        lda     view_y
        beq     @L8226
        lda     cursor_on_map
        beq     @L820D
        lda     cursor_tile_y
        clc
        adc     tool_size
        cmp     #$15
        bcs     @L820D
        lda     cursor_y
        clc
        adc     #$08
        sta     cursor_y
@L820D:  lda     #$00
        sta     $71
        lda     #$F8
        sta     $72
        lda     #$16
        sta     $73
        jsr     QueueMapStripe
        dec     view_y
        dec     scroll_y
        bpl     @L8226
        lda     #$3B
        sta     scroll_y
@L8226:  jmp     FinishModeStep

@L8229:  lda     view_y
        cmp     #$37
        bcs     @L8250
        lda     cursor_on_map
        beq     @L823D
        lda     cursor_y
        cmp     #$40
        bcc     @L823D
        sbc     #$08
        sta     cursor_y
@L823D:  lda     #$00
        sta     $71
        lda     #$15
        sta     $72
        lda     #$15
        sta     $73
        jsr     QueueMapStripe
        inc     view_y
        inc     scroll_y
@L8250:  jmp     FinishModeStep

@L8253:  jmp     FinishModeStep

; Mode $03 (B held): sets $40 = 1, which makes ChooseMode pick mode $02
ModeEnterScroll:
        lda     #$01
        sta     display_mode
        jmp     FinishModeStep

; Mode $07 (A pressed on a panel icon): in the top panel sets $0102 to open menu $88; on the left panel selects tool $B8 (or reopens the variant window of tools $0B-$0D), error sound if IsToolDisabled
ModeSelectIcon:
        lda     cursor_y
        cmp     #$38
        bcs     @L826D
        lda     pad1_pressed
        and     #$80
        sta     menu_request
        jmp     FinishModeStep

@L826D:  lda     tool_under_cursor
        pha
        jsr     IsToolDisabled
        pla
        bcs     @L82BA
        cmp     tool
        beq     @L82C0
        sta     $B1
        sta     tool
        tax
        jsr     PlaySfx2_20
        lda     cursor_x
        sta     $0548
        lda     cursor_y
        sta     $0549
        lda     ToolSizes,x
        sta     tool_size
        lda     #$FF
        sta     tool_label_request
        cpx     #$0B
        bne     @L829F
        sta     $053E
        jmp     FinishModeStep

@L829F:  cpx     #$0C
        bne     @L82A9
        sta     $053F
        jmp     FinishModeStep

@L82A9:  cpx     #$0D
        bne     @L82BD
        sta     $0526
        farcall DrawPresentIcons, $FC, $F2
        jmp     FinishModeStep

@L82BA:  jsr     PlaySfx02
@L82BD:  jmp     FinishModeStep

@L82C0:  cmp     #$0B
        bne     @L82CE
        lda     #$FF
        sta     tool_label_request
        sta     $053E
        jmp     FinishModeStep

@L82CE:  cmp     #$0C
        bne     @L82DC
        lda     #$FF
        sta     tool_label_request
        sta     $053F
        jmp     FinishModeStep

@L82DC:  cmp     #$0D
        bne     @L82BA
        lda     #$FF
        sta     tool_label_request
        sta     $0526
        farcall DrawPresentIcons, $FC, $F2
        jmp     FinishModeStep

; A = tool 0-13. Carry set if the high bit of that tool's 2-bit state in $AD-$B0 is set (the tool can't be picked)
IsToolDisabled:
        asl     a
        tax
        ldy     ToolDisableByte,x
        lda     ToolDisableMask,x
        and     tool_states,y
        beq     @L8300
        sec
        rts

@L8300:  clc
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
        lda     $5C
        beq     @L8325
        jmp     FinishModeStep

@L8325:  lda     tool
        bne     @L832C
        jmp     UseToolZero

@L832C:  cmp     #$04
        beq     @L8375
        bcs     @L83AE
        lda     pad1_held
        cmp     pad1_previous
        bne     @L8346
        lda     cursor_tile_x
        cmp     $050D
        bne     @L8346
        lda     cursor_tile_y
        cmp     $050E
        beq     @L836F
@L8346:  jsr     GetToolCost
        jsr     GetCursorTile
        farcall ChooseLineTile, $F7, $FD
        bcc     @L8358
        jmp     UseToolRefused

@L8358:  jsr     PlaceToolTiles
        jsr     ReconnectAroundTool
        jsr     QueueRedrawAroundTool
        lda     #$FF
        sta     funds_redraw
        lda     cursor_tile_x
        sta     $050D
        lda     cursor_tile_y
        jsr     PlaySfx04
@L836F:  jsr     RememberCursorTile
        jmp     FinishModeStep

@L8375:  lda     pad1_held
        cmp     pad1_previous
        bne     @L8389
        lda     cursor_tile_x
        cmp     $050D
        bne     @L8389
        lda     cursor_tile_y
        cmp     $050E
        beq     @L836F
@L8389:  jsr     GetToolCost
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

@L83AE:  lda     pad1_pressed
        bpl     L83F5
        lda     tool
        cmp     #$0D
        bne     @L83BE
        lda     tool_states
        and     #$02
        bne     UseToolRefused
@L83BE:  jsr     GetToolCost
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
        bne     L83F5
        lda     #$FF
        sta     tool_label_request
        bne     L83F5
; Shared tail of ModeUseTool: RememberCursorTile, error sound (PlaySfx02), FinishModeStep
UseToolRefused:
        jsr     RememberCursorTile
        jsr     PlaySfx02
L83F5:  jmp     FinishModeStep

; ModeUseTool path for tool 0 (uses bank $0D's $A8BC/$A551 and $CC instead of the placement checks)
UseToolZero:
        jsr     GetToolCost
        jsr     BulldozeAtCursor
        bcs     @L841E
        jsr     ReconnectAroundStructure
        jsr     QueueRedrawAroundStructure
        lda     #$FF
        sta     funds_redraw
        ldx     structure_size
        dex
        beq     @L8418
        inc     tile_anim_pending
        jsr     PlaySfx2_04
        jmp     FinishModeStep

@L8418:  jsr     PlaySfx2_08
        jmp     FinishModeStep

@L841E:  lda     $CD
        bne     @L8425
        jsr     PlaySfx02
@L8425:  jmp     FinishModeStep

; Copies $BC/$BD to $050D/$050E, so holding A doesn't reapply a tool on the same spot. ($BC/$BD = the cursor's tile in the view)
RememberCursorTile:
        lda     cursor_tile_x
        sta     $050D
        lda     cursor_tile_y
        sta     $050E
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
        bcs     @L8472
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
@L8472:  jmp     FinishModeStep

; Mode $0A ($053E set): ChooseTool0BVariant, then clears $053E
ModeTool0BWindow:
        jsr     QueuesBusy
        bcs     @L8482
        jsr     ChooseTool0BVariant
        lda     #$00
        sta     $053E
@L8482:  jmp     FinishModeStep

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
        bne     @L84A3
        jsr     CenterViewOnEvent
        lda     #$00
        sta     menu_request
        jmp     FinishModeStep

@L84A3:  asl     a
        tax
        lda     window_positions,x
        sta     window_x
        inx
        lda     window_positions,x
        sta     window_y
        jsr     SetMenuIconExram83
        jsr     OpenWindow
        jsr     RunMenuWindow
        bcs     @L84C9
        jsr     CloseWindow
        jsr     SetMenuIconExram82
        lda     #$00
        sta     menu_request
        jmp     FinishModeStep

@L84C9:  ldx     window_type
        cpx     #$03
        beq     @L84DA
        lda     #$00
        sta     menu_request
        jsr     SetDefaultChrBanks
        jmp     FinishModeStep

@L84DA:  sta     menu_screen
        lda     #$02
        sta     display_mode
        jsr     FadeOut
        farcall RunMenuScreen, $00, $F9
        lda     #$00
        sta     menu_request
        jsr     SetDefaultChrBanks
        jsr     RebuildScreen
        jsr     ResetState0539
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
        jsr     ResetState0539
        lda     banner_pad_combo
        cmp     #$03
        bne     @L8530
        sta     ticker_active
@L8530:  lda     #$00
        sta     menu_request
        sta     banner_request
        jmp     FinishModeStep

; Mode $0C ($0501 set): DrawDemandMeter, then clears $0501
ModeDemandMeter:
        jsr     QueuesBusy
        bcs     @L8548
        jsr     DrawDemandMeter
        lda     #$00
        sta     demand_meter_request
@L8548:  jmp     FinishModeStep

; Mode $0D ($0513 set): far-calls bank $03 $ADBE (builds digits from sim_year), then clears $0513
ModeDrawDate:
        jsr     QueuesBusy
        bcs     @L855C
        farcall DrawDate, $F7, $F3
        lda     #$00
        sta     date_redraw
@L855C:  jmp     FinishModeStep

; Mode $0E ($0532 set): increments $0535 and asks for a redraw of the whole map view. Tentative: $0535 is an animation frame used by the tile lookups in bank $0D
ModeAnimateView:
        jsr     QueuesBusy
        bcs     @L8582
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
        sta     $0532
@L8582:  jmp     FinishModeStep

; Mode $0F ($36 set): far-calls bank $03 $A000 (builds digits from funds), then clears $36
ModeDrawFunds:
        jsr     QueuesBusy
        bcs     @L8595
        farcall DrawFunds, $FC, $F3
        lda     #$00
        sta     funds_redraw
@L8595:  jmp     FinishModeStep

; Mode $10 ($0639 set): fades out, runs bank $09 at $A000 with $0117 = 2, then rebuilds the city screen and fades in; clears $0639 and $B9
ModeBank09Screen:
        jsr     QueuesBusy
        bcs     @L85C8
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
        jsr     ResetState0539
        lda     #$00
        sta     budget_due
        sta     cursor_on_map
@L85C8:  jmp     FinishModeStep

; Mode $11 ($0540 set): far-calls bank $03 $BA63 (builds digits from population), then clears $0540
ModeDrawPopulation:
        jsr     QueuesBusy
        bcs     @L85DC
        farcall DrawPopulation, $F7, $F3
        lda     #$00
        sta     population_redraw
@L85DC:  jmp     FinishModeStep

; Mode $12 ($053F set): ChooseTool0CVariant, then clears $053F
ModeTool0CWindow:
        jsr     QueuesBusy
        bcs     @L85EC
        jsr     ChooseTool0CVariant
        lda     #$00
        sta     $053F
@L85EC:  jmp     FinishModeStep

; Mode $16 ($0541 set): far-calls Bank07Start, which queues the $05B4-byte text at $05B5 on a row near the bottom; then clears $0541
ModeDrawBottomText:
        jsr     QueuesBusy
        bcs     @L8600
        farcall Bank07Start, $F7, $F3
        lda     #$00
        sta     bottom_text_redraw
@L8600:  jmp     FinishModeStep

; Mode $17: nothing to do this frame
ModeIdle:
        jmp     FinishModeStep

; Picks this frame's mode from the request flags and buttons, in a fixed priority order, and stores it in $38
ChooseMode:
        lda     budget_due
        beq     @L8610
        lda     #$10
        jmp     StoreMode

@L8610:  lda     display_mode
        cmp     #$01
        bne     @L861B
        lda     #$02
        jmp     StoreMode

@L861B:  lda     menu_request
        beq     @L8625
        lda     #$0B
        jmp     StoreMode

@L8625:  lda     $5C
        beq     @L862E
        lda     #$04
        jmp     StoreMode

@L862E:  lda     top_panel_request
        beq     @L8637
        lda     #$00
        jmp     StoreMode

@L8637:  lda     left_panel_request
        beq     @L8640
        lda     #$01
        jmp     StoreMode

@L8640:  lda     panels_shown
        and     #$03
        cmp     #$03
        beq     @L865D
        lsr     a
        bcs     @L8654
        lda     #$FF
        sta     top_panel_request
        lda     #$00
        jmp     StoreMode

@L8654:  lda     #$FF
        sta     left_panel_request
        lda     #$01
        jmp     StoreMode

@L865D:  lda     toolbar_recolor
        beq     @L8666
        lda     #$05
        jmp     StoreMode

@L8666:  lda     $053E
        beq     @L8670
        lda     #$0A
        jmp     StoreMode

@L8670:  lda     $053F
        beq     @L867A
        lda     #$12
        jmp     StoreMode

@L867A:  lda     $0526
        beq     @L8684
        lda     #$14
        jmp     StoreMode

@L8684:  lda     banner_request
        beq     @L868E
        lda     #$13
        jmp     StoreMode

@L868E:  lda     pad1_pressed
        and     #$30
        beq     @L8699
        lda     #$15
        jmp     StoreMode

@L8699:  lda     bottom_text_redraw
        beq     @L86A3
        lda     #$16
        jmp     StoreMode

@L86A3:  lda     funds_redraw
        beq     @L86AC
        lda     #$0F
        jmp     StoreMode

@L86AC:  lda     date_redraw
        beq     @L86B6
        lda     #$0D
        jmp     StoreMode

@L86B6:  lda     population_redraw
        beq     @L86C0
        lda     #$11
        jmp     StoreMode

@L86C0:  lda     tool_label_request
        beq     @L86C9
        lda     #$09
        jmp     StoreMode

@L86C9:  lda     pad1_held
        and     #$40
        beq     @L86D4
        lda     #$03
        jmp     StoreMode

@L86D4:  lda     pad1_pressed
        and     #$80
        beq     @L86E4
        jsr     FindMenuItemAtCursor
        bcs     @L86E4
        lda     #$07
        jmp     StoreMode

@L86E4:  lda     pad1_repeat
        and     #$80
        beq     @L86F3
        lda     cursor_on_map
        beq     @L86F3
        lda     #$08
        jmp     StoreMode

@L86F3:  lda     redraw_rect
        beq     @L86FC
        lda     #$04
        jmp     StoreMode

@L86FC:  lda     demand_meter_request
        beq     @L8706
        lda     #$0C
        jmp     StoreMode

@L8706:  lda     sim_handshake
        beq     @L8710
        lda     #$06
        jmp     StoreMode

@L8710:  lda     $0532
        beq     @L871A
        lda     #$0E
        jmp     StoreMode

@L871A:  lda     #$17
; Shared tail of ChooseMode: sta $38 / rts
StoreMode:
        sta     main_mode
        rts

; If the queues are free: queues the 7x21-tile left panel (QueueLeftPanel), clears $3A, asks for a full map redraw ($53) and a toolbar recolor ($AC). Carry set if it had to wait
DrawLeftPanel:
        jsr     QueuesBusy
        bcs     @L8745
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
@L8745:  rts

; LeftPanelAddress, then queues the panel's tiles and ExRAM bytes
QueueLeftPanel:
        jsr     LeftPanelAddress
        jsr     QueueLeftPanelTiles
        jsr     QueueLeftPanelExram
        rts

; If the queues are free, draws map tiles over the left panel (QueueHideLeftPanel). Carry set if it had to wait
HideLeftPanel:
        jsr     QueuesBusy
        bcs     @L8759
        jsr     QueueHideLeftPanel
        clc
@L8759:  rts

; LeftPanelAddress, then QueueMapOverLeftPanel
QueueHideLeftPanel:
        jsr     LeftPanelAddress
        jsr     QueueMapOverLeftPanel
        rts

; If the queues are free: queues the 32x7-tile top panel from bank $0D templates and clears $39. Carry set if it had to wait
DrawTopPanel:
        jsr     QueuesBusy
        bcs     @L8774
        jsr     TopPanelAddress
        jsr     QueueTopPanelTiles
        jsr     QueueTopPanelExram
        lda     #$00
        sta     top_panel_request
        clc
@L8774:  rts

; If the queues are free, draws the map rows above the view over the top panel
HideTopPanel:
        jsr     QueuesBusy
        bcs     @L8780
        jsr     TopPanelAddress
        jsr     QueueMapOverTopPanel
@L8780:  rts

; Queues 7 rows of map tiles (from map row $52-7, column $51-7) over the top panel, wrapping at the nametable bottom
QueueMapOverTopPanel:
        lda     ppu_queue_write
        sta     $0544
        lda     ram_queue_write
        sta     $0545
        lda     view_x
        sec
        sbc     #$07
        sta     $0542
        lda     view_y
        sec
        sbc     #$07
        sta     $0543
@L879B:  jsr     QueueMapRowOverTopPanel
        inc     $0543
        lda     $7A
        clc
        adc     #$20
        sta     $7A
        lda     $7B
        adc     #$00
        sta     $7B
        dec     $7C
        bne     @L879B
        lda     $7D
        beq     @L87C8
        sta     $7C
        lda     $7A
        and     #$1F
        sta     $7A
        lda     #$20
        sta     $7B
        lda     #$00
        sta     $7D
        beq     @L879B
@L87C8:  lda     $0544
        ldx     $0545
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Queues one 32-tile row of map graphics (tiles and ExRAM) at $7A/$7B, wrapping at the nametable's right edge
QueueMapRowOverTopPanel:
        ldx     $0544
        lda     $7A
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     $7B
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        stx     $0544
        ldx     $0545
        lda     $7A
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $7B
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        stx     $0545
        sta     $0546
        lda     $0542
        clc
        adc     $7E
        sta     tile_x
        lda     $0543
        sta     tile_y
        lda     #$20
        sec
        sbc     $7E
        sta     $0547
        sec
@L8823:  jsr     GetCellGfx
        ldx     $0544
        lda     tile_chr
        sta     ppu_queue,x
        inx
        stx     $0544
        ldx     $0545
        lda     tile_exram
        sta     ram_queue,x
        inx
        stx     $0545
        dec     $0546
        beq     @L8857
        inc     tile_x
        dec     $0547
        bne     @L8823
        lda     #$20
        sta     $0547
        lda     $0542
        sta     tile_x
        sec
        bcs     @L8823
@L8857:  rts

; Nametable address of the top panel ($7A/$7B, 7 rows above the scroll row) and its split at the bottom/right edges ($7C/$7D rows, $7E columns)
TopPanelAddress:
        lda     scroll_y
        lsr     a
        sec
        sbc     #$07
        bcs     @L8862
        adc     #$1E
@L8862:  pha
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
        sta     $7A
        txa
        adc     #$20
        sta     $7B
        cmp     #$23
        bne     @L8892
        lda     $7A
        cmp     #$C0
        bcc     @L8892
        sbc     #$C0
        sta     $7A
        lda     #$20
        sta     $7B
@L8892:  pla
        cmp     #$18
        bcc     @L88A3
        sbc     #$17
        sta     $7D
        lda     #$07
        sbc     $7D
        sta     $7C
        bcs     @L88AB
@L88A3:  lda     #$07
        sta     $7C
        lda     #$00
        sta     $7D
@L88AB:  lda     $7A
        and     #$1F
        eor     #$FF
        sec
        adc     #$20
        cmp     #$20
        bcc     @L88BA
        lda     #$00
@L88BA:  sta     $7E
        rts

; Queues the top panel's 7 rows of tiles from bank $0D's $B4D6 template
QueueTopPanelTiles:
        lda     #$D6
        sta     tmp0
        lda     #$B4
        sta     tmp0+1
        lda     $7A
        and     #$E0
        sta     tmp2
        lda     $7B
        sta     tmp2+1
        lda     $7C
        sta     tmp4
        lda     $7D
        sta     tmp4+1
        ldx     ppu_queue_write
        ldy     $7E
@L88DB:  lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        sta     tmp6
@L88EF:  lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        cpy     #$20
        bcc     @L88FC
        ldy     #$00
@L88FC:  dec     tmp6
        bne     @L88EF
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        beq     @L8920
        lda     tmp2
        clc
        adc     #$20
        sta     tmp2
        lda     tmp2+1
        adc     #$00
        sta     tmp2+1
        bne     @L88DB
@L8920:  lda     tmp4+1
        beq     @L8932
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        sta     tmp2
        lda     #$20
        sta     tmp2+1
        bne     @L88DB
@L8932:  stx     ppu_queue_write
        rts

; Queues the top panel's ExRAM bytes from bank $0D's $B5B7 template
QueueTopPanelExram:
        lda     #$B7
        sta     tmp0
        lda     #$B5
        sta     tmp0+1
        lda     $7A
        and     #$E0
        sta     tmp2
        lda     $7B
        clc
        adc     #$3C
        sta     tmp2+1
        lda     $7C
        sta     tmp4
        lda     $7D
        sta     tmp4+1
        ldx     ram_queue_write
        ldy     $7E
@L8956:  lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        sta     tmp6
@L896A:  lda     (tmp0),y
        sta     ram_queue,x
        inx
        iny
        cpy     #$20
        bcc     @L8977
        ldy     #$00
@L8977:  dec     tmp6
        bne     @L896A
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        beq     @L899B
        lda     tmp2
        clc
        adc     #$20
        sta     tmp2
        lda     tmp2+1
        adc     #$00
        sta     tmp2+1
        bne     @L8956
@L899B:  lda     tmp4+1
        beq     @L89AD
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        sta     tmp2
        lda     #$5C
        sta     tmp2+1
        bne     @L8956
@L89AD:  stx     ram_queue_write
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
        sta     $7A
        txa
        adc     #$20
        sta     $7B
        cmp     #$23
        bne     @L89E2
        lda     $7A
        cmp     #$C0
        bcc     @L89E2
        sbc     #$C0
        sta     $7A
        lda     #$20
        sta     $7B
@L89E2:  lda     scroll_y
        lsr     a
        cmp     #$0A
        bcc     @L89F5
        sbc     #$09
        sta     $7D
        lda     #$15
        sbc     $7D
        sta     $7C
        bcs     @L89FD
@L89F5:  lda     #$15
        sta     $7C
        lda     #$00
        sta     $7D
@L89FD:  lda     $7A
        and     #$1F
        cmp     #$1A
        bcc     @L8A10
        sbc     #$19
        sta     $7F
        lda     #$07
        sbc     $7F
        sta     $7E
        rts

@L8A10:  lda     #$07
        sta     $7E
        lda     #$00
        sta     $7F
        rts

; Queues the left panel's tiles column by column from bank $0D's $B75E template (7 x 21)
QueueLeftPanelTiles:
        ldy     #$00
        ldx     ppu_queue_read
        lda     $7A
        sta     tmp0
        lda     $7B
        sta     tmp0+1
        lda     $7E
        sta     tmp2
        lda     $7F
        sta     tmp2+1
@L8A2D:  lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     $7C
        sta     tmp4
        ora     #$80
        sta     ppu_queue,x
        inx
        lda     $7D
        sta     tmp4+1
@L8A47:  lda     $B75E,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @L8A47
        lda     tmp4+1
        beq     @L8A75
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
        beq     @L8A47
@L8A75:  inc     tmp0
        dec     tmp2
        bne     @L8A2D
        lda     tmp2+1
        beq     @L8A90
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        dec     tmp0
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     @L8A2D

@L8A90:  stx     ppu_queue_write
        rts

; Queues the left panel's ExRAM bytes column by column from bank $0D's $B7F1 template
QueueLeftPanelExram:
        ldy     #$00
        ldx     ram_queue_read
        lda     $7A
        sta     tmp0
        lda     $7B
        clc
        adc     #$3C
        sta     tmp0+1
        lda     $7E
        sta     tmp2
        lda     $7F
        sta     tmp2+1
@L8AAA:  lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     $7C
        sta     tmp4
        ora     #$80
        sta     ram_queue,x
        inx
        lda     $7D
        sta     tmp4+1
@L8AC4:  lda     $B7F1,y
        iny
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     @L8AC4
        lda     tmp4+1
        beq     @L8AF2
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
        beq     @L8AC4
@L8AF2:  inc     tmp0
        dec     tmp2
        bne     @L8AAA
        lda     tmp2+1
        beq     @L8B0D
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        dec     tmp0
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     @L8AAA

@L8B0D:  stx     ram_queue_write
        rts

; Queues the 7 map columns left of the view ($51-7 to $51-1) over the left panel
QueueMapOverLeftPanel:
        lda     ppu_queue_write
        sta     $80
        lda     ram_queue_write
        sta     $81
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
@L8B2A:  lda     redraw_rect+1
        cmp     redraw_rect+2
        beq     @L8B56
        sta     tile_x
        lda     redraw_rect+3
        sta     tile_y
        jsr     QueueMapColumnOverLeftPanel
        inc     redraw_rect+1
        dec     $7E
        beq     @L8B43
        inc     $7A
        bne     @L8B2A
@L8B43:  lda     $7A
        and     #$E0
        sta     $7A
        lda     $7F
        beq     @L8B56
        sta     $7E
        lda     #$00
        sta     $7F
        jmp     @L8B2A

@L8B56:  lda     $80
        ldx     $81
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Queues one column of map graphics (tiles and ExRAM) at $7A/$7B, written downwards, wrapping at the nametable bottom
QueueMapColumnOverLeftPanel:
        ldx     $80
        lda     $7A
        sta     ppu_queue,x
        inx
        lda     $7B
        sta     ppu_queue,x
        inx
        lda     $7C
        ora     #$80
        sta     ppu_queue,x
        inx
        stx     $80
        ldx     $81
        lda     $7A
        sta     ram_queue,x
        inx
        lda     $7B
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     $7C
        sta     $82
        ora     #$80
        sta     ram_queue,x
        inx
        stx     $81
        lda     $7D
        sta     $83
@L8B98:  sec
        jsr     GetCellGfx
        ldx     $80
        lda     tile_chr
        sta     ppu_queue,x
        inx
        stx     $80
        ldx     $81
        lda     tile_exram
        sta     ram_queue,x
        inx
        stx     $81
        inc     tile_y
        clc
        dec     $82
        bne     @L8B98
        lda     $83
        beq     @L8BF8
        sta     $82
        lda     #$00
        sta     $83
        ldx     $80
        lda     $7A
        and     #$1F
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        lda     $82
        ora     #$80
        sta     ppu_queue,x
        inx
        stx     $80
        ldx     $81
        lda     $7A
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
        lda     $82
        ora     #$80
        sta     ram_queue,x
        inx
        stx     $81
        jmp     @L8B98

@L8BF8:  rts

; Maps bank $02 and queues the 12-tile label for the selected tool $B7 (variant from $C8/$C9, or slot $0527 for tool $0D) on the last row of the top panel. Tentative: the tool's name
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
        bne     @L8C1D
        ldx     tool0B_variant
        beq     @L8C3A
        clc
        adc     #$03
        bcc     @L8C3A
@L8C1D:  cmp     #$0C
        bne     @L8C28
        ldx     tool0C_variant
        beq     @L8C3A
        clc
        adc     #$03
@L8C28:  cmp     #$0D
        bne     @L8C3A
        ldx     chosen_slot
        ldy     building_slots,x
        dey
        bpl     @L8C37
        ldy     #$0F
@L8C37:  lda     Tool0DLabels,y
@L8C3A:  ldx     #$0C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     $D7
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
        bcs     @L8C79
        adc     #$1E
@L8C79:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     $7A
        txa
        clc
        adc     #$20
        sta     $7B
        lda     scroll_x
        lsr     a
        clc
        adc     #$12
        and     #$1F
        pha
        clc
        adc     $7A
        sta     $7A
        pla
        cmp     #$15
        bcc     @L8CAF
        sec
        sbc     #$14
        sta     $7F
        lda     #$0C
        sec
        sbc     $7F
        sta     $7E
        rts

@L8CAF:  lda     #$0C
        sta     $7E
        lda     #$00
        sta     $7F
        rts

; Queues 12 label tiles from bank $02's $A6CF + $D7
QueueToolLabelTiles:
        ldx     tmp0
        lda     $7E
        sta     tmp2
        lda     $7F
        sta     tmp2+1
        lda     $7A
        sta     ppu_queue,x
        inx
        lda     $7B
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        ldy     $D7
@L8CD6:  lda     $A6CF,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp2
        bne     @L8CD6
        lda     tmp2+1
        beq     @L8D03
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        lda     $7A
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     $7B
        sta     ppu_queue,x
        inx
        lda     tmp2
        sta     ppu_queue,x
        inx
        jmp     @L8CD6

@L8D03:  stx     tmp0
        rts

; Queues 12 label ExRAM bytes from bank $02's $A79B + $D7
QueueToolLabelExram:
        ldx     tmp0+1
        lda     $7A
        sta     ram_queue,x
        inx
        lda     $7B
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     $7E
        sta     ram_queue,x
        inx
        ldy     $D7
@L8D1F:  lda     $A79B,y
        sta     ram_queue,x
        inx
        iny
        dec     $7E
        bne     @L8D1F
        lda     $7F
        beq     @L8D4F
        sta     $7E
        lda     #$00
        sta     $7F
        lda     $7A
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $7B
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     $7E
        sta     ram_queue,x
        inx
        jmp     @L8D1F

@L8D4F:  stx     tmp0+1
        rts

; Opens window $0A; Left/Right/Up/Down flips $C9 between 0 and 1 (tool size $C0 becomes 3 or 4) and redraws the label; A or B closes it
ChooseTool0CVariant:
        jsr     HideAllSprites
        jsr     OpenTool0CWindow
        lda     #$FF
        sta     $37
        jsr     DrawToolLabel
@L8D5F:  jsr     WaitForNmi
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
        bne     @L8D8E
        lda     pad1_pressed
        and     #$C0
        beq     @L8D5F
        bne     @L8DAF
@L8D8E:  jsr     PlaySfx2_40
        lda     tool0C_variant
        beq     @L8DA3
        lda     #$03
        sta     tool_size
        lda     #$00
        sta     tool0C_variant
        jsr     DrawToolLabel
        jmp     @L8D5F

@L8DA3:  lda     #$04
        sta     tool_size
        inc     tool0C_variant
        jsr     DrawToolLabel
        jmp     @L8D5F

@L8DAF:  jsr     HideAllSprites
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
        sta     $37
        jsr     DrawToolLabel
@L8DD6:  jsr     WaitForNmi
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
        bne     @L8E05
        lda     pad1_pressed
        and     #$C0
        beq     @L8DD6
        bne     @L8E1E
@L8E05:  jsr     PlaySfx2_40
        lda     tool0B_variant
        beq     @L8E16
        lda     #$00
        sta     tool0B_variant
        jsr     DrawToolLabel
        jmp     @L8DD6

@L8E16:  inc     tool0B_variant
        jsr     DrawToolLabel
        jmp     @L8DD6

@L8E1E:  jsr     HideAllSprites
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
        bcc     @L8E44
        sbc     #$1E
@L8E44:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     $7A
        txa
        clc
        adc     #$20
        sta     $7B
        lda     scroll_x
        lsr     a
        sta     tmp0+1
        clc
        adc     #$07
        cmp     #$20
        bcc     @L8E68
        sbc     #$20
@L8E68:  clc
        adc     $7A
        sta     $7A
        and     #$1F
        cmp     #$17
        bcc     @L8E81
        sbc     #$16
        sta     $7F
        lda     #$0A
        sec
        sbc     $7F
        sta     $7E
        jmp     @L8E89

@L8E81:  lda     #$0A
        sta     $7E
        lda     #$00
        sta     $7F
@L8E89:  lda     tmp0
        cmp     #$11
        bcc     @L8EA0
        cmp     #$14
        bcs     @L8EA0
        sec
        sbc     #$10
        sta     $7D
        lda     #$04
        sec
        sbc     $7D
        sta     $7C
        rts

@L8EA0:  lda     #$04
        sta     $7C
        lda     #$00
        sta     $7D
        rts

        .byte   $A5,$7A,$48,$A5,$7B,$48,$A6,$00
        .byte   $A0,$00,$A5,$7C,$85,$02,$A5,$7D
        .byte   $85,$03,$A5,$7E,$85,$04,$A5,$7F
        .byte   $85,$05,$A5,$7A,$9D,$00,$03,$E8
        .byte   $A5,$7B,$9D,$00,$03,$E8,$A5,$04
        .byte   $9D,$00,$03,$E8,$B9,$B3,$8F,$9D
        .byte   $00,$03,$E8,$C8,$C6,$04,$D0,$F4
        .byte   $A5,$05,$F0,$1D,$85,$04,$A9,$00
        .byte   $85,$05,$A5,$7A,$29,$E0,$9D,$00
        .byte   $03,$E8,$A5,$7B,$9D,$00,$03,$E8
        .byte   $A5,$04,$9D,$00,$03,$E8,$4C,$D5
        .byte   $8E,$A5,$7A,$18,$69,$20,$85,$7A
        .byte   $A5,$7B,$69,$00,$85,$7B,$C6,$02
        .byte   $D0,$A8,$A5,$03,$F0,$12,$85,$02
        .byte   $A9,$00,$85,$03,$A5,$7A,$29,$1F
        .byte   $85,$7A,$A9,$20,$85,$7B,$D0,$92
        .byte   $86,$00,$68,$85,$7B,$68,$85,$7A
        .byte   $60,$A6,$01,$A5,$7B,$18,$69,$3C
        .byte   $85,$7B,$A5,$7C,$85,$02,$A5,$7D
        .byte   $85,$03,$A5,$7E,$85,$04,$A5,$7F
        .byte   $85,$05,$A5,$7A,$9D,$00,$04,$E8
        .byte   $A5,$7B,$9D,$00,$04,$E8,$A5,$04
        .byte   $9D,$00,$04,$E8,$A9,$41,$9D,$00
        .byte   $04,$E8,$C8,$C6,$04,$D0,$F5,$A5
        .byte   $05,$F0,$1D,$85,$04,$A9,$00,$85
        .byte   $05,$A5,$7A,$29,$E0,$9D,$00,$04
        .byte   $E8,$A5,$7B,$9D,$00,$04,$E8,$A5
        .byte   $04,$9D,$00,$04,$E8,$4C,$5D,$8F
        .byte   $A5,$7A,$18,$69,$20,$85,$7A,$A5
        .byte   $7B,$69,$00,$85,$7B,$C6,$02,$D0
        .byte   $A9,$A5,$03,$F0,$12,$85,$02,$A9
        .byte   $00,$85,$03,$A5,$7A,$29,$1F,$85
        .byte   $7A,$A9,$5C,$85,$7B,$D0,$93,$86
        .byte   $01,$60,$70,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$76,$71,$DC,$79,$7A
        .byte   $7B,$7C,$DC,$DC,$DC,$77,$72,$DC
        .byte   $7D,$7E,$79,$7C,$7F,$7B,$80,$77
        .byte   $73,$75,$75,$75,$75,$75,$75,$75
        .byte   $75,$78
; Moves a hand cursor in the open menu window until A picks an item that closes it (carry set, A = item) or B cancels (carry clear). A on the window's top-left corner drags the window
RunMenuWindow:
        lda     #$36
        sta     MMC5_CHR_BANK3
        jsr     SetMenuCursorBounds
        lda     menu_number
        cmp     #$03
        bne     @L8FF3
        lda     $A3
        sta     menu_cursor_x
        lda     $A4
        sta     menu_cursor_y
        bne     @L8FFB
@L8FF3:  lda     $A5
        sta     menu_cursor_x
        lda     $A6
        sta     menu_cursor_y
@L8FFB:  jsr     WaitForNmi
        jsr     MoveMenuCursor
        lda     menu_number
        cmp     #$03
        bne     @L900F
        lda     menu_cursor_x
        sta     $A3
        lda     menu_cursor_y
        sta     $A4
@L900F:  lda     pad1_held
        and     #$80
        bne     @L9018
        jsr     DropWindow
@L9018:  lda     pad1_held
        beq     @L907F
        lda     pad1_pressed
        beq     @L9064
        and     #$80
        beq     @L904E
        lda     menu_cursor_y
        lsr     a
        lsr     a
        lsr     a
        cmp     window_y
        beq     @L9073
        jsr     PickMenuItem
        bcc     @L907F
        pha
        lda     menu_number
        cmp     #$04
        beq     @L904A
        jsr     HideAllSprites
        jsr     WaitForNmi
        jsr     SetDefaultChrBanks
        lda     #$00
        sta     menu_cursor_blink
        pla
        sec
        rts

@L904A:  pla
        jmp     @L9054

@L904E:  lda     pad1_pressed
        and     #$40
        beq     @L9064
@L9054:  jsr     HideAllSprites
        jsr     WaitForNmi
        jsr     SetDefaultChrBanks
        lda     #$00
        sta     menu_cursor_blink
        clc
        rts

@L9064:  lda     pad1_held
        and     #$80
        beq     @L907F
        lda     menu_cursor_y
        lsr     a
        lsr     a
        lsr     a
        cmp     window_y
        bne     @L907F
@L9073:  lda     menu_cursor_x
        lsr     a
        lsr     a
        lsr     a
        cmp     window_x
        bne     @L907F
        jsr     StartWindowDrag
@L907F:  jsr     DrawMenuMarks
        jsr     HideUnusedSprites
        jmp     @L8FFB

; Cursor limits in pixels from the window's position and size: $A5/$A6 minimum, $A7/$A8 maximum
SetMenuCursorBounds:
        lda     window_x
        asl     a
        asl     a
        asl     a
        sta     $A5
        lda     window_y
        asl     a
        asl     a
        asl     a
        sta     $A6
        lda     window_width
        asl     a
        asl     a
        asl     a
        clc
        adc     $A5
        bcc     @L90A2
        lda     #$FF
@L90A2:  sta     $A7
        lda     window_height
        asl     a
        asl     a
        asl     a
        clc
        adc     $A6
        sta     $A8
        rts

; Moves the menu cursor $A1/$A2 two pixels per frame with the d-pad, inside the window; blinks it via $0514. While dragging, DragWindowOutline instead
MoveMenuCursor:
        lda     window_dragging
        beq     @L90B6
        jmp     DragWindowOutline

@L90B6:  lda     pad1_held
        and     #$0F
        lsr     a
        bcc     @L90D1
        pha
        lda     menu_cursor_x
        clc
        adc     #$02
        bcs     @L90C9
        cmp     $A7
        bcc     @L90CE
@L90C9:  lda     $A7
        sec
        sbc     #$01
@L90CE:  sta     menu_cursor_x
        pla
@L90D1:  lsr     a
        bcc     @L90E5
        pha
        lda     menu_cursor_x
        sec
        sbc     #$02
        bcc     @L90E0
        cmp     $A5
        bcs     @L90E2
@L90E0:  lda     $A5
@L90E2:  sta     menu_cursor_x
        pla
@L90E5:  lsr     a
        bcc     @L90FC
        pha
        lda     menu_cursor_y
        clc
        adc     #$02
        bcs     @L90F4
        cmp     $A8
        bcc     @L90F9
@L90F4:  lda     $A8
        sec
        sbc     #$01
@L90F9:  sta     menu_cursor_y
        pla
@L90FC:  lsr     a
        bcc     @L910E
        lda     menu_cursor_y
        sec
        sbc     #$02
        bcc     @L910A
        cmp     $A6
        bcs     @L910C
@L910A:  lda     $A6
@L910C:  sta     menu_cursor_y
@L910E:  lda     pad1_held
        beq     @L9117
        lda     #$FF
        sta     menu_cursor_blink
@L9117:  lda     menu_cursor_blink
        bmi     @L9122
        and     #$0F
        cmp     #$0A
        bcs     @L9133
@L9122:  lda     #$00
        sta     sprite_id
        sta     sprite_attr
        lda     menu_cursor_x
        sta     sprite_x
        lda     menu_cursor_y
        sta     sprite_y
        jsr     DrawMetaspriteFlip
@L9133:  ldx     menu_cursor_blink
        bmi     @L9142
        inx
        cpx     #$20
        bcc     @L913F
        ldx     #$00
@L913F:  stx     menu_cursor_blink
@L9142:  rts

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
        bcc     @L9173
        pha
        lda     menu_cursor_x
        clc
        adc     #$02
        bcs     @L916E
        cmp     tmp0
        bcc     @L9170
@L916E:  lda     tmp0
@L9170:  sta     menu_cursor_x
        pla
@L9173:  lsr     a
        bcc     @L9183
        pha
        lda     menu_cursor_x
        sec
        sbc     #$02
        bcs     @L9180
        lda     #$00
@L9180:  sta     menu_cursor_x
        pla
@L9183:  lsr     a
        bcc     @L9197
        pha
        lda     menu_cursor_y
        clc
        adc     #$02
        bcs     @L9192
        cmp     tmp0+1
        bcc     @L9194
@L9192:  lda     tmp0+1
@L9194:  sta     menu_cursor_y
        pla
@L9197:  lsr     a
        bcc     @L91A7
        lda     menu_cursor_y
        sec
        sbc     #$02
        cmp     #$28
        bcs     @L91A5
        lda     #$28
@L91A5:  sta     menu_cursor_y
@L91A7:  lda     #$00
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
        bne     @L924F
        rts

@L924F:  jsr     HideAllSprites
        lda     menu_cursor_x
        and     #$F8
        cmp     $A5
        bne     @L9262
        lda     menu_cursor_y
        and     #$F8
        cmp     $A6
        beq     @L928C
@L9262:  jsr     CloseWindow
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
@L928C:  lda     #$00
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
@L92B8:  lda     (tmp2),y
        clc
        adc     #$03
        sta     tmp4
        lda     tmp0
        cmp     (tmp2),y
        bcc     @L92F4
        cmp     tmp4
        bcs     @L92F4
        iny
        lda     (tmp2),y
        clc
        adc     #$03
        sta     tmp4
        lda     tmp0+1
        cmp     (tmp2),y
        bcc     @L92F5
        cmp     tmp4
        bcs     @L92F5
        ldx     window_type
        cpx     #$04
        beq     @L9331
        pha
        jsr     PlaySfx01
        pla
        cpx     #$00
        beq     @L92FD
        dex
        beq     @L9304
        dex
        beq     @L9326
        lda     tmp4+1
        sec
        rts

@L92F4:  iny
@L92F5:  iny
        inc     tmp4+1
        dex
        bne     @L92B8
        clc
        rts

@L92FD:  lda     tmp4+1
        sta     game_speed
        clc
        rts

@L9304:  ldx     tmp4+1
        lda     option_flags
        eor     MenuToggleBits,x
        sta     option_flags
        and     #$08
        bne     @L9317
        lda     #$80
        bne     @L931D
@L9317:  ldy     city_class
        lda     CityClassSongs,y
@L931D:  cmp     $07F6
        beq     @L9324
        sta     music_request
@L9324:  clc
        rts

@L9326:  ldx     tmp4+1
        lda     disaster_request
        eor     MenuToggleBits,x
        sta     disaster_request
        clc
        rts

@L9331:  ldx     tmp4+1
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
        sta     $AA
        lda     window_y
        asl     a
        asl     a
        asl     a
        sta     $AB
        ldx     window_type
        beq     @L93A8
        dex
        beq     @L93C6
        dex
        beq     @L93F5
        rts

@L93A8:  ldx     game_speed
        lda     SpeedMarkX,x
        clc
        adc     $AA
        sta     sprite_x
        lda     SpeedMarkY,x
        clc
        adc     $AB
        sta     sprite_y
        lda     #$05
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

@L93C6:  lda     option_flags
        ldx     #$00
@L93CB:  lsr     a
        bcc     @L93EF
        pha
        txa
        pha
        lda     Menu1MarkX,x
        clc
        adc     $AA
        sta     sprite_x
        lda     Menu1MarkY,x
        clc
        adc     $AB
        sta     sprite_y
        lda     #$05
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jsr     DrawMetaspriteFlip
        pla
        tax
        pla
@L93EF:  inx
        cpx     #$04
        bcc     @L93CB
        rts

@L93F5:  lda     disaster_request
        ldx     #$00
@L93F9:  lsr     a
        bcc     @L941D
        pha
        txa
        pha
        lda     Menu2MarkX,x
        clc
        adc     $AA
        sta     sprite_x
        lda     Menu2MarkY,x
        clc
        adc     $AB
        sta     sprite_y
        lda     #$05
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jsr     DrawMetaspriteFlip
        pla
        tax
        pla
@L941D:  inx
        cpx     #$06
        bcc     @L93F9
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
@L9446:  jsr     OpenWindowStep
        jsr     WaitForNmi
        lda     window_opening
        bne     @L9446
        jsr     RestoreBankA000
        rts

; Queues the next line of the opening window; clears $85 after the last one
OpenWindowStep:
        lda     #$00
        sta     window_save_request
        lda     window_opening
        bne     @L9464
        lda     #$FF
        sta     window_opening
        lda     #$00
        sta     window_line
@L9464:  jsr     QueuesBusy
        bcc     @L946A
        rts

@L946A:  ldx     window_slot
        jsr     LoadWindowShape
        bcs     @L94AB
        lda     window_by_columns,x
        bne     @L9490
        lda     window_line
        cmp     window_height,x
        bcc     @L9480
        lda     #$00
        sta     window_opening
        rts

@L9480:  jsr     CopyWindowLine
        jsr     WindowRowAddress
        jsr     RequestWindowSave
        jsr     QueueWindowRowTiles
        jsr     QueueWindowRowExram
        rts

@L9490:  lda     window_line
        cmp     window_width,x
        bcc     @L949B
        lda     #$00
        sta     window_opening
        rts

@L949B:  jsr     CopyWindowLine
        jsr     WindowColumnAddress
        jsr     RequestWindowSave
        jsr     QueueWindowColumnTiles
        jsr     QueueWindowColumnExram
        rts

@L94AB:  brk
; Closes the window in slot $89 one line per frame, putting back the saved background. Sets sfx_request $20 and maps bank $02 while it runs
CloseWindow:
        lda     #$20
        sta     sfx_request
        jsr     MapBank02
@L94B3:  jsr     CloseWindowStep
        jsr     WaitForNmi
        lda     window_closing
        bne     @L94B3
        jsr     RestoreBankA000
        rts

; Queues the next saved line (last line first); clears $86 after the first one
CloseWindowStep:
        ldx     window_slot
        lda     #$00
        sta     window_save_request
        lda     window_closing
        bne     @L94DC
        lda     #$FF
        sta     window_closing
        lda     window_height,x
        ldy     window_by_columns,x
        beq     @L94D7
        lda     window_width,x
@L94D7:  sec
        sbc     #$01
        sta     window_line
@L94DC:  jsr     QueuesBusy
        bcc     @L94E2
        rts

@L94E2:  lda     window_by_columns,x
        bne     @L94F8
        jsr     WindowRowAddress
        jsr     QueueSavedRowTiles
        jsr     QueueSavedRowExram
        dec     window_line
        bpl     @L94F7
        lda     #$00
        sta     window_closing
@L94F7:  rts

@L94F8:  jsr     WindowColumnAddress
        jsr     QueueSavedColumnTiles
        jsr     QueueSavedColumnExram
        dec     window_line
        bpl     @L9509
        lda     #$00
        sta     window_closing
@L9509:  rts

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
        bcs     @L954D
        lda     $A87A,y
        sta     window_height,x
        cmp     #$11
        bcs     @L954D
        lda     $A88D,y
        sta     window_by_columns,x
        lda     PartOriginOffsetWords+4,y
        sta     window_line_length,x
        rts

@L954D:  sec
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
@L957C:  lda     (tmp0),y
        sta     tile_buffer,x
        lda     (tmp2),y
        iny
        sta     row_exram,x
        inx
        dec     tmp4
        bne     @L957C
        pla
        tax
        rts

; Nametable address $99/$9A of window row $8C, relative to the scroll, and its split at the right edge ($9D/$9E)
WindowRowAddress:
        lda     $012D
        beq     @L9597
        jmp     WindowRowAddressFixed

@L9597:  lda     scroll_x
        lsr     a
        clc
        adc     window_x,x
        cmp     #$20
        bcc     @L95A3
        sbc     #$20
@L95A3:  sta     tmp0
        lda     scroll_y
        lsr     a
        sec
        sbc     #$07
        bcs     @L95AF
        adc     #$1E
@L95AF:  clc
        adc     window_y,x
        adc     window_line
        cmp     #$1E
        bcc     @L95BA
        sbc     #$1E
@L95BA:  ldy     #$20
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
        bcc     @L95E7
        lda     #$20
        sbc     tmp0
        sta     $9D
        lda     window_line_length,x
        sec
        sbc     $9D
        sta     $9E
        rts

@L95E7:  lda     window_line_length,x
        sta     $9D
        lda     #$00
        sta     $9E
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
        sta     $9D
        lda     #$00
        sta     $9E
        rts

; Nametable address $99/$9A of window column $8C, relative to the scroll, and its split at the bottom edge ($9D/$9E)
WindowColumnAddress:
        lda     $012D
        beq     @L9622
        jmp     WindowColumnAddressFixed

@L9622:  lda     scroll_x
        lsr     a
        clc
        adc     window_x,x
        cmp     #$20
        bcc     @L962E
        sbc     #$20
@L962E:  clc
        adc     window_line
        cmp     #$20
        bcc     @L9637
        sbc     #$20
@L9637:  sta     tmp0
        lda     scroll_y
        lsr     a
        sec
        sbc     #$07
        bcs     @L9643
        adc     #$1E
@L9643:  clc
        adc     window_y,x
        cmp     #$1E
        bcc     @L964C
        sbc     #$1E
@L964C:  pha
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
        bcs     @L9678
        sta     $9D
        lda     window_line_length,x
        sec
        sbc     $9D
        sta     $9E
        rts

@L9678:  lda     window_line_length,x
        sta     $9D
        lda     #$00
        sta     $9E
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
        sta     $9D
        lda     #$00
        sta     $9E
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
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L96D0:  lda     tile_buffer,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp0
        bne     @L96D0
        lda     tmp0+1
        beq     @L96FE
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
        beq     @L96D0
@L96FE:  sty     ppu_queue_write
        rts

; Queues $0700 as a column at $99/$9A
QueueWindowColumnTiles:
        ldy     ppu_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L9723:  lda     tile_buffer,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp0
        bne     @L9723
        lda     tmp0+1
        beq     @L9751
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
        beq     @L9723
@L9751:  sty     ppu_queue_write
        rts

; Queues $0720 as a row of ExRAM bytes at $99/$9A
QueueWindowRowExram:
        ldy     ram_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L9774:  lda     row_exram,x
        inx
        sta     ram_queue,y
        iny
        dec     tmp0
        bne     @L9774
        lda     tmp0+1
        beq     @L97A2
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
        beq     @L9774
@L97A2:  sty     ram_queue_write
        rts

; Queues $0720 as a column of ExRAM bytes at $99/$9A
QueueWindowColumnExram:
        ldy     ram_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L97C7:  lda     row_exram,x
        inx
        sta     ram_queue,y
        iny
        dec     tmp0
        bne     @L97C7
        lda     tmp0+1
        beq     @L97F5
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
        beq     @L97C7
@L97F5:  sty     ram_queue_write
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
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L981D:  lda     window_slot
        beq     @L9827
        lda     $7D40,y
        jmp     @L982A

@L9827:  lda     window_save_tiles,y
@L982A:  iny
        sta     ppu_queue,x
        inx
        dec     tmp0
        bne     @L981D
        lda     tmp0+1
        beq     @L9856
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
        jmp     @L981D

@L9856:  stx     ppu_queue_write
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
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L9880:  lda     window_slot
        beq     @L988A
        lda     $7D40,y
        jmp     @L988D

@L988A:  lda     window_save_tiles,y
@L988D:  iny
        sta     ppu_queue,x
        inx
        dec     tmp0
        bne     @L9880
        lda     tmp0+1
        beq     @L98B9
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
        jmp     @L9880

@L98B9:  stx     ppu_queue_write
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
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L98E1:  lda     window_slot
        beq     @L98EB
        lda     $7F20,y
        jmp     @L98EE

@L98EB:  lda     window_save_exram,y
@L98EE:  iny
        sta     ram_queue,x
        inx
        dec     tmp0
        bne     @L98E1
        lda     tmp0+1
        beq     @L991A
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
        jmp     @L98E1

@L991A:  stx     ram_queue_write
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
        lda     $9D
        sta     tmp0
        lda     $9E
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
@L9944:  lda     window_slot
        beq     @L994E
        lda     $7F20,y
        jmp     @L9951

@L994E:  lda     window_save_exram,y
@L9951:  iny
        sta     ram_queue,x
        inx
        dec     tmp0
        bne     @L9944
        lda     tmp0+1
        beq     @L997D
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
        jmp     @L9944

@L997D:  stx     ram_queue_write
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
        lda     $0502
        ldy     #$80
        sty     tmp0+1
        ldy     #$80
        bne     L99B1
; Puts the 5 tiles for $0503 in $0700,x (label tile $81, tile base $80)
BuildDemandColumn2:
        lda     $0503
        ldy     #$80
        sty     tmp0+1
        ldy     #$81
        bne     L99B1
; Puts the 5 tiles for $0504 in $0700,x (label tile $82, tile base 0); positive values fill the two tiles above the label, negative the two below
BuildDemandColumn3:
        lda     $0504
        ldy     #$00
        sty     tmp0+1
        ldy     #$82
L99B1:  sty     tmp0
        and     #$FF
        bmi     @L99F9
        pha
        sec
        sbc     #$08
        bcs     @L99BF
        lda     #$00
@L99BF:  tay
        lda     $B740,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        pla
        cmp     #$09
        bcc     @L99D1
        lda     #$08
@L99D1:  tay
        lda     $B746,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     tmp0
        sta     tile_buffer,x
        inx
        ldy     #$00
        lda     $B74F,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     $B758,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        rts

@L99F9:  eor     #$FF
        clc
        adc     #$01
        pha
        pha
        ldy     #$00
        lda     $B740,y
        clc
        adc     tmp0+1
        sta     tile_buffer,x
        inx
        lda     $B746,y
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
        bcs     @L9A24
        lda     #$00
@L9A24:  tay
        lda     $B758,y
        clc
        adc     tmp0+1
        sta     tile_buffer+1,x
        pla
        cmp     #$09
        bcc     @L9A35
        lda     #$08
@L9A35:  tay
        lda     $B74F,y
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
        bcc     @L9A4E
        sbc     #$1E
@L9A4E:  sta     tmp0+1
        clc
        adc     #$04
        cmp     #$1E
        bcc     @L9A64
        sbc     #$1D
        sta     tmp2+1
        lda     #$05
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @L9A6C
@L9A64:  lda     #$05
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@L9A6C:  lda     scroll_x
        lsr     a
        clc
        adc     #$02
        cmp     #$20
        bcc     @L9A78
        sbc     #$20
@L9A78:  sta     tmp0
        clc
        adc     #$02
        cmp     #$20
        bcc     @L9A8E
        sbc     #$1F
        sta     tmp4+1
        lda     #$03
        sec
        sbc     tmp4+1
        sta     tmp4
        bne     @L9A96
@L9A8E:  lda     #$03
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@L9A96:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @L9AAC
        inx
@L9AAC:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

; Queues the meter from $0700 as three 5-tile columns
QueueDemandMeter:
        ldx     #$00
        ldy     ppu_queue_write
@L9AB8:  lda     tmp2+1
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
@L9AD2:  lda     tile_buffer,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp6
        bne     @L9AD2
        lda     tmp6+1
        beq     @L9B01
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
        jmp     @L9AD2

@L9B01:  dec     tmp4
        beq     @L9B0A
        inc     tmp0
        jmp     @L9AB8

@L9B0A:  lda     tmp4+1
        beq     @L9B1D
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     @L9AB8

@L9B1D:  sty     ppu_queue_write
        rts

; While $AC is set and the queues are free: queues the ExRAM bytes of all 14 tool icons by their 2-bit state in $AD-$B0, then clears $AC
RecolorToolbar:
        lda     toolbar_recolor
        beq     @L9B5D
        jsr     QueuesBusy
        bcs     @L9B5D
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
@L9B3D:  jsr     NextToolStateBits
        bcc     @L9B48
        jsr     RecolorToolIconDisabled
        jmp     @L9B55

@L9B48:  and     #$FF
        bpl     @L9B52
        jsr     RecolorToolIconAlt
        jmp     @L9B55

@L9B52:  jsr     RecolorToolIconNormal
@L9B55:  dec     tmp2+1
        bpl     @L9B3D
        lda     #$00
        sta     toolbar_recolor
@L9B5D:  rts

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
        sta     $B2
        lda     #$B6
        sta     $B3
        jsr     QueueToolIconExram
        rts

; Tool state 01: ExRAM set at bank $0D $B6D0
RecolorToolIconAlt:
        lda     tmp2+1
        jsr     ToolIconExramAddress
        lda     tmp2+1
        jsr     TimesFourToY
        lda     #$D0
        sta     $B2
        lda     #$B6
        sta     $B3
        jsr     QueueToolIconExram
        rts

; Tool state 1x (the bit IsToolDisabled tests): ExRAM set at bank $0D $B708
RecolorToolIconDisabled:
        lda     tmp2+1
        jsr     ToolIconExramAddress
        lda     tmp2+1
        jsr     TimesFourToY
        lda     #$08
        sta     $B2
        lda     #$B7
        sta     $B3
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
        bcc     @L9BC6
        sec
        sbc     #$1E
@L9BC6:  ldx     #$20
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
        bne     @L9BEC
        iny
        iny
@L9BEC:  clc
        adc     tmp0+1
        sta     $B4
        txa
        ora     #$5C
        sta     $B5
        cmp     #$5F
        bne     @L9C01
        lda     $B4
        cmp     #$A0
        bcc     @L9C01
        iny
@L9C01:  sty     $B6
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
        lda     $B4
        sta     ram_queue,x
        inx
        lda     $B5
        sta     ram_queue,x
        inx
        lda     $B6
        and     #$02
        bne     @L9C58
        lda     #$02
        sta     ram_queue,x
        inx
        jsr     QueueTwoIconBytes
        lda     $B6
        lsr     a
        bcs     @L9C3E
        lda     $B4
        clc
        adc     #$20
        sta     ram_queue,x
        inx
        lda     $B5
        adc     #$00
        sta     ram_queue,x
        inx
        jmp     @L9C4C

@L9C3E:  lda     $B4
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
@L9C4C:  lda     #$02
        sta     ram_queue,x
        inx
        jsr     QueueTwoIconBytes
        stx     ram_queue_write
        rts

@L9C58:  lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        lda     $B4
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $B5
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        lda     $B6
        lsr     a
        bcs     @L9C8C
        lda     $B4
        clc
        adc     #$20
        sta     $B4
        lda     $B5
        adc     #$00
        sta     $B5
        bne     @L9C96
@L9C8C:  lda     $B4
        and     #$1F
        sta     $B4
        lda     #$5C
        sta     $B5
@L9C96:  lda     $B4
        sta     ram_queue,x
        inx
        lda     $B5
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     QueueOneIconByte
        lda     $B4
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $B5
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
        lda     ($B2),y
        iny
        sta     ram_queue,x
        inx
; Copies ($B2),y to ram_queue,x
QueueOneIconByte:
        lda     ($B2),y
        iny
        sta     ram_queue,x
        inx
        rts

; While $53 is set and the queues are free: queues one row of the map rectangle $54-$57 (tiles and ExRAM); after the last row swaps in the waiting rectangle (bank $0D $A11A)
RedrawMapRectRow:
        jsr     QueuesBusy
        bcs     @L9D0A
        lda     redraw_rect
        beq     @L9D0A
        jsr     ClipMapRect
        lda     ppu_queue_write
        sta     $62
        lda     ram_queue_write
        sta     $63
@L9CE8:  jsr     MapRectRowAddress
        jsr     QueueMapRowHeaders
        sec
@L9CEF:  jsr     GetCellGfx
        jsr     QueueCellGfx
        jsr     NextMapRectCell
        bcc     @L9CEF
        jsr     NextMapRectRow
        bcc     @L9CE8
        jsr     FinishMapRect
        lda     $62
        sta     ppu_queue_write
        lda     $63
        sta     ram_queue_write
@L9D0A:  rts

; lda #0 / sta $53 / rts: would clear the redraw_rect flag. Nothing refers to it
UnusedCancelMapRedraw:
        lda     #$00
        sta     redraw_rect
        rts

; Carry set if the PPU queue or the RAM queue still holds data
QueuesBusy:
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     @L9D1E
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     @L9D1E
        clc
        rts

@L9D1E:  sec
        rts

; Clips $54-$57 to the map view and works out its screen column $58 and row $59; $64 = rows this call (at most 1), $65 = $FF if more remain
ClipMapRect:
        lda     redraw_rect+3
        bpl     @L9D26
        lda     #$00
@L9D26:  cmp     view_y
        bcs     @L9D2C
        lda     view_y
@L9D2C:  sta     redraw_rect+3
        sec
        sbc     view_y
        sta     $59
        lda     redraw_rect+4
        sec
        sbc     view_y
        cmp     #$15
        bcc     @L9D43
        lda     #$14
        clc
        adc     view_y
        sta     redraw_rect+4
@L9D43:  lda     redraw_rect+1
        bpl     @L9D49
        lda     #$00
@L9D49:  cmp     view_x
        bcs     @L9D4F
        lda     view_x
@L9D4F:  sta     redraw_rect+1
        sec
        sbc     view_x
        clc
        adc     #$07
        sta     $58
        lda     redraw_rect+2
        sec
        sbc     view_x
        cmp     #$19
        bcc     @L9D69
        lda     #$18
        clc
        adc     view_x
        sta     redraw_rect+2
@L9D69:  ldx     #$00
        lda     redraw_rect+4
        sec
        sbc     redraw_rect+3
        adc     #$00
        cmp     #$02
        bcc     @L9D7A
        lda     #$01
        ldx     #$FF
@L9D7A:  sta     $64
        stx     $65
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
        adc     $59
        cmp     #$1E
        bcc     @L9D8E
        sbc     #$1E
@L9D8E:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     scroll_x
        lsr     a
        clc
        adc     $58
        and     #$1F
        pha
        clc
        adc     tmp0
        sta     $66
        sta     $68
        txa
        ora     #$20
        sta     $67
        txa
        ora     #$5C
        sta     $69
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
        beq     @L9DD9
        bcc     @L9DD9
        sbc     tmp0
        sta     $6B
        lda     tmp0
        sta     $6A
        jmp     @L9DDF

@L9DD9:  sta     $6A
        lda     #$00
        sta     $6B
@L9DDF:  lda     redraw_rect+1
        sta     tile_x
        lda     redraw_rect+3
        sta     tile_y
        rts

; Starts a run in both queues at $66/$67 and $68/$69 with length $6A
QueueMapRowHeaders:
        ldx     $62
        lda     $66
        sta     ppu_queue,x
        inx
        lda     $67
        sta     ppu_queue,x
        inx
        lda     $6A
        sta     ppu_queue,x
        inx
        stx     $62
        ldx     $63
        lda     $68
        sta     ram_queue,x
        inx
        lda     $69
        sta     ram_queue,x
        inx
        lda     $6A
        sta     ram_queue,x
        inx
        stx     $63
        rts

; Appends $6C to the PPU run and $6D to the RAM run
QueueCellGfx:
        ldx     $62
        lda     tile_chr
        sta     ppu_queue,x
        inx
        stx     $62
        ldx     $63
        lda     tile_exram
        sta     ram_queue,x
        inx
        stx     $63
        rts

; Steps to the next cell; starts a new run at the left edge when the row wraps. Carry set at the end of the row
NextMapRectCell:
        inc     tile_x
        dec     $6A
        bne     @L9E6A
        lda     $6B
        beq     @L9E6C
        sta     $6A
        lda     #$00
        sta     $6B
        ldx     $62
        lda     $66
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     $67
        sta     ppu_queue,x
        inx
        lda     $6A
        sta     ppu_queue,x
        inx
        stx     $62
        ldx     $63
        lda     $68
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $69
        sta     ram_queue,x
        inx
        lda     $6A
        sta     ram_queue,x
        inx
        stx     $63
@L9E6A:  clc
        rts

@L9E6C:  sec
        rts

; Map cell $5A/$5B -> tile $6C and ExRAM byte $6D. Carry clear continues from the last cell's pointer $6E. Cells off the map give $DF/$01
GetCellGfx:
        lda     tile_ptr+1
        beq     @L9E7C
        bcs     @L9E7C
        lda     tile_x
        cmp     #$4C
        bcs     @L9E86
        bcc     @L9EAF
@L9E7C:  lda     tile_x
        cmp     #$4C
        bcs     @L9E86
        ora     tile_y
        bpl     @L9E93
@L9E86:  lda     #$00
        sta     tile_ptr+1
        lda     #$DF
        sta     tile_chr
        lda     #$01
        sta     tile_exram
        rts

@L9E93:  lda     tile_y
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
        bne     @L9EB5
@L9EAF:  inc     tile_ptr
        bne     @L9EB5
        inc     tile_ptr+1
@L9EB5:  ldx     #$00
        ldy     #$00
        lda     (tile_ptr),y
        bpl     @L9EC4
        cmp     #$90
        bcs     @L9ED3
        jsr     LookupPartAnchorTile
@L9EC4:  ldy     #$01
        sty     anim_group
        stx     anim_index
        jsr     GetAnimatedBuildingTile
        bcc     @L9ED6
        bcs     @L9ED9
@L9ED3:  jsr     ClassifyAnimatedTile
@L9ED6:  jsr     LookupTileGfx
@L9ED9:  jsr     ApplyTileAnimation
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
; A = map tile, X = part: reads tile $6C and ExRAM byte $6D from the list bank $0D's pointers $B884/$B983 give for that tile
LookupTileGfx:
        stx     tmp2
        tax
        lda     $B884,x
        sta     tmp0
        lda     $B983,x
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
        inc     $59
        dec     $64
        beq     @L9F20
        clc
        rts

@L9F20:  sec
        rts

; If no rows remain ($65 = 0), swaps in the waiting rectangle (bank $0D $A11A)
FinishMapRect:
        lda     $65
        bne     @L9F29
        jsr     SwapRedrawRectAndClear
@L9F29:  rts

; CenterViewOnEvent, but only when bit 2 of $060A is set
AutoCenterOnEvent:
        lda     option_flags
        and     #$04
        bne     CenterViewOnEvent
        rts

; If $0634 is set and $0635 is 0: moves the map view so $0636/$0637 is near the middle, asks for a full redraw and sets $0635 = 30
CenterViewOnEvent:
        lda     event_pending
        beq     @L9F7B
        lda     $0635
        bne     @L9F7B
        lda     event_x
        sec
        sbc     #$0C
        bcs     @L9F48
        lda     #$00
        beq     @L9F4E
@L9F48:  cmp     #$35
        bcc     @L9F4E
        lda     #$35
@L9F4E:  sta     view_x
        sta     redraw_rect+1
        clc
        adc     #$18
        sta     redraw_rect+2
        lda     event_y
        sec
        sbc     #$0A
        bcs     @L9F63
        lda     #$00
        beq     @L9F69
@L9F63:  cmp     #$37
        bcc     @L9F69
        lda     #$37
@L9F69:  sta     view_y
        sta     redraw_rect+3
        clc
        adc     #$14
        sta     redraw_rect+4
        lda     #$1E
        sta     $0635
        lda     #$FF
        sta     redraw_rect
@L9F7B:  rts

; Run once by MainModeStep: sets the view origin ($51/$52; 25,27 for start_type 3), the cursor and tool size, builds the screen (bank $0D $BF1F), loads the month palette and fades in
InitMapScreen:
        lda     start_type
        cmp     #$03
        bne     @L9F8D
        lda     #$19
        sta     view_x
        lda     #$1B
        sta     view_y
        bne     @L9F93
@L9F8D:  lda     #$00
        sta     view_x
        sta     view_y
@L9F93:  jsr     SetFlagAC
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     $012D
        sta     display_mode
        sta     banner_number
        sta     sprite_palette
        sta     bg_palette
        sta     $054A
        sta     $054B
        sta     menu_request
        lda     #$18
        sta     cursor_x
        sta     $0548
        lda     #$48
        sta     cursor_y
        sta     $0549
        lda     #$01
        sta     tool_size
        jsr     RebuildScreen
        jsr     LoadMonthPalette
        jsr     FadeIn
        jsr     ResetState0539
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
