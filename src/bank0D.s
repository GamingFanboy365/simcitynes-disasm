; PRG bank $0D (8 KiB). Main thread helpers beside bank $0C.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Mode01QueueViewRedraw, ModeHandler09, Mode14ChoosePresent
.export Mode15SwapCursorArea, PlaySfx02, SetSfxRequest, SetMusicRequest
.export SetSfx2Request, PlaySfx2_08, PlaySfx2_04, PlaySfx01, PlaySfx04
.export PlaySfx08, PlaySfx2_20, PlaySfx2_40, QueueTileRowDF, SwapRedrawRect
.export SwapRedrawRectAndClear, QueueMapStripe, QueueMapColumn
.export FillRowTileBuffer, FillColumnTileBuffer, CalcNametableAddr
.export MoveCursorWithPad, ToolSizes, UpdateCursorOnMap, ClampCursor
.export FindMenuItemAtCursor, SetPresentYearIfType0F, RemovePlacedPresent
.export GetToolCost, ToolCosts, PresentCostIndex, GetCursorTile
.export PlaceToolTiles, ReconnectAroundStructure, ReconnectAroundTool
.export ReconnectBorder, BorderListLo, BorderListHi, GetBorderTilePtr
.export ReconnectLineTile, NeighbourMaskPiece, ClipNeighbourMask
.export GetRoadNeighbours, GetRailNeighbours, GetWireNeighbours
.export ReadTileAbove, ReadTileLeft, ReadTileRight, ReadTileBelow
.export IsRoadTile, IsRailLink, PartOriginOffsetWords, IsWireLink
.export BulldozeAtCursor, FindStructureAtCursor, PartOriginOffset
.export PartOffsetX, PartOffsetY, StructureTileCounts, ChooseClearTile
.export QueueRedrawAroundStructure, QueueRedrawAroundTool, CalcCursorMapPtr
.export GetToolTileList, MaybeAltParkList, ToolTileListLo, ToolTileListHi
.export GetStructureFootprint, GetToolFootprint, SetFootprintPtr
.export FootprintLo, FootprintHi, GetAnimatedBuildingTile, AnimTiles60
.export AnimTiles61, AnimTiles71, AnimTiles72, AnimTiles63, AnimTileHandlers
.export ClassifyAnimatedTile, ApplyTileAnimation, UnusedB07D
.export UnusedB07DTableA, UnusedB07DTableB, UnusedB07DTableC
.export UnusedB07DTableD, UnusedB07DTableE, UnusedB07DTableF, RoadAnimTiles
.export AnimTilesBE, AnimTilesB3, IsTileUnpowered, PowerBitMasks
.export ReadMap7962Level, NibbleMasks, UnusedPaletteFragment, SetFlagAC
.export SetMenuIconExram83, SetMenuIconExram82, MenuIconColumn
.export MenuIconWidth, CalcMenuIconExramAddr, QueueMenuIconExram82
.export QueueMenuIconExram83, MenuIconExram82, MenuIconExram83
.export DrawViewMarkerSprites, DrawEdgeMarkerSprites, EdgeMarkerX
.export EdgeMarkerY, EdgeMarkerBlinkBits, ResetState0539, RebuildScreen
.export FlushQueuesUntilEmpty, CallB906Every256Frames

; Labels other banks may use (they are auto-imported there).

.segment "BANK0D"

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
; Mode $01 handler: queues a redraw of the whole map view (bank $0C $871F); once that succeeds sets CHR bank 2 to $3A, $D6=$FF, bit 1 of $3C and $0501=$FF
Mode01QueueViewRedraw:
        jsr     DrawLeftPanel
        bcs     @LA019
        lda     #$3A
        sta     MMC5_CHR_BANK2
        lda     #$FF
        sta     tool_label_request
        lda     panels_shown
        ora     #$02
        sta     panels_shown
        lda     #$FF
        sta     demand_meter_request
@LA019:  jmp     FinishModeStep

; Mode $09 handler: once the PPU/RAM queues are empty calls bank $0C $8BF9 and clears $D6
ModeHandler09:
        jsr     QueuesBusy
        bcs     @LA028
        jsr     DrawToolLabel
        lda     #$00
        sta     tool_label_request
@LA028:  jmp     FinishModeStep

; Mode $14 handler: hides sprites, sets $89/$8A/$93/$95, then runs ChoosePresentLoop (bank $02) between bank $0C's $943F and $94AC; clears $0526
Mode14ChoosePresent:
        jsr     QueuesBusy
        bcs     @LA055
        jsr     HideAllSprites
        lda     #$00
        sta     window_slot
        lda     #$0C
        sta     window_type
        lda     #$07
        sta     window_x
        lda     #$0D
        sta     window_y
        jsr     OpenWindow
        farcall ChoosePresentLoop, $FC, $F2
        jsr     CloseWindow
        lda     #$00
        sta     $0526
@LA055:  jmp     FinishModeStep

; Mode $15 handler: if the cursor is off the map, moves it to the map position saved at $054A/$054B (if any); else saves it there and moves it to $0548/$0549
Mode15SwapCursorArea:
        lda     cursor_on_map
        bne     @LA06C
        lda     $054A
        beq     @LA084
        sta     cursor_x
        lda     $054B
        sta     cursor_y
        inc     cursor_on_map
        bne     @LA084
@LA06C:  lda     cursor_x
        sta     $054A
        lda     cursor_y
        sta     $054B
        lda     $0548
        sta     cursor_x
        lda     $0549
        sta     cursor_y
        lda     #$00
        sta     cursor_on_map
@LA084:  jmp     FinishModeStep

; Sets sfx_request bit 1
PlaySfx02:
        lda     #$02
SetSfxRequest:
        sta     sfx_request
        rts

; sta music_request / rts. Nothing calls it
SetMusicRequest:
        sta     music_request
        rts

SetSfx2Request:
        sta     sfx2_request
        rts

PlaySfx2_08:
        lda     #$08
        bne     SetSfx2Request
PlaySfx2_04:
        lda     #$04
        bne     SetSfx2Request
PlaySfx01:
        lda     #$01
        bne     SetSfxRequest
PlaySfx04:
        lda     #$04
        bne     SetSfxRequest
PlaySfx08:
        lda     #$08
        bne     SetSfxRequest
PlaySfx2_20:
        lda     #$20
        bne     SetSfx2Request
PlaySfx2_40:
        lda     #$40
        bne     SetSfx2Request
; Queues 32 tiles of $DF to the nametable row ($3E/2+27) mod 30. Tentative: blanks the row just below the visible screen
QueueTileRowDF:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1B
        cmp     #$1E
        bcc     @LA0BA
        sbc     #$1E
@LA0BA:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        txa
        clc
        adc     #$20
        sta     tmp0+1
        ldx     ppu_queue_write
        lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     #$20
        tay
        sta     ppu_queue,x
        inx
        lda     #$DF
@LA0E7:  sta     ppu_queue,x
        inx
        dey
        bne     @LA0E7
        stx     ppu_queue_write
        rts

; Swaps the 5 bytes at $53-$57 (redraw_rect) with $5D-$61 (redraw_rect_next)
SwapRedrawRect:
        lda     redraw_rect
        ldx     redraw_rect_next
        sta     redraw_rect_next
        stx     redraw_rect
        lda     redraw_rect+1
        ldx     redraw_rect_next+1
        sta     redraw_rect_next+1
        stx     redraw_rect+1
        lda     redraw_rect+2
        ldx     redraw_rect_next+2
        sta     redraw_rect_next+2
        stx     redraw_rect+2
        lda     redraw_rect+3
        ldx     redraw_rect_next+3
        sta     redraw_rect_next+3
        stx     redraw_rect+3
        lda     redraw_rect+4
        ldx     redraw_rect_next+4
        sta     redraw_rect_next+4
        stx     redraw_rect+4
        rts

; SwapRedrawRect, then clears $5D and $5C
SwapRedrawRectAndClear:
        jsr     SwapRedrawRect
        lda     #$00
        sta     redraw_rect_next
        sta     $5C
        rts

; Queues one row (32 tiles, $71=0) or column (30 tiles) of map tiles to the nametable and the matching ExRAM bytes via ram_queue; $72/$73 give the offset from the view origin
QueueMapStripe:
        lda     $71
        beq     @LA12B
        jmp     QueueMapColumn

@LA12B:  lda     view_x
        sec
        sbc     #$07
        sta     tile_x
        lda     view_y
        clc
        adc     $72
        sta     tile_y
        jsr     FillRowTileBuffer
        lda     scroll_x
        lsr     a
        sta     $74
        lda     scroll_y
        lsr     a
        clc
        adc     $73
        cmp     #$1E
        bcc     @LA14D
        sbc     #$1E
@LA14D:  sta     $75
        jsr     CalcNametableAddr
        lda     scroll_x
        lsr     a
        eor     #$FF
        sec
        adc     #$20
        and     #$1F
        sta     $76
        ldx     ppu_queue_write
        lda     $77
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     $78
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        sta     tmp0
        ldy     $76
@LA178:  lda     tile_buffer,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp0
        beq     @LA18C
        cpy     #$20
        bcc     @LA178
        ldy     #$00
        beq     @LA178
@LA18C:  txa
        pha
        ldx     ram_queue_write
        lda     $77
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $78
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        sta     tmp0
        ldy     $76
@LA1AB:  lda     row_exram,y
        sta     ram_queue,x
        inx
        iny
        dec     tmp0
        beq     @LA1BF
        cpy     #$20
        bcc     @LA1AB
        ldy     #$00
        beq     @LA1AB
@LA1BF:  pla
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Column half of QueueMapStripe: 30 tiles down from view x+$72, ExRAM bytes to ram_queue
QueueMapColumn:
        lda     view_x
        clc
        adc     $72
        sta     tile_x
        lda     view_y
        sec
        sbc     #$07
        sta     tile_y
        jsr     FillColumnTileBuffer
        lda     scroll_x
        lsr     a
        clc
        adc     $73
        cmp     #$20
        bcc     @LA1E2
        sbc     #$20
@LA1E2:  sta     $74
        lda     #$00
        sta     $75
        jsr     CalcNametableAddr
        lda     scroll_y
        lsr     a
        sta     tmp0
        lda     #$07
        sec
        sbc     tmp0
        bcs     @LA1F9
        adc     #$1E
@LA1F9:  sta     $76
        ldx     ppu_queue_write
        lda     $77
        sta     ppu_queue,x
        inx
        lda     $78
        sta     ppu_queue,x
        inx
        lda     #$1E
        sta     tmp0
        ora     #$80
        sta     ppu_queue,x
        inx
        ldy     $76
@LA215:  lda     tile_buffer,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp0
        beq     @LA229
        cpy     #$1E
        bcc     @LA215
        ldy     #$00
        beq     @LA215
@LA229:  txa
        pha
        ldx     ram_queue_write
        lda     $77
        sta     ram_queue,x
        inx
        lda     $78
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$1E
        sta     tmp0
        ora     #$80
        sta     ram_queue,x
        inx
        ldy     $76
@LA248:  lda     row_exram,y
        sta     ram_queue,x
        inx
        iny
        dec     tmp0
        beq     @LA25C
        cpy     #$1E
        bcc     @LA248
        ldy     #$00
        beq     @LA248
@LA25C:  pla
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Converts 32 map tiles going right from ($5A,$5B) with bank $0C $9E6E; tiles to $0700, ExRAM bytes to $0720
FillRowTileBuffer:
        lda     #$20
        sta     $79
        ldx     #$00
        sec
@LA269:  txa
        pha
        jsr     GetCellGfx
        pla
        tax
        inc     tile_x
        lda     tile_chr
        sta     tile_buffer,x
        lda     tile_exram
        sta     row_exram,x
        inx
        dec     $79
        bne     @LA269
        rts

; Same as FillRowTileBuffer but 30 tiles going down
FillColumnTileBuffer:
        lda     #$1E
        sta     $79
        ldx     #$00
@LA288:  txa
        pha
        sec
        jsr     GetCellGfx
        pla
        tax
        inc     tile_y
        lda     tile_chr
        sta     tile_buffer,x
        lda     tile_exram
        sta     row_exram,x
        inx
        dec     $79
        bne     @LA288
        rts

; $77/$78 = $2000 + row $75 * 32 + column $74
CalcNametableAddr:
        lda     $75
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $74
        sta     $77
        txa
        adc     #$20
        sta     $78
        rts

; Moves the cursor ($BA,$BB) by the d-pad: 2 px per frame held, or 8 px per auto-repeat step when over the map and $0102 is 0; then UpdateCursorOnMap and ClampCursor
MoveCursorWithPad:
        lda     display_mode
        beq     @LA2C4
        jmp     @LA306

@LA2C4:  lda     pad1_held
        and     #$0F
        bne     @LA2CB
        rts

@LA2CB:  lda     menu_request
        bne     @LA2D4
        lda     cursor_on_map
        bne     @LA30D
@LA2D4:  lda     pad1_held
        and     #$03
        beq     @LA2EC
        lsr     a
        lda     cursor_x
        bcc     @LA2E7
        clc
        adc     #$02
        sta     cursor_x
        jmp     @LA2EC

@LA2E7:  sec
        sbc     #$02
        sta     cursor_x
@LA2EC:  lda     pad1_held
        and     #$0C
        beq     @LA306
        lsr     a
        lsr     a
        lsr     a
        lda     cursor_y
        bcc     @LA301
        clc
        adc     #$02
        sta     cursor_y
        jmp     @LA306

@LA301:  sec
        sbc     #$02
        sta     cursor_y
@LA306:  jsr     UpdateCursorOnMap
        jsr     ClampCursor
        rts

@LA30D:  lda     #$00
        sta     $054A
        lda     pad1_repeat
        and     #$03
        beq     @LA32D
        lsr     a
        bcc     @LA324
        lda     cursor_x
        clc
        adc     #$08
        sta     cursor_x
        bne     @LA32D
@LA324:  lda     cursor_x
        sec
        sbc     #$08
        sta     cursor_x
        bne     @LA32D
@LA32D:  lda     pad1_repeat
        and     #$0C
        beq     @LA34A
        lsr     a
        lsr     a
        lsr     a
        bcc     @LA341
        lda     cursor_y
        clc
        adc     #$08
        sta     cursor_y
        bne     @LA34A
@LA341:  lda     cursor_y
        sec
        sbc     #$08
        sta     cursor_y
        bne     @LA34A
@LA34A:  jsr     UpdateCursorOnMap
        jsr     ClampCursor
        rts

; Footprint width in tiles for each tool ($B7 0-13); tool $0C is one wider when $C9 is set
ToolSizes:
        .byte   $01,$01,$01,$01,$01,$02,$02,$02
        .byte   $02,$02,$03,$03,$03,$03
; Sets cursor_on_map ($B9) if $BA and $BB are both >= $38, and $BC/$BD = $BA/8, $BB/8
UpdateCursorOnMap:
        lda     cursor_x
        cmp     #$38
        bcc     @LA37E
        lda     cursor_y
        cmp     #$38
        bcc     @LA37E
        lda     cursor_x
        lsr     a
        lsr     a
        lsr     a
        sta     cursor_tile_x
        lda     cursor_y
        lsr     a
        lsr     a
        lsr     a
        sta     cursor_tile_y
        lda     #$01
        sta     cursor_on_map
        rts

@LA37E:  lda     #$00
        sta     cursor_on_map
        rts

; On the map: keeps the tool footprint inside the view, sets tool_size ($C0) and $BC/$BD = pixel/8 - 7; off the map: clamps $BA to $10-$E8 and $BB to $10-$D8
ClampCursor:
        lda     cursor_on_map
        beq     @LA3D2
        ldy     tool
        ldx     ToolSizes,y
        cpy     #$0C
        bne     @LA395
        ldy     tool0C_variant
        beq     @LA395
        inx
@LA395:  stx     tool_size
        txa
        asl     a
        asl     a
        asl     a
        sta     tmp0
        lda     #$F0
        sec
        sbc     tmp0
        cmp     cursor_x
        bcs     @LA3AD
        lda     #$F0
        sec
        sbc     tmp0
        sta     cursor_x
@LA3AD:  lda     #$E0
        sec
        sbc     tmp0
        cmp     cursor_y
        bcs     @LA3BD
        lda     #$E0
        sec
        sbc     tmp0
        sta     cursor_y
@LA3BD:  lda     cursor_x
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$07
        sta     cursor_tile_x
        lda     cursor_y
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$07
        sta     cursor_tile_y
        rts

@LA3D2:  lda     cursor_x
        cmp     #$10
        bcs     @LA3DE
        lda     #$10
        sta     cursor_x
        bne     @LA3E6
@LA3DE:  cmp     #$E9
        bcc     @LA3E6
        lda     #$E8
        sta     cursor_x
@LA3E6:  lda     cursor_y
        cmp     #$10
        bcs     @LA3F2
        lda     #$10
        sta     cursor_y
        bne     @LA3E6
@LA3F2:  cmp     #$D9
        bcc     @LA3FA
        lda     #$D8
        sta     cursor_y
@LA3FA:  rts

; Carry clear if the cursor is on a menu item: top strip ($BB $28-$37) gives $88 = 0-6; left panel ($BB $40-$AF, $BA $10-$2F) gives $B8 = 2 columns by rows
FindMenuItemAtCursor:
        lda     cursor_y
        cmp     #$38
        bcs     @LA425
        cmp     #$28
        bcc     @LA450
        lda     cursor_x
        cmp     #$98
        bcs     @LA450
        cmp     #$10
        bcc     @LA450
        sbc     #$10
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$06
        bne     @LA41B
        lda     #$05
@LA41B:  cmp     #$07
        bcc     @LA421
        lda     #$06
@LA421:  sta     menu_number
        clc
        rts

@LA425:  lda     cursor_x
        cmp     #$30
        bcs     @LA450
        cmp     #$10
        bcc     @LA450
        lda     cursor_y
        cmp     #$B0
        bcs     @LA450
        sec
        sbc     #$40
        bcc     @LA450
        lsr     a
        lsr     a
        lsr     a
        and     #$FE
        sta     tmp0
        lda     cursor_x
        sec
        sbc     #$10
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        ora     tmp0
        sta     tool_under_cursor
        clc
        rts

@LA450:  sec
        rts

; If the tool is $0D and slot $0527 holds type $0F, sets $0610/$0611 to sim_year + 5
SetPresentYearIfType0F:
        lda     tool
        cmp     #$0D
        bne     @LA474
        ldx     chosen_slot
        lda     building_slots,x
        cmp     #$0F
        bne     @LA474
        lda     sim_year
        clc
        adc     #$05
        sta     slot_due_year
        ldx     sim_year+1
        bcc     @LA471
        inx
@LA471:  stx     slot_due_year+1
@LA474:  rts

; If the tool is $0D, removes slot $0527 from the 4-entry list at $0616 by shifting the rest down and clearing $0619
RemovePlacedPresent:
        lda     tool
        cmp     #$0D
        beq     @LA47C
        rts

@LA47C:  ldx     chosen_slot
        lda     #$00
        sta     building_slots,x
@LA484:  inx
        cpx     #$04
        bcs     @LA492
        lda     building_slots,x
        sta     $0615,x
        jmp     @LA484

@LA492:  lda     #$00
        sta     building_slots+3
        rts

; Sets $34/$35 to the cost of the current tool from ToolCosts (variants for tools $0B/$0C by $C8/$C9; tool $0D by its slot type)
GetToolCost:
        lda     tool
        cmp     #$0B
        bne     @LA4A6
        ldx     tool0B_variant
        beq     @LA4B2
        lda     #$0E
        bne     @LA4BF
@LA4A6:  cmp     #$0C
        bne     @LA4B2
        ldx     tool0C_variant
        beq     @LA4B2
        lda     #$0F
        bne     @LA4BF
@LA4B2:  cmp     #$0D
        bne     @LA4BF
        ldy     chosen_slot
        ldx     building_slots,y
        lda     PresentCostIndex,x
@LA4BF:  asl     a
        tax
        lda     ToolCosts,x
        sta     tool_cost
        inx
        lda     ToolCosts,x
        sta     tool_cost+1
        rts

; 16 words, the amount bank $07 subtracts from funds: 1,10,5,20,10,100,100,100,500,500,3000,3000,5000,100,5000,10000
ToolCosts:
        .byte   $01,$00,$0A,$00,$05,$00,$14,$00
        .byte   $0A,$00,$64,$00,$64,$00,$64,$00
        .byte   $F4,$01,$F4,$01,$B8,$0B,$B8,$0B
        .byte   $88,$13,$64,$00,$88,$13,$10,$27
; ToolCosts index for each slot type used with tool $0D; all $0D (100)
PresentCostIndex:
        .byte   $0D,$0D,$0D,$0D,$0D,$0D,$0D,$0D
        .byte   $0D,$0D,$0D,$0D,$0D,$0D,$0D,$0D
; Sets cursor_map_ptr ($C1) and footprint_ptr ($C5) for the current tool; $C7 = the map tile under the cursor
GetCursorTile:
        jsr     CalcCursorMapPtr
        jsr     GetToolFootprint
        ldy     #$00
        lda     (cursor_map_ptr),y
        sta     cursor_tile
        rts

; Writes the current tool's tiles into city_map at the cursor (tile list from GetToolTileList), or the single tile $CA unless $CA is $FF
PlaceToolTiles:
        jsr     WramWriteEnable
        lda     place_tile
        cmp     #$FF
        bne     @LA549
        jsr     GetToolTileList
        ldy     #$00
@LA518:  lda     (tool_tiles_ptr),y
        bmi     @LA531
        ldx     tool
        cpx     #$0B
        bne     @LA527
        clc
        adc     tool0B_variant
        bne     @LA531
@LA527:  cpx     #$0C
        bne     @LA531
        ldx     tool0C_variant
        beq     @LA531
        lda     #$64
@LA531:  cmp     #$DF
        beq     @LA545
        sty     tmp0
        sta     tmp0+1
        lda     (footprint_ptr),y
        tay
        lda     tmp0+1
        sta     (cursor_map_ptr),y
        ldy     tmp0
        iny
        bne     @LA518
@LA545:  jsr     WramWriteDisable
        rts

@LA549:  ldy     #$00
        sta     (cursor_map_ptr),y
        jsr     WramWriteDisable
        rts

; ReconnectBorder for a structure of size $CC (after it is cleared)
ReconnectAroundStructure:
        jsr     WramWriteEnable
        ldx     structure_size
        dex
        jmp     ReconnectBorder

; ReconnectBorder for the current tool's footprint size $C0
ReconnectAroundTool:
        jsr     WramWriteEnable
        ldx     tool_size
        dex
; X = size-1: for every in-map tile around a square of that size at the cursor, re-picks its road/rail/wire piece with ReconnectLineTile
ReconnectBorder:
        lda     BorderListLo,x
        sta     $D0
        lda     BorderListHi,x
        sta     $D1
        ldy     #$00
@LA56C:  lda     ($D0),y
        cmp     #$80
        beq     @LA581
        jsr     GetBorderTilePtr
        bcs     @LA57E
        sty     $D4
        jsr     ReconnectLineTile
        ldy     $D4
@LA57E:  iny
        bne     @LA56C
@LA581:  jsr     WramWriteDisable
        rts

; Low bytes of the four border offset lists (dx,dy pairs ending in $80) for sizes 1-4
BorderListLo:
        .byte   $8D,$98,$A9,$C2
; High bytes for BorderListLo; the lists follow ($A58D-$A5E2)
BorderListHi:
        .byte   $A5,$A5,$A5,$A5,$00,$FF,$FF,$00
        .byte   $00,$00,$01,$00,$00,$01,$80,$00
        .byte   $FF,$01,$FF,$FF,$00,$02,$00,$FF
        .byte   $01,$02,$01,$00,$02,$01,$02,$80
        .byte   $00,$FF,$01,$FF,$02,$FF,$FF,$00
        .byte   $03,$00,$FF,$01,$03,$01,$FF,$02
        .byte   $03,$02,$00,$03,$01,$03,$02,$03
        .byte   $80,$00,$FF,$01,$FF,$02,$FF,$03
        .byte   $FF,$FF,$00,$04,$00,$FF,$01,$04
        .byte   $01,$FF,$02,$04,$02,$FF,$03,$04
        .byte   $03,$00,$04,$01,$04,$02,$04,$03
        .byte   $04,$80
; Y = index into the ($D0) offset list: $0511/$0512 = $050F/$0510 + dx,dy; $D2/$D3 = its city_map address; carry set if off the map
GetBorderTilePtr:
        iny
        clc
        adc     cursor_map_x
        sta     $0511
        cmp     #$4C
        bcs     @LA634
        lda     ($D0),y
        clc
        adc     cursor_map_y
        sta     $0512
        cmp     #$4C
        bcs     @LA634
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0511
        sta     $D2
        txa
        adc     #$00
        sta     $D3
        lda     $D2
        clc
        adc     #$00
        sta     $D2
        lda     $D3
        adc     #$60
        sta     $D3
        cmp     #$60
        bcc     @LA634
        cmp     #$76
        bcc     @LA632
        bne     @LA634
        lda     $D2
        cmp     #$90
        bcs     @LA634
@LA632:  clc
        rts

@LA634:  sec
        rts

; If the tile at ($D2) is a road ($91-$9B), rail ($9C-$A6) or wire ($A7-$B1) piece, rewrites it with the piece that matches its neighbours
ReconnectLineTile:
        ldy     #$00
        sty     neighbour_mask
        lda     ($D2),y
        cmp     #$91
        bcc     @LA644
        cmp     #$B2
        bcc     @LA645
@LA644:  rts

@LA645:  cmp     #$9C
        bcs     @LA65C
        jsr     GetRoadNeighbours
        jsr     ClipNeighbourMask
        ldx     neighbour_mask
        lda     NeighbourMaskPiece,x
        clc
        adc     #$91
        ldy     #$00
        sta     ($D2),y
        rts

@LA65C:  cmp     #$A7
        bcs     @LA673
        jsr     GetRailNeighbours
        jsr     ClipNeighbourMask
        ldx     neighbour_mask
        lda     NeighbourMaskPiece,x
        clc
        adc     #$9C
        ldy     #$00
        sta     ($D2),y
        rts

@LA673:  jsr     GetWireNeighbours
        jsr     ClipNeighbourMask
        ldx     neighbour_mask
        lda     NeighbourMaskPiece,x
        clc
        adc     #$A7
        ldy     #$00
        sta     ($D2),y
        rts

; Piece number (0-10) for each 4-bit neighbour mask (up, down, left, right)
NeighbourMaskPiece:
        .byte   $00,$00,$00,$00,$01,$02,$03,$08
        .byte   $01,$04,$05,$09,$01,$06,$07,$0A
; Clears neighbour bits in $D5 that point off the map edge, using $0511/$0512
ClipNeighbourMask:
        lda     neighbour_mask
        ldx     $0511
        beq     @LA6AA
        cpx     #$4B
        beq     @LA6A5
        bcs     @LA6AA
        bcc     @LA6AC
@LA6A5:  and     #$0E
        jmp     @LA6AC

@LA6AA:  and     #$0D
@LA6AC:  ldx     $0512
        bne     @LA6B3
        and     #$07
@LA6B3:  cpx     #$4B
        bcc     @LA6B9
        and     #$0B
@LA6B9:  sta     neighbour_mask
        rts

; $D5 = mask of neighbours of ($D2) that join a road: road tiles, or crossings $B7-$B9/$BA/$E0/$E1 in the right direction
GetRoadNeighbours:
        jsr     ReadTileAbove
        jsr     IsRoadTile
        bcs     @LA6D4
        cmp     #$B8
        beq     @LA6D3
        cmp     #$B9
        beq     @LA6D3
        cmp     #$E1
        beq     @LA6D3
        clc
        bcc     @LA6D4
@LA6D3:  sec
@LA6D4:  rol     neighbour_mask
        jsr     ReadTileBelow
        jsr     IsRoadTile
        bcs     @LA6EE
        cmp     #$B8
        beq     @LA6ED
        cmp     #$B9
        beq     @LA6ED
        cmp     #$E1
        beq     @LA6ED
        clc
        bcc     @LA6EE
@LA6ED:  sec
@LA6EE:  rol     neighbour_mask
        jsr     ReadTileLeft
        jsr     IsRoadTile
        bcs     @LA708
        cmp     #$B7
        beq     @LA707
        cmp     #$BA
        beq     @LA707
        cmp     #$E0
        beq     @LA707
        clc
        bcc     @LA708
@LA707:  sec
@LA708:  rol     neighbour_mask
        jsr     ReadTileRight
        jsr     IsRoadTile
        bcs     @LA722
        cmp     #$B7
        beq     @LA721
        cmp     #$BA
        beq     @LA721
        cmp     #$E0
        beq     @LA721
        clc
        bcc     @LA722
@LA721:  sec
@LA722:  rol     neighbour_mask
        rts

; $D5 = mask of neighbours of ($D2) that join a rail (IsRailLink, or crossings $B7/$B8/$BB/$BC/$E2/$E3 in the right direction)
GetRailNeighbours:
        lda     $D2
        sta     tmp6
        lda     $D3
        sta     tmp6+1
        jsr     ReadTileAbove
        jsr     IsRailLink
        bcs     @LA745
        cmp     #$B7
        beq     @LA744
        cmp     #$BB
        beq     @LA744
        cmp     #$E3
        beq     @LA744
        clc
        bcc     @LA745
@LA744:  sec
@LA745:  rol     neighbour_mask
        lda     $D2
        sta     tmp6
        lda     $D3
        sta     tmp6+1
        jsr     ReadTileBelow
        jsr     IsRailLink
        bcs     @LA767
        cmp     #$B7
        beq     @LA766
        cmp     #$BB
        beq     @LA766
        cmp     #$E3
        beq     @LA766
        clc
        bcc     @LA767
@LA766:  sec
@LA767:  rol     neighbour_mask
        lda     $D2
        sta     tmp6
        lda     $D3
        sta     tmp6+1
        jsr     ReadTileLeft
        jsr     IsRailLink
        bcs     @LA789
        cmp     #$B8
        beq     @LA788
        cmp     #$BC
        beq     @LA788
        cmp     #$E2
        beq     @LA788
        clc
        bcc     @LA789
@LA788:  sec
@LA789:  rol     neighbour_mask
        lda     $D2
        sta     tmp6
        lda     $D3
        sta     tmp6+1
        jsr     ReadTileRight
        jsr     IsRailLink
        bcs     @LA7AB
        cmp     #$B8
        beq     @LA7AA
        cmp     #$BC
        beq     @LA7AA
        cmp     #$E2
        beq     @LA7AA
        clc
        bcc     @LA7AB
@LA7AA:  sec
@LA7AB:  rol     neighbour_mask
        rts

; $D5 = mask of neighbours of ($D2) that join a wire (IsWireLink, or crossings $B9-$BC/$E4/$E5 in the right direction)
GetWireNeighbours:
        jsr     ReadTileAbove
        jsr     IsWireLink
        bcs     @LA7C6
        cmp     #$BA
        beq     @LA7C5
        cmp     #$BC
        beq     @LA7C5
        cmp     #$E5
        beq     @LA7C5
        clc
        bcc     @LA7C6
@LA7C5:  sec
@LA7C6:  rol     neighbour_mask
        jsr     ReadTileBelow
        jsr     IsWireLink
        bcs     @LA7E0
        cmp     #$BA
        beq     @LA7DF
        cmp     #$BC
        beq     @LA7DF
        cmp     #$E5
        beq     @LA7DF
        clc
        bcc     @LA7E0
@LA7DF:  sec
@LA7E0:  rol     neighbour_mask
        jsr     ReadTileLeft
        jsr     IsWireLink
        bcs     @LA7FA
        cmp     #$B9
        beq     @LA7F9
        cmp     #$BB
        beq     @LA7F9
        cmp     #$E4
        beq     @LA7F9
        clc
        bcc     @LA7FA
@LA7F9:  sec
@LA7FA:  rol     neighbour_mask
        jsr     ReadTileRight
        jsr     IsWireLink
        bcs     @LA814
        cmp     #$B9
        beq     @LA813
        cmp     #$BB
        beq     @LA813
        cmp     #$E4
        beq     @LA813
        clc
        bcc     @LA814
@LA813:  sec
@LA814:  rol     neighbour_mask
        rts

; A = tile one row above ($D2), or $FF above the top row; also moves tmp6 up a page for IsRailLink
ReadTileAbove:
        dec     tmp6+1
        dec     $D3
        lda     $D3
        cmp     #$60
        bcc     @LA828
@LA821:  ldy     #$B4
        lda     ($D2),y
        inc     $D3
        rts

@LA828:  lda     $D2
        cmp     #$4C
        bcs     @LA821
        lda     #$FF
        inc     $D3
        rts

; A = tile left of ($D2), or $FF at the start of the map
ReadTileLeft:
        dec     tmp6+1
        dec     $D3
        lda     $D3
        cmp     #$60
        bcc     @LA844
@LA83D:  ldy     #$FF
        lda     ($D2),y
        inc     $D3
        rts

@LA844:  lda     $D2
        bne     @LA83D
        lda     #$FF
        inc     $D3
        rts

; A = tile right of ($D2)
ReadTileRight:
        ldy     #$01
        lda     ($D2),y
        rts

; A = tile one row ($4C) below ($D2)
ReadTileBelow:
        ldy     #$4C
        lda     ($D2),y
        rts

; Carry set if A is $91-$9B
IsRoadTile:
        cmp     #$91
        bcc     @LA861
        cmp     #$9C
        bcs     @LA861
        sec
        rts

@LA861:  clc
        rts

; Carry set if A is $9C-$A6, $7D, or a part tile $80-$87 of a structure whose origin is $7D
IsRailLink:
        cmp     #$7D
        beq     @LA873
        cmp     #$88
        bcc     @LA877
        cmp     #$9C
        bcc     @LA875
        cmp     #$A7
        bcs     @LA875
@LA873:  sec
        rts

@LA875:  clc
        rts

@LA877:  cmp     #$80
        bcc     @LA875
        pha
        and     #$0F
        asl     a
        tax
        lda     tmp6
        sec
        sbc     PartOriginOffsetWords,x
        sta     tmp6
        inx
        lda     tmp6+1
        sbc     PartOriginOffsetWords,x
        sta     tmp6+1
        lda     (tmp6),y
        cmp     #$7D
        bne     @LA899
        pla
        sec
        rts

@LA899:  pla
        clc
        rts

; 8 words: how far back from part tile $80-$87 its structure's origin tile is
PartOriginOffsetWords:
        .byte   $4C,$00,$4D,$00,$01,$00,$98,$00
        .byte   $99,$00,$9A,$00,$4E,$00,$02,$00
; Carry set if A is below $90 or $A7-$B1. Tentative: tiles that carry power
IsWireLink:
        cmp     #$90
        bcc     @LA8B8
        cmp     #$A7
        bcc     @LA8BA
        cmp     #$B2
        bcs     @LA8BA
@LA8B8:  sec
        rts

@LA8BA:  clc
        rts

; Finds the structure under the cursor, checks it with ChooseClearTile, then fills its whole footprint with $CB; carry set if refused
BulldozeAtCursor:
        jsr     CalcCursorMapPtr
        jsr     FindStructureAtCursor
        jsr     ChooseClearTile
        bcs     @LA8E5
        jsr     GetStructureFootprint
        jsr     WramWriteEnable
        ldy     #$00
@LA8CF:  sty     tmp0
        lda     (footprint_ptr),y
        cmp     #$80
        beq     @LA8E1
        tay
        lda     $CB
        sta     (cursor_map_ptr),y
        ldy     tmp0
        iny
        bne     @LA8CF
@LA8E1:  jsr     WramWriteDisable
        clc
@LA8E5:  rts

; Follows a part tile ($80-$8E) back to its origin; sets $CB = origin tile, $CC = size 1-4, $CE/$CF = part offset, $34/$35 = size squared
FindStructureAtCursor:
        lda     #$00
        sta     $CE
        sta     $CF
        ldy     #$00
        lda     (cursor_map_ptr),y
        bpl     @LA918
        cmp     #$90
        bcs     @LA918
        sec
        sbc     #$80
        tax
        lda     PartOffsetX,x
        sta     $CE
        lda     PartOffsetY,x
        sta     $CF
        lda     PartOriginOffset,x
        sta     tmp0
        lda     cursor_map_ptr
        sec
        sbc     tmp0
        sta     cursor_map_ptr
        lda     cursor_map_ptr+1
        sbc     #$00
        sta     cursor_map_ptr+1
        lda     (cursor_map_ptr),y
@LA918:  ldx     #$01
        sta     $CB
        and     #$FF
        bmi     @LA930
        inx
        cmp     #$52
        bcc     @LA930
        inx
        cmp     #$64
        bcc     @LA930
        inx
        cmp     #$70
        bcc     @LA930
        dex
@LA930:  stx     structure_size
        dex
        lda     StructureTileCounts,x
        sta     tool_cost
        lda     #$00
        sta     tool_cost+1
        rts

; Distance back from part tile $80-$8E to its origin (in map bytes, 76 per row)
PartOriginOffset:
        .byte   $4C,$4D,$01,$98,$99,$9A,$4E,$02
        .byte   $E4,$E5,$E6,$E7,$9B,$4F,$03
; Column of part tile $80-$8E within its structure
PartOffsetX:
        .byte   $00,$01,$01,$00,$01,$02,$02,$02
        .byte   $00,$01,$02,$03,$03,$03,$03
; Row of part tile $80-$8E within its structure
PartOffsetY:
        .byte   $01,$01,$00,$02,$02,$02,$01,$00
        .byte   $03,$03,$03,$03,$02,$01,$00
; 1,4,9,16: tiles in a structure of size 1-4, used as the clearing cost
StructureTileCounts:
        .byte   $01,$04,$09,$10
; Picks the tile to clear with ($90, $BD or $E7) into $CB and pays via bank $07 $8461; carry set if it can't, with $CD=$FF when already clear
ChooseClearTile:
        lda     option_flags
        and     #$10
        beq     @LA979
        ldx     #$90
        bne     @LA9B7
@LA979:  ldx     #$E7
        lda     structure_size
        cmp     #$02
        bcs     @LA9B7
        lda     $CB
        cmp     #$B5
        beq     @LA9C3
        cmp     #$B6
        beq     @LA9C3
        cmp     #$E6
        beq     @LA9C3
        cmp     #$ED
        bcc     @LA997
        cmp     #$FD
        bcc     @LA9C3
@LA997:  cmp     #$FE
        beq     @LA9C9
        cmp     #$90
        beq     @LA9C9
        cmp     #$BD
        beq     @LA9C9
        ldx     #$90
        cmp     #$E0
        bcc     @LA9B7
        cmp     #$E7
        bcc     @LA9B5
        cmp     #$EB
        bcc     @LA9B7
        cmp     #$ED
        bcs     @LA9C3
@LA9B5:  ldx     #$BD
@LA9B7:  stx     $CB
        farcall SpendFunds, $F7, $F3
        bcs     @LA9C3
        rts

@LA9C3:  lda     #$00
        sta     $CD
        sec
        rts

@LA9C9:  lda     #$FF
        sta     $CD
        sec
        rts

; Sets redraw_rect_next ($5D-$61) to the area around structure size $CC (offset $CE/$CF) plus one tile, then swaps it in
QueueRedrawAroundStructure:
        lda     structure_size
        sta     tmp0
        bne     LA9DF
; Same for the current tool's footprint ($C0)
QueueRedrawAroundTool:
        lda     #$00
        sta     $CE
        sta     $CF
        lda     tool_size
        sta     tmp0
LA9DF:  lda     view_x
        clc
        adc     cursor_tile_x
        sec
        sbc     $CE
        sbc     #$01
        tax
        bpl     @LA9EE
        ldx     #$00
@LA9EE:  stx     redraw_rect_next+1
        sec
        adc     tmp0
        cmp     #$4C
        bcc     @LA9F9
        lda     #$4B
@LA9F9:  sta     redraw_rect_next+2
        lda     view_y
        clc
        adc     cursor_tile_y
        sec
        sbc     #$01
        sbc     $CF
        tax
        bpl     @LAA0A
        ldx     #$00
@LAA0A:  stx     redraw_rect_next+3
        sec
        adc     tmp0
        cmp     #$4C
        bcc     @LAA15
        lda     #$4B
@LAA15:  sta     redraw_rect_next+4
        lda     #$FF
        sta     redraw_rect_next
        sta     $5C
        jmp     SwapRedrawRect

; $050F/$0510 = map tile under the cursor ($51+$BC, $52+$BD); $C1/$C2 = its city_map address
CalcCursorMapPtr:
        lda     view_x
        clc
        adc     cursor_tile_x
        sta     cursor_map_x
        lda     view_y
        clc
        adc     cursor_tile_y
        sta     cursor_map_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     cursor_map_x
        sta     cursor_map_ptr
        txa
        adc     #$60
        sta     cursor_map_ptr+1
        rts

; Sets $C3/$C4 to the tile list for the current tool from ToolTileListLo/Hi
GetToolTileList:
        ldx     tool
        cpx     #$0D
        bne     @LAA5C
        ldx     chosen_slot
        lda     building_slots,x
        clc
        adc     tool
        tax
        bne     @LAA70
@LAA5C:  dex
        cpx     #$0C
        cpx     #$03
        bne     @LAA66
        jsr     MaybeAltParkList
@LAA66:  cpx     #$0B
        bne     @LAA70
        lda     tool0C_variant
        beq     @LAA70
        ldx     #$0D
@LAA70:  lda     ToolTileListLo,x
        sta     tool_tiles_ptr
        lda     ToolTileListHi,x
        sta     tool_tiles_ptr+1
        rts

; With chance 32/256 replaces list index X with $0C (tile $B3 instead of $B2 for tool 4)
MaybeAltParkList:
        txa
        pha
        jsr     NextRandom
        cmp     #$20
        bcs     @LAA88
        pla
        ldx     #$0C
        rts

@LAA88:  pla
        tax
        rts

; Low bytes of the per-tool tile lists (first tile, then part tiles $80+, ending $DF)
ToolTileListLo:
        .byte   $C5,$C7,$C9,$CB,$CF,$D4,$D9,$DE
        .byte   $E3,$E8,$F2,$FC,$CD,$06,$17,$21
        .byte   $2B,$35,$3F,$49,$53,$5D,$67,$71
        .byte   $7B,$85,$8F,$99,$A3
; High bytes for ToolTileListLo; the lists follow ($AAC5-$ABAC)
ToolTileListHi:
        .byte   $AA,$AA,$AA,$AA,$AA,$AA,$AA,$AA
        .byte   $AA,$AA,$AA,$AA,$AA,$AB,$AB,$AB
        .byte   $AB,$AB,$AB,$AB,$AB,$AB,$AB,$AB
        .byte   $AB,$AB,$AB,$AB,$AB,$91,$DF,$A7
        .byte   $DF,$9C,$DF,$B2,$DF,$B3,$DF,$00
        .byte   $80,$81,$82,$DF,$20,$80,$81,$82
        .byte   $DF,$40,$80,$81,$82,$DF,$50,$80
        .byte   $81,$82,$DF,$51,$80,$81,$82,$DF
        .byte   $63,$80,$81,$82,$83,$84,$85,$86
        .byte   $87,$DF,$60,$80,$81,$82,$83,$84
        .byte   $85,$86,$87,$DF,$62,$80,$81,$82
        .byte   $83,$84,$85,$86,$87,$DF,$64,$80
        .byte   $81,$82,$83,$84,$85,$86,$87,$88
        .byte   $89,$8A,$8B,$8C,$8D,$8E,$DF,$70
        .byte   $80,$81,$82,$83,$84,$85,$86,$87
        .byte   $DF,$71,$80,$81,$82,$83,$84,$85
        .byte   $86,$87,$DF,$72,$80,$81,$82,$83
        .byte   $84,$85,$86,$87,$DF,$73,$80,$81
        .byte   $82,$83,$84,$85,$86,$87,$DF,$90
        .byte   $90,$90,$90,$90,$90,$90,$90,$90
        .byte   $DF,$75,$80,$81,$82,$83,$84,$85
        .byte   $86,$87,$DF,$76,$80,$81,$82,$83
        .byte   $84,$85,$86,$87,$DF,$77,$80,$81
        .byte   $82,$83,$84,$85,$86,$87,$DF,$78
        .byte   $80,$81,$82,$83,$84,$85,$86,$87
        .byte   $DF,$79,$80,$81,$82,$83,$84,$85
        .byte   $86,$87,$DF,$7A,$80,$81,$82,$83
        .byte   $84,$85,$86,$87,$DF,$7B,$80,$81
        .byte   $82,$83,$84,$85,$86,$87,$DF,$7C
        .byte   $80,$81,$82,$83,$84,$85,$86,$87
        .byte   $DF,$7D,$80,$81,$82,$83,$84,$85
        .byte   $86,$87,$DF,$7E,$80,$81,$82,$83
        .byte   $84,$85,$86,$87,$DF
; Sets footprint_ptr ($C5) for structure size $CC
GetStructureFootprint:
        ldy     structure_size
        dey
        jmp     SetFootprintPtr

; Sets footprint_ptr ($C5) for the current tool's size
GetToolFootprint:
        ldx     tool
        ldy     ToolSizes,x
        dey
        cpx     #$0C
        bne     SetFootprintPtr
        lda     tool0C_variant
        beq     SetFootprintPtr
        iny
; Y = size-1: $C5/$C6 = FootprintLo/Hi entry
SetFootprintPtr:
        lda     FootprintLo,y
        sta     footprint_ptr
        lda     FootprintHi,y
        sta     footprint_ptr+1
        rts

; Low bytes of the map offset lists for square footprints of size 1-4 (ending $80)
FootprintLo:
        .byte   $D5,$D7,$DC,$E6
; High bytes for FootprintLo; the lists follow ($ABD5-$ABF6)
FootprintHi:
        .byte   $AB,$AB,$AB,$AB,$00,$80,$00,$4C
        .byte   $4D,$01,$80,$00,$4C,$4D,$01,$98
        .byte   $99,$9A,$4E,$02,$80,$00,$4C,$4D
        .byte   $01,$98,$99,$9A,$4E,$02,$E4,$E5
        .byte   $E6,$E7,$9B,$4F,$03,$80
; A = map tile, X = part number: for tiles $41-$48, $60, $61, $63 (when $0538 is set), $71, $72 sets $6D/$6C from a frame table by anim_frame; carry set if handled
GetAnimatedBuildingTile:
        cmp     #$60
        beq     @LAC2B
        cmp     #$61
        beq     @LAC47
        cmp     #$71
        beq     @LAC63
        cmp     #$72
        beq     @LAC7E
        cmp     #$63
        bne     @LAC0E
        jmp     @LAC99

@LAC0E:  cmp     #$41
        bcc     @LAC16
        cmp     #$49
        bcc     @LAC18
@LAC16:  clc
        rts

@LAC18:  sec
        sbc     #$41
        asl     a
        tay
        lda     AnimTileHandlers,y
        sta     tmp0
        iny
        lda     AnimTileHandlers,y
        sta     tmp0+1
        jmp     (tmp0)

@LAC2B:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     AnimTiles60,x
        sta     tile_exram
        inx
        lda     AnimTiles60,x
        sta     tile_chr
        sec
        rts

@LAC47:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     AnimTiles61,x
        sta     tile_exram
        inx
        lda     AnimTiles61,x
        sta     tile_chr
        sec
        rts

@LAC63:  lda     anim_frame
        and     #$01
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     AnimTiles71,x
        sta     tile_exram
        inx
        lda     AnimTiles71,x
        sta     tile_chr
        sec
        rts

@LAC7E:  lda     anim_frame
        and     #$01
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     AnimTiles72,x
        sta     tile_exram
        inx
        lda     AnimTiles72,x
        sta     tile_chr
        sec
        rts

@LAC99:  pha
        lda     $0538
        bne     @LACA2
        pla
        clc
        rts

@LACA2:  pla
        lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     AnimTiles63,x
        sta     tile_exram
        inx
        lda     AnimTiles63,x
        sta     tile_chr
        sec
        rts

; Tile $60: 9 parts x 4 frames, 2 bytes each ($6D, $6C)
AnimTiles60:
        .byte   $87,$E0,$87,$E0,$87,$E0,$87,$E0
        .byte   $87,$F0,$87,$F0,$87,$F0,$87,$F0
        .byte   $87,$21,$87,$14,$87,$54,$87,$17
        .byte   $87,$01,$87,$04,$87,$44,$87,$16
        .byte   $87,$E3,$87,$E3,$87,$E3,$87,$E3
        .byte   $87,$E4,$87,$E4,$87,$E4,$87,$E4
        .byte   $87,$E5,$87,$E5,$87,$E5,$87,$E5
        .byte   $87,$61,$87,$34,$87,$74,$87,$37
        .byte   $87,$41,$87,$24,$87,$64,$87,$36
; Tile $61: 9 parts x 4 frames
AnimTiles61:
        .byte   $87,$F3,$87,$F3,$87,$F3,$87,$F3
        .byte   $87,$80,$87,$82,$87,$84,$87,$86
        .byte   $87,$81,$87,$83,$87,$85,$87,$87
        .byte   $87,$56,$87,$76,$87,$49,$87,$4B
        .byte   $87,$90,$87,$92,$87,$94,$87,$96
        .byte   $87,$91,$87,$93,$87,$95,$87,$97
        .byte   $87,$F8,$87,$09,$87,$F8,$87,$09
        .byte   $87,$E8,$87,$E8,$87,$E8,$87,$E8
        .byte   $87,$57,$87,$77,$87,$4A,$87,$4C
; Tile $71: 9 parts x 2 frames
AnimTiles71:
        .byte   $D2,$31,$D2,$D3,$D2,$41,$D2,$E3
        .byte   $D2,$42,$D2,$E4,$D2,$32,$D2,$D4
        .byte   $12,$51,$12,$F3,$12,$52,$12,$F4
        .byte   $12,$53,$12,$F5,$92,$43,$92,$E5
        .byte   $92,$33,$92,$D5
; Tile $72: 9 parts x 2 frames
AnimTiles72:
        .byte   $D2,$09,$D2,$D6,$D2,$19,$D2,$E6
        .byte   $D2,$1A,$D2,$E7,$D2,$0A,$D2,$D7
        .byte   $D2,$29,$D2,$F6,$D2,$2A,$D2,$F7
        .byte   $D2,$2B,$D2,$F8,$D2,$1B,$D2,$E8
        .byte   $D2,$0B,$D2,$D8
; Tile $63: 9 parts x 4 frames
AnimTiles63:
        .byte   $00,$CE,$00,$CE,$00,$CE,$00,$CE
        .byte   $00,$DF,$00,$DF,$00,$DF,$00,$DF
        .byte   $C0,$EF,$C0,$F0,$C0,$F1,$C0,$F3
        .byte   $C0,$EE,$C0,$CF,$C0,$CF,$C0,$CF
        .byte   $00,$E2,$00,$E2,$00,$E2,$00,$E2
        .byte   $C0,$E3,$C0,$E3,$C0,$F2,$C0,$E3
        .byte   $00,$E4,$00,$E4,$00,$E4,$00,$E4
        .byte   $00,$E1,$00,$E1,$00,$E1,$00,$E1
        .byte   $00,$DE,$00,$DE,$00,$DE,$00,$DE
; 8 code addresses for tiles $41-$48 ($ADEF-$AFB3); the code and tables after it are not traced
AnimTileHandlers:
        .byte   $EF,$AD,$2B,$AE,$67,$AE,$A3,$AE
        .byte   $DF,$AE,$1B,$AF,$57,$AF,$93,$AF
LADEF:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAE0B,x
        sta     tile_exram
        inx
        lda     LAE0B,x
        sta     tile_chr
        sec
        rts

LAE0B:  .byte   $87,$00,$87,$20,$87,$40,$87,$60
        .byte   $47,$10,$47,$30,$47,$50,$47,$70
        .byte   $87,$11,$87,$31,$87,$51,$87,$71
        .byte   $47,$A1,$47,$A1,$47,$A1,$47,$A1
LAE2B:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAE47,x
        sta     tile_exram
        inx
        lda     LAE47,x
        sta     tile_chr
        sec
        rts

LAE47:  .byte   $47,$02,$47,$22,$47,$42,$47,$62
        .byte   $47,$12,$47,$32,$47,$52,$47,$72
        .byte   $87,$13,$87,$33,$87,$53,$87,$73
        .byte   $47,$03,$47,$23,$47,$43,$47,$63
LAE67:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAE83,x
        sta     tile_exram
        inx
        lda     LAE83,x
        sta     tile_chr
        sec
        rts

LAE83:  .byte   $87,$A4,$87,$A4,$87,$A4,$87,$A4
        .byte   $87,$B4,$87,$B4,$87,$B4,$87,$B4
        .byte   $47,$15,$47,$35,$47,$55,$47,$75
        .byte   $47,$05,$47,$25,$47,$45,$47,$65
LAEA3:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAEBF,x
        sta     tile_exram
        inx
        lda     LAEBF,x
        sta     tile_chr
        sec
        rts

LAEBF:  .byte   $47,$06,$47,$26,$47,$46,$47,$66
        .byte   $87,$B6,$87,$B6,$87,$B6,$87,$B6
        .byte   $87,$B7,$87,$B7,$87,$B7,$87,$B7
        .byte   $47,$07,$47,$27,$47,$47,$47,$67
LAEDF:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAEFB,x
        sta     tile_exram
        inx
        lda     LAEFB,x
        sta     tile_chr
        sec
        rts

LAEFB:  .byte   $47,$08,$47,$28,$47,$48,$47,$68
        .byte   $47,$18,$47,$38,$47,$58,$47,$78
        .byte   $47,$19,$47,$39,$47,$59,$47,$79
        .byte   $47,$C1,$47,$C1,$47,$C1,$47,$C1
LAF1B:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAF37,x
        sta     tile_exram
        inx
        lda     LAF37,x
        sta     tile_chr
        sec
        rts

LAF37:  .byte   $47,$0A,$47,$C2,$47,$C2,$47,$C2
        .byte   $47,$D2,$47,$D2,$47,$5A,$47,$7A
        .byte   $47,$D3,$47,$D3,$47,$5B,$47,$7B
        .byte   $47,$C3,$47,$2B,$47,$C3,$47,$C3
LAF57:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAF73,x
        sta     tile_exram
        inx
        lda     LAF73,x
        sta     tile_chr
        sec
        rts

LAF73:  .byte   $47,$C4,$47,$C4,$47,$C4,$47,$C4
        .byte   $47,$D4,$47,$D4,$47,$D4,$47,$D4
        .byte   $47,$D5,$47,$D5,$47,$D5,$47,$D5
        .byte   $47,$0D,$47,$2D,$47,$4D,$47,$6D
LAF93:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        txa
        asl     a
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     LAFAF,x
        sta     tile_exram
        inx
        lda     LAFAF,x
        sta     tile_chr
        sec
        rts

LAFAF:  .byte   $47,$0E,$47,$2E,$47,$C6,$47,$C6
        .byte   $47,$1E,$47,$3E,$47,$D6,$47,$D6
        .byte   $87,$1F,$87,$3F,$87,$5F,$87,$7F
        .byte   $47,$0F,$47,$2F,$47,$4F,$47,$6F
; A = map tile: sets $0533 (0 none, 2 road/traffic, 4 tiles $BE-$CD, 8 tiles $B3/$E6) and $0534 (index within the group); returns A unchanged
ClassifyAnimatedTile:
        tay
        cmp     #$91
        bcc     @LAFF8
        cmp     #$9C
        bcc     @LAFFF
        cmp     #$B3
        beq     @LB029
        cmp     #$B7
        bcc     @LAFF8
        cmp     #$BB
        bcc     @LB01B
        cmp     #$BE
        bcc     @LAFF8
        cmp     #$CE
        bcc     @LB041
        cmp     #$E0
        bcc     @LAFF8
        cmp     #$E2
        bcc     @LB00D
        cmp     #$E6
        beq     @LB035
@LAFF8:  lda     #$00
        sta     anim_group
        tya
        rts

@LAFFF:  tya
        sec
        sbc     #$91
        sta     anim_index
        lda     #$02
        sta     anim_group
        tya
        rts

@LB00D:  tya
        sec
        sbc     #$D1
        sta     anim_index
        lda     #$02
        sta     anim_group
        tya
        rts

@LB01B:  tya
        sec
        sbc     #$AC
        sta     anim_index
        lda     #$02
        sta     anim_group
        tya
        rts

@LB029:  lda     #$00
        sta     anim_index
        lda     #$08
        sta     anim_group
        tya
        rts

@LB035:  lda     #$01
        sta     anim_index
        lda     #$08
        sta     anim_group
        tya
        rts

@LB041:  sec
        sbc     #$BE
        sta     anim_index
        lda     #$04
        sta     anim_group
        tya
        rts

; Replaces $6C/$6D by the frame for $0533/$0534 and anim_frame; group 1 (buildings, set by bank $0C) shows $87/$02 on odd frames over part 0 of an unpowered building
ApplyTileAnimation:
        lda     anim_group
        bne     @LB054
        rts

@LB054:  lsr     a
        bcs     @LB061
        lsr     a
        bcs     LB0B2
        lsr     a
        bcs     LB0D9
        lsr     a
        jmp     LB0F5

@LB061:  lda     anim_frame
        and     #$01
        beq     LB09B
        jsr     IsTileUnpowered
        bcc     LB09B
        ldx     anim_index
        cpx     #$00
        bne     LB09B
        lda     #$87
        sta     tile_chr
        lda     #$02
        sta     tile_exram
        rts

; Nothing refers to this code
UnusedB07D:
        lda     tile_exram
        and     #$0F
        bne     LB0A7
        lda     tile_chr
        cmp     #$CE
        bcc     @LB091
        cmp     #$D0
        bcc     LB09C
        cmp     #$DE
        bcs     LB09C
@LB091:  lda     UnusedB07DTableA,x
        sta     tile_exram
        lda     UnusedB07DTableB,x
        sta     tile_chr
LB09B:  rts

LB09C:  lda     UnusedB07DTableC,x
        sta     tile_exram
        lda     UnusedB07DTableD,x
        sta     tile_chr
        rts

LB0A7:  lda     UnusedB07DTableE,x
        sta     tile_exram
        lda     UnusedB07DTableF,x
        sta     tile_chr
        rts

LB0B2:  jsr     ReadMap7962Level
        bcc     @LB0D8
        sta     tmp0
        lda     anim_index
        asl     a
        ora     tmp0
        asl     a
        asl     a
        asl     a
        sta     tmp0
        lda     anim_frame
        and     #$03
        asl     a
        ora     tmp0
        tax
        lda     RoadAnimTiles,x
        sta     tile_exram
        inx
        lda     RoadAnimTiles,x
        sta     tile_chr
@LB0D8:  rts

LB0D9:  lda     anim_frame
        and     #$01
        asl     a
        sta     tmp0
        lda     anim_index
        asl     a
        asl     a
        ora     tmp0
        tax
        lda     AnimTilesBE,x
        sta     tile_exram
        inx
        lda     AnimTilesBE,x
        sta     tile_chr
        rts

LB0F5:  lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        lda     anim_index
        asl     a
        asl     a
        asl     a
        pha
        lda     anim_index
        bne     @LB115
        lda     tile_x
        eor     tile_y
        asl     a
        clc
        adc     tmp0
        and     #$06
        sta     tmp0
@LB115:  pla
        ora     tmp0
        tax
        lda     AnimTilesB3,x
        sta     tile_exram
        inx
        lda     AnimTilesB3,x
        sta     tile_chr
        rts

; Read only by UnusedB07D
UnusedB07DTableA:
        .byte   $86,$86,$86,$86
; Read only by UnusedB07D
UnusedB07DTableB:
        .byte   $61,$63,$64,$62
; Read only by UnusedB07D
UnusedB07DTableC:
        .byte   $86,$86,$86,$86,$86,$86,$86,$86
        .byte   $86
; Read only by UnusedB07D
UnusedB07DTableD:
        .byte   $60,$66,$67,$65,$60,$69,$60,$68
        .byte   $60
; Read only by UnusedB07D
UnusedB07DTableE:
        .byte   $86,$86,$86,$86,$86,$86,$86,$86
        .byte   $86,$86,$86,$86,$86,$86,$86,$86
; Read only by UnusedB07D
UnusedB07DTableF:
        .byte   $60,$60,$61,$60,$60,$63,$64,$62
        .byte   $60,$60,$60,$60,$60,$60,$60,$60
; Road tiles: 15 pieces x 2 levels x 4 frames, 2 bytes each; level from ReadMap7962Level. Crossings $E0/$E1 give pieces 15/16, which read past the end into AnimTilesBE
RoadAnimTiles:
        .byte   $41,$E2,$42,$E2,$43,$E2,$44,$E2
        .byte   $41,$F1,$42,$F1,$41,$F1,$42,$F1
        .byte   $41,$E5,$42,$E5,$43,$E5,$44,$E5
        .byte   $41,$F4,$42,$F4,$41,$F4,$42,$F4
        .byte   $41,$E1,$42,$E1,$43,$E1,$44,$E1
        .byte   $41,$F0,$42,$F0,$41,$F0,$42,$F0
        .byte   $41,$E4,$42,$E4,$43,$E4,$44,$E4
        .byte   $41,$F3,$42,$F3,$41,$F3,$42,$F3
        .byte   $41,$E9,$42,$E9,$43,$E9,$44,$E9
        .byte   $41,$F8,$42,$F8,$41,$F8,$42,$F8
        .byte   $41,$EC,$42,$EC,$43,$EC,$44,$EC
        .byte   $41,$FB,$42,$FB,$41,$FB,$42,$FB
        .byte   $41,$E6,$42,$E6,$43,$E6,$44,$E6
        .byte   $41,$F5,$42,$F5,$41,$F5,$42,$F5
        .byte   $41,$E8,$42,$E8,$43,$E8,$44,$E8
        .byte   $41,$F7,$42,$F7,$41,$F7,$42,$F7
        .byte   $41,$E3,$42,$E3,$43,$E3,$44,$E3
        .byte   $41,$F2,$42,$F2,$41,$F2,$42,$F2
        .byte   $41,$EB,$42,$EB,$43,$EB,$44,$EB
        .byte   $41,$FA,$42,$FA,$41,$FA,$42,$FA
        .byte   $41,$E7,$42,$E7,$43,$E7,$44,$E7
        .byte   $41,$F6,$42,$F6,$41,$F6,$42,$F6
        .byte   $41,$EA,$42,$EA,$43,$EA,$44,$EA
        .byte   $41,$F9,$42,$F9,$41,$F9,$42,$F9
        .byte   $41,$ED,$42,$ED,$43,$ED,$44,$ED
        .byte   $41,$FC,$42,$FC,$41,$FC,$42,$FC
        .byte   $41,$EE,$42,$EE,$43,$EE,$44,$EE
        .byte   $41,$FD,$42,$FD,$41,$FD,$42,$FD
        .byte   $41,$EF,$42,$EF,$43,$EF,$44,$EF
        .byte   $41,$FE,$42,$FE,$41,$FE,$42,$FE
; Tiles $BE-$CD: 16 x 2 frames, 2 bytes each
AnimTilesBE:
        .byte   $C1,$40,$C1,$70,$C1,$41,$C1,$71
        .byte   $C1,$42,$C1,$72,$C1,$50,$C1,$80
        .byte   $C1,$52,$C1,$82,$C1,$60,$C1,$90
        .byte   $C1,$61,$C1,$91,$C1,$62,$C1,$92
        .byte   $C1,$43,$C1,$73,$C1,$44,$C1,$84
        .byte   $C1,$45,$C1,$75,$C1,$53,$C1,$83
        .byte   $C1,$55,$C1,$85,$C1,$63,$C1,$93
        .byte   $C1,$64,$C1,$94,$C1,$65,$C1,$95
; Tiles $B3 and $E6: 2 x 4 frames, 2 bytes each
AnimTilesB3:
        .byte   $C1,$E0,$C2,$E0,$C3,$E0,$C4,$E0
        .byte   $81,$3E,$81,$3F,$81,$5E,$81,$5F
; Carry set if the power_bitmap bit for the city_map tile at ($6E) is clear; always clear if bit 1 of $0103 is set
IsTileUnpowered:
        lda     sim_busy
        and     #$02
        bne     @LB2D7
        lda     tile_ptr
        sta     tmp0
        lda     tile_ptr+1
        sec
        sbc     #$60
        sta     tmp0+1
        ldy     #$03
@LB2B3:  lsr     tmp0+1
        ror     tmp0
        ror     a
        dey
        bne     @LB2B3
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        clc
        lda     tmp0
        adc     #$90
        sta     tmp0
        lda     tmp0+1
        adc     #$76
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        and     PowerBitMasks,x
        beq     @LB2D9
@LB2D7:  clc
        rts

@LB2D9:  sec
        rts

; $80,$40,...,$01: bit of a tile within its power_bitmap byte (IsTileUnpowered)
PowerBitMasks:
        .byte   $80,$40,$20,$10,$08,$04,$02,$01
; Reads the 38x38 nibble map at $7962 for tile ($5A,$5B): carry clear if below 5, else carry set with A=0 (5-10) or 1 (11-15)
ReadMap7962Level:
        ldx     #$00
        lda     tile_y
        lsr     a
        ldy     #$13
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        sta     tmp0
        lda     tile_x
        lsr     a
        lsr     a
        bcc     @LB2FF
        inx
@LB2FF:  clc
        adc     tmp0
        sta     tmp0
        bcc     @LB307
        iny
@LB307:  clc
        adc     #$62
        sta     tmp0
        tya
        adc     #$79
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        and     NibbleMasks,x
        cpx     #$01
        beq     @LB320
        lsr     a
        lsr     a
        lsr     a
        lsr     a
@LB320:  ldx     #$00
        cmp     #$05
        bcc     @LB32E
        cmp     #$0B
        bcc     @LB32B
        inx
@LB32B:  txa
        sec
        rts

@LB32E:  rts

; $F0, $0F: picks the high or low nibble (read by the $7962 map reader)
NibbleMasks:
        .byte   $F0,$0F
; Loads palettes 0 and $80. Nothing refers to it
UnusedPaletteFragment:
        lda     #$00
        jsr     LoadPalette
        lda     #$80
        jsr     LoadPalette
        rts

; $AC = $FF. Tentative: asks for the redraw that RebuildScreen waits on
SetFlagAC:
        lda     #$FF
        sta     toolbar_recolor
        rts

; Queues ExRAM bytes $83 over menu item $88 (row $1C, width/column from MenuIconWidth/MenuIconColumn)
SetMenuIconExram83:
        ldx     menu_number
        lda     MenuIconWidth,x
        sta     tmp6
        lda     MenuIconColumn,x
        sta     tmp4
        lda     #$1C
        sta     tmp4+1
        jsr     CalcMenuIconExramAddr
        jsr     QueueMenuIconExram83
        rts

; Same with $82. Tentative: the two set the item's highlighted and normal palette
SetMenuIconExram82:
        ldx     menu_number
        lda     MenuIconWidth,x
        sta     tmp6
        lda     MenuIconColumn,x
        sta     tmp4
        lda     #$1C
        sta     tmp4+1
        jsr     CalcMenuIconExramAddr
        jsr     QueueMenuIconExram82
        rts

; Column offset of menu item $88 (0-5)
MenuIconColumn:
        .byte   $02,$04,$06,$08,$0A,$0C
; Width in tiles of menu item $88
MenuIconWidth:
        .byte   $02,$02,$02,$02,$02,$04
; tmp0 = ExRAM ($5C00) address of menu item $88 after scrolling; tmp2/tmp4 = run lengths split where the row or screen wraps
CalcMenuIconExramAddr:
        lda     scroll_x
        lsr     a
        clc
        adc     tmp4
        cmp     #$20
        bcc     @LB387
        sbc     #$20
@LB387:  sta     tmp0
        lda     #$20
        sec
        sbc     tmp0
        cmp     tmp6
        beq     @LB39F
        bcs     @LB39F
        sta     tmp2
        lda     tmp6
        sec
        sbc     tmp2
        sta     tmp2+1
        bne     @LB3A7
@LB39F:  lda     tmp6
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@LB3A7:  lda     scroll_y
        lsr     a
        clc
        adc     tmp4+1
        cmp     #$1E
        bcc     @LB3B3
        sbc     #$1E
@LB3B3:  sta     tmp0+1
        cmp     #$1D
        bne     @LB3C1
        lda     #$01
        sta     tmp4
        sta     tmp4+1
        bne     @LB3C9
@LB3C1:  lda     #$02
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@LB3C9:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        sta     tmp0
        txa
        adc     #$5C
        sta     tmp0+1
        rts

; Queues the ExRAM runs from CalcMenuIconExramAddr with the value from MenuIconExram82
QueueMenuIconExram82:
        ldx     ram_queue_write
        ldy     menu_number
@LB3E8:  lda     tmp2
        sta     tmp6
        lda     tmp2+1
        sta     tmp6+1
        lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     tmp6
        sta     ram_queue,x
        inx
@LB402:  lda     MenuIconExram82,y
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     @LB402
        lda     tmp6+1
        beq     @LB42D
        sta     tmp6
        lda     tmp0
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     tmp6
        sta     ram_queue,x
        inx
        lda     #$00
        sta     tmp6+1
        beq     @LB402
@LB42D:  lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        bne     @LB3E8
        lda     tmp4+1
        beq     @LB454
        sta     tmp4
        lda     tmp0
        and     #$1F
        sta     tmp0
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp4+1
        beq     @LB3E8
@LB454:  stx     ram_queue_write
        rts

; Same with MenuIconExram83
QueueMenuIconExram83:
        ldx     ram_queue_write
        ldy     menu_number
@LB45B:  lda     tmp2
        sta     tmp6
        lda     tmp2+1
        sta     tmp6+1
        lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     tmp6
        sta     ram_queue,x
        inx
@LB475:  lda     MenuIconExram83,y
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     @LB475
        lda     tmp6+1
        beq     @LB4A0
        sta     tmp6
        lda     tmp0
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     tmp6
        sta     ram_queue,x
        inx
        lda     #$00
        sta     tmp6+1
        beq     @LB475
@LB4A0:  lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        bne     @LB45B
        lda     tmp4+1
        beq     @LB4C7
        sta     tmp4
        lda     tmp0
        and     #$1F
        sta     tmp0
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp4+1
        beq     @LB45B
@LB4C7:  stx     ram_queue_write
        rts

; All $82, indexed by menu item $88
MenuIconExram82:
        .byte   $82,$82,$82,$82,$82,$82
; All $83, indexed by menu item $88
MenuIconExram83:
        .byte   $83,$83,$83,$83,$83,$83,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$DF,$AF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$60
        .byte   $B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7
        .byte   $B8,$B9,$BA,$BB,$BC,$BD,$DF,$DF
        .byte   $DF,$DF,$DA,$DB,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$70
        .byte   $C0,$C1,$C2,$C3,$C4,$C5,$C6,$C7
        .byte   $C8,$C9,$CA,$CB,$CC,$CD,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$00,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$59,$59,$59,$59,$59,$59,$59
        .byte   $59,$59,$59,$01,$82,$42,$42,$42
        .byte   $42,$42,$42,$01,$01,$42,$42,$42
        .byte   $42,$01,$42,$42,$42,$01,$01,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$01
        .byte   $82,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$01
        .byte   $01,$01,$01,$04,$04,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$01,$01,$01
        .byte   $82,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$00
        .byte   $82,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$02,$02,$02,$02
        .byte   $C2,$C2,$C2,$C2,$82,$82,$82,$82
        .byte   $02,$02,$02,$02,$82,$82,$82,$82
        .byte   $02,$02,$02,$02,$82,$82,$82,$82
        .byte   $82,$82,$82,$82,$02,$82,$02,$02
        .byte   $02,$02,$02,$02,$82,$82,$82,$82
        .byte   $83,$83,$83,$83,$83,$83,$83,$83
        .byte   $83,$83,$83,$83,$03,$03,$03,$03
        .byte   $C3,$C3,$C3,$C3,$83,$83,$83,$83
        .byte   $03,$03,$03,$03,$83,$83,$83,$83
        .byte   $03,$03,$03,$03,$83,$83,$83,$83
        .byte   $83,$83,$83,$83,$03,$83,$03,$03
        .byte   $03,$03,$03,$03,$83,$83,$83,$83
        .byte   $84,$84,$84,$84,$84,$84,$84,$84
        .byte   $84,$84,$84,$84,$04,$04,$04,$04
        .byte   $C4,$C4,$C4,$C4,$84,$84,$84,$84
        .byte   $04,$04,$04,$04,$84,$84,$84,$84
        .byte   $04,$04,$04,$04,$84,$84,$84,$84
        .byte   $84,$84,$84,$84,$04,$84,$04,$04
        .byte   $04,$04,$04,$04,$84,$84,$84,$84
        .byte   $0B,$17,$03,$02,$01,$00,$0B,$17
        .byte   $16,$15,$14,$13,$12,$11,$10,$0B
        .byte   $1E,$1D,$1C,$1B,$1A,$19,$18,$10
        .byte   $0F,$09,$08,$07,$06,$05,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$D0,$D3,$D3,$D3,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D5
        .byte   $D1,$24,$34,$28,$38,$2C,$3C,$40
        .byte   $50,$44,$54,$48,$58,$4C,$5C,$0B
        .byte   $0B,$80,$0B,$0F,$D6,$D1,$25,$35
        .byte   $29,$39,$2D,$3D,$41,$51,$45,$55
        .byte   $49,$59,$4D,$5D,$0B,$0B,$81,$0B
        .byte   $0F,$D6,$D1,$26,$36,$2A,$3A,$2E
        .byte   $3E,$42,$52,$46,$56,$4A,$5A,$4E
        .byte   $5E,$0B,$0B,$82,$0B,$0F,$D6,$D1
        .byte   $27,$37,$2B,$3B,$2F,$3F,$43,$53
        .byte   $47,$57,$4B,$5B,$4F,$5F,$0A,$0C
        .byte   $7F,$0C,$0E,$D6,$D2,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D7,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$82,$82,$82,$82
        .byte   $C2,$C2,$02,$02,$02,$02,$82,$82
        .byte   $02,$02,$99,$99,$82,$99,$99,$01
        .byte   $01,$82,$82,$82,$82,$C2,$C2,$02
        .byte   $02,$02,$02,$82,$82,$02,$02,$19
        .byte   $19,$02,$19,$19,$01,$01,$82,$82
        .byte   $02,$02,$82,$82,$82,$82,$82,$82
        .byte   $82,$82,$02,$02,$99,$99,$82,$99
        .byte   $99,$01,$01,$82,$82,$02,$02,$82
        .byte   $82,$82,$82,$82,$82,$82,$82,$02
        .byte   $02,$99,$99,$82,$99,$99,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$82,$9A,$A2,$AA
        .byte   $B2,$BA,$C2,$CA,$D2,$DA,$E2,$EA
        .byte   $F2,$FA,$02,$0A,$12,$1A,$22,$2A
        .byte   $32,$3A,$42,$4A,$52,$8A,$92,$00
        .byte   $00,$00,$00,$00,$5A,$62,$6A,$72
        .byte   $7A,$82,$8A,$92,$9A,$A2,$AA,$B2
        .byte   $BA,$C2,$CA,$D2,$DA,$E2,$EA,$F2
        .byte   $FA,$02,$0A,$12,$1A,$00,$00,$00
        .byte   $00,$00,$00,$00,$22,$2A,$32,$3A
        .byte   $42,$4A,$52,$5A,$62,$00,$00,$00
        .byte   $00,$00,$00,$00,$6A,$72,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$7A,$8C,$9E,$B0
        .byte   $C2,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$E2,$00,$00,$F4
        .byte   $06,$18,$2A,$3C,$4E,$60,$72,$84
        .byte   $96,$A8,$BA,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$CC,$CE,$D0,$D2
        .byte   $D4,$D6,$D8,$DA,$DC,$DE,$E0,$E2
        .byte   $E4,$E6,$E8,$EA,$EC,$EE,$F0,$F2
        .byte   $F4,$F6,$F8,$FA,$FC,$FE,$00,$02
        .byte   $04,$06,$08,$0A,$0C,$0E,$10,$12
        .byte   $14,$18,$16,$1A,$1C,$1E,$20,$22
        .byte   $24,$26,$28,$2A,$2C,$2E,$30,$32
        .byte   $34,$36,$38,$3A,$3C,$3E,$40,$42
        .byte   $44,$46,$48,$4A,$4C,$4E,$50,$52
        .byte   $54,$56,$58,$5A,$5C,$5E,$60,$62
        .byte   $64,$66,$68,$6A,$6C,$6E,$70,$72
        .byte   $74,$76,$78,$7A,$7C,$7E,$80,$82
        .byte   $84,$86,$88,$8A,$8C,$8E,$90,$92
        .byte   $94,$96,$98,$9A,$9C,$9E,$A0,$A2
        .byte   $A4,$00,$26,$BA,$BA,$BA,$BA,$BA
        .byte   $BA,$BA,$BA,$BA,$BA,$BA,$BA,$BA
        .byte   $BA,$BB,$BB,$BB,$BB,$BB,$BB,$BB
        .byte   $BB,$BB,$BB,$BB,$BA,$BA,$00,$00
        .byte   $00,$00,$00,$BB,$BB,$BB,$BB,$BB
        .byte   $BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB
        .byte   $BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB
        .byte   $BC,$BC,$BC,$BC,$00,$00,$00,$00
        .byte   $00,$00,$00,$BC,$BC,$BC,$BC,$BC
        .byte   $BC,$BC,$BC,$BC,$00,$00,$00,$00
        .byte   $00,$00,$00,$BC,$BC,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$BC,$BC,$BC,$BC,$BC
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$BC,$00,$00,$BC,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $00,$BE,$80,$00,$80,$10,$80,$11
        .byte   $80,$01,$80,$04,$80,$14,$80,$15
        .byte   $80,$05,$80,$02,$C0,$12,$C0,$13
        .byte   $80,$03,$80,$06,$80,$16,$80,$17
        .byte   $80,$07,$80,$08,$80,$18,$80,$19
        .byte   $80,$09,$80,$0A,$80,$1A,$80,$1B
        .byte   $80,$0B,$80,$0C,$80,$1C,$80,$1D
        .byte   $80,$0D,$40,$0E,$80,$1E,$80,$1F
        .byte   $80,$0F,$40,$20,$80,$30,$80,$31
        .byte   $80,$21,$40,$22,$80,$32,$80,$33
        .byte   $80,$23,$40,$24,$80,$34,$80,$35
        .byte   $80,$25,$40,$26,$80,$36,$80,$37
        .byte   $80,$27,$40,$28,$80,$38,$80,$39
        .byte   $80,$29,$40,$2A,$80,$3A,$80,$3B
        .byte   $80,$2B,$40,$2C,$80,$3C,$80,$3D
        .byte   $80,$2D,$80,$2E,$80,$3E,$80,$3F
        .byte   $80,$2F,$80,$40,$80,$50,$80,$51
        .byte   $80,$41,$80,$42,$80,$52,$80,$53
        .byte   $80,$43,$80,$44,$80,$54,$80,$55
        .byte   $80,$45,$80,$46,$80,$56,$80,$57
        .byte   $80,$47,$80,$48,$80,$58,$80,$59
        .byte   $80,$49,$80,$4A,$80,$5A,$80,$5B
        .byte   $80,$4B,$80,$4C,$80,$5C,$80,$5D
        .byte   $80,$4D,$87,$A8,$87,$B8,$87,$B9
        .byte   $87,$A9,$87,$C8,$87,$D8,$87,$D9
        .byte   $87,$C9,$81,$6C,$81,$7C,$81,$7D
        .byte   $81,$6D,$81,$6E,$81,$7E,$81,$7F
        .byte   $81,$6F,$00,$4E,$00,$5E,$00,$5F
        .byte   $00,$4F,$00,$60,$00,$70,$00,$71
        .byte   $00,$61,$00,$62,$00,$72,$00,$73
        .byte   $00,$63,$00,$64,$00,$74,$00,$75
        .byte   $00,$65,$00,$66,$00,$76,$80,$77
        .byte   $00,$67,$00,$68,$80,$78,$80,$79
        .byte   $00,$69,$00,$6A,$00,$7A,$00,$7B
        .byte   $00,$6B,$00,$6C,$40,$7C,$40,$7D
        .byte   $00,$6D,$00,$6E,$80,$7E,$80,$7F
        .byte   $00,$6F,$00,$80,$00,$90,$80,$91
        .byte   $00,$81,$00,$82,$40,$92,$80,$93
        .byte   $00,$83,$00,$84,$00,$94,$00,$95
        .byte   $00,$85,$00,$86,$00,$96,$00,$97
        .byte   $00,$87,$00,$88,$00,$98,$00,$99
        .byte   $00,$89,$00,$8A,$80,$9A,$80,$9B
        .byte   $00,$8B,$00,$8C,$80,$9C,$80,$9D
        .byte   $00,$8D,$00,$8E,$00,$9E,$00,$9F
        .byte   $00,$8F,$00,$A0,$00,$B0,$00,$B1
        .byte   $00,$A1,$00,$A2,$80,$B2,$80,$B3
        .byte   $00,$A3,$00,$A4,$80,$B4,$80,$B5
        .byte   $00,$A5,$00,$A6,$80,$B6,$80,$B7
        .byte   $00,$A7,$07,$AA,$07,$BA,$07,$BB
        .byte   $07,$AB,$07,$CA,$07,$DA,$07,$DB
        .byte   $07,$CB,$07,$88,$07,$98,$07,$99
        .byte   $07,$89,$07,$8A,$07,$9A,$07,$9B
        .byte   $07,$8B,$40,$A8,$40,$B8,$40,$B9
        .byte   $40,$A9,$80,$AA,$80,$BA,$80,$BB
        .byte   $80,$AB,$80,$AC,$80,$BC,$80,$BD
        .byte   $80,$AD,$40,$AE,$80,$BE,$80,$BF
        .byte   $40,$AF,$40,$C0,$80,$D0,$80,$D1
        .byte   $40,$C1,$80,$C2,$80,$D2,$80,$D3
        .byte   $80,$C3,$40,$C4,$80,$D4,$80,$D5
        .byte   $40,$C5,$40,$C6,$80,$D6,$80,$D7
        .byte   $40,$C7,$40,$C8,$80,$D8,$80,$D9
        .byte   $40,$C9,$00,$CC,$80,$DC,$80,$DD
        .byte   $00,$CD,$40,$CA,$80,$DA,$80,$DB
        .byte   $80,$CB,$80,$EE,$80,$F1,$40,$F2
        .byte   $40,$EF,$80,$F4,$80,$F5,$80,$F6
        .byte   $80,$F3,$40,$F0,$80,$F7,$80,$FA
        .byte   $80,$FB,$80,$F8,$80,$FD,$80,$FE
        .byte   $80,$FF,$80,$FC,$80,$F9,$00,$E5
        .byte   $00,$E8,$00,$E9,$00,$E6,$00,$EB
        .byte   $00,$EC,$00,$ED,$00,$EA,$00,$E7
        .byte   $00,$CE,$00,$DF,$C0,$E0,$C0,$CF
        .byte   $00,$E2,$C0,$E3,$00,$E4,$00,$E1
        .byte   $00,$DE,$01,$00,$01,$04,$01,$05
        .byte   $01,$01,$81,$08,$81,$09,$81,$0A
        .byte   $01,$06,$01,$02,$41,$0C,$41,$0D
        .byte   $81,$0E,$01,$0F,$01,$0B,$01,$07
        .byte   $01,$03,$12,$03,$92,$13,$92,$14
        .byte   $92,$04,$12,$23,$12,$24,$12,$25
        .byte   $92,$15,$92,$05,$92,$06,$92,$16
        .byte   $92,$17,$D2,$07,$92,$26,$92,$27
        .byte   $92,$28,$92,$18,$D2,$08,$41,$DE
        .byte   $41,$DE,$41,$DE,$41,$DE,$41,$DE
        .byte   $41,$DE,$41,$DE,$41,$DE,$41,$DE
        .byte   $12,$A6,$12,$B6,$12,$B7,$12,$A7
        .byte   $52,$C6,$12,$C7,$12,$C8,$12,$B8
        .byte   $12,$A8,$92,$A9,$92,$B9,$92,$BA
        .byte   $92,$AA,$12,$C9,$92,$CA,$92,$CB
        .byte   $92,$BB,$92,$AB,$D2,$A0,$D2,$B0
        .byte   $52,$B1,$52,$A1,$D2,$C0,$D2,$C1
        .byte   $D2,$C2,$52,$B2,$52,$A2,$D2,$A3
        .byte   $52,$B3,$52,$B4,$D2,$A4,$52,$C3
        .byte   $52,$C4,$D2,$C5,$52,$B5,$D2,$A5
        .byte   $12,$D0,$12,$E0,$12,$E1,$12,$D1
        .byte   $52,$F0,$52,$F1,$52,$F2,$12,$E2
        .byte   $12,$D2,$D2,$00,$D2,$10,$12,$11
        .byte   $12,$01,$12,$20,$12,$21,$D2,$22
        .byte   $D2,$12,$D2,$02,$D2,$AC,$D2,$BC
        .byte   $92,$BD,$92,$AD,$D2,$CC,$D2,$CD
        .byte   $D2,$CE,$92,$BE,$92,$AE,$D2,$0C
        .byte   $D2,$1C,$D2,$1D,$D2,$0D,$D2,$2C
        .byte   $D2,$2D,$D2,$2E,$D2,$1E,$D2,$0E
        .byte   $12,$37,$12,$47,$12,$48,$12,$38
        .byte   $12,$57,$12,$58,$12,$59,$12,$49
        .byte   $12,$39,$D2,$3A,$D2,$4A,$92,$4B
        .byte   $D2,$3B,$D2,$5A,$D2,$5B,$D2,$5C
        .byte   $D2,$4C,$D2,$3C,$C1,$DD,$41,$11
        .byte   $41,$20,$41,$10,$41,$13,$41,$30
        .byte   $41,$33,$41,$21,$41,$23,$41,$12
        .byte   $41,$32,$41,$22,$C1,$15,$C1,$24
        .byte   $C1,$14,$C1,$17,$C1,$34,$C1,$37
        .byte   $C1,$25,$C1,$27,$C1,$16,$C1,$36
        .byte   $C1,$26,$C1,$19,$C1,$28,$C1,$18
        .byte   $C1,$1B,$C1,$38,$C1,$3B,$C1,$29
        .byte   $C1,$2B,$C1,$1A,$C1,$3A,$C1,$2A
        .byte   $C1,$3D,$C1,$E0,$41,$5C,$41,$2F
        .byte   $01,$1F,$41,$31,$41,$35,$41,$39
        .byte   $41,$3C,$C1,$1C,$C1,$2C,$01,$DE
        .byte   $C1,$40,$C1,$41,$C1,$42,$C1,$50
        .byte   $C1,$52,$C1,$60,$C1,$61,$C1,$62
        .byte   $C1,$43,$C1,$44,$C1,$45,$C1,$53
        .byte   $C1,$55,$C1,$63,$C1,$64,$C1,$65
        .byte   $C1,$46,$C1,$47,$C1,$48,$C1,$56
        .byte   $C1,$57,$C1,$58,$C1,$66,$C1,$67
        .byte   $C1,$68,$C1,$49,$C1,$4A,$C1,$4B
        .byte   $C1,$59,$C1,$5A,$C1,$5B,$C1,$69
        .byte   $C1,$6A,$C1,$6B,$07,$69,$07,$6E
        .byte   $01,$2D,$01,$2E,$01,$1D,$01,$1E
        .byte   $81,$3F,$41,$4C,$41,$4D,$41,$4E
        .byte   $41,$4F,$07,$69,$07,$6E,$07,$5C
        .byte   $07,$5E,$07,$5D,$07,$6A,$07,$5C
        .byte   $07,$5E,$07,$6B,$07,$6C,$07,$7C
        .byte   $07,$7D,$07,$7E,$07,$E9,$07,$7C
        .byte   $07,$7D,$07,$EA,$07,$EB
; Draws metasprite 7 at ($51/2+12, $52/2+83) and metasprite 6 at (8,$48). Tentative: the view box on a minimap
DrawViewMarkerSprites:
        lda     #$07
        sta     sprite_id
        lda     view_x
        lsr     a
        clc
        adc     #$0C
        sta     sprite_x
        lda     view_y
        lsr     a
        clc
        adc     #$53
        sta     sprite_y
        jsr     DrawMetaspriteFlip
        lda     #$06
        sta     sprite_id
        lda     #$08
        sta     sprite_x
        lda     #$48
        sta     sprite_y
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

; Draws metasprites 8-11 at top, bottom, left and right of the view; a set bit in EdgeMarkerBlinkBits would make one blink
DrawEdgeMarkerSprites:
        jsr     EdgeMarkerBlinkBits
        ldy     #$03
@LBED5:  lsr     a
        pha
        bcc     @LBEE6
        bcs     @LBEE0
@LBEDB:  pla
        dey
        bpl     @LBED5
        rts

@LBEE0:  lda     frame_counter
        and     #$20
        beq     @LBEDB
@LBEE6:  tya
        pha
        clc
        adc     #$08
        sta     sprite_id
        lda     EdgeMarkerX,y
        sta     sprite_x
        lda     EdgeMarkerY,y
        sta     sprite_y
        lda     #$00
        sta     sprite_attr
        jsr     DrawMetaspriteFlip
        pla
        tay
        jmp     @LBEDB

; X of metasprites 8-11
EdgeMarkerX:
        .byte   $8C,$8C,$38,$E0
; Y of metasprites 8-11
EdgeMarkerY:
        .byte   $38,$C8,$84,$84
; lda #0 / rts: always 0, so no marker blinks
EdgeMarkerBlinkBits:
        lda     #$00
        rts

; Clears $0539, $053A and $053C and sets $053B to $FF
ResetState0539:
        lda     #$00
        sta     ticker_active
        sta     ticker_count
        sta     ticker_scroll_x
        lda     #$FF
        sta     ticker_message
        rts

; With rendering off and ExRAM in mode 2: redraws the view and panels through bank $0C and $07, flushing the queues until $AC and $53 are 0, then mode 1 and rendering on
RebuildScreen:
        jsr     RenderingOff
        lda     #$FF
        sta     bankswitch_lock
        lda     #$02
        sta     MMC5_EXRAM_MODE
        jsr     FlushQueuesUntilEmpty
        jsr     DrawTopPanel
        jsr     FlushQueuesUntilEmpty
        jsr     DrawLeftPanel
        lda     #$03
        sta     panels_shown
@LBF3B:  jsr     FlushQueuesUntilEmpty
        jsr     RecolorToolbar
        lda     toolbar_recolor
        bne     @LBF3B
        jsr     FlushQueuesUntilEmpty
        jsr     DrawToolLabel
        jsr     DrawDemandMeter
        farcall DrawDate, $F7, $F3
        farcall DrawFunds, $FC, $F3
        farcall DrawPopulation, $F7, $F3
        farcall Bank07Start, $F7, $F3
        jsr     FlushQueuesUntilEmpty
@LBF6D:  jsr     FlushQueuesUntilEmpty
        jsr     RedrawMapRectRow
        lda     redraw_rect
        bne     @LBF6D
        lda     #$01
        sta     MMC5_EXRAM_MODE
        lda     #$00
        sta     bankswitch_lock
        jsr     RenderingOn
        rts

; Runs FlushPpuQueue and FlushRamQueue until QueuesBusy says both are empty
FlushQueuesUntilEmpty:
        jsr     FlushPpuQueue
        jsr     FlushRamQueue
        jsr     QueuesBusy
        bcs     FlushQueuesUntilEmpty
        rts

; When frame_counter is 0, far-calls bank $0B $B906 with X=$054C, Y=$054D
CallB906Every256Frames:
        lda     frame_counter
        bne     @LBFA1
        ldx     mover_pos
        ldy     mover_pos+1
        farcall CheckTrafficAt, $00, $FB
@LBFA1:  rts

        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$40
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$F7,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF
