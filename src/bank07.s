; PRG bank $07 (8 KiB). Window and sprite helpers, far-called mostly from bank $09.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Bank07Start, TitleScreen, Bank07Leftover

; Addresses in other banks
LB040 = $B040

; Labels other banks may use (they are auto-imported there).

.segment "BANK07"

Bank07Start:
        jsr     L800A
        jsr     L801A
        jsr     L8070
        rts

L800A:  ldx     $05B4
        dex
        stx     $051A
        lda     #$B5
        sta     $DA
        lda     #$05
        sta     $DB
        rts

L801A:  lda     $3E
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     L8026
        sbc     #$1E
L8026:  sta     tmp0+1
        lda     $3D
        lsr     a
        clc
        adc     #$02
        cmp     #$20
        bcc     L8034
        sbc     #$20
L8034:  sta     tmp0
        clc
        adc     #$09
        cmp     #$20
        bcc     L804A
        sbc     #$1F
        sta     tmp2+1
        lda     #$0A
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     L8052
L804A:  lda     #$0A
        sta     tmp2
        lda     #$00
        sta     tmp2+1
L8052:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     L8068
        inx
L8068:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

L8070:  ldx     ppu_queue_write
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
L8086:  lda     $051A
        bne     L808F
        lda     #$20
        bne     L8095
L808F:  lda     ($DA),y
        dec     $051A
        iny
L8095:  sta     ppu_queue,x
        inx
        dec     tmp2
        bne     L8086
        lda     tmp2+1
        beq     L80BE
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
        jmp     L8086

L80BE:  stx     ppu_queue_write
        rts

L80C1:  lda     #$00
        sta     tmp0
        sta     tmp0+1
        sta     tmp2
        sta     tmp2+1
        tax
L80CC:  jsr     L813E
        php
        rol     tmp0
        rol     tmp0+1
        rol     tmp2
        rol     tmp2+1
        plp
        bcc     L80DE
        clc
        bcc     L80E6
L80DE:  cpx     $B1
        bne     L80E5
        sec
        bcs     L80E6
L80E5:  clc
L80E6:  rol     tmp0
        rol     tmp0+1
        rol     tmp2
        rol     tmp2+1
        inx
        cpx     #$0E
        bcc     L80CC
        lda     $0616
        ora     $0617
        ora     $0618
        ora     $0619
        beq     L810A
        lda     tmp0
        and     #$FD
        sta     tmp0
        jmp     L8110

L810A:  lda     tmp0
        ora     #$02
        sta     tmp0
L8110:  lda     tmp0
        cmp     $AD
        bne     L8129
        lda     tmp0+1
        cmp     $AE
        bne     L8129
        lda     tmp2
        cmp     $AF
        bne     L8129
        lda     tmp2+1
        cmp     $B0
        bne     L8129
        rts

L8129:  lda     tmp0
        sta     $AD
        lda     tmp0+1
        sta     $AE
        lda     tmp2
        sta     $AF
        lda     tmp2+1
        sta     $B0
        lda     #$FF
        sta     $AC
        rts

L813E:  lda     funds+2
        bne     L815D
        txa
        pha
        asl     a
        tax
        lda     L8164,x
        cmp     funds+1
        bcc     L815B
        bne     L815F
        lda     L8163,x
        cmp     funds
        bcc     L815B
        bne     L815F
L815B:  pla
        tax
L815D:  clc
        rts

L815F:  pla
        tax
        sec
        rts

L8163:  .byte   $01
L8164:  .byte   $00,$0A,$00,$05,$00,$14,$00,$0A
        .byte   $00,$64,$00,$64,$00,$64,$00,$F4
        .byte   $01,$F4,$01,$B8,$0B,$B8,$0B,$88
        .byte   $13,$00,$00,$88,$13,$10,$27
L8183:  lda     $C7
        cmp     #$90
        beq     L81BA
        cmp     #$BD
        beq     L81C5
        cmp     #$FE
        bne     L8194
        sec
        bcs     L81C5
L8194:  lda     $060A
        lsr     a
        bcc     L81C8
        lda     $C7
        cmp     #$B2
        bcc     L81C8
        cmp     #$B5
        bcc     L81B4
        cmp     #$BE
        bcc     L81C8
        cmp     #$E0
        bcc     L81B4
        cmp     #$E7
        bcc     L81C8
        cmp     #$EB
        bcs     L81C8
L81B4:  inc     $34
        bne     L81BA
        inc     $35
L81BA:  jsr     L8461
        bcs     L81C4
        lda     #$FF
        sta     $CA
        clc
L81C4:  rts

L81C5:  jmp     L824B

L81C8:  lda     $B7
        cmp     #$01
        bne     L81D1
        jmp     L81DB

L81D1:  cmp     #$03
        bne     L81D8
        jmp     L8200

L81D8:  jmp     L8225

L81DB:  lda     $C7
        cmp     #$9C
        bne     L81E5
        lda     #$B8
        bne     L8245
L81E5:  cmp     #$9D
        bne     L81ED
        lda     #$B7
        bne     L8245
L81ED:  cmp     #$A7
        bne     L81F5
        lda     #$B9
        bne     L8245
L81F5:  cmp     #$A8
        beq     L81FC
        jmp     L8283

L81FC:  lda     #$BA
        bne     L8245
L8200:  lda     $C7
        cmp     #$91
        bne     L820A
        lda     #$B7
        bne     L8245
L820A:  cmp     #$92
        bne     L8212
        lda     #$B8
        bne     L8245
L8212:  cmp     #$A7
        bne     L821A
        lda     #$BB
        bne     L8245
L821A:  cmp     #$A8
        beq     L8221
        jmp     L8283

L8221:  lda     #$BC
        bne     L8245
L8225:  lda     $C7
        cmp     #$91
        bne     L822F
        lda     #$BA
        bne     L8245
L822F:  cmp     #$92
        bne     L8237
        lda     #$B9
        bne     L8245
L8237:  cmp     #$9C
        bne     L823F
        lda     #$BC
        bne     L8245
L823F:  cmp     #$9D
        bne     L8283
        lda     #$BB
L8245:  sta     $CA
        jsr     L8461
        rts

L824B:  dec     $C2
        ldy     #$B4
        lda     ($C1),y
        pha
        ldy     #$FF
        lda     ($C1),y
        tax
        inc     $C2
        ldy     #$4C
        lda     ($C1),y
        pha
        txa
        pha
        ldy     #$01
        lda     ($C1),y
        pha
        lda     $B7
        cmp     #$01
        bne     L8285
        pla
        jsr     L830D
        bcs     L82BD
        pla
        jsr     L830D
        bcs     L82BE
        pla
        jsr     L8329
        bcs     L82D2
        pla
        jsr     L8329
        bcs     L82D3
L8283:  sec
        rts

L8285:  cmp     #$03
        bne     L82A3
        pla
        jsr     L8343
        bcs     L82E5
        pla
        jsr     L8343
        bcs     L82E6
        pla
        jsr     L835B
        bcs     L82F0
        pla
        jsr     L835B
        bcs     L82F1
        bcc     L8283
L82A3:  pla
        jsr     L8371
        bcs     L82F9
        pla
        jsr     L8371
        bcs     L82FA
        pla
        jsr     L838D
        bcs     L8304
        pla
        jsr     L838D
        bcs     L8305
        bcc     L8283
L82BD:  pla
L82BE:  pla
        pla
        lda     $C7
        cmp     #$FE
        bne     L82CA
        lda     #$EB
        bne     L82CC
L82CA:  lda     #$E0
L82CC:  sta     $CA
        jsr     L8461
        rts

L82D2:  pla
L82D3:  lda     $C7
        cmp     #$FE
        bne     L82DD
        lda     #$EC
        bne     L82DF
L82DD:  lda     #$E1
L82DF:  sta     $CA
        jsr     L8461
        rts

L82E5:  pla
L82E6:  pla
        pla
        lda     #$E2
        sta     $CA
        jsr     L8461
        rts

L82F0:  pla
L82F1:  lda     #$E3
        sta     $CA
        jsr     L8461
        rts

L82F9:  pla
L82FA:  pla
        pla
        lda     #$E4
        sta     $CA
        jsr     L8461
        rts

L8304:  pla
L8305:  lda     #$E5
        sta     $CA
        jsr     L8461
        rts

L830D:  cmp     #$91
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

L8329:  cmp     #$91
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
L8343:  cmp     #$9C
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

L835B:  cmp     #$9C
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
L8371:  cmp     #$90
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

L838D:  cmp     #$90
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
L83A7:  lda     #$FF
        sta     $CA
        lda     $060A
        and     #$10
        beq     L83B4
        clc
        rts

L83B4:  ldy     #$00
L83B6:  sty     tmp0
        lda     ($C5),y
        cmp     #$80
        beq     L83CA
        tay
        lda     ($C1),y
        jsr     L83D0
        ldy     tmp0
        iny
        bcc     L83B6
L83C9:  rts

L83CA:  jsr     L8461
        bcs     L83C9
        rts

L83D0:  pha
        lda     $B7
        cmp     #$0D
        bne     L83E1
        ldy     $0527
        lda     $0616,y
        cmp     #$05
        beq     L8441
L83E1:  pla
        cmp     #$90
        bcc     L843F
        cmp     #$90
        beq     L842C
        pha
        lda     $060A
        lsr     a
        bcc     L843E
        lda     $B7
        cmp     #$0D
        bne     L8401
        ldy     $0527
        lda     $0616,y
        cmp     #$0E
        beq     L8453
L8401:  pla
L8402:  ldy     $B7
        cpy     #$04
        beq     L8410
        cmp     #$A7
        bcc     L843F
        cmp     #$B2
        bcc     L8436
L8410:  cmp     #$B4
        bcc     L842E
        beq     L8426
        cmp     #$BE
        bcc     L843F
        cmp     #$E0
        bcc     L8426
        cmp     #$E7
        bcc     L843F
        cmp     #$EB
        bcs     L843F
L8426:  inc     $34
        bne     L842C
        inc     $35
L842C:  clc
        rts

L842E:  lda     $B7
        cmp     #$04
        bne     L8426
        beq     L843F
L8436:  lda     $B7
        cmp     #$02
        bne     L8426
        beq     L843F
L843E:  pla
L843F:  sec
        rts

L8441:  pla
        cmp     #$BD
        bcc     L8450
        cmp     #$CE
        bcc     L844E
        cmp     #$FE
        bne     L8450
L844E:  clc
        rts

L8450:  jmp     L8402

L8453:  pla
        cmp     #$9C
        bcc     L845E
        cmp     #$A7
        bcs     L845E
        clc
        rts

L845E:  jmp     L8402

L8461:  lda     $060A
        and     #$10
        bne     L8483
        sec
        lda     funds
        sbc     $34
        sta     funds
        lda     funds+1
        sbc     $35
        sta     funds+1
        lda     funds+2
        sbc     #$00
        sta     funds+2
        bcc     L8485
L8483:  clc
        rts

L8485:  lda     funds
        adc     $34
        sta     funds
        lda     funds+1
        adc     $35
        sta     funds+1
        lda     funds+2
        adc     #$00
        sta     funds+2
        sec
        rts

; Run once by RunModeStep (bank $0F) while $0583 is 0: draws the packed screen at $8679, starts song 1, waits for A or Start on controller 1. A+B+Up+Left held on controller 2 calls EraseSaveAndReset
TitleScreen:
        lda     $0142
        cmp     #$02
        beq     L8514
        inc     $0118
        dec     bankswitch_lock
        lda     #$FF
        sta     $0106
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
        stx     $0142
        stx     start_type
        inx
        stx     music_request
        ldx     #$03
        stx     $40
        lda     #$07
        sta     $050C
        lda     #$03
        sta     $050A
        jsr     WaitForNmi
        lda     #$83
        jsr     LoadPalette
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     $0100
        lda     #$03
        sta     MMC5_CHR_BANK3
        sta     $05B3
        lda     #$90
        sta     ppuctrl_shadow
        lda     ppumask_shadow
        and     #$FC
        sta     ppumask_shadow
        inc     bankswitch_lock
        jsr     RenderingOn
        jsr     FadeIn
L8514:  jsr     WaitForNmi
        lda     pad2_held
        and     #$CA
        cmp     #$CA
        bne     L8526
        farcall EraseSaveAndReset, $00, $F3
L8526:  jsr     L8540
        bit     $0142
        bmi     L8534
        jsr     HideUnusedSprites
        jmp     L8514

L8534:  jsr     L9603
        jsr     HideAllSprites
        lda     #$00
        sta     MMC5_NT_MAPPING
        rts

L8540:  lda     $0142
        jsr     JumpTableBigEndian
        .byte   $85,$4E,$85,$52,$85,$5F,$85,$DD
L854E:  inc     $0142
        rts

L8552:  lda     pad1_pressed
        and     #$90
        beq     L855E
        inc     $0142
        jmp     FadeOut

L855E:  rts

L855F:  inc     $0142
        dec     bankswitch_lock
        lda     #$01
        sta     $0106
        jsr     RenderingOff
        jsr     HideAllSprites
        lda     #$08
        sta     MMC5_NT_MAPPING
        sta     $0100
        lda     #$03
        sta     MMC5_CHR_BANK3
        sta     $05B3
        ldx     #$8F
        ldy     #$86
        lda     $05A8
        bne     L858C
        ldx     #$84
        ldy     #$86
L858C:  jsr     UnpackToVram
        lda     $05A8
        bne     L859E
        lda     start_type
        bne     L859E
        ldx     #$03
        stx     start_type
L859E:  jsr     L863F
        ldx     #$03
        stx     $40
        ldx     #$05
        stx     $050B
        lda     #$07
        sta     $050C
        lda     #$83
        jsr     LoadPalette
        lda     #$00
        sta     MMC5_NT_MAPPING
        sta     $0100
        lda     $07F6
        cmp     #$01
        beq     L85CB
        cmp     #$02
        beq     L85CB
        lda     #$01
        sta     music_request
L85CB:  lda     #$90
        sta     ppuctrl_shadow
        lda     ppumask_shadow
        and     #$FC
        sta     ppumask_shadow
        inc     bankswitch_lock
        jsr     RenderingOn
        jmp     FadeIn

L85DD:  lda     pad1_pressed
        and     #$90
        bne     L8624
        lda     pad1_pressed
        and     #$0C
        beq     L8631
        lda     #$01
        sta     sfx_request
        ldx     start_type
        lda     L8637,x
        tax
        lda     pad1_pressed
        and     #$0C
        beq     L8631
        cmp     #$08
        bne     L860F
        lda     $05A8
        bne     L8608
        dex
        bne     L861C
        ldx     #$04
L8608:  dex
        bpl     L861C
        ldx     #$03
        bne     L861C
L860F:  inx
        cpx     #$04
        bcc     L861C
        ldx     #$00
        lda     $05A8
        bne     L861C
        inx
L861C:  lda     L863B,x
        sta     start_type
        bpl     L8631
L8624:  lda     #$01
        sta     sfx_request
        jsr     L863F
        lda     #$80
        sta     $0142
        rts

L8631:  jsr     L863F
        rts

        .byte   $03,$04
L8637:  .byte   $00,$02,$03,$01
L863B:  .byte   $00,$03,$01,$02
L863F:  ldx     start_type
        lda     L8675,x
        ldx     $05A8
        bne     L864D
        sec
        sbc     #$10
L864D:  sta     tmp2
        lda     #$00
        sta     tmp2+1
        sta     tmp4
        lda     #$60
        sta     tmp0
        lda     #$86
        sta     tmp0+1
        jmp     L8AA8

        .byte   $00,$F4,$03,$20,$00,$F5,$03,$28
        .byte   $00,$F6,$03,$30,$08,$F7,$03,$20
        .byte   $08,$F8,$03,$28,$FF
L8675:  .byte   $68,$A8,$C8,$88,$00,$20,$04,$9A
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
L89FB:  lda     #$80
        sta     $011F
        lda     #$00
        bit     $062F
        bvc     L8A11
        lda     #$3F
        jsr     L8D13
        jsr     L8C17
        lda     #$07
L8A11:  sta     $011A
        lda     #$80
        sta     $0106
        rts

L8A1A:  jsr     L8A35
        bit     $011A
        bpl     L8A34
        lda     #$40
        sta     $0116
        lda     #$02
        sta     $0117
        lda     #$10
        sta     $0116
        jmp     FadeOut

L8A34:  rts

L8A35:  lda     $011A
        jsr     JumpTableBigEndian
        .byte   $8A,$4D,$8A,$4D,$8A,$56,$8A,$D9
        .byte   $8B,$17,$8B,$F7,$8B,$FF,$8C,$17
        .byte   $8C,$CF
L8A4D:  lda     #$00
        sta     $011C
        inc     $011A
        rts

L8A56:  lda     #$A0
        ldy     $011C
        beq     L8A5F
        lda     #$D0
L8A5F:  sta     $4B
        lda     #$D9
        sta     $4C
        lda     #$00
        sta     $4A
        jsr     DrawMetaspriteFlip
        bit     pad1_pressed
        bmi     L8A8A
        bvc     L8A79
        lda     #$01
        sta     $011C
        bne     L8AA2
L8A79:  lda     pad1_pressed
        and     #$03
        beq     L8AA7
        lda     $011C
        eor     #$01
        sta     $011C
        jmp     L8AA7

L8A8A:  lda     $011C
        bne     L8AA2
        lda     #$15
        sta     $0632
        lda     #$F4
        sta     $058F
        lda     #$01
        sta     $0590
        inc     $011A
        rts

L8AA2:  lda     #$05
        sta     $011A
L8AA7:  rts

L8AA8:  ldx     oam_used
        ldy     #$00
L8AAC:  lda     (tmp0),y
        cmp     #$FF
        beq     L8AD6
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
        bne     L8AAC
L8AD6:  stx     oam_used
        rts

L8AD9:  lda     $062F
        ora     #$C0
        sta     $062F
        lda     funds
        clc
        adc     #$10
        sta     funds
        lda     funds+1
        adc     #$27
        sta     funds+1
        bcc     L8AF7
        inc     funds+2
L8AF7:  lda     #$00
        sta     $0118
        lda     #$58
        jsr     L8D13
        inc     $011A
        lda     #$C8
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$FF
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     L8CE0

L8B17:  jsr     L8B92
        inc     $0118
        lda     $0118
        lsr     a
        tax
        lda     L8D7E,x
        bmi     L8B89
        jsr     L8D13
        ldx     $0118
        cpx     #$12
        beq     L8B63
        cpx     #$22
        beq     L8B76
        cpx     #$32
        beq     L8B50
        cpx     #$42
        bne     L8B91
        lda     #$D3
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$0A
        sta     tmp2
        lda     #$8E
        sta     tmp2+1
        jmp     L8CE0

L8B50:  lda     #$BD
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$F4
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     L8CE0

L8B63:  lda     #$A7
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$DE
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     L8CE0

L8B76:  lda     #$B2
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        lda     #$E9
        sta     tmp2
        lda     #$8D
        sta     tmp2+1
        jmp     L8CE0

L8B89:  lda     #$3F
        jsr     L8D13
        inc     $011A
L8B91:  rts

L8B92:  lda     #$00
        sta     tmp2
        sta     tmp4
        sta     tmp2+1
        lda     $011C
        bne     L8BAA
        lda     #$B5
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jmp     L8AA8

L8BAA:  lda     #$D6
        sta     tmp0
        lda     #$8B
        sta     tmp0+1
        jmp     L8AA8

        .byte   $CF,$D0,$02,$88,$CF,$D1,$02,$90
        .byte   $CF,$D2,$02,$98,$CF,$D3,$02,$A0
        .byte   $D7,$D4,$02,$88,$D7,$D5,$02,$90
        .byte   $D7,$D6,$02,$98,$D7,$D7,$02,$A0
        .byte   $FF,$CF,$D8,$02,$B8,$CF,$D9,$02
        .byte   $C0,$CF,$DA,$02,$C8,$CF,$DB,$02
        .byte   $D0,$D7,$DC,$02,$B8,$D7,$DD,$02
        .byte   $C0,$D7,$DE,$02,$C8,$D7,$DF,$02
        .byte   $D0,$FF
L8BF7:  lda     #$40
        sta     $011F
        inc     $011A
L8BFF:  jsr     L8B92
        lda     $011C
        bne     L8C0C
        lda     #$3F
        jsr     L8D13
L8C0C:  dec     $011F
        bne     L8C16
        lda     #$80
        sta     $011A
L8C16:  rts

L8C17:  ldx     #$00
        lda     $0632
L8C1C:  cmp     #$0A
        bcc     L8C25
        sbc     #$0A
        inx
        bne     L8C1C
L8C25:  sta     tmp0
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
        lda     L8CB7,y
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     L8CB7,y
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
        lda     L8CC3,y
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     L8CC3,y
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

L8CB7:  .byte   $CA,$CB,$CC,$CD,$CE,$CF,$EA,$EB
        .byte   $EC,$ED,$EE,$EF
L8CC3:  .byte   $DA,$DB,$DC,$DD,$DE,$DF,$FA,$FB
        .byte   $FC,$FD,$FE,$FF
L8CCF:  lda     pad1_pressed
        and     #$C0
        bne     L8CDA
L8CD5:  lda     #$3F
        jmp     L8D13

L8CDA:  lda     #$80
        sta     $011A
        rts

L8CE0:  ldy     #$00
        ldx     ppu_queue_write
L8CE4:  lda     (tmp0),y
        bne     L8CF0
        iny
        lda     (tmp0),y
        beq     L8CF7
        dey
        lda     (tmp0),y
L8CF0:  sta     ppu_queue,x
        inx
        iny
        bne     L8CE4
L8CF7:  stx     ppu_queue_write
        ldy     #$00
        ldx     ram_queue_write
L8CFD:  lda     (tmp2),y
        bne     L8D09
        iny
        lda     (tmp2),y
        beq     L8D10
        dey
        lda     (tmp2),y
L8D09:  sta     ram_queue,x
        inx
        iny
        bne     L8CFD
L8D10:  stx     ram_queue_write
        rts

L8D13:  sta     tmp2
        ldx     #$00
        stx     tmp4
        cmp     #$49
        bcs     L8D1F
        ldx     #$20
L8D1F:  stx     tmp2+1
        lda     #$5C
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        jsr     L8AA8
        lda     #$00
        sta     tmp2+1
        lda     #$75
        sta     tmp0
        lda     #$8D
        sta     tmp0+1
        jsr     L8AA8
        lda     tmp2
        cmp     #$47
        bcs     L8D51
        ldx     oam_used
        ldy     #$00
L8D45:  lda     L8D54,y
        sta     oam_buffer,x
        inx
        iny
        cpy     #$08
        bcc     L8D45
L8D51:  stx     oam_used
        rts

L8D54:  .byte   $37,$F4,$00,$80,$37,$F5,$00,$88
        .byte   $F0,$FD,$23,$68,$F0,$FD,$03,$70
        .byte   $F0,$FD,$03,$78,$F0,$FD,$03,$80
        .byte   $F0,$FD,$03,$88,$F0,$FD,$23,$90
        .byte   $FF,$F8,$FB,$00,$78,$F8,$FC,$00
        .byte   $80,$FF
L8D7E:  .byte   $58,$59,$5A,$5B,$5C,$5D,$5E,$5F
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
L8E15:  jsr     L8E40
        jmp     L9083

L8E1B:  jsr     L8E40
        bit     $0116
        bmi     L8E30
        bit     pad1_pressed
        bvs     L8E36
        bpl     L8E3F
        lda     #$20
        sta     sfx2_request
        jmp     L8E7C

L8E30:  jsr     L91D3
        jmp     L8EFB

L8E36:  lda     #$20
        sta     sfx2_request
        lda     #$40
        sta     $0116
L8E3F:  rts

L8E40:  jsr     L911A
        lda     oam_used
        sta     tmp4+1
        lda     #$03
        sta     tmp4
        ldy     #$00
L8E4D:  lda     L8E6C,y
        cmp     #$B0
        bne     L8E5B
        ldx     tmp4
        clc
        adc     tmp0,x
        dec     tmp4
L8E5B:  ldx     tmp4+1
        sta     oam_buffer,x
        inc     tmp4+1
        iny
        cpy     #$10
        bcc     L8E4D
        ldx     tmp4+1
        stx     oam_used
        rts

L8E6C:  .byte   $C7,$B0,$00,$3D,$C7,$B0,$00,$41
        .byte   $C7,$B0,$00,$45,$C7,$B0,$00,$49
L8E7C:  lda     $BA
        cmp     #$18
        bcc     L8EFA
        cmp     #$28
        bcs     L8EFA
        lda     $BB
        cmp     #$48
        bcc     L8EFA
        cmp     #$A8
        bcc     L8EA5
        ldx     #$06
        cmp     #$B0
        bcc     L8EFA
        cmp     #$B8
        bcc     L8EB4
        cmp     #$C0
        bcc     L8EFA
        cmp     #$C8
        bcs     L8EFA
        inx
        bcc     L8EB4
L8EA5:  ldx     #$00
        sec
        sbc     #$48
        beq     L8EB4
        dex
L8EAD:  inx
        sbc     #$10
        beq     L8EB4
        bcs     L8EAD
L8EB4:  cpx     #$06
        bcc     L8ED8
        txa
        sec
        sbc     #$06
        cmp     $059A
        beq     L8EFA
        lda     $059A
        eor     #$01
        sta     $059A
        lda     #$80
        sta     $0116
        farcall $821E, $F6, $F7
        jmp     L9083

L8ED8:  cpx     $0598
        beq     L8EFA
        ldy     $0599
        lda     $0598
        sta     $0599
        stx     $0598
        lda     #$80
        sta     $0116
        farcall $81BF, $F6, $F7
        lda     #$00
        sta     $059B
L8EFA:  rts

L8EFB:  lda     $059B
        and     #$01
        tax
        lda     $0598,x
        bmi     L8F1A
        jsr     L8F2D
        pha
        lda     $059B
        and     #$01
        tay
        ldx     $0598,y
        jsr     L8F82
        pla
        jsr     L8F9E
L8F1A:  inc     $059B
        lda     $059B
        cmp     #$14
        bcc     L8F2C
        lda     #$00
        sta     $0116
        sta     $059B
L8F2C:  rts

L8F2D:  tay
        lda     $059B
        lsr     a
        sta     tmp2
        tya
        sta     tmp2+1
        ldx     $059A
        beq     L8F3E
        ldx     #$3C
L8F3E:  stx     tmp0+1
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
        beq     L8F75
        lda     #$00
        sta     tmp0
        ldx     #$0A
L8F5A:  lda     city_map+2029,y
        cmp     tmp0
        bcc     L8F63
        sta     tmp0
L8F63:  iny
        dex
        bne     L8F5A
        ldx     #$01
        lda     tmp0
        cmp     #$40
        bcc     L8F75
        inx
        cmp     #$80
        bcc     L8F75
        inx
L8F75:  pla
        clc
        adc     tmp2
        tay
        lda     city_map+2029,y
L8F7D:  lsr     a
        dex
        bne     L8F7D
        rts

L8F82:  sty     tmp0
        lda     L8F92,x
        clc
        adc     tmp0
        sta     tmp2
        lda     L8F98,x
        sta     tmp2+1
        rts

L8F92:  .byte   $C8,$C8,$C8,$B8,$C8,$A8
L8F98:  .byte   $81,$01,$41,$C1,$C1,$01
L8F9E:  sta     tmp0
        lda     #$20
        sec
        sbc     tmp0
        lsr     a
        sta     tmp0+1
        ldx     ppu_queue_write
        lda     $059B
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
        beq     L8FCF
        lda     #$DD
L8FC8:  sta     ppu_queue,x
        inx
        dey
        bne     L8FC8
L8FCF:  lda     tmp0
        lsr     a
        bcc     L8FE1
        tay
        lda     tmp2
        clc
        adc     #$02
        sta     ppu_queue,x
        inx
        tya
        bne     L8FE4
L8FE1:  beq     L8FED
        tay
L8FE4:  lda     tmp2
L8FE6:  sta     ppu_queue,x
        inx
        dey
        bne     L8FE6
L8FED:  stx     ppu_queue_write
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
        beq     L9010
        lda     #$81
L9009:  sta     ram_queue,x
        inx
        dey
        bne     L9009
L9010:  lda     tmp0
        lsr     a
        bcc     L9018
        clc
        adc     #$01
L9018:  beq     L9024
        tay
        lda     tmp2+1
L901D:  sta     ram_queue,x
        inx
        dey
        bne     L901D
L9024:  stx     ram_queue_write
        lda     $0598
        cmp     #$04
        beq     L9034
        lda     $0599
        cmp     #$04
        bne     L9082
L9034:  lda     tmp0+1
        cmp     #$09
        ldx     #$B7
        ldy     #$81
        bcs     L9046
        lda     tmp2
        clc
        adc     #$04
        tax
        ldy     tmp2+1
L9046:  sty     tmp2+1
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
L9082:  rts

L9083:  jsr     L911A
        ldx     ppu_queue_write
        ldy     #$02
L908A:  lda     L9117,y
        sta     ppu_queue,x
        inx
        dey
        bpl     L908A
        lda     #$09
        sta     tmp4
        lda     $059A
        bne     L90AD
        lda     sim_year
        lsr     a
        bcc     L90AD
        lda     #$01
        ldy     #$00
        jsr     L914A
        jmp     L90C0

L90AD:  lda     #$DD
        sta     ppu_queue,x
        inx
        sta     ppu_queue,x
        inx
        lda     #$02
        jsr     L9147
        dec     tmp4
        beq     L90D6
L90C0:  lda     tmp0+1
        clc
        adc     #$B0
        sta     ppu_queue,x
        inx
        ldy     tmp0
        lda     L9163,y
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     L90AD
L90D6:  stx     ppu_queue_write
        ldx     ram_queue_write
        ldy     #$02
L90DC:  lda     L9114,y
        sta     ram_queue,x
        inx
        dey
        bpl     L90DC
        lda     #$09
        sta     tmp4
        lda     $059A
        bne     L90F5
        lda     sim_year
        lsr     a
        bcs     L9103
L90F5:  lda     #$81
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        dec     tmp4
        beq     L9111
L9103:  lda     #$06
        sta     ram_queue,x
        inx
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     L90F5
L9111:  stx     ram_queue_write
        rts

L9114:  .byte   $12,$5F,$2A
L9117:  .byte   $12,$27,$2A
L911A:  lda     #$0A
        ldx     $059A
        beq     L9123
        lda     #$64
L9123:  sta     tmp0
        lda     sim_year
        sec
        sbc     tmp0
        tay
        lda     sim_year+1
        sbc     #$00
        bcs     L9136
        lda     #$00
        tay
L9136:  sta     tmp0+1
        sty     tmp0
        jsr     L916D
        lda     $059A
        beq     L9146
        lda     #$00
        sta     tmp0
L9146:  rts

L9147:  ldy     $059A
L914A:  clc
        adc     tmp0,y
        cmp     #$0A
        bcc     L915F
        lda     #$00
        sta     tmp0,y
        lda     #$01
        iny
        cpy     #$04
        bcc     L914A
        rts

L915F:  sta     tmp0,y
        rts

L9163:  .byte   $BA,$DD,$BB,$DD,$BC,$DD,$BD,$DD
        .byte   $BE,$DD
L916D:  ldy     #$00
        sty     tmp2
        ldx     #$03
        ldy     #$00
        sty     tmp2+1
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp6+1
L917F:  ldy     #$00
L9181:  lda     tmp0
        cmp     L91C9,x
        lda     tmp0+1
        sbc     L91C2,x
        lda     tmp2
        sbc     L91BB,x
        bcc     L91AA
        lda     tmp0
        sbc     L91C9,x
        sta     tmp0
        lda     tmp0+1
        sbc     L91C2,x
        sta     tmp0+1
        lda     tmp2
        sbc     L91BB,x
        sta     tmp2
        iny
        bne     L9181
L91AA:  sty     tmp2,x
        dex
        bpl     L917F
        ldx     #$00
L91B1:  lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     L91B1
        rts

L91BB:  .byte   $00,$00,$00,$00,$01,$0F,$98
L91C2:  .byte   $00,$00,$03,$27,$86,$42,$96
L91C9:  .byte   $0A,$64,$E8,$10,$A0,$40,$80
L91D0:  jsr     WaitForNmi
L91D3:  lda     ram_queue_write
        cmp     ram_queue_read
        bne     L91D0
        lda     ppu_queue_write
        cmp     ppu_queue_read
        bne     L91D0
        rts

L91E0:  jsr     L9457
        lda     pad1_held
        bne     L920A
        lda     $0596
        clc
        adc     #$01
        and     #$7F
        sta     $0596
        beq     L91F7
        jmp     L927C

L91F7:  lda     $0597
        clc
        adc     #$01
        sta     $0597
        cmp     #$07
        bcc     L927C
        lda     #$80
        sta     pad1_held
        bne     L9243
L920A:  lda     #$00
        sta     $0596
        sta     $0597
        jsr     L939B
        lda     pad1_repeat
        and     #$0F
        beq     L9221
        jsr     L92DA
        jmp     L927C

L9221:  bit     pad1_repeat
        bpl     L927C
        lda     #$01
        sta     sfx_request
        lda     $0584
        cmp     #$0A
        bcs     L9238
        farcall $B2D9, $F7, $F9
        rts

L9238:  bne     L9243
        bit     $062F
        bpl     L9243
        jsr     L9285
        rts

L9243:  lda     #$00
        sta     $0596
        sta     $0597
        jsr     L9293
        bcc     L927C
        lda     $013B
        beq     L9271
        jsr     FadeOut
        lda     #$00
        sta     $0117
        sta     $0639
        sta     $013B
        lda     #$48
        sta     $BB
        lda     #$28
        sta     $BA
        lda     #$10
        sta     $0116
        rts

L9271:  lda     #$00
        sta     $0639
        lda     #$40
        sta     $0116
        rts

L927C:  jsr     L9366
        jsr     L9473
        jmp     L939B

L9285:  lda     #$06
        sta     $0117
        lda     #$10
        sta     $0116
        jsr     FadeOut
        rts

L9293:  ldy     #$00
        ldx     #$03
        sec
L9298:  lda     $064D,y
        sbc     $0647,y
        iny
        dex
        bne     L9298
        rts

L92A3:  lda     $0585
        sta     tax_rate
        lda     $0587
        sta     $0643
        lda     $0588
        sta     $0644
        lda     $0589
        sta     $0641
        lda     $058A
        sta     $0642
        lda     $058B
        sta     $063F
        lda     $058C
        sta     $0640
        lda     $058D
        sta     $0645
        lda     $058E
        sta     $0646
        rts

L92DA:  bit     $062F
        bpl     L9312
        lda     pad1_repeat
        and     #$0C
        beq     L9312
        ldx     $0584
        cmp     #$08
        bne     L92FE
        cpx     #$02
        bcc     L92F8
        cpx     #$0A
        bcc     L9312
        dec     $0584
        rts

L92F8:  lda     #$0B
        sta     $0584
        rts

L92FE:  cpx     #$08
        bcc     L9312
        beq     L930C
        cpx     #$0B
        beq     L9312
        inc     $0584
        rts

L930C:  lda     #$0A
        sta     $0584
        rts

L9312:  lda     pad1_repeat
        and     #$0F
        cmp     #$04
        and     #$05
        bcs     L9334
        bne     L9329
        lda     $0584
        and     #$01
        beq     L9365
        lda     #$FF
        bne     L935A
L9329:  lda     $0584
        and     #$01
        bne     L9365
        lda     #$01
        bne     L935A
L9334:  bne     L9349
        lda     $0584
        cmp     #$02
        bcs     L9345
        and     #$01
        clc
        adc     #$0C
        sta     $0584
L9345:  lda     #$FE
        bne     L935A
L9349:  lda     $0584
        cmp     #$0A
        bcc     L9358
        and     #$01
        clc
        adc     #$FE
        sta     $0584
L9358:  lda     #$02
L935A:  clc
        adc     $0584
        sta     $0584
        ldx     #$40
        stx     sfx2_request
L9365:  rts

L9366:  bit     $062F
        bpl     L937D
        lda     $0584
        cmp     #$0A
        bcc     L937D
        bne     L937D
        lda     #$B8
        sta     $BB
        lda     #$D4
        sta     $BA
        rts

L937D:  ldx     #$00
        lda     $0584
        lsr     a
        bcc     L9386
        inx
L9386:  tay
        lda     L9392,y
        sta     $BB
        lda     L9399,x
        sta     $BA
        rts

L9392:  .byte   $3C,$6C,$74,$7C,$84,$D4,$00
L9399:  .byte   $AC,$B4
L939B:  ldx     #$10
        stx     tmp0
        ldx     oam_used
        lda     $0597
        asl     a
        asl     a
        asl     a
        asl     a
        tay
L93A9:  lda     L93D7,y
        sta     oam_buffer,x
        iny
        inx
        dec     tmp0
        bne     L93A9
        lda     $0597
        cmp     #$06
        beq     L93D4
        lda     #$04
        sta     tmp0
        lda     $0596
        and     #$30
        lsr     a
        lsr     a
        tay
L93C8:  lda     L9447,y
        sta     oam_buffer,x
        iny
        inx
        dec     tmp0
        bne     L93C8
L93D4:  stx     oam_used
        rts

L93D7:  .byte   $38,$B0,$02,$18,$38,$B0,$42,$1F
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
L9447:  .byte   $40,$BC,$02,$18,$41,$BC,$02,$18
        .byte   $42,$BC,$02,$18,$43,$BC,$02,$18
L9457:  lda     pad1_held
        bmi     L9461
        lda     #$00
        sta     $0132
        rts

L9461:  lda     pad1_repeat
        bpl     L9472
        inc     $0132
        lda     $0132
        cmp     #$40
        bcc     L9472
        dec     $0132
L9472:  rts

L9473:  lda     $062F
        beq     L94B4
        lda     #$00
        sta     tmp2
        sta     tmp4
        inc     $011A
        lda     $011A
        cmp     #$30
        bcc     L948A
        lda     #$00
L948A:  sta     $011A
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     L94C7,x
        sta     tmp2+1
        cpx     #$03
        beq     L94A9
        cpx     #$06
        beq     L94A9
        lda     #$B5
        sta     tmp0
        lda     #$94
        sta     tmp0+1
        jmp     L94FC

L94A9:  lda     #$BE
        sta     tmp0
        lda     #$94
        sta     tmp0+1
        jmp     L94FC

L94B4:  rts

        .byte   $A0,$43,$00,$BB,$A0,$44,$00,$C3
        .byte   $FF,$A0,$41,$00,$BB,$A0,$42,$00
        .byte   $C3,$FF
L94C7:  .byte   $02,$02,$02,$00,$00,$02
L94CD:  lda     #$00
        sta     tmp2+1
        lda     $0138
        sta     tmp2
        lda     $0139
        sta     tmp4
        lda     #$2D
        sta     tmp0
        lda     #$95
        sta     tmp0+1
        jmp     L94FC

L94E6:  lda     $0138
        sta     tmp2
        lda     $0139
        sta     tmp4
        lda     #$00
        sta     tmp2+1
        lda     #$3E
        sta     tmp0
        lda     #$95
        sta     tmp0+1
L94FC:  ldy     #$00
        ldx     oam_used
L9500:  lda     (tmp0),y
        cmp     #$FF
        beq     L952A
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
        bne     L9500
L952A:  stx     oam_used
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
L956F:  lda     $0117
        cmp     #$0A
        bne     L95EC
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$48
        sta     $011F
        lda     #$00
        sta     $0120
        sta     $0121
        sta     $0122
L958B:  ldx     $0120
        cpx     #$15
        bcs     L95E1
        lda     $061A,x
        beq     L95E1
        inc     $0120
        tax
        dex
        lda     $0122
        clc
        adc     #$06
        farcall $B855, $F7, $F9
        farcall $B29A, $F7, $F9
        jsr     LB040
        ldx     ppu_queue_write
        ldy     $0121
        lda     L95ED,y
        sta     ppu_queue,x
        inx
        iny
        lda     L95ED,y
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
        bne     L958B
L95E1:  inc     $0117
        jsr     LB040
        lda     #$01
        sta     MMC5_EXRAM_MODE
L95EC:  rts

L95ED:  .byte   $C8,$24,$28,$25,$88,$25,$E8,$25
        .byte   $48,$26,$A8,$26,$08,$27,$00,$06
        .byte   $07,$08,$09,$0A,$0B,$0C
L9603:  ldy     #$0A
        lda     #$7C
L9607:  sta     $05B4,y
        sta     $05BF,y
        sta     $05CA,y
        sta     $05D5,y
        sta     $05E0,y
        dey
        bne     L9607
        ldy     #$01
        sty     $05B4
        sty     $05BF
        sty     $05CA
        sty     $05D5
        sty     $05E0
        dey
        sty     $06DE
        rts

L962F:  ldy     $0113
        lda     L9665,y
        tay
        lda     $012E,y
        sta     tmp0
        tya
        asl     a
        asl     a
        clc
        adc     tmp0
        tax
        lda     L9659,x
        sta     $BB
        lda     L964D,x
        sta     $BA
        rts

L964D:  .byte   $60,$90,$60,$90,$60,$98,$60,$98
        .byte   $60,$90,$60,$90
L9659:  .byte   $50,$50,$78,$78,$80,$80,$80,$80
        .byte   $B8,$B8,$B8,$B8
L9665:  .byte   $00,$FF,$01,$FF,$FF,$FF,$FF,$FF
        .byte   $02
L966E:  ldy     #$00
        ldx     #$60
L9672:  lda     L9681,y
        sta     oam_buffer,x
        inx
        iny
        cpy     #$20
        bcc     L9672
        stx     oam_used
        rts

L9681:  .byte   $80,$90,$00,$40,$80,$91,$00,$48
        .byte   $80,$92,$00,$50,$80,$93,$00,$58
        .byte   $80,$94,$00,$60,$80,$A0,$00,$68
        .byte   $80,$A1,$00,$70,$80,$A2,$00,$78
L96A1:  pha
        ldy     #$FF
        bit     $015E
        bpl     L96AB
        ldy     #$02
L96AB:  lda     $015E
L96AE:  lsr     a
        iny
        bcc     L96AE
        lda     L96BB,y
        tax
        pla
        sta     oam_buffer,x
        rts

L96BB:  .byte   $1D,$21,$25,$11,$15,$19
L96C1:  lda     sim_year
        sta     tmp0
        lda     sim_year+1
        sta     tmp0+1
        jsr     L9795
        ldx     ppu_queue_write
        lda     $0117
        and     #$FE
        cmp     #$04
        bne     L96F9
        lda     #$A1
        sta     tmp4
        lda     #$67
        jsr     L9754
        lda     #$B1
        sta     tmp4
        lda     #$87
        jsr     L9754
        stx     ppu_queue_write
        lda     #$74
        sta     tmp2
        lda     #$97
        sta     tmp2+1
        jsr     L9783
        rts

L96F9:  lda     #$00
        sta     tmp4
        lda     #$66
        jsr     L9719
        lda     #$40
        sta     tmp4
        lda     #$86
        jsr     L9719
        stx     ppu_queue_write
        lda     #$45
        sta     tmp2
        lda     #$97
        sta     tmp2+1
        jsr     L9783
        rts

L9719:  sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     #$04
        sta     ppu_queue,x
        inx
        ldy     #$03
L972B:  lda     tmp0,y
        clc
        adc     #$1B
        cmp     #$20
        bcc     L973B
        lda     tmp0,y
        clc
        adc     #$36
L973B:  adc     tmp4
        sta     ppu_queue,x
        inx
        dey
        bpl     L972B
        rts

        .byte   $66,$5C,$04,$98,$98,$98,$98,$86
        .byte   $5C,$04,$98,$98,$98,$98,$00
L9754:  sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     #$04
        sta     ppu_queue,x
        inx
        ldy     #$03
L9766:  lda     tmp0,y
        clc
        adc     tmp4
        sta     ppu_queue,x
        inx
        dey
        bpl     L9766
        rts

        .byte   $67,$5C,$04,$4B,$4B,$4B,$4B,$87
        .byte   $5C,$04,$4B,$4B,$4B,$4B,$00
L9783:  ldx     ram_queue_write
        ldy     #$00
L9787:  lda     (tmp2),y
        beq     L9792
        sta     ram_queue,x
        inx
        iny
        bne     L9787
L9792:  stx     ram_queue_write
        rts

L9795:  ldy     #$00
        sty     tmp2
        ldx     #$03
        ldy     #$00
        sty     tmp2+1
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp6+1
L97A7:  ldy     #$00
L97A9:  lda     tmp0
        cmp     L97F1,x
        lda     tmp0+1
        sbc     L97EA,x
        lda     tmp2
        sbc     L97E3,x
        bcc     L97D2
        lda     tmp0
        sbc     L97F1,x
        sta     tmp0
        lda     tmp0+1
        sbc     L97EA,x
        sta     tmp0+1
        lda     tmp2
        sbc     L97E3,x
        sta     tmp2
        iny
        bne     L97A9
L97D2:  sty     tmp2,x
        dex
        bpl     L97A7
        ldx     #$00
L97D9:  lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     L97D9
        rts

L97E3:  .byte   $00,$00,$00,$00,$01,$0F,$98
L97EA:  .byte   $00,$00,$03,$27,$86,$42,$96
L97F1:  .byte   $0A,$64,$E8,$10,$A0,$40,$80
L97F8:  ldx     #$0F
        lda     #$FA
L97FC:  sta     oam_buffer,x
        dex
        bpl     L97FC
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
