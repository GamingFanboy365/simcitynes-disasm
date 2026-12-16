; PRG bank $06 (8 KiB). Helpers far-called from bank $09.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export InitMenuScreen, MenuChrBanks, LoadMenuBgPalette
.export SetMenuSpritePalette, Unused8097, MenuSpritePalettes
.export LeaveMenuScreen, AdjustBudgetValue, HighlightMenuItem, HighlightIcon
.export HighlightGraphButton, UnhighlightIcon, QueueIconAttrs
.export QueueIconAttrRow, ClearGraphSeries, HighlightGraphRange
.export QueueAttrTemplate, QueueMapTitle, QueueIndexedString
.export CopyStringToQueue, LegendIndex, MoveCursorInMenu, DrawMenuCursor
.export DrawCursorAtOamStart, CursorSteps, CursorMin, CursorMax
.export BudgetLimitPtrs, BudgetSteps, MenuBgPalettes, MapBgPalettes
.export MenuItemIcon, IconAttrs, RangeButtonAttrs, RangeButtonTemplates
.export MapTitleText, MapTitleAttrs, DrawMenuScreen, DrawGraphScreen
.export DrawBudgetScreen, DrawScreen3, DrawScreen4, DrawScreen5, DrawScreen7
.export DrawLoanScreen

; Labels other banks may use (they are auto-imported there).

.segment "BANK06"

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
; Doubles $0117 into a state index, maps nametables, sets CHR banks from MenuChrBanks, clears menu variables, sets the tax limit $0133 to 20, then SetMenuSpritePalette
InitMenuScreen:
        lda     ppuctrl_shadow
        ora     #$01
        sta     ppuctrl_shadow
        sta     PPUCTRL
        lda     #$84
        sta     MMC5_NT_MAPPING
        sta     $0100
        lda     menu_screen
        asl     a
        sta     menu_screen
        asl     a
        tax
        ldy     #$00
@L801C:  lda     MenuChrBanks,x
        beq     @L8024
        sta     MMC5_CHR_BANK0,y
@L8024:  inx
        iny
        cpy     #$04
        bne     @L801C
        lda     #$00
        sta     map_draw_row
        sta     map_draw_col
        sta     $0134
        sta     menu_request
        lda     #$14
        sta     $0133
        lda     #$80
        sta     $012D
        sta     main_thread_busy
        sta     menu_flags
        jmp     SetMenuSpritePalette

; 4 CHR bank numbers per screen ($0117/2); 0 keeps the bank
MenuChrBanks:
        .byte   $34,$00,$36,$00,$34,$00,$39,$00
        .byte   $34,$5D,$36,$37,$34,$00,$00,$00
        .byte   $34,$00,$00,$00,$34,$00,$00,$00
        .byte   $34,$00,$00,$37,$34,$00,$1A,$37
; Sets $050C from MapBgPalettes (screen 0, by $0113) or MenuBgPalettes and loads it; asks for the background palettes to upload
LoadMenuBgPalette:
        lda     #$02
        sta     palette_upload_request
        lda     menu_screen
        and     #$FE
        bne     @L8080
        ldy     menu_item
        lda     MapBgPalettes,y
        jmp     @L8085

@L8080:  lsr     a
        tay
        lda     MenuBgPalettes,y
@L8085:  sta     bg_palette
        jmp     LoadPalette

; Sets $050B from MenuSpritePalettes by $0117/2
SetMenuSpritePalette:
        lda     menu_screen
        lsr     a
        tax
        lda     MenuSpritePalettes,x
        sta     sprite_palette
        rts

; 25 bytes of code nothing refers to
Unused8097:
        lda     menu_screen
        and     #$FE
        bne     @L80A7
        ldy     menu_item
        lda     MapBgPalettes,y
        jmp     @L80AC

@L80A7:  lsr     a
        tay
        lda     MenuBgPalettes,y
@L80AC:  sta     bg_palette
        rts

; Sprite palette per screen; the 9th byte is not read
MenuSpritePalettes:
        .byte   $03,$08,$02,$02,$03,$03,$06,$04
        .byte   $00
; Resets the view variables, puts the cursor at $44,$30, fades out and maps nametable 0 again
LeaveMenuScreen:
        ldx     #$FF
        stx     redraw_rect
        inx
        stx     panels_shown
        stx     redraw_rect+1
        stx     redraw_rect+3
        stx     menu_flags
        stx     $0532
        inx
        lda     #$18
        sta     redraw_rect+2
        lda     #$14
        sta     redraw_rect+4
        lda     #$44
        sta     cursor_x
        lda     #$30
        sta     cursor_y
        jsr     WaitQueuesDrained
        jsr     FadeOut
        lda     ppuctrl_shadow
        and     #$FC
        sta     ppuctrl_shadow
        sta     PPUCTRL
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     $012D
        sta     $0115
        rts

; Adds (odd $0584) or subtracts (even) a step of 1/10/100/1000, chosen by $0132, to the 16-bit value at $0585+row, clamped to 0 and to the limit from BudgetLimitPtrs
AdjustBudgetValue:
        lda     budget_cursor
        and     #$FE
        tax
        lda     BudgetLimitPtrs,x
        sta     tmp0
        lda     BudgetLimitPtrs+1,x
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        sta     tmp2
        iny
        lda     (tmp0),y
        sta     tmp2+1
        bne     @L8118
        lda     tmp2
        bne     @L8118
        rts

@L8118:  lda     hold_count
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        asl     a
        tax
        lda     budget_cursor
        lsr     a
        bcc     @L815E
        asl     a
        tay
        lda     budget_values,y
        clc
        adc     BudgetSteps,x
        sta     tmp0
        lda     budget_values+1,y
        adc     BudgetSteps+1,x
        sta     tmp0+1
        cmp     tmp2+1
        bcc     @L8153
        bne     @L8148
        lda     tmp0
        cmp     tmp2
        bcc     @L8153
        beq     @L8153
@L8148:  lda     tmp2
        sta     budget_values,y
        lda     tmp2+1
        sta     budget_values+1,y
        rts

@L8153:  lda     tmp0+1
        sta     budget_values+1,y
        lda     tmp0
        sta     budget_values,y
        rts

@L815E:  asl     a
        tay
        lda     budget_values,y
        sec
        sbc     BudgetSteps,x
        sta     tmp0
        lda     budget_values+1,y
        sbc     BudgetSteps+1,x
        bcs     @L817A
        lda     #$00
        sta     budget_values,y
        sta     budget_values+1,y
        rts

@L817A:  sta     budget_values+1,y
        lda     tmp0
        sta     budget_values,y
        rts

; Queues ExRAM attributes: the previous item $0114 back to normal, the current item $0113 highlighted
HighlightMenuItem:
        ldx     ram_queue_write
        ldy     menu_item
        lda     MenuItemIcon,y
        tay
        cmp     #$08
        beq     @L8199
        ldy     menu_item_prev
        lda     MenuItemIcon,y
        jsr     UnhighlightIcon
@L8199:  ldy     menu_item
        cpy     #$0B
        beq     L81BC
        lda     MenuItemIcon,y
; A = icon: queues its attributes with the low bits set to 4
HighlightIcon:
        pha
        asl     a
        tay
        lda     IconAttrs,y
        and     #$C0
        ora     #$04
        sta     tmp2
        lda     IconAttrs+1,y
        and     #$C0
        ora     #$04
        sta     tmp2+1
        pla
        jsr     QueueIconAttrs
L81BC:  stx     ram_queue_write
        rts

; Y = previous series or $FF: unhighlights icon Y+10 and highlights icon $0598+10
HighlightGraphButton:
        ldx     ram_queue_write
        cpy     #$FF
        beq     @L81CC
        tya
        clc
        adc     #$0A
        jsr     UnhighlightIcon
@L81CC:  ldy     graph_series
        bpl     @L81D4
        stx     ram_queue_write
        rts

@L81D4:  tya
        clc
        adc     #$0A
        jmp     HighlightIcon

; A = icon: queues its normal attributes from IconAttrs
UnhighlightIcon:
        pha
        asl     a
        tay
        lda     IconAttrs,y
        sta     tmp2
        lda     IconAttrs+1,y
        sta     tmp2+1
        pla
; A = icon, tmp2/tmp2+1 = attributes: queues the two 2-byte ExRAM writes from the table at $83A5
QueueIconAttrs:
        ldy     #$A5
        sty     tmp0
        ldy     #$83
        sty     tmp0+1
        asl     a
        asl     a
        asl     a
        tay
        jsr     QueueIconAttrRow
; Copies one 3-byte header from ($83A5),y to ram_queue, skips a byte, then adds tmp2 and tmp2+1
QueueIconAttrRow:
        lda     #$03
        sta     tmp4+1
@L81FC:  lda     (tmp0),y
        iny
        sta     ram_queue,x
        inx
        dec     tmp4+1
        bne     @L81FC
        iny
        lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        rts

; Sets $0598 and $0599 to $FF (no series selected)
ClearGraphSeries:
        ldy     #$FF
        sty     graph_series
        sty     graph_series+1
        rts

; Queues the attributes of the two range buttons: RangeButtonAttrs by $059A
HighlightGraphRange:
        ldy     graph_range
        lda     RangeButtonAttrs,y
        ldy     #$00
        jsr     QueueAttrTemplate
        lda     graph_range
        eor     #$01
        tay
        lda     RangeButtonAttrs,y
        ldy     #$04
; A = value, Y = offset into RangeButtonTemplates: copies the header to ram_queue and writes A twice at the 0
QueueAttrTemplate:
        sta     tmp2
        ldx     ram_queue_write
@L8238:  lda     RangeButtonTemplates,y
        bne     @L8245
        lda     tmp2
        sta     ram_queue,x
        inx
        ldy     #$FE
@L8245:  sta     ram_queue,x
        inx
        iny
        cpy     #$FF
        bne     @L8238
        stx     ram_queue_write
        rts

; Queues the screen title (MapTitleText) and its attributes for menu item $0113, then the two strings picked by LegendIndex
QueueMapTitle:
        jsr     WaitQueuesDrained
        lda     menu_item
        beq     @L8262
        cmp     #$0D
        beq     @L8266
        clc
        adc     #$03
        bpl     @L8266
@L8262:  clc
        adc     $012E
@L8266:  asl     a
        tax
        lda     MapTitleText,x
        sta     tmp0
        lda     MapTitleText+1,x
        sta     tmp0+1
        lda     #$00
        sta     tmp2
        lda     #$03
        sta     tmp2+1
        txa
        pha
        lda     ppu_queue_write
        sta     tmp4
        jsr     CopyStringToQueue
        stx     ppu_queue_write
        pla
        tax
        lda     MapTitleAttrs,x
        sta     tmp0
        lda     MapTitleAttrs+1,x
        sta     tmp0+1
        lda     #$00
        sta     tmp2
        lda     #$04
        sta     tmp2+1
        lda     ram_queue_write
        sta     tmp4
        jsr     CopyStringToQueue
        stx     ram_queue_write
        jsr     WaitQueuesDrained
        lda     #$6F
        sta     tmp0
        lda     #$84
        sta     tmp0+1
        lda     #$00
        sta     tmp2
        lda     #$03
        sta     tmp2+1
        lda     ppu_queue_write
        jsr     QueueIndexedString
        stx     ppu_queue_write
        lda     #$79
        sta     tmp0
        lda     #$84
        sta     tmp0+1
        lda     #$00
        sta     tmp2
        lda     #$04
        sta     tmp2+1
        lda     ram_queue_write
        jsr     QueueIndexedString
        stx     ram_queue_write
        jsr     WaitQueuesDrained
        rts

; A = queue index, tmp0 = table of big-endian pointers, tmp2 = queue: copies the $FF-ended string picked by LegendIndex[$0113]
QueueIndexedString:
        sta     tmp4
        ldx     menu_item
        lda     LegendIndex,x
        asl     a
        tay
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0
        stx     tmp0+1
; Copies (tmp0) to (tmp2) from index tmp4 until $FF; returns the new index in X
CopyStringToQueue:
        ldy     #$00
        sty     tmp4+1
        beq     @L82FD
@L82F1:  ldy     tmp4
        sta     (tmp2),y
        inc     tmp4
        inc     tmp4+1
        bne     @L82FD
        inc     tmp0+1
@L82FD:  ldy     tmp4+1
        lda     (tmp0),y
        cmp     #$FF
        bne     @L82F1
        ldx     tmp4
        rts

; String number for each menu item $0113
LegendIndex:
        .byte   $00,$01,$02,$03,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$04
; Moves the cursor ($BA,$BB) 2 pixels with the D-pad within limits, unless $0116 bit 5 is set; clears $B9
MoveCursorInMenu:
        lda     menu_flags
        and     #$20
        bne     @L8323
        lda     pad1_held
        and     #$0F
        bne     @L8324
@L8323:  rts

@L8324:  ldx     #$00
        ldy     #$03
        lda     pad1_held
@L832A:  lsr     a
        bcc     @L8341
        pha
        lda     cursor_x,x
        clc
        adc     CursorSteps,y
        cmp     CursorMin,x
        bcc     @L8340
        cmp     CursorMax,x
        bcs     @L8340
        sta     cursor_x,x
@L8340:  pla
@L8341:  cpy     #$02
        bne     @L8346
        inx
@L8346:  dey
        bpl     @L832A
        lda     #$00
        sta     cursor_on_map
        rts

; Unless $0116 bit 3 is set, draws the cursor metasprite at ($BA,$BB) in the first sprite slots
DrawMenuCursor:
        lda     menu_flags
        and     #$08
        bne     @L8360
        lda     oam_used
        beq     L8363
        pha
        jsr     DrawCursorAtOamStart
        pla
        sta     oam_used
@L8360:  rts

; Draws metasprite 0 at ($BA,$BB) from oam_used = 0
DrawCursorAtOamStart:
        lda     #$00
L8363:  sta     oam_used
        sta     sprite_id
        sta     sprite_attr
        lda     cursor_x
        sta     sprite_x
        lda     cursor_y
        sta     sprite_y
        jmp     DrawMetaspriteFlip

; Per-direction step: -2, +2 (X), -2, +2 (Y)
CursorSteps:
        .byte   $FE,$02,$FE,$02
; Lowest X, Y
CursorMin:
        .byte   $08,$18
; Highest X, Y
CursorMax:
        .byte   $E9,$D9
; Pointers to the limit of each budget value ($0133, $0652, $0650, $063D, $0654, none)
BudgetLimitPtrs:
        .byte   $33,$01,$52,$06,$50,$06,$3D,$06
        .byte   $54,$06,$00,$00
; 1, 10, 100, 1000
BudgetSteps:
        .byte   $01,$00,$0A,$00,$64,$00,$E8,$03
; Background palette per screen ($0117/2)
MenuBgPalettes:
        .byte   $00,$04,$03,$02,$0B,$12,$06,$0A
; Background palette per map item $0113; the icon address table at $83A5 follows
MapBgPalettes:
        .byte   $05,$05,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$04,$5D,$02
        .byte   $43,$24,$5D,$02,$43,$44,$5D,$02
        .byte   $43,$64,$5D,$02,$43,$84,$5D,$02
        .byte   $03,$A4,$5D,$02,$03,$C4,$5D,$02
        .byte   $03,$E4,$5D,$02,$03,$04,$5E,$02
        .byte   $03,$24,$5E,$02,$03,$44,$5E,$02
        .byte   $43,$64,$5E,$02,$43,$84,$5E,$02
        .byte   $43,$A4,$5E,$02,$43,$C4,$5E,$02
        .byte   $03,$E4,$5E,$02,$03,$02,$5D,$02
        .byte   $04,$22,$5D,$02,$04,$42,$5D,$02
        .byte   $04,$62,$5D,$02,$04,$23,$5D,$02
        .byte   $83,$43,$5D,$02,$83,$63,$5D,$02
        .byte   $03,$83,$5D,$02,$03,$A3,$5D,$02
        .byte   $43,$C3,$5D,$02,$43,$E3,$5D,$02
        .byte   $83,$03,$5E,$02,$83,$23,$5E,$02
        .byte   $C3,$43,$5E,$02,$C3,$63,$5E,$02
        .byte   $03,$83,$5E,$02,$03,$A3,$5E,$02
        .byte   $03,$C3,$5E,$02,$03,$E3,$5E,$02
        .byte   $03,$03,$5F,$02,$03
; Icon for each menu item $0113 (HighlightMenuItem skips icon 8 for the previous item and item $0B for the current one)
MenuItemIcon:
        .byte   $00,$01,$02,$02,$03,$04,$05,$06
        .byte   $07,$07,$08,$09
; Two ExRAM attribute bytes per icon (18 icons)
IconAttrs:
        .byte   $43,$43,$43,$43,$83,$43,$83,$83
        .byte   $83,$83,$43,$43,$43,$43,$83,$83
        .byte   $43,$43,$83,$83,$83,$83,$03,$03
        .byte   $43,$43,$83,$83,$C3,$C3,$03,$03
        .byte   $03,$03,$03,$83
; Highlighted, normal
RangeButtonAttrs:
        .byte   $84,$83
; Two ram_queue headers ($5EC3, $5F03, 2 bytes), each ended by 0
RangeButtonTemplates:
        .byte   $C3,$5E,$02,$00,$03,$5F,$02,$00
        .byte   $84,$B9,$85,$5B,$85,$C1,$86,$27
        .byte   $84,$83,$85,$25,$85,$8E,$85,$F4
        .byte   $86,$5A,$84,$EF,$82,$25,$8C,$DE
        .byte   $DE,$DE,$DE,$DE,$DE,$DE,$DE,$DE
        .byte   $DE,$DE,$DE,$83,$25,$8C,$DE,$DE
        .byte   $DE,$DE,$DE,$DE,$DE,$DE,$DE,$DE
        .byte   $DE,$DE,$A2,$24,$08,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$C2,$24,$09
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$FF,$82,$25,$8C,$DE,$DE,$DE
        .byte   $DE,$DE,$DE,$DE,$DE,$DE,$DE,$DE
        .byte   $DE,$83,$25,$8C,$DE,$DE,$DE,$DE
        .byte   $DE,$DE,$DE,$DE,$DE,$DE,$DE,$DE
        .byte   $A2,$24,$08,$DE,$69,$6A,$6B,$DE
        .byte   $6C,$6D,$6E,$C2,$24,$09,$DE,$79
        .byte   $7A,$7B,$51,$7C,$7D,$7E,$7F,$FF
        .byte   $82,$5D,$8C,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$83
        .byte   $5D,$8C,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$A2,$5C
        .byte   $08,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$C2,$5C,$09,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$FF,$82,$5D
        .byte   $8C,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$83,$5D,$8C
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$A2,$5C,$08,$C1
        .byte   $43,$43,$43,$01,$43,$43,$43,$C2
        .byte   $5C,$09,$41,$43,$43,$43,$50,$43
        .byte   $43,$43,$43,$FF,$82,$25,$8C,$DE
        .byte   $DE,$DE,$DE,$DE,$DE,$DE,$DE,$22
        .byte   $32,$9D,$A4,$83,$25,$8C,$DE,$DE
        .byte   $DE,$DE,$DE,$DE,$DE,$DE,$23,$33
        .byte   $9E,$A5,$A2,$24,$07,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$C2,$24,$07,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$FF,$82
        .byte   $5D,$8C,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$84,$84,$04,$04,$83,$5D
        .byte   $8C,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$84,$84,$04,$04,$A2,$5C,$07
        .byte   $01,$01,$01,$01,$01,$01,$01,$C2
        .byte   $5C,$07,$01,$01,$01,$01,$01,$01
        .byte   $01,$FF,$82,$25,$8C,$DE,$DE,$22
        .byte   $50,$00,$50,$28,$50,$00,$28,$5F
        .byte   $32,$83,$25,$8C,$DE,$DE,$23,$50
        .byte   $00,$50,$28,$50,$00,$28,$5F,$33
        .byte   $A2,$24,$07,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$C2,$24,$07,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$FF,$82,$5D,$8C
        .byte   $01,$01,$83,$90,$D0,$50,$D0,$D0
        .byte   $10,$10,$10,$83,$83,$5D,$8C,$01
        .byte   $01,$83,$90,$D0,$50,$D0,$D0,$10
        .byte   $10,$10,$83,$A2,$5C,$07,$01,$01
        .byte   $01,$01,$01,$01,$01,$C2,$5C,$07
        .byte   $01,$01,$01,$01,$01,$01,$01,$FF
        .byte   $82,$25,$8C,$DE,$DE,$8E,$50,$50
        .byte   $00,$BE,$CE,$28,$50,$50,$9E,$83
        .byte   $25,$8C,$DE,$DE,$8F,$50,$50,$00
        .byte   $BF,$CF,$28,$50,$50,$9F,$A2,$24
        .byte   $07,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $C2,$24,$07,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$FF,$82,$5D,$8C,$01,$01
        .byte   $83,$90,$90,$D0,$C3,$C3,$D0,$D0
        .byte   $D0,$83,$83,$5D,$8C,$01,$01,$83
        .byte   $90,$90,$D0,$C3,$C3,$D0,$D0,$D0
        .byte   $83,$A2,$5C,$07,$01,$01,$01,$01
        .byte   $01,$01,$01,$C2,$5C,$07,$01,$01
        .byte   $01,$01,$01,$01,$01,$FF
; 14 pointers to $FF-ended ppu_queue strings ('City Map', 'Comprehensive' ...)
MapTitleText:
        .byte   $C5,$86,$89,$87,$5C,$87,$B6,$87
        .byte   $E3,$87,$A5,$89,$3C,$8A,$97,$88
        .byte   $3D,$88,$1E,$89,$F1,$88,$78,$89
        .byte   $4B,$89,$D2,$89
; 14 pointers to the matching ram_queue strings
MapTitleAttrs:
        .byte   $F2,$86,$F2,$86,$F2,$86,$F2,$86
        .byte   $10,$88,$0F,$8A,$0F,$8A,$C4,$88
        .byte   $6A,$88,$10,$88,$10,$88,$F2,$86
        .byte   $F2,$86,$1F,$87,$A9,$24,$13,$DF
        .byte   $DF,$DF,$20,$20,$20,$43,$69,$74
        .byte   $79,$20,$4D,$61,$70,$20,$20,$DF
        .byte   $DF,$DF,$C9,$24,$13,$DF,$DF,$DF
        .byte   $43,$6F,$6D,$70,$72,$65,$68,$65
        .byte   $6E,$73,$69,$76,$65,$DF,$DF,$DF
        .byte   $FF,$A9,$5C,$13,$01,$01,$01,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$01,$01,$01,$C9
        .byte   $5C,$13,$01,$01,$01,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$01,$01,$01,$FF,$A2,$5C
        .byte   $1B,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$C2,$5C,$1B,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$FF,$A9,$24,$13,$DF,$DF
        .byte   $DF,$20,$20,$20,$43,$69,$74,$79
        .byte   $20,$4D,$61,$70,$20,$20,$DF,$DF
        .byte   $DF,$C9,$24,$13,$DF,$DF,$DF,$20
        .byte   $20,$43,$6F,$6D,$6D,$65,$72,$63
        .byte   $69,$61,$6C,$20,$DF,$DF,$DF,$FF
        .byte   $A9,$24,$13,$DF,$DF,$DF,$20,$20
        .byte   $20,$43,$69,$74,$79,$20,$4D,$61
        .byte   $70,$20,$20,$DF,$DF,$DF,$C9,$24
        .byte   $13,$DF,$DF,$DF,$20,$52,$65,$73
        .byte   $69,$64,$65,$6E,$74,$69,$61,$6C
        .byte   $20,$DF,$DF,$DF,$FF,$A9,$24,$13
        .byte   $DF,$DF,$DF,$20,$20,$20,$43,$69
        .byte   $74,$79,$20,$4D,$61,$70,$20,$20
        .byte   $DF,$DF,$DF,$C9,$24,$13,$DF,$DF
        .byte   $DF,$20,$20,$49,$6E,$64,$75,$73
        .byte   $74,$72,$69,$61,$6C,$20,$DF,$DF
        .byte   $DF,$FF,$A9,$24,$13,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $C9,$24,$13,$DF,$DF,$DF,$20,$50
        .byte   $6F,$77,$65,$72,$20,$47,$72,$69
        .byte   $64,$20,$20,$DF,$DF,$DF,$FF,$A9
        .byte   $5C,$13,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$C9,$5C,$13
        .byte   $01,$01,$01,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $01,$01,$01,$FF,$A9,$24,$13,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$C9,$24,$13,$20,$50,$6F
        .byte   $6C,$6C,$75,$74,$69,$6F,$6E,$20
        .byte   $44,$65,$6E,$73,$69,$74,$79,$20
        .byte   $FF,$A9,$5C,$13,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$C9
        .byte   $5C,$13,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$FF,$A9,$24
        .byte   $13,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$C9,$24,$13,$DF
        .byte   $20,$54,$72,$61,$66,$66,$69,$63
        .byte   $20,$44,$65,$6E,$73,$69,$74,$79
        .byte   $20,$DF,$FF,$A9,$5C,$13,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$C9,$5C,$13,$01,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$01,$FF
        .byte   $A9,$24,$13,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$C9,$24
        .byte   $13,$DF,$DF,$DF,$20,$4C,$61,$6E
        .byte   $64,$20,$56,$61,$6C,$75,$65,$20
        .byte   $20,$DF,$DF,$DF,$FF,$A9,$24,$13
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$C9,$24,$13,$DF,$DF
        .byte   $DF,$20,$43,$72,$69,$6D,$65,$20
        .byte   $52,$61,$74,$65,$20,$20,$DF,$DF
        .byte   $DF,$FF,$A9,$24,$13,$DF,$DF,$DF
        .byte   $20,$43,$69,$74,$79,$20,$53,$65
        .byte   $72,$76,$69,$63,$65,$DF,$DF,$DF
        .byte   $C9,$24,$13,$DF,$DF,$DF,$50,$6F
        .byte   $6C,$69,$63,$65,$20,$52,$61,$64
        .byte   $69,$75,$73,$DF,$DF,$DF,$FF,$A9
        .byte   $24,$13,$DF,$DF,$DF,$20,$43,$69
        .byte   $74,$79,$20,$53,$65,$72,$76,$69
        .byte   $63,$65,$DF,$DF,$DF,$C9,$24,$13
        .byte   $DF,$DF,$DF,$20,$46,$69,$72,$65
        .byte   $20,$52,$61,$64,$69,$75,$73,$20
        .byte   $DF,$DF,$DF,$FF,$A9,$24,$13,$DF
        .byte   $DF,$20,$20,$50,$6F,$70,$75,$6C
        .byte   $61,$74,$69,$6F,$6E,$20,$20,$DF
        .byte   $DF,$DF,$C9,$24,$13,$DF,$DF,$20
        .byte   $20,$20,$20,$44,$65,$6E,$73,$69
        .byte   $74,$79,$20,$20,$20,$DF,$DF,$DF
        .byte   $FF,$A2,$24,$1B,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$C2
        .byte   $24,$1B,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$FF,$A9,$5C
        .byte   $13,$01,$01,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$01,$01,$01,$C9,$5C,$13,$01
        .byte   $01,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$01
        .byte   $01,$01,$FF,$A9,$24,$13,$DF,$DF
        .byte   $20,$20,$50,$6F,$70,$75,$6C,$61
        .byte   $74,$69,$6F,$6E,$20,$20,$DF,$DF
        .byte   $DF,$C9,$24,$13,$DF,$DF,$52,$61
        .byte   $74,$65,$20,$6F,$66,$20,$47,$72
        .byte   $6F,$77,$74,$68,$DF,$DF,$DF,$FF
; Screen 0: fills the nametables and writes its strings; other screens: unpacks their own nametable at $2400
DrawMenuScreen:
        lda     menu_screen
        bne     @L8A9A
        ldx     #$24
        lda     #$DF
        jsr     FillNametable
        lda     #$10
        sta     cursor_x
        lda     #$62
        sta     cursor_y
        lda     #$6A
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jsr     WritePpuStrings
        ldx     #$2C
        lda     #$01
        jsr     FillNametable
        lda     #$E3
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jmp     WritePpuStrings

@L8A9A:  cmp     #$02
        bne     @L8AA1
        jmp     DrawGraphScreen

@L8AA1:  cmp     #$04
        bne     @L8AA8
        jmp     DrawBudgetScreen

@L8AA8:  cmp     #$06
        bne     @L8AAF
        jmp     DrawScreen3

@L8AAF:  cmp     #$08
        bne     @L8AB6
        jmp     DrawScreen4

@L8AB6:  cmp     #$0A
        bne     @L8ABD
        jmp     DrawScreen5

@L8ABD:  cmp     #$0C
        bne     @L8AC4
        jmp     DrawLoanScreen

@L8AC4:  cmp     #$0E
        bne     @L8ACB
        jmp     DrawScreen7

@L8ACB:  rts

; Unpacks the screen-1 nametable ($96C4) at $2400
DrawGraphScreen:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        ldx     #$C4
        ldy     #$96
        jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

; Unpacks the screen-2 nametable ($8C30) at $2400
DrawBudgetScreen:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        ldx     #$30
        ldy     #$8C
        jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

; Unpacks the screen-3 nametable ($9A15) at $2400
DrawScreen3:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        ldx     #$15
        ldy     #$9A
        jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

; Unpacks the screen-4 nametable ($9826) at $2400
DrawScreen4:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        ldx     #$26
        ldy     #$98
        jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

; Unpacks the screen-5 nametable ($8E19) at $2400
DrawScreen5:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        ldx     #$19
        ldy     #$8E
        jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

; Unpacks the screen-7 nametable ($8ED8) at $2400
DrawScreen7:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        ldx     #$D8
        ldy     #$8E
        jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

; Unpacks the screen-6 nametable at $2400: $903E with a loan out ($062F bit 6), else $9349
DrawLoanScreen:
        lda     $0100
        pha
        lda     #$24
        sta     MMC5_NT_MAPPING
        bit     loan_flags
        bvc     @L8B5E
        ldx     #$3E
        ldy     #$90
        bne     @L8B62
@L8B5E:  ldx     #$49
        ldy     #$93
@L8B62:  jsr     UnpackToVram
        pla
        sta     MMC5_NT_MAPPING
        rts

        .byte   $24,$6D,$01,$AF,$24,$E1,$08,$D0
        .byte   $D1,$D1,$D1,$D1,$D2,$DF,$D0,$24
        .byte   $E9,$53,$D1,$24,$FC,$01,$D2,$25
        .byte   $01,$D0,$D3,$25,$02,$84,$20,$30
        .byte   $8C,$9C,$25,$82,$CC,$DE,$25,$03
        .byte   $84,$21,$31,$8D,$9D,$25,$83,$CC
        .byte   $DE,$25,$04,$90,$00,$10,$02,$12
        .byte   $04,$14,$06,$16,$08,$18,$0A,$1A
        .byte   $0C,$1C,$0E,$1E,$25,$05,$90,$01
        .byte   $11,$03,$13,$05,$15,$07,$17,$09
        .byte   $19,$0B,$1B,$0D,$1D,$0F,$1F,$25
        .byte   $06,$D0,$D4,$27,$01,$06,$D5,$D6
        .byte   $D6,$D6,$D6,$D7,$25,$08,$D3,$D3
        .byte   $25,$1C,$D3,$D4,$27,$68,$01,$D5
        .byte   $27,$69,$53,$D6,$27,$7C,$01,$D7
        .byte   $00,$2C,$6D,$01,$82,$2C,$7B,$43
        .byte   $42,$2C,$E8,$55,$81,$2D,$02,$84
        .byte   $83,$83,$83,$83,$2D,$03,$84,$83
        .byte   $83,$83,$83,$2D,$04,$90,$43,$43
        .byte   $43,$43,$83,$83,$83,$83,$83,$83
        .byte   $43,$43,$43,$43,$83,$83,$2D,$05
        .byte   $90,$43,$43,$43,$43,$43,$43,$83
        .byte   $83,$83,$83,$43,$43,$43,$43,$83
        .byte   $83,$2D,$08,$D3,$81,$2F,$68,$55
        .byte   $81,$2D,$1C,$D3,$81,$00,$00,$24
        .byte   $01,$35,$8C,$E4,$3F,$DF,$00,$A5
        .byte   $3D,$A6,$01,$A7,$B5,$2A,$00,$64
        .byte   $AB,$01,$C6,$00,$65,$C0,$25,$00
        .byte   $00,$B7,$8B,$00,$60,$64,$BB,$01
        .byte   $D6,$00,$65,$D0,$87,$00,$79,$00
        .byte   $DC,$63,$AC,$38,$DC,$02,$B7,$B5
        .byte   $DC,$63,$B0,$8A,$00,$B5,$25,$B8
        .byte   $00,$B9,$89,$00,$B8,$63,$C0,$22
        .byte   $DC,$65,$30,$08,$DC,$C7,$DF,$DF
        .byte   $33,$DF,$6F,$C8,$C9,$89,$00,$B8
        .byte   $63,$D0,$29,$DC,$00,$D7,$25,$D8
        .byte   $00,$D9,$89,$00,$B8,$62,$BD,$02
        .byte   $C5,$DC,$DC,$68,$36,$02,$DC,$DC
        .byte   $24,$8D,$00,$B4,$00,$B7,$39,$B8
        .byte   $00,$B9,$83,$00,$BE,$00,$C7,$25
        .byte   $DF,$64,$52,$00,$DF,$64,$57,$23
        .byte   $DF,$63,$5C,$01,$DF,$C9,$8A,$01
        .byte   $5E,$64,$62,$00,$DF,$64,$67,$23
        .byte   $DF,$62,$6C,$00,$DF,$86,$01,$7C
        .byte   $64,$40,$05,$DF,$32,$DF,$DF,$DF
        .byte   $DF,$85,$01,$A8,$02,$DF,$6F,$C8
        .byte   $23,$DF,$00,$33,$86,$01,$7C,$64
        .byte   $45,$9A,$01,$A8,$62,$4A,$62,$42
        .byte   $99,$01,$A9,$64,$4D,$9A,$01,$A8
        .byte   $22,$DF,$02,$42,$43,$44,$33,$DF
        .byte   $05,$C9,$DC,$B7,$B5,$DC,$D7,$39
        .byte   $D8,$03,$D9,$DC,$B7,$B5,$3D,$DC
        .byte   $9F,$02,$5F,$84,$02,$5F,$65,$8A
        .byte   $06,$DC,$DC,$DC,$DC,$DC,$DC,$24
        .byte   $92,$02,$71,$68,$90,$96,$02,$AD
        .byte   $29,$DC,$28,$2F,$8C,$02,$77,$67
        .byte   $99,$97,$02,$AC,$22,$DC,$00,$BA
        .byte   $2F,$BB,$00,$BC,$8D,$02,$79,$00
        .byte   $CA,$22,$DD,$6A,$A1,$02,$DD,$DD
        .byte   $CC,$8D,$02,$79,$00,$DA,$2F,$DB
        .byte   $00,$CB,$F0,$26,$02,$79,$00,$C5
        .byte   $3D,$C6,$00,$C7,$32,$FF,$23,$00
        .byte   $87,$03,$CF,$04,$FF,$00,$44,$3C
        .byte   $30,$83,$03,$E0,$27,$FF,$23,$C3
        .byte   $23,$3F,$27,$FF,$E4,$3F,$06,$E4
        .byte   $20,$8A,$2A,$58,$25,$4B,$86,$04
        .byte   $6B,$25,$58,$9F,$04,$5F,$01,$8A
        .byte   $8A,$3D,$05,$9F,$04,$9F,$89,$04
        .byte   $9F,$25,$45,$07,$05,$05,$C5,$C5
        .byte   $02,$05,$C5,$C5,$F0,$31,$04,$B7
        .byte   $29,$05,$00,$0B,$F0,$39,$04,$B4
        .byte   $05,$05,$45,$45,$45,$45,$45,$87
        .byte   $04,$E5,$98,$05,$5C,$05,$85,$85
        .byte   $05,$45,$45,$45,$87,$04,$BB,$85
        .byte   $04,$EA,$00,$02,$23,$C5,$85,$05
        .byte   $A8,$84,$04,$F4,$02,$85,$85,$02
        .byte   $9F,$05,$9C,$8B,$05,$9C,$00,$45
        .byte   $8D,$05,$A9,$00,$C5,$9E,$05,$B8
        .byte   $8B,$05,$F7,$01,$05,$05,$87,$05
        .byte   $97,$02,$05,$05,$05,$87,$05,$F0
        .byte   $01,$45,$45,$F0,$38,$04,$FA,$F0
        .byte   $35,$04,$B3,$92,$05,$2C,$9F,$06
        .byte   $9C,$F0,$53,$06,$7C,$F0,$5F,$06
        .byte   $50,$90,$04,$B0,$3E,$8A,$3F,$00
        .byte   $02,$38,$44,$08,$83,$07,$DF,$28
        .byte   $00,$87,$03,$F0,$27,$00,$FF,$00
        .byte   $24,$01,$1E,$8E,$E4,$41,$DD,$00
        .byte   $A5,$39,$A6,$00,$A7,$23,$DD,$00
        .byte   $B5,$25,$D1,$0C,$0C,$01,$13,$14
        .byte   $D1,$3D,$D1,$05,$16,$05,$0E,$14
        .byte   $13,$26,$D1,$00,$B7,$8A,$00,$5E
        .byte   $0C,$4C,$41,$53,$54,$D1,$7D,$D1
        .byte   $45,$56,$45,$4E,$54,$53,$8C,$00
        .byte   $76,$39,$78,$85,$00,$7D,$39,$20
        .byte   $9F,$00,$BD,$85,$00,$7D,$39,$76
        .byte   $F0,$5F,$00,$BD,$F0,$BF,$00,$BD
        .byte   $F1,$05,$00,$BD,$39,$98,$84,$00
        .byte   $7D,$00,$C5,$39,$C6,$00,$C7,$E4
        .byte   $41,$DD,$E4,$3F,$00,$E4,$41,$01
        .byte   $3B,$4A,$84,$04,$3E,$39,$18,$9F
        .byte   $04,$5D,$85,$04,$5D,$39,$94,$85
        .byte   $04,$5D,$39,$8B,$9F,$04,$BD,$85
        .byte   $04,$5D,$39,$14,$F0,$5F,$04,$BD
        .byte   $F0,$BF,$04,$BD,$F1,$05,$04,$BD
        .byte   $39,$94,$00,$4A,$F0,$23,$04,$3E
        .byte   $E4,$3D,$01,$27,$00,$22,$10,$83
        .byte   $07,$C7,$14,$10,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$10,$10,$10,$10
        .byte   $10,$10,$10,$10,$10,$10,$10,$10
        .byte   $93,$07,$CC,$27,$00,$FF,$00,$24
        .byte   $01,$DD,$8E,$E4,$21,$DD,$00,$A5
        .byte   $32,$A6,$00,$A7,$2A,$DD,$14,$B5
        .byte   $00,$07,$25,$2E,$25,$32,$21,$34
        .byte   $25,$00,$0E,$25,$37,$00,$0D,$21
        .byte   $30,$00,$00,$B7,$8C,$00,$37,$0F
        .byte   $47,$65,$6E,$65,$72,$61,$54,$65
        .byte   $00,$4E,$65,$77,$00,$4D,$61,$70
        .byte   $8F,$00,$54,$2E,$00,$00,$B1,$8D
        .byte   $00,$54,$00,$C5,$32,$C6,$00,$C7
        .byte   $E4,$2A,$DD,$00,$C0,$32,$C1,$02
        .byte   $C2,$DD,$A8,$23,$A9,$01,$AA,$DE
        .byte   $22,$DD,$00,$D0,$32,$DD,$07,$D2
        .byte   $DD,$B8,$4E,$45,$58,$54,$BA,$9A
        .byte   $00,$FE,$05,$4D,$41,$50,$20,$BA
        .byte   $DD,$98,$00,$FF,$00,$C8,$23,$C9
        .byte   $00,$CA,$99,$01,$3E,$85,$00,$F8
        .byte   $99,$01,$3E,$04,$B8,$50,$4C,$41
        .byte   $59,$9A,$01,$3D,$04,$B8,$47,$41
        .byte   $4D,$45,$F0,$3A,$01,$3D,$05,$DD
        .byte   $DD,$DD,$DD,$DD,$DD,$9F,$01,$DE
        .byte   $F0,$3F,$01,$DE,$F0,$5A,$01,$DE
        .byte   $64,$BB,$9A,$01,$DE,$64,$CB,$9A
        .byte   $01,$DE,$00,$DB,$22,$DC,$00,$DF
        .byte   $98,$01,$3E,$63,$E9,$02,$EC,$EC
        .byte   $EF,$98,$01,$3E,$63,$F9,$02,$FC
        .byte   $FC,$FF,$9B,$01,$DE,$01,$DF,$DF
        .byte   $84,$02,$FD,$01,$DD,$E0,$32,$E1
        .byte   $00,$E2,$22,$DD,$22,$D9,$E4,$42
        .byte   $DD,$E4,$3F,$FF,$E4,$21,$46,$34
        .byte   $0A,$8B,$04,$17,$32,$18,$9F,$04
        .byte   $36,$9C,$04,$36,$03,$01,$18,$18
        .byte   $0A,$F0,$2A,$04,$17,$3F,$46,$34
        .byte   $58,$00,$46,$25,$4A,$00,$49,$83
        .byte   $04,$DF,$32,$46,$02,$58,$46,$4A
        .byte   $23,$8B,$9F,$04,$FD,$01,$4A,$46
        .byte   $99,$04,$FF,$03,$4A,$4A,$4A,$4A
        .byte   $9F,$05,$3D,$9B,$05,$3D,$9F,$05
        .byte   $39,$F0,$3E,$05,$39,$05,$46,$46
        .byte   $46,$46,$46,$46,$9F,$05,$DE,$F0
        .byte   $3F,$05,$DE,$F0,$5A,$05,$DE,$9F
        .byte   $05,$D9,$9F,$05,$D9,$9D,$05,$59
        .byte   $00,$4A,$9E,$05,$58,$9F,$07,$17
        .byte   $22,$46,$22,$03,$9A,$04,$DD,$04
        .byte   $46,$46,$4A,$4A,$4A,$E4,$42,$46
        .byte   $E4,$3F,$00,$FF,$00,$24,$01,$43
        .byte   $90,$E4,$22,$DC,$00,$00,$37,$01
        .byte   $00,$02,$26,$DC,$37,$11,$27,$DC
        .byte   $00,$21,$4A,$22,$12,$00,$23,$28
        .byte   $DC,$66,$04,$00,$05,$86,$00,$86
        .byte   $65,$05,$00,$0C,$29,$DC,$62,$14
        .byte   $01,$3F,$4F,$62,$19,$86,$00,$A6
        .byte   $85,$00,$A6,$00,$1C,$29,$DC,$0B
        .byte   $24,$1F,$2F,$DC,$DC,$5F,$6F,$2B
        .byte   $25,$26,$DC,$DC,$62,$29,$85,$00
        .byte   $C6,$00,$2C,$29,$DC,$01,$34,$0F
        .byte   $23,$DC,$08,$7F,$3B,$35,$DF,$58
        .byte   $AC,$AD,$3A,$3B,$85,$00,$E6,$00
        .byte   $3C,$29,$DC,$00,$30,$86,$00,$FF
        .byte   $00,$DF,$63,$A8,$01,$DF,$30,$8C
        .byte   $00,$FF,$23,$DC,$00,$31,$86,$01
        .byte   $1F,$00,$DF,$63,$B8,$01,$DF,$31
        .byte   $8C,$01,$1F,$22,$DC,$0A,$32,$33
        .byte   $DF,$DF,$58,$59,$DF,$5A,$33,$DF
        .byte   $DF,$62,$C9,$00,$5A,$87,$01,$45
        .byte   $27,$DC,$00,$36,$24,$37,$6D,$60
        .byte   $24,$37,$00,$38,$25,$DC,$02,$10
        .byte   $27,$28,$62,$40,$6D,$70,$62,$43
        .byte   $01,$27,$28,$27,$DC,$01,$27,$28
        .byte   $62,$50,$6D,$80,$62,$53,$8B,$01
        .byte   $9A,$62,$46,$6D,$90,$62,$49,$87
        .byte   $01,$9A,$00,$60,$39,$61,$00,$62
        .byte   $23,$DC,$17,$66,$49,$2A,$6D,$DC
        .byte   $73,$6F,$72,$72,$79,$DC,$62,$75
        .byte   $74,$DC,$79,$6F,$75,$2A,$72,$65
        .byte   $DC,$74,$6F,$22,$DC,$00,$67,$84
        .byte   $01,$FE,$0A,$66,$61,$72,$DC,$69
        .byte   $6E,$DC,$64,$65,$70,$74,$83,$02
        .byte   $17,$0A,$67,$65,$74,$DC,$61,$6E
        .byte   $6F,$74,$68,$65,$72,$85,$02,$1D
        .byte   $17,$6C,$6F,$61,$6E,$2E,$DC,$DC
        .byte   $43,$6F,$6D,$65,$DC,$62,$61,$63
        .byte   $6B,$DC,$61,$6E,$64,$DC,$73,$65
        .byte   $65,$87,$02,$1B,$06,$75,$73,$DC
        .byte   $77,$68,$65,$6E,$83,$02,$10,$84
        .byte   $02,$31,$83,$02,$6B,$03,$68,$65
        .byte   $61,$64,$87,$02,$1B,$0B,$61,$62
        .byte   $6F,$76,$65,$DC,$77,$61,$74,$65
        .byte   $72,$2E,$2D,$DC,$85,$02,$1D,$39
        .byte   $DC,$9F,$02,$9D,$89,$02,$9D,$0D
        .byte   $F0,$0C,$0F,$01,$0E,$13,$F1,$DC
        .byte   $EE,$CF,$CA,$CA,$DC,$EF,$92,$02
        .byte   $D5,$0C,$4C,$4F,$41,$4E,$53,$F1
        .byte   $DC,$FE,$DF,$DA,$DA,$DC,$FF,$8A
        .byte   $02,$95,$01,$DD,$DD,$9B,$02,$A2
        .byte   $03,$DD,$DD,$CC,$CC,$9B,$02,$A2
        .byte   $04,$CC,$CD,$DD,$DD,$63,$39,$64
        .byte   $07,$65,$CD,$CC,$DD,$CD,$CD,$CC
        .byte   $DD,$41,$DD,$CC,$00,$CC,$83,$03
        .byte   $82,$04,$DD,$DD,$CD,$DD,$CC,$83
        .byte   $03,$88,$01,$CC,$CC,$26,$DD,$84
        .byte   $03,$97,$00,$CD,$86,$03,$9B,$84
        .byte   $03,$95,$85,$03,$98,$01,$CD,$CD
        .byte   $83,$03,$AF,$01,$CC,$CC,$25,$00
        .byte   $01,$FF,$FF,$27,$DF,$87,$03,$C0
        .byte   $07,$00,$01,$07,$1F,$01,$04,$10
        .byte   $40,$23,$FF,$23,$00,$27,$DF,$8F
        .byte   $03,$E0,$E4,$43,$88,$37,$08,$9E
        .byte   $04,$3B,$9F,$04,$3A,$8C,$04,$3A
        .byte   $03,$48,$48,$08,$08,$86,$04,$A5
        .byte   $04,$08,$08,$08,$48,$48,$8D,$04
        .byte   $78,$05,$48,$48,$C8,$C8,$48,$48
        .byte   $86,$04,$C5,$06,$08,$48,$48,$C8
        .byte   $C8,$48,$48,$8C,$04,$BA,$23,$C8
        .byte   $0D,$48,$08,$48,$01,$08,$C8,$C8
        .byte   $48,$08,$48,$C8,$C8,$C8,$C8,$8C
        .byte   $04,$D9,$25,$C8,$01,$08,$01,$23
        .byte   $C8,$07,$01,$08,$C8,$C8,$C8,$C8
        .byte   $C8,$C8,$9F,$04,$FA,$8B,$04,$7A
        .byte   $07,$01,$01,$08,$08,$01,$08,$08
        .byte   $01,$83,$05,$0D,$08,$08,$08,$01
        .byte   $01,$08,$08,$01,$08,$08,$E4,$28
        .byte   $88,$95,$05,$59,$01,$08,$08,$9F
        .byte   $05,$7C,$F0,$25,$05,$7C,$3B,$06
        .byte   $84,$05,$DE,$22,$CB,$06,$C8,$CB
        .byte   $CB,$CB,$CB,$CB,$C8,$88,$06,$03
        .byte   $83,$06,$05,$22,$C8,$8B,$05,$FD
        .byte   $05,$C8,$CB,$CB,$CB,$CB,$C8,$8C
        .byte   $06,$0A,$00,$CB,$88,$05,$FD,$08
        .byte   $CB,$CB,$C8,$C8,$CB,$CB,$CB,$CB
        .byte   $C8,$8B,$06,$08,$07,$C8,$C8,$06
        .byte   $88,$88,$88,$88,$06,$8F,$06,$4C
        .byte   $04,$CB,$CB,$CB,$C8,$CB,$8C,$06
        .byte   $58,$09,$CB,$CB,$CB,$C8,$CB,$CB
        .byte   $CB,$CB,$CB,$CB,$2D,$C8,$85,$05
        .byte   $FD,$39,$C8,$9F,$06,$9D,$89,$06
        .byte   $9D,$00,$D8,$24,$18,$01,$D8,$C8
        .byte   $23,$D8,$01,$C8,$D8,$9F,$06,$D5
        .byte   $F0,$4D,$06,$95,$3A,$06,$E4,$41
        .byte   $88,$87,$03,$C0,$27,$01,$88,$03
        .byte   $D0,$0D,$03,$0F,$3F,$02,$08,$20
        .byte   $80,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $88,$00,$23,$8F,$07,$E0,$FF,$00
        .byte   $24,$01,$4E,$93,$E4,$22,$DC,$00
        .byte   $00,$37,$01,$00,$02,$26,$DC,$37
        .byte   $11,$27,$DC,$00,$21,$4A,$22,$12
        .byte   $00,$23,$28,$DC,$66,$04,$00,$05
        .byte   $86,$00,$86,$65,$05,$00,$0C,$29
        .byte   $DC,$62,$14,$01,$3F,$4F,$62,$19
        .byte   $86,$00,$A6,$85,$00,$A6,$00,$1C
        .byte   $29,$DC,$07,$24,$1F,$2F,$DC,$DC
        .byte   $5F,$6F,$2B,$86,$00,$C6,$85,$00
        .byte   $C6,$00,$2C,$29,$DC,$01,$34,$0F
        .byte   $23,$DC,$01,$7F,$3B,$86,$00,$E6
        .byte   $85,$00,$E6,$00,$3C,$29,$DC,$00
        .byte   $30,$86,$00,$FF,$06,$24,$31,$30
        .byte   $30,$30,$30,$30,$8C,$00,$FF,$23
        .byte   $DC,$00,$31,$86,$01,$1F,$8D,$01
        .byte   $1F,$28,$DC,$07,$32,$33,$DF,$DF
        .byte   $58,$59,$DF,$5A,$86,$01,$45,$87
        .byte   $01,$45,$27,$DC,$00,$36,$24,$37
        .byte   $6D,$60,$24,$37,$00,$38,$25,$DC
        .byte   $02,$10,$27,$28,$62,$40,$6D,$70
        .byte   $62,$43,$01,$27,$28,$27,$DC,$01
        .byte   $27,$28,$62,$50,$6D,$80,$62,$53
        .byte   $8B,$01,$9A,$62,$46,$6D,$90,$62
        .byte   $49,$87,$01,$9A,$00,$60,$39,$61
        .byte   $00,$62,$23,$DC,$11,$66,$48,$65
        .byte   $6C,$6C,$6F,$2C,$74,$68,$69,$73
        .byte   $DC,$69,$73,$DC,$74,$68,$65,$28
        .byte   $DC,$00,$67,$84,$01,$FE,$29,$DC
        .byte   $0F,$62,$61,$6E,$6B,$2E,$DC,$48
        .byte   $6F,$77,$DC,$63,$61,$6E,$DC,$77
        .byte   $65,$85,$02,$1D,$0C,$68,$65,$6C
        .byte   $70,$DC,$79,$6F,$75,$3F,$DC,$DC
        .byte   $49,$66,$83,$02,$47,$04,$DC,$6E
        .byte   $65,$65,$64,$89,$02,$19,$07,$6D
        .byte   $6F,$6E,$65,$79,$DC,$77,$65,$84
        .byte   $02,$36,$07,$6C,$6F,$61,$6E,$DC
        .byte   $79,$6F,$75,$8A,$02,$18,$85,$01
        .byte   $0D,$05,$2E,$DC,$DC,$41,$6C,$6C
        .byte   $84,$02,$50,$06,$68,$61,$76,$65
        .byte   $DC,$74,$6F,$87,$02,$1B,$01,$64
        .byte   $6F,$83,$02,$0D,$12,$70,$61,$79
        .byte   $DC,$24,$35,$30,$30,$DC,$65,$76
        .byte   $65,$72,$79,$DC,$79,$65,$61,$72
        .byte   $86,$02,$1C,$0A,$66,$6F,$72,$DC
        .byte   $6F,$6E,$6C,$79,$DC,$32,$31,$84
        .byte   $02,$B7,$09,$73,$2E,$DC,$DC,$57
        .byte   $68,$61,$74,$DC,$61,$86,$02,$9D
        .byte   $12,$65,$61,$6C,$21,$DC,$59,$6F
        .byte   $75,$DC,$77,$6F,$6E,$2A,$74,$DC
        .byte   $66,$69,$6E,$64,$84,$02,$6F,$00
        .byte   $73,$85,$02,$1D,$08,$6C,$69,$6B
        .byte   $65,$DC,$74,$68,$69,$73,$86,$02
        .byte   $B1,$08,$64,$61,$79,$2E,$DC,$57
        .byte   $68,$61,$74,$89,$02,$9C,$83,$02
        .byte   $51,$03,$73,$61,$79,$3F,$2E,$DC
        .byte   $05,$67,$DC,$DC,$DD,$DD,$66,$2D
        .byte   $DC,$63,$E8,$01,$DC,$DC,$63,$EC
        .byte   $06,$DC,$DC,$67,$DD,$DD,$CC,$CC
        .byte   $8E,$03,$42,$63,$F8,$01,$DC,$DC
        .byte   $63,$FC,$04,$DC,$DC,$67,$CC,$CD
        .byte   $90,$03,$40,$8C,$03,$31,$04,$CD
        .byte   $CC,$DD,$CD,$63,$39,$64,$03,$65
        .byte   $DD,$DD,$FF,$22,$00,$03,$FF,$FF
        .byte   $00,$00,$27,$DF,$87,$03,$C0,$87
        .byte   $03,$C0,$05,$FF,$00,$03,$03,$FF
        .byte   $FE,$8A,$03,$C6,$00,$FF,$83,$03
        .byte   $C4,$89,$03,$C6,$E4,$43,$88,$37
        .byte   $08,$9E,$04,$3B,$9F,$04,$3A,$8C
        .byte   $04,$3A,$03,$48,$48,$08,$08,$86
        .byte   $04,$A5,$04,$08,$08,$08,$48,$48
        .byte   $8D,$04,$78,$05,$48,$48,$C8,$C8
        .byte   $48,$48,$86,$04,$C5,$06,$08,$48
        .byte   $48,$C8,$C8,$48,$48,$8C,$04,$BA
        .byte   $23,$C8,$00,$48,$86,$04,$E5,$05
        .byte   $08,$48,$C8,$C8,$C8,$C8,$8C,$04
        .byte   $D9,$25,$C8,$00,$08,$25,$CB,$06
        .byte   $08,$C8,$C8,$C8,$C8,$C8,$C8,$92
        .byte   $04,$FA,$05,$C8,$C8,$C8,$C8,$C8
        .byte   $C8,$92,$05,$13,$05,$01,$01,$08
        .byte   $08,$01,$08,$86,$05,$45,$07,$08
        .byte   $01,$01,$08,$08,$01,$08,$08,$E4
        .byte   $28,$88,$95,$05,$59,$01,$08,$08
        .byte   $9F,$05,$7C,$F0,$25,$05,$7C,$3B
        .byte   $06,$84,$05,$DE,$29,$CB,$06,$C8
        .byte   $CB,$CB,$C8,$CB,$CB,$CB,$28,$C8
        .byte   $85,$05,$FD,$29,$C8,$87,$06,$08
        .byte   $85,$06,$0F,$01,$CB,$CB,$89,$05
        .byte   $FD,$84,$06,$2C,$01,$C8,$C8,$89
        .byte   $06,$30,$0A,$CB,$C8,$C8,$C8,$C8
        .byte   $06,$88,$88,$88,$88,$06,$8C,$06
        .byte   $08,$08,$CB,$CB,$CB,$CB,$C8,$CB
        .byte   $CB,$CB,$C8,$8E,$06,$59,$04,$CB
        .byte   $CB,$C8,$C8,$CB,$8D,$06,$69,$07
        .byte   $C8,$C8,$06,$88,$88,$88,$88,$06
        .byte   $91,$06,$66,$0D,$CB,$CB,$C8,$CB
        .byte   $CB,$CB,$CB,$C8,$06,$88,$88,$88
        .byte   $88,$06,$8B,$06,$90,$8A,$06,$84
        .byte   $0E,$CB,$C8,$CB,$06,$88,$88,$88
        .byte   $88,$06,$CB,$CB,$CB,$CB,$CB,$C8
        .byte   $8E,$06,$AE,$02,$CB,$CB,$CB,$91
        .byte   $06,$3B,$05,$CB,$CB,$CB,$CB,$CB
        .byte   $C8,$91,$06,$B3,$0E,$C8,$CB,$CB
        .byte   $CB,$C8,$CB,$CB,$CB,$CB,$C8,$C8
        .byte   $C8,$C8,$C8,$C8,$98,$06,$14,$84
        .byte   $06,$19,$22,$06,$85,$07,$4F,$9F
        .byte   $07,$3B,$95,$07,$3B,$91,$07,$31
        .byte   $3A,$06,$01,$88,$88,$85,$03,$C0
        .byte   $01,$FF,$FF,$27,$01,$87,$07,$C0
        .byte   $87,$07,$C0,$07,$FF,$01,$03,$03
        .byte   $FF,$FC,$F8,$F8,$88,$07,$C8,$05
        .byte   $FF,$FF,$FF,$00,$00,$00,$88,$00
        .byte   $23,$FF,$00,$24,$01,$C9,$96,$E4
        .byte   $49,$DC,$00,$A0,$2D,$A1,$00,$A2
        .byte   $2F,$DC,$00,$B0,$23,$DE,$05,$07
        .byte   $12,$01,$10,$08,$13,$23,$DE,$00
        .byte   $B2,$94,$00,$5A,$05,$47,$52,$41
        .byte   $50,$68,$53,$94,$00,$75,$00,$C0
        .byte   $2D,$C1,$00,$C2,$E4,$2C,$DC,$00
        .byte   $C3,$33,$C4,$00,$C5,$24,$DC,$05
        .byte   $D0,$D1,$D1,$D2,$DC,$D3,$33,$DD
        .byte   $00,$D5,$24,$DC,$03,$D3,$80,$81
        .byte   $D4,$9C,$01,$06,$01,$90,$91,$9D
        .byte   $01,$25,$01,$82,$83,$9D,$01,$25
        .byte   $01,$92,$93,$9D,$01,$25,$01,$84
        .byte   $85,$9D,$01,$25,$01,$94,$95,$9D
        .byte   $01,$25,$01,$86,$87,$9D,$01,$25
        .byte   $01,$96,$97,$9D,$01,$25,$01,$88
        .byte   $89,$9D,$01,$25,$01,$98,$99,$9D
        .byte   $01,$25,$01,$8A,$8B,$9D,$01,$25
        .byte   $01,$9A,$9B,$9D,$01,$25,$01,$DE
        .byte   $DE,$9D,$01,$25,$01,$A0,$A1,$9D
        .byte   $01,$25,$01,$AA,$AB,$9D,$01,$25
        .byte   $05,$A2,$A3,$D4,$DC,$D3,$C6,$48
        .byte   $C6,$C7,$00,$C6,$85,$01,$1C,$03
        .byte   $D5,$D6,$D6,$D7,$9B,$01,$06,$24
        .byte   $DC,$00,$E3,$33,$E4,$00,$E5,$E4
        .byte   $62,$DC,$2F,$FF,$04,$00,$FF,$FF
        .byte   $00,$00,$8B,$03,$C5,$06,$FC,$FC
        .byte   $7C,$00,$FE,$FE,$BE,$8C,$03,$C4
        .byte   $00,$00,$89,$03,$D3,$E4,$49,$01
        .byte   $2F,$41,$90,$04,$3A,$23,$81,$25
        .byte   $98,$23,$81,$9F,$04,$59,$91,$04
        .byte   $59,$9E,$04,$4B,$3C,$01,$35,$18
        .byte   $24,$01,$23,$81,$01,$01,$18,$33
        .byte   $01,$86,$04,$FC,$01,$83,$83,$9F
        .byte   $05,$05,$9D,$05,$05,$01,$03,$03
        .byte   $9F,$05,$45,$9D,$05,$05,$01,$43
        .byte   $43,$9F,$05,$85,$9D,$05,$05,$01
        .byte   $C3,$C3,$9F,$05,$C5,$F0,$3F,$05
        .byte   $C5,$F0,$5D,$05,$45,$9F,$05,$03
        .byte   $9F,$05,$63,$F0,$24,$05,$43,$33
        .byte   $41,$F0,$25,$04,$FC,$9F,$04,$E2
        .byte   $E4,$5D,$01,$2F,$00,$00,$FF,$85
        .byte   $03,$D1,$28,$00,$22,$FC,$04,$7C
        .byte   $02,$FE,$FE,$3E,$8A,$07,$C8,$00
        .byte   $FF,$2B,$00,$FF,$00,$24,$01,$2B
        .byte   $98,$E4,$40,$B6,$00,$A5,$3B,$A6
        .byte   $03,$A7,$B6,$B6,$B5,$27,$00,$0C
        .byte   $AE,$AC,$C5,$CA,$00,$C9,$C8,$C4
        .byte   $C7,$C8,$AC,$C4,$CB,$26,$00,$00
        .byte   $B7,$8A,$00,$5F,$0C,$BE,$BC,$D5
        .byte   $DA,$00,$D9,$D8,$D4,$D7,$D8,$BC
        .byte   $D4,$DB,$8A,$00,$77,$3B,$7C,$85
        .byte   $00,$9E,$05,$5A,$4F,$4E,$49,$4E
        .byte   $47,$33,$7C,$93,$00,$9E,$62,$21
        .byte   $23,$7C,$00,$5B,$88,$00,$BA,$64
        .byte   $62,$00,$5B,$26,$7C,$01,$5A,$7C
        .byte   $64,$24,$8B,$00,$F7,$64,$67,$89
        .byte   $01,$08,$00,$29,$62,$48,$8C,$00
        .byte   $F6,$64,$6C,$89,$01,$08,$01,$71
        .byte   $43,$63,$29,$01,$7C,$5B,$97,$00
        .byte   $DA,$02,$72,$3D,$3E,$63,$29,$98
        .byte   $01,$59,$62,$75,$00,$55,$8C,$00
        .byte   $F6,$64,$0A,$89,$01,$08,$03,$21
        .byte   $4F,$74,$51,$8C,$00,$F6,$01,$0F
        .byte   $10,$62,$0B,$00,$4F,$88,$01,$09
        .byte   $00,$72,$64,$2E,$99,$01,$58,$90
        .byte   $00,$B2,$62,$11,$0A,$7C,$7C,$5B
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$5A
        .byte   $9F,$00,$D1,$64,$33,$84,$00,$F8
        .byte   $62,$5F,$84,$00,$9E,$62,$14,$02
        .byte   $7C,$7C,$5B,$33,$7C,$00,$5A,$92
        .byte   $00,$9E,$63,$38,$08,$36,$37,$5B
        .byte   $7C,$7C,$7C,$5F,$60,$61,$9E,$00
        .byte   $9E,$85,$02,$5D,$62,$17,$85,$00
        .byte   $F7,$04,$5E,$7C,$5C,$5D,$7C,$65
        .byte   $3C,$00,$78,$8A,$02,$38,$0C,$1F
        .byte   $20,$7C,$7C,$7C,$5B,$7C,$7C,$7C
        .byte   $5E,$7C,$5C,$5D,$92,$02,$50,$64
        .byte   $1A,$88,$02,$A8,$65,$43,$F0,$2B
        .byte   $02,$77,$3A,$7C,$F0,$22,$00,$9E
        .byte   $00,$C5,$3B,$C6,$00,$C7,$E4,$40
        .byte   $B6,$E4,$3F,$7C,$E4,$40,$8A,$3D
        .byte   $4A,$02,$8A,$8A,$4A,$27,$D8,$23
        .byte   $CB,$00,$D8,$27,$CB,$26,$D8,$9F
        .byte   $04,$5E,$83,$04,$5E,$3B,$15,$85
        .byte   $04,$9E,$25,$D9,$33,$15,$93,$04
        .byte   $9E,$22,$95,$84,$04,$EE,$88,$04
        .byte   $BA,$05,$95,$95,$95,$95,$95,$95
        .byte   $87,$04,$EB,$05,$15,$95,$95,$95
        .byte   $95,$95,$9B,$04,$F7,$22,$06,$9C
        .byte   $04,$F6,$06,$06,$95,$95,$95,$95
        .byte   $15,$95,$98,$04,$DA,$05,$06,$06
        .byte   $95,$95,$95,$95,$99,$05,$59,$01
        .byte   $95,$95,$9F,$05,$35,$9D,$05,$35
        .byte   $00,$95,$9D,$05,$54,$90,$04,$B2
        .byte   $89,$05,$14,$03,$15,$15,$15,$95
        .byte   $9F,$04,$D1,$89,$05,$D3,$22,$95
        .byte   $91,$05,$FE,$8D,$04,$E5,$97,$06
        .byte   $1E,$06,$95,$95,$15,$15,$15,$95
        .byte   $95,$93,$06,$5D,$91,$06,$51,$88
        .byte   $05,$14,$03,$95,$15,$95,$95,$92
        .byte   $06,$70,$0C,$95,$95,$15,$15,$15
        .byte   $95,$15,$15,$15,$95,$15,$95,$95
        .byte   $95,$06,$90,$01,$95,$95,$9A,$06
        .byte   $A8,$39,$15,$9F,$06,$7D,$F0,$24
        .byte   $05,$DD,$3C,$4A,$E4,$40,$8A,$E4
        .byte   $3F,$15,$FF,$00,$24,$01,$1A,$9A
        .byte   $4F,$5B,$5C,$4F,$5C,$5B,$00,$C3
        .byte   $3D,$C4,$01,$C5,$D3,$29,$00,$0E
        .byte   $03,$09,$14,$19,$00,$05,$16,$01
        .byte   $0C,$15,$01,$14,$09,$0F,$0E,$24
        .byte   $00,$00,$D5,$8A,$00,$60,$0E,$43
        .byte   $49,$54,$59,$00,$45,$76,$41,$4C
        .byte   $55,$41,$54,$49,$4F,$4E,$86,$00
        .byte   $7A,$3D,$DD,$03,$D5,$D3,$20,$2D
        .byte   $2B,$1E,$01,$2E,$19,$8B,$00,$C2
        .byte   $E0,$24,$2E,$21,$D5,$D3,$22,$50
        .byte   $55,$42,$4C,$49,$43,$DC,$4F,$50
        .byte   $49,$4E,$49,$4F,$4E,$1A,$DC,$53
        .byte   $54,$41,$54,$49,$53,$54,$49,$43
        .byte   $53,$DC,$DC,$23,$D5,$D3,$22,$2D
        .byte   $DC,$00,$1A,$2C,$DC,$83,$00,$FE
        .byte   $6C,$70,$01,$6D,$1A,$65,$E0,$04
        .byte   $DC,$DC,$DC,$DC,$DC,$F0,$25,$00
        .byte   $FC,$24,$DC,$04,$25,$DC,$22,$0E
        .byte   $1C,$84,$01,$0C,$66,$E6,$02,$DC
        .byte   $DC,$24,$95,$01,$3B,$62,$ED,$62
        .byte   $CD,$91,$01,$57,$01,$17,$18,$95
        .byte   $01,$0B,$02,$83,$81,$82,$8C,$01
        .byte   $04,$68,$F0,$86,$01,$1A,$02,$DD
        .byte   $83,$84,$2A,$1F,$0F,$2F,$1B,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$23,$90,$00,$9F
        .byte   $0E,$22,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$23
        .byte   $90,$00,$BF,$00,$1C,$63,$8C,$00
        .byte   $9F,$8B,$01,$16,$6D,$60,$96,$01
        .byte   $50,$89,$01,$07,$66,$A6,$8C,$01
        .byte   $38,$00,$25,$F0,$20,$01,$46,$89
        .byte   $01,$07,$2C,$6F,$93,$02,$7E,$69
        .byte   $B0,$9B,$00,$FC,$00,$BA,$97,$02
        .byte   $79,$67,$C0,$F0,$2B,$01,$39,$8B
        .byte   $02,$85,$67,$C8,$87,$01,$19,$01
        .byte   $24,$29,$2B,$1F,$01,$2F,$1D,$8B
        .byte   $03,$62,$01,$2F,$25,$F0,$20,$00
        .byte   $9F,$00,$E3,$3D,$E4,$00,$E5,$32
        .byte   $FF,$23,$00,$87,$03,$CF,$04,$FF
        .byte   $00,$44,$3C,$30,$83,$03,$E0,$27
        .byte   $FF,$23,$C3,$23,$3F,$27,$FF,$E4
        .byte   $3F,$C6,$E4,$20,$58,$3D,$98,$9F
        .byte   $04,$5F,$01,$58,$58,$3D,$83,$01
        .byte   $58,$58,$3D,$86,$02,$58,$58,$86
        .byte   $25,$0B,$00,$05,$26,$0B,$01,$86
        .byte   $05,$29,$0B,$01,$05,$05,$83,$04
        .byte   $DE,$2D,$05,$8D,$05,$01,$83,$04
        .byte   $DE,$2D,$04,$86,$05,$01,$00,$C5
        .byte   $25,$85,$99,$04,$FE,$8E,$05,$38
        .byte   $00,$8B,$23,$85,$8D,$05,$0C,$00
        .byte   $0B,$9C,$05,$3B,$03,$05,$05,$05
        .byte   $05,$8A,$04,$FC,$00,$0B,$99,$05
        .byte   $08,$01,$86,$86,$9C,$05,$04,$0E
        .byte   $83,$86,$86,$86,$86,$86,$86,$86
        .byte   $86,$86,$86,$86,$86,$86,$86,$91
        .byte   $05,$D0,$2D,$83,$93,$05,$B0,$2C
        .byte   $86,$24,$04,$F0,$20,$05,$16,$04
        .byte   $05,$05,$05,$05,$05,$94,$04,$FC
        .byte   $06,$04,$04,$04,$04,$04,$04,$04
        .byte   $8C,$05,$98,$00,$8B,$F0,$20,$05
        .byte   $86,$89,$05,$07,$2C,$84,$03,$86
        .byte   $58,$58,$86,$8B,$05,$A4,$03,$05
        .byte   $05,$86,$85,$29,$04,$9B,$04,$FC
        .byte   $05,$04,$05,$05,$05,$05,$05,$92
        .byte   $06,$BE,$07,$04,$04,$04,$04,$04
        .byte   $04,$04,$04,$97,$06,$59,$93,$05
        .byte   $91,$9C,$07,$05,$3C,$86,$F0,$21
        .byte   $04,$9F,$3E,$58,$3F,$00,$02,$38
        .byte   $44,$08,$83,$07,$DF,$28,$00,$87
        .byte   $03,$F0,$27,$00,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$BF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$10,$00
        .byte   $00,$00,$80,$00,$00,$01,$00,$00
        .byte   $00,$44,$00,$00,$00,$50,$00,$00
        .byte   $00,$10,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$20,$00,$00,$04,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$7F,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$04
        .byte   $00,$20,$00,$00,$20,$00,$08,$00
        .byte   $20,$00,$00,$10,$80,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $80,$00,$00,$40,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $EF,$FF,$7F,$FF,$DF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$20,$00
        .byte   $54,$20,$00,$20,$01,$50,$00,$00
        .byte   $08,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$12,$00,$00,$00,$FF,$FF
        .byte   $FF,$EF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$7F,$DF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00
        .byte   $00,$00,$00,$00,$80,$40,$00,$02
        .byte   $00,$01,$80,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$10,$00,$00
        .byte   $00,$00,$02,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$DF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FD,$FD,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$60,$10
        .byte   $20,$00,$00,$00,$00,$00,$00,$00
        .byte   $22,$08,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$04,$00
        .byte   $00,$00,$00,$80,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$BF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$BF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00
        .byte   $12,$00,$00,$00,$20,$80,$00,$00
        .byte   $04,$02,$00,$00,$40,$80,$00,$00
        .byte   $00,$00,$04,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FB,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$22,$01
        .byte   $00,$00,$00,$20,$02,$40,$00,$00
        .byte   $00,$00,$00,$00,$00,$08,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$04,$00,$40,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$DF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$DF,$FF,$7F,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$10,$80
        .byte   $60,$00,$20,$00,$08,$00,$08,$00
        .byte   $00,$00,$00,$00,$02,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$08,$00
        .byte   $00,$00,$00,$00,$10,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$37,$DF,$DF,$DF,$F7,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$24,$0C
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $01,$04,$00,$40,$00,$80,$00,$00
        .byte   $00,$10,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$04,$00,$00,$08,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$7F,$FF,$FF,$FF,$FF,$BF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$10,$00
        .byte   $00,$12,$01,$00,$00,$00,$00,$04
        .byte   $04,$10,$10,$00,$00,$10,$00,$00
        .byte   $01,$00,$00,$00,$00,$00,$00,$00
        .byte   $02,$04,$00,$00,$10,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $7F,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$EF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$03,$80
        .byte   $00,$00,$00,$40,$40,$20,$00,$00
        .byte   $02,$02,$00,$00,$00,$40,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$40,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$F7,$FF
        .byte   $FF,$FF,$FF,$7F,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00
        .byte   $00,$00,$00,$02,$00,$00,$00,$81
        .byte   $00,$00,$00,$80,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$F7,$FB,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$0C,$00
        .byte   $00,$00,$00,$00,$00,$04,$00,$00
        .byte   $00,$00,$00,$00,$00,$08,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$20,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$7F,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$40,$08
        .byte   $00,$08,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$05,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$20
        .byte   $00,$00,$08,$00,$80,$20,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FD,$FF,$FF,$FF,$BF,$FF
        .byte   $FF,$FF,$FF,$EF,$FF,$FF,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$04,$90
        .byte   $20,$08,$00,$01,$00,$40,$00,$00
        .byte   $00,$00,$01,$00,$00,$02,$10,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00
