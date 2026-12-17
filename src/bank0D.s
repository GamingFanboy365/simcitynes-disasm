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
.export QueueRedrawAroundStructure, QueueRedrawAroundTool
.export QueueRedrawAroundSize, CalcCursorMapPtr, GetToolTileList
.export MaybeAltParkList, ToolTileListLo, ToolTileListHi
.export GetStructureFootprint, GetToolFootprint, SetFootprintPtr
.export FootprintLo, FootprintHi, GetAnimatedBuildingTile, AnimTiles60
.export AnimTiles61, AnimTiles71, AnimTiles72, AnimTiles63, AnimTileHandlers
.export AnimHandler41, AnimTiles41, AnimHandler42, AnimTiles42
.export AnimHandler43, AnimTiles43, AnimHandler44, AnimTiles44
.export AnimHandler45, AnimTiles45, AnimHandler46, AnimTiles46
.export AnimHandler47, AnimTiles47, AnimHandler48, AnimTiles48
.export ClassifyAnimatedTile, ApplyTileAnimation, UnusedB07D
.export ApplyTileAnimationDone, UnusedB07DSetCD, UnusedB07DSetEF
.export AnimateRoadTile, AnimateTileBE, AnimateTileB3, UnusedB07DTableA
.export UnusedB07DTableB, UnusedB07DTableC, UnusedB07DTableD
.export UnusedB07DTableE, UnusedB07DTableF, RoadAnimTiles, AnimTilesBE
.export AnimTilesB3, IsTileUnpowered, PowerBitMasks, ReadMap7962Level
.export NibbleMasks, UnusedPaletteFragment, SetFlagAC, SetMenuIconExram83
.export SetMenuIconExram82, MenuIconColumn, MenuIconWidth
.export CalcMenuIconExramAddr, QueueMenuIconExram82, QueueMenuIconExram83
.export MenuIconExram82, MenuIconExram83, DemandBarOuterUp, DemandBarInnerUp
.export DemandBarInnerDown, DemandBarOuterDown, LeftPanelTiles
.export LeftPanelExram, TileGfxPtrLo, TileGfxPtrHi, TileGfxLists
.export DrawViewMarkerSprites, DrawEdgeMarkerSprites, EdgeMarkerX
.export EdgeMarkerY, EdgeMarkerBlinkBits, StopTicker, RebuildScreen
.export FlushQueuesUntilEmpty, CallB906Every256Frames

; Labels other banks may use (they are auto-imported there).

.segment "BANK0D"

; Mode $01 handler: queues a redraw of the whole map view (bank $0C $871F); once that succeeds sets CHR bank 2 to $3A, $D6=$FF, bit 1 of $3C and $0501=$FF
Mode01QueueViewRedraw:
        jsr     DrawLeftPanel
        bcs     @not_done
        lda     #$3A
        sta     MMC5_CHR_BANK2
        lda     #$FF
        sta     tool_label_request
        lda     panels_shown
        ora     #$02
        sta     panels_shown
        lda     #$FF
        sta     demand_meter_request
@not_done:
        jmp     FinishModeStep

; Mode $09 handler: once the PPU/RAM queues are empty calls bank $0C $8BF9 and clears $D6
ModeHandler09:
        jsr     QueuesBusy
        bcs     @queues_busy
        jsr     DrawToolLabel
        lda     #$00
        sta     tool_label_request
@queues_busy:
        jmp     FinishModeStep

; Mode $14 handler: hides sprites, sets $89/$8A/$93/$95, then runs ChoosePresentLoop (bank $02) between bank $0C's $943F and $94AC; clears $0526
Mode14ChoosePresent:
        jsr     QueuesBusy
        bcs     @queues_busy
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
        sta     present_window_request
@queues_busy:
        jmp     FinishModeStep

; Mode $15 handler: if the cursor is off the map, moves it to the map position saved at $054A/$054B (if any); else saves it there and moves it to $0548/$0549
Mode15SwapCursorArea:
        lda     cursor_on_map
        bne     @on_map
        lda     saved_map_cursor_x
        beq     @done
        sta     cursor_x
        lda     saved_map_cursor_y
        sta     cursor_y
        inc     cursor_on_map
        bne     @done
@on_map:lda     cursor_x
        sta     saved_map_cursor_x
        lda     cursor_y
        sta     saved_map_cursor_y
        lda     panel_cursor_x
        sta     cursor_x
        lda     panel_cursor_y
        sta     cursor_y
        lda     #$00
        sta     cursor_on_map
@done:  jmp     FinishModeStep

; Sets sfx_request bit 1
PlaySfx02:
        lda     #$02
; Stores A in sfx_request; shared tail of the PlaySfx routines
SetSfxRequest:
        sta     sfx_request
        rts

; sta music_request / rts. Nothing calls it
SetMusicRequest:
        sta     music_request
        rts

; Stores A in sfx2_request; shared tail of the PlaySfx2_ routines
SetSfx2Request:
        sta     sfx2_request
        rts

; Sets sfx2_request bit 3 (10-frame noise burst); UseToolZero plays it for a one-tile tool
PlaySfx2_08:
        lda     #$08
        bne     SetSfx2Request
; Sets sfx2_request bit 2 (122-frame falling noise); UseToolZero plays it for a tool larger than one tile
PlaySfx2_04:
        lda     #$04
        bne     SetSfx2Request
; Sets sfx_request bit 0 (2-frame effect); played by PickMenuItem
PlaySfx01:
        lda     #$01
        bne     SetSfxRequest
; Sets sfx_request bit 2 (3-frame effect); played by ModeUseTool after placing tiles
PlaySfx04:
        lda     #$04
        bne     SetSfxRequest
; Sets sfx_request bit 3 (10-frame effect in bank $0A); played by ModeUseTool after placing tiles
PlaySfx08:
        lda     #$08
        bne     SetSfxRequest
; Sets sfx2_request bit 5 (20-frame sweep); played by ModeSelectIcon when a new tool is chosen
PlaySfx2_20:
        lda     #$20
        bne     SetSfx2Request
; Sets sfx2_request bit 6 (10-frame sweep); played by ChooseTool0BVariant and ChooseTool0CVariant
PlaySfx2_40:
        lda     #$40
        bne     SetSfx2Request
; Queues 32 tiles of $DF to the nametable row ($3E/2+27) mod 30. Row 27 from the scroll is the ticker's row (RunTicker uses the same formula): blanks the message ticker
QueueTileRowDF:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1B
        cmp     #$1E
        bcc     @have_row
        sbc     #$1E
@have_row:
        ldx     #$20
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
@fill_loop:
        sta     ppu_queue,x
        inx
        dey
        bne     @fill_loop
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
        sta     tool_redraw_pending
        rts

; Queues one row (32 tiles, $71=0) or column (30 tiles) of map tiles to the nametable and the matching ExRAM bytes via ram_queue; $72/$73 give the offset from the view origin
QueueMapStripe:
        lda     stripe_is_column
        beq     @row
        jmp     QueueMapColumn

@row:   lda     view_x
        sec
        sbc     #$07
        sta     tile_x
        lda     view_y
        clc
        adc     stripe_view_offset
        sta     tile_y
        jsr     FillRowTileBuffer
        lda     scroll_x
        lsr     a
        sta     stripe_nt_col
        lda     scroll_y
        lsr     a
        clc
        adc     stripe_screen_offset
        cmp     #$1E
        bcc     @have_row
        sbc     #$1E
@have_row:
        sta     stripe_row
        jsr     CalcNametableAddr
        lda     scroll_x
        lsr     a
        eor     #$FF
        sec
        adc     #$20
        and     #$1F
        sta     stripe_start
        ldx     ppu_queue_write
        lda     stripe_vram_addr
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     stripe_vram_addr+1
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        sta     tmp0
        ldy     stripe_start
@copy_tiles:
        lda     tile_buffer,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp0
        beq     @tiles_done
        cpy     #$20
        bcc     @copy_tiles
        ldy     #$00
        beq     @copy_tiles
@tiles_done:
        txa
        pha
        ldx     ram_queue_write
        lda     stripe_vram_addr
        and     #$E0
        sta     ram_queue,x
        inx
        lda     stripe_vram_addr+1
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        sta     tmp0
        ldy     stripe_start
@copy_exram:
        lda     row_exram,y
        sta     ram_queue,x
        inx
        iny
        dec     tmp0
        beq     @exram_done
        cpy     #$20
        bcc     @copy_exram
        ldy     #$00
        beq     @copy_exram
@exram_done:
        pla
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Column half of QueueMapStripe: 30 tiles down from view x+$72, ExRAM bytes to ram_queue
QueueMapColumn:
        lda     view_x
        clc
        adc     stripe_view_offset
        sta     tile_x
        lda     view_y
        sec
        sbc     #$07
        sta     tile_y
        jsr     FillColumnTileBuffer
        lda     scroll_x
        lsr     a
        clc
        adc     stripe_screen_offset
        cmp     #$20
        bcc     @have_col
        sbc     #$20
@have_col:
        sta     stripe_nt_col
        lda     #$00
        sta     stripe_row
        jsr     CalcNametableAddr
        lda     scroll_y
        lsr     a
        sta     tmp0
        lda     #$07
        sec
        sbc     tmp0
        bcs     @have_start
        adc     #$1E
@have_start:
        sta     stripe_start
        ldx     ppu_queue_write
        lda     stripe_vram_addr
        sta     ppu_queue,x
        inx
        lda     stripe_vram_addr+1
        sta     ppu_queue,x
        inx
        lda     #$1E
        sta     tmp0
        ora     #$80
        sta     ppu_queue,x
        inx
        ldy     stripe_start
@copy_tiles:
        lda     tile_buffer,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp0
        beq     @tiles_done
        cpy     #$1E
        bcc     @copy_tiles
        ldy     #$00
        beq     @copy_tiles
@tiles_done:
        txa
        pha
        ldx     ram_queue_write
        lda     stripe_vram_addr
        sta     ram_queue,x
        inx
        lda     stripe_vram_addr+1
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$1E
        sta     tmp0
        ora     #$80
        sta     ram_queue,x
        inx
        ldy     stripe_start
@copy_exram:
        lda     row_exram,y
        sta     ram_queue,x
        inx
        iny
        dec     tmp0
        beq     @exram_done
        cpy     #$1E
        bcc     @copy_exram
        ldy     #$00
        beq     @copy_exram
@exram_done:
        pla
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

; Converts 32 map tiles going right from ($5A,$5B) with bank $0C $9E6E; tiles to $0700, ExRAM bytes to $0720
FillRowTileBuffer:
        lda     #$20
        sta     stripe_fill_count
        ldx     #$00
        sec
@tile_loop:
        txa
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
        dec     stripe_fill_count
        bne     @tile_loop
        rts

; Same as FillRowTileBuffer but 30 tiles going down
FillColumnTileBuffer:
        lda     #$1E
        sta     stripe_fill_count
        ldx     #$00
@tile_loop:
        txa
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
        dec     stripe_fill_count
        bne     @tile_loop
        rts

; $77/$78 = $2000 + row $75 * 32 + column $74
CalcNametableAddr:
        lda     stripe_row
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     stripe_nt_col
        sta     stripe_vram_addr
        txa
        adc     #$20
        sta     stripe_vram_addr+1
        rts

; Moves the cursor ($BA,$BB) by the d-pad: 2 px per frame held, or 8 px per auto-repeat step when over the map and $0102 is 0; then UpdateCursorOnMap and ClampCursor
MoveCursorWithPad:
        lda     display_mode
        beq     @read_pad
        jmp     @update

@read_pad:
        lda     pad1_held
        and     #$0F
        bne     @pad_pressed
        rts

@pad_pressed:
        lda     menu_request
        bne     @move_2px
        lda     cursor_on_map
        bne     @move_8px
@move_2px:
        lda     pad1_held
        and     #$03
        beq     @check_vertical
        lsr     a
        lda     cursor_x
        bcc     @move_left
        clc
        adc     #$02
        sta     cursor_x
        jmp     @check_vertical

@move_left:
        sec
        sbc     #$02
        sta     cursor_x
@check_vertical:
        lda     pad1_held
        and     #$0C
        beq     @update
        lsr     a
        lsr     a
        lsr     a
        lda     cursor_y
        bcc     @move_up
        clc
        adc     #$02
        sta     cursor_y
        jmp     @update

@move_up:
        sec
        sbc     #$02
        sta     cursor_y
@update:jsr     UpdateCursorOnMap
        jsr     ClampCursor
        rts

@move_8px:
        lda     #$00
        sta     saved_map_cursor_x
        lda     pad1_repeat
        and     #$03
        beq     @check_vertical_8px
        lsr     a
        bcc     @step_left
        lda     cursor_x
        clc
        adc     #$08
        sta     cursor_x
        bne     @check_vertical_8px
@step_left:
        lda     cursor_x
        sec
        sbc     #$08
        sta     cursor_x
        bne     @check_vertical_8px
@check_vertical_8px:
        lda     pad1_repeat
        and     #$0C
        beq     @update_8px
        lsr     a
        lsr     a
        lsr     a
        bcc     @step_up
        lda     cursor_y
        clc
        adc     #$08
        sta     cursor_y
        bne     @update_8px
@step_up:
        lda     cursor_y
        sec
        sbc     #$08
        sta     cursor_y
        bne     @update_8px
@update_8px:
        jsr     UpdateCursorOnMap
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
        bcc     @off_map
        lda     cursor_y
        cmp     #$38
        bcc     @off_map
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

@off_map:
        lda     #$00
        sta     cursor_on_map
        rts

; On the map: keeps the tool footprint inside the view, sets tool_size ($C0) and $BC/$BD = pixel/8 - 7; off the map: clamps $BA to $10-$E8 and $BB to $10-$D8
ClampCursor:
        lda     cursor_on_map
        beq     @off_map
        ldy     tool
        ldx     ToolSizes,y
        cpy     #$0C
        bne     @have_width
        ldy     tool0C_variant
        beq     @have_width
        inx
@have_width:
        stx     tool_size
        txa
        asl     a
        asl     a
        asl     a
        sta     tmp0
        lda     #$F0
        sec
        sbc     tmp0
        cmp     cursor_x
        bcs     @x_ok
        lda     #$F0
        sec
        sbc     tmp0
        sta     cursor_x
@x_ok:  lda     #$E0
        sec
        sbc     tmp0
        cmp     cursor_y
        bcs     @y_ok
        lda     #$E0
        sec
        sbc     tmp0
        sta     cursor_y
@y_ok:  lda     cursor_x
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

@off_map:
        lda     cursor_x
        cmp     #$10
        bcs     @x_not_low
        lda     #$10
        sta     cursor_x
        bne     @clamp_y
@x_not_low:
        cmp     #$E9
        bcc     @clamp_y
        lda     #$E8
        sta     cursor_x
@clamp_y:
        lda     cursor_y
        cmp     #$10
        bcs     @y_not_low
        lda     #$10
        sta     cursor_y
        bne     @clamp_y
@y_not_low:
        cmp     #$D9
        bcc     @done
        lda     #$D8
        sta     cursor_y
@done:  rts

; Carry clear if the cursor is on a menu item: top strip ($BB $28-$37) gives $88 = 0-6; left panel ($BB $40-$AF, $BA $10-$2F) gives $B8 = 2 columns by rows
FindMenuItemAtCursor:
        lda     cursor_y
        cmp     #$38
        bcs     @below_top_strip
        cmp     #$28
        bcc     @not_on_menu
        lda     cursor_x
        cmp     #$98
        bcs     @not_on_menu
        cmp     #$10
        bcc     @not_on_menu
        sbc     #$10
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$06
        bne     @check_max
        lda     #$05
@check_max:
        cmp     #$07
        bcc     @store_menu
        lda     #$06
@store_menu:
        sta     menu_number
        clc
        rts

@below_top_strip:
        lda     cursor_x
        cmp     #$30
        bcs     @not_on_menu
        cmp     #$10
        bcc     @not_on_menu
        lda     cursor_y
        cmp     #$B0
        bcs     @not_on_menu
        sec
        sbc     #$40
        bcc     @not_on_menu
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

@not_on_menu:
        sec
        rts

; If the tool is $0D and slot $0527 holds type $0F, sets $0610/$0611 to sim_year + 5
SetPresentYearIfType0F:
        lda     tool
        cmp     #$0D
        bne     @done
        ldx     chosen_slot
        lda     building_slots,x
        cmp     #$0F
        bne     @done
        lda     sim_year
        clc
        adc     #$05
        sta     slot_due_year
        ldx     sim_year+1
        bcc     @no_carry
        inx
@no_carry:
        stx     slot_due_year+1
@done:  rts

; If the tool is $0D, removes slot $0527 from the 4-entry list at $0616 by shifting the rest down and clearing $0619
RemovePlacedPresent:
        lda     tool
        cmp     #$0D
        beq     @is_present_tool
        rts

@is_present_tool:
        ldx     chosen_slot
        lda     #$00
        sta     building_slots,x
@shift_loop:
        inx
        cpx     #$04
        bcs     @clear_last
        lda     building_slots,x
        sta     followup0c_year+1,x
        jmp     @shift_loop

@clear_last:
        lda     #$00
        sta     building_slots+3
        rts

; Sets $34/$35 to the cost of the current tool from ToolCosts (variants for tools $0B/$0C by $C8/$C9; tool $0D by its slot type)
GetToolCost:
        lda     tool
        cmp     #$0B
        bne     @not_tool_0b
        ldx     tool0B_variant
        beq     @check_tool_0d
        lda     #$0E
        bne     @have_index
@not_tool_0b:
        cmp     #$0C
        bne     @check_tool_0d
        ldx     tool0C_variant
        beq     @check_tool_0d
        lda     #$0F
        bne     @have_index
@check_tool_0d:
        cmp     #$0D
        bne     @have_index
        ldy     chosen_slot
        ldx     building_slots,y
        lda     PresentCostIndex,x
@have_index:
        asl     a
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
        bne     @single_tile
        jsr     GetToolTileList
        ldy     #$00
@tile_loop:
        lda     (tool_tiles_ptr),y
        bmi     @have_tile
        ldx     tool
        cpx     #$0B
        bne     @not_tool_0b
        clc
        adc     tool0B_variant
        bne     @have_tile
@not_tool_0b:
        cpx     #$0C
        bne     @have_tile
        ldx     tool0C_variant
        beq     @have_tile
        lda     #$64
@have_tile:
        cmp     #$DF
        beq     @done
        sty     tmp0
        sta     tmp0+1
        lda     (footprint_ptr),y
        tay
        lda     tmp0+1
        sta     (cursor_map_ptr),y
        ldy     tmp0
        iny
        bne     @tile_loop
@done:  jsr     WramWriteDisable
        rts

@single_tile:
        ldy     #$00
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
        sta     border_list_ptr
        lda     BorderListHi,x
        sta     border_list_ptr+1
        ldy     #$00
@border_loop:
        lda     (border_list_ptr),y
        cmp     #$80
        beq     @done
        jsr     GetBorderTilePtr
        bcs     @next_border_tile
        sty     border_list_index
        jsr     ReconnectLineTile
        ldy     border_list_index
@next_border_tile:
        iny
        bne     @border_loop
@done:  jsr     WramWriteDisable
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
        sta     border_tile_x
        cmp     #$4C
        bcs     @off_map
        lda     (border_list_ptr),y
        clc
        adc     cursor_map_y
        sta     border_tile_y
        cmp     #$4C
        bcs     @off_map
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     border_tile_x
        sta     reconnect_tile_ptr
        txa
        adc     #$00
        sta     reconnect_tile_ptr+1
        lda     reconnect_tile_ptr
        clc
        adc     #$00
        sta     reconnect_tile_ptr
        lda     reconnect_tile_ptr+1
        adc     #$60
        sta     reconnect_tile_ptr+1
        cmp     #$60
        bcc     @off_map
        cmp     #$76
        bcc     @on_map
        bne     @off_map
        lda     reconnect_tile_ptr
        cmp     #$90
        bcs     @off_map
@on_map:clc
        rts

@off_map:
        sec
        rts

; If the tile at ($D2) is a road ($91-$9B), rail ($9C-$A6) or wire ($A7-$B1) piece, rewrites it with the piece that matches its neighbours
ReconnectLineTile:
        ldy     #$00
        sty     neighbour_mask
        lda     (reconnect_tile_ptr),y
        cmp     #$91
        bcc     @not_line
        cmp     #$B2
        bcc     @is_line
@not_line:
        rts

@is_line:
        cmp     #$9C
        bcs     @not_road
        jsr     GetRoadNeighbours
        jsr     ClipNeighbourMask
        ldx     neighbour_mask
        lda     NeighbourMaskPiece,x
        clc
        adc     #$91
        ldy     #$00
        sta     (reconnect_tile_ptr),y
        rts

@not_road:
        cmp     #$A7
        bcs     @wire
        jsr     GetRailNeighbours
        jsr     ClipNeighbourMask
        ldx     neighbour_mask
        lda     NeighbourMaskPiece,x
        clc
        adc     #$9C
        ldy     #$00
        sta     (reconnect_tile_ptr),y
        rts

@wire:  jsr     GetWireNeighbours
        jsr     ClipNeighbourMask
        ldx     neighbour_mask
        lda     NeighbourMaskPiece,x
        clc
        adc     #$A7
        ldy     #$00
        sta     (reconnect_tile_ptr),y
        rts

; Piece number (0-10) for each 4-bit neighbour mask (up, down, left, right)
NeighbourMaskPiece:
        .byte   $00,$00,$00,$00,$01,$02,$03,$08
        .byte   $01,$04,$05,$09,$01,$06,$07,$0A
; Clears neighbour bits in $D5 that point off the map edge, using $0511/$0512
ClipNeighbourMask:
        lda     neighbour_mask
        ldx     border_tile_x
        beq     @left_edge
        cpx     #$4B
        beq     @right_edge
        bcs     @left_edge
        bcc     @check_y
@right_edge:
        and     #$0E
        jmp     @check_y

@left_edge:
        and     #$0D
@check_y:
        ldx     border_tile_y
        bne     @not_top
        and     #$07
@not_top:
        cpx     #$4B
        bcc     @store
        and     #$0B
@store: sta     neighbour_mask
        rts

; $D5 = mask of neighbours of ($D2) that join a road: road tiles, or crossings $B7-$B9/$BA/$E0/$E1 in the right direction
GetRoadNeighbours:
        jsr     ReadTileAbove
        jsr     IsRoadTile
        bcs     @store_up
        cmp     #$B8
        beq     @up_crossing
        cmp     #$B9
        beq     @up_crossing
        cmp     #$E1
        beq     @up_crossing
        clc
        bcc     @store_up
@up_crossing:
        sec
@store_up:
        rol     neighbour_mask
        jsr     ReadTileBelow
        jsr     IsRoadTile
        bcs     @store_down
        cmp     #$B8
        beq     @down_crossing
        cmp     #$B9
        beq     @down_crossing
        cmp     #$E1
        beq     @down_crossing
        clc
        bcc     @store_down
@down_crossing:
        sec
@store_down:
        rol     neighbour_mask
        jsr     ReadTileLeft
        jsr     IsRoadTile
        bcs     @store_left
        cmp     #$B7
        beq     @left_crossing
        cmp     #$BA
        beq     @left_crossing
        cmp     #$E0
        beq     @left_crossing
        clc
        bcc     @store_left
@left_crossing:
        sec
@store_left:
        rol     neighbour_mask
        jsr     ReadTileRight
        jsr     IsRoadTile
        bcs     @store_right
        cmp     #$B7
        beq     @right_crossing
        cmp     #$BA
        beq     @right_crossing
        cmp     #$E0
        beq     @right_crossing
        clc
        bcc     @store_right
@right_crossing:
        sec
@store_right:
        rol     neighbour_mask
        rts

; $D5 = mask of neighbours of ($D2) that join a rail (IsRailLink, or crossings $B7/$B8/$BB/$BC/$E2/$E3 in the right direction)
GetRailNeighbours:
        lda     reconnect_tile_ptr
        sta     tmp6
        lda     reconnect_tile_ptr+1
        sta     tmp6+1
        jsr     ReadTileAbove
        jsr     IsRailLink
        bcs     @store_up
        cmp     #$B7
        beq     @up_crossing
        cmp     #$BB
        beq     @up_crossing
        cmp     #$E3
        beq     @up_crossing
        clc
        bcc     @store_up
@up_crossing:
        sec
@store_up:
        rol     neighbour_mask
        lda     reconnect_tile_ptr
        sta     tmp6
        lda     reconnect_tile_ptr+1
        sta     tmp6+1
        jsr     ReadTileBelow
        jsr     IsRailLink
        bcs     @store_down
        cmp     #$B7
        beq     @down_crossing
        cmp     #$BB
        beq     @down_crossing
        cmp     #$E3
        beq     @down_crossing
        clc
        bcc     @store_down
@down_crossing:
        sec
@store_down:
        rol     neighbour_mask
        lda     reconnect_tile_ptr
        sta     tmp6
        lda     reconnect_tile_ptr+1
        sta     tmp6+1
        jsr     ReadTileLeft
        jsr     IsRailLink
        bcs     @store_left
        cmp     #$B8
        beq     @left_crossing
        cmp     #$BC
        beq     @left_crossing
        cmp     #$E2
        beq     @left_crossing
        clc
        bcc     @store_left
@left_crossing:
        sec
@store_left:
        rol     neighbour_mask
        lda     reconnect_tile_ptr
        sta     tmp6
        lda     reconnect_tile_ptr+1
        sta     tmp6+1
        jsr     ReadTileRight
        jsr     IsRailLink
        bcs     @store_right
        cmp     #$B8
        beq     @right_crossing
        cmp     #$BC
        beq     @right_crossing
        cmp     #$E2
        beq     @right_crossing
        clc
        bcc     @store_right
@right_crossing:
        sec
@store_right:
        rol     neighbour_mask
        rts

; $D5 = mask of neighbours of ($D2) that join a wire (IsWireLink, or crossings $B9-$BC/$E4/$E5 in the right direction)
GetWireNeighbours:
        jsr     ReadTileAbove
        jsr     IsWireLink
        bcs     @store_up
        cmp     #$BA
        beq     @up_crossing
        cmp     #$BC
        beq     @up_crossing
        cmp     #$E5
        beq     @up_crossing
        clc
        bcc     @store_up
@up_crossing:
        sec
@store_up:
        rol     neighbour_mask
        jsr     ReadTileBelow
        jsr     IsWireLink
        bcs     @store_down
        cmp     #$BA
        beq     @down_crossing
        cmp     #$BC
        beq     @down_crossing
        cmp     #$E5
        beq     @down_crossing
        clc
        bcc     @store_down
@down_crossing:
        sec
@store_down:
        rol     neighbour_mask
        jsr     ReadTileLeft
        jsr     IsWireLink
        bcs     @store_left
        cmp     #$B9
        beq     @left_crossing
        cmp     #$BB
        beq     @left_crossing
        cmp     #$E4
        beq     @left_crossing
        clc
        bcc     @store_left
@left_crossing:
        sec
@store_left:
        rol     neighbour_mask
        jsr     ReadTileRight
        jsr     IsWireLink
        bcs     @store_right
        cmp     #$B9
        beq     @right_crossing
        cmp     #$BB
        beq     @right_crossing
        cmp     #$E4
        beq     @right_crossing
        clc
        bcc     @store_right
@right_crossing:
        sec
@store_right:
        rol     neighbour_mask
        rts

; A = tile one row above ($D2), or $FF above the top row; also moves tmp6 up a page for IsRailLink
ReadTileAbove:
        dec     tmp6+1
        dec     reconnect_tile_ptr+1
        lda     reconnect_tile_ptr+1
        cmp     #$60
        bcc     @in_first_page
@read_above:
        ldy     #$B4
        lda     (reconnect_tile_ptr),y
        inc     reconnect_tile_ptr+1
        rts

@in_first_page:
        lda     reconnect_tile_ptr
        cmp     #$4C
        bcs     @read_above
        lda     #$FF
        inc     reconnect_tile_ptr+1
        rts

; A = tile left of ($D2), or $FF at the start of the map
ReadTileLeft:
        dec     tmp6+1
        dec     reconnect_tile_ptr+1
        lda     reconnect_tile_ptr+1
        cmp     #$60
        bcc     @in_first_page
@read_left:
        ldy     #$FF
        lda     (reconnect_tile_ptr),y
        inc     reconnect_tile_ptr+1
        rts

@in_first_page:
        lda     reconnect_tile_ptr
        bne     @read_left
        lda     #$FF
        inc     reconnect_tile_ptr+1
        rts

; A = tile right of ($D2)
ReadTileRight:
        ldy     #$01
        lda     (reconnect_tile_ptr),y
        rts

; A = tile one row ($4C) below ($D2)
ReadTileBelow:
        ldy     #$4C
        lda     (reconnect_tile_ptr),y
        rts

; Carry set if A is $91-$9B
IsRoadTile:
        cmp     #$91
        bcc     @not_road
        cmp     #$9C
        bcs     @not_road
        sec
        rts

@not_road:
        clc
        rts

; Carry set if A is $9C-$A6, $7D, or a part tile $80-$87 of a structure whose origin is $7D
IsRailLink:
        cmp     #$7D
        beq     @is_link
        cmp     #$88
        bcc     @check_part
        cmp     #$9C
        bcc     @not_link
        cmp     #$A7
        bcs     @not_link
@is_link:
        sec
        rts

@not_link:
        clc
        rts

@check_part:
        cmp     #$80
        bcc     @not_link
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
        bne     @not_rail_origin
        pla
        sec
        rts

@not_rail_origin:
        pla
        clc
        rts

; 8 words: how far back from part tile $80-$87 its structure's origin tile is
PartOriginOffsetWords:
        .byte   $4C,$00,$4D,$00,$01,$00,$98,$00
        .byte   $99,$00,$9A,$00,$4E,$00,$02,$00
; Carry set if A is below $90 or $A7-$B1. Zones and buildings ($00-$8F) and power lines ($A7-$B1)
IsWireLink:
        cmp     #$90
        bcc     @is_link
        cmp     #$A7
        bcc     @not_link
        cmp     #$B2
        bcs     @not_link
@is_link:
        sec
        rts

@not_link:
        clc
        rts

; Finds the structure under the cursor, checks it with ChooseClearTile, then fills its whole footprint with $CB; carry set if refused
BulldozeAtCursor:
        jsr     CalcCursorMapPtr
        jsr     FindStructureAtCursor
        jsr     ChooseClearTile
        bcs     @done
        jsr     GetStructureFootprint
        jsr     WramWriteEnable
        ldy     #$00
@fill_loop:
        sty     tmp0
        lda     (footprint_ptr),y
        cmp     #$80
        beq     @filled
        tay
        lda     structure_tile
        sta     (cursor_map_ptr),y
        ldy     tmp0
        iny
        bne     @fill_loop
@filled:jsr     WramWriteDisable
        clc
@done:  rts

; Follows a part tile ($80-$8E) back to its origin; sets $CB = origin tile, $CC = size 1-4, $CE/$CF = part offset, $34/$35 = size squared
FindStructureAtCursor:
        lda     #$00
        sta     structure_part_x
        sta     structure_part_y
        ldy     #$00
        lda     (cursor_map_ptr),y
        bpl     @have_origin
        cmp     #$90
        bcs     @have_origin
        sec
        sbc     #$80
        tax
        lda     PartOffsetX,x
        sta     structure_part_x
        lda     PartOffsetY,x
        sta     structure_part_y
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
@have_origin:
        ldx     #$01
        sta     structure_tile
        and     #$FF
        bmi     @have_size
        inx
        cmp     #$52
        bcc     @have_size
        inx
        cmp     #$64
        bcc     @have_size
        inx
        cmp     #$70
        bcc     @have_size
        dex
@have_size:
        stx     structure_size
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
        beq     @not_free_mode
        ldx     #$90
        bne     @pay
@not_free_mode:
        ldx     #$E7
        lda     structure_size
        cmp     #$02
        bcs     @pay
        lda     structure_tile
        cmp     #$B5
        beq     @refuse
        cmp     #$B6
        beq     @refuse
        cmp     #$E6
        beq     @refuse
        cmp     #$ED
        bcc     @check_clear
        cmp     #$FD
        bcc     @refuse
@check_clear:
        cmp     #$FE
        beq     @already_clear
        cmp     #$90
        beq     @already_clear
        cmp     #$BD
        beq     @already_clear
        ldx     #$90
        cmp     #$E0
        bcc     @pay
        cmp     #$E7
        bcc     @use_tile_bd
        cmp     #$EB
        bcc     @pay
        cmp     #$ED
        bcs     @refuse
@use_tile_bd:
        ldx     #$BD
@pay:   stx     structure_tile
        farcall SpendFunds, $F7, $F3
        bcs     @refuse
        rts

@refuse:lda     #$00
        sta     bulldoze_refusal
        sec
        rts

@already_clear:
        lda     #$FF
        sta     bulldoze_refusal
        sec
        rts

; Sets redraw_rect_next ($5D-$61) to the area around structure size $CC (offset $CE/$CF) plus one tile, then swaps it in
QueueRedrawAroundStructure:
        lda     structure_size
        sta     tmp0
        bne     QueueRedrawAroundSize
; Same for the current tool's footprint ($C0)
QueueRedrawAroundTool:
        lda     #$00
        sta     structure_part_x
        sta     structure_part_y
        lda     tool_size
        sta     tmp0
; shared tail: tmp0 = size, $CE/$CF = offset; sets redraw_rect_next to that square plus one tile, clipped to the map, then SwapRedrawRect
QueueRedrawAroundSize:
        lda     view_x
        clc
        adc     cursor_tile_x
        sec
        sbc     structure_part_x
        sbc     #$01
        tax
        bpl     @left_ok
        ldx     #$00
@left_ok:
        stx     redraw_rect_next+1
        sec
        adc     tmp0
        cmp     #$4C
        bcc     @right_ok
        lda     #$4B
@right_ok:
        sta     redraw_rect_next+2
        lda     view_y
        clc
        adc     cursor_tile_y
        sec
        sbc     #$01
        sbc     structure_part_y
        tax
        bpl     @top_ok
        ldx     #$00
@top_ok:stx     redraw_rect_next+3
        sec
        adc     tmp0
        cmp     #$4C
        bcc     @bottom_ok
        lda     #$4B
@bottom_ok:
        sta     redraw_rect_next+4
        lda     #$FF
        sta     redraw_rect_next
        sta     tool_redraw_pending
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
        bne     @not_present_tool
        ldx     chosen_slot
        lda     building_slots,x
        clc
        adc     tool
        tax
        bne     @have_index
@not_present_tool:
        dex
        cpx     #$0C
        cpx     #$03
        bne     @not_park
        jsr     MaybeAltParkList
@not_park:
        cpx     #$0B
        bne     @have_index
        lda     tool0C_variant
        beq     @have_index
        ldx     #$0D
@have_index:
        lda     ToolTileListLo,x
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
        bcs     @keep
        pla
        ldx     #$0C
        rts

@keep:  pla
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
        beq     @tile_60
        cmp     #$61
        beq     @tile_61
        cmp     #$71
        beq     @tile_71
        cmp     #$72
        beq     @tile_72
        cmp     #$63
        bne     @not_63
        jmp     @tile_63

@not_63:cmp     #$41
        bcc     @not_animated
        cmp     #$49
        bcc     @tiles_41_48
@not_animated:
        clc
        rts

@tiles_41_48:
        sec
        sbc     #$41
        asl     a
        tay
        lda     AnimTileHandlers,y
        sta     tmp0
        iny
        lda     AnimTileHandlers,y
        sta     tmp0+1
        jmp     (tmp0)

@tile_60:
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
        lda     AnimTiles60,x
        sta     tile_exram
        inx
        lda     AnimTiles60,x
        sta     tile_chr
        sec
        rts

@tile_61:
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
        lda     AnimTiles61,x
        sta     tile_exram
        inx
        lda     AnimTiles61,x
        sta     tile_chr
        sec
        rts

@tile_71:
        lda     anim_frame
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

@tile_72:
        lda     anim_frame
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

@tile_63:
        pha
        lda     stadium_animating
        bne     @tile_63_on
        pla
        clc
        rts

@tile_63_on:
        pla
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
; tile $41: $6D/$6C from AnimTiles41 by part X and anim_frame & 3; carry set
AnimHandler41:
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
        lda     AnimTiles41,x
        sta     tile_exram
        inx
        lda     AnimTiles41,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames, 2 bytes each ($6D, $6C)
AnimTiles41:
        .byte   $87,$00,$87,$20,$87,$40,$87,$60
        .byte   $47,$10,$47,$30,$47,$50,$47,$70
        .byte   $87,$11,$87,$31,$87,$51,$87,$71
        .byte   $47,$A1,$47,$A1,$47,$A1,$47,$A1
; tile $42, same pattern with AnimTiles42
AnimHandler42:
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
        lda     AnimTiles42,x
        sta     tile_exram
        inx
        lda     AnimTiles42,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles42:
        .byte   $47,$02,$47,$22,$47,$42,$47,$62
        .byte   $47,$12,$47,$32,$47,$52,$47,$72
        .byte   $87,$13,$87,$33,$87,$53,$87,$73
        .byte   $47,$03,$47,$23,$47,$43,$47,$63
; tile $43, same pattern with AnimTiles43
AnimHandler43:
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
        lda     AnimTiles43,x
        sta     tile_exram
        inx
        lda     AnimTiles43,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles43:
        .byte   $87,$A4,$87,$A4,$87,$A4,$87,$A4
        .byte   $87,$B4,$87,$B4,$87,$B4,$87,$B4
        .byte   $47,$15,$47,$35,$47,$55,$47,$75
        .byte   $47,$05,$47,$25,$47,$45,$47,$65
; tile $44, same pattern with AnimTiles44
AnimHandler44:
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
        lda     AnimTiles44,x
        sta     tile_exram
        inx
        lda     AnimTiles44,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles44:
        .byte   $47,$06,$47,$26,$47,$46,$47,$66
        .byte   $87,$B6,$87,$B6,$87,$B6,$87,$B6
        .byte   $87,$B7,$87,$B7,$87,$B7,$87,$B7
        .byte   $47,$07,$47,$27,$47,$47,$47,$67
; tile $45, same pattern with AnimTiles45
AnimHandler45:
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
        lda     AnimTiles45,x
        sta     tile_exram
        inx
        lda     AnimTiles45,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles45:
        .byte   $47,$08,$47,$28,$47,$48,$47,$68
        .byte   $47,$18,$47,$38,$47,$58,$47,$78
        .byte   $47,$19,$47,$39,$47,$59,$47,$79
        .byte   $47,$C1,$47,$C1,$47,$C1,$47,$C1
; tile $46, same pattern with AnimTiles46
AnimHandler46:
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
        lda     AnimTiles46,x
        sta     tile_exram
        inx
        lda     AnimTiles46,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles46:
        .byte   $47,$0A,$47,$C2,$47,$C2,$47,$C2
        .byte   $47,$D2,$47,$D2,$47,$5A,$47,$7A
        .byte   $47,$D3,$47,$D3,$47,$5B,$47,$7B
        .byte   $47,$C3,$47,$2B,$47,$C3,$47,$C3
; tile $47, same pattern with AnimTiles47
AnimHandler47:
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
        lda     AnimTiles47,x
        sta     tile_exram
        inx
        lda     AnimTiles47,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles47:
        .byte   $47,$C4,$47,$C4,$47,$C4,$47,$C4
        .byte   $47,$D4,$47,$D4,$47,$D4,$47,$D4
        .byte   $47,$D5,$47,$D5,$47,$D5,$47,$D5
        .byte   $47,$0D,$47,$2D,$47,$4D,$47,$6D
; tile $48, same pattern with AnimTiles48
AnimHandler48:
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
        lda     AnimTiles48,x
        sta     tile_exram
        inx
        lda     AnimTiles48,x
        sta     tile_chr
        sec
        rts

; 4 parts x 4 frames
AnimTiles48:
        .byte   $47,$0E,$47,$2E,$47,$C6,$47,$C6
        .byte   $47,$1E,$47,$3E,$47,$D6,$47,$D6
        .byte   $87,$1F,$87,$3F,$87,$5F,$87,$7F
        .byte   $47,$0F,$47,$2F,$47,$4F,$47,$6F
; A = map tile: sets $0533 (0 none, 2 road/traffic, 4 tiles $BE-$CD, 8 tiles $B3/$E6) and $0534 (index within the group); returns A unchanged
ClassifyAnimatedTile:
        tay
        cmp     #$91
        bcc     @not_animated
        cmp     #$9C
        bcc     @road
        cmp     #$B3
        beq     @tile_b3
        cmp     #$B7
        bcc     @not_animated
        cmp     #$BB
        bcc     @crossing_b7
        cmp     #$BE
        bcc     @not_animated
        cmp     #$CE
        bcc     @tiles_be
        cmp     #$E0
        bcc     @not_animated
        cmp     #$E2
        bcc     @crossing_e0
        cmp     #$E6
        beq     @tile_e6
@not_animated:
        lda     #$00
        sta     anim_group
        tya
        rts

@road:  tya
        sec
        sbc     #$91
        sta     anim_index
        lda     #$02
        sta     anim_group
        tya
        rts

@crossing_e0:
        tya
        sec
        sbc     #$D1
        sta     anim_index
        lda     #$02
        sta     anim_group
        tya
        rts

@crossing_b7:
        tya
        sec
        sbc     #$AC
        sta     anim_index
        lda     #$02
        sta     anim_group
        tya
        rts

@tile_b3:
        lda     #$00
        sta     anim_index
        lda     #$08
        sta     anim_group
        tya
        rts

@tile_e6:
        lda     #$01
        sta     anim_index
        lda     #$08
        sta     anim_group
        tya
        rts

@tiles_be:
        sec
        sbc     #$BE
        sta     anim_index
        lda     #$04
        sta     anim_group
        tya
        rts

; Replaces $6C/$6D by the frame for $0533/$0534 and anim_frame; group 1 (buildings, set by bank $0C) shows $87/$02 on odd frames over part 0 of an unpowered building
ApplyTileAnimation:
        lda     anim_group
        bne     @animated
        rts

@animated:
        lsr     a
        bcs     @group_1
        lsr     a
        bcs     AnimateRoadTile
        lsr     a
        bcs     AnimateTileBE
        lsr     a
        jmp     AnimateTileB3

@group_1:
        lda     anim_frame
        and     #$01
        beq     ApplyTileAnimationDone
        jsr     IsTileUnpowered
        bcc     ApplyTileAnimationDone
        ldx     anim_index
        cpx     #$00
        bne     ApplyTileAnimationDone
        lda     #$87
        sta     tile_chr
        lda     #$02
        sta     tile_exram
        rts

; Nothing refers to this code
UnusedB07D:
        lda     tile_exram
        and     #$0F
        bne     UnusedB07DSetEF
        lda     tile_chr
        cmp     #$CE
        bcc     @use_table_ab
        cmp     #$D0
        bcc     UnusedB07DSetCD
        cmp     #$DE
        bcs     UnusedB07DSetCD
@use_table_ab:
        lda     UnusedB07DTableA,x
        sta     tile_exram
        lda     UnusedB07DTableB,x
        sta     tile_chr
; rts shared by ApplyTileAnimation's group-1 path and UnusedB07D
ApplyTileAnimationDone:
        rts

; part of UnusedB07D: $6D/$6C from UnusedB07DTableC/D,X
UnusedB07DSetCD:
        lda     UnusedB07DTableC,x
        sta     tile_exram
        lda     UnusedB07DTableD,x
        sta     tile_chr
        rts

; part of UnusedB07D: $6D/$6C from UnusedB07DTableE/F,X
UnusedB07DSetEF:
        lda     UnusedB07DTableE,x
        sta     tile_exram
        lda     UnusedB07DTableF,x
        sta     tile_chr
        rts

; anim group 2 (roads, crossings): if ReadMap7962Level gives carry, $6D/$6C from RoadAnimTiles by index, level and anim_frame & 3
AnimateRoadTile:
        jsr     ReadMap7962Level
        bcc     @level_low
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
@level_low:
        rts

; anim group 4 (tiles $BE-$CD): $6D/$6C from AnimTilesBE by index and anim_frame & 1
AnimateTileBE:
        lda     anim_frame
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

; anim group 8 (tiles $B3, $E6): $6D/$6C from AnimTilesB3; index 0 ($B3) offsets the frame by tile_x xor tile_y
AnimateTileB3:
        lda     anim_frame
        and     #$03
        asl     a
        sta     tmp0
        lda     anim_index
        asl     a
        asl     a
        asl     a
        pha
        lda     anim_index
        bne     @have_frame
        lda     tile_x
        eor     tile_y
        asl     a
        clc
        adc     tmp0
        and     #$06
        sta     tmp0
@have_frame:
        pla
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
        bne     @powered
        lda     tile_ptr
        sta     tmp0
        lda     tile_ptr+1
        sec
        sbc     #$60
        sta     tmp0+1
        ldy     #$03
@shift_loop:
        lsr     tmp0+1
        ror     tmp0
        ror     a
        dey
        bne     @shift_loop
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
        beq     @unpowered
@powered:
        clc
        rts

@unpowered:
        sec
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
        bcc     @high_nibble
        inx
@high_nibble:
        clc
        adc     tmp0
        sta     tmp0
        bcc     @no_carry
        iny
@no_carry:
        clc
        adc     #$62
        sta     tmp0
        tya
        adc     #$79
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        and     NibbleMasks,x
        cpx     #$01
        beq     @have_level
        lsr     a
        lsr     a
        lsr     a
        lsr     a
@have_level:
        ldx     #$00
        cmp     #$05
        bcc     @below_5
        cmp     #$0B
        bcc     @return_band
        inx
@return_band:
        txa
        sec
        rts

@below_5:
        rts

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

; $AC = $FF. Asks for the tool icons to be recoloured (RecolorToolbar)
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

; Same with $82. $83 (open menu) and $82 (closed) keep palette 2 and switch the icon's CHR page from 3 to 2, so the open menu's icon looks different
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
        bcc     @have_col
        sbc     #$20
@have_col:
        sta     tmp0
        lda     #$20
        sec
        sbc     tmp0
        cmp     tmp6
        beq     @no_split
        bcs     @no_split
        sta     tmp2
        lda     tmp6
        sec
        sbc     tmp2
        sta     tmp2+1
        bne     @have_runs
@no_split:
        lda     tmp6
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@have_runs:
        lda     scroll_y
        lsr     a
        clc
        adc     tmp4+1
        cmp     #$1E
        bcc     @have_row
        sbc     #$1E
@have_row:
        sta     tmp0+1
        cmp     #$1D
        bne     @not_last_row
        lda     #$01
        sta     tmp4
        sta     tmp4+1
        bne     @calc_addr
@not_last_row:
        lda     #$02
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@calc_addr:
        lda     tmp0+1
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
@row_loop:
        lda     tmp2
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
@byte_loop:
        lda     MenuIconExram82,y
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     @byte_loop
        lda     tmp6+1
        beq     @row_done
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
        beq     @byte_loop
@row_done:
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        bne     @row_loop
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     tmp0
        and     #$1F
        sta     tmp0
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp4+1
        beq     @row_loop
@done:  stx     ram_queue_write
        rts

; Same with MenuIconExram83
QueueMenuIconExram83:
        ldx     ram_queue_write
        ldy     menu_number
@row_loop:
        lda     tmp2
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
@byte_loop:
        lda     MenuIconExram83,y
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     @byte_loop
        lda     tmp6+1
        beq     @row_done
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
        beq     @byte_loop
@row_done:
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        bne     @row_loop
        lda     tmp4+1
        beq     @done
        sta     tmp4
        lda     tmp0
        and     #$1F
        sta     tmp0
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp4+1
        beq     @row_loop
@done:  stx     ram_queue_write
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
; BuildDemandColumn (bank $0C): tile offset of the top cell for a positive demand, by value-8 (0-5)
DemandBarOuterUp:
        .byte   $0B,$17,$03,$02,$01,$00
; Tile offset of the cell just above the label, by value (0-8)
DemandBarInnerUp:
        .byte   $0B,$17,$16,$15,$14,$13,$12,$11
        .byte   $10
; Tile offset of the cell just below the label, by -value (0-8)
DemandBarInnerDown:
        .byte   $0B,$1E,$1D,$1C,$1B,$1A,$19,$18
        .byte   $10
; Tile offset of the bottom cell, by -value-8 (0-5)
DemandBarOuterDown:
        .byte   $0F,$09,$08,$07,$06,$05
; The 7x21 left panel's tiles, column by column (QueueLeftPanelTiles, bank $0C)
LeftPanelTiles:
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$D0,$D3,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D5,$D1,$24,$34,$28,$38,$2C
        .byte   $3C,$40,$50,$44,$54,$48,$58,$4C
        .byte   $5C,$0B,$0B,$80,$0B,$0F,$D6,$D1
        .byte   $25,$35,$29,$39,$2D,$3D,$41,$51
        .byte   $45,$55,$49,$59,$4D,$5D,$0B,$0B
        .byte   $81,$0B,$0F,$D6,$D1,$26,$36,$2A
        .byte   $3A,$2E,$3E,$42,$52,$46,$56,$4A
        .byte   $5A,$4E,$5E,$0B,$0B,$82,$0B,$0F
        .byte   $D6,$D1,$27,$37,$2B,$3B,$2F,$3F
        .byte   $43,$53,$47,$57,$4B,$5B,$4F,$5F
        .byte   $0A,$0C,$7F,$0C,$0E,$D6,$D2,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D7
; Its ExRAM bytes (CHR page and palette), in the same order
LeftPanelExram:
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$82,$82,$82,$82,$C2
        .byte   $C2,$02,$02,$02,$02,$82,$82,$02
        .byte   $02,$99,$99,$82,$99,$99,$01,$01
        .byte   $82,$82,$82,$82,$C2,$C2,$02,$02
        .byte   $02,$02,$82,$82,$02,$02,$19,$19
        .byte   $02,$19,$19,$01,$01,$82,$82,$02
        .byte   $02,$82,$82,$82,$82,$82,$82,$82
        .byte   $82,$02,$02,$99,$99,$82,$99,$99
        .byte   $01,$01,$82,$82,$02,$02,$82,$82
        .byte   $82,$82,$82,$82,$82,$82,$02,$02
        .byte   $99,$99,$82,$99,$99,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01
; LookupTileGfx (bank $0C): low byte of each map tile's graphics list; 0 for tiles that have none
TileGfxPtrLo:
        .byte   $82,$9A,$A2,$AA,$B2,$BA,$C2,$CA
        .byte   $D2,$DA,$E2,$EA,$F2,$FA,$02,$0A
        .byte   $12,$1A,$22,$2A,$32,$3A,$42,$4A
        .byte   $52,$8A,$92,$00,$00,$00,$00,$00
        .byte   $5A,$62,$6A,$72,$7A,$82,$8A,$92
        .byte   $9A,$A2,$AA,$B2,$BA,$C2,$CA,$D2
        .byte   $DA,$E2,$EA,$F2,$FA,$02,$0A,$12
        .byte   $1A,$00,$00,$00,$00,$00,$00,$00
        .byte   $22,$2A,$32,$3A,$42,$4A,$52,$5A
        .byte   $62,$00,$00,$00,$00,$00,$00,$00
        .byte   $6A,$72,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $7A,$8C,$9E,$B0,$C2,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $E2,$00,$00,$F4,$06,$18,$2A,$3C
        .byte   $4E,$60,$72,$84,$96,$A8,$BA,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $CC,$CE,$D0,$D2,$D4,$D6,$D8,$DA
        .byte   $DC,$DE,$E0,$E2,$E4,$E6,$E8,$EA
        .byte   $EC,$EE,$F0,$F2,$F4,$F6,$F8,$FA
        .byte   $FC,$FE,$00,$02,$04,$06,$08,$0A
        .byte   $0C,$0E,$10,$12,$14,$18,$16,$1A
        .byte   $1C,$1E,$20,$22,$24,$26,$28,$2A
        .byte   $2C,$2E,$30,$32,$34,$36,$38,$3A
        .byte   $3C,$3E,$40,$42,$44,$46,$48,$4A
        .byte   $4C,$4E,$50,$52,$54,$56,$58,$5A
        .byte   $5C,$5E,$60,$62,$64,$66,$68,$6A
        .byte   $6C,$6E,$70,$72,$74,$76,$78,$7A
        .byte   $7C,$7E,$80,$82,$84,$86,$88,$8A
        .byte   $8C,$8E,$90,$92,$94,$96,$98,$9A
        .byte   $9C,$9E,$A0,$A2,$A4,$00,$26
; High bytes
TileGfxPtrHi:
        .byte   $BA,$BA,$BA,$BA,$BA,$BA,$BA,$BA
        .byte   $BA,$BA,$BA,$BA,$BA,$BA,$BB,$BB
        .byte   $BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB
        .byte   $BB,$BA,$BA,$00,$00,$00,$00,$00
        .byte   $BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB
        .byte   $BB,$BB,$BB,$BB,$BB,$BB,$BB,$BB
        .byte   $BB,$BB,$BB,$BB,$BB,$BC,$BC,$BC
        .byte   $BC,$00,$00,$00,$00,$00,$00,$00
        .byte   $BC,$BC,$BC,$BC,$BC,$BC,$BC,$BC
        .byte   $BC,$00,$00,$00,$00,$00,$00,$00
        .byte   $BC,$BC,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $BC,$BC,$BC,$BC,$BC,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $BC,$00,$00,$BC,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$00,$BE
; Per map tile, one pair per part: ExRAM byte (CHR page, palette), then CHR tile
TileGfxLists:
        .byte   $80,$00,$80,$10,$80,$11,$80,$01
        .byte   $80,$04,$80,$14,$80,$15,$80,$05
        .byte   $80,$02,$C0,$12,$C0,$13,$80,$03
        .byte   $80,$06,$80,$16,$80,$17,$80,$07
        .byte   $80,$08,$80,$18,$80,$19,$80,$09
        .byte   $80,$0A,$80,$1A,$80,$1B,$80,$0B
        .byte   $80,$0C,$80,$1C,$80,$1D,$80,$0D
        .byte   $40,$0E,$80,$1E,$80,$1F,$80,$0F
        .byte   $40,$20,$80,$30,$80,$31,$80,$21
        .byte   $40,$22,$80,$32,$80,$33,$80,$23
        .byte   $40,$24,$80,$34,$80,$35,$80,$25
        .byte   $40,$26,$80,$36,$80,$37,$80,$27
        .byte   $40,$28,$80,$38,$80,$39,$80,$29
        .byte   $40,$2A,$80,$3A,$80,$3B,$80,$2B
        .byte   $40,$2C,$80,$3C,$80,$3D,$80,$2D
        .byte   $80,$2E,$80,$3E,$80,$3F,$80,$2F
        .byte   $80,$40,$80,$50,$80,$51,$80,$41
        .byte   $80,$42,$80,$52,$80,$53,$80,$43
        .byte   $80,$44,$80,$54,$80,$55,$80,$45
        .byte   $80,$46,$80,$56,$80,$57,$80,$47
        .byte   $80,$48,$80,$58,$80,$59,$80,$49
        .byte   $80,$4A,$80,$5A,$80,$5B,$80,$4B
        .byte   $80,$4C,$80,$5C,$80,$5D,$80,$4D
        .byte   $87,$A8,$87,$B8,$87,$B9,$87,$A9
        .byte   $87,$C8,$87,$D8,$87,$D9,$87,$C9
        .byte   $81,$6C,$81,$7C,$81,$7D,$81,$6D
        .byte   $81,$6E,$81,$7E,$81,$7F,$81,$6F
        .byte   $00,$4E,$00,$5E,$00,$5F,$00,$4F
        .byte   $00,$60,$00,$70,$00,$71,$00,$61
        .byte   $00,$62,$00,$72,$00,$73,$00,$63
        .byte   $00,$64,$00,$74,$00,$75,$00,$65
        .byte   $00,$66,$00,$76,$80,$77,$00,$67
        .byte   $00,$68,$80,$78,$80,$79,$00,$69
        .byte   $00,$6A,$00,$7A,$00,$7B,$00,$6B
        .byte   $00,$6C,$40,$7C,$40,$7D,$00,$6D
        .byte   $00,$6E,$80,$7E,$80,$7F,$00,$6F
        .byte   $00,$80,$00,$90,$80,$91,$00,$81
        .byte   $00,$82,$40,$92,$80,$93,$00,$83
        .byte   $00,$84,$00,$94,$00,$95,$00,$85
        .byte   $00,$86,$00,$96,$00,$97,$00,$87
        .byte   $00,$88,$00,$98,$00,$99,$00,$89
        .byte   $00,$8A,$80,$9A,$80,$9B,$00,$8B
        .byte   $00,$8C,$80,$9C,$80,$9D,$00,$8D
        .byte   $00,$8E,$00,$9E,$00,$9F,$00,$8F
        .byte   $00,$A0,$00,$B0,$00,$B1,$00,$A1
        .byte   $00,$A2,$80,$B2,$80,$B3,$00,$A3
        .byte   $00,$A4,$80,$B4,$80,$B5,$00,$A5
        .byte   $00,$A6,$80,$B6,$80,$B7,$00,$A7
        .byte   $07,$AA,$07,$BA,$07,$BB,$07,$AB
        .byte   $07,$CA,$07,$DA,$07,$DB,$07,$CB
        .byte   $07,$88,$07,$98,$07,$99,$07,$89
        .byte   $07,$8A,$07,$9A,$07,$9B,$07,$8B
        .byte   $40,$A8,$40,$B8,$40,$B9,$40,$A9
        .byte   $80,$AA,$80,$BA,$80,$BB,$80,$AB
        .byte   $80,$AC,$80,$BC,$80,$BD,$80,$AD
        .byte   $40,$AE,$80,$BE,$80,$BF,$40,$AF
        .byte   $40,$C0,$80,$D0,$80,$D1,$40,$C1
        .byte   $80,$C2,$80,$D2,$80,$D3,$80,$C3
        .byte   $40,$C4,$80,$D4,$80,$D5,$40,$C5
        .byte   $40,$C6,$80,$D6,$80,$D7,$40,$C7
        .byte   $40,$C8,$80,$D8,$80,$D9,$40,$C9
        .byte   $00,$CC,$80,$DC,$80,$DD,$00,$CD
        .byte   $40,$CA,$80,$DA,$80,$DB,$80,$CB
        .byte   $80,$EE,$80,$F1,$40,$F2,$40,$EF
        .byte   $80,$F4,$80,$F5,$80,$F6,$80,$F3
        .byte   $40,$F0,$80,$F7,$80,$FA,$80,$FB
        .byte   $80,$F8,$80,$FD,$80,$FE,$80,$FF
        .byte   $80,$FC,$80,$F9,$00,$E5,$00,$E8
        .byte   $00,$E9,$00,$E6,$00,$EB,$00,$EC
        .byte   $00,$ED,$00,$EA,$00,$E7,$00,$CE
        .byte   $00,$DF,$C0,$E0,$C0,$CF,$00,$E2
        .byte   $C0,$E3,$00,$E4,$00,$E1,$00,$DE
        .byte   $01,$00,$01,$04,$01,$05,$01,$01
        .byte   $81,$08,$81,$09,$81,$0A,$01,$06
        .byte   $01,$02,$41,$0C,$41,$0D,$81,$0E
        .byte   $01,$0F,$01,$0B,$01,$07,$01,$03
        .byte   $12,$03,$92,$13,$92,$14,$92,$04
        .byte   $12,$23,$12,$24,$12,$25,$92,$15
        .byte   $92,$05,$92,$06,$92,$16,$92,$17
        .byte   $D2,$07,$92,$26,$92,$27,$92,$28
        .byte   $92,$18,$D2,$08,$41,$DE,$41,$DE
        .byte   $41,$DE,$41,$DE,$41,$DE,$41,$DE
        .byte   $41,$DE,$41,$DE,$41,$DE,$12,$A6
        .byte   $12,$B6,$12,$B7,$12,$A7,$52,$C6
        .byte   $12,$C7,$12,$C8,$12,$B8,$12,$A8
        .byte   $92,$A9,$92,$B9,$92,$BA,$92,$AA
        .byte   $12,$C9,$92,$CA,$92,$CB,$92,$BB
        .byte   $92,$AB,$D2,$A0,$D2,$B0,$52,$B1
        .byte   $52,$A1,$D2,$C0,$D2,$C1,$D2,$C2
        .byte   $52,$B2,$52,$A2,$D2,$A3,$52,$B3
        .byte   $52,$B4,$D2,$A4,$52,$C3,$52,$C4
        .byte   $D2,$C5,$52,$B5,$D2,$A5,$12,$D0
        .byte   $12,$E0,$12,$E1,$12,$D1,$52,$F0
        .byte   $52,$F1,$52,$F2,$12,$E2,$12,$D2
        .byte   $D2,$00,$D2,$10,$12,$11,$12,$01
        .byte   $12,$20,$12,$21,$D2,$22,$D2,$12
        .byte   $D2,$02,$D2,$AC,$D2,$BC,$92,$BD
        .byte   $92,$AD,$D2,$CC,$D2,$CD,$D2,$CE
        .byte   $92,$BE,$92,$AE,$D2,$0C,$D2,$1C
        .byte   $D2,$1D,$D2,$0D,$D2,$2C,$D2,$2D
        .byte   $D2,$2E,$D2,$1E,$D2,$0E,$12,$37
        .byte   $12,$47,$12,$48,$12,$38,$12,$57
        .byte   $12,$58,$12,$59,$12,$49,$12,$39
        .byte   $D2,$3A,$D2,$4A,$92,$4B,$D2,$3B
        .byte   $D2,$5A,$D2,$5B,$D2,$5C,$D2,$4C
        .byte   $D2,$3C,$C1,$DD,$41,$11,$41,$20
        .byte   $41,$10,$41,$13,$41,$30,$41,$33
        .byte   $41,$21,$41,$23,$41,$12,$41,$32
        .byte   $41,$22,$C1,$15,$C1,$24,$C1,$14
        .byte   $C1,$17,$C1,$34,$C1,$37,$C1,$25
        .byte   $C1,$27,$C1,$16,$C1,$36,$C1,$26
        .byte   $C1,$19,$C1,$28,$C1,$18,$C1,$1B
        .byte   $C1,$38,$C1,$3B,$C1,$29,$C1,$2B
        .byte   $C1,$1A,$C1,$3A,$C1,$2A,$C1,$3D
        .byte   $C1,$E0,$41,$5C,$41,$2F,$01,$1F
        .byte   $41,$31,$41,$35,$41,$39,$41,$3C
        .byte   $C1,$1C,$C1,$2C,$01,$DE,$C1,$40
        .byte   $C1,$41,$C1,$42,$C1,$50,$C1,$52
        .byte   $C1,$60,$C1,$61,$C1,$62,$C1,$43
        .byte   $C1,$44,$C1,$45,$C1,$53,$C1,$55
        .byte   $C1,$63,$C1,$64,$C1,$65,$C1,$46
        .byte   $C1,$47,$C1,$48,$C1,$56,$C1,$57
        .byte   $C1,$58,$C1,$66,$C1,$67,$C1,$68
        .byte   $C1,$49,$C1,$4A,$C1,$4B,$C1,$59
        .byte   $C1,$5A,$C1,$5B,$C1,$69,$C1,$6A
        .byte   $C1,$6B,$07,$69,$07,$6E,$01,$2D
        .byte   $01,$2E,$01,$1D,$01,$1E,$81,$3F
        .byte   $41,$4C,$41,$4D,$41,$4E,$41,$4F
        .byte   $07,$69,$07,$6E,$07,$5C,$07,$5E
        .byte   $07,$5D,$07,$6A,$07,$5C,$07,$5E
        .byte   $07,$6B,$07,$6C,$07,$7C,$07,$7D
        .byte   $07,$7E,$07,$E9,$07,$7C,$07,$7D
        .byte   $07,$EA,$07,$EB
; Draws metasprite 7 at ($51/2+12, $52/2+83) and metasprite 6 at (8,$48). Shown while the view scrolls: a pink box marked 'MAP' with a white square that moves with the view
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
@marker_loop:
        lsr     a
        pha
        bcc     @draw_marker
        bcs     @blink
@next_marker:
        pla
        dey
        bpl     @marker_loop
        rts

@blink: lda     frame_counter
        and     #$20
        beq     @next_marker
@draw_marker:
        tya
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
        jmp     @next_marker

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

; Stops the message ticker: clears ticker_active, ticker_count and ticker_scroll_x, sets ticker_message to $FF
StopTicker:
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
@recolor_loop:
        jsr     FlushQueuesUntilEmpty
        jsr     RecolorToolbar
        lda     toolbar_recolor
        bne     @recolor_loop
        jsr     FlushQueuesUntilEmpty
        jsr     DrawToolLabel
        jsr     DrawDemandMeter
        farcall DrawDate, $F7, $F3
        farcall DrawFunds, $FC, $F3
        farcall DrawPopulation, $F7, $F3
        farcall Bank07Start, $F7, $F3
        jsr     FlushQueuesUntilEmpty
@redraw_map_loop:
        jsr     FlushQueuesUntilEmpty
        jsr     RedrawMapRectRow
        lda     redraw_rect
        bne     @redraw_map_loop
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
        bne     @done
        ldx     mover_pos
        ldy     mover_pos+1
        farcall CheckTrafficAt, $00, $FB
@done:  rts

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
