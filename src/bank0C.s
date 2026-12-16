; PRG bank $0C (8 KiB). Main thread: mode dispatch, windows, map view, screen updates.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export MainModeStep, ModeHandlers, FinishModeStep, JumpTableInline
.export UnusedWindowPosition, MapBank02, RestoreBankA000, DrawDemandMeter
.export UnusedClear53, QueuesBusy, UnusedSecRts

; Addresses in other banks
LA0AE = $A0AE
LA11A = $A11A
LA124 = $A124
LA2BD = $A2BD
LA3FB = $A3FB
LA452 = $A452
LA475 = $A475
LA498 = $A498
LA4FD = $A4FD
LA50A = $A50A
LA551 = $A551
LA55A = $A55A
LA8BC = $A8BC
LA9CF = $A9CF
LA9D5 = $A9D5
LABF7 = $ABF7
LAFCF = $AFCF
LB04E = $B04E
LB33C = $B33C
LB341 = $B341
LB358 = $B358
LBEA6 = $BEA6
LBED0 = $BED0
LBF0E = $BF0E
LBF1F = $BF1F
LBF90 = $BF90

; Labels other banks may use (they are auto-imported there).

.segment "BANK0C"

MainModeStep:
        jsr     L9F7C
L8003:  lda     $0583
        cmp     #$02
        beq     L800B
        rts

L800B:  jsr     WaitForNmi
        jsr     L8606
        lda     $013E
        and     #$01
        beq     L801B
        jsr     LBF90
L801B:  lda     $38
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
        jsr     LA2BD
        jsr     HideUnusedSprites
        jsr     L9F2A
        farcall $80C1, $F7, $F3
        lda     ppu_queue_read
        sec
        sbc     ppu_queue_write
        sta     tmp0
        lda     ram_queue_read
        sec
        sbc     ram_queue_write
        sta     tmp0+1
        lda     $3C
        eor     #$03
        ora     tmp0
        ora     tmp0+1
        ora     $39
        ora     $3A
        ora     $3B
        ora     $AC
        ora     $D6
        ora     $0501
        ora     $0513
        ora     $0540
        ora     $0541
        ora     $0532
        ora     $36
        ora     $0539
        sta     $37
        ora     $5C
        ora     sim_handshake
        ora     $0102
        ora     $0639
        sta     $0106
        jmp     L8003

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

L80C5:  jsr     L8761
        bcs     L80DD
        lda     $3C
        ora     #$01
        sta     $3C
        lda     #$FF
        sta     $0513
        sta     $36
        sta     $0540
        sta     $0541
L80DD:  jmp     FinishModeStep

L80E0:  lda     $3C
        and     #$03
        beq     L8105
        lsr     a
        bcc     L80F7
        jsr     L8775
        bcs     L8102
        lda     $3C
        and     #$FE
        sta     $3C
        jmp     FinishModeStep

L80F7:  jsr     L8750
        bcs     L8102
        lda     $3C
        and     #$FD
        sta     $3C
L8102:  jmp     FinishModeStep

L8105:  lda     #$36
        sta     MMC5_CHR_BANK2
        jsr     LBEA6
        jsr     LBED0
        lda     $3D
        ora     $3E
        and     #$01
        bne     L8128
        lda     pad1_held
        and     #$40
        bne     L8171
        lda     #$00
        sta     $40
        jsr     LBF0E
        jmp     FinishModeStep

L8128:  lda     $70
        and     #$03
        beq     L814A
        lsr     a
        bcc     L813F
        inc     $3D
        lda     $3D
        cmp     #$40
        bcc     L816A
        lda     #$00
        sta     $3D
        beq     L816A
L813F:  dec     $3D
        bpl     L816A
        lda     #$3F
        sta     $3D
        jmp     L816A

L814A:  lda     $70
        and     #$0C
        beq     L816A
        and     #$04
        beq     L8162
        inc     $3E
        lda     $3E
        cmp     #$3C
        bcc     L816A
        lda     #$00
        sta     $3E
        beq     L816A
L8162:  dec     $3E
        bpl     L816A
        lda     #$3B
        sta     $3E
L816A:  lda     #$00
        sta     $70
        jmp     FinishModeStep

L8171:  lda     pad1_held
        and     #$0F
        beq     L817C
        jsr     QueuesBusy
        bcc     L817F
L817C:  jmp     FinishModeStep

L817F:  lda     pad1_held
        and     #$0F
        sta     $70
        and     #$03
        beq     L81EA
        lsr     a
        bcs     L81C0
        lda     $51
        beq     L81BD
        lda     $B9
        beq     L81A4
        lda     $BC
        clc
        adc     $C0
        cmp     #$19
        bcs     L81A4
        lda     $BA
        clc
        adc     #$08
        sta     $BA
L81A4:  lda     #$FF
        sta     $71
        lda     #$F8
        sta     $72
        lda     #$1F
        sta     $73
        jsr     LA124
        dec     $51
        dec     $3D
        bpl     L81BD
        lda     #$3F
        sta     $3D
L81BD:  jmp     FinishModeStep

L81C0:  lda     $51
        cmp     #$35
        bcs     L81E7
        lda     $B9
        beq     L81D4
        lda     $BA
        cmp     #$40
        bcc     L81D4
        sbc     #$08
        sta     $BA
L81D4:  lda     #$FF
        sta     $71
        lda     #$19
        sta     $72
        lda     #$00
        sta     $73
        jsr     LA124
        inc     $51
        inc     $3D
L81E7:  jmp     FinishModeStep

L81EA:  lda     pad1_held
        and     #$0C
        beq     L8253
        lsr     a
        lsr     a
        lsr     a
        bcs     L8229
        lda     $52
        beq     L8226
        lda     $B9
        beq     L820D
        lda     $BD
        clc
        adc     $C0
        cmp     #$15
        bcs     L820D
        lda     $BB
        clc
        adc     #$08
        sta     $BB
L820D:  lda     #$00
        sta     $71
        lda     #$F8
        sta     $72
        lda     #$16
        sta     $73
        jsr     LA124
        dec     $52
        dec     $3E
        bpl     L8226
        lda     #$3B
        sta     $3E
L8226:  jmp     FinishModeStep

L8229:  lda     $52
        cmp     #$37
        bcs     L8250
        lda     $B9
        beq     L823D
        lda     $BB
        cmp     #$40
        bcc     L823D
        sbc     #$08
        sta     $BB
L823D:  lda     #$00
        sta     $71
        lda     #$15
        sta     $72
        lda     #$15
        sta     $73
        jsr     LA124
        inc     $52
        inc     $3E
L8250:  jmp     FinishModeStep

L8253:  jmp     FinishModeStep

L8256:  lda     #$01
        sta     $40
        jmp     FinishModeStep

L825D:  lda     $BB
        cmp     #$38
        bcs     L826D
        lda     pad1_pressed
        and     #$80
        sta     $0102
        jmp     FinishModeStep

L826D:  lda     $B8
        pha
        jsr     L82F1
        pla
        bcs     L82BA
        cmp     $B7
        beq     L82C0
        sta     $B1
        sta     $B7
        tax
        jsr     PlaySfx2_20
        lda     $BA
        sta     $0548
        lda     $BB
        sta     $0549
        lda     $A351,x
        sta     $C0
        lda     #$FF
        sta     $D6
        cpx     #$0B
        bne     L829F
        sta     $053E
        jmp     FinishModeStep

L829F:  cpx     #$0C
        bne     L82A9
        sta     $053F
        jmp     FinishModeStep

L82A9:  cpx     #$0D
        bne     L82BD
        sta     $0526
        farcall DrawDisasterIcons, $FC, $F2
        jmp     FinishModeStep

L82BA:  jsr     PlaySfx02
L82BD:  jmp     FinishModeStep

L82C0:  cmp     #$0B
        bne     L82CE
        lda     #$FF
        sta     $D6
        sta     $053E
        jmp     FinishModeStep

L82CE:  cmp     #$0C
        bne     L82DC
        lda     #$FF
        sta     $D6
        sta     $053F
        jmp     FinishModeStep

L82DC:  cmp     #$0D
        bne     L82BA
        lda     #$FF
        sta     $D6
        sta     $0526
        farcall DrawDisasterIcons, $FC, $F2
        jmp     FinishModeStep

L82F1:  asl     a
        tax
        ldy     L8302,x
        lda     L8303,x
        and     $AD,y
        beq     L8300
        sec
        rts

L8300:  clc
        rts

L8302:  .byte   $03
L8303:  .byte   $08,$03,$02,$02,$80,$02,$20,$02
        .byte   $08,$02,$02,$01,$80,$01,$20,$01
        .byte   $08,$01,$02,$00,$80,$00,$20,$00
        .byte   $08,$00,$02
L831E:  lda     $5C
        beq     L8325
        jmp     FinishModeStep

L8325:  lda     $B7
        bne     L832C
        jmp     L83F8

L832C:  cmp     #$04
        beq     L8375
        bcs     L83AE
        lda     pad1_held
        cmp     pad1_previous
        bne     L8346
        lda     $BC
        cmp     $050D
        bne     L8346
        lda     $BD
        cmp     $050E
        beq     L836F
L8346:  jsr     LA498
        jsr     LA4FD
        farcall $8183, $F7, $FD
        bcc     L8358
        jmp     L83EF

L8358:  jsr     LA50A
        jsr     LA55A
        jsr     LA9D5
        lda     #$FF
        sta     $36
        lda     $BC
        sta     $050D
        lda     $BD
        jsr     PlaySfx04
L836F:  jsr     L8428
        jmp     FinishModeStep

L8375:  lda     pad1_held
        cmp     pad1_previous
        bne     L8389
        lda     $BC
        cmp     $050D
        bne     L8389
        lda     $BD
        cmp     $050E
        beq     L836F
L8389:  jsr     LA498
        jsr     LA4FD
        farcall $83A7, $F7, $FD
        bcs     L83EF
        jsr     LA50A
        jsr     LA55A
        jsr     LA9D5
        lda     #$FF
        sta     $36
        jsr     PlaySfx04
        jsr     L8428
        jmp     FinishModeStep

L83AE:  lda     pad1_pressed
        bpl     L83F5
        lda     $B7
        cmp     #$0D
        bne     L83BE
        lda     $AD
        and     #$02
        bne     L83EF
L83BE:  jsr     LA498
        jsr     LA4FD
        farcall $83A7, $F7, $FD
        bcs     L83EF
        jsr     LA50A
        jsr     LA55A
        jsr     LA9D5
        lda     #$FF
        sta     $36
        jsr     PlaySfx08
        jsr     LA452
        jsr     LA475
        lda     $B7
        cmp     #$0D
        bne     L83F5
        lda     #$FF
        sta     $D6
        bne     L83F5
L83EF:  jsr     L8428
        jsr     PlaySfx02
L83F5:  jmp     FinishModeStep

L83F8:  jsr     LA498
        jsr     LA8BC
        bcs     L841E
        jsr     LA551
        jsr     LA9CF
        lda     #$FF
        sta     $36
        ldx     $CC
        dex
        beq     L8418
        inc     $06A0
        jsr     PlaySfx2_04
        jmp     FinishModeStep

L8418:  jsr     PlaySfx2_08
        jmp     FinishModeStep

L841E:  lda     $CD
        bne     L8425
        jsr     PlaySfx02
L8425:  jmp     FinishModeStep

L8428:  lda     $BC
        sta     $050D
        lda     $BD
        sta     $050E
        rts

L8433:  jsr     L9CD4
        jmp     FinishModeStep

L8439:  jsr     L9B20
        jmp     FinishModeStep

L843F:  jsr     QueuesBusy
        bcs     L8472
        lda     $51
        sta     $54
        clc
        adc     #$18
        sta     $55
        lda     $52
        sta     $56
        clc
        adc     #$14
        sta     $57
        lda     #$FF
        sta     $53
        lda     #$00
        sta     sim_handshake
        lda     #$FF
        sta     $0501
        sta     $0513
        sta     $0540
        sta     $0541
        sta     $36
        jsr     L9FD0
L8472:  jmp     FinishModeStep

L8475:  jsr     QueuesBusy
        bcs     L8482
        jsr     L8DC9
        lda     #$00
        sta     $053E
L8482:  jmp     FinishModeStep

L8485:  jsr     HideAllSprites
        lda     #$00
        sta     $89
        lda     $88
        sta     $8A
        cmp     #$05
        beq     L850C
        cmp     #$06
        bne     L84A3
        jsr     L9F32
        lda     #$00
        sta     $0102
        jmp     FinishModeStep

L84A3:  asl     a
        tax
        lda     $0744,x
        sta     $93
        inx
        lda     $0744,x
        sta     $95
        jsr     LB341
        jsr     L943F
        jsr     L8FDB
        bcs     L84C9
        jsr     L94AC
        jsr     LB358
        lda     #$00
        sta     $0102
        jmp     FinishModeStep

L84C9:  ldx     $8A
        cpx     #$03
        beq     L84DA
        lda     #$00
        sta     $0102
        jsr     SetDefaultChrBanks
        jmp     FinishModeStep

L84DA:  sta     $0117
        lda     #$02
        sta     $40
        jsr     FadeOut
        farcall $A000, $00, $F9
        lda     #$00
        sta     $0102
        jsr     SetDefaultChrBanks
        jsr     LBF1F
        jsr     LBF0E
        lda     #$00
        sta     $40
        sta     $050B
        jsr     L9FD0
        jsr     FadeIn
        jmp     FinishModeStep

L8509:  inc     $0102
L850C:  jsr     LA0AE
        jsr     WaitForNmi
        lda     #$05
        sta     $88
        jsr     LB341
        farcall ShowBannerScreen, $F4, $F3
        jsr     LB358
        jsr     LBF0E
        lda     $0537
        cmp     #$03
        bne     L8530
        sta     $0539
L8530:  lda     #$00
        sta     $0102
        sta     $0515
        jmp     FinishModeStep

L853B:  jsr     QueuesBusy
        bcs     L8548
        jsr     DrawDemandMeter
        lda     #$00
        sta     $0501
L8548:  jmp     FinishModeStep

L854B:  jsr     QueuesBusy
        bcs     L855C
        farcall $ADBE, $F7, $F3
        lda     #$00
        sta     $0513
L855C:  jmp     FinishModeStep

L855F:  jsr     QueuesBusy
        bcs     L8582
        inc     $0535
        lda     $51
        sta     $54
        clc
        adc     #$18
        sta     $55
        lda     $52
        sta     $56
        clc
        adc     #$14
        sta     $57
        lda     #$FF
        sta     $53
        lda     #$00
        sta     $0532
L8582:  jmp     FinishModeStep

L8585:  jsr     QueuesBusy
        bcs     L8595
        farcall $A000, $FC, $F3
        lda     #$00
        sta     $36
L8595:  jmp     FinishModeStep

L8598:  jsr     QueuesBusy
        bcs     L85C8
        lda     #$02
        sta     $0117
        sta     $40
        jsr     FadeOut
        farcall $A000, $00, $F9
        jsr     LBF1F
        lda     #$00
        sta     $40
        sta     $050B
        jsr     L9FD0
        jsr     FadeIn
        jsr     LBF0E
        lda     #$00
        sta     $0639
        sta     $B9
L85C8:  jmp     FinishModeStep

L85CB:  jsr     QueuesBusy
        bcs     L85DC
        farcall $BA63, $F7, $F3
        lda     #$00
        sta     $0540
L85DC:  jmp     FinishModeStep

L85DF:  jsr     QueuesBusy
        bcs     L85EC
        jsr     L8D52
        lda     #$00
        sta     $053F
L85EC:  jmp     FinishModeStep

L85EF:  jsr     QueuesBusy
        bcs     L8600
        farcall Bank07Start, $F7, $F3
        lda     #$00
        sta     $0541
L8600:  jmp     FinishModeStep

L8603:  jmp     FinishModeStep

L8606:  lda     $0639
        beq     L8610
        lda     #$10
        jmp     L871C

L8610:  lda     $40
        cmp     #$01
        bne     L861B
        lda     #$02
        jmp     L871C

L861B:  lda     $0102
        beq     L8625
        lda     #$0B
        jmp     L871C

L8625:  lda     $5C
        beq     L862E
        lda     #$04
        jmp     L871C

L862E:  lda     $39
        beq     L8637
        lda     #$00
        jmp     L871C

L8637:  lda     $3A
        beq     L8640
        lda     #$01
        jmp     L871C

L8640:  lda     $3C
        and     #$03
        cmp     #$03
        beq     L865D
        lsr     a
        bcs     L8654
        lda     #$FF
        sta     $39
        lda     #$00
        jmp     L871C

L8654:  lda     #$FF
        sta     $3A
        lda     #$01
        jmp     L871C

L865D:  lda     $AC
        beq     L8666
        lda     #$05
        jmp     L871C

L8666:  lda     $053E
        beq     L8670
        lda     #$0A
        jmp     L871C

L8670:  lda     $053F
        beq     L867A
        lda     #$12
        jmp     L871C

L867A:  lda     $0526
        beq     L8684
        lda     #$14
        jmp     L871C

L8684:  lda     $0515
        beq     L868E
        lda     #$13
        jmp     L871C

L868E:  lda     pad1_pressed
        and     #$30
        beq     L8699
        lda     #$15
        jmp     L871C

L8699:  lda     $0541
        beq     L86A3
        lda     #$16
        jmp     L871C

L86A3:  lda     $36
        beq     L86AC
        lda     #$0F
        jmp     L871C

L86AC:  lda     $0513
        beq     L86B6
        lda     #$0D
        jmp     L871C

L86B6:  lda     $0540
        beq     L86C0
        lda     #$11
        jmp     L871C

L86C0:  lda     $D6
        beq     L86C9
        lda     #$09
        jmp     L871C

L86C9:  lda     pad1_held
        and     #$40
        beq     L86D4
        lda     #$03
        jmp     L871C

L86D4:  lda     pad1_pressed
        and     #$80
        beq     L86E4
        jsr     LA3FB
        bcs     L86E4
        lda     #$07
        jmp     L871C

L86E4:  lda     pad1_repeat
        and     #$80
        beq     L86F3
        lda     $B9
        beq     L86F3
        lda     #$08
        jmp     L871C

L86F3:  lda     $53
        beq     L86FC
        lda     #$04
        jmp     L871C

L86FC:  lda     $0501
        beq     L8706
        lda     #$0C
        jmp     L871C

L8706:  lda     sim_handshake
        beq     L8710
        lda     #$06
        jmp     L871C

L8710:  lda     $0532
        beq     L871A
        lda     #$0E
        jmp     L871C

L871A:  lda     #$17
L871C:  sta     $38
        rts

L871F:  jsr     QueuesBusy
        bcs     L8745
        jsr     L8746
        lda     #$00
        sta     $3A
        lda     $51
        sta     $54
        clc
        adc     #$18
        sta     $55
        lda     $52
        sta     $56
        clc
        adc     #$14
        sta     $57
        lda     #$FF
        sta     $53
        jsr     LB33C
        clc
L8745:  rts

L8746:  jsr     L89B0
        jsr     L8A19
        jsr     L8A93
        rts

L8750:  jsr     QueuesBusy
        bcs     L8759
        jsr     L875A
        clc
L8759:  rts

L875A:  jsr     L89B0
        jsr     L8B10
        rts

L8761:  jsr     QueuesBusy
        bcs     L8774
        jsr     L8858
        jsr     L88BD
        jsr     L8935
        lda     #$00
        sta     $39
        clc
L8774:  rts

L8775:  jsr     QueuesBusy
        bcs     L8780
        jsr     L8858
        jsr     L8781
L8780:  rts

L8781:  lda     ppu_queue_write
        sta     $0544
        lda     ram_queue_write
        sta     $0545
        lda     $51
        sec
        sbc     #$07
        sta     $0542
        lda     $52
        sec
        sbc     #$07
        sta     $0543
L879B:  jsr     L87D3
        inc     $0543
        lda     $7A
        clc
        adc     #$20
        sta     $7A
        lda     $7B
        adc     #$00
        sta     $7B
        dec     $7C
        bne     L879B
        lda     $7D
        beq     L87C8
        sta     $7C
        lda     $7A
        and     #$1F
        sta     $7A
        lda     #$20
        sta     $7B
        lda     #$00
        sta     $7D
        beq     L879B
L87C8:  lda     $0544
        ldx     $0545
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

L87D3:  ldx     $0544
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
        sta     $5A
        lda     $0543
        sta     $5B
        lda     #$20
        sec
        sbc     $7E
        sta     $0547
        sec
L8823:  jsr     L9E6E
        ldx     $0544
        lda     $6C
        sta     ppu_queue,x
        inx
        stx     $0544
        ldx     $0545
        lda     $6D
        sta     ram_queue,x
        inx
        stx     $0545
        dec     $0546
        beq     L8857
        inc     $5A
        dec     $0547
        bne     L8823
        lda     #$20
        sta     $0547
        lda     $0542
        sta     $5A
        sec
        bcs     L8823
L8857:  rts

L8858:  lda     $3E
        lsr     a
        sec
        sbc     #$07
        bcs     L8862
        adc     #$1E
L8862:  pha
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     $3D
        lsr     a
        clc
        adc     tmp0
        sta     $7A
        txa
        adc     #$20
        sta     $7B
        cmp     #$23
        bne     L8892
        lda     $7A
        cmp     #$C0
        bcc     L8892
        sbc     #$C0
        sta     $7A
        lda     #$20
        sta     $7B
L8892:  pla
        cmp     #$18
        bcc     L88A3
        sbc     #$17
        sta     $7D
        lda     #$07
        sbc     $7D
        sta     $7C
        bcs     L88AB
L88A3:  lda     #$07
        sta     $7C
        lda     #$00
        sta     $7D
L88AB:  lda     $7A
        and     #$1F
        eor     #$FF
        sec
        adc     #$20
        cmp     #$20
        bcc     L88BA
        lda     #$00
L88BA:  sta     $7E
        rts

L88BD:  lda     #$D6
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
L88DB:  lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        sta     ppu_queue,x
        inx
        lda     #$20
        sta     ppu_queue,x
        inx
        sta     tmp6
L88EF:  lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        cpy     #$20
        bcc     L88FC
        ldy     #$00
L88FC:  dec     tmp6
        bne     L88EF
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        beq     L8920
        lda     tmp2
        clc
        adc     #$20
        sta     tmp2
        lda     tmp2+1
        adc     #$00
        sta     tmp2+1
        bne     L88DB
L8920:  lda     tmp4+1
        beq     L8932
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        sta     tmp2
        lda     #$20
        sta     tmp2+1
        bne     L88DB
L8932:  stx     ppu_queue_write
        rts

L8935:  lda     #$B7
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
L8956:  lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        lda     #$20
        sta     ram_queue,x
        inx
        sta     tmp6
L896A:  lda     (tmp0),y
        sta     ram_queue,x
        inx
        iny
        cpy     #$20
        bcc     L8977
        ldy     #$00
L8977:  dec     tmp6
        bne     L896A
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        lda     tmp0+1
        adc     #$00
        sta     tmp0+1
        dec     tmp4
        beq     L899B
        lda     tmp2
        clc
        adc     #$20
        sta     tmp2
        lda     tmp2+1
        adc     #$00
        sta     tmp2+1
        bne     L8956
L899B:  lda     tmp4+1
        beq     L89AD
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        sta     tmp2
        lda     #$5C
        sta     tmp2+1
        bne     L8956
L89AD:  stx     ram_queue_write
        rts

L89B0:  lda     $3E
        lsr     a
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     $3D
        lsr     a
        clc
        adc     tmp0
        sta     $7A
        txa
        adc     #$20
        sta     $7B
        cmp     #$23
        bne     L89E2
        lda     $7A
        cmp     #$C0
        bcc     L89E2
        sbc     #$C0
        sta     $7A
        lda     #$20
        sta     $7B
L89E2:  lda     $3E
        lsr     a
        cmp     #$0A
        bcc     L89F5
        sbc     #$09
        sta     $7D
        lda     #$15
        sbc     $7D
        sta     $7C
        bcs     L89FD
L89F5:  lda     #$15
        sta     $7C
        lda     #$00
        sta     $7D
L89FD:  lda     $7A
        and     #$1F
        cmp     #$1A
        bcc     L8A10
        sbc     #$19
        sta     $7F
        lda     #$07
        sbc     $7F
        sta     $7E
        rts

L8A10:  lda     #$07
        sta     $7E
        lda     #$00
        sta     $7F
        rts

L8A19:  ldy     #$00
        ldx     ppu_queue_read
        lda     $7A
        sta     tmp0
        lda     $7B
        sta     tmp0+1
        lda     $7E
        sta     tmp2
        lda     $7F
        sta     tmp2+1
L8A2D:  lda     tmp0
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
L8A47:  lda     $B75E,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     L8A47
        lda     tmp4+1
        beq     L8A75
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
        beq     L8A47
L8A75:  inc     tmp0
        dec     tmp2
        bne     L8A2D
        lda     tmp2+1
        beq     L8A90
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        dec     tmp0
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     L8A2D

L8A90:  stx     ppu_queue_write
        rts

L8A93:  ldy     #$00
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
L8AAA:  lda     tmp0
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
L8AC4:  lda     $B7F1,y
        iny
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     L8AC4
        lda     tmp4+1
        beq     L8AF2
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
        beq     L8AC4
L8AF2:  inc     tmp0
        dec     tmp2
        bne     L8AAA
        lda     tmp2+1
        beq     L8B0D
        sta     tmp2
        lda     #$00
        sta     tmp2+1
        dec     tmp0
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     L8AAA

L8B0D:  stx     ram_queue_write
        rts

L8B10:  lda     ppu_queue_write
        sta     $80
        lda     ram_queue_write
        sta     $81
        lda     $51
        sta     $55
        sec
        sbc     #$07
        sta     $54
        lda     $52
        sta     $56
        clc
        adc     #$15
        sta     $57
L8B2A:  lda     $54
        cmp     $55
        beq     L8B56
        sta     $5A
        lda     $56
        sta     $5B
        jsr     L8B5F
        inc     $54
        dec     $7E
        beq     L8B43
        inc     $7A
        bne     L8B2A
L8B43:  lda     $7A
        and     #$E0
        sta     $7A
        lda     $7F
        beq     L8B56
        sta     $7E
        lda     #$00
        sta     $7F
        jmp     L8B2A

L8B56:  lda     $80
        ldx     $81
        sta     ppu_queue_write
        stx     ram_queue_write
        rts

L8B5F:  ldx     $80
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
L8B98:  sec
        jsr     L9E6E
        ldx     $80
        lda     $6C
        sta     ppu_queue,x
        inx
        stx     $80
        ldx     $81
        lda     $6D
        sta     ram_queue,x
        inx
        stx     $81
        inc     $5B
        clc
        dec     $82
        bne     L8B98
        lda     $83
        beq     L8BF8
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
        jmp     L8B98

L8BF8:  rts

L8BF9:  lda     bank_A000
        pha
        lda     #$F2
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     ppu_queue_write
        sta     tmp0
        lda     ram_queue_write
        sta     tmp0+1
        jsr     L8C6F
        lda     $B7
        cmp     #$0B
        bne     L8C1D
        ldx     $C8
        beq     L8C3A
        clc
        adc     #$03
        bcc     L8C3A
L8C1D:  cmp     #$0C
        bne     L8C28
        ldx     $C9
        beq     L8C3A
        clc
        adc     #$03
L8C28:  cmp     #$0D
        bne     L8C3A
        ldx     $0527
        ldy     $0616,x
        dey
        bpl     L8C37
        ldy     #$0F
L8C37:  lda     L8C5F,y
L8C3A:  ldx     #$0C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     $D7
        jsr     L8CB8
        jsr     L8D06
        lda     tmp0
        sta     ppu_queue_write
        lda     tmp0+1
        sta     ram_queue_write
        pla
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        rts

L8C5F:  .byte   $0D,$0D,$0D,$0D,$0D,$0D,$0D,$0D
        .byte   $0D,$0D,$0D,$0D,$0D,$0D,$0D,$10
L8C6F:  lda     $3E
        lsr     a
        sec
        sbc     #$01
        bcs     L8C79
        adc     #$1E
L8C79:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     $7A
        txa
        clc
        adc     #$20
        sta     $7B
        lda     $3D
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
        bcc     L8CAF
        sec
        sbc     #$14
        sta     $7F
        lda     #$0C
        sec
        sbc     $7F
        sta     $7E
        rts

L8CAF:  lda     #$0C
        sta     $7E
        lda     #$00
        sta     $7F
        rts

L8CB8:  ldx     tmp0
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
L8CD6:  lda     $A6CF,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp2
        bne     L8CD6
        lda     tmp2+1
        beq     L8D03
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
        jmp     L8CD6

L8D03:  stx     tmp0
        rts

L8D06:  ldx     tmp0+1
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
L8D1F:  lda     $A79B,y
        sta     ram_queue,x
        inx
        iny
        dec     $7E
        bne     L8D1F
        lda     $7F
        beq     L8D4F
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
        jmp     L8D1F

L8D4F:  stx     tmp0+1
        rts

L8D52:  jsr     HideAllSprites
        jsr     L8DB6
        lda     #$FF
        sta     $37
        jsr     L8BF9
L8D5F:  jsr     WaitForNmi
        jsr     HideAllSprites
        lda     $C9
        asl     a
        asl     a
        asl     a
        asl     a
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        adc     #$3B
        sta     $4B
        lda     #$C2
        sta     $4C
        lda     #$00
        sta     $4A
        jsr     DrawMetaspriteFlip
        lda     pad1_pressed
        and     #$0F
        bne     L8D8E
        lda     pad1_pressed
        and     #$C0
        beq     L8D5F
        bne     L8DAF
L8D8E:  jsr     PlaySfx2_40
        lda     $C9
        beq     L8DA3
        lda     #$03
        sta     $C0
        lda     #$00
        sta     $C9
        jsr     L8BF9
        jmp     L8D5F

L8DA3:  lda     #$04
        sta     $C0
        inc     $C9
        jsr     L8BF9
        jmp     L8D5F

L8DAF:  jsr     HideAllSprites
        jsr     L94AC
        rts

L8DB6:  lda     #$00
        sta     $89
        lda     #$0A
        sta     $8A
        lda     #$04
        sta     $93
        lda     #$10
        sta     $95
        jmp     L943F

L8DC9:  jsr     HideAllSprites
        jsr     L8E25
        lda     #$FF
        sta     $37
        jsr     L8BF9
L8DD6:  jsr     WaitForNmi
        jsr     HideAllSprites
        lda     $C8
        asl     a
        asl     a
        asl     a
        asl     a
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        adc     #$4B
        sta     $4B
        lda     #$B2
        sta     $4C
        lda     #$00
        sta     $4A
        jsr     DrawMetaspriteFlip
        lda     pad1_pressed
        and     #$0F
        bne     L8E05
        lda     pad1_pressed
        and     #$C0
        beq     L8DD6
        bne     L8E1E
L8E05:  jsr     PlaySfx2_40
        lda     $C8
        beq     L8E16
        lda     #$00
        sta     $C8
        jsr     L8BF9
        jmp     L8DD6

L8E16:  inc     $C8
        jsr     L8BF9
        jmp     L8DD6

L8E1E:  jsr     HideAllSprites
        jsr     L94AC
        rts

L8E25:  lda     #$00
        sta     $89
        lda     #$06
        sta     $8A
        sta     $93
        lda     #$0E
        sta     $95
        jmp     L943F

; Nothing refers to it. Works out a nametable address from the scroll position for a 10-tile-wide window
UnusedWindowPosition:
        lda     $3E
        lsr     a
        sta     tmp0
        clc
        adc     #$0A
        cmp     #$1E
        bcc     L8E44
        sbc     #$1E
L8E44:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     $7A
        txa
        clc
        adc     #$20
        sta     $7B
        lda     $3D
        lsr     a
        sta     tmp0+1
        clc
        adc     #$07
        cmp     #$20
        bcc     L8E68
        sbc     #$20
L8E68:  clc
        adc     $7A
        sta     $7A
        and     #$1F
        cmp     #$17
        bcc     L8E81
        sbc     #$16
        sta     $7F
        lda     #$0A
        sec
        sbc     $7F
        sta     $7E
        jmp     L8E89

L8E81:  lda     #$0A
        sta     $7E
        lda     #$00
        sta     $7F
L8E89:  lda     tmp0
        cmp     #$11
        bcc     L8EA0
        cmp     #$14
        bcs     L8EA0
        sec
        sbc     #$10
        sta     $7D
        lda     #$04
        sec
        sbc     $7D
        sta     $7C
        rts

L8EA0:  lda     #$04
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
L8FDB:  lda     #$36
        sta     MMC5_CHR_BANK3
        jsr     L9088
        lda     $88
        cmp     #$03
        bne     L8FF3
        lda     $A3
        sta     $A1
        lda     $A4
        sta     $A2
        bne     L8FFB
L8FF3:  lda     $A5
        sta     $A1
        lda     $A6
        sta     $A2
L8FFB:  jsr     WaitForNmi
        jsr     L90AF
        lda     $88
        cmp     #$03
        bne     L900F
        lda     $A1
        sta     $A3
        lda     $A2
        sta     $A4
L900F:  lda     pad1_held
        and     #$80
        bne     L9018
        jsr     L924A
L9018:  lda     pad1_held
        beq     L907F
        lda     pad1_pressed
        beq     L9064
        and     #$80
        beq     L904E
        lda     $A2
        lsr     a
        lsr     a
        lsr     a
        cmp     $95
        beq     L9073
        jsr     L9291
        bcc     L907F
        pha
        lda     $88
        cmp     #$04
        beq     L904A
        jsr     HideAllSprites
        jsr     WaitForNmi
        jsr     SetDefaultChrBanks
        lda     #$00
        sta     $0514
        pla
        sec
        rts

L904A:  pla
        jmp     L9054

L904E:  lda     pad1_pressed
        and     #$40
        beq     L9064
L9054:  jsr     HideAllSprites
        jsr     WaitForNmi
        jsr     SetDefaultChrBanks
        lda     #$00
        sta     $0514
        clc
        rts

L9064:  lda     pad1_held
        and     #$80
        beq     L907F
        lda     $A2
        lsr     a
        lsr     a
        lsr     a
        cmp     $95
        bne     L907F
L9073:  lda     $A1
        lsr     a
        lsr     a
        lsr     a
        cmp     $93
        bne     L907F
        jsr     L9241
L907F:  jsr     L938F
        jsr     HideUnusedSprites
        jmp     L8FFB

L9088:  lda     $93
        asl     a
        asl     a
        asl     a
        sta     $A5
        lda     $95
        asl     a
        asl     a
        asl     a
        sta     $A6
        lda     $8F
        asl     a
        asl     a
        asl     a
        clc
        adc     $A5
        bcc     L90A2
        lda     #$FF
L90A2:  sta     $A7
        lda     $91
        asl     a
        asl     a
        asl     a
        clc
        adc     $A6
        sta     $A8
        rts

L90AF:  lda     $A9
        beq     L90B6
        jmp     L9143

L90B6:  lda     pad1_held
        and     #$0F
        lsr     a
        bcc     L90D1
        pha
        lda     $A1
        clc
        adc     #$02
        bcs     L90C9
        cmp     $A7
        bcc     L90CE
L90C9:  lda     $A7
        sec
        sbc     #$01
L90CE:  sta     $A1
        pla
L90D1:  lsr     a
        bcc     L90E5
        pha
        lda     $A1
        sec
        sbc     #$02
        bcc     L90E0
        cmp     $A5
        bcs     L90E2
L90E0:  lda     $A5
L90E2:  sta     $A1
        pla
L90E5:  lsr     a
        bcc     L90FC
        pha
        lda     $A2
        clc
        adc     #$02
        bcs     L90F4
        cmp     $A8
        bcc     L90F9
L90F4:  lda     $A8
        sec
        sbc     #$01
L90F9:  sta     $A2
        pla
L90FC:  lsr     a
        bcc     L910E
        lda     $A2
        sec
        sbc     #$02
        bcc     L910A
        cmp     $A6
        bcs     L910C
L910A:  lda     $A6
L910C:  sta     $A2
L910E:  lda     pad1_held
        beq     L9117
        lda     #$FF
        sta     $0514
L9117:  lda     $0514
        bmi     L9122
        and     #$0F
        cmp     #$0A
        bcs     L9133
L9122:  lda     #$00
        sta     $4A
        sta     $49
        lda     $A1
        sta     $4B
        lda     $A2
        sta     $4C
        jsr     DrawMetaspriteFlip
L9133:  ldx     $0514
        bmi     L9142
        inx
        cpx     #$20
        bcc     L913F
        ldx     #$00
L913F:  stx     $0514
L9142:  rts

L9143:  lda     $8F
        asl     a
        asl     a
        asl     a
        eor     #$FF
        clc
        adc     #$01
        sta     tmp0
        lda     $91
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
        bcc     L9173
        pha
        lda     $A1
        clc
        adc     #$02
        bcs     L916E
        cmp     tmp0
        bcc     L9170
L916E:  lda     tmp0
L9170:  sta     $A1
        pla
L9173:  lsr     a
        bcc     L9183
        pha
        lda     $A1
        sec
        sbc     #$02
        bcs     L9180
        lda     #$00
L9180:  sta     $A1
        pla
L9183:  lsr     a
        bcc     L9197
        pha
        lda     $A2
        clc
        adc     #$02
        bcs     L9192
        cmp     tmp0+1
        bcc     L9194
L9192:  lda     tmp0+1
L9194:  sta     $A2
        pla
L9197:  lsr     a
        bcc     L91A7
        lda     $A2
        sec
        sbc     #$02
        cmp     #$28
        bcs     L91A5
        lda     #$28
L91A5:  sta     $A2
L91A7:  lda     #$00
        sta     $4A
        sta     $49
        lda     $A1
        sta     $4B
        lda     $A2
        sta     $4C
        jsr     DrawMetaspriteFlip
        lda     $8F
        sec
        sbc     #$01
        asl     a
        asl     a
        asl     a
        clc
        adc     $A1
        sta     tmp0
        lda     $91
        sec
        sbc     #$01
        asl     a
        asl     a
        asl     a
        clc
        adc     $A2
        sta     tmp0+1
        ldx     oam_used
        ldy     #$00
        lda     $A2
        sta     oam_buffer,x
        inx
        lda     L9246,y
        iny
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     $A1
        sta     oam_buffer,x
        inx
        lda     $A2
        sta     oam_buffer,x
        inx
        lda     L9246,y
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
        lda     L9246,y
        iny
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     $A1
        sta     oam_buffer,x
        inx
        lda     tmp0+1
        sta     oam_buffer,x
        inx
        lda     L9246,y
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

L9241:  lda     #$FF
        sta     $A9
        rts

L9246:  .byte   $E0,$E1,$E2,$E3
L924A:  lda     $A9
        bne     L924F
        rts

L924F:  jsr     HideAllSprites
        lda     $A1
        and     #$F8
        cmp     $A5
        bne     L9262
        lda     $A2
        and     #$F8
        cmp     $A6
        beq     L928C
L9262:  jsr     L94AC
        lda     $8A
        asl     a
        tax
        lda     $A1
        and     #$F8
        sta     $A1
        lsr     a
        lsr     a
        lsr     a
        sta     $0744,x
        sta     $93
        inx
        lda     $A2
        and     #$F8
        sta     $A2
        lsr     a
        lsr     a
        lsr     a
        sta     $0744,x
        sta     $95
        jsr     L943F
        jsr     L9088
L928C:  lda     #$00
        sta     $A9
        rts

L9291:  lda     $A1
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     $93
        sta     tmp0
        lda     $A2
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     $95
        sta     tmp0+1
        ldy     $8A
        ldx     L934B,y
        lda     L9351,y
        sta     tmp2
        lda     L9357,y
        sta     tmp2+1
        ldy     #$00
        sty     tmp4+1
L92B8:  lda     (tmp2),y
        clc
        adc     #$03
        sta     tmp4
        lda     tmp0
        cmp     (tmp2),y
        bcc     L92F4
        cmp     tmp4
        bcs     L92F4
        iny
        lda     (tmp2),y
        clc
        adc     #$03
        sta     tmp4
        lda     tmp0+1
        cmp     (tmp2),y
        bcc     L92F5
        cmp     tmp4
        bcs     L92F5
        ldx     $8A
        cpx     #$04
        beq     L9331
        pha
        jsr     PlaySfx01
        pla
        cpx     #$00
        beq     L92FD
        dex
        beq     L9304
        dex
        beq     L9326
        lda     tmp4+1
        sec
        rts

L92F4:  iny
L92F5:  iny
        inc     tmp4+1
        dex
        bne     L92B8
        clc
        rts

L92FD:  lda     tmp4+1
        sta     game_speed
        clc
        rts

L9304:  ldx     tmp4+1
        lda     $060A
        eor     L9345,x
        sta     $060A
        and     #$08
        bne     L9317
        lda     #$80
        bne     L931D
L9317:  ldy     city_class
        lda     L933F,y
L931D:  cmp     $07F6
        beq     L9324
        sta     music_request
L9324:  clc
        rts

L9326:  ldx     tmp4+1
        lda     $33
        eor     L9345,x
        sta     $33
        clc
        rts

L9331:  ldx     tmp4+1
        farcall $AF52, $F7, $F3
        lda     #$00
        sta     $89
        rts

L933F:  .byte   $08,$20,$41,$42,$44,$48
L9345:  .byte   $01,$02,$04,$08,$10,$20
L934B:  .byte   $04,$04,$06,$06,$04,$01
L9351:  .byte   $5D,$65,$6D,$79,$85,$8D
L9357:  .byte   $93,$93,$93,$93,$93,$93,$02,$04
        .byte   $08,$04,$02,$09,$08,$09,$02,$04
        .byte   $08,$04,$02,$0A,$08,$0A,$02,$04
        .byte   $06,$04,$0A,$04,$02,$09,$06,$09
        .byte   $0A,$09,$02,$04,$0A,$04,$02,$09
        .byte   $06,$04,$06,$09,$0A,$09,$03,$04
        .byte   $08,$04,$03,$09,$08,$09,$01,$01
L938F:  lda     $93
        asl     a
        asl     a
        asl     a
        sta     $AA
        lda     $95
        asl     a
        asl     a
        asl     a
        sta     $AB
        ldx     $8A
        beq     L93A8
        dex
        beq     L93C6
        dex
        beq     L93F5
        rts

L93A8:  ldx     game_speed
        lda     L9423,x
        clc
        adc     $AA
        sta     $4B
        lda     L9427,x
        clc
        adc     $AB
        sta     $4C
        lda     #$05
        sta     $4A
        lda     #$00
        sta     $49
        jmp     DrawMetaspriteFlip

L93C6:  lda     $060A
        ldx     #$00
L93CB:  lsr     a
        bcc     L93EF
        pha
        txa
        pha
        lda     L942B,x
        clc
        adc     $AA
        sta     $4B
        lda     L942F,x
        clc
        adc     $AB
        sta     $4C
        lda     #$05
        sta     $4A
        lda     #$00
        sta     $49
        jsr     DrawMetaspriteFlip
        pla
        tax
        pla
L93EF:  inx
        cpx     #$04
        bcc     L93CB
        rts

L93F5:  lda     $33
        ldx     #$00
L93F9:  lsr     a
        bcc     L941D
        pha
        txa
        pha
        lda     L9433,x
        clc
        adc     $AA
        sta     $4B
        lda     L9439,x
        clc
        adc     $AB
        sta     $4C
        lda     #$05
        sta     $4A
        lda     #$00
        sta     $49
        jsr     DrawMetaspriteFlip
        pla
        tax
        pla
L941D:  inx
        cpx     #$06
        bcc     L93F9
        rts

L9423:  .byte   $14,$44,$14,$44
L9427:  .byte   $18,$18,$40,$40
L942B:  .byte   $14,$44,$14,$44
L942F:  .byte   $18,$18,$48,$48
L9433:  .byte   $14,$34,$54,$14,$34,$54
L9439:  .byte   $18,$18,$18,$40,$40,$40
L943F:  lda     #$40
        sta     sfx_request
        jsr     MapBank02
L9446:  jsr     L9454
        jsr     WaitForNmi
        lda     $85
        bne     L9446
        jsr     RestoreBankA000
        rts

L9454:  lda     #$00
        sta     $87
        lda     $85
        bne     L9464
        lda     #$FF
        sta     $85
        lda     #$00
        sta     $8C
L9464:  jsr     QueuesBusy
        bcc     L946A
        rts

L946A:  ldx     $89
        jsr     L952E
        bcs     L94AB
        lda     $8D,x
        bne     L9490
        lda     $8C
        cmp     $91,x
        bcc     L9480
        lda     #$00
        sta     $85
        rts

L9480:  jsr     L954F
        jsr     L958F
        jsr     L96AB
        jsr     L96B0
        jsr     L9754
        rts

L9490:  lda     $8C
        cmp     $8F,x
        bcc     L949B
        lda     #$00
        sta     $85
        rts

L949B:  jsr     L954F
        jsr     L961A
        jsr     L96AB
        jsr     L9701
        jsr     L97A5
        rts

L94AB:  brk
L94AC:  lda     #$20
        sta     sfx_request
        jsr     MapBank02
L94B3:  jsr     L94C1
        jsr     WaitForNmi
        lda     $86
        bne     L94B3
        jsr     RestoreBankA000
        rts

L94C1:  ldx     $89
        lda     #$00
        sta     $87
        lda     $86
        bne     L94DC
        lda     #$FF
        sta     $86
        lda     $91,x
        ldy     $8D,x
        beq     L94D7
        lda     $8F,x
L94D7:  sec
        sbc     #$01
        sta     $8C
L94DC:  jsr     QueuesBusy
        bcc     L94E2
        rts

L94E2:  lda     $8D,x
        bne     L94F8
        jsr     L958F
        jsr     L97F8
        jsr     L98BC
        dec     $8C
        bpl     L94F7
        lda     #$00
        sta     $86
L94F7:  rts

L94F8:  jsr     L961A
        jsr     L9859
        jsr     L991D
        dec     $8C
        bpl     L9509
        lda     #$00
        sta     $86
L9509:  rts

; Maps bank $02 at $A000, keeping the old bank in $84
MapBank02:
        lda     #$FF
        sta     bankswitch_lock
        lda     bank_A000
        sta     $84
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
        lda     $84
        sta     bank_A000
        sta     MMC5_PRG_BANK_A000
        lda     #$00
        sta     bankswitch_lock
        rts

L952E:  ldy     $8A,x
        lda     $A867,y
        sta     $8F,x
        cmp     #$11
        bcs     L954D
        lda     $A87A,y
        sta     $91,x
        cmp     #$11
        bcs     L954D
        lda     $A88D,y
        sta     $8D,x
        lda     $A8A0,y
        sta     $97,x
        rts

L954D:  sec
        rts

L954F:  ldy     $8A,x
        lda     $A8B3,y
        sta     tmp0
        lda     $A8C6,y
        sta     tmp0+1
        lda     $A8D9,y
        sta     tmp2
        lda     $A8EC,y
        sta     tmp2+1
        lda     $97,x
        sta     tmp4
        ldy     $8C
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        tay
        txa
        pha
        ldx     #$00
L957C:  lda     (tmp0),y
        sta     $0700,x
        lda     (tmp2),y
        iny
        sta     $0720,x
        inx
        dec     tmp4
        bne     L957C
        pla
        tax
        rts

L958F:  lda     $012D
        beq     L9597
        jmp     L95F0

L9597:  lda     $3D
        lsr     a
        clc
        adc     $93,x
        cmp     #$20
        bcc     L95A3
        sbc     #$20
L95A3:  sta     tmp0
        lda     $3E
        lsr     a
        sec
        sbc     #$07
        bcs     L95AF
        adc     #$1E
L95AF:  clc
        adc     $95,x
        adc     $8C
        cmp     #$1E
        bcc     L95BA
        sbc     #$1E
L95BA:  ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     $99
        sty     $9A
        and     #$1F
        sta     tmp0
        adc     $97,x
        cmp     #$20
        bcc     L95E7
        lda     #$20
        sbc     tmp0
        sta     $9D
        lda     $97,x
        sec
        sbc     $9D
        sta     $9E
        rts

L95E7:  lda     $97,x
        sta     $9D
        lda     #$00
        sta     $9E
        rts

L95F0:  lda     $93,x
        sta     tmp0
        lda     $95,x
        clc
        adc     $8C
        ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     $99
        tya
        ora     #$04
        sta     $9A
        lda     $97,x
        sta     $9D
        lda     #$00
        sta     $9E
        rts

L961A:  lda     $012D
        beq     L9622
        jmp     L9681

L9622:  lda     $3D
        lsr     a
        clc
        adc     $93,x
        cmp     #$20
        bcc     L962E
        sbc     #$20
L962E:  clc
        adc     $8C
        cmp     #$20
        bcc     L9637
        sbc     #$20
L9637:  sta     tmp0
        lda     $3E
        lsr     a
        sec
        sbc     #$07
        bcs     L9643
        adc     #$1E
L9643:  clc
        adc     $95,x
        cmp     #$1E
        bcc     L964C
        sbc     #$1E
L964C:  pha
        ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     $99
        sty     $9A
        pla
        sta     tmp0
        lda     #$1E
        sec
        sbc     tmp0
        cmp     $97,x
        bcs     L9678
        sta     $9D
        lda     $97,x
        sec
        sbc     $9D
        sta     $9E
        rts

L9678:  lda     $97,x
        sta     $9D
        lda     #$00
        sta     $9E
        rts

L9681:  lda     $93,x
        clc
        adc     $8C
        sta     tmp0
        lda     $95,x
        ldy     #$20
        sty     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldy     MMC5_MUL_B
        clc
        adc     tmp0
        sta     $99
        tya
        ora     #$04
        sta     $9A
        lda     $97,x
        sta     $9D
        lda     #$00
        sta     $9E
        rts

L96AB:  lda     #$FF
        sta     $87
        rts

L96B0:  ldy     ppu_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ppu_queue,y
        iny
        lda     $9A
        ora     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        sta     ppu_queue,y
        iny
L96D0:  lda     $0700,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp0
        bne     L96D0
        lda     tmp0+1
        beq     L96FE
        sta     tmp0
        lda     $99
        and     #$E0
        sta     ppu_queue,y
        iny
        lda     $9A
        ora     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        sta     ppu_queue,y
        iny
        lda     #$00
        sta     tmp0+1
        beq     L96D0
L96FE:  sty     ppu_queue_write
        rts

L9701:  ldy     ppu_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ppu_queue,y
        iny
        lda     $9A
        ora     #$20
        sta     ppu_queue,y
        iny
        lda     tmp0
        ora     #$80
        sta     ppu_queue,y
        iny
L9723:  lda     $0700,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp0
        bne     L9723
        lda     tmp0+1
        beq     L9751
        sta     tmp0
        lda     $99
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
        beq     L9723
L9751:  sty     ppu_queue_write
        rts

L9754:  ldy     ram_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ram_queue,y
        iny
        lda     $9A
        ora     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        sta     ram_queue,y
        iny
L9774:  lda     $0720,x
        inx
        sta     ram_queue,y
        iny
        dec     tmp0
        bne     L9774
        lda     tmp0+1
        beq     L97A2
        sta     tmp0
        lda     $99
        and     #$E0
        sta     ram_queue,y
        iny
        lda     $9A
        ora     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        sta     ram_queue,y
        iny
        lda     #$00
        sta     tmp0+1
        beq     L9774
L97A2:  sty     ram_queue_write
        rts

L97A5:  ldy     ram_queue_write
        ldx     #$00
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ram_queue,y
        iny
        lda     $9A
        ora     #$5C
        sta     ram_queue,y
        iny
        lda     tmp0
        ora     #$80
        sta     ram_queue,y
        iny
L97C7:  lda     $0720,x
        inx
        sta     ram_queue,y
        iny
        dec     tmp0
        bne     L97C7
        lda     tmp0+1
        beq     L97F5
        sta     tmp0
        lda     $99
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
        beq     L97C7
L97F5:  sty     ram_queue_write
        rts

L97F8:  ldx     ppu_queue_write
        lda     $8C
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ppu_queue,x
        inx
        lda     $9A
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        sta     ppu_queue,x
        inx
L981D:  lda     $89
        beq     L9827
        lda     $7D40,y
        jmp     L982A

L9827:  lda     $7C40,y
L982A:  iny
        sta     ppu_queue,x
        inx
        dec     tmp0
        bne     L981D
        lda     tmp0+1
        beq     L9856
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     $99
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     $9A
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        sta     ppu_queue,x
        inx
        jmp     L981D

L9856:  stx     ppu_queue_write
        rts

L9859:  ldx     ppu_queue_write
        lda     $8C
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ppu_queue,x
        inx
        lda     $9A
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp0
        ora     #$80
        sta     ppu_queue,x
        inx
L9880:  lda     $89
        beq     L988A
        lda     $7D40,y
        jmp     L988D

L988A:  lda     $7C40,y
L988D:  iny
        sta     ppu_queue,x
        inx
        dec     tmp0
        bne     L9880
        lda     tmp0+1
        beq     L98B9
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     $99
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
        jmp     L9880

L98B9:  stx     ppu_queue_write
        rts

L98BC:  ldx     ram_queue_write
        lda     $8C
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ram_queue,x
        inx
        lda     $9A
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        sta     ram_queue,x
        inx
L98E1:  lda     $89
        beq     L98EB
        lda     $7F20,y
        jmp     L98EE

L98EB:  lda     $7E20,y
L98EE:  iny
        sta     ram_queue,x
        inx
        dec     tmp0
        bne     L98E1
        lda     tmp0+1
        beq     L991A
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     $99
        and     #$E0
        sta     ram_queue,x
        inx
        lda     $9A
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        sta     ram_queue,x
        inx
        jmp     L98E1

L991A:  stx     ram_queue_write
        rts

L991D:  ldx     ram_queue_write
        lda     $8C
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     $9D
        sta     tmp0
        lda     $9E
        sta     tmp0+1
        lda     $99
        sta     ram_queue,x
        inx
        lda     $9A
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0
        ora     #$80
        sta     ram_queue,x
        inx
L9944:  lda     $89
        beq     L994E
        lda     $7F20,y
        jmp     L9951

L994E:  lda     $7E20,y
L9951:  iny
        sta     ram_queue,x
        inx
        dec     tmp0
        bne     L9944
        lda     tmp0+1
        beq     L997D
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        lda     $99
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
        jmp     L9944

L997D:  stx     ram_queue_write
        rts

; Reads the three scaled demand values at $0502-$0504 (see bank $0A)
DrawDemandMeter:
        ldx     #$00
        jsr     L9992
        jsr     L999D
        jsr     L99A8
        jsr     L9A42
        jsr     L9AB4
        rts

L9992:  lda     $0502
        ldy     #$80
        sty     tmp0+1
        ldy     #$80
        bne     L99B1
L999D:  lda     $0503
        ldy     #$80
        sty     tmp0+1
        ldy     #$81
        bne     L99B1
L99A8:  lda     $0504
        ldy     #$00
        sty     tmp0+1
        ldy     #$82
L99B1:  sty     tmp0
        and     #$FF
        bmi     L99F9
        pha
        sec
        sbc     #$08
        bcs     L99BF
        lda     #$00
L99BF:  tay
        lda     $B740,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        pla
        cmp     #$09
        bcc     L99D1
        lda     #$08
L99D1:  tay
        lda     $B746,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        lda     tmp0
        sta     $0700,x
        inx
        ldy     #$00
        lda     $B74F,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        lda     $B758,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        rts

L99F9:  eor     #$FF
        clc
        adc     #$01
        pha
        pha
        ldy     #$00
        lda     $B740,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        lda     $B746,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        lda     tmp0
        sta     $0700,x
        inx
        pla
        sec
        sbc     #$08
        bcs     L9A24
        lda     #$00
L9A24:  tay
        lda     $B758,y
        clc
        adc     tmp0+1
        sta     $0701,x
        pla
        cmp     #$09
        bcc     L9A35
        lda     #$08
L9A35:  tay
        lda     $B74F,y
        clc
        adc     tmp0+1
        sta     $0700,x
        inx
        inx
        rts

L9A42:  lda     $3E
        lsr     a
        clc
        adc     #$0F
        cmp     #$1E
        bcc     L9A4E
        sbc     #$1E
L9A4E:  sta     tmp0+1
        clc
        adc     #$04
        cmp     #$1E
        bcc     L9A64
        sbc     #$1D
        sta     tmp2+1
        lda     #$05
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     L9A6C
L9A64:  lda     #$05
        sta     tmp2
        lda     #$00
        sta     tmp2+1
L9A6C:  lda     $3D
        lsr     a
        clc
        adc     #$02
        cmp     #$20
        bcc     L9A78
        sbc     #$20
L9A78:  sta     tmp0
        clc
        adc     #$02
        cmp     #$20
        bcc     L9A8E
        sbc     #$1F
        sta     tmp4+1
        lda     #$03
        sec
        sbc     tmp4+1
        sta     tmp4
        bne     L9A96
L9A8E:  lda     #$03
        sta     tmp4
        lda     #$00
        sta     tmp4+1
L9A96:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     L9AAC
        inx
L9AAC:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

L9AB4:  ldx     #$00
        ldy     ppu_queue_write
L9AB8:  lda     tmp2+1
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
L9AD2:  lda     $0700,x
        inx
        sta     ppu_queue,y
        iny
        dec     tmp6
        bne     L9AD2
        lda     tmp6+1
        beq     L9B01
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
        jmp     L9AD2

L9B01:  dec     tmp4
        beq     L9B0A
        inc     tmp0
        jmp     L9AB8

L9B0A:  lda     tmp4+1
        beq     L9B1D
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp0
        and     #$E0
        sta     tmp0
        jmp     L9AB8

L9B1D:  sty     ppu_queue_write
        rts

L9B20:  lda     $AC
        beq     L9B5D
        jsr     QueuesBusy
        bcs     L9B5D
        lda     $AD
        sta     tmp4
        lda     $AE
        sta     tmp4+1
        lda     $AF
        sta     tmp6
        lda     $B0
        sta     tmp6+1
        lda     #$0D
        sta     tmp2+1
L9B3D:  jsr     L9B5E
        bcc     L9B48
        jsr     L9B9C
        jmp     L9B55

L9B48:  and     #$FF
        bpl     L9B52
        jsr     L9B86
        jmp     L9B55

L9B52:  jsr     L9B70
L9B55:  dec     tmp2+1
        bpl     L9B3D
        lda     #$00
        sta     $AC
L9B5D:  rts

L9B5E:  lsr     tmp6+1
        ror     tmp6
        ror     tmp4+1
        ror     tmp4
        ror     a
        lsr     tmp6+1
        ror     tmp6
        ror     tmp4+1
        ror     tmp4
        rts

L9B70:  lda     tmp2+1
        jsr     L9BB2
        lda     tmp2+1
        jsr     L9C04
        lda     #$98
        sta     $B2
        lda     #$B6
        sta     $B3
        jsr     L9C08
        rts

L9B86:  lda     tmp2+1
        jsr     L9BB2
        lda     tmp2+1
        jsr     L9C04
        lda     #$D0
        sta     $B2
        lda     #$B6
        sta     $B3
        jsr     L9C08
        rts

L9B9C:  lda     tmp2+1
        jsr     L9BB2
        lda     tmp2+1
        jsr     L9C04
        lda     #$08
        sta     $B2
        lda     #$B7
        sta     $B3
        jsr     L9C08
        rts

L9BB2:  ldy     #$00
        pha
        and     #$FE
        sta     tmp0
        lda     $3E
        lsr     a
        sec
        adc     tmp0
        cmp     #$1E
        bcc     L9BC6
        sec
        sbc     #$1E
L9BC6:  ldx     #$20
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
        lda     $3D
        lsr     a
        clc
        adc     tmp2
        and     #$1F
        cmp     #$1F
        bne     L9BEC
        iny
        iny
L9BEC:  clc
        adc     tmp0+1
        sta     $B4
        txa
        ora     #$5C
        sta     $B5
        cmp     #$5F
        bne     L9C01
        lda     $B4
        cmp     #$A0
        bcc     L9C01
        iny
L9C01:  sty     $B6
        rts

L9C04:  asl     a
        asl     a
        tay
        rts

L9C08:  ldx     ram_queue_write
        lda     $B4
        sta     ram_queue,x
        inx
        lda     $B5
        sta     ram_queue,x
        inx
        lda     $B6
        and     #$02
        bne     L9C58
        lda     #$02
        sta     ram_queue,x
        inx
        jsr     L9CC5
        lda     $B6
        lsr     a
        bcs     L9C3E
        lda     $B4
        clc
        adc     #$20
        sta     ram_queue,x
        inx
        lda     $B5
        adc     #$00
        sta     ram_queue,x
        inx
        jmp     L9C4C

L9C3E:  lda     $B4
        and     #$1F
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
L9C4C:  lda     #$02
        sta     ram_queue,x
        inx
        jsr     L9CC5
        stx     ram_queue_write
        rts

L9C58:  lda     #$01
        sta     ram_queue,x
        inx
        jsr     L9CCC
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
        jsr     L9CCC
        lda     $B6
        lsr     a
        bcs     L9C8C
        lda     $B4
        clc
        adc     #$20
        sta     $B4
        lda     $B5
        adc     #$00
        sta     $B5
        bne     L9C96
L9C8C:  lda     $B4
        and     #$1F
        sta     $B4
        lda     #$5C
        sta     $B5
L9C96:  lda     $B4
        sta     ram_queue,x
        inx
        lda     $B5
        sta     ram_queue,x
        inx
        lda     #$01
        sta     ram_queue,x
        inx
        jsr     L9CCC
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
        jsr     L9CCC
        stx     ram_queue_write
        rts

L9CC5:  lda     ($B2),y
        iny
        sta     ram_queue,x
        inx
L9CCC:  lda     ($B2),y
        iny
        sta     ram_queue,x
        inx
        rts

L9CD4:  jsr     QueuesBusy
        bcs     L9D0A
        lda     $53
        beq     L9D0A
        jsr     L9D20
        lda     ppu_queue_write
        sta     $62
        lda     ram_queue_write
        sta     $63
L9CE8:  jsr     L9D82
        jsr     L9DE8
        sec
L9CEF:  jsr     L9E6E
        jsr     L9E15
        jsr     L9E2A
        bcc     L9CEF
        jsr     L9F16
        bcc     L9CE8
        jsr     L9F22
        lda     $62
        sta     ppu_queue_write
        lda     $63
        sta     ram_queue_write
L9D0A:  rts

; lda
UnusedClear53:
        lda     #$00
        sta     $53
        rts

; Carry set if the PPU queue or the RAM queue still holds data
QueuesBusy:
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     L9D1E
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     L9D1E
        clc
        rts

L9D1E:  sec
        rts

L9D20:  lda     $56
        bpl     L9D26
        lda     #$00
L9D26:  cmp     $52
        bcs     L9D2C
        lda     $52
L9D2C:  sta     $56
        sec
        sbc     $52
        sta     $59
        lda     $57
        sec
        sbc     $52
        cmp     #$15
        bcc     L9D43
        lda     #$14
        clc
        adc     $52
        sta     $57
L9D43:  lda     $54
        bpl     L9D49
        lda     #$00
L9D49:  cmp     $51
        bcs     L9D4F
        lda     $51
L9D4F:  sta     $54
        sec
        sbc     $51
        clc
        adc     #$07
        sta     $58
        lda     $55
        sec
        sbc     $51
        cmp     #$19
        bcc     L9D69
        lda     #$18
        clc
        adc     $51
        sta     $55
L9D69:  ldx     #$00
        lda     $57
        sec
        sbc     $56
        adc     #$00
        cmp     #$02
        bcc     L9D7A
        lda     #$01
        ldx     #$FF
L9D7A:  sta     $64
        stx     $65
        clc
        rts

; sec / rts. Nothing refers to it
UnusedSecRts:
        sec
        rts

L9D82:  lda     $3E
        lsr     a
        clc
        adc     $59
        cmp     #$1E
        bcc     L9D8E
        sbc     #$1E
L9D8E:  ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp0
        lda     $3D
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
        lda     $55
        sec
        sbc     $54
        clc
        adc     #$01
        cmp     tmp0
        beq     L9DD9
        bcc     L9DD9
        sbc     tmp0
        sta     $6B
        lda     tmp0
        sta     $6A
        jmp     L9DDF

L9DD9:  sta     $6A
        lda     #$00
        sta     $6B
L9DDF:  lda     $54
        sta     $5A
        lda     $56
        sta     $5B
        rts

L9DE8:  ldx     $62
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

L9E15:  ldx     $62
        lda     $6C
        sta     ppu_queue,x
        inx
        stx     $62
        ldx     $63
        lda     $6D
        sta     ram_queue,x
        inx
        stx     $63
        rts

L9E2A:  inc     $5A
        dec     $6A
        bne     L9E6A
        lda     $6B
        beq     L9E6C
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
L9E6A:  clc
        rts

L9E6C:  sec
        rts

L9E6E:  lda     $6F
        beq     L9E7C
        bcs     L9E7C
        lda     $5A
        cmp     #$4C
        bcs     L9E86
        bcc     L9EAF
L9E7C:  lda     $5A
        cmp     #$4C
        bcs     L9E86
        ora     $5B
        bpl     L9E93
L9E86:  lda     #$00
        sta     $6F
        lda     #$DF
        sta     $6C
        lda     #$01
        sta     $6D
        rts

L9E93:  lda     $5B
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $5A
        sta     $6E
        txa
        adc     #$60
        sta     $6F
        bne     L9EB5
L9EAF:  inc     $6E
        bne     L9EB5
        inc     $6F
L9EB5:  ldx     #$00
        ldy     #$00
        lda     ($6E),y
        bpl     L9EC4
        cmp     #$90
        bcs     L9ED3
        jsr     L9EDD
L9EC4:  ldy     #$01
        sty     $0533
        stx     $0534
        jsr     LABF7
        bcc     L9ED6
        bcs     L9ED9
L9ED3:  jsr     LAFCF
L9ED6:  jsr     L9EFB
L9ED9:  jsr     LB04E
        rts

L9EDD:  and     #$0F
        tax
        lda     L9EEC,x
        tay
        dec     $6F
        lda     ($6E),y
        inc     $6F
        inx
        rts

L9EEC:  .byte   $B4,$B3,$FF,$68,$67,$66,$B2,$FE
        .byte   $1C,$1B,$1A,$19,$65,$B1,$FD
L9EFB:  stx     tmp2
        tax
        lda     $B884,x
        sta     tmp0
        lda     $B983,x
        sta     tmp0+1
        lda     tmp2
        asl     a
        tay
        lda     (tmp0),y
        sta     $6D
        iny
        lda     (tmp0),y
        sta     $6C
        rts

L9F16:  inc     $56
        inc     $59
        dec     $64
        beq     L9F20
        clc
        rts

L9F20:  sec
        rts

L9F22:  lda     $65
        bne     L9F29
        jsr     LA11A
L9F29:  rts

L9F2A:  lda     $060A
        and     #$04
        bne     L9F32
        rts

L9F32:  lda     $0634
        beq     L9F7B
        lda     $0635
        bne     L9F7B
        lda     $0636
        sec
        sbc     #$0C
        bcs     L9F48
        lda     #$00
        beq     L9F4E
L9F48:  cmp     #$35
        bcc     L9F4E
        lda     #$35
L9F4E:  sta     $51
        sta     $54
        clc
        adc     #$18
        sta     $55
        lda     $0637
        sec
        sbc     #$0A
        bcs     L9F63
        lda     #$00
        beq     L9F69
L9F63:  cmp     #$37
        bcc     L9F69
        lda     #$37
L9F69:  sta     $52
        sta     $56
        clc
        adc     #$14
        sta     $57
        lda     #$1E
        sta     $0635
        lda     #$FF
        sta     $53
L9F7B:  rts

L9F7C:  lda     start_type
        cmp     #$03
        bne     L9F8D
        lda     #$19
        sta     $51
        lda     #$1B
        sta     $52
        bne     L9F93
L9F8D:  lda     #$00
        sta     $51
        sta     $52
L9F93:  jsr     LB33C
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     $012D
        sta     $40
        sta     banner_number
        sta     $050B
        sta     $050C
        sta     $054A
        sta     $054B
        sta     $0102
        lda     #$18
        sta     $BA
        sta     $0548
        lda     #$48
        sta     $BB
        sta     $0549
        lda     #$01
        sta     $C0
        jsr     LBF1F
        jsr     L9FD0
        jsr     FadeIn
        jsr     LBF0E
        rts

L9FD0:  ldx     sim_month
        lda     L9FE2,x
        sta     $050C
        jsr     LoadPalette
        lda     #$02
        sta     $050A
        rts

L9FE2:  .byte   $0E,$0E,$00,$00,$00,$0C,$0C,$0C
        .byte   $0D,$0D,$0D,$0E,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF
