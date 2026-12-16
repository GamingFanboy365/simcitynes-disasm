; PRG bank $05 (8 KiB). Moving sprites and the cursor, run from the NMI.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export UpdateMovers, QueueAirCrash, MoverBit1, MoverBit0, MoverBit2
.export MoverBit3, MoverBit4, MoverBit5, UnusedMoverCode, UpdateCursorSprite
.export UnusedRts, SetEraChrBanks, EraChrBanks

; Labels other banks may use (they are auto-imported there).

.segment "BANK05"

UpdateMovers:
        lda     $0102
        beq     L8006
        rts

L8006:  lda     $012D
        beq     L800F
        lda     #$50
        sta     oam_used
L800F:  lda     $0638
        beq     L801C
        jsr     QueueAirCrash
        lda     #$00
        sta     $0638
L801C:  jsr     SetEraChrBanks
        lda     $013E
        and     #$02
        beq     L8029
        jsr     MoverBit1
L8029:  lda     $013E
        lsr     a
        bcc     L8032
        jsr     MoverBit0
L8032:  lda     $013E
        and     #$20
        beq     L803C
        jsr     MoverBit5
L803C:  lda     $013E
        and     #$10
        beq     L8046
        jsr     MoverBit4
L8046:  lda     $013E
        and     #$08
        beq     L8050
        jsr     MoverBit3
L8050:  lda     $013E
        and     #$04
        beq     L805A
        jsr     MoverBit2
L805A:  lda     $013E
        and     #$03
        cmp     #$03
        bne     L8076
        lda     $054C
        cmp     $054E
        bne     L8076
        lda     $054D
        cmp     $054F
        bne     L8076
        jsr     QueueAirCrash
L8076:  rts

; Shows banner $22 ('Air crash') at the position in $054E/$054F
QueueAirCrash:
        lda     #$22
        sta     banner_number
        ldx     $054E
        stx     $0636
        ldy     $054F
        stx     $0637
        lda     #$01
        sta     $0634
        sta     $0515
        jsr     L8C5E
        lda     $013E
        and     #$FD
        sta     $013E
        lda     #$04
        sta     sfx2_request
        lda     tmp0
        pha
        lda     tmp0+1
        pha
        lda     tmp2
        pha
        lda     tmp2+1
        pha
        lda     tmp4
        pha
        lda     tmp4+1
        pha
        ldy     #$08
        farcall LogEvent, $00, $FA
        pla
        sta     tmp4+1
        pla
        sta     tmp4
        pla
        sta     tmp2+1
        pla
        sta     tmp2
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        rts

MoverBit1:
        lda     #$01
        sta     $0143
        jsr     L883F
        bit     $0146
        bpl     L80DC
        jmp     L8167

L80DC:  ldx     $1C
        cpx     $0143
        bne     L8101
        lda     $056D
        beq     L80EB
        jmp     L822D

L80EB:  jsr     L8B7A
        cmp     #$FF
        bne     L80F8
        jsr     L88B2
        jmp     L8104

L80F8:  sta     $0565
        jsr     L81C2
        jsr     L81DA
L8101:  jmp     L8105

L8104:  rts

L8105:  ldx     $012D
        beq     L8110
        jsr     L8BFF
        jmp     L885D

L8110:  ldy     $0143
        beq     L812C
        cpy     #$02
        beq     L8149
        cpy     #$04
        beq     L8138
        cpy     #$05
        beq     L815E
L8121:  lda     $0564,y
L8124:  sta     $4A
        jsr     L89E9
        jmp     L885D

L812C:  lda     $0564
        ldx     $013F
        jsr     L89DC
        jmp     L885D

L8138:  lda     $014E
        sta     $4A
        jsr     L89E9
        ldx     $0506
        ldy     $0507
        jmp     L8C5E

L8149:  lda     sim_year
        sec
        sbc     #$9E
        lda     sim_year+1
        sbc     #$07
        bcs     L8121
        lda     $0564,y
        clc
        adc     #$08
        bne     L8124
L815E:  ldx     $0145
        lda     L9D36,x
        jmp     L8124

L8167:  ldx     $1C
        cpx     $0143
        bne     L8171
        jsr     L81C2
L8171:  dec     $0147
        bne     L8196
        lda     #$20
        sta     $0147
        lda     $0146
        and     #$7F
        sec
        sbc     #$01
        beq     L81A1
        ora     #$80
        sta     $0146
        cmp     #$84
        bne     L8193
        lda     #$06
        sta     $0565
L8193:  jsr     L81C2
L8196:  lda     $0146
        and     #$7F
        tax
        lda     L81B9,x
        bne     L81A6
L81A1:  sta     $0146
        lda     #$08
L81A6:  sta     $4A
        ldx     $012D
        beq     L81B3
        jsr     L8BFF
        jmp     L885D

L81B3:  jsr     L89E9
        jmp     L885D

L81B9:  .byte   $00,$08,$09,$0A,$0B,$0F,$0E,$0D
        .byte   $0C
L81C2:  ldy     $0143
        lda     $0564,y
        asl     a
        tax
        lda     $0143
        asl     a
        tay
        pha
        jsr     L886F
        inx
        pla
        tay
        iny
        jmp     L886F

L81DA:  lda     $0565
        beq     L8202
        cmp     #$04
        bcs     L8202
        lda     $054E
        cmp     $0148
        bne     L8202
        lda     $054F
        cmp     $0149
        bne     L8202
        lda     #$88
        sta     $0146
        lda     #$20
        sta     $0147
        lda     #$02
        sta     $0565
L8202:  rts

MoverBit0:
        lda     #$00
        sta     $0143
        jsr     L883F
        ldx     $1C
        cpx     $0143
        bne     L822A
        lda     $056C
        beq     L821A
        jmp     L822D

L821A:  jsr     L8B7A
        cmp     #$FF
        bne     L8224
        jmp     L88B2

L8224:  sta     $0564
        jsr     L81C2
L822A:  jmp     L8105

L822D:  ldy     $0143
        lda     $056C,y
        clc
        adc     $0564,y
        and     #$07
        sta     $0564,y
        cmp     $0568,y
        bne     L8246
        lda     #$00
        sta     $056C,y
L8246:  jmp     L8105

MoverBit2:
        lda     #$02
        sta     $0143
        jsr     L883F
        ldx     $1C
        cpx     $0143
        bne     L826A
        lda     $056E
        beq     L8260
        jmp     L822D

L8260:  jsr     L826D
        cmp     #$FF
        bne     L8260
        jsr     L8292
L826A:  jmp     L8105

L826D:  lda     $0153
        cmp     #$04
        bne     L828E
        lda     $0154
        cmp     #$04
        bne     L828E
        lda     $0506
        cmp     $055C
        bne     L828E
        lda     $0507
        cmp     $055D
        bne     L828E
        lda     #$FF
        rts

L828E:  lda     $0566
        rts

L8292:  jsr     L88E1
        lda     #$00
        sta     $17
        lda     $0566
        tax
        clc
        adc     #$04
        and     #$07
        sta     $18
        jsr     L82ED
        txa
        cmp     $0566
        beq     L82D1
        ldy     $0143
        pha
        ldx     $0564,y
        stx     $18
        sta     $0568,y
        asl     a
        asl     a
        asl     a
        adc     $18
        tax
        lda     L9ED6,x
        sta     $056C,y
        lda     $18
        clc
        adc     $056C,y
        and     #$07
        sta     $0566
        pla
L82D1:  asl     a
        tax
        lda     $0143
        asl     a
        tay
        lda     $0558,y
        clc
        adc     L89CC,x
        sta     $0558,y
        lda     $0559,y
        clc
        adc     L89CD,x
        sta     $0559,y
        rts

L82ED:  lda     L8318,x
        tay
        bpl     L82FB
        dec     $16
        lda     ($15),y
        inc     $16
        bne     L82FD
L82FB:  lda     ($15),y
L82FD:  cmp     #$FE
        bne     L830B
        jsr     L898D
        bcc     L830B
        cpx     $18
        beq     L830B
        rts

L830B:  inx
        txa
        and     #$07
        tax
        cmp     $0566
        bne     L82ED
        ldx     $18
        rts

L8318:  .byte   $B4,$B5,$01,$4D,$4C,$4B,$FF,$B3
MoverBit3:
        lda     #$03
        sta     $0143
        jsr     L883F
        ldx     $1C
        cpx     $0143
        bne     L8347
        lda     $056F
        beq     L8337
        jmp     L822D

L8337:  jsr     L834A
        cmp     #$FF
        bne     L8344
        jsr     L836E
        jmp     L8105

L8344:  jsr     L81C2
L8347:  jmp     L8105

L834A:  ldx     $0155
        lda     $0567
        and     #$02
        bne     L8357
        ldx     $0156
L8357:  cpx     #$04
        bne     L836D
        lda     $0506
        cmp     $055E
        bne     L836D
        lda     $0507
        cmp     $055F
        bne     L836D
        lda     #$FF
L836D:  rts

L836E:  jsr     L88E1
        lda     #$00
        sta     $17
        lda     $0567
        tax
        clc
        adc     #$04
        and     #$07
        sta     $18
        ldx     #$00
        ldy     #$00
        lda     ($15),y
L8386:  cmp     L83F1,x
        beq     L83A1
        inx
        cpx     #$11
        bcc     L8386
        lda     $0571
        bne     L8398
        jmp     L8434

L8398:  lda     $0567
        and     #$02
        beq     L83AE
        bne     L83A5
L83A1:  cpx     #$04
        bcs     L83AA
L83A5:  ldy     #$00
        jmp     L8402

L83AA:  cpx     #$08
        bcs     L83B3
L83AE:  ldy     #$01
        jmp     L8402

L83B3:  cpx     #$0C
        bcs     L83BA
        jmp     L8451

L83BA:  cpx     #$10
        bcs     L83C1
        jmp     L84A3

L83C1:  inc     $0572
        lda     $0567
        asl     a
        sta     $0118
        lda     $0572
        and     #$03
        clc
        adc     $0118
        tax
        lda     L83E1,x
        beq     L83DE
        tax
        jmp     L8451

L83DE:  jmp     L8479

L83E1:  .byte   $00,$08,$00,$09,$00,$09,$00,$0B
        .byte   $00,$0A,$00,$0B,$00,$08,$00,$0A
L83F1:  .byte   $9C,$E2,$BB,$B7,$9D,$E3,$BC,$B8
        .byte   $9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5
        .byte   $A6
L8402:  lda     $0506,y
        beq     L840D
        cmp     #$4B
        bne     L8425
        iny
        iny
L840D:  ldx     $0567
        txa
        cmp     L844D,y
        beq     L841E
        ldx     $18
        stx     $0567
        stx     $056B
L841E:  jsr     L84E6
        bcc     L8434
        bcs     L844A
L8425:  ldx     $0567
        jsr     L84E6
        bcs     L844A
        ldx     $18
        jsr     L84E6
        bcs     L8442
L8434:  lda     $013E
        and     #$F7
        sta     $013E
        lda     #$00
        sta     $0571
        rts

L8442:  lda     $18
        sta     $0567
        sta     $056B
L844A:  jmp     L8479

L844D:  .byte   $02,$04,$06,$00
L8451:  txa
        sec
        sbc     #$08
        asl     a
        asl     a
        tax
        lda     $0567
        lsr     a
        lsr     a
        bcs     L8461
        inx
        inx
L8461:  lda     L8493,x
        sta     $056B
        lda     L8494,x
        sta     $056F
        ldx     $0155
        lda     $0156
        sta     $0155
        stx     $0156
L8479:  lda     $056B
        asl     a
        tax
        lda     $055E
        clc
        adc     L89CC,x
        sta     $055E
        lda     $055F
        clc
        adc     L89CD,x
        sta     $055F
        rts

L8493:  .byte   $04
L8494:  .byte   $FF,$02,$01,$04,$01,$06,$FF,$00
        .byte   $01,$02,$FF,$00,$FF,$06,$01
L84A3:  inc     $0572
        txa
        sec
        sbc     #$0C
        asl     a
        asl     a
        asl     a
        clc
        adc     $0567
        tax
        lda     $0572
        and     #$01
        beq     L84BA
        inx
L84BA:  lda     L84C6,x
        beq     L84C3
        tax
        jmp     L8451

L84C3:  jmp     L8479

L84C6:  .byte   $00,$08,$00,$00,$00,$0A,$08,$0A
        .byte   $00,$09,$09,$0B,$00,$0B,$00,$00
        .byte   $08,$09,$00,$09,$00,$00,$00,$08
        .byte   $00,$00,$00,$0B,$0A,$0B,$00,$0A
L84E6:  ldy     L8318,x
        bpl     L84F3
        dec     $16
        lda     ($15),y
        inc     $16
        bne     L84F5
L84F3:  lda     ($15),y
L84F5:  cmp     #$7D
        bne     L84FC
        jmp     L857F

L84FC:  cmp     #$80
        bcc     L852F
        cmp     #$88
        bcc     L8531
        cmp     #$9C
        bcc     L852F
        cmp     #$A7
        bcc     L8528
        cmp     #$B7
        bcc     L852F
        cmp     #$B9
        bcc     L8528
        cmp     #$BB
        bcc     L852F
        cmp     #$BD
        bcc     L8528
        cmp     #$E2
        bcc     L852F
        cmp     #$E4
        bcs     L852F
        lda     #$03
        bne     L852A
L8528:  lda     #$00
L852A:  sta     $0571
        sec
        rts

L852F:  clc
        rts

L8531:  lda     $0571
        bne     L858A
        lda     $18
        pha
        txa
        pha
        cpy     #$80
        bcc     L855B
        dec     $16
        lda     ($15),y
        and     #$0F
        tax
        lda     $15
        sec
        sbc     L858C,x
        sta     $18
        lda     $16
        sbc     #$00
        sta     $19
        inc     $16
        lda     ($18),y
        jmp     L8570

L855B:  lda     ($15),y
        and     #$0F
        tax
        lda     $15
        sec
        sbc     L858C,x
        sta     $18
        lda     $16
        sbc     #$00
        sta     $19
        lda     ($18),y
L8570:  sta     $19
        pla
        tax
        pla
        sta     $18
        lda     $19
        cmp     #$7D
        beq     L857F
        clc
        rts

L857F:  lda     $0567
        and     #$02
        lsr     a
        adc     #$01
        sta     $0571
L858A:  sec
        rts

L858C:  .byte   $4C,$4D,$01,$98,$99,$9A,$4E,$02
MoverBit4:
        ldx     #$00
L8596:  dex
        bne     L8596
        lda     #$04
        sta     $0143
        bit     $014C
        bmi     L85A9
        jsr     L8741
        jmp     L85D8

L85A9:  jsr     L883F
        lda     $1C
        cmp     $0143
        bne     L85D5
        dec     $014A
        beq     L85C3
        cmp     #$07
        bcc     L85C6
        lda     #$02
        sta     $014A
        bne     L85C6
L85C3:  jsr     L8630
L85C6:  lda     $014B
        cmp     #$20
        beq     L85D5
        jsr     L86C6
        bcs     L85D8
        jsr     L883F
L85D5:  jmp     L8105

L85D8:  rts

L85D9:  lda     $014C
        and     #$7F
        beq     L85E9
        lda     $014D
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bne     L85EE
L85E9:  lda     $014D
        and     #$0F
L85EE:  tax
        lda     $06CA
        bne     L85FB
        lda     $014B
        cmp     #$20
        beq     L8602
L85FB:  lda     L9D51,x
        sta     MMC5_CHR_BANK1
        rts

L8602:  lda     L9D55,x
        sta     MMC5_CHR_BANK1
        rts

L8609:  ldx     #$00
        lda     $014D
        and     #$01
        beq     L8613
        inx
L8613:  lda     $014D
        and     #$10
        beq     L861C
        inx
        inx
L861C:  lda     $014C
        and     #$7F
        bne     L8628
        txa
        clc
        adc     #$04
        tax
L8628:  lda     L9D59,x
        sta     MMC5_CHR_BANK1
        txa
        rts

L8630:  inc     $014B
L8633:  jsr     L85D9
        lda     $014C
        and     #$7F
        beq     L8645
        lda     $014D
        lsr     a
        lsr     a
        lsr     a
        bne     L864B
L8645:  lda     $014D
        and     #$0F
        asl     a
L864B:  sta     $17
        ldy     $06CA
        beq     L8657
        clc
        adc     #$08
        sta     $17
L8657:  tax
        lda     L9D61,x
        sta     $16
        lda     L9D62,x
        sta     $15
        ldy     $014B
L8665:  lda     ($15),y
        bne     L86A2
        ldy     #$00
        sty     $014B
        lda     $014C
        and     #$7F
        eor     #$01
        tay
        lda     $0554,y
        cmp     $0560,y
        beq     L8665
        lda     $014C
        and     #$7F
        sta     $17
        lda     $014C
        eor     #$01
        sta     $014C
        lda     $06CA
        bne     L8633
        jsr     L8609
        clc
        adc     #$14
        sta     $014E
        lda     #$02
        sta     $014A
        bne     L86C5
L86A2:  sta     $014A
        ldx     $17
        lda     L9DB4,x
        sta     $16
        lda     L9DB5,x
        sta     $15
        ldy     $014B
        lda     ($15),y
        sta     $014E
        cmp     #$10
        bcc     L86C5
        cmp     #$14
        bcs     L86C5
        lda     #$01
        sta     sfx2_request
L86C5:  rts

L86C6:  lda     $014C
        and     #$01
        tay
        lda     $014D
        and     L873F,y
        bne     L86ED
        lda     $0157,y
        clc
        adc     #$01
        and     #$07
        sta     $0157,y
        bne     L872E
        lda     $0554,y
        clc
        adc     #$01
        sta     $0554,y
        jmp     L8705

L86ED:  lda     $0157,y
        sec
        sbc     #$01
        and     #$07
        sta     $0157,y
        cmp     #$07
        bne     L872E
        lda     $0554,y
        sec
        sbc     #$01
        sta     $0554,y
L8705:  lda     $0554,y
        cmp     $0560,y
        bne     L872E
        tya
        eor     #$01
        tay
        lda     $0554,y
        cmp     $0560,y
        beq     L8730
        lda     #$00
        sta     $014A
        lda     #$1F
        sta     $014B
        lda     $014C
        eor     #$01
        sta     $014C
        jsr     L8630
L872E:  clc
        rts

L8730:  lda     $013E
        and     #$EF
        sta     $013E
        lda     #$00
        sta     $014C
        sec
        rts

L873F:  .byte   $01,$10
L8741:  lda     #$20
        sta     $014D
        lda     #$01
        sta     $014A
        ldx     #$00
        lda     frame_counter
        lsr     a
        bcc     L8754
        ldx     #$01
L8754:  txa
        ora     #$80
        sta     $014C
        lda     $0560
        cmp     $0554
        bcs     L876A
        lda     $014D
        ora     #$01
        sta     $014D
L876A:  lda     $0561
        cmp     $0555
        bcs     L877A
        lda     $014D
        ora     #$30
        sta     $014D
L877A:  rts

        .byte   $02,$04,$02,$00,$06,$04,$06,$00
MoverBit5:
        lda     #$4C
        sta     MMC5_CHR_BANK1
        lda     #$05
        sta     $0143
        jsr     L883F
        ldx     $1C
        cpx     $0143
        bne     L87B6
        lda     $0145
        clc
        adc     #$01
        cmp     #$1B
        bcc     L87A3
        lda     #$00
L87A3:  sta     $0145
        jsr     L87BA
        cmp     #$FF
        beq     L87B9
        ldx     $0506
        ldy     $0507
        jsr     L8C5E
L87B6:  jmp     L8105

L87B9:  rts

L87BA:  ldx     #$00
        stx     $15
        lda     $0506
        cmp     $0508
        beq     L87D8
        bcc     L87CF
        ldx     #$FF
        sbc     $0508
        bcs     L87D8
L87CF:  ldx     #$01
        lda     $0508
        sec
        sbc     $0506
L87D8:  sta     $15
        ldy     #$00
        lda     $0507
        cmp     $0509
        beq     L8834
        bcc     L87F1
        sbc     $0509
        cmp     $15
        bcc     L8806
        ldy     #$FF
        bmi     L87FE
L87F1:  lda     $0509
        sec
        sbc     $0507
        cmp     $15
        bcc     L8806
        ldy     #$01
L87FE:  sty     $15
        ldx     #$0B
        ldy     #$01
        bne     L880C
L8806:  stx     $15
        ldx     #$0A
        ldy     #$00
L880C:  lda     $0159,y
        clc
        adc     $15
        and     #$07
        sta     $0159,y
        bne     L881F
        lda     $15
        bmi     L8833
        bpl     L8827
L881F:  cmp     #$07
        bne     L8833
        lda     $15
        bpl     L8833
L8827:  lda     $054C,x
        clc
        adc     $15
        sta     $054C,x
        sta     $0506,y
L8833:  rts

L8834:  lda     $013E
        and     #$DF
        sta     $013E
        lda     #$FF
        rts

L883F:  lda     $0143
        asl     a
        tax
        lda     $054C,x
        sta     $0506
        lda     $054D,x
        sta     $0507
        lda     $0558,x
        sta     $0508
        lda     $0559,x
        sta     $0509
        rts

L885D:  lda     $0143
        asl     a
        tax
        lda     $0506
        sta     $054C,x
        lda     $0507
        sta     $054D,x
        rts

L886F:  lda     L98C7,x
        beq     L88A9
        bpl     L8891
        clc
        adc     $014F,y
        and     #$07
        sta     $014F,y
        cmp     #$07
        bne     L88A9
        txa
        and     #$01
        tay
        lda     $0506,y
        sec
        sbc     #$01
        sta     $0506,y
        rts

L8891:  clc
        adc     $014F,y
        and     #$07
        sta     $014F,y
        bne     L88A9
        txa
        and     #$01
        tay
        lda     $0506,y
        clc
        adc     #$01
        sta     $0506,y
L88A9:  rts

        .byte   $FF,$FD,$FB,$F7,$EF,$DF,$BF,$7F
L88B2:  lda     $0143
        asl     a
        tay
        jsr     L8BDC
        sta     $0558,y
        jsr     L8BDC
        sta     $0559,y
        jsr     L883F
        jsr     L8B7A
        cmp     #$FF
        beq     L88B2
        ldy     $0143
        sta     $0568,y
        asl     a
        asl     a
        asl     a
        adc     $0564,y
        tax
        lda     L9ED6,x
        sta     $056C,y
        rts

L88E1:  ldy     $0507
        lda     L88F5,y
        clc
        adc     $0506
        sta     $15
        lda     L8941,y
        adc     #$00
        sta     $16
        rts

L88F5:  .byte   $00,$4C,$98,$E4,$30,$7C,$C8,$14
        .byte   $60,$AC,$F8,$44,$90,$DC,$28,$74
        .byte   $C0,$0C,$58,$A4,$F0,$3C,$88,$D4
        .byte   $20,$6C,$B8,$04,$50,$9C,$E8,$34
        .byte   $80,$CC,$18,$64,$B0,$FC,$48,$94
        .byte   $E0,$2C,$78,$C4,$10,$5C,$A8,$F4
        .byte   $40,$8C,$D8,$24,$70,$BC,$08,$54
        .byte   $A0,$EC,$38,$84,$D0,$1C,$68,$B4
        .byte   $00,$4C,$98,$E4,$30,$7C,$C8,$14
        .byte   $60,$AC,$F8,$44
L8941:  .byte   $60,$60,$60,$60,$61,$61,$61,$62
        .byte   $62,$62,$62,$63,$63,$63,$64,$64
        .byte   $64,$65,$65,$65,$65,$66,$66,$66
        .byte   $67,$67,$67,$68,$68,$68,$68,$69
        .byte   $69,$69,$6A,$6A,$6A,$6A,$6B,$6B
        .byte   $6B,$6C,$6C,$6C,$6D,$6D,$6D,$6D
        .byte   $6E,$6E,$6E,$6F,$6F,$6F,$70,$70
        .byte   $70,$70,$71,$71,$71,$72,$72,$72
        .byte   $73,$73,$73,$73,$74,$74,$74,$75
        .byte   $75,$75,$75,$76
L898D:  lda     $0506
        beq     L89A8
        cmp     #$4B
        beq     L89AE
        lda     $0507
        beq     L89B8
        cmp     #$4B
        beq     L89C2
L899F:  sec
        rts

L89A1:  inx
        txa
        and     #$07
        tax
        clc
        rts

L89A8:  cpx     #$05
        bcc     L899F
        bcs     L89A1
L89AE:  cpx     #$01
        bcc     L899F
        cpx     #$04
        bcc     L89A1
        bcs     L899F
L89B8:  cpx     #$02
        bcc     L89A1
        cpx     #$07
        beq     L89A1
        bne     L899F
L89C2:  cpx     #$03
        bcc     L899F
        cpx     #$06
        bcc     L89A1
        bcs     L899F
L89CC:  brk
L89CD:  .byte   $FF,$01,$FF,$01,$00,$01,$01,$00
        .byte   $01,$FF,$01,$FF,$00,$FF,$FF
L89DC:  asl     a
        asl     a
        sta     $4A
        txa
        lsr     a
        and     #$01
        clc
        adc     $4A
        sta     $4A
L89E9:  lda     $0506
        sec
        sbc     $51
        bcs     L89F7
        cmp     #$FD
        bcs     L89FB
        bcc     L8A45
L89F7:  cmp     #$1B
        bcs     L8A45
L89FB:  lda     $0507
        sec
        sbc     $52
        bcs     L8A09
        cmp     #$FD
        bcs     L8A0D
        bcc     L8A45
L8A09:  cmp     #$18
        bcs     L8A45
L8A0D:  lda     $0143
        asl     a
        tax
        lda     $0506
        sec
        sbc     $51
        clc
        adc     #$07
        asl     a
        asl     a
        asl     a
        clc
        adc     $014F,x
        sta     $4B
        lda     $0507
        sec
        sbc     $52
        clc
        adc     #$07
        asl     a
        asl     a
        asl     a
        clc
        adc     $0150,x
        sta     $4C
        lda     $0143
        cmp     #$03
        bne     L8A42
        lda     $0571
        bne     L8A45
L8A42:  jsr     L8A7E
L8A45:  rts

; 56 bytes; nothing refers to it
UnusedMoverCode:
        tax
        lda     #$00
        sta     $4D
        lda     $4B
        clc
        adc     L9D36,x
        cmp     #$38
        bcs     L8A5B
        lda     $4D
        ora     #$01
        sta     $4D
L8A5B:  lda     $4C
        clc
        adc     L9D36,x
        cmp     #$38
        bcs     L8A6D
        lda     $4D
        ora     #$02
        sta     $4D
        bne     L8A7D
L8A6D:  lda     $4C
        clc
        adc     L9D36,x
        cmp     #$D9
        bcc     L8A7D
        lda     $4D
        ora     #$04
        sta     $4D
L8A7D:  rts

L8A7E:  lda     #$00
        sta     $4D
        lda     $0143
        cmp     #$08
        bcc     L8A8C
L8A89:  jmp     L8A89

L8A8C:  asl     a
        tax
        lda     L8D35,x
        sta     $15
        lda     L8D36,x
        sta     $16
        lda     $4A
        asl     a
        tay
        lda     ($15),y
        tax
        iny
        lda     ($15),y
        sta     $16
        stx     $15
        dec     $4C
        ldx     oam_used
        ldy     #$00
L8AAC:  stx     $17
        lda     ($15),y
        cmp     #$80
        beq     L8B09
        iny
        clc
        adc     $4C
        cmp     #$30
        bcs     L8AC4
L8ABC:  iny
        iny
        iny
L8ABF:  ldx     $17
        jmp     L8AAC

L8AC4:  cmp     #$38
        bcs     L8ACF
        pha
        jsr     L8B10
        pla
        bne     L8ADC
L8ACF:  cmp     #$DE
        bcs     L8ABC
        cmp     #$D6
        bcc     L8ADC
        pha
        jsr     L8B0C
        pla
L8ADC:  sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        clc
        adc     $4B
        cmp     #$31
        bcc     L8ABF
        cmp     #$39
        bcs     L8B02
        jsr     L8B39
        jmp     L8AAC

L8B02:  sta     oam_buffer,x
        inx
        jmp     L8AAC

L8B09:  stx     oam_used
        rts

L8B0C:  lda     #$DF
        bne     L8B12
L8B10:  lda     #$2F
L8B12:  pha
        tya
        and     #$FC
        ora     #$03
        tay
        pla
        sta     oam_buffer,x
        inx
        lda     #$AE
        sta     oam_buffer,x
        inx
        lda     #$20
        sta     oam_buffer,x
        inx
        lda     ($15),y
        clc
        adc     $4B
        sta     oam_buffer,x
        inx
        tya
        and     #$FC
        tay
        iny
        rts

L8B39:  dey
        lda     #$2F
        pha
        tya
        and     #$FC
        tay
        txa
        and     #$FC
        tax
        inx
        lda     #$AE
        sta     oam_buffer,x
        inx
        lda     #$20
        sta     oam_buffer,x
        inx
        pla
        sta     oam_buffer,x
        inx
        lda     ($15),y
        clc
        adc     $4C
        sta     oam_buffer,x
        inx
        iny
        lda     ($15),y
        sta     oam_buffer,x
        inx
        iny
        lda     ($15),y
        sta     oam_buffer,x
        inx
        iny
        lda     ($15),y
        clc
        adc     $4B
        sta     oam_buffer,x
        inx
        iny
        rts

L8B7A:  lda     $0506
        cmp     $0508
        beq     L8B97
        bcs     L8BA7
        lda     $0507
        cmp     $0509
        beq     L8B91
        bcc     L8B94
        lda     #$01
        rts

L8B91:  lda     #$02
        rts

L8B94:  lda     #$03
        rts

L8B97:  lda     $0507
        cmp     $0509
        beq     L8BBA
        bcc     L8BA4
        lda     #$00
        rts

L8BA4:  lda     #$04
        rts

L8BA7:  lda     $0507
        cmp     $0509
        beq     L8BB4
        bcs     L8BB7
        lda     #$05
        rts

L8BB4:  lda     #$06
        rts

L8BB7:  lda     #$07
        rts

L8BBA:  cpy     #$03
        bne     L8BD9
        lda     $0567
        and     #$02
        beq     L8BCE
        lda     $0155
        cmp     #$04
        beq     L8BD9
        beq     L8BD5
L8BCE:  lda     $0156
        cmp     #$04
        beq     L8BD9
L8BD5:  lda     $0567
        rts

L8BD9:  lda     #$FF
        rts

L8BDC:  lda     frame_counter
        and     #$0F
        tax
        lda     rng_state
        lsr     a
        lsr     a
        bne     L8BE9
        lda     #$24
L8BE9:  sta     $15
L8BEB:  adc     frame_counter
        adc     $1C
        sta     rng_state
        dex
        bne     L8BEB
L8BF4:  cmp     #$48
        bcc     L8BFE
        sec
        sbc     $15
        jmp     L8BF4

L8BFE:  rts

L8BFF:  lda     #$36
        sta     MMC5_CHR_BANK2
        lda     $0143
        asl     a
        tax
        ldy     oam_used
        lda     $054D,x
        ldx     $0143
        asl     a
        clc
        adc     #$3C
        adc     L8C52,x
        sta     oam_buffer,y
        iny
        ldx     $0143
        lda     L8C46,x
        sta     oam_buffer,y
        iny
        lda     L8C4C,x
        sta     oam_buffer,y
        iny
        lda     $0143
        asl     a
        tax
        lda     $054C,x
        ldx     $0143
        asl     a
        clc
        adc     #$45
        adc     L8C58,x
        sta     oam_buffer,y
        iny
        sty     oam_used
        rts

L8C46:  .byte   $A9,$AA,$AB,$AC,$BD,$AD
L8C4C:  .byte   $01,$02,$03,$00,$03,$02
L8C52:  .byte   $04,$04,$04,$04,$04,$FC
L8C58:  .byte   $04,$04,$04,$04,$04,$FC
L8C5E:  lda     tmp0
        pha
        lda     tmp0+1
        pha
        lda     tmp2
        pha
        lda     tmp2+1
        pha
        lda     tmp4
        pha
        lda     tmp4+1
        pha
        farcall $BD74, $00, $FB
        pla
        sta     tmp4+1
        pla
        sta     tmp4
        pla
        sta     tmp2+1
        pla
        sta     tmp2
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        rts

L8C8A:  ldx     $4E
        lda     MetaspritePtrLo,x
        sta     $15
        lda     MetaspritePtrHi,x
        sta     $16
        dec     $50
        ldx     oam_used
        ldy     #$00
L8C9C:  lda     ($15),y
        cmp     #$80
        beq     L8CC5
        iny
        clc
        adc     $50
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        clc
        adc     $4F
        sta     oam_buffer,x
        inx
        jmp     L8C9C

L8CC5:  stx     oam_used
        rts

; Called by Nmi: sets the sprite position $4E-$50 from $BA/$BB and the tile from $B7
UpdateCursorSprite:
        lda     $0102
        bne     L8CD1
        lda     $B9
        bne     L8CE0
L8CD1:  lda     #$00
        sta     $4E
        lda     $BA
        sta     $4F
        lda     $BB
        sta     $50
        jmp     L8C8A

L8CE0:  ldx     $B7
        lda     L9EC8,x
        cpx     #$0C
        bne     L8CEC
        clc
        adc     $C9
L8CEC:  sta     $4E
        lda     $BA
        and     #$F8
        sta     $4F
        lda     $BB
        and     #$F8
        sta     $50
        jmp     L8C8A

; A lone rts between two routines
UnusedRts:
        rts

; Every frame: CHR banks 2-3 by era (before 1950, 1950-1999, 2000-2049, 2050 on)
SetEraChrBanks:
        ldx     #$00
        lda     sim_year
        sec
        sbc     #$9E
        sta     $15
        lda     sim_year+1
        sbc     #$07
        sta     $16
        bcc     L8D25
L8D11:  inx
        cpx     #$03
        bcs     L8D25
        lda     $15
        sec
        sbc     #$32
        sta     $15
        lda     $16
        sbc     #$00
        sta     $16
        bcs     L8D11
L8D25:  lda     EraChrBanks,x
        sta     MMC5_CHR_BANK2
        tax
        inx
        stx     MMC5_CHR_BANK3
        rts

; $38, $3A, $3C, $3E; the next bank up goes in CHR bank 3
EraChrBanks:
        .byte   $38,$3A,$3C,$3E
L8D35:  .byte   $41
L8D36:  .byte   $8D,$B1,$8D,$91,$8D,$81,$8D,$E3
        .byte   $8D,$D1,$8D,$67,$96,$7C,$96,$91
        .byte   $96,$A6,$96,$B7,$97,$C8,$97,$D9
        .byte   $97,$EA,$97,$BB,$96,$D0,$96,$E5
        .byte   $96,$FA,$96,$FB,$97,$0C,$98,$1D
        .byte   $98,$2E,$98,$0F,$97,$24,$97,$39
        .byte   $97,$4E,$97,$3F,$98,$50,$98,$61
        .byte   $98,$72,$98,$63,$97,$78,$97,$8D
        .byte   $97,$A2,$97,$83,$98,$94,$98,$A5
        .byte   $98,$B6,$98,$D7,$98,$E0,$98,$F1
        .byte   $98,$FA,$98,$D7,$98,$E0,$98,$F1
        .byte   $98,$FA,$98,$0B,$99,$1C,$99,$39
        .byte   $99,$56,$99,$77,$99,$88,$99,$A9
        .byte   $99,$C6,$99,$E3,$99,$F8,$99,$11
        .byte   $9A,$26,$9A,$43,$9A,$58,$9A,$75
        .byte   $9A,$8A,$9A,$A3,$9A,$C4,$9A,$E9
        .byte   $9A,$0A,$9B,$2F,$9B,$50,$9B,$75
        .byte   $9B,$96,$9B,$75,$9B,$BB,$9B,$D8
        .byte   $9B,$E9,$9B,$E9,$9A,$F6,$9B,$13
        .byte   $9C,$24,$9C,$31,$9C,$4E,$9C,$6B
        .byte   $9C,$88,$9C,$A5,$9C,$C2,$9C,$DF
        .byte   $9C,$FC,$9C,$19,$9D,$C3,$8F,$10
        .byte   $90,$59,$90,$A2,$90,$59,$93,$A2
        .byte   $93,$E7,$93,$30,$94,$59,$92,$96
        .byte   $92,$D7,$92,$18,$93,$EB,$90,$28
        .byte   $91,$65,$91,$A6,$91,$2E,$96,$E7
        .byte   $91,$FD,$95,$18,$92,$A2,$94,$79
        .byte   $94,$70,$8E,$3B,$8E,$14,$95,$E2
        .byte   $8E,$D7,$94,$A5,$8E,$5D,$8F,$92
        .byte   $8F,$5D,$8F,$92,$8F,$49,$95,$7E
        .byte   $95,$49,$95,$7E,$95,$A7,$95,$D4
        .byte   $95,$A7,$95,$D4,$95,$0B,$8F,$38
        .byte   $8F,$0B,$8F,$38,$8F,$FA,$79,$01
        .byte   $F8,$F2,$78,$01,$F8,$01,$7A,$01
        .byte   $01,$F9,$6B,$01,$09,$F9,$6A,$01
        .byte   $01,$10,$68,$02,$F8,$08,$67,$02
        .byte   $FB,$00,$66,$02,$00,$00,$65,$02
        .byte   $F8,$F8,$56,$02,$00,$F8,$55,$02
        .byte   $F8,$F0,$46,$02,$00,$F0,$45,$02
        .byte   $F8,$80,$FF,$5A,$01,$FF,$F7,$4A
        .byte   $01,$01,$FF,$79,$41,$0A,$F7,$78
        .byte   $41,$0A,$FA,$69,$02,$10,$12,$68
        .byte   $02,$F8,$0A,$67,$02,$FA,$02,$59
        .byte   $02,$08,$02,$58,$02,$00,$02,$57
        .byte   $02,$F8,$FA,$49,$02,$08,$FA,$48
        .byte   $02,$00,$FA,$47,$02,$F8,$80,$FE
        .byte   $73,$01,$03,$F6,$72,$01,$03,$E6
        .byte   $62,$01,$04,$E6,$62,$01,$FC,$EE
        .byte   $71,$01,$04,$EE,$70,$01,$FC,$E8
        .byte   $52,$02,$02,$FE,$43,$02,$12,$FE
        .byte   $42,$02,$0A,$00,$61,$02,$02,$00
        .byte   $60,$02,$FA,$F8,$51,$02,$02,$F8
        .byte   $50,$02,$FA,$F0,$41,$02,$02,$F0
        .byte   $40,$02,$FA,$80,$00,$75,$01,$07
        .byte   $00,$74,$01,$FF,$F0,$76,$01,$02
        .byte   $F8,$77,$01,$02,$FC,$43,$02,$13
        .byte   $FC,$42,$02,$0B,$00,$64,$02,$03
        .byte   $00,$63,$02,$FB,$F8,$54,$02,$03
        .byte   $F8,$53,$02,$FB,$80,$EF,$76,$01
        .byte   $00,$F0,$5B,$02,$00,$ED,$7E,$01
        .byte   $0B,$F8,$7E,$81,$08,$E9,$7E,$01
        .byte   $02,$F7,$78,$01,$F8,$F8,$4D,$02
        .byte   $00,$F8,$4C,$02,$F8,$EF,$77,$01
        .byte   $08,$EF,$75,$01,$F8,$F0,$44,$02
        .byte   $F8,$80,$EB,$7E,$01,$04,$F9,$7F
        .byte   $01,$09,$F0,$4F,$01,$08,$F8,$78
        .byte   $01,$F8,$F9,$4E,$02,$00,$F0,$76
        .byte   $01,$00,$F0,$75,$01,$F8,$F1,$45
        .byte   $02,$00,$F1,$44,$02,$F8,$80,$F5
        .byte   $4E,$81,$05,$02,$4E,$41,$F9,$00
        .byte   $7D,$01,$00,$F8,$6D,$01,$00,$F8
        .byte   $6C,$01,$F8,$F0,$5D,$01,$00,$F0
        .byte   $5C,$01,$F8,$00,$72,$02,$FB,$F8
        .byte   $55,$02,$00,$F8,$54,$02,$F8,$F0
        .byte   $45,$02,$00,$F0,$44,$02,$F8,$F8
        .byte   $40,$02,$F0,$80,$FE,$4E,$41,$EF
        .byte   $F0,$5C,$01,$F7,$F8,$4F,$C1,$05
        .byte   $00,$4F,$01,$F8,$00,$7D,$01,$FF
        .byte   $F8,$6D,$01,$FF,$F8,$6C,$01,$F7
        .byte   $F0,$5D,$01,$FF,$F8,$4D,$02,$FF
        .byte   $F8,$4C,$02,$F7,$F0,$4A,$02,$F7
        .byte   $F0,$45,$02,$FF,$80,$11,$43,$42
        .byte   $06,$FE,$7B,$01,$08,$FE,$7A,$01
        .byte   $00,$F6,$6B,$01,$08,$F6,$6A,$01
        .byte   $00,$EE,$5B,$01,$08,$EE,$5A,$01
        .byte   $00,$0F,$76,$02,$00,$0F,$75,$02
        .byte   $F8,$07,$71,$02,$00,$07,$70,$02
        .byte   $F8,$FF,$62,$02,$08,$FF,$61,$02
        .byte   $00,$FF,$60,$02,$F9,$F7,$52,$02
        .byte   $08,$F7,$51,$02,$00,$F7,$50,$02
        .byte   $F9,$EF,$42,$02,$08,$EF,$41,$02
        .byte   $00,$80,$12,$43,$42,$FE,$00,$7D
        .byte   $01,$08,$00,$7C,$01,$00,$F8,$6D
        .byte   $01,$08,$F8,$6C,$01,$00,$F0,$5D
        .byte   $01,$08,$F0,$5C,$01,$00,$08,$74
        .byte   $02,$00,$10,$56,$02,$F8,$08,$73
        .byte   $02,$F8,$00,$63,$02,$F8,$F8,$53
        .byte   $02,$F8,$00,$65,$02,$08,$00,$64
        .byte   $02,$00,$F8,$55,$02,$08,$F8,$54
        .byte   $02,$00,$F0,$45,$02,$08,$F0,$44
        .byte   $02,$00,$80,$11,$43,$02,$F2,$FE
        .byte   $7F,$01,$08,$FE,$7E,$01,$00,$F6
        .byte   $6F,$01,$08,$F6,$6E,$01,$00,$EE
        .byte   $5F,$01,$08,$EE,$5E,$01,$00,$0F
        .byte   $79,$02,$F7,$07,$78,$02,$00,$07
        .byte   $77,$02,$F8,$FF,$67,$02,$F8,$F7
        .byte   $57,$02,$F8,$FF,$69,$02,$08,$FF
        .byte   $68,$02,$00,$F7,$59,$02,$08,$F7
        .byte   $58,$02,$00,$EF,$49,$02,$08,$EF
        .byte   $48,$02,$00,$80,$11,$43,$02,$F8
        .byte   $00,$7D,$01,$08,$00,$7C,$01,$00
        .byte   $F8,$6D,$01,$08,$F8,$6C,$01,$00
        .byte   $F0,$5D,$01,$08,$F0,$5C,$01,$00
        .byte   $10,$79,$02,$FC,$08,$47,$02,$00
        .byte   $08,$56,$02,$F8,$00,$63,$02,$F8
        .byte   $F8,$53,$02,$F8,$00,$65,$02,$08
        .byte   $00,$64,$02,$00,$F8,$55,$02,$08
        .byte   $F8,$54,$02,$00,$F0,$45,$02,$08
        .byte   $F0,$44,$02,$00,$80,$F7,$74,$01
        .byte   $FF,$F7,$73,$01,$F7,$EF,$72,$01
        .byte   $07,$EF,$71,$01,$FF,$EF,$70,$01
        .byte   $F7,$F8,$53,$02,$10,$F0,$43,$02
        .byte   $10,$00,$61,$02,$00,$00,$60,$02
        .byte   $F8,$FC,$52,$02,$08,$F8,$51,$02
        .byte   $00,$F8,$50,$02,$F8,$F4,$42,$02
        .byte   $08,$F0,$41,$02,$00,$F0,$40,$02
        .byte   $F8,$80,$F7,$7A,$01,$07,$F7,$79
        .byte   $01,$00,$F7,$78,$01,$F8,$EF,$77
        .byte   $01,$08,$EF,$76,$01,$00,$EF,$75
        .byte   $01,$F8,$FB,$62,$02,$10,$00,$66
        .byte   $02,$08,$00,$65,$02,$00,$00,$64
        .byte   $02,$F8,$F8,$56,$02,$08,$F8,$55
        .byte   $02,$00,$F8,$54,$02,$F8,$F0,$45
        .byte   $02,$00,$F0,$44,$02,$F8,$80,$F7
        .byte   $7D,$01,$07,$F7,$7C,$01,$FF,$F7
        .byte   $7B,$01,$F7,$EF,$6C,$01,$07,$EF
        .byte   $6B,$01,$FF,$EF,$6A,$01,$F7,$FA
        .byte   $46,$02,$10,$02,$49,$02,$10,$00
        .byte   $69,$02,$08,$00,$68,$02,$00,$00
        .byte   $67,$02,$F8,$F8,$59,$02,$08,$F8
        .byte   $58,$02,$00,$F8,$57,$02,$F8,$F0
        .byte   $48,$02,$00,$F0,$47,$02,$F8,$80
        .byte   $FA,$46,$02,$18,$F7,$7A,$01,$07
        .byte   $F7,$79,$01,$00,$F7,$78,$01,$F8
        .byte   $EF,$77,$01,$08,$EF,$76,$01,$00
        .byte   $EF,$75,$01,$F8,$F8,$4B,$02,$10
        .byte   $00,$5A,$02,$08,$F8,$4A,$02,$08
        .byte   $00,$65,$02,$00,$00,$64,$02,$F8
        .byte   $F8,$55,$02,$00,$F8,$54,$02,$F8
        .byte   $F0,$45,$02,$00,$F0,$44,$02,$F8
        .byte   $80,$EB,$5D,$01,$FE,$F4,$4F,$01
        .byte   $06,$F3,$4E,$01,$FE,$E8,$4D,$02
        .byte   $F8,$F8,$5C,$02,$00,$F8,$5B,$02
        .byte   $F8,$F0,$4C,$02,$00,$F0,$4B,$02
        .byte   $F8,$FB,$43,$02,$10,$FB,$42,$02
        .byte   $08,$00,$61,$02,$02,$00,$60,$02
        .byte   $FA,$80,$05,$7C,$01,$00,$FD,$6C
        .byte   $01,$03,$00,$7F,$02,$08,$F3,$7D
        .byte   $01,$09,$F3,$7B,$01,$01,$12,$6D
        .byte   $02,$00,$F0,$6D,$02,$10,$01,$57
        .byte   $02,$F8,$FA,$47,$02,$F8,$00,$7E
        .byte   $02,$00,$F8,$6F,$02,$08,$F8,$6E
        .byte   $02,$00,$F0,$5F,$02,$08,$F0,$5E
        .byte   $02,$00,$10,$68,$02,$F9,$08,$67
        .byte   $02,$FB,$80,$03,$59,$01,$00,$FB
        .byte   $49,$01,$00,$03,$7B,$01,$08,$FB
        .byte   $6B,$01,$08,$F3,$5B,$01,$08,$EA
        .byte   $42,$02,$09,$EA,$41,$02,$01,$02
        .byte   $72,$02,$06,$02,$71,$02,$FE,$FA
        .byte   $62,$02,$06,$FA,$61,$02,$FE,$F2
        .byte   $52,$02,$06,$F2,$51,$02,$FE,$02
        .byte   $70,$02,$F6,$FA,$60,$02,$F6,$80
        .byte   $F1,$5C,$01,$01,$00,$7D,$01,$09
        .byte   $00,$7C,$01,$01,$F8,$6D,$01,$09
        .byte   $F8,$6C,$01,$01,$F0,$5D,$01,$09
        .byte   $E0,$40,$02,$00,$E8,$50,$02,$FD
        .byte   $F0,$54,$02,$00,$F0,$53,$02,$F8
        .byte   $00,$75,$02,$08,$00,$74,$02,$00
        .byte   $00,$73,$02,$F8,$F8,$65,$02,$08
        .byte   $F8,$64,$02,$00,$F8,$63,$02,$F8
        .byte   $80,$03,$7F,$01,$09,$03,$7E,$01
        .byte   $01,$FB,$6F,$01,$09,$FB,$6E,$01
        .byte   $01,$F3,$5F,$01,$09,$F3,$5E,$01
        .byte   $01,$E9,$58,$02,$F6,$E9,$55,$02
        .byte   $FE,$F1,$57,$02,$00,$F1,$56,$02
        .byte   $F8,$01,$78,$02,$08,$01,$77,$02
        .byte   $00,$01,$76,$02,$F8,$F9,$68,$02
        .byte   $08,$F9,$67,$02,$00,$F9,$66,$02
        .byte   $F8,$80,$F1,$5C,$01,$01,$00,$7D
        .byte   $01,$09,$00,$7C,$01,$01,$F8,$6D
        .byte   $01,$09,$F8,$6C,$01,$01,$F0,$5D
        .byte   $01,$09,$E0,$69,$02,$FE,$E8,$6A
        .byte   $02,$00,$F0,$7A,$02,$00,$F0,$79
        .byte   $02,$F8,$00,$75,$02,$08,$00,$74
        .byte   $02,$00,$00,$73,$02,$F8,$F8,$65
        .byte   $02,$08,$F8,$64,$02,$00,$F8,$63
        .byte   $02,$F8,$80,$F8,$75,$01,$09,$F8
        .byte   $74,$01,$01,$F8,$73,$01,$F8,$F0
        .byte   $72,$01,$09,$F0,$71,$01,$01,$F0
        .byte   $70,$01,$F9,$00,$54,$02,$E8,$F8
        .byte   $44,$02,$E8,$00,$60,$02,$F0,$F8
        .byte   $50,$02,$F0,$00,$62,$02,$00,$00
        .byte   $61,$02,$F8,$F8,$53,$02,$08,$F8
        .byte   $52,$02,$00,$F8,$51,$02,$F8,$F0
        .byte   $43,$02,$08,$F0,$42,$02,$00,$F0
        .byte   $41,$02,$F8,$80,$F8,$7B,$01,$08
        .byte   $F8,$7A,$01,$00,$F8,$79,$01,$F8
        .byte   $F0,$78,$01,$08,$F0,$77,$01,$00
        .byte   $F0,$76,$01,$F8,$00,$64,$02,$E8
        .byte   $00,$65,$02,$F0,$F8,$55,$02,$F0
        .byte   $00,$67,$02,$00,$00,$66,$02,$F8
        .byte   $F8,$58,$02,$08,$F8,$57,$02,$00
        .byte   $F8,$56,$02,$F8,$F0,$48,$02,$08
        .byte   $F0,$47,$02,$00,$F0,$46,$02,$F8
        .byte   $80,$F8,$6F,$01,$09,$F8,$6E,$01
        .byte   $01,$F8,$6D,$01,$F9,$F0,$7E,$01
        .byte   $09,$F0,$7D,$01,$01,$F0,$7C,$01
        .byte   $F9,$08,$68,$02,$E8,$00,$69,$02
        .byte   $E8,$00,$6A,$02,$F0,$F8,$5A,$02
        .byte   $F0,$00,$6C,$02,$00,$00,$6B,$02
        .byte   $F8,$F8,$5D,$02,$08,$F8,$5C,$02
        .byte   $00,$F8,$5B,$02,$F8,$F0,$4D,$02
        .byte   $08,$F0,$4C,$02,$00,$F0,$4B,$02
        .byte   $F8,$80,$F8,$7B,$01,$08,$F8,$7A
        .byte   $01,$00,$F8,$79,$01,$F8,$F0,$78
        .byte   $01,$08,$F0,$77,$01,$00,$F0,$76
        .byte   $01,$F8,$00,$68,$02,$E7,$FC,$4A
        .byte   $02,$E8,$00,$59,$02,$F0,$F8,$49
        .byte   $02,$F0,$00,$67,$02,$00,$00,$66
        .byte   $02,$F8,$F8,$58,$02,$08,$F8,$57
        .byte   $02,$00,$F8,$56,$02,$F8,$F0,$48
        .byte   $02,$08,$F0,$47,$02,$00,$F0,$46
        .byte   $02,$F8,$80,$F9,$4A,$01,$09,$F9
        .byte   $49,$01,$01,$FD,$6A,$41,$F9,$F5
        .byte   $5A,$41,$F9,$FF,$47,$02,$01,$FF
        .byte   $46,$02,$F9,$EF,$69,$02,$FC,$E7
        .byte   $59,$02,$FC,$F7,$45,$02,$01,$F7
        .byte   $44,$02,$F9,$80,$F6,$6C,$01,$02
        .byte   $F6,$6B,$01,$FA,$FD,$6A,$01,$0A
        .byte   $F5,$5A,$01,$0A,$F7,$48,$02,$10
        .byte   $EF,$69,$02,$F8,$E7,$59,$02,$F8
        .byte   $FF,$68,$02,$08,$FF,$67,$02,$00
        .byte   $FF,$66,$02,$F8,$F7,$58,$02,$08
        .byte   $F7,$57,$02,$00,$F7,$56,$02,$F8
        .byte   $80,$F5,$79,$01,$00,$F7,$78,$01
        .byte   $F8,$E5,$77,$01,$00,$E5,$77,$01
        .byte   $F8,$ED,$76,$01,$00,$ED,$75,$01
        .byte   $F8,$00,$50,$02,$E6,$FE,$60,$02
        .byte   $EE,$E8,$40,$01,$FE,$F0,$42,$02
        .byte   $FE,$F0,$41,$02,$F6,$00,$62,$02
        .byte   $FE,$00,$61,$02,$F6,$F8,$52,$02
        .byte   $FE,$F8,$51,$02,$F6,$80,$00,$74
        .byte   $01,$06,$00,$73,$01,$FE,$F8,$72
        .byte   $01,$FE,$F8,$71,$01,$F6,$F0,$70
        .byte   $01,$FE,$00,$50,$02,$E8,$FE,$60
        .byte   $02,$F0,$00,$65,$02,$08,$00,$64
        .byte   $02,$00,$00,$63,$02,$F8,$F8,$55
        .byte   $02,$08,$F8,$54,$02,$00,$F8,$53
        .byte   $02,$F8,$80,$EB,$7F,$01,$FA,$FF
        .byte   $7F,$81,$F9,$F0,$76,$01,$F8,$00
        .byte   $45,$02,$00,$F5,$40,$02,$F8,$F8
        .byte   $7B,$01,$08,$F8,$7A,$01,$00,$F0
        .byte   $78,$01,$08,$F0,$77,$01,$00,$F8
        .byte   $58,$02,$08,$F8,$57,$02,$00,$F0
        .byte   $48,$02,$08,$F0,$47,$02,$00,$80
        .byte   $EC,$4F,$81,$F9,$FF,$4F,$01,$F9
        .byte   $F1,$76,$01,$F8,$F1,$77,$01,$00
        .byte   $F9,$7B,$01,$08,$F9,$5E,$02,$00
        .byte   $F1,$4E,$02,$00,$F9,$5F,$02,$08
        .byte   $F1,$78,$01,$08,$F1,$48,$02,$08
        .byte   $80,$F3,$4F,$01,$0F,$F2,$4F,$41
        .byte   $FD,$00,$7D,$01,$09,$00,$7C,$01
        .byte   $01,$F8,$6D,$01,$09,$F8,$6C,$01
        .byte   $01,$F0,$5D,$01,$09,$00,$46,$02
        .byte   $00,$F8,$45,$02,$00,$F8,$43,$02
        .byte   $08,$00,$75,$02,$08,$80,$F1,$4E
        .byte   $41,$0E,$F1,$4E,$01,$FD,$F0,$47
        .byte   $01,$08,$00,$7D,$01,$08,$00,$7C
        .byte   $01,$00,$F8,$6D,$01,$08,$F8,$6C
        .byte   $01,$00,$F8,$44,$02,$FF,$00,$75
        .byte   $02,$07,$F8,$65,$02,$07,$80,$F9
        .byte   $4E,$01,$0C,$F9,$5F,$01,$04,$F1
        .byte   $4F,$01,$03,$FD,$6F,$02,$10,$FE
        .byte   $6E,$02,$08,$FE,$6D,$02,$00,$F6
        .byte   $5E,$02,$08,$F6,$5D,$02,$00,$EE
        .byte   $69,$02,$FC,$E6,$59,$02,$FC,$FE
        .byte   $66,$02,$F8,$F6,$56,$02,$F8,$80
        .byte   $EE,$4D,$01,$03,$F8,$4B,$01,$F2
        .byte   $F5,$4C,$01,$F9,$F7,$5C,$01,$03
        .byte   $F0,$7C,$02,$06,$F0,$7B,$02,$FE
        .byte   $F0,$7A,$02,$F6,$F8,$7F,$02,$06
        .byte   $F8,$7E,$02,$FE,$F8,$7D,$02,$F6
        .byte   $FF,$50,$02,$E6,$00,$62,$02,$FE
        .byte   $00,$61,$02,$F6,$FE,$60,$02,$EE
        .byte   $80,$FA,$18,$01,$F9,$FA,$19,$01
        .byte   $01,$02,$28,$01,$F9,$02,$29,$01
        .byte   $01,$0A,$2E,$01,$FD,$80,$FA,$30
        .byte   $01,$F9,$FA,$31,$01,$01,$02,$08
        .byte   $01,$F9,$02,$09,$01,$01,$0A,$1E
        .byte   $01,$FD,$80,$FA,$1C,$01,$F9,$FA
        .byte   $1D,$01,$01,$02,$2C,$01,$F9,$02
        .byte   $2D,$01,$01,$0A,$2E,$01,$FD,$80
        .byte   $FA,$1A,$01,$F9,$FA,$1B,$01,$01
        .byte   $02,$2A,$01,$F9,$02,$2B,$01,$01
        .byte   $0A,$1E,$01,$FD,$80,$FC,$3D,$41
        .byte   $EF,$F8,$33,$41,$F7,$F8,$32,$41
        .byte   $FF,$00,$0B,$41,$F7,$00,$0A,$41
        .byte   $FF,$80,$FC,$3A,$41,$EF,$F8,$39
        .byte   $41,$F7,$F8,$38,$41,$FF,$00,$3C
        .byte   $41,$F7,$00,$3B,$41,$FF,$80,$FC
        .byte   $3D,$41,$EF,$F8,$37,$41,$F7,$F8
        .byte   $36,$41,$FF,$00,$0F,$41,$F7,$00
        .byte   $0E,$41,$FF,$80,$FC,$3A,$41,$EF
        .byte   $F8,$35,$41,$F7,$F8,$34,$41,$FF
        .byte   $00,$0D,$41,$F7,$00,$0C,$41,$FF
        .byte   $80,$EF,$2E,$81,$FD,$F7,$28,$81
        .byte   $F9,$F7,$29,$81,$01,$FF,$18,$81
        .byte   $F9,$FF,$19,$81,$01,$80,$EF,$1E
        .byte   $81,$FD,$F7,$08,$81,$F9,$F7,$09
        .byte   $81,$01,$FF,$30,$81,$F9,$FF,$31
        .byte   $81,$01,$80,$EF,$2E,$81,$FD,$F7
        .byte   $2C,$81,$F9,$F7,$2D,$81,$01,$FF
        .byte   $1C,$81,$F9,$FF,$1D,$81,$01,$80
        .byte   $EF,$1E,$81,$FD,$F7,$2A,$81,$F9
        .byte   $F7,$2B,$81,$01,$FF,$1A,$81,$F9
        .byte   $FF,$1B,$81,$01,$80,$F8,$32,$01
        .byte   $FA,$F8,$33,$01,$02,$00,$0A,$01
        .byte   $FA,$00,$0B,$01,$02,$FC,$3D,$01
        .byte   $0A,$80,$F8,$38,$01,$FA,$F8,$39
        .byte   $01,$02,$00,$3B,$01,$FA,$00,$3C
        .byte   $01,$02,$FC,$3A,$01,$0A,$80,$F8
        .byte   $36,$01,$FA,$F8,$37,$01,$02,$00
        .byte   $0E,$01,$FA,$00,$0F,$01,$02,$FC
        .byte   $3D,$01,$0A,$80,$F8,$34,$01,$FA
        .byte   $F8,$35,$01,$02,$00,$0C,$01,$FA
        .byte   $00,$0D,$01,$02,$FC,$3A,$01,$0A
        .byte   $80,$FA,$11,$41,$F7,$FA,$10,$41
        .byte   $FF,$02,$21,$41,$F7,$02,$20,$41
        .byte   $FF,$80,$FA,$13,$41,$F7,$FA,$12
        .byte   $41,$FF,$02,$23,$41,$F7,$02,$22
        .byte   $41,$FF,$80,$FA,$15,$41,$F7,$FA
        .byte   $14,$41,$FF,$02,$25,$41,$F7,$02
        .byte   $24,$41,$FF,$80,$FA,$17,$41,$F7
        .byte   $FA,$16,$41,$FF,$02,$27,$41,$F7
        .byte   $02,$26,$41,$FF,$80,$F7,$21,$C1
        .byte   $F7,$F7,$20,$C1,$FF,$FF,$11,$C1
        .byte   $F7,$FF,$10,$C1,$FF,$80,$F7,$23
        .byte   $C1,$F7,$F7,$22,$C1,$FF,$FF,$13
        .byte   $C1,$F7,$FF,$12,$C1,$FF,$80,$F7
        .byte   $25,$C1,$F7,$F7,$24,$C1,$FF,$FF
        .byte   $15,$C1,$F7,$FF,$14,$C1,$FF,$80
        .byte   $F7,$27,$C1,$F7,$F7,$26,$C1,$FF
        .byte   $FF,$17,$C1,$F7,$FF,$16,$C1,$FF
        .byte   $80,$F7,$20,$81,$FA,$F7,$21,$81
        .byte   $02,$FF,$10,$81,$FA,$FF,$11,$81
        .byte   $02,$80,$F7,$22,$81,$FA,$F7,$23
        .byte   $81,$02,$FF,$12,$81,$FA,$FF,$13
        .byte   $81,$02,$80,$F7,$24,$81,$FA,$F7
        .byte   $25,$81,$02,$FF,$14,$81,$FA,$FF
        .byte   $15,$81,$02,$80,$F7,$26,$81,$FA
        .byte   $F7,$27,$81,$02,$FF,$16,$81,$FA
        .byte   $FF,$17,$81,$02,$80,$FA,$10,$01
        .byte   $FA,$FA,$11,$01,$02,$02,$20,$01
        .byte   $FA,$02,$21,$01,$02,$80,$FA,$12
        .byte   $01,$FA,$FA,$13,$01,$02,$02,$22
        .byte   $01,$FA,$02,$23,$01,$02,$80,$FA
        .byte   $14,$01,$FA,$FA,$15,$01,$02,$02
        .byte   $24,$01,$FA,$02,$25,$01,$02,$80
        .byte   $FA,$16,$01,$FA,$FA,$17,$01,$02
        .byte   $02,$26,$01,$FA,$02,$27,$01,$02
        .byte   $80
L98C7:  .byte   $00,$FF,$01,$FF,$01,$00,$01,$01
        .byte   $00,$01,$FF,$01,$FF,$00,$FF,$FF
        .byte   $F7,$82,$01,$02,$FF,$83,$01,$02
        .byte   $80,$F8,$85,$41,$FB,$F8,$84,$41
        .byte   $03,$00,$87,$41,$FB,$00,$86,$41
        .byte   $03,$80,$FD,$80,$01,$FA,$FD,$81
        .byte   $01,$02,$80,$F8,$84,$01,$F8,$F8
        .byte   $85,$01,$00,$00,$86,$01,$F8,$00
        .byte   $87,$01,$00,$80,$F0,$B4,$01,$FC
        .byte   $F8,$B5,$01,$FC,$00,$B6,$01,$FC
        .byte   $08,$B7,$01,$FC,$80,$F4,$C8,$41
        .byte   $FC,$F4,$C7,$41,$04,$FC,$CB,$41
        .byte   $F4,$FC,$CA,$41,$FC,$FC,$C9,$41
        .byte   $04,$04,$CD,$41,$F4,$04,$CC,$41
        .byte   $FC,$80,$F8,$BA,$41,$F2,$F8,$B9
        .byte   $41,$FA,$F8,$B8,$41,$02,$00,$BE
        .byte   $41,$F2,$00,$BD,$41,$FA,$00,$BC
        .byte   $41,$02,$00,$BB,$41,$0A,$80,$F6
        .byte   $C1,$41,$EF,$F6,$C0,$41,$F7,$F6
        .byte   $CF,$41,$FF,$FE,$C4,$41,$EF,$FE
        .byte   $C3,$41,$F7,$FE,$C2,$41,$FF,$06
        .byte   $C6,$41,$F7,$06,$C5,$41,$FF,$80
        .byte   $F2,$B0,$01,$FC,$FA,$B1,$01,$FC
        .byte   $02,$B2,$01,$FC,$0A,$B3,$01,$FC
        .byte   $80,$F6,$BF,$01,$F4,$F6,$C0,$01
        .byte   $FC,$F6,$C1,$01,$04,$FE,$C2,$01
        .byte   $F4,$FE,$C3,$01,$FC,$FE,$C4,$01
        .byte   $04,$06,$C5,$01,$F4,$06,$C6,$01
        .byte   $FC,$80,$F8,$B8,$01,$F0,$F8,$B9
        .byte   $01,$F8,$F8,$BA,$01,$00,$00,$BB
        .byte   $01,$E8,$00,$BC,$01,$F0,$00,$BD
        .byte   $01,$F8,$00,$BE,$01,$00,$80,$F7
        .byte   $C7,$01,$F4,$F7,$C8,$01,$FC,$FF
        .byte   $C9,$01,$F4,$FF,$CA,$01,$FC,$FF
        .byte   $CB,$01,$04,$07,$CC,$01,$FC,$07
        .byte   $CD,$01,$04,$80,$F0,$AF,$01,$FF
        .byte   $F8,$B4,$01,$F8,$F8,$B5,$01,$00
        .byte   $00,$B6,$01,$F8,$00,$B7,$01,$00
        .byte   $80,$F1,$C5,$41,$F7,$F1,$C4,$41
        .byte   $FF,$F9,$C7,$41,$F7,$F9,$C6,$41
        .byte   $FF,$01,$C9,$41,$F7,$01,$C8,$41
        .byte   $FF,$80,$F0,$B8,$41,$FA,$F8,$BA
        .byte   $41,$FA,$F8,$B9,$41,$02,$00,$BC
        .byte   $41,$FA,$00,$BB,$41,$02,$80,$F3
        .byte   $BE,$41,$F7,$F3,$BD,$41,$FF,$FB
        .byte   $C0,$41,$F7,$FB,$BF,$41,$FF,$03
        .byte   $C3,$41,$F7,$03,$C2,$41,$FF,$03
        .byte   $C1,$41,$07,$80,$F2,$AF,$01,$FF
        .byte   $FA,$B0,$01,$F8,$FA,$B1,$01,$00
        .byte   $02,$B2,$01,$F8,$02,$B3,$01,$00
        .byte   $80,$F3,$BF,$01,$FA,$F3,$BE,$01
        .byte   $02,$FB,$BF,$01,$FA,$FB,$C0,$01
        .byte   $02,$03,$C1,$01,$F2,$03,$C2,$01
        .byte   $FA,$03,$C3,$01,$02,$80,$F0,$B8
        .byte   $01,$FD,$F8,$B9,$01,$F5,$F8,$BA
        .byte   $01,$FD,$00,$BB,$01,$F5,$00,$BB
        .byte   $01,$FD,$80,$F1,$C4,$01,$F8,$F1
        .byte   $C5,$01,$00,$F9,$C6,$01,$F8,$F9
        .byte   $C7,$01,$00,$01,$C8,$01,$F8,$01
        .byte   $C9,$01,$00,$80,$F4,$A6,$03,$FC
        .byte   $FC,$A7,$03,$F4,$FC,$A8,$03,$FC
        .byte   $FC,$A9,$03,$04,$04,$AA,$03,$F4
        .byte   $04,$AB,$03,$FC,$04,$AC,$03,$04
        .byte   $0C,$AD,$00,$FC,$80,$F8,$9D,$03
        .byte   $F8,$F8,$9E,$03,$00,$F8,$9F,$03
        .byte   $08,$00,$A0,$03,$F8,$00,$A1,$03
        .byte   $00,$00,$A2,$03,$08,$08,$A3,$03
        .byte   $F8,$08,$A4,$03,$00,$08,$A5,$03
        .byte   $08,$80,$F4,$96,$43,$F4,$F4,$95
        .byte   $43,$FC,$FC,$9A,$43,$EC,$FC,$99
        .byte   $43,$F4,$FC,$98,$43,$FC,$FC,$97
        .byte   $43,$04,$04,$9C,$43,$F4,$04,$9B
        .byte   $43,$FC,$80,$F0,$A3,$83,$F0,$F0
        .byte   $A4,$83,$F8,$F0,$A5,$83,$00,$F8
        .byte   $A0,$83,$F0,$F8,$A1,$83,$F8,$F8
        .byte   $A2,$83,$00,$00,$9D,$83,$F0,$00
        .byte   $9E,$83,$F8,$00,$9F,$83,$00,$80
        .byte   $EC,$AD,$83,$FC,$F4,$AA,$83,$F4
        .byte   $F4,$AB,$83,$FC,$F4,$AC,$83,$04
        .byte   $FC,$A7,$83,$F4,$FC,$A8,$83,$FC
        .byte   $FC,$A9,$83,$04,$04,$A6,$83,$FC
        .byte   $80,$F0,$A5,$C3,$F8,$F0,$A4,$C3
        .byte   $00,$F0,$A3,$C3,$08,$F8,$A2,$C3
        .byte   $F8,$F8,$A1,$C3,$00,$F8,$A0,$C3
        .byte   $08,$00,$9F,$C3,$F8,$00,$9E,$C3
        .byte   $00,$00,$9D,$C3,$08,$80,$F4,$95
        .byte   $03,$FC,$F4,$96,$03,$04,$FC,$97
        .byte   $03,$F4,$FC,$98,$03,$FC,$FC,$99
        .byte   $03,$04,$FC,$9A,$03,$0C,$04,$9B
        .byte   $03,$FC,$04,$9C,$03,$04,$80,$F8
        .byte   $9F,$43,$F8,$F8,$9E,$43,$00,$F8
        .byte   $9D,$43,$08,$00,$A2,$43,$F8,$00
        .byte   $A1,$43,$00,$00,$A0,$43,$08,$08
        .byte   $A5,$43,$F8,$08,$A4,$43,$00,$08
        .byte   $A3,$43,$08,$80,$F4,$8E,$03,$FC
        .byte   $F4,$8F,$03,$04,$FC,$90,$03,$F4
        .byte   $FC,$91,$03,$FC,$FC,$92,$03,$04
        .byte   $04,$93,$03,$FC,$04,$94,$03,$04
        .byte   $80,$F8,$8A,$03,$F8,$F8,$8B,$03
        .byte   $00,$00,$8C,$03,$F8,$00,$8D,$03
        .byte   $00,$80,$F8,$88,$03,$FC,$FF,$88
        .byte   $83,$FC,$FC,$89,$03,$04,$80,$F4
        .byte   $8E,$43,$FC,$F4,$8F,$43,$F4,$FC
        .byte   $90,$43,$04,$FC,$91,$43,$FC,$FC
        .byte   $92,$43,$F4,$04,$93,$43,$FC,$04
        .byte   $94,$43,$F4,$80,$F8,$8A,$43,$00
        .byte   $F8,$8B,$43,$F8,$00,$8C,$43,$00
        .byte   $00,$8D,$43,$F8,$80,$F8,$88,$43
        .byte   $FC,$FF,$88,$C3,$FC,$FC,$89,$43
        .byte   $F4,$80,$E8,$4B,$01,$F5,$E8,$4C
        .byte   $01,$FD,$E8,$4D,$01,$05,$F0,$4E
        .byte   $01,$F5,$F0,$4F,$01,$FD,$F0,$50
        .byte   $01,$05,$F8,$51,$01,$FD,$80,$E8
        .byte   $52,$01,$F5,$E8,$53,$01,$FD,$E8
        .byte   $54,$01,$05,$F0,$55,$01,$F5,$F0
        .byte   $56,$01,$FD,$F0,$57,$01,$05,$F8
        .byte   $58,$01,$FD,$80,$E8,$59,$01,$F5
        .byte   $E8,$5A,$01,$FD,$E8,$5B,$01,$05
        .byte   $F0,$5C,$01,$F5,$F0,$5D,$01,$FD
        .byte   $F0,$5E,$01,$05,$F8,$5F,$01,$FD
        .byte   $80,$E8,$4B,$01,$F5,$E8,$4C,$01
        .byte   $FD,$E8,$4D,$01,$05,$F0,$60,$01
        .byte   $F5,$F0,$61,$01,$FD,$F0,$62,$01
        .byte   $05,$F8,$63,$01,$FD,$80,$E8,$52
        .byte   $01,$F5,$E8,$53,$01,$FD,$E8,$54
        .byte   $01,$05,$F0,$64,$01,$F5,$F0,$65
        .byte   $01,$FD,$F0,$66,$01,$05,$F8,$67
        .byte   $01,$FD,$80,$E8,$59,$01,$F5,$E8
        .byte   $5A,$01,$FD,$E8,$5B,$01,$05,$F0
        .byte   $68,$01,$F5,$F0,$69,$01,$FD,$F0
        .byte   $6A,$01,$05,$F8,$6B,$01,$FD,$80
        .byte   $E8,$4B,$01,$F5,$E8,$4C,$01,$FD
        .byte   $E8,$4D,$01,$05,$F0,$6C,$01,$F5
        .byte   $F0,$6D,$01,$FD,$F0,$6E,$01,$05
        .byte   $F8,$6F,$01,$FD,$80,$E8,$52,$01
        .byte   $F5,$E8,$53,$01,$FD,$E8,$54,$01
        .byte   $05,$F0,$70,$01,$F5,$F0,$71,$01
        .byte   $FD,$F0,$72,$01,$05,$F8,$73,$01
        .byte   $FD,$80,$E8,$59,$01,$F5,$E8,$5A
        .byte   $01,$FD,$E8,$5B,$01,$05,$F0,$74
        .byte   $01,$F5,$F0,$75,$01,$FD,$F0,$76
        .byte   $01,$05,$F8,$77,$01,$FD,$80
L9D36:  .byte   $00,$01,$02,$00,$01,$02,$00,$01
        .byte   $02,$03,$04,$05,$03,$04,$05,$03
        .byte   $04,$05,$06,$07,$08,$06,$07,$08
        .byte   $06,$07,$08
L9D51:  .byte   $44,$45,$46,$47
L9D55:  .byte   $4D,$43,$4D,$43
L9D59:  .byte   $4D,$4D,$43,$43,$4D,$43,$4D,$43
L9D61:  .byte   $9D
L9D62:  .byte   $71,$9D,$71,$9D,$71,$9D,$71,$9D
        .byte   $93,$9D,$93,$9D,$93,$9D,$93,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$04,$06
        .byte   $00,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $04,$00
L9DB4:  .byte   $9D
L9DB5:  .byte   $C4,$9D,$E5,$9E,$06,$9E,$27,$9E
        .byte   $48,$9E,$68,$9E,$88,$9E,$A8,$04
        .byte   $05,$06,$07,$04,$05,$06,$07,$04
        .byte   $05,$06,$07,$04,$05,$06,$07,$04
        .byte   $05,$06,$07,$04,$05,$06,$07,$04
        .byte   $05,$06,$07,$04,$05,$06,$07,$10
        .byte   $0C,$0D,$0E,$0F,$0C,$0D,$0E,$0F
        .byte   $0C,$0D,$0E,$0F,$0C,$0D,$0E,$0F
        .byte   $0C,$0D,$0E,$0F,$0C,$0D,$0E,$0F
        .byte   $0C,$0D,$0E,$0F,$0C,$0D,$0E,$0F
        .byte   $11,$08,$09,$0A,$0B,$08,$09,$0A
        .byte   $0B,$08,$09,$0A,$0B,$08,$09,$0A
        .byte   $0B,$08,$09,$0A,$0B,$08,$09,$0A
        .byte   $0B,$08,$09,$0A,$0B,$08,$09,$0A
        .byte   $0B,$12,$00,$01,$02,$03,$00,$01
        .byte   $02,$03,$00,$01,$02,$03,$00,$01
        .byte   $02,$03,$00,$01,$02,$03,$00,$01
        .byte   $02,$03,$00,$01,$02,$03,$00,$01
        .byte   $02,$03,$13,$20,$21,$20,$21,$20
        .byte   $21,$20,$21,$20,$21,$20,$21,$20
        .byte   $21,$20,$21,$20,$21,$20,$21,$20
        .byte   $21,$20,$21,$20,$21,$20,$21,$20
        .byte   $21,$20,$21,$28,$29,$28,$29,$28
        .byte   $29,$28,$29,$28,$29,$28,$29,$28
        .byte   $29,$28,$29,$28,$29,$28,$29,$28
        .byte   $29,$28,$29,$28,$29,$28,$29,$28
        .byte   $29,$28,$29,$24,$25,$24,$25,$24
        .byte   $25,$24,$25,$24,$25,$24,$25,$24
        .byte   $25,$24,$25,$24,$25,$24,$25,$24
        .byte   $25,$24,$25,$24,$25,$24,$25,$24
        .byte   $25,$24,$25,$1C,$1D,$1C,$1D,$1C
        .byte   $1D,$1C,$1D,$1C,$1D,$1C,$1D,$1C
        .byte   $1D,$1C,$1D,$1C,$1D,$1C,$1D,$1C
        .byte   $1D,$1C,$1D,$1C,$1D,$1C,$1D,$1C
        .byte   $1D,$1C,$1D
L9EC8:  .byte   $01,$01,$01,$01,$01,$02,$02,$02
        .byte   $02,$02,$03,$03,$03,$03
L9ED6:  .byte   $00,$FF,$FF,$FF,$FF,$01,$01,$01
        .byte   $01,$00,$FF,$FF,$FF,$FF,$01,$01
        .byte   $01,$01,$00,$FF,$FF,$FF,$FF,$01
        .byte   $01,$01,$01,$00,$FF,$FF,$FF,$FF
        .byte   $FF,$01,$01,$01,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$01,$01,$01,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$01,$01,$01,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$01,$01,$01,$00
        .byte   $00,$FF,$FF,$01,$01,$00,$FF,$FF
        .byte   $01,$01,$00,$FF,$FF,$01,$01,$00
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FE,$FD,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$00,$00,$02,$00,$10,$80
        .byte   $00,$00,$00,$00,$40,$00,$00,$00
        .byte   $00,$00,$00,$01,$00,$00,$00,$01
        .byte   $80,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$00,$01,$40,$00,$00,$00
        .byte   $00,$00,$00,$00,$10,$00,$00,$00
        .byte   $08,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FE,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$00,$00,$00,$94,$00,$40
        .byte   $00,$00,$00,$00,$40,$00,$00,$00
        .byte   $80,$00,$00,$00,$00,$00,$01,$00
        .byte   $20,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FD,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FE,$FF,$FF,$FF,$7F,$FF
        .byte   $FF,$FF
