; PRG bank $03 (8 KiB). Messages, banners and game-flow screens.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export ShowBannerScreen, BannerMusic, LoadCity, EraseSaveAndReset
.export StoreSaveChecksum, CheckSaveRam, ClearSaveRam, SaveChecksum

; Addresses in other banks
L8017 = $8017
L81C9 = $81C9

; Labels other banks may use (they are auto-imported there).

.segment "BANK03"

LA000:  jsr     LA00A
        jsr     LA0A4
        jsr     LA0FA
        rts

LA00A:  lda     funds
        ldx     funds+1
        ldy     funds+2
        sta     tmp0
        stx     tmp0+1
        sty     tmp2
        lda     #$00
        sta     tmp2+1
        ldy     #$01
        ldx     #$06
        lda     #$DF
        sta     $0700
LA026:  jsr     LA056
        cmp     #$00
        bne     LA03C
        lda     tmp2+1
        bne     LA04F
        cpx     #$00
        beq     LA03C
        lda     #$DF
        sta     $0700,y
        bne     LA04A
LA03C:  sta     $0700,y
        lda     tmp2+1
        bne     LA04A
        lda     #$30
        sta     $06FF,y
        dec     tmp2+1
LA04A:  iny
        dex
        bpl     LA026
        rts

LA04F:  lda     #$00
        sta     $0700,y
        beq     LA04A
LA056:  lda     #$00
        sta     tmp4
LA05A:  sec
        lda     tmp0
        sbc     LA08F,x
        sta     tmp0
        lda     tmp0+1
        sbc     LA096,x
        sta     tmp0+1
        lda     tmp2
        sbc     LA09D,x
        sta     tmp2
        bcc     LA076
        inc     tmp4
        bne     LA05A
LA076:  clc
        lda     tmp0
        adc     LA08F,x
        sta     tmp0
        lda     tmp0+1
        adc     LA096,x
        sta     tmp0+1
        lda     tmp2
        adc     LA09D,x
        sta     tmp2
        lda     tmp4
        rts

LA08F:  .byte   $01,$0A,$64,$E8,$10,$A0,$40
LA096:  .byte   $00,$00,$00,$03,$27,$86,$42
LA09D:  .byte   $00,$00,$00,$00,$00,$01,$0F
LA0A4:  lda     $3E
        lsr     a
        clc
        adc     #$1C
        cmp     #$1E
        bcc     LA0B0
        sbc     #$1E
LA0B0:  sta     tmp0+1
        lda     $3D
        lsr     a
        clc
        adc     #$16
        cmp     #$20
        bcc     LA0BE
        sbc     #$20
LA0BE:  sta     tmp0
        clc
        adc     #$07
        cmp     #$20
        bcc     LA0D4
        sbc     #$1F
        sta     tmp2+1
        lda     #$08
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     LA0DC
LA0D4:  lda     #$08
        sta     tmp2
        lda     #$00
        sta     tmp2+1
LA0DC:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     LA0F2
        inx
LA0F2:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

LA0FA:  ldx     ppu_queue_write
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
LA110:  lda     $0700,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     LA110
        lda     tmp2+1
        beq     LA13D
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
        jmp     LA110

LA13D:  stx     ppu_queue_write
        rts

; Far-called from bank $0C with bank $04 at $8000 (the only mapping of bank $04)
ShowBannerScreen:
        ldx     #$03
        lda     #$00
LA144:  sta     $70,x
        sta     $76,x
        sta     $78,x
        sta     $7A,x
        sta     $7C,x
        sta     $7E,x
        sta     $80,x
        dex
        bpl     LA144
        sta     $0523
        sta     $0528
        sta     $0529
        sta     $052A
        sta     $052B
        sta     $052C
        sta     $052D
        sta     $052E
        sta     $052F
        sta     $0530
        lda     #$05
        sta     $40
        jsr     HideAllSprites
        jsr     BannerPalette
        lda     #$01
        sta     $050A
        jsr     BannerMusic
        jsr     LAA9F
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall SetBannerChrBanks, $F2, $F2
        lda     #$00
        sta     tmp0
        jsr     LA28F
        lda     #$00
        sta     $0525
        sta     $0524
LA1A4:  lda     tmp0
        pha
        jsr     WaitForNmi
        lda     #$00
        sta     oam_used
        jsr     LA40C
        jsr     LA570
        jsr     LA6D6
        jsr     HideUnusedSprites
        jsr     LA46E
        jsr     LBB96
        pla
        sta     tmp0
        lda     $0524
        cmp     #$1E
        bcs     LA1EC
        lda     pad1_pressed
        and     #$C0
        beq     LA1A4
        lda     tmp0
        clc
        adc     #$01
        ldx     banner_number
        cmp     $8DFE,x
        bcs     LA1EC
        sta     tmp0
        jsr     LA28F
        lda     #$00
        sta     $0525
        sta     $0524
        jmp     LA1A4

LA1EC:  lda     #$20
        sta     $0531
        jsr     HideAllSprites
        jsr     WaitForNmi
        lda     #$00
        sta     $40
        lda     #$80
        jsr     LoadPalette
        lda     #$FF
        sta     $050A
        jsr     SetDefaultChrBanks
        jsr     LA405
        lda     $05B3
        sta     MMC5_CHR_BANK3
        lda     #$FF
        sta     $53
        lda     #$00
        sta     $54
        sta     $56
        lda     #$4D
        sta     $55
        sta     $57
        jsr     LA24C
        jsr     LAA37
        jsr     LAA6E
        jsr     LBBC0
        lda     #$00
        sta     banner_number
        rts

; Picks music_request for banner_number
BannerMusic:
        ldx     banner_number
        lda     LA265,x
        beq     LA24B
        cmp     #$01
        bne     LA243
        lda     #$60
        sta     music_request
        bne     LA24B
LA243:  lda     #$10
        sta     sfx_request
        lda     #$21
        sta     music_request
LA24B:  rts

LA24C:  lda     #$80
        sta     music_request
        jsr     WaitForNmi
        ldx     city_class
        ldy     LA289,x
        lda     $060A
        and     #$08
        bne     LA262
        ldy     #$80
LA262:  sty     music_request
        rts

LA265:  .byte   $01,$01,$01,$01,$01,$01,$02,$02
        .byte   $02,$02,$02,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$02,$01
        .byte   $02,$02,$02,$02
LA289:  .byte   $08,$20,$41,$42,$44,$48
LA28F:  lda     tmp0
        pha
        jsr     LA2CE
        pla
        sta     tmp0
        lda     #$00
        sta     tmp0+1
LA29C:  lda     tmp0
        pha
        lda     tmp0+1
        pha
        jsr     WaitForNmi
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        jsr     LA2D6
        jsr     LA32B
        inc     tmp0+1
        ldx     banner_number
        lda     $8E22,x
        sta     tmp2
        lda     $8E46,x
        sta     tmp2+1
        ldy     tmp0
        lda     tmp0+1
        cmp     (tmp2),y
        bcc     LA29C
        jsr     L8017
        jsr     L81C9
        rts

LA2CE:  farcall DrawBanner, $F0, $F0
        rts

LA2D6:  lda     $3E
        lsr     a
        clc
        adc     #$04
        adc     tmp0+1
        cmp     #$1E
        bcc     LA2E4
        sbc     #$1E
LA2E4:  sta     tmp2
        lda     $3D
        lsr     a
        clc
        adc     #$08
        cmp     #$20
        bcc     LA2F2
        sbc     #$20
LA2F2:  sta     tmp2+1
        lda     #$20
        sec
        sbc     tmp2+1
        cmp     #$17
        bcs     LA308
        sta     tmp4
        lda     #$17
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     LA310
LA308:  lda     #$17
        sta     tmp4
        lda     #$00
        sta     tmp4+1
LA310:  lda     tmp2
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2+1
        sta     tmp2
        txa
        adc     #$00
        sta     tmp2+1
        rts

LA32B:  ldx     banner_number
        lda     $8E77,x
        ldy     $8E9B,x
        sta     tmp6
        sty     tmp6+1
        lda     tmp0
        asl     a
        tay
        lda     (tmp6),y
        iny
        pha
        lda     (tmp6),y
        sta     tmp6+1
        pla
        sta     tmp6
        lda     tmp0+1
        asl     a
        tay
        lda     (tmp6),y
        iny
        pha
        lda     (tmp6),y
        sta     tmp6+1
        pla
        sta     tmp6
        lda     tmp4
        pha
        lda     tmp4+1
        pha
        ldx     ram_queue_write
        lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        inx
LA371:  lda     #$0B
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     LA371
        lda     tmp4+1
        beq     LA39E
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        inx
        jmp     LA371

LA39E:  stx     ram_queue_write
        pla
        sta     tmp4+1
        pla
        sta     tmp4
        ldx     ppu_queue_write
        ldy     #$00
        lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
LA3BE:  lda     (tmp6),y
        iny
        cmp     #$40
        beq     LA3FA
        cmp     #$0F
        bne     LA3CC
        dey
        lda     #$20
LA3CC:  sta     ppu_queue,x
        inx
        dec     tmp4
        bne     LA3BE
        lda     tmp4+1
        beq     LA3F7
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     LA3BE

LA3F7:  stx     ppu_queue_write
        rts

LA3FA:  lda     (tmp6),y
        iny
        jsr     LA877
        bcs     LA3F7
        jmp     LA3BE

LA405:  lda     $05B1
        sta     MMC5_CHR_BANK1
        rts

LA40C:  lda     $0523
        bne     LA419
        ldx     banner_number
        lda     $83D9,x
        sta     $0523
LA419:  cmp     #$FA
        beq     LA46D
        ldy     #$CF
        ldx     oam_used
        lda     #$07
        sta     tmp0
LA425:  lda     #$F4
        sta     oam_buffer,x
        sta     oam_buffer+4,x
        lda     $0523
        cmp     #$FC
        beq     LA438
        tya
        sta     oam_buffer,x
LA438:  lda     $0523
        cmp     #$FD
        beq     LA443
        tya
        sta     oam_buffer+4,x
LA443:  lda     #$BA
        sta     oam_buffer+1,x
        sta     oam_buffer+5,x
        lda     #$20
        sta     oam_buffer+2,x
        sta     oam_buffer+6,x
        lda     #$38
        sta     oam_buffer+3,x
        lda     #$F8
        sta     oam_buffer+7,x
        txa
        clc
        adc     #$08
        tax
        tya
        sec
        sbc     #$08
        tay
        dec     tmp0
        bne     LA425
        stx     oam_used
LA46D:  rts

LA46E:  lda     $0528
        cmp     #$02
        beq     LA476
        rts

LA476:  lda     #$02
        sta     tmp0+1
LA47A:  jsr     LA488
        jsr     LA4DD
        dec     tmp0+1
        bpl     LA47A
        inc     $0528
        rts

LA488:  lda     $3E
        lsr     a
        clc
        adc     #$0C
        adc     tmp0+1
        cmp     #$1E
        bcc     LA496
        sbc     #$1E
LA496:  sta     tmp2
        lda     $3D
        lsr     a
        clc
        adc     #$11
        cmp     #$20
        bcc     LA4A4
        sbc     #$20
LA4A4:  sta     tmp2+1
        lda     #$20
        sec
        sbc     tmp2+1
        cmp     #$03
        bcs     LA4BA
        sta     tmp4
        lda     #$03
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     LA4C2
LA4BA:  lda     #$03
        sta     tmp4
        lda     #$00
        sta     tmp4+1
LA4C2:  lda     tmp2
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2+1
        sta     tmp2
        txa
        adc     #$00
        sta     tmp2+1
        rts

LA4DD:  ldx     ram_queue_write
        ldy     #$0B
        lda     tmp2
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp4
        sta     ram_queue,x
        sta     tmp6
        lda     tmp4+1
        sta     tmp6+1
        inx
LA4FB:  tya
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     LA4FB
        lda     tmp6+1
        beq     LA527
        sta     tmp6
        lda     #$00
        sta     tmp6+1
        lda     tmp2
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp2+1
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp6
        sta     ram_queue,x
        inx
        jmp     LA4FB

LA527:  stx     ram_queue_write
        ldx     ppu_queue_write
        ldy     #$20
        lda     tmp2
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
LA541:  tya
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     LA541
        lda     tmp4+1
        beq     LA56D
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     LA541

LA56D:  stx     ppu_queue_write
        rts

LA570:  ldx     banner_number
        lda     LA6B2,x
        bne     LA578
        rts

LA578:  lda     #$FF
        sta     $D6
        lda     $0528
        beq     LA586
        bpl     LA5A5
        jmp     LA614

LA586:  lda     #$98
        sta     $0529
        lda     #$A8
        sta     $052A
        inc     $0528
        lda     LA659
        sta     $052B
        lda     LA684
        sta     $052D
        lda     LA6A2
        sta     $052F
LA5A5:  ldy     $052C
        ldx     $052B
        cpx     #$00
        bne     LA5CA
        iny
        lda     LA659,y
        tax
        cmp     #$FF
        bne     LA5BE
        sta     $0528
        jmp     LA614

LA5BE:  cmp     #$FE
        bne     LA5CA
        iny
        lda     LA659,y
        tax
        inc     $0528
LA5CA:  lda     LA64A,y
        cmp     #$FD
        bne     LA5DB
        dex
        stx     $052B
        sty     $052C
        jmp     LA614

LA5DB:  sta     $4A
        dex
        stx     $052B
        sty     $052C
        ldy     $052E
        ldx     $052D
        cpx     #$00
        bne     LA5F2
        iny
        ldx     LA684,y
LA5F2:  lda     LA668,y
        clc
        adc     $0529
        sta     $0529
        sta     $4B
        lda     LA676,y
        clc
        adc     $052A
        sta     $052A
        sta     $4C
        dex
        stx     $052D
        sty     $052E
        jsr     DrawMetaspriteFlip
LA614:  ldy     $0530
        ldx     $052F
        cpx     #$00
        bne     LA622
        iny
        ldx     LA6A2,y
LA622:  lda     LA692,y
        cmp     #$FF
        beq     LA641
        cmp     #$FE
        beq     LA642
        sta     $4A
        dex
        stx     $052F
        sty     $0530
        lda     #$28
        sta     $4B
        lda     #$A8
        sta     $4C
        jsr     DrawMetaspriteFlip
LA641:  rts

LA642:  dex
        stx     $052F
        sty     $0530
        rts

LA64A:  .byte   $FD,$FD,$90,$91,$92,$93,$94,$95
        .byte   $96,$97,$98,$00,$99,$9D,$FF
LA659:  .byte   $C0,$E0,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$FE,$04,$6E,$FF
LA668:  .byte   $00,$FD,$FD,$FD,$FD,$FD,$FD,$FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FF
LA676:  .byte   $00,$00,$01,$00,$01,$00,$01,$00
        .byte   $01,$00,$01,$00,$01,$FF
LA684:  .byte   $60,$05,$01,$05,$01,$05,$01,$05
        .byte   $01,$05,$01,$05,$01,$FF
LA692:  .byte   $FE,$FE,$FE,$9A,$9B,$9C,$9E,$9F
        .byte   $9A,$A1,$A1,$A1,$A1,$A1,$A1,$FF
LA6A2:  .byte   $C0,$94,$AE,$08,$08,$14,$40,$08
        .byte   $08,$E0,$E0,$E0,$E0,$E0,$E0,$FF
LA6B2:  .byte   $00,$00,$01,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$01,$00,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$00,$01,$01
        .byte   $01,$01,$01,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00
LA6D6:  ldx     banner_number
        lda     $8401,x
        sta     $0522
LA6DE:  ldx     banner_number
        lda     $8429,x
        sta     tmp0
        lda     $844D,x
        sta     tmp0+1
        ldy     $0522
        dey
        lda     (tmp0),y
        tax
        lda     $70,y
        beq     LA6FB
        bpl     LA707
        jmp     LA86E

LA6FB:  lda     $847E,x
        sta     $72,y
        lda     $8491,x
        sta     $74,y
LA707:  lda     $72,y
        sta     $4B
        lda     $74,y
        sta     $4C
        lda     #$01
        sta     $70,y
        lda     $84A4,x
        sta     tmp0
        lda     $84B7,x
        sta     tmp0+1
        lda     $84CA,x
        sta     tmp2
        lda     $84DD,x
        sta     tmp2+1
        lda     $84F0,x
        sta     tmp4
        lda     $8503,x
        sta     tmp4+1
        lda     $8516,x
        sta     tmp6
        lda     $8529,x
        sta     tmp6+1
        ldx     $76,y
        lda     $78,y
        tay
        cpx     #$00
        bne     LA751
LA748:  lda     (tmp2),y
        beq     LA760
        cmp     #$F8
        bcs     LA76C
        tax
LA751:  lda     (tmp0),y
        sta     $4A
        dex
        bne     LA7C5
        iny
        jmp     LA7C5

        .byte   $B1,$02,$D0,$0C
LA760:  ldy     $0522
        dey
        lda     #$FF
        sta     $70,y
        jmp     LA86E

LA76C:  cmp     #$FE
        bne     LA77E
        iny
        lda     (tmp2),y
        iny
        sta     $82
        tya
        sec
        sbc     $82
        tay
        jmp     LA748

LA77E:  cmp     #$FF
        bne     LA7BE
        iny
        lda     (tmp2),y
        iny
        sta     $82
        sty     $83
        ldy     $0522
        dey
        lda     $7E,y
        beq     LA7AA
        sec
        sbc     #$01
        sta     $7E,y
        beq     LA7A4
        lda     $83
        sec
        sbc     $82
        tay
        jmp     LA748

LA7A4:  ldy     $83
        iny
        jmp     LA748

LA7AA:  ldy     $83
        lda     (tmp2),y
        ldy     $0522
        dey
        sta     $7E,y
        lda     $83
        sec
        sbc     $82
        tay
        jmp     LA748

LA7BE:  iny
        sta     $0523
        jmp     LA748

LA7C5:  tya
        ldy     $0522
        dey
        sta     $78,y
        txa
        sta     $76,y
        ldx     $7A,y
        lda     $7C,y
        tay
        cpx     #$00
        bne     LA7DE
        lda     (tmp6),y
        tax
LA7DE:  dex
        bne     LA837
        iny
LA7E2:  lda     (tmp6),y
        cmp     #$FE
        bne     LA7F6
        iny
        lda     (tmp6),y
        iny
        sta     $82
        tya
        sec
        sbc     $82
        tay
        jmp     LA7E2

LA7F6:  cmp     #$FF
        bne     LA836
        iny
        lda     (tmp6),y
        iny
        sta     $82
        sty     $83
        ldy     $0522
        dey
        lda     $80,y
        beq     LA822
        sec
        sbc     #$01
        sta     $80,y
        beq     LA81C
        lda     $83
        sec
        sbc     $82
        tay
        jmp     LA7E2

LA81C:  ldy     $83
        iny
        jmp     LA7E2

LA822:  ldy     $83
        lda     (tmp6),y
        ldy     $0522
        dey
        sta     $80,y
        lda     $83
        sec
        sbc     $82
        tay
        jmp     LA7E2

LA836:  tax
LA837:  lda     (tmp4),y
        pha
        tya
        ldy     $0522
        dey
        sta     $7C,y
        txa
        sta     $7A,y
        pla
        tax
        and     #$0F
        cmp     #$08
        bcc     LA850
        ora     #$F0
LA850:  clc
        adc     $72,y
        sta     $72,y
        txa
        and     #$F0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$08
        bcc     LA864
        ora     #$F0
LA864:  clc
        adc     $74,y
        sta     $74,y
        jsr     DrawMetaspriteClip
LA86E:  dec     $0522
        beq     LA876
        jmp     LA6DE

LA876:  rts

LA877:  cmp     #$23
        bne     LA87E
        jmp     LA93E

LA87E:  cmp     #$24
        bne     LA885
        jmp     LA886

LA885:  rts

LA886:  lda     (tmp6),y
        iny
        sec
        sbc     #$30
        jsr     LA8D2
        lda     $051A
        bne     LA896
        clc
        rts

LA896:  tya
        pha
        ldy     #$00
LA89A:  lda     ($DA),y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     LA8C5
        lda     tmp4+1
        beq     LA8CE
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
LA8C5:  dec     $051A
        bne     LA89A
        pla
        tay
        clc
        rts

LA8CE:  pla
        tay
        sec
        rts

LA8D2:  cmp     #$00
        beq     LA8E4
        cmp     #$01
        beq     LA8F6
        cmp     #$02
        beq     LA908
        cmp     #$03
        beq     LA91A
        bne     LA92C
LA8E4:  lda     $05B4
        sec
        sbc     #$01
        sta     $051A
        lda     #$B5
        sta     $DA
        lda     #$05
        sta     $DB
        rts

LA8F6:  lda     $05BF
        sec
        sbc     #$01
        sta     $051A
        lda     #$C0
        sta     $DA
        lda     #$05
        sta     $DB
        rts

LA908:  lda     $05CA
        sec
        sbc     #$01
        sta     $051A
        lda     #$CB
        sta     $DA
        lda     #$05
        sta     $DB
        rts

LA91A:  lda     $05D5
        sec
        sbc     #$01
        sta     $051A
        lda     #$D6
        sta     $DA
        lda     #$05
        sta     $DB
        rts

LA92C:  lda     $05E0
        sec
        sbc     #$01
        sta     $051A
        lda     #$E1
        sta     $DA
        lda     #$05
        sta     $DB
        rts

LA93E:  lda     (tmp6),y
        iny
        sec
        sbc     #$30
        jsr     LA99C
        lda     #$01
        sta     $051B
        tya
        pha
        ldy     #$05
LA950:  lda     $051C,y
        dey
        cmp     #$30
        bne     LA963
        lda     $051B
        beq     LA961
        cpy     #$FF
        bne     LA950
LA961:  lda     #$30
LA963:  sta     ppu_queue,x
        inx
        lda     #$00
        sta     $051B
        dec     tmp4
        bne     LA990
        lda     tmp4+1
        beq     LA998
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp2
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
LA990:  cpy     #$FF
        bne     LA950
        pla
        tay
        clc
        rts

LA998:  pla
        tay
        sec
        rts

LA99C:  cmp     #$00
        beq     LA9A4
        cmp     #$01
        beq     LA9B9
LA9A4:  lda     population
        sta     $0517
        lda     population+1
        sta     $0518
        lda     population+2
        sta     $0519
        jmp     LA9C8

LA9B9:  lda     #$10
        sta     $0517
        lda     #$27
        sta     $0518
        lda     #$00
        sta     $0519
LA9C8:  tya
        pha
        ldy     #$05
LA9CC:  lda     #$00
        sta     $051C,y
LA9D1:  sec
        lda     $0517
        sbc     LAA25,y
        sta     $0517
        lda     $0518
        sbc     LAA2B,y
        sta     $0518
        lda     $0519
        sbc     LAA31,y
        sta     $0519
        bcc     LA9FA
        lda     $051C,y
        clc
        adc     #$01
        sta     $051C,y
        bne     LA9D1
LA9FA:  clc
        lda     $0517
        adc     LAA25,y
        sta     $0517
        lda     $0518
        adc     LAA2B,y
        sta     $0518
        lda     $0519
        adc     LAA31,y
        sta     $0519
        lda     $051C,y
        clc
        adc     #$30
        sta     $051C,y
        dey
        bpl     LA9CC
        pla
        tay
        rts

LAA25:  .byte   $01,$0A,$64,$E8,$10,$A0
LAA2B:  .byte   $00,$00,$00,$03,$27,$86
LAA31:  .byte   $00,$00,$00,$00,$00,$01
LAA37:  ldx     #$0F
        lda     banner_number
        cmp     #$02
        beq     LAA5A
        ldx     #$01
        cmp     #$0B
        beq     LAA5A
        cmp     #$15
        beq     LAA6D
        cmp     #$0D
        bcc     LAA6D
        cmp     #$1B
        bcs     LAA6D
        sec
        sbc     #$0B
        tax
        cpx     #$0B
        bcc     LAA5A
        dex
LAA5A:  txa
        pha
        ldx     #$FF
        ldy     #$04
LAA60:  inx
        lda     $0616,x
        beq     LAA69
        dey
        bne     LAA60
LAA69:  pla
        sta     $0616,x
LAA6D:  rts

LAA6E:  lda     banner_number
        cmp     #$0C
        beq     LAA79
        cmp     #$15
        beq     LAA85
        rts

LAA79:  lda     #$0A
        jsr     LAA91
        sta     $0614
        stx     $0615
        rts

LAA85:  lda     #$01
        jsr     LAA91
        sta     $0612
        stx     $0613
        rts

LAA91:  ldx     sim_year+1
        clc
        adc     sim_year
        lda     sim_year
        bcc     LAA9E
        inx
LAA9E:  rts

LAA9F:  jsr     LACC6
        bcs     LAA9F
        lda     #$00
        sta     tmp0
LAAA8:  lda     tmp0
        pha
        jsr     LAAC0
        jsr     LAB13
        jsr     WaitForNmi
        pla
        sta     tmp0
        inc     tmp0
        lda     tmp0
        cmp     #$15
        bcc     LAAA8
        rts

LAAC0:  lda     $3E
        lsr     a
        clc
        adc     tmp0
        cmp     #$1E
        bcc     LAACC
        sbc     #$1E
LAACC:  sta     tmp0+1
        lda     $3D
        lsr     a
        clc
        adc     #$07
        cmp     #$20
        bcc     LAADA
        sbc     #$20
LAADA:  sta     tmp2
        lda     #$20
        sec
        sbc     tmp2
        cmp     #$19
        bcs     LAAF0
        sta     tmp2+1
        lda     #$19
        sec
        sbc     tmp2+1
        sta     tmp4
        bne     LAAF8
LAAF0:  lda     #$19
        sta     tmp2+1
        lda     #$00
        sta     tmp4
LAAF8:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2
        sta     tmp0+1
        txa
        adc     #$00
        sta     tmp2
        rts

LAB13:  ldx     tmp0
        ldy     LABB7,x
        sty     tmp6+1
        ldx     ppu_queue_write
        lda     tmp2+1
        sta     tmp4+1
        lda     tmp4
        sta     tmp6
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     tmp2
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        sta     ppu_queue,x
        inx
LAB38:  lda     LAC49,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4+1
        bne     LAB38
        lda     tmp6
        beq     LAB67
        sta     tmp4+1
        lda     #$00
        sta     tmp6
        lda     tmp0+1
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp2
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        sta     ppu_queue,x
        inx
        jmp     LAB38

LAB67:  ldy     tmp6+1
        stx     tmp6+1
        ldx     ram_queue_write
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     tmp2
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
LAB81:  lda     LABCC,y
        iny
        sta     ram_queue,x
        inx
        dec     tmp2+1
        bne     LAB81
        lda     tmp4
        beq     LABB0
        sta     tmp2+1
        lda     #$00
        sta     tmp4
        lda     tmp0+1
        and     #$E0
        sta     ram_queue,x
        inx
        lda     tmp2
        ora     #$5C
        sta     ram_queue,x
        inx
        lda     tmp2+1
        sta     ram_queue,x
        inx
        jmp     LAB81

LABB0:  ldy     tmp6+1
        sty     ppu_queue_write
        stx     ram_queue_write
        rts

LABB7:  .byte   $00,$19,$19,$32,$4B,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$64
LABCC:  .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$58,$58,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$58,$58,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
        .byte   $58,$58,$58,$58,$58
LAC49:  .byte   $C0,$C1,$C1,$C1,$C1,$C1,$C1,$C1
        .byte   $C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1
        .byte   $C1,$C1,$C1,$C1,$C1,$C1,$C1,$C1
        .byte   $C2,$D0,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$D2,$D0,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$D2,$D0,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$D2,$E0,$E1,$E1,$E1
        .byte   $E1,$E1,$E1,$E1,$E1,$E1,$E1,$E1
        .byte   $E1,$E1,$E1,$E1,$E1,$E1,$E1,$E1
        .byte   $E1,$E1,$E1,$E1,$E2
LACC6:  lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     LACD4
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     LACD4
        clc
        rts

LACD4:  sec
        rts

        .byte   $A5,$40,$F0,$01,$60,$AD,$3C,$05
        .byte   $D0,$06,$8D,$3D,$05,$8D,$3A,$05
        .byte   $AD,$3A,$05,$29,$07,$F0,$20,$AD
        .byte   $3A,$05,$18,$69,$02,$8D,$3A,$05
        .byte   $AD,$3C,$05,$AE,$3B,$05,$DD,$A5
        .byte   $AD,$90,$0B,$A9,$00,$8D,$39,$05
        .byte   $8D,$3C,$05,$8D,$37,$05,$60,$AD
        .byte   $37,$05,$C9,$03,$D0,$1C,$AD,$0A
        .byte   $06,$29,$10,$F0,$06,$A9,$84,$A2
        .byte   $BC,$D0,$04,$A9,$A0,$A2,$BC,$85
        .byte   $15,$86,$16,$A9,$01,$8D,$3B,$05
        .byte   $D0,$0D,$AE,$3B,$05,$BD,$B5,$BC
        .byte   $85,$15,$BD,$CE,$BC,$85,$16,$A5
        .byte   $3E,$4A,$18,$69,$1B,$C9,$1E,$90
        .byte   $02,$E9,$1E,$A2,$20,$8E,$06,$52
        .byte   $8D,$05,$52,$AD,$05,$52,$AE,$06
        .byte   $52,$85,$17,$AD,$3C,$05,$29,$1F
        .byte   $18,$65,$17,$EE,$3C,$05,$85,$17
        .byte   $8A,$69,$20,$85,$18,$A6,$0D,$CA
        .byte   $CA,$CA,$CA,$86,$0D,$AC,$3D,$05
        .byte   $A5,$17,$9D,$00,$03,$E8,$A5,$18
        .byte   $9D,$00,$03,$E8,$A9,$01,$9D,$00
        .byte   $03,$E8,$B1,$15,$C9,$FF,$F0,$10
        .byte   $9D,$00,$03,$EE,$3D,$05,$AD,$3A
        .byte   $05,$18,$69,$02,$8D,$3A,$05,$60
        .byte   $A9,$DF,$9D,$00,$03,$D0,$EF,$3D
        .byte   $3C,$3C,$33,$36,$33,$3A,$3C,$3C
        .byte   $41,$43,$43,$48,$49,$3D,$3F,$33
        .byte   $32,$2F,$34,$39,$38,$32,$44,$36
LADBE:  jsr     LADC8
        jsr     LAE67
        jsr     LAEBA
        rts

LADC8:  ldx     #$00
        jsr     LADD7
        lda     #$DF
        sta     $0700,x
        inx
        jsr     LAE20
        rts

LADD7:  lda     sim_year
        ldy     sim_year+1
        sta     tmp0
        sty     tmp0+1
        lda     #$04
        sta     tmp2
        ldy     #$00
LADE7:  jsr     LADF5
        sta     $0700,x
        inx
        iny
        iny
        dec     tmp2
        bne     LADE7
        rts

LADF5:  lda     #$00
        sta     tmp2+1
LADF9:  lda     tmp0
        sec
        sbc     LAE3B,y
        sta     tmp0
        lda     tmp0+1
        sbc     LAE3C,y
        sta     tmp0+1
        bcc     LAE0E
        inc     tmp2+1
        bne     LADF9
LAE0E:  lda     tmp0
        clc
        adc     LAE3B,y
        sta     tmp0
        lda     tmp0+1
        adc     LAE3C,y
        sta     tmp0+1
        lda     tmp2+1
        rts

LAE20:  lda     sim_month
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        tay
        lda     #$03
        sta     tmp0
LAE2E:  lda     LAE43,y
        iny
        sta     $0700,x
        inx
        dec     tmp0
        bne     LAE2E
        rts

LAE3B:  .byte   $E8
LAE3C:  .byte   $03,$64,$00,$0A,$00,$01,$00
LAE43:  .byte   $13,$0A,$17,$0F,$0E,$0B,$16,$0A
        .byte   $1B,$0A,$19,$1B,$16,$0A,$22,$13
        .byte   $1E,$17,$13,$1E,$15,$0A,$1E,$10
        .byte   $1C,$0E,$19,$18,$0C,$1D,$17,$18
        .byte   $1F,$0D,$0E,$0C
LAE67:  lda     $3E
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     LAE73
        sbc     #$1E
LAE73:  sta     tmp0+1
        lda     $3D
        lsr     a
        clc
        adc     #$16
        cmp     #$20
        bcc     LAE81
        sbc     #$20
LAE81:  sta     tmp0
        clc
        adc     #$07
        cmp     #$20
        bcc     LAE97
        sbc     #$1F
        sta     tmp2+1
        lda     #$08
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     LAE9F
LAE97:  lda     #$08
        sta     tmp2
        lda     #$00
        sta     tmp2+1
LAE9F:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     LAEB5
        inx
LAEB5:  sta     tmp0
        stx     tmp0+1
        rts

LAEBA:  ldx     ppu_queue_write
        ldy     #$00
        lda     tmp2
        sta     tmp4
        lda     tmp2+1
        sta     tmp4+1
        lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
LAEDA:  lda     $0700,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     LAEDA
        lda     tmp4+1
        beq     LAF09
        sta     tmp4
        lda     #$00
        sta     tmp4+1
        lda     tmp0
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp4
        sta     ppu_queue,x
        inx
        jmp     LAEDA

LAF09:  stx     ppu_queue_write
        rts

        .byte   $A6,$10,$A5,$00,$9D,$00,$04,$E8
        .byte   $A5,$01,$09,$5C,$9D,$00,$04,$E8
        .byte   $A5,$02,$9D,$00,$04,$E8,$A9,$02
        .byte   $9D,$00,$04,$E8,$C6,$02,$D0,$F6
        .byte   $A5,$03,$F0,$1F,$85,$02,$A9,$00
        .byte   $85,$03,$A5,$00,$29,$E0,$9D,$00
        .byte   $04,$E8,$A5,$01,$09,$5C,$9D,$00
        .byte   $04,$E8,$A5,$02,$9D,$00,$04,$E8
        .byte   $4C,$22,$AF,$86,$10,$60
LAF52:  txa
        pha
        lda     #$01
        sta     $40
        jsr     HideAllSprites
        jsr     WaitForNmi
        pla
        tax
        cpx     #$00
        bne     LAF72
        lda     #$01
        sta     sfx_request
        farcall $AFA0, $00, $F3
        jmp     LAF9B

LAF72:  dex
        bne     LAF7F
        farcall $B0F8, $00, $F3
        jmp     LAF9B

LAF7F:  dex
        bne     LAF90
        lda     #$01
        sta     sfx_request
        farcall $B1BA, $00, $F3
        jmp     LAF9B

LAF90:  lda     #$01
        sta     sfx_request
        farcall $B196, $00, $F3
LAF9B:  lda     #$00
        sta     $40
        rts

LAFA0:  jsr     LB01A
        bcs     LAFBA
        jsr     LAFBC
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall $94AC, $FC, $FD
        jsr     SetDefaultChrBanks
        sec
        rts

LAFBA:  clc
        rts

LAFBC:  dec     bankswitch_lock
        jsr     WramWriteEnable
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        lda     #$DF
        sta     tmp2
        lda     #$88
        sta     tmp2+1
        ldy     #$00
LAFD3:  lda     (tmp0),y
        sta     (tmp2),y
        inc     tmp0
        bne     LAFDD
        inc     tmp0+1
LAFDD:  inc     tmp2
        bne     LAFE3
        inc     tmp2+1
LAFE3:  lda     tmp0
        cmp     #$90
        bne     LAFD3
        lda     tmp0+1
        cmp     #$76
        bne     LAFD3
        ldx     #$00
LAFF1:  lda     $87ED,x
        sta     $8867,x
        inx
        cpx     #$78
        bne     LAFF1
        ldx     #$00
LAFFE:  lda     $05B4,x
        sta     $9F6F,x
        inx
        cpx     #$80
        bne     LAFFE
        lda     #$01
        sta     $05A8
        sta     $9FEF
        jsr     StoreSaveChecksum
        jsr     WramWriteDisable
        inc     bankswitch_lock
        rts

LB01A:  lda     #$01
        sta     $89
        lda     #$0B
        sta     $8B
        lda     #$09
        sta     $94
        lda     #$0C
        sta     $96
LB02A:  lda     #$80
        sta     LoadPalette
        lda     #$01
        sta     $050A
        jsr     WaitForNmi
        lda     #$FF
        sta     bankswitch_lock
        lda     #$00
        sta     $0505
        farcall $943F, $FC, $FD
LB047:  lda     #$00
        sta     oam_used
        jsr     WaitForNmi
        lda     #$37
        sta     MMC5_CHR_BANK3
        jsr     LB0C0
        lda     pad1_pressed
        and     #$80
        bne     LB07B
        lda     pad1_pressed
        and     #$40
        bne     LB09C
        lda     pad1_pressed
        and     #$0F
        beq     LB047
        lda     #$40
        sta     sfx2_request
        lda     $0505
        beq     LB076
        dec     $0505
        beq     LB047
LB076:  inc     $0505
        bne     LB047
LB07B:  lda     $0505
        bne     LB097
        jsr     HideAllSprites
        jsr     LB0DD
        lda     #$20
        sta     sfx2_request
        lda     #$18
        sta     tmp0
LB08E:  jsr     WaitForNmi
        dec     tmp0
        bne     LB08E
        clc
        rts

LB097:  lda     #$00
        pha
        beq     LB09F
LB09C:  lda     #$FF
        pha
LB09F:  jsr     HideAllSprites
        jsr     LB0E5
        lda     #$20
        sta     sfx2_request
        jsr     HideAllSprites
        lda     #$00
        sta     bankswitch_lock
        jsr     WaitForNmi
        farcall $94AC, $FC, $FD
        jsr     SetDefaultChrBanks
        pla
        sec
        rts

LB0C0:  lda     #$00
        ldx     $0505
        beq     LB0C9
        lda     #$30
LB0C9:  clc
        adc     #$78
        sta     $4B
        lda     #$90
        sta     $4C
        lda     #$00
        sta     $4A
        lda     #$00
        sta     $49
        jmp     DrawMetaspriteFlip

LB0DD:  lda     #$0C
        sta     $4A
        lda     #$60
        bne     LB0EB
LB0E5:  lda     #$0D
        sta     $4A
        lda     #$90
LB0EB:  sta     $4B
        lda     #$88
        sta     $4C
        lda     #$00
        sta     $49
        jmp     DrawMetaspriteFlip

LB0F8:  lda     $05A8
        bne     LB103
        lda     #$02
        sta     sfx_request
        bne     LB12E
LB103:  lda     #$00
        sta     start_type
        lda     #$01
        sta     sfx_request
        jsr     LB130
        bcs     LB12E
        jsr     LoadCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall $94AC, $FC, $FD
        jsr     SetDefaultChrBanks
        jsr     FadeOut
        tsx
        txa
        clc
        adc     #$10
        tax
        txs
LB12E:  clc
        rts

LB130:  lda     #$01
        sta     $89
        lda     #$10
        sta     $8B
        lda     #$09
        sta     $94
        lda     #$0C
        sta     $96
        jmp     LB02A

; Far-called by InitNewGame (bank $0A) with PRG RAM bank 0 at $8000: copies the saved map ($88DF) into city_map and power_bitmap, then two smaller blocks
LoadCity:
        dec     bankswitch_lock
        jsr     WramWriteEnable
        lda     #$DF
        sta     tmp0
        lda     #$88
        sta     tmp0+1
        lda     #$00
        sta     tmp2
        lda     #$60
        sta     tmp2+1
        ldy     #$00
LB15A:  lda     (tmp0),y
        sta     (tmp2),y
        inc     tmp0
        bne     LB164
        inc     tmp0+1
LB164:  inc     tmp2
        bne     LB16A
        inc     tmp2+1
LB16A:  lda     tmp2
        cmp     #$90
        bne     LB15A
        lda     tmp2+1
        cmp     #$76
        bne     LB15A
        ldx     #$00
LB178:  lda     $8867,x
        sta     $87ED,x
        inx
        cpx     #$78
        bne     LB178
        ldx     #$00
LB185:  lda     $9F6F,x
        sta     $05B4,x
        inx
        cpx     #$80
        bne     LB185
        jsr     WramWriteDisable
        inc     bankswitch_lock
        rts

LB196:  jsr     LB01A
        bcc     LB1A1
        cmp     #$FF
        bne     LB1B7
        clc
        rts

LB1A1:  jsr     LAFBC
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall $94AC, $FC, $FD
        jsr     SetDefaultChrBanks
        jsr     FadeOut
LB1B7:  jmp     LB1E8

LB1BA:  jsr     LB01A
        bcc     LB1C5
        cmp     #$FF
        bne     LB1D8
        clc
        rts

LB1C5:  jsr     LAFBC
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall $94AC, $FC, $FD
        jsr     SetDefaultChrBanks
LB1D8:  lda     #$00
        sta     $0583
        jsr     FadeOut
        tsx
        txa
        clc
        adc     #$10
        tax
        txs
        rts

LB1E8:  lda     #$80
        sta     music_request
        lda     #$00
        sta     ppuctrl_shadow
        sta     PPUCTRL
        sta     ppumask_shadow
        sta     PPUMASK
        sta     $0582
        lda     #$80
        sta     $012D
        lda     #$53
        sta     MMC5_CHR_BANK3
        jsr     LB23A
        jsr     LB278
        lda     #$13
        sta     $050C
        lda     #$0B
        sta     $050B
        lda     #$80
        sta     ppuctrl_shadow
        sta     PPUCTRL
        lda     #$1E
        sta     ppumask_shadow
        sta     PPUMASK
        jsr     FadeIn
        jsr     LB2D0
LB229:  lda     #$FF
        sta     $0106
        jsr     WaitForNmi
        jsr     LB2D0
        jsr     HideUnusedSprites
        jmp     LB229

LB23A:  lda     #$20
        ldx     #$00
        sta     PPUADDR
        stx     PPUADDR
        ldy     #$1E
        lda     #$20
LB248:  ldx     #$20
LB24A:  sta     PPUDATA
        dex
        bne     LB24A
        dey
        bne     LB248
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp0
        ldy     #$00
        ldx     #$04
        lda     #$59
LB266:  sta     (tmp0),y
        iny
        bne     LB266
        dex
        beq     LB272
        inc     tmp0+1
        bne     LB266
LB272:  lda     #$01
        sta     MMC5_EXRAM_MODE
        rts

LB278:  lda     #$AC
        sta     tmp0
        lda     #$B2
        sta     tmp0+1
        ldy     #$00
        lda     #$21
        ldx     #$E6
        sta     PPUADDR
        stx     PPUADDR
LB28C:  lda     (tmp0),y
        bmi     LB296
        sta     PPUDATA
        iny
        bne     LB28C
LB296:  iny
        lda     #$22
        ldx     #$26
        sta     PPUADDR
        stx     PPUADDR
LB2A1:  lda     (tmp0),y
        bmi     LB2AB
        sta     PPUDATA
        iny
        bne     LB2A1
LB2AB:  rts

        .byte   $54,$75,$72,$6E,$20,$6F,$66,$66
        .byte   $20,$70,$6F,$77,$65,$72,$20,$73
        .byte   $77,$69,$74,$63,$68,$FF,$77,$69
        .byte   $74,$68,$20,$72,$65,$73,$65,$74
        .byte   $2E,$2E,$2E,$FF
LB2D0:  lda     #$78
        sta     $4B
        lda     #$40
        sta     $4C
        lda     #$A2
        sta     $4A
        jsr     DrawMetaspriteFlip
        lda     $0582
        ldx     #$00
LB2E4:  cmp     LB30F,x
        bcc     LB2ED
        inx
        inx
        bcs     LB2E4
LB2ED:  lda     LB310,x
        cmp     #$FF
        beq     LB301
        sta     $4A
        lda     #$78
        sta     $4B
        lda     #$48
        sta     $4C
        jsr     DrawMetaspriteFlip
LB301:  ldx     $0582
        inx
        cpx     #$52
        bcc     LB30B
        ldx     #$00
LB30B:  stx     $0582
        rts

LB30F:  .byte   $0A
LB310:  .byte   $A3,$16,$A4,$24,$A5,$34,$A6,$3F
        .byte   $A7,$42,$A8,$52,$FF
LB31D:  lda     #$FF
        sta     bankswitch_lock
        lda     $012B
        sta     rng_state
        lda     $012C
        sta     rng_state+1
        rol     rng_state
        rol     rng_state+1
        rol     a
        rol     rng_state
        rol     rng_state+1
        rol     a
        rol     rng_state
        rol     rng_state+1
        rol     a
        adc     $012B
        sta     rng_state+2
        jsr     NextRandom
        jsr     NextRandom
        jsr     NextRandom
        cmp     #$2B
        bcs     LB354
        jsr     LB371
        lda     #$00
        sta     bankswitch_lock
        rts

LB354:  jsr     LB460
        jsr     LB481
        jsr     LB49E
        jsr     LB5BB
        jsr     LB8BD
        jsr     LBA07
        jsr     LB53E
        jsr     LB9C9
        lda     #$00
        sta     bankswitch_lock
        rts

LB371:  lda     #$4B
        sta     $0573
        sta     $0574
LB379:  lda     #$02
        ldx     $0573
        cpx     #$02
        bcc     LB393
        cpx     #$4A
        bcs     LB393
        ldx     $0574
        cpx     #$02
        bcc     LB393
        cpx     #$4A
        bcs     LB393
        lda     #$00
LB393:  jsr     LB43D
        dec     $0574
        bpl     LB379
        dec     $0573
        bmi     LB3A8
        lda     #$4B
        sta     $0574
        jmp     LB379

LB3A8:  lda     #$00
        sta     $0573
LB3AD:  ldx     #$09
        jsr     LBA53
        sta     $0576
        lda     $0573
        sta     $0575
        jsr     LB731
        ldx     #$09
        jsr     LBA53
        sta     tmp0
        lda     #$47
        sec
        sbc     tmp0
        sta     $0576
        jsr     LB731
        lda     #$00
        sta     $0576
        jsr     LB731
        lda     #$48
        sta     $0576
        jsr     LB731
        ldx     $0573
        inx
        inx
        stx     $0573
        cpx     #$4C
        bcc     LB3AD
        lda     #$00
        sta     $0574
LB3F1:  ldx     #$09
        jsr     LBA53
        sta     $0575
        lda     $0574
        sta     $0576
        jsr     LB731
        ldx     #$09
        jsr     LBA53
        sta     tmp0
        lda     #$47
        sec
        sbc     tmp0
        sta     $0575
        jsr     LB731
        lda     #$00
        sta     $0575
        jsr     LB731
        lda     #$48
        sta     $0575
        jsr     LB731
        ldx     $0574
        inx
        inx
        stx     $0574
        cpx     #$4C
        bcc     LB3F1
        jsr     LB8BD
        jsr     LBA07
        jsr     LB53E
        jsr     LB9C9
        rts

LB43D:  pha
        lda     $0574
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0573
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        pla
        sta     (tmp0),y
        rts

LB460:  lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
LB46A:  lda     #$00
        sta     (tmp0),y
        inc     tmp0
        bne     LB474
        inc     tmp0+1
LB474:  lda     tmp0+1
        cmp     #$76
        bcc     LB46A
        lda     tmp0
        cmp     #$90
        bcc     LB46A
        rts

LB481:  ldx     #$19
        jsr     LBA53
        clc
        adc     #$1A
        sta     $0573
        sta     $0575
        ldx     #$19
        jsr     LBA53
        clc
        adc     #$1A
        sta     $0574
        sta     $0576
        rts

LB49E:  ldx     #$04
        jsr     LBA53
        sta     $057F
        sta     $057E
        jsr     LB4DE
        lda     $0573
        sta     $0575
        lda     $0574
        sta     $0576
        lda     $057F
        eor     #$04
        sta     $057F
        sta     $057E
        jsr     LB4DE
        lda     $0573
        sta     $0575
        lda     $0574
        sta     $0576
        ldx     #$04
        jsr     LBA53
        sta     $057F
        jsr     LB50E
        rts

LB4DE:  jsr     LB7DF
        bcs     LB50D
        jsr     LB66E
        jsr     NextRandom
        and     #$01
        beq     LB4F0
        inc     $057E
LB4F0:  jsr     NextRandom
        and     #$01
        beq     LB4FA
        dec     $057E
LB4FA:  jsr     NextRandom
        cmp     #$18
        bcs     LB507
        lda     $057F
        sta     $057E
LB507:  jsr     LB63E
        jmp     LB4DE

LB50D:  rts

LB50E:  jsr     LB7DF
        bcs     LB53D
        jsr     LB731
        jsr     NextRandom
        and     #$01
        beq     LB520
        inc     $057E
LB520:  jsr     NextRandom
        and     #$01
        beq     LB52A
        dec     $057E
LB52A:  jsr     NextRandom
        cmp     #$14
        bcs     LB537
        lda     $057F
        sta     $057E
LB537:  jsr     LB63E
        jmp     LB50E

LB53D:  rts

LB53E:  ldx     #$32
        jsr     LBA53
        clc
        adc     #$17
        sta     $057C
LB549:  ldx     #$4C
        jsr     LBA53
        sta     $0575
        ldx     #$4C
        jsr     LBA53
        sta     $0576
        jsr     LB568
        dec     $057C
        bne     LB549
        jsr     LB802
        jsr     LB802
        rts

LB568:  ldx     #$3C
        jsr     LBA53
        clc
        adc     #$17
        sta     $057D
        lda     $0575
        sta     $0577
        lda     $0576
        sta     $0578
LB57F:  ldx     #$08
        jsr     LBA53
        sta     $057E
        jsr     LB61E
        jsr     LB7CD
        bcs     LB5BA
        lda     $0578
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0577
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        bne     LB5B5
        lda     #$05
        sta     (tmp0),y
LB5B5:  dec     $057D
        bne     LB57F
LB5BA:  rts

LB5BB:  ldx     #$05
        jsr     LBA53
        tax
        inx
        stx     $0580
LB5C5:  ldx     #$3E
        jsr     LBA53
        clc
        adc     #$03
        sta     $0575
        ldx     #$3E
        jsr     LBA53
        clc
        adc     #$03
        sta     $0576
        ldx     #$06
        jsr     LBA53
        adc     #$01
        sta     $0581
LB5E5:  ldx     #$07
        jsr     LBA53
        sec
        sbc     #$03
        clc
        adc     $0575
        sta     $0577
        ldx     #$07
        jsr     LBA53
        sec
        sbc     #$03
        clc
        adc     $0576
        sta     $0578
        jsr     NextRandom
        cmp     #$34
        bcc     LB610
        jsr     LB731
        jmp     LB613

LB610:  jsr     LB66E
LB613:  dec     $0581
        bne     LB5E5
        dec     $0580
        bne     LB5C5
        rts

LB61E:  lda     $057E
        and     #$07
        sta     $057E
        ldx     $057E
        lda     $0577
        clc
        adc     LB65E,x
        sta     $0577
        lda     $0578
        clc
        adc     LB666,x
        sta     $0578
        rts

LB63E:  lda     $057E
        and     #$07
        sta     $057E
        ldx     $057E
        lda     $0575
        clc
        adc     LB65E,x
        sta     $0575
        lda     $0576
        clc
        adc     LB666,x
        sta     $0576
        rts

LB65E:  .byte   $00,$01,$01,$01,$00,$FF,$FF,$FF
LB666:  .byte   $FF,$FF,$00,$01,$01,$01,$00,$FF
LB66E:  lda     #$00
        sta     $0579
LB673:  ldx     $0579
        lda     $0575
        clc
        adc     LB6CF,x
        sta     $0577
        lda     $0576
        clc
        adc     LB700,x
        sta     $0578
        lda     LB69E,x
        beq     LB692
        jsr     LB791
LB692:  ldx     $0579
        inx
        stx     $0579
        cpx     #$31
        bcc     LB673
        rts

LB69E:  .byte   $00,$00,$03,$03,$03,$00,$00,$00
        .byte   $03,$02,$02,$02,$03,$00,$03,$02
        .byte   $02,$02,$02,$02,$03,$03,$02,$02
        .byte   $04,$02,$02,$03,$03,$02,$02,$02
        .byte   $02,$02,$03,$00,$03,$02,$02,$02
        .byte   $03,$00,$00,$00,$03,$03,$03,$00
        .byte   $00
LB6CF:  .byte   $00,$01,$02,$03,$04,$05,$06,$00
        .byte   $01,$02,$03,$04,$05,$06,$00,$01
        .byte   $02,$03,$04,$05,$06,$00,$01,$02
        .byte   $03,$04,$05,$06,$00,$01,$02,$03
        .byte   $04,$05,$06,$00,$01,$02,$03,$04
        .byte   $05,$06,$00,$01,$02,$03,$04,$05
        .byte   $06
LB700:  .byte   $00,$00,$00,$00,$00,$00,$00,$01
        .byte   $01,$01,$01,$01,$01,$01,$02,$02
        .byte   $02,$02,$02,$02,$02,$03,$03,$03
        .byte   $03,$03,$03,$03,$04,$04,$04,$04
        .byte   $04,$04,$04,$05,$05,$05,$05,$05
        .byte   $05,$05,$06,$06,$06,$06,$06,$06
        .byte   $06
LB731:  lda     #$00
        sta     $057A
LB736:  ldx     $057A
        lda     $0575
        clc
        adc     LB771,x
        sta     $0577
        lda     $0576
        clc
        adc     LB781,x
        sta     $0578
        lda     LB761,x
        beq     LB755
        jsr     LB791
LB755:  ldx     $057A
        inx
        stx     $057A
        cpx     #$10
        bcc     LB736
        rts

LB761:  .byte   $00,$03,$03,$00,$03,$02,$02,$03
        .byte   $03,$02,$02,$03,$00,$03,$03,$00
LB771:  .byte   $00,$01,$02,$03,$00,$01,$02,$03
        .byte   $00,$01,$02,$03,$00,$01,$02,$03
LB781:  .byte   $00,$00,$00,$00,$01,$01,$01,$01
        .byte   $02,$02,$02,$02,$03,$03,$03,$03
LB791:  pha
        jsr     LB7CD
        bcs     LB7C7
        lda     $0578
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0577
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        beq     LB7C9
        cmp     #$04
        beq     LB7C7
        cmp     #$02
        bne     LB7C9
        pla
        cmp     #$04
        beq     LB7CA
        rts

LB7C7:  pla
        rts

LB7C9:  pla
LB7CA:  sta     (tmp0),y
        rts

LB7CD:  lda     $0577
        cmp     #$4C
        bcs     LB7DD
        lda     $0578
        cmp     #$4C
        bcs     LB7DD
        clc
        rts

LB7DD:  sec
        rts

LB7DF:  lda     $0575
        bpl     LB7EA
        cmp     #$FC
        bcc     LB800
        bcs     LB7EE
LB7EA:  cmp     #$4A
        bcs     LB800
LB7EE:  lda     $0576
        bpl     LB7F9
        cmp     #$FC
        bcc     LB800
        clc
        rts

LB7F9:  cmp     #$4A
        bcs     LB800
        bcs     LB800
        rts

LB800:  sec
        rts

LB802:  lda     #$00
        sta     $0575
        sta     $0576
LB80A:  lda     $0576
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0575
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        bmi     LB88D
        beq     LB88D
        lda     #$00
        sta     $057B
        sty     tmp4
LB835:  ldy     tmp4
        cpy     #$04
        bcs     LB883
        lda     $0575
        clc
        adc     LB9B1,y
        sta     $0577
        lda     $0576
        clc
        adc     LB9B5,y
        sta     $0578
        jsr     LB7CD
        bcs     LB87B
        lda     $0578
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0577
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        bmi     LB87B
        beq     LB87B
        sec
        bcs     LB87C
LB87B:  clc
LB87C:  rol     $057B
        inc     tmp4
        bne     LB835
LB883:  ldx     $057B
        lda     LB8AD,x
        ldy     #$00
        sta     (tmp0),y
LB88D:  inc     $0575
        lda     $0575
        cmp     #$4C
        bcs     LB89A
        jmp     LB80A

LB89A:  inc     $0576
        lda     $0576
        cmp     #$4C
        bcs     LB8AC
        lda     #$00
        sta     $0575
        jmp     LB80A

LB8AC:  rts

LB8AD:  .byte   $00,$00,$00,$00,$00,$16,$10,$13
        .byte   $00,$18,$12,$15,$00,$17,$11,$14
LB8BD:  lda     #$00
        sta     $0575
        sta     $0576
LB8C5:  lda     $0576
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0575
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        cmp     #$03
        beq     LB8EC
        jmp     LB991

LB8EC:  lda     #$00
        sta     $057B
        sty     tmp4
LB8F3:  ldy     tmp4
        cpy     #$04
        bcc     LB8FC
        jmp     LB987

LB8FC:  lda     $0575
        clc
        adc     LB9B1,y
        sta     $0577
        lda     $0576
        clc
        adc     LB9B5,y
        sta     $0578
        jsr     LB7CD
        bcc     LB957
        ldy     tmp4
        lda     LB9B1,y
        eor     #$FF
        clc
        adc     #$01
        clc
        adc     $0575
        sta     $0577
        lda     LB9B5,y
        eor     #$FF
        clc
        adc     #$01
        clc
        adc     $0576
        sta     $0578
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0577
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        bne     LB97C
        sec
        bcs     LB97D
LB957:  lda     $0578
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     $0577
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        beq     LB97C
        sec
        bcs     LB97D
LB97C:  clc
LB97D:  rol     $057B
        inc     tmp4
        beq     LB987
        jmp     LB8F3

LB987:  ldx     $057B
        lda     LB9B9,x
        ldy     #$00
        sta     (tmp0),y
LB991:  inc     $0575
        lda     $0575
        cmp     #$4C
        bcs     LB99E
        jmp     LB8C5

LB99E:  inc     $0576
        lda     $0576
        cmp     #$4C
        bcs     LB9B0
        lda     #$00
        sta     $0575
        jmp     LB8C5

LB9B0:  rts

LB9B1:  .byte   $FF,$01,$00,$00
LB9B5:  .byte   $00,$00,$01,$FF
LB9B9:  .byte   $00,$00,$00,$07,$00,$15,$10,$13
        .byte   $00,$17,$12,$14,$07,$16,$11,$07
LB9C9:  lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
LB9D3:  lda     (tmp0),y
        bmi     LB9E8
        beq     LB9FB
        clc
        adc     #$BE
        pha
        jsr     NextRandom
        lsr     a
        pla
        bcs     LB9E6
        adc     #$09
LB9E6:  sta     (tmp0),y
LB9E8:  inc     tmp0
        bne     LB9EE
        inc     tmp0+1
LB9EE:  lda     tmp0+1
        cmp     #$76
        bcc     LB9D3
        lda     tmp0
        cmp     #$90
        bcc     LB9D3
        rts

LB9FB:  lda     #$90
        sta     (tmp0),y
        bne     LB9E8
        lda     #$D2
        sta     (tmp0),y
        bne     LB9E8
LBA07:  lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
LBA11:  lda     (tmp0),y
        beq     LBA43
        cmp     #$02
        beq     LBA47
        cmp     #$07
        beq     LBA47
        cmp     #$04
        beq     LBA4D
        clc
        adc     #$AE
        pha
        jsr     NextRandom
        lsr     a
        pla
        bcs     LBA2E
        adc     #$08
LBA2E:  sta     (tmp0),y
LBA30:  inc     tmp0
        bne     LBA36
        inc     tmp0+1
LBA36:  lda     tmp0+1
        cmp     #$76
        bcc     LBA11
        lda     tmp0
        cmp     #$90
        bcc     LBA11
        rts

LBA43:  lda     #$90
        bne     LBA30
LBA47:  lda     #$BD
        sta     (tmp0),y
        bne     LBA30
LBA4D:  lda     #$FE
        sta     (tmp0),y
        bne     LBA30
LBA53:  jsr     NextRandom
        sta     MMC5_MUL_B
        stx     MMC5_MUL_A
        ldx     MMC5_MUL_A
        lda     MMC5_MUL_B
        rts

LBA63:  jsr     LBA70
        jsr     LBA80
        jsr     LBAFA
        jsr     LBB50
        rts

LBA70:  lda     population
        sta     tmp0
        lda     population+1
        sta     tmp0+1
        lda     population+2
        sta     tmp2
        rts

LBA80:  lda     #$00
        sta     tmp2+1
        ldy     #$00
        ldx     #$05
LBA88:  jsr     LBAAF
        cmp     #$00
        bne     LBA9E
        lda     tmp2+1
        bne     LBAA8
        cpx     #$00
        beq     LBA9E
        lda     #$DF
        sta     $0700,y
        bne     LBAA3
LBA9E:  sta     $0700,y
        dec     tmp2+1
LBAA3:  iny
        dex
        bpl     LBA88
        rts

LBAA8:  lda     #$00
        sta     $0700,y
        beq     LBAA3
LBAAF:  lda     #$00
        sta     tmp4
LBAB3:  sec
        lda     tmp0
        sbc     LBAE8,x
        sta     tmp0
        lda     tmp0+1
        sbc     LBAEE,x
        sta     tmp0+1
        lda     tmp2
        sbc     LBAF4,x
        sta     tmp2
        bcc     LBACF
        inc     tmp4
        bne     LBAB3
LBACF:  clc
        lda     tmp0
        adc     LBAE8,x
        sta     tmp0
        lda     tmp0+1
        adc     LBAEE,x
        sta     tmp0+1
        lda     tmp2
        adc     LBAF4,x
        sta     tmp2
        lda     tmp4
        rts

LBAE8:  .byte   $01,$0A,$64,$E8,$10,$A0
LBAEE:  .byte   $00,$00,$00,$03,$27,$86
LBAF4:  .byte   $00,$00,$00,$00,$00,$01
LBAFA:  lda     $3E
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     LBB06
        sbc     #$1E
LBB06:  sta     tmp0+1
        lda     $3D
        lsr     a
        clc
        adc     #$0E
        cmp     #$20
        bcc     LBB14
        sbc     #$20
LBB14:  sta     tmp0
        clc
        adc     #$05
        cmp     #$20
        bcc     LBB2A
        sbc     #$1F
        sta     tmp2+1
        lda     #$06
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     LBB32
LBB2A:  lda     #$06
        sta     tmp2
        lda     #$00
        sta     tmp2+1
LBB32:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     LBB48
        inx
LBB48:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

LBB50:  ldx     ppu_queue_write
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
LBB66:  lda     $0700,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     LBB66
        lda     tmp2+1
        beq     LBB93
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
        jmp     LBB66

LBB93:  stx     ppu_queue_write
        rts

LBB96:  lda     pad1_held
        ora     pad2_held
        and     #$CF
        cmp     #$CF
        bne     LBBA9
        lda     $0537
        ora     #$01
        sta     $0537
        rts

LBBA9:  lda     pad1_held
        and     pad2_held
        beq     LBBBF
        lda     pad1_held
        cmp     pad2_held
        beq     LBBBF
        bcc     LBBBF
        lda     $0537
        ora     #$02
        sta     $0537
LBBBF:  rts

LBBC0:  lda     $0537
        cmp     #$03
        bne     LBBCF
        lda     $060A
        eor     #$10
        sta     $060A
LBBCF:  rts

; Bumps the stored checksum so the next boot fails the check and clears save RAM, then jumps to Reset
EraseSaveAndReset:
        jsr     WramWriteEnable
        inc     $8865
        jsr     WramWriteDisable
        jmp     Reset

; Computes SaveChecksum and stores it at $8865/$8866 (PRG RAM bank 0 at $8000)
StoreSaveChecksum:
        jsr     SaveChecksum
        lda     tmp2
        sta     $8865
        lda     tmp2+1
        sta     $8866
        rts

; Called by Reset: if the checksum doesn't match, clears $8000-$9FFF and bumps $8865
CheckSaveRam:
        jsr     SaveChecksum
        lda     $8865
        cmp     tmp2
        bne     ClearSaveRam
        lda     $8866
        cmp     tmp2+1
        bne     ClearSaveRam
        lda     $9FA6
        sta     $05EB
        lda     $9FA7
        sta     $05EC
        lda     $9FEF
        sta     $05A8
        rts

ClearSaveRam:
        lda     #$80
        sta     tmp0+1
        lda     #$00
        sta     tmp0
        sta     $05A8
        tay
LBC1A:  sta     (tmp0),y
        iny
        bne     LBC1A
        inc     tmp0+1
        ldx     tmp0+1
        cpx     #$A0
        bne     LBC1A
        inc     $8865
        rts

; 16-bit CRC-style value (shift right, XOR $C005) over $8867-$9FFF and two zero bytes
SaveChecksum:
        ldy     #$00
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp2
        sty     tmp2+1
        sty     tmp0
        lda     #$88
        sta     tmp0+1
        ldy     #$67
LBC3F:  lda     (tmp0),y
        jsr     LBC56
        iny
        bne     LBC3F
        inc     tmp0+1
        lda     tmp0+1
        cmp     #$A0
        bne     LBC3F
        lda     #$00
        jsr     LBC56
        lda     #$00
LBC56:  sta     tmp6
        lda     tmp2
        sta     tmp4
        lda     tmp2+1
        sta     tmp4+1
        ldx     #$00
LBC62:  lsr     tmp6
        ror     tmp4+1
        ror     tmp4
        bcc     LBC76
        lda     tmp4
        eor     #$05
        sta     tmp4
        lda     tmp4+1
        eor     #$C0
        sta     tmp4+1
LBC76:  inx
        cpx     #$08
        bne     LBC62
        lda     tmp4
        sta     tmp2
        lda     tmp4+1
        sta     tmp2+1
        rts

        .byte   $12,$DF,$0A,$16,$DF,$10,$18,$0D
        .byte   $DF,$DF,$DF,$12,$DF,$20,$12,$1C
        .byte   $11,$DF,$22,$18,$1E,$DF,$11,$0A
        .byte   $19,$19,$22,$FF,$12,$DF,$0A,$16
        .byte   $DF,$10,$18,$0D,$DF,$DF,$DF,$0D
        .byte   $0E,$0B,$1E,$10,$DF,$18,$0F,$0F
        .byte   $FF,$E7,$05,$22,$3F,$53,$6A,$7E
        .byte   $99,$B6,$D3,$F5,$19,$3D,$66,$90
        .byte   $AE,$CE,$E2,$F5,$05,$1A,$34,$4D
        .byte   $60,$85,$BC,$BD,$BD,$BD,$BD,$BD
        .byte   $BD,$BD,$BD,$BD,$BD,$BE,$BE,$BE
        .byte   $BE,$BE,$BE,$BE,$BE,$BF,$BF,$BF
        .byte   $BF,$BF,$BF,$16,$18,$1B,$0E,$DF
        .byte   $1B,$0E,$1C,$12,$0D,$0E,$17,$1D
        .byte   $12,$0A,$15,$DF,$23,$18,$17,$0E
        .byte   $1C,$DF,$17,$0E,$0E,$0D,$0E,$0D
        .byte   $FF,$16,$18,$1B,$0E,$DF,$0C,$18
        .byte   $16,$16,$0E,$1B,$0C,$12,$0A,$15
        .byte   $DF,$23,$18,$17,$0E,$1C,$DF,$17
        .byte   $0E,$0E,$0D,$0E,$0D,$FF,$16,$18
        .byte   $1B,$0E,$DF,$12,$17,$0D,$1E,$1C
        .byte   $1D,$1B,$12,$0A,$15,$DF,$23,$18
        .byte   $17,$0E,$1C,$DF,$17,$0E,$0E,$0D
        .byte   $0E,$0D,$FF,$16,$18,$1B,$0E,$DF
        .byte   $1B,$18,$0A,$0D,$1C,$DF,$1B,$0E
        .byte   $1A,$1E,$12,$1B,$0E,$0D,$FF,$12
        .byte   $17,$0A,$0D,$0E,$1A,$1E,$0A,$1D
        .byte   $0E,$DF,$1B,$0A,$12,$15,$DF,$1C
        .byte   $22,$1C,$1D,$0E,$16,$FF,$0B,$1E
        .byte   $12,$15,$0D,$DF,$0A,$DF,$19,$18
        .byte   $20,$0E,$1B,$DF,$19,$15,$0A,$17
        .byte   $1D,$FF,$1B,$0E,$1C,$12,$0D,$0E
        .byte   $17,$1D,$1C,$DF,$0D,$0E,$16,$0A
        .byte   $17,$0D,$DF,$0A,$DF,$1C,$1D,$0A
        .byte   $0D,$12,$1E,$16,$FF,$12,$17,$0D
        .byte   $1E,$1C,$1D,$1B,$22,$DF,$1B,$0E
        .byte   $1A,$1E,$12,$1B,$0E,$1C,$DF,$0A
        .byte   $DF,$1C,$0E,$0A,$DF,$19,$18,$1B
        .byte   $1D,$FF,$0C,$18,$16,$16,$0E,$1B
        .byte   $0C,$0E,$DF,$1B,$0E,$1A,$1E,$12
        .byte   $1B,$0E,$1C,$DF,$0A,$17,$DF,$0A
        .byte   $12,$1B,$19,$18,$1B,$1D,$FF,$0C
        .byte   $12,$1D,$12,$23,$0E,$17,$1C,$DF
        .byte   $0D,$0E,$16,$0A,$17,$0D,$DF,$0A
        .byte   $DF,$0F,$12,$1B,$0E,$DF,$0D,$0E
        .byte   $19,$0A,$1B,$1D,$16,$0E,$17,$1D
        .byte   $FF,$0C,$12,$1D,$12,$23,$0E,$17
        .byte   $1C,$DF,$0D,$0E,$16,$0A,$17,$0D
        .byte   $DF,$0A,$DF,$19,$18,$15,$12,$0C
        .byte   $0E,$DF,$0D,$0E,$19,$0A,$1B,$1D
        .byte   $16,$0E,$17,$1D,$FF,$0B,$15,$0A
        .byte   $0C,$14,$18,$1E,$1D,$1C,$DF,$1B
        .byte   $0E,$19,$18,$1B,$1D,$0E,$0D,$DF
        .byte   $DF,$0C,$11,$0E,$0C,$14,$DF,$19
        .byte   $18,$20,$0E,$1B,$DF,$16,$0A,$19
        .byte   $FF,$0C,$12,$1D,$12,$23,$0E,$17
        .byte   $1C,$DF,$1E,$19,$1C,$0E,$1D,$DF
        .byte   $DF,$1D,$11,$0E,$DF,$1D,$0A,$21
        .byte   $DF,$1B,$0A,$1D,$0E,$DF,$12,$1C
        .byte   $DF,$1D,$18,$18,$DF,$11,$12,$10
        .byte   $11,$FF,$1B,$18,$0A,$0D,$1C,$DF
        .byte   $0D,$0E,$1D,$0E,$1B,$12,$18,$1B
        .byte   $0A,$1D,$12,$17,$10,$DF,$DF,$0D
        .byte   $1E,$0E,$DF,$1D,$18,$DF,$15,$0A
        .byte   $0C,$14,$DF,$18,$0F,$DF,$0F,$1E
        .byte   $17,$0D,$1C,$FF,$0F,$12,$1B,$0E
        .byte   $DF,$0D,$0E,$19,$0A,$1B,$1D,$16
        .byte   $0E,$17,$1D,$1C,$DF,$17,$0E,$0E
        .byte   $0D,$DF,$0F,$1E,$17,$0D,$12,$17
        .byte   $10,$FF,$19,$18,$15,$12,$0C,$0E
        .byte   $DF,$0D,$0E,$19,$0A,$1B,$1D,$16
        .byte   $0E,$17,$1D,$1C,$DF,$17,$0E,$0E
        .byte   $0D,$DF,$0F,$1E,$17,$0D,$12,$17
        .byte   $10,$FF,$0A,$DF,$19,$15,$0A,$17
        .byte   $0E,$DF,$11,$0A,$1C,$DF,$0C,$1B
        .byte   $0A,$1C,$11,$0E,$0D,$FF,$1C,$11
        .byte   $12,$19,$20,$1B,$0E,$0C,$14,$DF
        .byte   $1B,$0E,$19,$18,$1B,$1D,$0E,$0D
        .byte   $FF,$0A,$DF,$1D,$1B,$0A,$12,$17
        .byte   $DF,$0C,$1B,$0A,$1C,$11,$0E,$0D
        .byte   $FF,$0A,$DF,$11,$0E,$15,$12,$0C
        .byte   $18,$19,$1D,$0E,$1B,$DF,$0C,$1B
        .byte   $0A,$1C,$11,$0E,$0D,$FF,$1E,$17
        .byte   $0E,$16,$19,$15,$18,$22,$16,$0E
        .byte   $17,$1D,$DF,$1B,$0A,$1D,$0E,$DF
        .byte   $12,$1C,$DF,$11,$12,$10,$11,$FF
        .byte   $22,$18,$1E,$1B,$DF,$0C,$12,$1D
        .byte   $22,$DF,$11,$0A,$1C,$DF,$10,$18
        .byte   $17,$0E,$DF,$0B,$1B,$18,$14,$0E
        .byte   $FF,$0E,$21,$19,$15,$18,$1C,$12
        .byte   $18,$17,$DF,$0D,$0E,$1D,$0E,$0C
        .byte   $1D,$0E,$0D,$FF,$0B,$1B,$18,$20
        .byte   $17,$18,$1E,$1D,$1C,$DF,$DF,$0B
        .byte   $1E,$12,$15,$0D,$DF,$0A,$17,$18
        .byte   $1D,$11,$0E,$1B,$DF,$19,$18,$20
        .byte   $0E,$1B,$DF,$19,$15,$0A,$17,$1D
        .byte   $FF,$11,$0E,$0A,$1F,$22,$DF,$1D
        .byte   $1B,$0A,$0F,$0F,$12,$0C,$DF,$1B
        .byte   $0E,$19,$18,$1B,$1D,$0E,$0D,$FF
        .byte   $1B,$0E,$19,$18,$1B,$1D,$0E,$0D
        .byte   $FF,$00,$04,$08,$00,$00,$14,$C0
        .byte   $00,$00,$44,$0D,$00,$00,$AC,$97
        .byte   $20,$08,$77,$7A,$00,$00,$E3,$6C
        .byte   $04,$00,$4D,$5E,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$7F,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$00,$00,$21,$CC
        .byte   $00,$00,$20,$B4,$00,$20,$2F,$09
        .byte   $04,$00,$81,$20,$4B,$80,$2A,$76
        .byte   $98,$50,$27,$E0,$15,$B5,$26,$B1
        .byte   $BA,$EC,$D2,$49
