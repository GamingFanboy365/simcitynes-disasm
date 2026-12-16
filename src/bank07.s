; PRG bank $07 (8 KiB). Window and sprite helpers, far-called mostly from bank $09.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Bank07Start, SetNameTextPtr, CalcWindowRowAddr, QueueNameRow
.export UpdateToolStates, CannotAfford, AffordToolCosts, ChooseLineTile
.export Tool1JoinsSideways, Tool1JoinsUpDown, Tool3JoinsSideways
.export Tool3JoinsUpDown, Tool2JoinsSideways, Tool2JoinsUpDown
.export CheckBuildSite, CanBuildOver, SpendFunds, TitleScreen, RunTitleState
.export TitleNextState, TitleWaitForPress, TitleDrawStartMenu
.export TitleStartMenu, StartTypeToRow, RowToStartType, DrawStartMenuCursor
.export StartMenuCursorY, LoanScreenInit, LoanScreenStep, RunLoanState
.export LoanClearChoice, LoanAskYesNo, DrawSpriteList, LoanGrant
.export LoanAnimate, DrawLoanChoiceSprites, LoanDeclined, LoanWait
.export DrawLoanPaymentsLeft, BigDigitTop, BigDigitBottom, LoanWaitForButton
.export QueuePpuAndRamData, DrawLoanSprites, LoanExtraSprites, LoanAnimY
.export GraphScreenInit, GraphScreenStep, DrawStartYearSprites
.export StartYearSprites, GraphButtonPress, DrawNextGraphColumn
.export GraphBarHeight, GraphSeriesTiles, GraphBarTiles, GraphBarAttrs
.export QueueGraphBar, DrawGraphYearLabels, GraphLabelAttrHeader
.export GraphLabelHeader, GraphStartYear, AddToGraphYear, AddToDecimalDigit
.export GraphYearOnesTiles, ToDecimal, DecPowersHi, DecPowersMid
.export DecPowersLo, WaitQueuesEmpty, BudgetScreenStep, OpenLoanScreen
.export CompareBudgetTotals, StoreBudgetValues, MoveBudgetCursor
.export SetBudgetCursor, BudgetCursorY, BudgetCursorX, DrawIdleTimerSprites
.export BudgetTimerSprites, BudgetTickSprites, UpdateHoldCount
.export BlinkBudgetSprite, BlinkPalettes, DrawCornerSprites
.export DrawMarkerSprites, DrawSpriteListCopy, DrawValueList, ValueListRows
.export ClearNameBuffers, SetOptionCursor, OptionCursorX, OptionCursorY
.export OptionGroupOfItem, DrawFixedSprites, FixedSprites, SetDigitArrowTile
.export DigitArrowSlots, DrawYear, QueueYearDigitsMapped, QueueYearDigits
.export QueueRamData, ToDecimalCopy, DecPowersHiCopy, DecPowersMidCopy
.export DecPowersLoCopy, HideFirstFourSprites, Bank07Leftover

; Labels other banks may use (they are auto-imported there).

.segment "BANK07"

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
        stx     $051A
        lda     #$B5
        sta     $DA
        lda     #$05
        sta     $DB
        rts

; From the scroll position ($3D,$3E) works out the nametable address (tmp0) of a 10-tile row near the bottom of the view; tmp2 = tiles before the wrap, tmp2+1 = tiles after it
CalcWindowRowAddr:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     @L8026
        sbc     #$1E
@L8026:  sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$02
        cmp     #$20
        bcc     @L8034
        sbc     #$20
@L8034:  sta     tmp0
        clc
        adc     #$09
        cmp     #$20
        bcc     @L804A
        sbc     #$1F
        sta     tmp2+1
        lda     #$0A
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @L8052
@L804A:  lda     #$0A
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@L8052:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @L8068
        inx
@L8068:  sta     tmp0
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
@L8086:  lda     $051A
        bne     @L808F
        lda     #$20
        bne     @L8095
@L808F:  lda     ($DA),y
        dec     $051A
        iny
@L8095:  sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @L8086
        lda     tmp2+1
        beq     @L80BE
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
        jmp     @L8086

@L80BE:  stx     ppu_queue_write
        rts

; For tools 0-13 builds 2 bits each (can't afford; is the selected tool $B1) into $AD-$B0, bit 1 set when $0616-$0619 are all 0; sets $AC to $FF if anything changed
UpdateToolStates:
        lda     #$00
        sta     tmp0
        sta     tmp0+1
        sta     tmp2
        sta     tmp2+1
        tax
@L80CC:  jsr     CannotAfford
        php
        rol     tmp0
        rol     tmp0+1
        rol     tmp2
        rol     tmp2+1
        plp
        bcc     @L80DE
        clc
        bcc     @L80E6
@L80DE:  cpx     $B1
        bne     @L80E5
        sec
        bcs     @L80E6
@L80E5:  clc
@L80E6:  rol     tmp0
        rol     tmp0+1
        rol     tmp2
        rol     tmp2+1
        inx
        cpx     #$0E
        bcc     @L80CC
        lda     building_slots
        ora     building_slots+1
        ora     building_slots+2
        ora     building_slots+3
        beq     @L810A
        lda     tmp0
        and     #$FD
        sta     tmp0
        jmp     @L8110

@L810A:  lda     tmp0
        ora     #$02
        sta     tmp0
@L8110:  lda     tmp0
        cmp     tool_states
        bne     @L8129
        lda     tmp0+1
        cmp     tool_states+1
        bne     @L8129
        lda     tmp2
        cmp     tool_states+2
        bne     @L8129
        lda     tmp2+1
        cmp     tool_states+3
        bne     @L8129
        rts

@L8129:  lda     tmp0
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
        bne     @L815D
        txa
        pha
        asl     a
        tax
        lda     AffordToolCosts+1,x
        cmp     funds+1
        bcc     @L815B
        bne     @L815F
        lda     AffordToolCosts,x
        cmp     funds
        bcc     @L815B
        bne     @L815F
@L815B:  pla
        tax
@L815D:  clc
        rts

@L815F:  pla
        tax
        sec
        rts

; Used only by CannotAfford. 16 little-endian costs indexed by tool: 1, 10, 5, 20, 10, 100, 100, 100, 500, 500, 3000, 3000, 5000, 0, 5000, 10000
AffordToolCosts:
        .byte   $01,$00,$0A,$00,$05,$00,$14,$00
        .byte   $0A,$00,$64,$00,$64,$00,$64,$00
        .byte   $F4,$01,$F4,$01,$B8,$0B,$B8,$0B
        .byte   $88,$13,$00,$00,$88,$13,$10,$27
; Picks the tile ($CA) for line tool $B7 laid over tile $C7 (crossings $B7-$BC, $E0-$EC by neighbours), adds bulldozing to $34 and charges with SpendFunds; carry set if not allowed. Tentative: roads, rails and power lines
ChooseLineTile:
        lda     cursor_tile
        cmp     #$90
        beq     @L81BA
        cmp     #$BD
        beq     @L81C5
        cmp     #$FE
        bne     @L8194
        sec
        bcs     @L81C5
@L8194:  lda     option_flags
        lsr     a
        bcc     @L81C8
        lda     cursor_tile
        cmp     #$B2
        bcc     @L81C8
        cmp     #$B5
        bcc     @L81B4
        cmp     #$BE
        bcc     @L81C8
        cmp     #$E0
        bcc     @L81B4
        cmp     #$E7
        bcc     @L81C8
        cmp     #$EB
        bcs     @L81C8
@L81B4:  inc     tool_cost
        bne     @L81BA
        inc     tool_cost+1
@L81BA:  jsr     SpendFunds
        bcs     @L81C4
        lda     #$FF
        sta     place_tile
        clc
@L81C4:  rts

@L81C5:  jmp     @L824B

@L81C8:  lda     tool
        cmp     #$01
        bne     @L81D1
        jmp     @L81DB

@L81D1:  cmp     #$03
        bne     @L81D8
        jmp     @L8200

@L81D8:  jmp     @L8225

@L81DB:  lda     cursor_tile
        cmp     #$9C
        bne     @L81E5
        lda     #$B8
        bne     @L8245
@L81E5:  cmp     #$9D
        bne     @L81ED
        lda     #$B7
        bne     @L8245
@L81ED:  cmp     #$A7
        bne     @L81F5
        lda     #$B9
        bne     @L8245
@L81F5:  cmp     #$A8
        beq     @L81FC
        jmp     @L8283

@L81FC:  lda     #$BA
        bne     @L8245
@L8200:  lda     cursor_tile
        cmp     #$91
        bne     @L820A
        lda     #$B7
        bne     @L8245
@L820A:  cmp     #$92
        bne     @L8212
        lda     #$B8
        bne     @L8245
@L8212:  cmp     #$A7
        bne     @L821A
        lda     #$BB
        bne     @L8245
@L821A:  cmp     #$A8
        beq     @L8221
        jmp     @L8283

@L8221:  lda     #$BC
        bne     @L8245
@L8225:  lda     cursor_tile
        cmp     #$91
        bne     @L822F
        lda     #$BA
        bne     @L8245
@L822F:  cmp     #$92
        bne     @L8237
        lda     #$B9
        bne     @L8245
@L8237:  cmp     #$9C
        bne     @L823F
        lda     #$BC
        bne     @L8245
@L823F:  cmp     #$9D
        bne     @L8283
        lda     #$BB
@L8245:  sta     place_tile
        jsr     SpendFunds
        rts

@L824B:  dec     cursor_map_ptr+1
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
        bne     @L8285
        pla
        jsr     Tool1JoinsSideways
        bcs     @L82BD
        pla
        jsr     Tool1JoinsSideways
        bcs     @L82BE
        pla
        jsr     Tool1JoinsUpDown
        bcs     @L82D2
        pla
        jsr     Tool1JoinsUpDown
        bcs     @L82D3
@L8283:  sec
        rts

@L8285:  cmp     #$03
        bne     @L82A3
        pla
        jsr     Tool3JoinsSideways
        bcs     @L82E5
        pla
        jsr     Tool3JoinsSideways
        bcs     @L82E6
        pla
        jsr     Tool3JoinsUpDown
        bcs     @L82F0
        pla
        jsr     Tool3JoinsUpDown
        bcs     @L82F1
        bcc     @L8283
@L82A3:  pla
        jsr     Tool2JoinsSideways
        bcs     @L82F9
        pla
        jsr     Tool2JoinsSideways
        bcs     @L82FA
        pla
        jsr     Tool2JoinsUpDown
        bcs     @L8304
        pla
        jsr     Tool2JoinsUpDown
        bcs     @L8305
        bcc     @L8283
@L82BD:  pla
@L82BE:  pla
        pla
        lda     cursor_tile
        cmp     #$FE
        bne     @L82CA
        lda     #$EB
        bne     @L82CC
@L82CA:  lda     #$E0
@L82CC:  sta     place_tile
        jsr     SpendFunds
        rts

@L82D2:  pla
@L82D3:  lda     cursor_tile
        cmp     #$FE
        bne     @L82DD
        lda     #$EC
        bne     @L82DF
@L82DD:  lda     #$E1
@L82DF:  sta     place_tile
        jsr     SpendFunds
        rts

@L82E5:  pla
@L82E6:  pla
        pla
        lda     #$E2
        sta     place_tile
        jsr     SpendFunds
        rts

@L82F0:  pla
@L82F1:  lda     #$E3
        sta     place_tile
        jsr     SpendFunds
        rts

@L82F9:  pla
@L82FA:  pla
        pla
        lda     #$E4
        sta     place_tile
        jsr     SpendFunds
        rts

@L8304:  pla
@L8305:  lda     #$E5
        sta     place_tile
        jsr     SpendFunds
        rts

; Carry set if tile A joins a tool-1 line from the left or right ($91-$9B, $B7, $BA, $E0, $EB)
Tool1JoinsSideways:
        cmp     #$91
        bcc     L8325
        cmp     #$9C
        bcc     L8327
        cmp     #$B7
        beq     L8327
        cmp     #$BA
        beq     L8327
        cmp     #$E0
        beq     L8327
        cmp     #$EB
        beq     L8327
L8325:  clc
        rts

L8327:  sec
        rts

; Carry set if tile A joins a tool-1 line from above or below ($91-$9B, $B8, $B9, $E1, $EC)
Tool1JoinsUpDown:
        cmp     #$91
        bcc     L8325
        cmp     #$9C
        bcc     L8327
        cmp     #$B8
        beq     L8327
        cmp     #$B9
        beq     L8327
        cmp     #$E1
        beq     L8327
        cmp     #$EC
        beq     L8327
        bne     L8325
; Carry set if tile A joins a tool-3 line from the left or right ($9C-$A6, $B8, $BC, $E2)
Tool3JoinsSideways:
        cmp     #$9C
        bcc     L8357
        cmp     #$A7
        bcc     L8359
        cmp     #$B8
        beq     L8359
        cmp     #$BC
        beq     L8359
        cmp     #$E2
        beq     L8359
L8357:  clc
        rts

L8359:  sec
        rts

; Carry set if tile A joins a tool-3 line from above or below ($9C-$A6, $B7, $BB, $E3)
Tool3JoinsUpDown:
        cmp     #$9C
        bcc     L8357
        cmp     #$A7
        bcc     L8359
        cmp     #$B7
        beq     L8359
        cmp     #$BB
        beq     L8359
        cmp     #$E3
        beq     L8359
        bne     L8357
; Carry set if tile A joins a tool-2 line from the left or right (below $90, $A7-$B1, $B9, $BB, $E4)
Tool2JoinsSideways:
        cmp     #$90
        bcc     L838B
        cmp     #$A7
        bcc     L8389
        cmp     #$B2
        bcc     L838B
        cmp     #$B9
        beq     L838B
        cmp     #$BB
        beq     L838B
        cmp     #$E4
        beq     L838B
L8389:  clc
        rts

L838B:  sec
        rts

; Carry set if tile A joins a tool-2 line from above or below (below $90, $A7-$B1, $BA, $BC, $E5)
Tool2JoinsUpDown:
        cmp     #$90
        bcc     L838B
        cmp     #$A7
        bcc     L8389
        cmp     #$B2
        bcc     L838B
        cmp     #$BA
        beq     L838B
        cmp     #$BC
        beq     L838B
        cmp     #$E5
        beq     L838B
        bne     L8389
; Checks each footprint tile listed at ($C5) (offsets from ($C1), $80 ends) with CanBuildOver, then charges $34/$35 with SpendFunds; carry set if blocked or too dear. Skips all checks when $060A bit 4 is set
CheckBuildSite:
        lda     #$FF
        sta     place_tile
        lda     option_flags
        and     #$10
        beq     @L83B4
        clc
        rts

@L83B4:  ldy     #$00
@L83B6:  sty     tmp0
        lda     (footprint_ptr),y
        cmp     #$80
        beq     @L83CA
        tay
        lda     (cursor_map_ptr),y
        jsr     CanBuildOver
        ldy     tmp0
        iny
        bcc     @L83B6
@L83C9:  rts

@L83CA:  jsr     SpendFunds
        bcs     @L83C9
        rts

; A = map tile. Carry set if the selected tool ($B7) can't be placed over it; adds 1 to $34/$35 for tiles that need bulldozing (only allowed when $060A bit 0 is set)
CanBuildOver:
        pha
        lda     tool
        cmp     #$0D
        bne     @L83E1
        ldy     chosen_slot
        lda     building_slots,y
        cmp     #$05
        beq     @L8441
@L83E1:  pla
        cmp     #$90
        bcc     @L843F
        cmp     #$90
        beq     @L842C
        pha
        lda     option_flags
        lsr     a
        bcc     @L843E
        lda     tool
        cmp     #$0D
        bne     @L8401
        ldy     chosen_slot
        lda     building_slots,y
        cmp     #$0E
        beq     @L8453
@L8401:  pla
@L8402:  ldy     tool
        cpy     #$04
        beq     @L8410
        cmp     #$A7
        bcc     @L843F
        cmp     #$B2
        bcc     @L8436
@L8410:  cmp     #$B4
        bcc     @L842E
        beq     @L8426
        cmp     #$BE
        bcc     @L843F
        cmp     #$E0
        bcc     @L8426
        cmp     #$E7
        bcc     @L843F
        cmp     #$EB
        bcs     @L843F
@L8426:  inc     tool_cost
        bne     @L842C
        inc     tool_cost+1
@L842C:  clc
        rts

@L842E:  lda     tool
        cmp     #$04
        bne     @L8426
        beq     @L843F
@L8436:  lda     tool
        cmp     #$02
        bne     @L8426
        beq     @L843F
@L843E:  pla
@L843F:  sec
        rts

@L8441:  pla
        cmp     #$BD
        bcc     @L8450
        cmp     #$CE
        bcc     @L844E
        cmp     #$FE
        bne     @L8450
@L844E:  clc
        rts

@L8450:  jmp     @L8402

@L8453:  pla
        cmp     #$9C
        bcc     @L845E
        cmp     #$A7
        bcs     @L845E
        clc
        rts

@L845E:  jmp     @L8402

; Subtracts $34/$35 from funds; if that would go below 0, restores funds and sets carry. Free (carry clear) when $060A bit 4 is set
SpendFunds:
        lda     option_flags
        and     #$10
        bne     @L8483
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
        bcc     @L8485
@L8483:  clc
        rts

@L8485:  lda     funds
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
        beq     @L8514
        inc     $0118
        dec     bankswitch_lock
        lda     #$FF
        sta     main_thread_busy
        jsr     RenderingOff
        jsr     HideAllSprites
        lda     #$08
        sta     MMC5_NT_MAPPING
        sta     $0100
        ldx     #$79
        ldy     #$86
        jsr     UnpackToVram
        jsr     WaitForNmi
        jsr     ResetScroll
        ldx     #$00
        stx     $012D
        stx     $0118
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
        sta     $0100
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
@L8514:  jsr     WaitForNmi
        lda     pad2_held
        and     #$CA
        cmp     #$CA
        bne     @L8526
        farcall EraseSaveAndReset, $00, $F3
@L8526:  jsr     RunTitleState
        bit     menu_state
        bmi     @L8534
        jsr     HideUnusedSprites
        jmp     @L8514

@L8534:  jsr     ClearNameBuffers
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
        beq     @L855E
        inc     menu_state
        jmp     FadeOut

@L855E:  rts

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
        sta     $0100
        lda     #$03
        sta     MMC5_CHR_BANK3
        sta     chr_bank_copy+3
        ldx     #$8F
        ldy     #$86
        lda     save_exists
        bne     @L858C
        ldx     #$84
        ldy     #$86
@L858C:  jsr     UnpackToVram
        lda     save_exists
        bne     @L859E
        lda     start_type
        bne     @L859E
        ldx     #$03
        stx     start_type
@L859E:  jsr     DrawStartMenuCursor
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
        sta     $0100
        lda     $07F6
        cmp     #$01
        beq     @L85CB
        cmp     #$02
        beq     @L85CB
        lda     #$01
        sta     music_request
@L85CB:  lda     #$90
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
        bne     @L8624
        lda     pad1_pressed
        and     #$0C
        beq     @L8631
        lda     #$01
        sta     sfx_request
        ldx     start_type
        lda     StartTypeToRow,x
        tax
        lda     pad1_pressed
        and     #$0C
        beq     @L8631
        cmp     #$08
        bne     @L860F
        lda     save_exists
        bne     @L8608
        dex
        bne     @L861C
        ldx     #$04
@L8608:  dex
        bpl     @L861C
        ldx     #$03
        bne     @L861C
@L860F:  inx
        cpx     #$04
        bcc     @L861C
        ldx     #$00
        lda     save_exists
        bne     @L861C
        inx
@L861C:  lda     RowToStartType,x
        sta     start_type
        bpl     @L8631
@L8624:  lda     #$01
        sta     sfx_request
        jsr     DrawStartMenuCursor
        lda     #$80
        sta     menu_state
        rts

@L8631:  jsr     DrawStartMenuCursor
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
        bne     @L864D
        sec
        sbc     #$10
@L864D:  sta     tmp2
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
        sta     $011F
        lda     #$00
        bit     loan_flags
        bvc     @L8A11
        lda     #$3F
        jsr     DrawLoanSprites
        jsr     DrawLoanPaymentsLeft
        lda     #$07
@L8A11:  sta     $011A
        lda     #$80
        sta     main_thread_busy
        rts

; Runs one loan-screen step; when $011A bit 7 is set, asks bank $09 for screen 2 and fades out
LoanScreenStep:
        jsr     RunLoanState
        bit     $011A
        bpl     @L8A34
        lda     #$40
        sta     menu_flags
        lda     #$02
        sta     menu_screen
        lda     #$10
        sta     menu_flags
        jmp     FadeOut

@L8A34:  rts

; Jumps through the 9 loan-screen handlers by $011A
RunLoanState:
        lda     $011A
        jsr     JumpTableBigEndian
        .byte   $8A,$4D,$8A,$4D,$8A,$56,$8A,$D9
        .byte   $8B,$17,$8B,$F7,$8B,$FF,$8C,$17
        .byte   $8C,$CF
; Loan states 0-1: sets the choice $011C to 0 and moves on
LoanClearChoice:
        lda     #$00
        sta     $011C
        inc     $011A
        rts

; Loan state 2: draws the choice cursor; Left/Right toggle $011C, B picks no; A on yes sets $0632 to 21 and $058F/$0590 to 500
LoanAskYesNo:
        lda     #$A0
        ldy     $011C
        beq     @L8A5F
        lda     #$D0
@L8A5F:  sta     sprite_x
        lda     #$D9
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        bit     pad1_pressed
        bmi     @L8A8A
        bvc     @L8A79
        lda     #$01
        sta     $011C
        bne     @L8AA2
@L8A79:  lda     pad1_pressed
        and     #$03
        beq     @L8AA7
        lda     $011C
        eor     #$01
        sta     $011C
        jmp     @L8AA7

@L8A8A:  lda     $011C
        bne     @L8AA2
        lda     #$15
        sta     loan_payments_left
        lda     #$F4
        sta     $058F
        lda     #$01
        sta     $0590
        inc     $011A
        rts

@L8AA2:  lda     #$05
        sta     $011A
@L8AA7:  rts

; Copies the sprite list at (tmp0) (Y, tile, attr, X; $FF ends) to oam_buffer, adding tmp2 to Y and tmp4 to X and ORing tmp2+1 into the attributes
DrawSpriteList:
        ldx     oam_used
        ldy     #$00
@L8AAC:  lda     (tmp0),y
        cmp     #$FF
        beq     @L8AD6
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
        bne     @L8AAC
@L8AD6:  stx     oam_used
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
        bcc     @L8AF7
        inc     funds+2
@L8AF7:  lda     #$00
        sta     $0118
        lda     #$58
        jsr     DrawLoanSprites
        inc     $011A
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
        inc     $0118
        lda     $0118
        lsr     a
        tax
        lda     LoanAnimY,x
        bmi     @L8B89
        jsr     DrawLoanSprites
        ldx     $0118
        cpx     #$12
        beq     @L8B63
        cpx     #$22
        beq     @L8B76
        cpx     #$32
        beq     @L8B50
        cpx     #$42
        bne     @L8B91
        lda     #$D3
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$0A
        sta     tmp2
        lda     #$8E
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@L8B50:  lda     #$BD
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$F4
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@L8B63:  lda     #$A7
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$DE
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@L8B76:  lda     #$B2
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$E9
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     QueuePpuAndRamData

@L8B89:  lda     #$3F
        jsr     DrawLoanSprites
        inc     $011A
@L8B91:  rts

; Draws the 8-sprite list at $8BB5 (choice 0) or $8BD6 (choice 1) by $011C
DrawLoanChoiceSprites:
        lda     #$00
        sta     tmp2
        sta     tmp4
        sta     tmp2+1
        lda     $011C
        bne     @L8BAA
        lda     #$B5
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jmp     DrawSpriteList

@L8BAA:  lda     #$D6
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
        sta     $011F
        inc     $011A
; Loan state 6: counts $011F down, then sets $011A to $80 to leave
LoanWait:
        jsr     DrawLoanChoiceSprites
        lda     $011C
        bne     @L8C0C
        lda     #$3F
        jsr     DrawLoanSprites
@L8C0C:  dec     $011F
        bne     @L8C16
        lda     #$80
        sta     $011A
@L8C16:  rts

; Queues $0632 as two big digits at $26F6/$2716 and their ExRAM attributes, then moves on
DrawLoanPaymentsLeft:
        ldx     #$00
        lda     loan_payments_left
@L8C1C:  cmp     #$0A
        bcc     @L8C25
        sbc     #$0A
        inx
        bne     @L8C1C
@L8C25:  sta     tmp0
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
        inc     $011A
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
        jmp     L8CD5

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
        bne     L8CDA
L8CD5:  lda     #$3F
        jmp     DrawLoanSprites

L8CDA:  lda     #$80
        sta     $011A
        rts

; Copies (tmp0) to ppu_queue and (tmp2) to ram_queue; a single 0 is data, two 0s end each list
QueuePpuAndRamData:
        ldy     #$00
        ldx     ppu_queue_write
@L8CE4:  lda     (tmp0),y
        bne     @L8CF0
        iny
        lda     (tmp0),y
        beq     @L8CF7
        dey
        lda     (tmp0),y
@L8CF0:  sta     ppu_queue,x
        inx
        iny
        bne     @L8CE4
@L8CF7:  stx     ppu_queue_write
        ldy     #$00
        ldx     ram_queue_write
@L8CFD:  lda     (tmp2),y
        bne     @L8D09
        iny
        lda     (tmp2),y
        beq     @L8D10
        dey
        lda     (tmp2),y
@L8D09:  sta     ram_queue,x
        inx
        iny
        bne     @L8CFD
@L8D10:  stx     ram_queue_write
        rts

; A = Y offset: draws the sprite lists at $8D5C and $8D75 (behind the background when A < $49), and LoanExtraSprites when A < $47
DrawLoanSprites:
        sta     tmp2
        ldx     #$00
        stx     tmp4
        cmp     #$49
        bcs     @L8D1F
        ldx     #$20
@L8D1F:  stx     tmp2+1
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
        bcs     @L8D51
        ldx     oam_used
        ldy     #$00
@L8D45:  lda     LoanExtraSprites,y
        sta     oam_buffer,x
        inx
        iny
        cpy     #$08
        bcc     @L8D45
@L8D51:  stx     oam_used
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
        bmi     @L8E30
        bit     pad1_pressed
        bvs     @L8E36
        bpl     @L8E3F
        lda     #$20
        sta     sfx2_request
        jmp     GraphButtonPress

@L8E30:  jsr     WaitQueuesEmpty
        jmp     DrawNextGraphColumn

@L8E36:  lda     #$20
        sta     sfx2_request
        lda     #$40
        sta     menu_flags
@L8E3F:  rts

; Draws the graph's first year (GraphStartYear) as four digit sprites
DrawStartYearSprites:
        jsr     GraphStartYear
        lda     oam_used
        sta     tmp4+1
        lda     #$03
        sta     tmp4
        ldy     #$00
@L8E4D:  lda     StartYearSprites,y
        cmp     #$B0
        bne     @L8E5B
        ldx     tmp4
        clc
        adc     tmp0,x
        dec     tmp4
@L8E5B:  ldx     tmp4+1
        sta     oam_buffer,x
        inc     tmp4+1
        iny
        cpy     #$10
        bcc     @L8E4D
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
        bcc     @L8EFA
        cmp     #$28
        bcs     @L8EFA
        lda     cursor_y
        cmp     #$48
        bcc     @L8EFA
        cmp     #$A8
        bcc     @L8EA5
        ldx     #$06
        cmp     #$B0
        bcc     @L8EFA
        cmp     #$B8
        bcc     @L8EB4
        cmp     #$C0
        bcc     @L8EFA
        cmp     #$C8
        bcs     @L8EFA
        inx
        bcc     @L8EB4
@L8EA5:  ldx     #$00
        sec
        sbc     #$48
        beq     @L8EB4
        dex
@L8EAD:  inx
        sbc     #$10
        beq     @L8EB4
        bcs     @L8EAD
@L8EB4:  cpx     #$06
        bcc     @L8ED8
        txa
        sec
        sbc     #$06
        cmp     graph_range
        beq     @L8EFA
        lda     graph_range
        eor     #$01
        sta     graph_range
        lda     #$80
        sta     menu_flags
        farcall HighlightGraphRange, $F6, $F7
        jmp     DrawGraphYearLabels

@L8ED8:  cpx     graph_series
        beq     @L8EFA
        ldy     graph_series+1
        lda     graph_series
        sta     graph_series+1
        stx     graph_series
        lda     #$80
        sta     menu_flags
        farcall HighlightGraphButton, $F6, $F7
        lda     #$00
        sta     graph_column
@L8EFA:  rts

; Draws one bar of a selected series each frame (alternating the two in $0598/$0599); after 20 frames clears $0116
DrawNextGraphColumn:
        lda     graph_column
        and     #$01
        tax
        lda     graph_series,x
        bmi     @L8F1A
        jsr     GraphBarHeight
        pha
        lda     graph_column
        and     #$01
        tay
        ldx     graph_series,y
        jsr     GraphSeriesTiles
        pla
        jsr     QueueGraphBar
@L8F1A:  inc     graph_column
        lda     graph_column
        cmp     #$14
        bcc     @L8F2C
        lda     #$00
        sta     menu_flags
        sta     graph_column
@L8F2C:  rts

; A = series. Returns in A the scaled value for column $059B/2 from the history at $67ED (RAM bank 0), shifted right 1-3 by the series' maximum (always 3 for series 4)
GraphBarHeight:
        tay
        lda     graph_column
        lsr     a
        sta     tmp2
        tya
        sta     tmp2+1
        ldx     graph_range
        beq     @L8F3E
        ldx     #$3C
@L8F3E:  stx     tmp0+1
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
        beq     @L8F75
        lda     #$00
        sta     tmp0
        ldx     #$0A
@L8F5A:  lda     city_map+2029,y
        cmp     tmp0
        bcc     @L8F63
        sta     tmp0
@L8F63:  iny
        dex
        bne     @L8F5A
        ldx     #$01
        lda     tmp0
        cmp     #$40
        bcc     @L8F75
        inx
        cmp     #$80
        bcc     @L8F75
        inx
@L8F75:  pla
        clc
        adc     tmp2
        tay
        lda     city_map+2029,y
@L8F7D:  lsr     a
        dex
        bne     @L8F7D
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
        beq     @L8FCF
        lda     #$DD
@L8FC8:  sta     ppu_queue,x
        inx
        dey
        bne     @L8FC8
@L8FCF:  lda     tmp0
        lsr     a
        bcc     @L8FE1
        tay
        lda     tmp2
        clc
        adc     #$02
        sta     ppu_queue,x
        inx
        tya
        bne     @L8FE4
@L8FE1:  beq     @L8FED
        tay
@L8FE4:  lda     tmp2
@L8FE6:  sta     ppu_queue,x
        inx
        dey
        bne     @L8FE6
@L8FED:  stx     ppu_queue_write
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
        beq     @L9010
        lda     #$81
@L9009:  sta     ram_queue,x
        inx
        dey
        bne     @L9009
@L9010:  lda     tmp0
        lsr     a
        bcc     @L9018
        clc
        adc     #$01
@L9018:  beq     @L9024
        tay
        lda     tmp2+1
@L901D:  sta     ram_queue,x
        inx
        dey
        bne     @L901D
@L9024:  stx     ram_queue_write
        lda     graph_series
        cmp     #$04
        beq     @L9034
        lda     graph_series+1
        cmp     #$04
        bne     @L9082
@L9034:  lda     tmp0+1
        cmp     #$09
        ldx     #$B7
        ldy     #$81
        bcs     @L9046
        lda     tmp2
        clc
        adc     #$04
        tax
        ldy     tmp2+1
@L9046:  sty     tmp2+1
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
@L9082:  rts

; Queues the 9 year labels under the graph (every 2 years, or 20 for the long range) and their attributes
DrawGraphYearLabels:
        jsr     GraphStartYear
        ldx     ppu_queue_write
        ldy     #$02
@L908A:  lda     GraphLabelHeader,y
        sta     ppu_queue,x
        inx
        dey
        bpl     @L908A
        lda     #$09
        sta     tmp4
        lda     graph_range
        bne     @L90AD
        lda     sim_year
        lsr     a
        bcc     @L90AD
        lda     #$01
        ldy     #$00
        jsr     AddToDecimalDigit
        jmp     @L90C0

@L90AD:  lda     #$DD
        sta     ppu_queue,x
        inx
        sta     ppu_queue,x
        inx
        lda     #$02
        jsr     AddToGraphYear
        dec     tmp4
        beq     @L90D6
@L90C0:  lda     tmp0+1
        clc
        adc     #$B0
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     GraphYearOnesTiles,y
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @L90AD
@L90D6:  stx     ppu_queue_write
        ldx     ram_queue_write
        ldy     #$02
@L90DC:  lda     GraphLabelAttrHeader,y
        sta     ram_queue,x
        inx
        dey
        bpl     @L90DC
        lda     #$09
        sta     tmp4
        lda     graph_range
        bne     @L90F5
        lda     sim_year
        lsr     a
        bcs     @L9103
@L90F5:  lda     #$81
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        dec     tmp4
        beq     @L9111
@L9103:  lda     #$06
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     @L90F5
@L9111:  stx     ram_queue_write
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
        beq     @L9123
        lda     #$64
@L9123:  sta     tmp0
        lda     sim_year
        sec
        sbc     tmp0
        tay
        lda     sim_year+1
        sbc     #$00
        bcs     @L9136
        lda     #$00
        tay
@L9136:  sta     tmp0+1
        sty     tmp0
        jsr     ToDecimal
        lda     graph_range
        beq     @L9146
        lda     #$00
        sta     tmp0
@L9146:  rts

; AddToDecimalDigit with Y = $059A (ones or tens)
AddToGraphYear:
        ldy     graph_range
; Adds A to the decimal digit tmp0+Y, carrying into the higher digits up to tmp0+3
AddToDecimalDigit:
        clc
        adc     tmp0,y
        cmp     #$0A
        bcc     @L915F
        lda     #$00
        sta     tmp0,y
        lda     #$01
        iny
        cpy     #$04
        bcc     AddToDecimalDigit
        rts

@L915F:  sta     tmp0,y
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
@L917F:  ldy     #$00
@L9181:  lda     tmp0
        cmp     DecPowersLo,x
        lda     tmp0+1
        sbc     DecPowersMid,x
        lda     tmp2
        sbc     DecPowersHi,x
        bcc     @L91AA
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
        bne     @L9181
@L91AA:  sty     tmp2,x
        dex
        bpl     @L917F
        ldx     #$00
@L91B1:  lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     @L91B1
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
L91D0:  jsr     WaitForNmi
; Waits whole frames until ppu_queue and ram_queue are both empty
WaitQueuesEmpty:
        lda     ram_queue_write
        cmp     ram_queue_read
        bne     L91D0
        lda     ppu_queue_write
        cmp     ppu_queue_read
        bne     L91D0
        rts

; Budget screen, once a frame: D-pad moves the cursor; A changes a value, opens the loan screen (row $0A) or tries to leave (row $0B, also after about 15 s with no button held)
BudgetScreenStep:
        jsr     UpdateHoldCount
        lda     pad1_held
        bne     @L920A
        lda     budget_idle
        clc
        adc     #$01
        and     #$7F
        sta     budget_idle
        beq     @L91F7
        jmp     @L927C

@L91F7:  lda     budget_idle+1
        clc
        adc     #$01
        sta     budget_idle+1
        cmp     #$07
        bcc     @L927C
        lda     #$80
        sta     pad1_held
        bne     @L9243
@L920A:  lda     #$00
        sta     budget_idle
        sta     budget_idle+1
        jsr     DrawIdleTimerSprites
        lda     pad1_repeat
        and     #$0F
        beq     @L9221
        jsr     MoveBudgetCursor
        jmp     @L927C

@L9221:  bit     pad1_repeat
        bpl     @L927C
        lda     #$01
        sta     sfx_request
        lda     budget_cursor
        cmp     #$0A
        bcs     @L9238
        farcall ChangeBudgetItem, $F7, $F9
        rts

@L9238:  bne     @L9243
        bit     loan_flags
        bpl     @L9243
        jsr     OpenLoanScreen
        rts

@L9243:  lda     #$00
        sta     budget_idle
        sta     budget_idle+1
        jsr     CompareBudgetTotals
        bcc     @L927C
        lda     $013B
        beq     @L9271
        jsr     FadeOut
        lda     #$00
        sta     menu_screen
        sta     budget_due
        sta     $013B
        lda     #$48
        sta     cursor_y
        lda     #$28
        sta     cursor_x
        lda     #$10
        sta     menu_flags
        rts

@L9271:  lda     #$00
        sta     budget_due
        lda     #$40
        sta     menu_flags
        rts

@L927C:  jsr     SetBudgetCursor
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
@L9298:  lda     budget_available,y
        sbc     budget_total,y
        iny
        dex
        bne     @L9298
        rts

; Copies the edited values $0585-$058E into tax_rate and $063F-$0646
StoreBudgetValues:
        lda     budget_values
        sta     tax_rate
        lda     budget_values+2
        sta     $0643
        lda     budget_values+3
        sta     $0644
        lda     budget_values+4
        sta     $0641
        lda     budget_values+5
        sta     $0642
        lda     budget_values+6
        sta     $063F
        lda     budget_values+7
        sta     $0640
        lda     budget_values+8
        sta     $0645
        lda     budget_values+9
        sta     $0646
        rts

; Moves $0584 with the D-pad (rows 0-9 in pairs, plus row $0A/$0B when $062F bit 7 is set); plays a sound
MoveBudgetCursor:
        bit     loan_flags
        bpl     @L9312
        lda     pad1_repeat
        and     #$0C
        beq     @L9312
        ldx     budget_cursor
        cmp     #$08
        bne     @L92FE
        cpx     #$02
        bcc     @L92F8
        cpx     #$0A
        bcc     @L9312
        dec     budget_cursor
        rts

@L92F8:  lda     #$0B
        sta     budget_cursor
        rts

@L92FE:  cpx     #$08
        bcc     @L9312
        beq     @L930C
        cpx     #$0B
        beq     @L9312
        inc     budget_cursor
        rts

@L930C:  lda     #$0A
        sta     budget_cursor
        rts

@L9312:  lda     pad1_repeat
        and     #$0F
        cmp     #$04
        and     #$05
        bcs     @L9334
        bne     @L9329
        lda     budget_cursor
        and     #$01
        beq     @L9365
        lda     #$FF
        bne     @L935A
@L9329:  lda     budget_cursor
        and     #$01
        bne     @L9365
        lda     #$01
        bne     @L935A
@L9334:  bne     @L9349
        lda     budget_cursor
        cmp     #$02
        bcs     @L9345
        and     #$01
        clc
        adc     #$0C
        sta     budget_cursor
@L9345:  lda     #$FE
        bne     @L935A
@L9349:  lda     budget_cursor
        cmp     #$0A
        bcc     @L9358
        and     #$01
        clc
        adc     #$FE
        sta     budget_cursor
@L9358:  lda     #$02
@L935A:  clc
        adc     budget_cursor
        sta     budget_cursor
        ldx     #$40
        stx     sfx2_request
@L9365:  rts

; Sets the cursor ($BA,$BB) for $0584 from BudgetCursorY/X
SetBudgetCursor:
        bit     loan_flags
        bpl     @L937D
        lda     budget_cursor
        cmp     #$0A
        bcc     @L937D
        bne     @L937D
        lda     #$B8
        sta     cursor_y
        lda     #$D4
        sta     cursor_x
        rts

@L937D:  ldx     #$00
        lda     budget_cursor
        lsr     a
        bcc     @L9386
        inx
@L9386:  tay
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
; Draws 4 sprites picked by $0597 (BudgetTimerSprites) and one by $0596 bits 4-5. Tentative: shows how long until the idle exit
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
@L93A9:  lda     BudgetTimerSprites,y
        sta     oam_buffer,x
        iny
        inx
        dec     tmp0
        bne     @L93A9
        lda     budget_idle+1
        cmp     #$06
        beq     @L93D4
        lda     #$04
        sta     tmp0
        lda     budget_idle
        and     #$30
        lsr     a
        lsr     a
        tay
@L93C8:  lda     BudgetTickSprites,y
        sta     oam_buffer,x
        iny
        inx
        dec     tmp0
        bne     @L93C8
@L93D4:  stx     oam_used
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
        bmi     @L9461
        lda     #$00
        sta     hold_count
        rts

@L9461:  lda     pad1_repeat
        bpl     @L9472
        inc     hold_count
        lda     hold_count
        cmp     #$40
        bcc     @L9472
        dec     hold_count
@L9472:  rts

; When $062F is nonzero, cycles $011A through 48 frames and draws one of two sprite lists with a palette from BlinkPalettes
BlinkBudgetSprite:
        lda     loan_flags
        beq     @L94B4
        lda     #$00
        sta     tmp2
        sta     tmp4
        inc     $011A
        lda     $011A
        cmp     #$30
        bcc     @L948A
        lda     #$00
@L948A:  sta     $011A
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     BlinkPalettes,x
        sta     tmp2+1
        cpx     #$03
        beq     @L94A9
        cpx     #$06
        beq     @L94A9
        lda     #$B5
        sta     tmp0
        lda     #$94
        sta     tmp0+1
        jmp     DrawSpriteListCopy

@L94A9:  lda     #$BE
        sta     tmp0
        lda     #$94
        sta     tmp0+1
        jmp     DrawSpriteListCopy

@L94B4:  rts

        .byte   $A0,$43,$00,$BB,$A0,$44,$00,$C3
        .byte   $FF,$A0,$41,$00,$BB,$A0,$42,$00
        .byte   $C3,$FF
; Attribute (palette) for each 8-frame phase
BlinkPalettes:
        .byte   $02,$02,$02,$00,$00,$02
; Draws the 4 corner sprites at $952D at X $0139, Y $0138. Tentative: a frame on the map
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
@L9500:  lda     (tmp0),y
        cmp     #$FF
        beq     @L952A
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
        bne     @L9500
@L952A:  stx     oam_used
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
        bne     @L95EC
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$48
        sta     $011F
        lda     #$00
        sta     $0120
        sta     $0121
        sta     $0122
@L958B:  ldx     $0120
        cpx     #$15
        bcs     @L95E1
        lda     event_log,x
        beq     @L95E1
        inc     $0120
        tax
        dex
        lda     $0122
        clc
        adc     #$06
        farcall DrawTextItem, $F7, $F9
        farcall DrawNextLogYear, $F7, $F9
        jsr     FlushQueuesNow
        ldx     ppu_queue_write
        ldy     $0121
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
        sty     $0121
        inc     $011F
        inc     $0122
        bne     @L958B
@L95E1:  inc     menu_screen
        jsr     FlushQueuesNow
        lda     #$01
        sta     MMC5_EXRAM_MODE
@L95EC:  rts

; ppu_queue address (low, high) of each of the 7 rows; the last 8 bytes are not read
ValueListRows:
        .byte   $C8,$24,$28,$25,$88,$25,$E8,$25
        .byte   $48,$26,$A8,$26,$08,$27,$00,$06
        .byte   $07,$08,$09,$0A,$0B,$0C
; Empties the five 11-byte name strings at $05B4 (length byte 1, rest $7C) and clears $06DE
ClearNameBuffers:
        ldy     #$0A
        lda     #$7C
@L9607:  sta     name_strings,y
        sta     name_strings+11,y
        sta     name_strings+22,y
        sta     name_strings+33,y
        sta     name_strings+44,y
        dey
        bne     @L9607
        ldy     #$01
        sty     name_strings
        sty     name_strings+11
        sty     name_strings+22
        sty     name_strings+33
        sty     name_strings+44
        dey
        sty     $06DE
        rts

; Puts the cursor ($BA,$BB) on the current choice ($012E,y) of the group for menu item $0113
SetOptionCursor:
        ldy     menu_item
        lda     OptionGroupOfItem,y
        tay
        lda     $012E,y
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
@L9672:  lda     FixedSprites,y
        sta     oam_buffer,x
        inx
        iny
        cpy     #$20
        bcc     @L9672
        stx     oam_used
        rts

; 8 sprites in a row (tiles $90-$94, $A0-$A2)
FixedSprites:
        .byte   $80,$90,$00,$40,$80,$91,$00,$48
        .byte   $80,$92,$00,$50,$80,$93,$00,$58
        .byte   $80,$94,$00,$60,$80,$A0,$00,$68
        .byte   $80,$A1,$00,$70,$80,$A2,$00,$78
; A = tile: stores it in one of 6 sprites picked by the lowest set bit of $015E (bit 7 picks the second three). Tentative: up/down arrows over editable digits
SetDigitArrowTile:
        pha
        ldy     #$FF
        bit     digit_roll_flags
        bpl     @L96AB
        ldy     #$02
@L96AB:  lda     digit_roll_flags
@L96AE:  lsr     a
        iny
        bcc     @L96AE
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
        bne     @L96F9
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

@L96F9:  lda     #$00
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
@L972B:  lda     tmp0,y
        clc
        adc     #$1B
        cmp     #$20
        bcc     @L973B
        lda     tmp0,y
        clc
        adc     #$36
@L973B:  adc     tmp4
        sta     ppu_queue,x
        inx
        dey
        bpl     @L972B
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
@L9766:  lda     tmp0,y
        clc
        adc     tmp4
        sta     ppu_queue,x
        inx
        dey
        bpl     @L9766
        rts

        .byte   $67,$5C,$04,$4B,$4B,$4B,$4B,$87
        .byte   $5C,$04,$4B,$4B,$4B,$4B,$00
; Copies the 0-terminated bytes at (tmp2) to ram_queue
QueueRamData:
        ldx     ram_queue_write
        ldy     #$00
@L9787:  lda     (tmp2),y
        beq     @L9792
        sta     ram_queue,x
        inx
        iny
        bne     @L9787
@L9792:  stx     ram_queue_write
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
@L97A7:  ldy     #$00
@L97A9:  lda     tmp0
        cmp     DecPowersLoCopy,x
        lda     tmp0+1
        sbc     DecPowersMidCopy,x
        lda     tmp2
        sbc     DecPowersHiCopy,x
        bcc     @L97D2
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
        bne     @L97A9
@L97D2:  sty     tmp2,x
        dex
        bpl     @L97A7
        ldx     #$00
@L97D9:  lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     @L97D9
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
@L97FC:  sta     oam_buffer,x
        dex
        bpl     @L97FC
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
