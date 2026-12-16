; PRG bank $0B (8 KiB).
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export SimThreadStart, SimLoop, SpeedSkipMask, SpeedPhaseMask, SpeedPhaseA
.export SpeedPhaseB, SpeedPhaseC, YieldToMainThread, ScanWholeMap
.export SnapToBuildingCorner, BuildingCornerDX, BuildingCornerDY, GetMapTile
.export SetMapTile, StepCursor, StepCursorOpposite, CursorUp, CursorRight
.export CursorDown, CursorLeft, CursorBlocked, SaveCursor, RestoreCursor
.export ClearScanTotals, AdvanceTileAnimation, TileAnimationNext
.export UnusedBlockDistance, ReadMap19_816A, ReadMap19_82D4, ReadMap19_821F
.export ReadMap19_80B5, ReadMap19_8000, ReadMap19_83ED, ReadMap19
.export ReadMap38_7962, ReadMap10, ReadMapNibble, BlockDistance
.export BitMasksMsbFirst, TileFlags

.segment "BANK0B"

SimThreadStart:
        farcall_xy UpdateDemand, $00, $FA
        jsr     ClearScanTotals
        jsr     ScanWholeMap
        jsr     LAD97
        farcall_xy SpreadPower, $00, $FA
        jsr     LAAD8
        jsr     LADAD
        jsr     LAC93
        lda     #$FF
        sta     $0108
        sta     $0109
        farcall_xy EvaluateCity, $00, $FA
        lda     #$00
        sta     sim_pass
; One pass of the simulation; loops forever
SimLoop:
        jsr     YieldToMainThread
        inc     sim_pass
        lda     sim_pass
        lsr     a
        bcc     LA047
        farcall_xy UpdateDemand, $00, $FA
LA047:  jsr     AdvanceTileAnimation
        lda     frame_counter
        sta     rng_state
        lda     $0630
        clc
        adc     $0609
        sta     $0630
        bcc     LA05D
        inc     $0631
LA05D:  lda     #$00
        sta     $06C5
        sta     $06C6
        lda     #$07
        sta     $0104
        jsr     ClearScanTotals
        jsr     ScanWholeMap
        lda     #$03
        sta     $0104
        jsr     LAD97
        lda     #$00
        sta     $0104
        jsr     AdvanceTileAnimation
        lda     sim_pass
        and     #$03
        bne     LA0E1
        lda     #$03
        sta     $0109
        inc     sim_month
        lda     sim_month
        cmp     #$0C
        bne     LA0DB
        lda     #$00
        sta     sim_month
        lda     sim_year+1
        cmp     #$27
        bne     LA0A9
        lda     sim_year
        cmp     #$0F
        beq     LA0B1
LA0A9:  inc     sim_year
        bne     LA0B1
        inc     sim_year+1
LA0B1:  farcall_xy ShiftHistory10, $00, $FA
        farcall_xy YearlyBudget, $00, $FA
        farcall_xy EvaluateCity, $00, $FA
        jsr     AdvanceTileAnimation
        farcall_xy YearLastDigit, $00, $FA
        lda     $E6
        bne     LA0DB
        farcall_xy ShiftHistory100, $00, $FA
LA0DB:  jsr     LB278
        jsr     AdvanceTileAnimation
LA0E1:  jsr     LB2AB
        jsr     AdvanceTileAnimation
        farcall_xy CheckMessages, $00, $FA
LA0EE:  ldy     game_speed
        cpy     #$03
        bne     LA0FB
        jsr     YieldToMainThread
        jmp     LA0EE

LA0FB:  lda     SpeedSkipMask,y
        and     sim_pass
        bne     LA117
        lda     #$02
        jsr     LB2F6
        farcall_xy SpreadPower, $00, $FA
        lda     #$02
        jsr     LB2E5
        jsr     AdvanceTileAnimation
LA117:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseA,y
        bne     LA135
        lda     #$A0
        jsr     LB2F6
        jsr     LAAD8
        lda     #$A0
        jsr     LB2E5
        jsr     AdvanceTileAnimation
LA135:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseB,y
        bne     LA153
        lda     #$40
        jsr     LB2F6
        jsr     LADAD
        lda     #$40
        jsr     LB2E5
        jsr     AdvanceTileAnimation
LA153:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseC,y
        bne     LA171
        lda     #$04
        jsr     LB2F6
        jsr     LAC93
        lda     #$04
        jsr     LB2E5
        jsr     AdvanceTileAnimation
LA171:  jsr     LBB1F
        jsr     AdvanceTileAnimation
        jmp     SimLoop

; Indexed by game speed ($060B)
SpeedSkipMask:
        .byte   $03,$00,$00,$00
SpeedPhaseMask:
        .byte   $0F,$07,$03,$00
SpeedPhaseA:
        .byte   $00,$00,$00,$00
SpeedPhaseB:
        .byte   $04,$02,$01,$00
SpeedPhaseC:
        .byte   $08,$04,$02,$00
; Sets $0101/$0106, then waits until the main thread clears $0101
YieldToMainThread:
        lda     #$FF
        sta     sim_handshake
        lda     #$01
        sta     $0106
LA198:  lda     sim_handshake
        bne     LA198
        rts

; Visits all 76x76 map tiles
ScanWholeMap:
        ldy     #$00
LA1A0:  ldx     #$00
LA1A2:  txa
        pha
        tya
        pha
        stx     map_x
        sty     map_y
        jsr     SnapToBuildingCorner
        jsr     LA2E2
        pla
        tay
        pla
        tax
        inx
        cpx     #$4C
        bne     LA1A2
        iny
        cpy     #$4C
        bne     LA1A0
        ldy     $0689
        beq     LA228
        lda     $013E
        sta     $E6
        lsr     $E6
        bcs     LA1F2
        ora     #$01
        sta     $013E
        ldy     $0148
        iny
        iny
        sty     $054C
        iny
        sty     $0558
        ldy     $0149
        iny
        iny
        sty     $054D
        iny
        sty     $0559
        lda     #$03
        sta     $0564
        bne     LA230
LA1F2:  lsr     $E6
        bcs     LA230
        ldy     $0689
        beq     LA228
        ora     #$02
        sta     $013E
        lda     #$84
        sta     $0146
        lda     #$20
        sta     $0147
        lda     $0148
        sta     $055A
        clc
        adc     #$03
        sta     $054E
        ldy     $0149
        sty     $054F
        iny
        iny
        sty     $055B
        lda     #$06
        sta     $0565
        bne     LA230
LA228:  lda     $013E
        and     #$FC
        sta     $013E
LA230:  lda     $062F
        bpl     LA23D
        and     #$01
        bne     LA24F
        lda     #$00
        beq     LA24C
LA23D:  and     #$01
        beq     LA24F
        lda     #$1F
        sta     $D8
        lda     #$01
        sta     $0515
        lda     #$80
LA24C:  sta     $062F
LA24F:  lda     $0677
        clc
        adc     $0679
        sta     $E6
        lda     $0678
        adc     $067A
        sta     $E7
        lda     $E6
        clc
        adc     $067B
        sta     $0675
        lda     $E7
        clc
        adc     $067C
        sta     $0676
        lda     $0687
        clc
        adc     $0686
        sta     $06CC
        lda     $05EF
        clc
        adc     $05F1
        sta     $E6
        lda     $05F0
        adc     $05F2
        asl     $E6
        rol     a
        asl     $E6
        rol     a
        asl     $E6
        rol     a
        sta     $E7
        lda     $E6
        clc
        adc     $05ED
        sta     $E6
        lda     $E7
        adc     $05EE
        sta     $E7
        pha
        lda     $E6
        pha
        lda     #$14
        pha
        jsr     Multiply16x8
        pla
        sta     $065D
        pla
        sta     $065E
        pla
        sta     $065F
        lda     $0690
        clc
        adc     $0692
        sta     $0696
        lda     $0691
        adc     $0693
        sta     $0697
        lda     $0696
        clc
        adc     $0694
        sta     $0696
        lda     $0697
        adc     $0695
        sta     $0697
        rts

LA2E2:  ldy     $06A3
        cpy     #$EB
        bne     LA2EA
        nop
LA2EA:  cpy     #$90
        bcc     LA2FB
        lda     TileFlags,y
        bpl     LA2FB
        inc     $068E
        bne     LA2FB
        inc     $068F
LA2FB:  cpy     #$90
        bne     LA308
        inc     $069C
        bne     LA307
        inc     $069D
LA307:  rts

LA308:  lda     $06A3
        cmp     #$E6
        bne     LA312
        jmp     LA388

LA312:  cmp     #$B5
        bne     LA319
        jmp     LA3B9

LA319:  cmp     #$B6
        bne     LA320
        jmp     LA412

LA320:  tay
        lda     TileFlags,y
        and     #$20
        beq     LA32B
        jmp     LA424

LA32B:  lda     TileFlags,y
        and     #$08
        beq     LA33A
        lda     $06A4
        bne     LA33A
        jmp     LA4E1

LA33A:  lda     TileFlags,y
        and     #$10
        beq     LA344
        jmp     LA458

LA344:  lda     TileFlags,y
        and     #$04
        beq     LA34E
        jmp     LA356

LA34E:  cpy     #$E7
        bne     LA355
        sty     $06A0
LA355:  rts

LA356:  lda     $06A3
        cmp     #$B2
        bcc     LA387
        cmp     #$B4
        bcs     LA36A
        inc     $0698
        bne     LA369
        inc     $0699
LA369:  rts

LA36A:  cmp     #$BD
        bcc     LA387
        cmp     #$CE
        bcs     LA37B
        inc     $069E
        bne     LA37A
        inc     $069F
LA37A:  rts

LA37B:  cmp     #$E0
        bcs     LA387
        inc     $069A
        bne     LA387
        inc     $069B
LA387:  rts

LA388:  jsr     NextRandom
        cmp     #$F0
        bcc     LA394
        lda     #$B4
        jmp     SetMapTile

LA394:  ldx     #$03
LA396:  jsr     StepCursorOpposite
        bcs     LA3B5
        jsr     SnapToBuildingCorner
        ldy     $06A3
        lda     TileFlags,y
        and     #$40
        beq     LA3B2
        jsr     NextRandom
        cmp     #$F4
        bcc     LA3B2
        jsr     LBDD2
LA3B2:  jsr     StepCursor
LA3B5:  dex
LA3B6:  bpl     LA396
        rts

LA3B9:  lda     $06C9
        beq     LA405
        dec     $06C9
        ldy     #$03
LA3C3:  tya
        pha
        jsr     NextRandom
        and     #$07
        bne     LA3FF
        lda     map_x
        pha
        clc
        adc     LBC26,y
        sta     map_x
        lda     map_y
        pha
        clc
        adc     LBC2A,y
        sta     map_y
        jsr     LAA7D
        bcs     LA3F7
        jsr     SnapToBuildingCorner
        ldy     $06A3
        lda     TileFlags,y
        and     #$02
        beq     LA3F7
        jsr     LBDD6
LA3F7:  pla
        sta     map_y
        pla
        sta     map_x
LA3FF:  pla
        tay
        dey
        bpl     LA3C3
        rts

LA405:  jsr     NextRandom
        and     #$07
        bne     LA411
        lda     #$90
        jsr     SetMapTile
LA411:  rts

LA412:  jsr     NextRandom
        bne     LA423
        jsr     NextRandom
        cmp     #$10
        bcs     LA423
        lda     #$90
        jsr     SetMapTile
LA423:  rts

LA424:  inc     $068A
        bne     LA42C
        inc     $068B
LA42C:  lda     TileFlags,y
        bmi     LA456
        lda     $0658
        cmp     #$1E
        bcs     LA456
        jsr     NextRandom
        bne     LA456
        jsr     NextRandom
        and     #$3F
        cmp     $0658
        bcc     LA456
        ldx     #$BD
        lda     TileFlags,y
        and     #$01
        bne     LA452
        ldx     #$B4
LA452:  txa
        jsr     SetMapTile
LA456:  rts

        .byte   $60
LA458:  inc     $068C
        bne     LA460
        inc     $068D
LA460:  lda     $013E
        and     #$08
        bne     LA4DE
        lda     $06A3
        cmp     #$B7
        beq     LA4DE
        cmp     #$B8
        beq     LA4DE
        cmp     #$BB
        beq     LA4DE
        cmp     #$BC
        beq     LA4DE
        lda     map_x
        sta     $0552
        sta     $055E
        lda     map_y
        sta     $0553
        sta     $055F
        lda     map_x
        cmp     #$4B
        bcs     LA4DE
        lda     map_y
        cmp     #$4B
        bcs     LA4DE
        ldx     #$02
        inc     map_x
LA49F:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$10
        beq     LA4BA
        cpy     #$B7
        beq     LA4BA
        cpy     #$B8
        beq     LA4BA
        cpy     #$BB
        beq     LA4BA
        cpy     #$BC
        bne     LA4C8
LA4BA:  cpx     #$04
        beq     LA4DE
        ldx     #$04
        dec     map_x
        inc     map_y
        bpl     LA49F
LA4C8:  stx     $0567
        stx     $056B
        lda     #$00
        sta     $0155
        sta     $0156
        lda     $013E
        ora     #$08
        sta     $013E
LA4DE:  jmp     LA42C

LA4E1:  jsr     LA8D9
        sta     $06A5
        beq     LA4F1
        inc     $06A6
        bne     LA4F1
        inc     $06A7
LA4F1:  lda     $06A3
        cmp     #$50
        bcc     LA500
        ldx     #$04
        jsr     LA8C3
        jmp     LA7B8

LA500:  cmp     #$20
        bcs     LA51F
        cmp     #$19
        bne     LA510
        ldx     #$04
        jsr     LA8C3
        jmp     LA529

LA510:  cmp     #$1A
        bne     LA51C
        ldx     #$04
        jsr     LA8C3
        jmp     LA53F

LA51C:  jmp     LA559

LA51F:  cmp     #$40
        bcs     LA526
        jmp     LA624

LA526:  jmp     LA73C

LA529:  inc     $067F
        bne     LA531
        inc     $0680
LA531:  lda     $06A8
        bpl     LA558
        lda     #$15
        jsr     RandomBelow
        bne     LA558
        beq     LA553
LA53F:  inc     $0681
        bne     LA547
        inc     $0682
LA547:  lda     $06A9
        bpl     LA558
        lda     #$15
        jsr     RandomBelow
        bne     LA558
LA553:  lda     #$00
        jmp     SetMapTile

LA558:  rts

LA559:  ldx     #$00
        jsr     LA8BA
        ldy     $06A3
        lda     LBAE4,y
        sta     $06B1
        jsr     LA8CC
        ldx     #$00
        lda     $06A3
        bne     LA573
        inx
        inx
LA573:  jsr     LA8C3
        jsr     LA6E7
        lda     #$24
        jsr     RandomBelow
        cmp     $06B1
        bcs     LA590
        lda     #$00
        jsr     LA912
        bcs     LA590
        jsr     LB652
        jmp     LB4A5

LA590:  jsr     SnapToBuildingCorner
        lda     $06A3
        beq     LA59F
        jsr     NextRandom
        and     #$03
        bne     LA5FA
LA59F:  jsr     NextRandom
        sta     $E9
        lda     $05F3
        clc
        adc     #$80
        pha
        lda     #$96
        pha
        jsr     Multiply8x8
        pla
        pla
        sec
        sbc     #$4B
        sta     $E8
        jsr     LB341
        clc
        adc     $E8
        clc
        adc     #$80
        ldy     $06A5
        bne     LA5C8
        lda     #$48
LA5C8:  sta     $E8
        cmp     #$7F
        bcc     LA5E8
        sbc     #$67
        cmp     $E9
        bcc     LA5E8
        lda     $06B1
        bne     LA5E2
        lda     $E9
        and     #$03
        bne     LA5E2
        jmp     LA5FB

LA5E2:  jsr     LB652
        jmp     LB365

LA5E8:  lda     $E8
        cmp     #$82
        bcs     LA5FA
        adc     #$67
        cmp     $E9
        bcs     LA5FA
        jsr     LB652
        jmp     LB4A5

LA5FA:  rts

LA5FB:  jsr     NextRandom
        bpl     LA612
        lda     $06A8
        bmi     LA623
        beq     LA623
        lda     #$19
        jsr     SetMapTile
        lda     #$00
        sta     $06A8
        rts

LA612:  lda     $06A9
        bmi     LA623
        beq     LA623
        lda     #$1A
        jsr     SetMapTile
        lda     #$00
        sta     $06A9
LA623:  rts

LA624:  ldx     #$02
        jsr     LA8BA
        lda     $06A3
        sec
        sbc     #$20
        tay
        lda     LBAFD,y
        sta     $06B1
        jsr     LA8CC
        ldx     #$00
        lda     $06A3
        cmp     #$20
        bne     LA644
        inx
        inx
LA644:  jsr     LA8C3
        jsr     LA6A2
        lda     #$06
        jsr     RandomBelow
        cmp     $06B1
        bcs     LA661
        lda     #$01
        jsr     LA912
        bcs     LA661
        jsr     LB652
        jmp     LB551

LA661:  jsr     NextRandom
        and     #$03
        bne     LA6A1
        jsr     NextRandom
        sta     $E9
        lda     #$00
        clc
        adc     $05F4
        clc
        adc     #$80
        ldy     $06A5
        bne     LA67D
        lda     #$48
LA67D:  sta     $E8
        cmp     #$7F
        bcc     LA68F
        sbc     #$67
        cmp     $E9
        bcc     LA68F
        jsr     LB652
        jmp     LB40E

LA68F:  lda     $E8
        cmp     #$82
        bcs     LA6A1
        adc     #$67
        cmp     $E9
        bcs     LA6A1
        jsr     LB652
        jmp     LB551

LA6A1:  rts

LA6A2:  lda     $06A3
        cmp     #$35
        bcc     LA6E6
        ldx     #$01
        jsr     SaveCursor
        lda     $06A3
        sec
        sbc     #$35
        tay
        lda     map_x
        clc
        adc     LA72C,y
        sta     map_x
        lda     map_y
        clc
        adc     LA730,y
        sta     map_y
        tya
        pha
        jsr     GetMapTile
        tax
        pla
        tay
        txa
        cmp     LA734,y
        beq     LA6E1
        ldx     #$01
        jsr     RestoreCursor
        lda     #$34
        jmp     SetMapTile

LA6E1:  ldx     #$01
        jmp     RestoreCursor

LA6E6:  rts

LA6E7:  lda     $06A3
        cmp     #$15
        bcc     LA72B
        ldx     #$01
        jsr     SaveCursor
        lda     $06A3
        sec
        sbc     #$15
        tay
        lda     map_x
        clc
        adc     LA72C,y
        sta     map_x
        lda     map_y
        clc
        adc     LA730,y
        sta     map_y
        tya
        pha
        jsr     GetMapTile
        tax
        pla
        tay
        txa
        cmp     LA738,y
        beq     LA726
        ldx     #$01
        jsr     RestoreCursor
        lda     #$14
        jmp     SetMapTile

LA726:  ldx     #$01
        jmp     RestoreCursor

LA72B:  rts

LA72C:  .byte   $00,$00,$02,$FE
LA730:  .byte   $02,$FE,$00,$00
LA734:  .byte   $36,$35,$38,$37
LA738:  .byte   $16,$15,$18,$17
LA73C:  ldx     #$04
        jsr     LA8BA
        lda     $06A3
        sec
        sbc     #$40
        tay
        lda     LBB16,y
        sta     $06B1
        jsr     LA8CC
        ldx     #$00
        lda     $06A3
        cmp     #$40
        bne     LA75C
        inx
        inx
LA75C:  jsr     LA8C3
        lda     #$06
        jsr     RandomBelow
        cmp     $06B1
        bcs     LA776
        lda     #$02
        jsr     LA912
        bcs     LA776
        jsr     LB652
        jmp     LB5F5

LA776:  jsr     NextRandom
        and     #$03
        bne     LA7B7
        jsr     NextRandom
        sta     $E9
        jsr     LB362
        clc
        adc     $05F5
        clc
        adc     #$80
        ldy     $06A5
        bne     LA793
        lda     #$48
LA793:  sta     $E8
        cmp     #$7F
        bcc     LA7A5
        sbc     #$67
        cmp     $E9
        bcc     LA7A5
        jsr     LB652
        jmp     LB48D

LA7A5:  lda     $E8
        cmp     #$81
        bcs     LA7B7
        adc     #$67
        cmp     $E9
        bcs     LA7B7
        jsr     LB652
        jmp     LB5F5

LA7B7:  rts

LA7B8:  cmp     #$60
        bne     LA7CC
        lda     $0686
        bmi     LA7C4
        inc     $0686
LA7C4:  farcall_xy PushPowerTile, $00, $FA
        rts

LA7CC:  cmp     #$61
        bne     LA7E0
        lda     $0687
        bmi     LA7D8
        inc     $0687
LA7D8:  farcall_xy PushPowerTile, $00, $FA
        rts

LA7E0:  cmp     #$50
        bne     LA803
        lda     $0683
        cmp     #$63
        bcs     LA7EE
        inc     $0683
LA7EE:  lda     $0659
        sta     $E7
        jsr     LAA8A
        bcs     LA7FA
        lsr     $E7
LA7FA:  jsr     LB6F5
        clc
        adc     $E7
        jmp     LB859

LA803:  cmp     #$75
        bne     LA80E
        lda     #$0F
        sta     $E7
        jmp     LA7FA

LA80E:  cmp     #$51
        bne     LA831
        lda     $0684
        cmp     #$63
        bcs     LA81C
        inc     $0684
LA81C:  lda     $065A
        sta     $E7
        jsr     LAA8A
        bcs     LA828
        lsr     $E7
LA828:  jsr     LB6FB
        clc
        adc     $E7
        jmp     LB85F

LA831:  cmp     #$76
        bne     LA83C
        lda     #$0F
        sta     $E7
        jmp     LA828

LA83C:  cmp     #$63
        bne     LA854
        lda     $0685
        bmi     LA848
        inc     $0685
LA848:  ldy     #$00
        lda     $05F3
        bmi     LA850
        iny
LA850:  sty     $0538
        rts

LA854:  cmp     #$64
        bne     LA86D
        lda     $0689
        bmi     LA860
        inc     $0689
LA860:  lda     map_x
        sta     $0148
        lda     map_y
        sta     $0149
        rts

LA86D:  cmp     #$62
        bne     LA8AD
        lda     $0688
        bmi     LA879
        inc     $0688
LA879:  lda     $013E
        and     #$04
        bne     LA8AC
        ldy     #$60
        sty     $E7
        ldy     #$00
        sty     $E6
LA888:  lda     ($E6),y
        cmp     #$FE
        beq     LA8A0
        inc     $E6
        bne     LA894
        inc     $E7
LA894:  lda     $E6
        cmp     #$90
        lda     $E7
        sbc     #$16
        bne     LA888
        beq     LA8AC
LA8A0:  lda     map_x
        sta     $0550
        lda     map_y
        sta     $0551
LA8AC:  rts

LA8AD:  cmp     #$70
        bne     LA8B9
        lda     $062F
        ora     #$01
        sta     $062F
LA8B9:  rts

LA8BA:  inc     $0677,x
        bne     LA8C2
        inc     $0678,x
LA8C2:  rts

LA8C3:  inc     $0690,x
        bne     LA8CB
        inc     $0691,x
LA8CB:  rts

LA8CC:  clc
        adc     $05ED,x
        sta     $05ED,x
        bcc     LA8D8
        inc     $05EE,x
LA8D8:  rts

LA8D9:  lda     map_y
        pha
        lda     #$4C
        pha
        jsr     Multiply8x8
        pla
        clc
        adc     map_x
        sta     $E6
        tay
        pla
        adc     #$00
        lsr     a
        ror     $E6
        lsr     a
        ror     $E6
        lsr     a
        ror     $E6
        sta     $E7
        lda     $E6
        clc
        adc     #$90
        sta     $E6
        lda     $E7
        adc     #$76
        sta     $E7
        tya
        and     #$07
        tax
        ldy     #$00
        lda     ($E6),y
        and     LA3B6,x
        rts

LA912:  sta     $06CC
        ldx     #$01
        jsr     SaveCursor
        lda     #$00
        sta     $06D2
        jsr     LAA8A
        bcc     LA933
        jsr     LA93A
        bcs     LA933
        jsr     LAA50
        ldx     #$01
        jsr     RestoreCursor
        sec
        rts

LA933:  ldx     #$01
        jsr     RestoreCursor
        clc
        rts

LA93A:  lda     #$05
        sta     $06CD
        ldy     #$00
LA941:  sty     $06D1
        jsr     LA96F
        bcs     LA94F
        jsr     LAA1C
        bcs     LA965
        rts

LA94F:  lda     $06D2
        beq     LA96D
        dec     $06D2
        lda     $06D1
        clc
        adc     #$03
        sta     $06D1
        lda     #$05
        sta     $06CD
LA965:  ldy     $06D1
        iny
        cpy     #$1C
        bcc     LA941
LA96D:  sec
        rts

LA96F:  lda     #$04
        jsr     RandomBelow
        sta     $06CF
        cmp     #$04
        bcc     LA97E
LA97B:  jmp     LA97B

LA97E:  sta     $06CE
        cmp     $06CD
        beq     LA9B4
        lda     $06CE
        jsr     LA9CD
        bcs     LA9B4
        ldy     $06A3
        lda     TileFlags,y
        and     #$30
        beq     LA9B4
        ldx     $06CE
        jsr     StepCursorOpposite
        lda     $06CE
        clc
        adc     #$02
        and     #$03
        sta     $06CD
        lda     $06D1
        lsr     a
        bcc     LA9B2
        jsr     LA9EF
LA9B2:  clc
        rts

LA9B4:  lda     $06CF
        cmp     #$04
        bcc     LA9BE
LA9BB:  jmp     LA9BB

LA9BE:  inc     $06CE
        lda     $06CE
        and     #$03
        cmp     $06CF
        bne     LA97E
        sec
        rts

LA9CD:  pha
        ldx     #$02
        jsr     SaveCursor
        pla
        tax
        cpx     #$04
        bcs     LA9E8
        jsr     StepCursorOpposite
        bcs     LA9E8
        jsr     SnapToBuildingCorner
        ldx     #$02
        jsr     RestoreCursor
        clc
        rts

LA9E8:  ldx     #$02
        jsr     RestoreCursor
        sec
        rts

LA9EF:  jsr     WramWriteEnable
        ldy     $06D2
        iny
        lda     map_x
        sta     $83EC,y
        lda     map_y
        sta     $8408,y
        sty     $06D2
        jmp     WramWriteDisable

LAA08:  ldy     $06D2
        lda     $83EC,y
        sta     map_x
        lda     $8408,y
        sta     map_y
        dey
        sty     $06D2
        rts

LAA1C:  ldx     #$00
LAA1E:  stx     $06D0
        txa
        jsr     LA9CD
        lda     $06A3
        ldx     $06CC
        bne     LAA37
        cmp     #$20
        bcc     LAA46
        cmp     #$64
        bcc     LAA44
        bcs     LAA46
LAA37:  dex
        bne     LAA40
        cmp     #$50
        bcs     LAA46
        bcc     LAA44
LAA40:  cmp     #$20
        bcs     LAA46
LAA44:  clc
        rts

LAA46:  ldx     $06D0
        inx
        cpx     #$04
        bne     LAA1E
        sec
        rts

LAA50:  ldx     $06D2
        beq     LAA7C
LAA55:  stx     $06D0
        jsr     LAA08
        jsr     LAA7D
        bcs     LAA7C
        jsr     SnapToBuildingCorner
        ldy     $06A3
        lda     TileFlags,y
        and     #$10
        bne     LAA76
        jsr     ReadMap38_7962
        clc
        adc     #$02
        jsr     LB822
LAA76:  ldx     $06D0
        dex
        bne     LAA55
LAA7C:  rts

LAA7D:  lda     map_x
        cmp     #$4C
        bcs     LAA89
        lda     map_y
        cmp     #$4C
LAA89:  rts

LAA8A:  ldx     #$02
        jsr     SaveCursor
        ldy     #$07
LAA91:  sty     $E6
        lda     map_x
        clc
        adc     LAAC8,y
        sta     map_x
        cmp     #$4C
        bcs     LAABA
        lda     map_y
        clc
        adc     LAAD0,y
        sta     map_y
        cmp     #$4C
        bcs     LAABA
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$30
        bne     LAAC6
LAABA:  ldx     #$02
        jsr     RestoreCursor
        ldy     $E6
        dey
        bpl     LAA91
        clc
        rts

LAAC6:  sec
        rts

LAAC8:  .byte   $FF,$FF,$00,$00,$01,$01,$02,$02
LAAD0:  .byte   $00,$01,$FF,$02,$FF,$02,$00,$01
LAAD8:  jsr     LB0CD
        lda     #$00
        sta     $06CC
        sta     $06CD
        sta     $06CE
        sta     $06CF
        sta     $06C2
LAAEC:  lda     #$00
        sta     $06C1
LAAF1:  jsr     LAC4A
        lda     $E6
        beq     LAB70
        jsr     LB8F5
        lda     $E7
        jsr     LB7F7
        jsr     LB10B
        sta     $E6
        lda     #$0F
        sec
        sbc     $E6
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $E8
        jsr     LB74B
        jsr     LB8F5
        jsr     ReadMap19_816A
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $E6
        lda     $E8
        sec
        sbc     $E6
        bcs     LAB28
        lda     #$00
LAB28:  sta     $E8
        jsr     LB8F5
        jsr     ReadMap19_80B5
        cmp     #$0B
        bcc     LAB3E
        lda     $E8
        sbc     #$14
        bcs     LAB3C
        lda     #$00
LAB3C:  sta     $E8
LAB3E:  lda     $E8
        clc
        adc     $06D3
        bcc     LAB48
        lda     #$FF
LAB48:  lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $E8
        lsr     a
        clc
        adc     $E8
        bne     LAB57
        lda     #$01
LAB57:  pha
        clc
        adc     $06CC
        sta     $06CC
        bcc     LAB64
        inc     $06CD
LAB64:  inc     $06CE
        bne     LAB6C
        inc     $06CF
LAB6C:  pla
        jsr     LB7F1
LAB70:  inc     $06C1
        lda     $06C1
        cmp     #$13
        beq     LAB7D
        jmp     LAAF1

LAB7D:  inc     $06C2
        lda     $06C2
        cmp     #$13
        beq     LAB8A
        jmp     LAAEC

LAB8A:  lda     $06CE
        ora     $06CF
        bne     LAB9A
        lda     #$00
        sta     $E6
        sta     $E7
        beq     LABB7
LAB9A:  lda     #$00
        sta     $E6
        sta     $E9
        lda     $06CC
        sta     $E7
        lda     $06CD
        sta     $E8
        lda     $06CE
        sta     $EA
        lda     $06CF
        sta     $EB
        jsr     Divide16
LABB7:  lda     $E6
        sta     $05F8
        lda     $E7
        sta     $05F9
        lda     #$00
        sta     $06C4
        sta     $06D0
        sta     $06D1
        sta     $06D2
        sta     $06D3
        jsr     LAE4A
        jsr     LAEEB
        lda     #$00
LABDA:  sta     map_y
        lda     #$00
LABDF:  sta     map_x
        jsr     ReadMap19_83ED
        pha
        cmp     #$00
        beq     LABFE
        inc     $06D0
        bne     LABF2
        inc     $06D1
LABF2:  clc
        adc     $06D2
        sta     $06D2
        bcc     LABFE
        inc     $06D3
LABFE:  pla
        jsr     LB7D9
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     LABDF
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     LABDA
        lda     #$00
        sta     $E6
        sta     $E9
        lda     $06D2
        sta     $E7
        lda     $06D3
        sta     $E8
        lda     $06D0
        sta     $EA
        lda     $06D1
        sta     $EB
        jsr     Divide16
        bcc     LAC3B
        lda     #$00
        sta     $E6
        sta     $E7
LAC3B:  lda     $E6
        sta     $05FC
        lda     $E7
        sta     $05FD
        lda     #$A0
        jmp     LB2E5

LAC4A:  lda     #$00
        sta     $E6
        sta     $E7
        lda     $06C2
        asl     a
        asl     a
        sta     map_y
LAC58:  lda     $06C1
        asl     a
        asl     a
        sta     map_x
LAC60:  jsr     SnapToBuildingCorner
        ldy     $06A3
        lda     TileFlags,y
        and     #$38
        beq     LAC71
        lda     #$01
        sta     $E6
LAC71:  jsr     LB0DE
        tya
        clc
        adc     $E7
        bcc     LAC7C
        lda     #$FF
LAC7C:  sta     $E7
        inc     map_x
        lda     map_x
        and     #$03
        bne     LAC60
        inc     map_y
        lda     map_y
        and     #$03
        bne     LAC58
        rts

LAC93:  jsr     LB0CD
        ldy     #$00
        sty     $06CC
        sty     $06CD
        sty     $06CE
        sty     $06CF
        sty     $06D0
        sty     $06D1
LACAA:  sty     map_y
        ldy     #$00
LACAF:  sty     map_x
        jsr     GetMapTile
        sta     $06A3
        tay
        lda     TileFlags,y
        and     #$08
        beq     LACF4
        jsr     LAD6D
        sta     $E7
        jsr     ReadMap19_83ED
        clc
        adc     $E7
        jsr     LB7F7
        lda     $06CC
        clc
        adc     map_x
        sta     $06CC
        bcc     LACDD
        inc     $06CD
LACDD:  lda     $06CE
        clc
        adc     map_y
        sta     $06CE
        bcc     LACEC
        inc     $06CF
LACEC:  inc     $06D0
        bne     LACF4
        inc     $06D1
LACF4:  ldy     map_x
        iny
        cpy     #$4C
        bne     LACAF
        ldy     map_y
        iny
        cpy     #$4C
        bne     LACAA
        ldy     #$02
        sty     $06C4
        jsr     LAE4A
        jsr     LAEEB
        jsr     LAE4A
        lda     #$04
        jsr     LB2E5
        lda     $06D0
        ora     $06D1
        beq     LAD64
        lda     $06CC
        sta     $E7
        lda     $06CD
        sta     $E8
        lda     $06D0
        sta     $EA
        lda     $06D1
        sta     $EB
        lda     #$00
        sta     $E6
        sta     $E9
        jsr     Divide16
        lda     $E7
        sta     $06BF
        lda     $06CE
        sta     $E7
        lda     $06CF
        sta     $E8
        lda     $06D0
        sta     $EA
        lda     $06D1
        sta     $EB
        lda     #$00
        sta     $E6
        sta     $E9
        jsr     Divide16
        lda     $E7
        sta     $06C0
        rts

LAD64:  lda     #$26
        sta     $06BF
        sta     $06C0
        rts

LAD6D:  lda     $06A3
        cmp     #$20
        bcs     LAD7C
        tay
        lda     LBAE4,y
        lsr     a
        lsr     a
        lsr     a
        rts

LAD7C:  cmp     #$40
        bcs     LAD88
        sec
        sbc     #$20
        tay
        lda     LBAFD,y
        rts

LAD88:  cmp     #$50
        bcs     LAD94
        sec
        sbc     #$40
        tay
        lda     LBB16,y
        rts

LAD94:  lda     #$00
        rts

LAD97:  lda     #$00
        sta     $06C4
        jsr     LB02D
        jsr     LAF8C
        lda     #$01
        sta     $06C4
        jsr     LB02D
        jmp     LAF8C

LADAD:  lda     #$00
        sta     $06CC
        sta     $06CD
        sta     $06D0
        sta     $06D1
LADBB:  sta     map_y
        lda     #$00
LADC0:  sta     map_x
        jsr     ReadMap19_8000
        beq     LADF1
        sta     $E7
        inc     $06D0
        bne     LADD2
        inc     $06D1
LADD2:  lda     #$0F
        sec
        sbc     $E7
        sta     $E7
        jsr     ReadMap19_821F
        clc
        adc     $E7
        sta     $E7
        jsr     LB6F5
        asl     a
        asl     a
        sta     $E6
        lda     $E7
        sec
        sbc     $E6
        bcs     LADF1
        lda     #$00
LADF1:  pha
        jsr     LB7EB
        pla
        clc
        adc     $06CC
        sta     $06CC
        bcc     LAE02
        inc     $06CD
LAE02:  lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     LADC0
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     LADBB
        lda     $06CC
        sta     $E7
        lda     $06CD
        sta     $E8
        lda     #$00
        sta     $E6
        sta     $E9
        lda     $06D0
        sta     $EA
        lda     $06D1
        sta     $EB
        jsr     Divide16
        bcc     LAE3B
        lda     #$00
        sta     $E6
        sta     $E7
LAE3B:  lda     $E6
        sta     $05FA
        lda     $E7
        sta     $05FB
        lda     #$40
        jmp     LB2E5

LAE4A:  lda     #$00
LAE4C:  sta     map_y
        lda     #$00
LAE51:  sta     map_x
        lda     #$00
        sta     $E7
        jsr     LAE81
        jsr     ReadMap19_83ED
        clc
        adc     $E7
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     LAE69
        lda     #$0F
LAE69:  jsr     LB7C6
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     LAE51
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     LAE4C
        rts

LAE81:  lda     map_x
        cmp     #$04
        bcc     LAE99
        sbc     #$04
        sta     map_x
        jsr     LAEE2
        lda     map_x
        clc
        adc     #$04
        sta     map_x
LAE99:  lda     map_x
        cmp     #$48
        bcs     LAEB1
        adc     #$04
        sta     map_x
        jsr     LAEE2
        lda     map_x
        sec
        sbc     #$04
        sta     map_x
LAEB1:  lda     map_y
        cmp     #$04
        bcc     LAEC9
        sbc     #$04
        sta     map_y
        jsr     LAEE2
        lda     map_y
        clc
        adc     #$04
        sta     map_y
LAEC9:  lda     map_y
        cmp     #$48
        bcs     LAEE1
        adc     #$04
        sta     map_y
        jsr     LAEE2
        lda     map_y
        sec
        sbc     #$04
        sta     map_y
LAEE1:  rts

LAEE2:  jsr     ReadMap19_83ED
        clc
        adc     $E7
        sta     $E7
        rts

LAEEB:  lda     #$00
LAEED:  sta     map_y
        lda     #$00
LAEF2:  sta     map_x
        lda     #$00
        sta     $E7
        jsr     LAF22
        jsr     LB672
        clc
        adc     $E7
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     LAF0A
        lda     #$0F
LAF0A:  jsr     LB7F7
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     LAEF2
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     LAEED
        rts

LAF22:  lda     map_x
        cmp     #$04
        bcc     LAF3A
        sbc     #$04
        sta     map_x
        jsr     LAF83
        lda     map_x
        clc
        adc     #$04
        sta     map_x
LAF3A:  lda     map_x
        cmp     #$48
        bcs     LAF52
        adc     #$04
        sta     map_x
        jsr     LAF83
        lda     map_x
        sec
        sbc     #$04
        sta     map_x
LAF52:  lda     map_y
        cmp     #$04
        bcc     LAF6A
        sbc     #$04
        sta     map_y
        jsr     LAF83
        lda     map_y
        clc
        adc     #$04
        sta     map_y
LAF6A:  lda     map_y
        cmp     #$48
        bcs     LAF82
        adc     #$04
        sta     map_y
        jsr     LAF83
        lda     map_y
        sec
        sbc     #$04
        sta     map_y
LAF82:  rts

LAF83:  jsr     ReadMap19_83ED
        clc
        adc     $E7
        sta     $E7
        rts

LAF8C:  lda     #$00
LAF8E:  sta     map_y
        lda     #$00
LAF93:  sta     map_x
        lda     #$00
        sta     $E7
        jsr     LAFC3
        jsr     LB6EF
        clc
        adc     $E7
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     LAFAB
        lda     #$0F
LAFAB:  jsr     LB84B
        lda     map_x
        clc
        adc     #$08
        cmp     #$4C
        bcc     LAF93
        lda     map_y
        clc
        adc     #$08
        cmp     #$4C
        bcc     LAF8E
        rts

LAFC3:  lda     map_x
        cmp     #$08
        bcc     LAFDB
        sbc     #$08
        sta     map_x
        jsr     LB024
        lda     map_x
        clc
        adc     #$08
        sta     map_x
LAFDB:  lda     map_x
        cmp     #$44
        bcs     LAFF3
        adc     #$08
        sta     map_x
        jsr     LB024
        lda     map_x
        sec
        sbc     #$08
        sta     map_x
LAFF3:  lda     map_y
        cmp     #$08
        bcc     LB00B
        sbc     #$08
        sta     map_y
        jsr     LB024
        lda     map_y
        clc
        adc     #$08
        sta     map_y
LB00B:  lda     map_y
        cmp     #$48
        bcs     LB023
        adc     #$08
        sta     map_y
        jsr     LB024
        lda     map_y
        sec
        sbc     #$08
        sta     map_y
LB023:  rts

LB024:  jsr     LB6EF
        clc
        adc     $E7
        sta     $E7
        rts

LB02D:  lda     #$00
LB02F:  sta     map_y
        lda     #$00
LB034:  sta     map_x
        lda     #$00
        sta     $E7
        jsr     LB063
        jsr     ReadMap10
        clc
        adc     $E7
        lsr     a
        cmp     #$0F
        bcc     LB04B
        lda     #$0F
LB04B:  jsr     LB853
        lda     map_x
        clc
        adc     #$08
        cmp     #$4C
        bcc     LB034
        lda     map_y
        clc
        adc     #$08
        cmp     #$4C
        bcc     LB02F
        rts

LB063:  lda     map_x
        cmp     #$08
        bcc     LB07B
        sbc     #$08
        sta     map_x
        jsr     LB0C4
        lda     map_x
        clc
        adc     #$08
        sta     map_x
LB07B:  lda     map_x
        cmp     #$44
        bcs     LB093
        adc     #$08
        sta     map_x
        jsr     LB0C4
        lda     map_x
        sec
        sbc     #$08
        sta     map_x
LB093:  lda     map_y
        cmp     #$08
        bcc     LB0AB
        sbc     #$08
        sta     map_y
        jsr     LB0C4
        lda     map_y
        clc
        adc     #$08
        sta     map_y
LB0AB:  lda     map_y
        cmp     #$44
        bcs     LB0C3
        adc     #$08
        sta     map_y
        jsr     LB0C4
        lda     map_y
        sec
        sbc     #$08
        sta     map_y
LB0C3:  rts

LB0C4:  jsr     ReadMap10
        clc
        adc     $E7
        sta     $E7
        rts

LB0CD:  jsr     WramWriteEnable
        ldy     #$00
        tya
LB0D3:  sta     $83ED,y
        iny
        cpy     #$B5
        bne     LB0D3
        jmp     WramWriteDisable

LB0DE:  ldy     #$02
        lda     $06A3
        cmp     #$50
        bcs     LB0F0
        cmp     #$40
        bcc     LB0F0
        bne     LB10A
        ldy     #$00
        rts

LB0F0:  ldy     #$03
        cmp     #$E6
        beq     LB10A
        cmp     #$62
        beq     LB10A
        cmp     #$64
        beq     LB10A
        cmp     #$60
        beq     LB10A
        ldy     #$0F
        cmp     #$B5
        beq     LB10A
        ldy     #$00
LB10A:  rts

LB10B:  lda     $06BF
        lsr     a
        lsr     a
        sec
        sbc     $06C1
        bcs     LB11B
        eor     #$FF
        clc
        adc     #$01
LB11B:  sta     $E6
        lda     $06C0
        lsr     a
        lsr     a
        sec
        sbc     $06C2
        bcs     LB12D
        eor     #$FF
        clc
        adc     #$01
LB12D:  clc
        adc     $E6
        cmp     #$0E
        bcc     LB136
        lda     #$0E
LB136:  rts

; If the tile is part of a building, moves the cursor to the building's corner
SnapToBuildingCorner:
        jsr     GetMapTile
        sta     $06A3
        ldy     #$00
        sty     $06A4
        and     #$F0
        cmp     #$80
        bne     LB177
        ldx     #$00
        jsr     SaveCursor
        lda     $06A3
        and     #$0F
        tay
        ldx     BuildingCornerDX,y
        beq     LB15E
LB158:  dec     map_x
        dex
        bne     LB158
LB15E:  ldx     BuildingCornerDY,y
        beq     LB169
LB163:  dec     map_y
        dex
        bne     LB163
LB169:  jsr     GetMapTile
        sta     $06A3
        inc     $06A4
        ldx     #$00
        jsr     RestoreCursor
LB177:  rts

BuildingCornerDX:
        .byte   $00,$01,$01,$00,$01,$02,$02,$02
        .byte   $00,$01,$02,$03,$03,$03,$03
BuildingCornerDY:
        .byte   $01,$01,$00,$02,$02,$02,$01,$00
        .byte   $03,$03,$03,$03,$02,$01,$00
; A = tile at ($06A1, $06A2)
GetMapTile:
        lda     map_y
        pha
        lda     #$4C
        pha
        jsr     Multiply8x8
        pla
        clc
        adc     #$00
        sta     $EC
        pla
        adc     #$60
        sta     $ED
        ldy     map_x
        lda     ($EC),y
        rts

; Writes A to the tile at ($06A1, $06A2)
SetMapTile:
        pha
        lda     map_y
        pha
        lda     #$4C
        pha
        jsr     Multiply8x8
        pla
        clc
        adc     #$00
        sta     $EC
        pla
        adc     #$60
        sta     $ED
        ldy     map_x
        jsr     WramWriteEnable
        pla
        sta     ($EC),y
        jmp     WramWriteDisable

; X = direction; carry set if the edge of the map stops it
StepCursor:
        cpx     #$00
        beq     CursorDown
        cpx     #$01
        beq     CursorLeft
        cpx     #$02
        beq     CursorUp
        cpx     #$03
        beq     CursorRight
        clc
        rts

; Same, with directions reversed
StepCursorOpposite:
        cpx     #$00
        beq     CursorUp
        cpx     #$01
        beq     CursorRight
        cpx     #$02
        beq     CursorDown
        cpx     #$03
        beq     CursorLeft
        clc
        rts

CursorUp:
        lda     map_y
        beq     CursorBlocked
        dec     map_y
        clc
        rts

CursorRight:
        lda     map_x
        cmp     #$4B
        beq     CursorBlocked
        inc     map_x
        clc
        rts

CursorDown:
        lda     map_y
        cmp     #$4B
        beq     CursorBlocked
        inc     map_y
        clc
        rts

CursorLeft:
        lda     map_x
        beq     CursorBlocked
        dec     map_x
        clc
        rts

CursorBlocked:
        sec
        rts

; X = slot
SaveCursor:
        lda     map_y
        sta     $06B9,x
        lda     map_x
        sta     $06BC,x
        rts

; X = slot
RestoreCursor:
        lda     $06B9,x
        sta     map_y
        lda     $06BC,x
        sta     map_x
        rts

; Zeroes the counters filled in by a map scan
ClearScanTotals:
        ldx     #$00
        txa
LB242:  sta     $0675,x
        inx
        cpx     #$2C
        bne     LB242
        sta     $05ED
        sta     $05EE
        sta     $05EF
        sta     $05F0
        sta     $05F1
        sta     $05F2
        lda     $062F
        and     #$C0
        sta     $062F
        jsr     WramWriteEnable
        ldy     #$00
        tya
LB26A:  sta     $83BB,y
        sta     $8389,y
        iny
        cpy     #$32
        bne     LB26A
        jmp     WramWriteDisable

LB278:  lda     #$00
LB27A:  sta     map_y
        lda     #$00
LB27F:  sta     map_x
        jsr     ReadMap19_82D4
        cmp     #$08
        beq     LB296
        bcs     LB290
        clc
        adc     #$01
        bne     LB293
LB290:  sec
        sbc     #$01
LB293:  jsr     LB7DF
LB296:  lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     LB27F
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     LB27A
        rts

LB2AB:  lda     #$00
LB2AD:  sta     map_y
        lda     #$00
LB2B2:  sta     map_x
        jsr     ReadMap38_7962
        cmp     #$03
        bcs     LB2C0
        lda     #$00
        beq     LB2CD
LB2C0:  cmp     #$0A
        bcs     LB2CA
        sec
        sbc     #$03
        jmp     LB2CD

LB2CA:  sec
        sbc     #$04
LB2CD:  jsr     LB822
        lda     map_x
        clc
        adc     #$02
        cmp     #$4C
        bcc     LB2B2
        lda     map_y
        clc
        adc     #$02
        cmp     #$4C
        bcc     LB2AD
        rts

LB2E5:  pha
        eor     #$FF
        and     $0103
        sta     $0103
        pla
        ora     $0108
        sta     $0108
        rts

LB2F6:  ora     $0103
        sta     $0103
        rts

; Steps tiles $E7-$EA towards $B4 until none are left
AdvanceTileAnimation:
        lda     $06A0
        beq     LB33A
        jsr     WramWriteEnable
        ldy     #$60
        sty     $E7
        ldy     #$00
        sty     $E6
        sty     $06A0
LB310:  lda     ($E6),y
        sec
        sbc     #$E7
        bcc     LB324
        cmp     #$04
        bcs     LB324
        tax
        lda     TileAnimationNext,x
        sta     ($E6),y
        sta     $06A0
LB324:  inc     $E6
        bne     LB32A
        inc     $E7
LB32A:  lda     $E6
        cmp     #$90
        lda     $E7
        sbc     #$76
        bne     LB310
        jsr     YieldToMainThread
        jmp     AdvanceTileAnimation

LB33A:  jmp     WramWriteDisable

TileAnimationNext:
        .byte   $E8,$E9,$EA,$B4
LB341:  jsr     ReadMap19_816A
        sta     $E7
        jsr     ReadMap19_8000
        sec
        sbc     $E7
        bcs     LB350
        lda     #$00
LB350:  pha
        lda     #$07
        pha
        jsr     Multiply8x8
        pla
        tax
        pla
        txa
        sec
        sbc     #$34
        rts

; Not referenced anywhere in the ROM
UnusedBlockDistance:
        jmp     BlockDistance

LB362:  lda     #$00
        rts

LB365:  jsr     ReadMap19_816A
        cmp     #$08
        bcs     LB3BE
        jsr     GetMapTile
        cmp     #$05
        bcs     LB393
        lda     $06B1
        cmp     #$09
        bcs     LB382
        ldy     $06A3
        iny
        tya
        jmp     SetMapTile

LB382:  jsr     ReadMap19_821F
        cmp     #$04
        bcc     LB3BE
        lda     #$00
        jsr     LB61A
        lda     #$01
        jmp     LB647

LB393:  cmp     #$15
        bcs     LB40D
        cmp     #$14
        bne     LB3F5
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        jsr     GetMapTile
        cmp     #$14
        bne     LB3BF
        lda     #$16
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$15
        jsr     SetMapTile
LB3BE:  rts

LB3BF:  lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        jsr     GetMapTile
        cmp     #$14
        bne     LB3EB
        lda     #$18
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$17
        jmp     SetMapTile

LB3EB:  lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

LB3F5:  lda     $06B1
        cmp     #$28
        bcs     LB40D
        lda     $06B1
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$01
        jsr     LB61A
        lda     #$01
        jmp     LB647

LB40D:  rts

LB40E:  jsr     GetMapTile
        cmp     #$35
        bcs     LB48C
        cmp     #$34
        bne     LB474
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        jsr     GetMapTile
        cmp     #$34
        bne     LB43D
        lda     #$36
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$35
        jsr     SetMapTile
        rts

LB43D:  lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        jsr     GetMapTile
        cmp     #$34
        bne     LB46A
        lda     #$38
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$37
        jsr     SetMapTile
        rts

LB46A:  lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

LB474:  jsr     ReadMap19_8000
        lsr     a
        cmp     $06B1
        bcc     LB48C
        lda     $06B1
        cmp     #$05
        bcs     LB48C
        jsr     LB628
        lda     #$01
        jsr     LB647
LB48C:  rts

LB48D:  lda     #$02
        jsr     RandomBelow
        sta     $06C3
        lda     $06B1
        cmp     #$04
        bcs     LB4A4
        jsr     LB639
        lda     #$01
        jsr     LB647
LB4A4:  rts

LB4A5:  jsr     GetMapTile
        cmp     #$15
        bne     LB4C9
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        rts

LB4C9:  cmp     #$16
        bne     LB4EA
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        rts

LB4EA:  cmp     #$17
        bne     LB50B
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

LB50B:  cmp     #$18
        bne     LB52C
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        rts

LB52C:  ldx     $06C3
        beq     LB550
        lda     $06B1
        beq     LB550
        cmp     #$18
        bcc     LB548
        sec
        sbc     #$18
        lsr     a
        lsr     a
        lsr     a
        jsr     LB61A
        lda     #$FF
        jmp     LB647

LB548:  lsr     a
        lsr     a
        sec
        sbc     #$01
        jmp     SetMapTile

LB550:  rts

LB551:  jsr     GetMapTile
        cmp     #$35
        bne     LB575
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        rts

LB575:  cmp     #$36
        bne     LB596
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        rts

LB596:  cmp     #$37
        bne     LB5B7
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

LB5B7:  cmp     #$38
        bne     LB5D8
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        rts

LB5D8:  lda     $06B1
        sec
        sbc     #$02
        bcc     LB5E8
        jsr     LB628
        lda     #$FF
        jmp     LB647

LB5E8:  lda     $06B1
        cmp     #$01
        bne     LB5F4
        lda     #$20
        jsr     SetMapTile
LB5F4:  rts

LB5F5:  lda     #$02
        jsr     RandomBelow
        sta     $06C3
        lda     $06B1
        sec
        sbc     #$02
        bcc     LB60D
        jsr     LB639
        lda     #$FF
        jmp     LB647

LB60D:  lda     $06B1
        cmp     #$01
        bne     LB619
        lda     #$40
        jsr     SetMapTile
LB619:  rts

LB61A:  sta     $E6
        lda     $06C3
        asl     a
        asl     a
        adc     $E6
        adc     #$05
        jmp     SetMapTile

LB628:  sta     $E6
        lda     $06C3
        asl     a
        asl     a
        adc     $06C3
        adc     $E6
        adc     #$21
        jmp     SetMapTile

LB639:  sta     $E6
        lda     $06C3
        asl     a
        asl     a
        adc     $E6
        adc     #$41
        jmp     SetMapTile

LB647:  sta     $E7
        jsr     ReadMap19_82D4
        clc
        adc     $E7
        jmp     LB7DF

LB652:  jsr     ReadMap19_816A
        sta     $E7
        jsr     ReadMap19_8000
        sec
        sbc     $E7
        ldx     #$00
        cmp     #$02
        bcc     LB66E
        inx
        cmp     #$05
        bcc     LB66E
        inx
        cmp     #$09
        bcc     LB66E
        inx
LB66E:  stx     $06C3
        rts

LB672:  ldy     $06C4
        beq     ReadMap19_816A
        dey
        beq     ReadMap19_82D4
        dey
        beq     ReadMap19_821F
        dey
        beq     ReadMap19_80B5
        dey
        beq     ReadMap19_8000
        bne     ReadMap19_83ED
ReadMap19_816A:
        ldx     #$6A
        ldy     #$81
        bne     ReadMap19
ReadMap19_82D4:
        ldx     #$D4
        ldy     #$82
        bne     ReadMap19
ReadMap19_821F:
        ldx     #$1F
        ldy     #$82
        bne     ReadMap19
ReadMap19_80B5:
        ldx     #$B5
        ldy     #$80
        bne     ReadMap19
ReadMap19_8000:
        ldx     #$00
        ldy     #$80
        bne     ReadMap19
ReadMap19_83ED:
        ldx     #$ED
        ldy     #$83
; X/Y = base of a 19x19 nibble map; reads the value for the cursor
ReadMap19:
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$13
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        jmp     ReadMapNibble

; 38x38 nibble map
ReadMap38_7962:
        ldx     #$62
        ldy     #$79
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$26
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        jmp     ReadMapNibble

; 10x10 nibble map chosen by $06C4
ReadMap10:
        ldy     $06C4
        beq     LB6F5
        dey
        beq     LB6FB
LB6EF:  ldx     #$ED
        ldy     #$83
        bne     LB6FF
LB6F5:  ldx     #$89
        ldy     #$83
        bne     LB6FF
LB6FB:  ldx     #$BB
        ldy     #$83
LB6FF:  tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$0A
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        lsr     a
ReadMapNibble:
        clc
        adc     MMC5_MUL_A
        sta     $EE
        lda     MMC5_MUL_B
        adc     #$00
        sta     $EF
        lsr     $EF
        ror     $EE
        ror     $E6
        pla
        clc
        adc     $EE
        sta     $EE
        pla
        adc     $EF
        sta     $EF
        ldy     #$00
        lda     ($EE),y
        bit     $E6
        bmi     LB748
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        rts

LB748:  and     #$0F
        rts

LB74B:  lda     #$00
        sta     $06D3
        jsr     LB793
        asl     $06D3
        asl     $06D3
        dec     $06C2
        bmi     LB761
        jsr     LB793
LB761:  inc     $06C2
        inc     $06C2
        lda     $06C2
        cmp     #$13
        bcs     LB771
        jsr     LB793
LB771:  dec     $06C2
        dec     $06C1
        bmi     LB77C
        jsr     LB793
LB77C:  inc     $06C1
        inc     $06C1
        lda     $06C1
        cmp     #$13
        bcs     LB78C
        jsr     LB793
LB78C:  dec     $06C1
        asl     $06D3
        rts

LB793:  lda     $06C2
        asl     a
        asl     a
        sta     map_y
LB79B:  lda     $06C1
        asl     a
        asl     a
        sta     map_x
LB7A3:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$04
        beq     LB7B1
        inc     $06D3
LB7B1:  inc     map_x
        lda     map_x
        and     #$03
        bne     LB7A3
        inc     map_y
        lda     map_y
        and     #$03
        bne     LB79B
        rts

LB7C6:  ldy     $06C4
        beq     LB7D9
        dey
        beq     LB7DF
        dey
        beq     LB7E5
        dey
        beq     LB7EB
        dey
        beq     LB7F1
        bne     LB7F7
LB7D9:  ldx     #$6A
        ldy     #$81
        bne     LB7FB
LB7DF:  ldx     #$D4
        ldy     #$82
        bne     LB7FB
LB7E5:  ldx     #$1F
        ldy     #$82
        bne     LB7FB
LB7EB:  ldx     #$B5
        ldy     #$80
        bne     LB7FB
LB7F1:  ldx     #$00
        ldy     #$80
        bne     LB7FB
LB7F7:  ldx     #$ED
        ldy     #$83
LB7FB:  cmp     #$10
        bcc     LB801
        lda     #$0F
LB801:  sta     $E5
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$13
        sta     $05A2
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        jmp     LB889

LB822:  ldx     #$62
        ldy     #$79
        cmp     #$10
        bcc     LB82C
        lda     #$0F
LB82C:  sta     $E5
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$26
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        jmp     LB889

LB84B:  ldy     $06C4
        beq     LB859
        dey
        beq     LB85F
LB853:  ldx     #$ED
        ldy     #$83
        bne     LB863
LB859:  ldx     #$89
        ldy     #$83
        bne     LB863
LB85F:  ldx     #$BB
        ldy     #$83
LB863:  cmp     #$10
        bcc     LB869
        lda     #$0F
LB869:  sta     $E5
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$0A
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        lsr     a
LB889:  clc
        adc     MMC5_MUL_A
        sta     $EE
        lda     MMC5_MUL_B
        adc     #$00
        sta     $EF
        lsr     $EF
        ror     $EE
        ror     $E6
        pla
        clc
        adc     $EE
        sta     $EE
        pla
        adc     $EF
        sta     $EF
        ldy     #$00
        lda     #$F0
        bit     $E6
        bmi     LB8BB
        asl     $E5
        asl     $E5
        asl     $E5
        asl     $E5
        lsr     a
        lsr     a
        lsr     a
        lsr     a
LB8BB:  and     ($EE),y
        ora     $E5
        jsr     WramWriteEnable
        sta     ($EE),y
        jmp     WramWriteDisable

; |dx|/8 + |dy|/8 between ($06BF,$06C0) and the cursor, at most 15; only reached from UnusedBlockDistance
BlockDistance:
        lda     $06BF
        sec
        sbc     map_x
        bcs     LB8D5
        eor     #$FF
        clc
        adc     #$01
LB8D5:  lsr     a
        lsr     a
        lsr     a
        sta     $E6
        lda     $06C0
        sec
        sbc     map_y
        bcs     LB8E8
        eor     #$FF
        clc
        adc     #$01
LB8E8:  lsr     a
        lsr     a
        lsr     a
        clc
        adc     $E6
        cmp     #$0F
        bcc     LB8F4
        lda     #$0F
LB8F4:  rts

LB8F5:  lda     $06C1
        asl     a
        asl     a
        sta     map_x
        lda     $06C2
        asl     a
        asl     a
        sta     map_y
        rts

LB906:  lda     map_x
        pha
        lda     map_y
        pha
        lda     $EE
        pha
        lda     $EF
        pha
        lda     $E6
        pha
        lda     $05A2
        pha
        lda     $05A3
        pha
        stx     map_x
        sty     map_y
        jsr     ReadMap38_7962
        cmp     #$0A
        bcc     LB93E
        lda     #$18
        sta     $053B
        ldy     #$00
        sty     $053C
        dey
        sty     $0539
        lda     #$02
        sta     $F2
LB93E:  pla
        sta     $05A3
        pla
        sta     $05A2
        pla
        sta     $E6
        pla
        sta     $EF
        pla
        sta     $EE
        pla
        sta     map_y
        pla
        sta     map_x
        rts

LB958:  lda     map_x
        pha
        lda     map_y
        pha
        ldx     $06D1
        jsr     StepCursorOpposite
        bcs     LB977
        jsr     LB981
        bcs     LB977
        pla
        sta     map_y
        pla
        sta     map_x
        clc
        rts

LB977:  pla
        sta     map_y
        pla
        sta     map_x
        sec
        rts

LB981:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        bpl     LB9DA
        tya
        cmp     #$60
        beq     LB9DA
        cmp     #$61
        beq     LB9DA
        lda     map_y
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$4C
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     map_x
        sta     $E6
        pha
        lda     MMC5_MUL_B
        adc     #$00
        lsr     a
        ror     $E6
        lsr     a
        ror     $E6
        lsr     a
        ror     $E6
        sta     $E7
        lda     $E6
        clc
        adc     #$90
        sta     $E6
        lda     $E7
        adc     #$76
        sta     $E7
        pla
        and     #$07
        tax
        ldy     #$00
        lda     BitMasksMsbFirst,x
        and     ($E6),y
        bne     LB9DA
        clc
        rts

LB9DA:  sec
        rts

BitMasksMsbFirst:
        .byte   $80,$40,$20,$10,$08,$04,$02,$01
TileFlags:
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$00,$00,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$00,$00,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$CA,$CA,$CA,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $CE,$CE,$CE,$CE,$CE,$CE,$CE,$CE
        .byte   $CE,$CE,$CE,$CE,$CE,$CE,$CE,$00
        .byte   $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0
        .byte   $C0,$C0,$C0,$C0,$C0,$C0,$C0,$00
        .byte   $02,$62,$62,$62,$62,$62,$62,$62
        .byte   $62,$62,$62,$62,$52,$52,$52,$52
        .byte   $52,$52,$52,$52,$52,$52,$52,$C2
        .byte   $C2,$C2,$C2,$C2,$C2,$C2,$C2,$C2
        .byte   $C2,$C2,$46,$06,$02,$00,$00,$52
        .byte   $52,$E2,$E2,$D2,$D2,$05,$06,$06
        .byte   $06,$06,$06,$06,$06,$06,$06,$06
        .byte   $06,$06,$06,$06,$06,$06,$46,$46
        .byte   $46,$46,$46,$46,$46,$46,$46,$46
        .byte   $46,$46,$46,$46,$46,$46,$46,$46
        .byte   $05,$05,$15,$15,$85,$85,$00,$00
        .byte   $00,$00,$00,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$05,$00,$05,$00
LBAE4:  .byte   $00,$04,$06,$08,$0C,$10,$18,$20
        .byte   $28,$10,$18,$20,$28,$10,$18,$20
        .byte   $28,$10,$18,$20,$28,$28,$28,$28
        .byte   $28
LBAFD:  .byte   $00,$01,$02,$03,$04,$05,$01,$02
        .byte   $03,$04,$05,$01,$02,$03,$04,$05
        .byte   $01,$02,$03,$04,$05,$05,$05,$05
        .byte   $05
LBB16:  .byte   $00,$01,$02,$03,$04,$01,$02,$03
        .byte   $04
LBB1F:  jsr     LBF14
        lda     $33
        beq     LBB47
        lsr     a
        bcc     LBB2C
        jmp     LBB4C

LBB2C:  lsr     a
        bcc     LBB32
        jmp     LBB93

LBB32:  lsr     a
        bcc     LBB38
        jmp     LBC91

LBB38:  lsr     a
        bcc     LBB3E
        jmp     LBC9D

LBB3E:  lsr     a
        bcc     LBB44
        jmp     LBC2E

LBB44:  jmp     LBCFD

LBB47:  rts

        .byte   $A0,$14,$D0,$02
LBB4C:  ldy     #$28
LBB4E:  tya
        pha
        lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$48
        cmp     #$48
        bne     LBB73
        jsr     LBDD2
        jsr     LBF02
LBB73:  pla
        tay
        dey
        bne     LBB4E
        lda     $33
        and     #$FE
        sta     $33
        ldy     #$06
        farcall_xy LogEvent, $00, $FA
        lda     #$20
        sta     $D8
        lda     #$01
        sta     $0515
        jmp     YieldToMainThread

LBB93:  lda     #$00
        sta     $06CC
        ldy     #$FA
LBB9A:  tya
        pha
        lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     GetMapTile
        cmp     #$BE
        bcc     LBC04
        cmp     #$CE
        bcs     LBC04
        ldy     #$03
LBBB9:  tya
        pha
        lda     map_x
        pha
        clc
        adc     LBC26,y
        sta     map_x
        lda     map_y
        pha
        clc
        adc     LBC2A,y
        sta     map_y
        jsr     LAA7D
        bcs     LBBF2
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$02
        beq     LBBF2
        jsr     LBDD6
        lda     $33
        and     #$FD
        sta     $33
        inc     $06CC
        lda     #$1E
        sta     $06C9
LBBF2:  pla
        sta     map_y
        pla
        sta     map_x
        pla
        tay
        lda     $06CC
        bne     LBC04
        dey
        bpl     LBBB9
LBC04:  pla
        tay
        lda     $06CC
        bne     LBC0E
        dey
        bne     LBB9A
LBC0E:  ldy     #$07
        farcall_xy LogEvent, $00, $FA
        lda     #$21
        sta     $D8
        lda     #$01
        sta     $0515
        jsr     YieldToMainThread
        jmp     LBF02

LBC26:  .byte   $00,$01,$00,$FF
LBC2A:  .byte   $FF,$00,$01,$00
LBC2E:  jsr     NextRandom
        clc
        adc     #$64
        bcc     LBC38
        lda     #$FF
LBC38:  sta     $06CE
        sta     $0674
LBC3E:  lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     SnapToBuildingCorner
        tay
        lda     TileFlags,y
        and     #$08
        beq     LBC69
        lda     $06CE
        and     #$03
        beq     LBC64
        lda     #$E7
        bne     LBC66
LBC64:  lda     #$E6
LBC66:  jsr     LBDD8
LBC69:  dec     $06CE
        bne     LBC3E
LBC6E:  jsr     YieldToMainThread
        lda     $0674
        bne     LBC6E
        ldy     #$0A
        farcall_xy LogEvent, $00, $FA
        lda     #$0A
        sta     $D8
        lda     #$01
        sta     $0515
        lda     $33
        and     #$EF
        sta     $33
        jmp     LBF02

LBC91:  lda     #$01
        sta     $0638
        lda     $33
        and     #$FB
        sta     $33
        rts

LBC9D:  lda     $013E
        and     #$30
        bne     LBCFC
        lda     $013E
        ora     #$20
        sta     $013E
        lda     #$4C
        sta     MMC5_CHR_BANK1
        sta     $05B1
        lda     #$4C
        jsr     RandomBelow
        sta     $0556
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     $0557
        sta     map_y
        lda     #$4C
        jsr     RandomBelow
        sta     $0562
        lda     #$4C
        jsr     RandomBelow
        sta     $0563
        lda     $33
        and     #$F7
        sta     $33
        ldy     #$09
        farcall_xy LogEvent, $00, $FA
        lda     #$23
        sta     $D8
        lda     #$01
        sta     $0515
        jsr     YieldToMainThread
        lda     #$30
        sta     $F2
        jmp     LBF02

LBCFC:  rts

LBCFD:  lda     $013E
        and     #$30
        bne     LBD73
        ldy     #$00
        lda     #$4C
        jsr     RandomBelow
        sta     $0554
        sta     map_x
        cmp     #$26
        bcs     LBD17
        ldy     #$4B
LBD17:  sty     $0560
        ldy     #$00
        lda     #$4C
        jsr     RandomBelow
        sta     $0555
        sta     map_y
        cmp     #$26
        bcs     LBD2D
        ldy     #$4B
LBD2D:  sty     $0560
        lda     #$97
        jsr     RandomBelow
        lsr     a
        bcs     LBD3D
        sta     $0560
        bcc     LBD40
LBD3D:  sta     $0561
LBD40:  lda     $013E
        ora     #$10
        sta     $013E
        lda     #$35
        sta     MMC5_CHR_BANK1
        sta     $05B1
        lda     $33
        and     #$DF
        sta     $33
        lda     #$01
        sta     $06CA
        ldy     #$0B
        farcall_xy LogEvent, $00, $FA
        lda     #$09
        sta     $D8
        lda     #$01
        sta     $0515
        jsr     YieldToMainThread
        jmp     LBF02

LBD73:  rts

LBD74:  lda     map_x
        pha
        lda     map_y
        pha
        lda     $EC
        pha
        lda     $ED
        pha
        lda     $05A4
        pha
        lda     $05A2
        pha
        lda     $05A3
        pha
        lda     $06CD
        pha
        stx     map_x
        sty     map_y
        ldy     #$E7
        jsr     NextRandom
        cmp     #$40
        bcs     LBDA3
        ldy     #$E6
LBDA3:  tya
        jsr     LBDD8
        ldy     #$00
        bcc     LBDAC
        iny
LBDAC:  sty     $06CA
        pla
        sta     $06CD
        pla
        sta     $05A3
        pla
        sta     $05A2
        pla
        sta     $05A4
        pla
        sta     $ED
        pla
        sta     $EC
        pla
        sta     map_y
        pla
        sta     map_x
        rts

LBDCE:  lda     #$B6
        bne     LBDD8
LBDD2:  lda     #$E6
        bne     LBDD8
LBDD6:  lda     #$B5
LBDD8:  sta     $06CD
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$01
        bne     LBDFA
        lda     TileFlags,y
        and     #$40
        beq     LBDF8
        lda     $06CD
        cmp     #$B5
        beq     LBDFC
        cpy     #$90
        bne     LBDFC
LBDF8:  clc
        rts

LBDFA:  sec
        rts

LBDFC:  tya
        and     #$F0
        cmp     #$80
        bne     LBE1B
        tya
        and     #$0F
        tay
        lda     map_x
        sec
        sbc     BuildingCornerDX,y
        sta     map_x
        lda     map_y
        sec
        sbc     BuildingCornerDY,y
        sta     map_y
LBE1B:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$08
        beq     LBE76
        cpy     #$64
        bne     LBE2E
        ldx     #$0E
        bne     LBE3C
LBE2E:  cpy     #$60
        bcc     LBE3A
        cpy     #$80
        bcs     LBE3A
        ldx     #$07
        bne     LBE3C
LBE3A:  ldx     #$02
LBE3C:  txa
        pha
        lda     map_x
        pha
        clc
        adc     BuildingCornerDX,x
        sta     map_x
        lda     map_y
        pha
        clc
        adc     BuildingCornerDY,x
        sta     map_y
        lda     $06CD
        jsr     SetMapTile
        pla
        sta     map_y
        pla
        sta     map_x
        pla
        tax
        dex
        bpl     LBE3C
        lda     #$04
        sta     $F2
        jsr     LBF02
        lda     $06CD
        jsr     SetMapTile
        clc
        rts

LBE76:  lda     $06CD
        cpy     #$E0
        bcc     LBE83
        cpy     #$E6
        bcs     LBE83
        lda     #$BD
LBE83:  jsr     SetMapTile
        sec
        rts

LBE88:  lda     #$00
LBE8A:  sta     map_y
        lda     #$00
LBE8F:  sta     map_x
        jsr     SnapToBuildingCorner
        lda     $06A3
        cmp     #$61
        bne     LBE9F
        jmp     LBEB4

LBE9F:  inc     map_x
        lda     map_x
        cmp     #$4C
        bne     LBE8F
        inc     map_y
        lda     map_y
        cmp     #$4C
        bne     LBE8A
        rts

LBEB4:  jsr     LBDD2
        ldx     #$00
LBEB9:  txa
        pha
        lda     map_x
        pha
        lda     map_y
        pha
        lda     #$1F
        jsr     RandomBelow
        clc
        adc     map_x
        sbc     #$0F
        cmp     #$4B
        bcs     LBEEA
        sta     map_x
        lda     #$1F
        jsr     RandomBelow
        clc
        adc     map_y
        sbc     #$0F
        cmp     #$4B
        bcs     LBEEA
        sta     map_y
        jsr     LBDCE
LBEEA:  pla
        sta     map_y
        pla
        sta     map_x
        pla
        tax
        inx
        cpx     #$50
        bne     LBEB9
        ldy     #$0C
        farcall_xy LogEvent, $00, $FA
LBF02:  lda     map_x
        sta     $0636
        lda     map_y
        sta     $0637
        lda     #$01
        sta     $0634
        rts

LBF14:  lda     $05A1
        cmp     #$02
        bne     LBF87
        lda     $059F
        beq     LBF87
        dec     $059F
        ldx     $059D
        cpx     #$05
        bne     LBF34
        lda     $059F
        and     #$0F
        bne     LBF87
        jmp     LBB93

LBF34:  lda     $059F
        bne     LBF87
        cpx     #$00
        bne     LBF40
        jmp     LBC2E

LBF40:  dex
        dex
        dex
        bne     LBF81
LBF45:  lda     $013E
        and     #$30
        bne     LBF45
        lda     #$1A
        jsr     RandomBelow
        adc     #$2D
        sta     $0554
        sta     map_x
        lda     #$1A
        jsr     RandomBelow
        sta     $0555
        sta     map_y
        lda     #$00
        sta     $0560
        lda     #$4B
        sta     $0561
        lda     #$97
        jsr     RandomBelow
        lsr     a
        bcs     LBF7B
        sta     $0560
        bcc     LBF7E
LBF7B:  sta     $0561
LBF7E:  jmp     LBD40

LBF81:  dex
        bne     LBF87
        jmp     LBE88

LBF87:  rts

LBF88:  ldy     #$00
        sty     $06CC
        sty     $06CD
        sty     $EA
        iny
        sty     $EB
        lda     #$00
LBF97:  sta     map_y
        lda     #$00
LBF9C:  sta     map_x
        jsr     ReadMap19_8000
        cmp     #$00
        beq     LBFBB
        jsr     ReadMap38_7962
        clc
        adc     $06CC
        sta     $06CC
        bcc     LBFB5
        inc     $06CD
LBFB5:  inc     $EA
        bne     LBFBB
        inc     $EB
LBFBB:  lda     map_x
        clc
        adc     #$02
        cmp     #$4C
        bcc     LBF9C
        lda     map_y
        clc
        adc     #$02
        cmp     #$4C
        bcc     LBF97
        lda     #$00
        sta     $E6
        sta     $E9
        lda     $06CC
        sta     $E7
        lda     $06CD
        sta     $E8
        jsr     Divide16
        lda     #$02
        pha
        lda     #$66
        pha
        lda     $E7
        pha
        lda     $E6
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     $0656
        pla
        sta     $0657
        pla
        rts

        .byte   $00,$00,$A0,$28
