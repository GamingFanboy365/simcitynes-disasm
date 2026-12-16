; PRG bank $02 (8 KiB). Disaster icons, banner graphics banks, metasprite data.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export SetBannerChrBanks, BannerChr0, BannerChr1, BannerChr2, BannerChr3
.export DrawPresentIcons, DrawPresentIcon, NextIconRow, IconPanelTiles
.export IconPanelExram, PresentIconTilesLo, PresentIconTilesHi
.export PresentIconDestLo, PresentIconDestHi, PresentIconExramLo
.export PresentIconExramHi, PresentIconExramDestLo, PresentIconExramDestHi
.export ChoosePresentLoop

; Labels other banks may use (they are auto-imported there).

.segment "BANK02"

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
; CHR banks 0-3 for banner_number
SetBannerChrBanks:
        ldx     banner_number
        lda     BannerChr0,x
        sta     MMC5_CHR_BANK0
        lda     BannerChr1,x
        sta     MMC5_CHR_BANK1
        lda     BannerChr2,x
        sta     MMC5_CHR_BANK2
        lda     BannerChr3,x
        sta     MMC5_CHR_BANK3
        rts

BannerChr0:
        .byte   $30,$30,$30,$30,$30,$30,$30,$30
        .byte   $30,$30,$30,$30,$30,$30,$30,$30
        .byte   $30,$30,$30,$30,$30,$30,$30,$30
        .byte   $30,$30,$30,$30,$30,$30,$30,$30
        .byte   $30,$30,$30,$30
BannerChr1:
        .byte   $31,$31,$31,$31,$31,$31,$31,$31
        .byte   $31,$31,$31,$31,$31,$31,$31,$31
        .byte   $31,$31,$31,$31,$31,$31,$31,$31
        .byte   $31,$31,$31,$31,$31,$31,$31,$31
        .byte   $31,$31,$31,$31
BannerChr2:
        .byte   $32,$32,$32,$32,$32,$32,$32,$32
        .byte   $32,$32,$32,$32,$32,$32,$32,$32
        .byte   $32,$32,$32,$32,$32,$32,$32,$32
        .byte   $32,$32,$32,$32,$32,$32,$32,$32
        .byte   $32,$32,$32,$32
BannerChr3:
        .byte   $33,$33,$57,$33,$3B,$33,$33,$33
        .byte   $35,$3D,$33,$57,$33,$57,$57,$57
        .byte   $57,$57,$57,$57,$57,$33,$57,$57
        .byte   $57,$57,$57,$33,$33,$33,$33,$33
        .byte   $33,$33,$33,$33
; Copies the icon panel into work RAM, then one icon for each present waiting to be placed ($0616-$0619)
DrawPresentIcons:
        jsr     WramWriteEnable
        ldx     #$F0
@LA0B0:  lda     IconPanelTiles,x
        sta     $7D2F,x
        lda     IconPanelExram,x
        sta     $7F0F,x
        dex
        bne     @LA0B0
        ldx     #$03
@LA0C1:  lda     building_slots,x
        beq     @LA0CD
        txa
        pha
        jsr     DrawPresentIcon
        pla
        tax
@LA0CD:  dex
        bpl     @LA0C1
        jsr     WramWriteDisable
        rts

; X = slot 0-3: copies the 5x5 icon for type $0616,x (tiles and ExRAM bytes) into the WRAM panel at that slot's place
DrawPresentIcon:
        ldy     building_slots,x
        dey
        lda     PresentIconTilesLo,y
        sta     tmp0
        lda     PresentIconTilesHi,y
        sta     tmp0+1
        lda     PresentIconDestLo,x
        sta     tmp2
        lda     PresentIconDestHi,x
        sta     tmp2+1
        lda     PresentIconExramLo,y
        sta     tmp4
        lda     PresentIconExramHi,y
        sta     tmp4+1
        lda     PresentIconExramDestLo,x
        sta     tmp6
        lda     PresentIconExramDestHi,x
        sta     tmp6+1
        ldx     #$05
@LA102:  ldy     #$04
@LA104:  lda     (tmp0),y
        sta     (tmp2),y
        lda     (tmp4),y
        sta     (tmp6),y
        dey
        bpl     @LA104
        jsr     NextIconRow
        dex
        bne     @LA102
        rts

; Moves the icon source pointers (tmp0, tmp4) on 5 bytes and the WRAM pointers (tmp2, tmp6) on one 15-byte row
NextIconRow:
        lda     tmp0
        clc
        adc     #$05
        sta     tmp0
        bcc     @LA121
        inc     tmp0+1
@LA121:  lda     tmp4
        clc
        adc     #$05
        sta     tmp4
        bcc     @LA12C
        inc     tmp4+1
@LA12C:  lda     tmp2
        clc
        adc     #$0F
        sta     tmp2
        bcc     @LA137
        inc     tmp2+1
@LA137:  lda     tmp6
        clc
        adc     #$0F
        sta     tmp6
        bcc     IconPanelTiles
        inc     tmp6+1
; The rts before the table: DrawPresentIcons copies +1..+240 to $7D30; the 15x15 tile grid is $A143-$A223
IconPanelTiles:
        rts

        .byte   $D0,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D5,$D1
        .byte   $00,$00,$74,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$D6,$D1,$00
        .byte   $00,$74,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$D6,$D1,$10,$50
        .byte   $74,$D9,$E9,$F9,$DC,$DC,$D9,$E9
        .byte   $F9,$DC,$DC,$D6,$D1,$12,$52,$74
        .byte   $DA,$EA,$FA,$DC,$DC,$DA,$EA,$FA
        .byte   $DC,$DC,$D6,$D1,$05,$45,$74,$DB
        .byte   $EB,$FB,$DC,$DC,$DB,$EB,$FB,$DC
        .byte   $DC,$D6,$D1,$13,$53,$74,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D6,$D1,$05,$45,$74,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$D6
        .byte   $D1,$0E,$4E,$74,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$D6,$D1
        .byte   $14,$54,$74,$D9,$E9,$F9,$DC,$DC
        .byte   $D9,$E9,$F9,$DC,$DC,$D6,$D1,$13
        .byte   $53,$74,$DA,$EA,$FA,$DC,$DC,$DA
        .byte   $EA,$FA,$DC,$DC,$D6,$D1,$00,$00
        .byte   $74,$DB,$EB,$FB,$DC,$DC,$DB,$EB
        .byte   $FB,$DC,$DC,$D6,$D1,$00,$00,$74
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$D6,$D1,$00,$00,$74,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$D6,$D2,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
; Last byte of the tile grid; DrawPresentIcons copies +1..+240 to $7F10; the 15x15 ExRAM grid is $A224-$A304
IconPanelExram:
        .byte   $D7,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$98,$98,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$81,$81
        .byte   $98,$98,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$81,$81,$98
        .byte   $98,$41,$12,$12,$12,$41,$41,$12
        .byte   $12,$12,$41,$41,$81,$81,$98,$98
        .byte   $41,$12,$12,$12,$41,$41,$12,$12
        .byte   $12,$41,$41,$81,$81,$98,$98,$41
        .byte   $12,$12,$12,$41,$41,$12,$12,$12
        .byte   $41,$41,$81,$81,$98,$98,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$81,$81,$98,$98,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $81,$81,$98,$98,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$81
        .byte   $81,$98,$98,$41,$12,$12,$12,$41
        .byte   $41,$12,$12,$12,$41,$41,$81,$81
        .byte   $98,$98,$41,$12,$12,$12,$41,$41
        .byte   $12,$12,$12,$41,$41,$81,$81,$98
        .byte   $98,$41,$12,$12,$12,$41,$41,$12
        .byte   $12,$12,$41,$41,$81,$81,$98,$98
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$81,$81,$98,$98,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81
; Low bytes of the 25-byte tile image for slot types 1-15
PresentIconTilesLo:
        .byte   $51,$6A,$83,$9C,$B5,$CE,$E7,$00
        .byte   $19,$32,$4B,$64,$7D,$96,$AF
PresentIconTilesHi:
        .byte   $A3,$A3,$A3,$A3,$A3,$A3,$A3,$A4
        .byte   $A4,$A4,$A4,$A4,$A4,$A4,$A4
; Low bytes of the WRAM tile address ($7D52...) for slots 0-3
PresentIconDestLo:
        .byte   $52,$AC,$57,$B1
PresentIconDestHi:
        .byte   $7D,$7D,$7D,$7D
; Low bytes of the 25-byte ExRAM image for slot types 1-15
PresentIconExramLo:
        .byte   $C8,$E1,$FA,$13,$2C,$45,$5E,$77
        .byte   $90,$A9,$C2,$DB,$F4,$0D,$26
PresentIconExramHi:
        .byte   $A4,$A4,$A4,$A5,$A5,$A5,$A5,$A5
        .byte   $A5,$A5,$A5,$A5,$A5,$A6,$A6
; Low bytes of the WRAM ExRAM address ($7F32...) for slots 0-3
PresentIconExramDestLo:
        .byte   $32,$8C,$37,$91
PresentIconExramDestHi:
        .byte   $7F,$7F,$7F,$7F,$DC,$DC,$DC,$DC
        .byte   $DC,$03,$13,$23,$66,$DC,$04,$14
        .byte   $24,$67,$DC,$05,$15,$25,$68,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $91,$DC,$31,$41,$51,$92,$96,$32
        .byte   $42,$52,$93,$97,$33,$43,$53,$94
        .byte   $98,$DC,$DC,$DC,$95,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$09,$19,$29,$86,$DC
        .byte   $0A,$1A,$2A,$87,$DC,$0B,$1B,$2B
        .byte   $88,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$06,$16,$26,$7D
        .byte   $DC,$07,$17,$27,$7E,$DC,$08,$18
        .byte   $28,$7F,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$3B,$DD,$ED,$FD
        .byte   $33,$3C,$DE,$EE,$FE,$34,$3D,$DF
        .byte   $EF,$FF,$35,$3E,$DC,$DC,$DC,$DC
        .byte   $3F,$DC,$DC,$DC,$DC,$DC,$A6,$B6
        .byte   $C6,$43,$2B,$A7,$B7,$C7,$44,$2C
        .byte   $A8,$B8,$C8,$45,$2D,$DC,$DC,$DC
        .byte   $DC,$2E,$DC,$DC,$DC,$DC,$DC,$A9
        .byte   $B9,$C9,$56,$2B,$AA,$BA,$CA,$57
        .byte   $2C,$AB,$BB,$CB,$5B,$2D,$DC,$DC
        .byte   $DC,$DC,$2E,$DC,$DC,$DC,$DC,$4B
        .byte   $A0,$B0,$C0,$5C,$4C,$A1,$B1,$C1
        .byte   $6B,$4D,$A2,$B2,$C2,$6C,$4E,$DC
        .byte   $DC,$DC,$DC,$4F,$DC,$DC,$DC,$DC
        .byte   $4B,$A3,$B3,$C3,$53,$4C,$A4,$B4
        .byte   $C4,$54,$4D,$A5,$B5,$C5,$55,$4E
        .byte   $DC,$DC,$DC,$DC,$4F,$DC,$DC,$DC
        .byte   $DC,$DC,$D0,$E0,$F0,$30,$DC,$D1
        .byte   $E1,$F1,$40,$DC,$D2,$E2,$F2,$65
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$6D,$DC,$00,$10,$20,$6E,$DC
        .byte   $01,$11,$21,$6F,$DC,$02,$12,$22
        .byte   $76,$DC,$DC,$DC,$DC,$77,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$AC,$BC,$CC,$36
        .byte   $DC,$AD,$BD,$CD,$37,$DC,$AE,$BE
        .byte   $CE,$46,$DC,$DC,$DC,$DC,$47,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$0C,$1C,$2C
        .byte   $99,$DC,$0D,$1D,$2D,$9A,$DC,$0E
        .byte   $1E,$2E,$9B,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$37,$47
        .byte   $57,$69,$DC,$38,$48,$58,$6A,$DC
        .byte   $39,$49,$59,$6B,$DC,$DC,$DC,$DC
        .byte   $6C,$DC,$DC,$DC,$DC,$78,$DC,$3A
        .byte   $4A,$5A,$79,$DC,$3B,$4B,$5B,$7A
        .byte   $DC,$3C,$4C,$5C,$7B,$DC,$DC,$DC
        .byte   $DC,$7C,$DC,$41,$41,$41,$41,$41
        .byte   $12,$92,$12,$52,$41,$92,$92,$12
        .byte   $52,$41,$92,$92,$12,$52,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$52
        .byte   $41,$D2,$D2,$12,$52,$52,$D2,$D2
        .byte   $12,$52,$52,$92,$92,$12,$52,$52
        .byte   $41,$41,$41,$52,$41,$41,$41,$41
        .byte   $41,$41,$D2,$D2,$D2,$52,$41,$D2
        .byte   $D2,$D2,$52,$41,$D2,$D2,$D2,$52
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$92,$92,$92,$52,$41
        .byte   $D2,$92,$92,$52,$41,$D2,$92,$92
        .byte   $52,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$56,$12,$12,$12,$56
        .byte   $56,$92,$92,$12,$56,$56,$92,$92
        .byte   $12,$56,$56,$41,$41,$41,$41,$56
        .byte   $41,$41,$41,$41,$41,$12,$12,$52
        .byte   $56,$56,$12,$12,$12,$56,$56,$12
        .byte   $12,$12,$56,$56,$41,$41,$41,$41
        .byte   $56,$41,$41,$41,$41,$41,$92,$92
        .byte   $12,$56,$56,$92,$92,$92,$56,$56
        .byte   $92,$92,$92,$56,$56,$41,$41,$41
        .byte   $41,$56,$41,$41,$41,$41,$56,$D2
        .byte   $D2,$D2,$56,$56,$52,$52,$D2,$56
        .byte   $56,$52,$52,$D2,$56,$56,$41,$41
        .byte   $41,$41,$56,$41,$41,$41,$41,$56
        .byte   $D2,$52,$52,$56,$56,$D2,$52,$52
        .byte   $56,$56,$D2,$52,$D2,$56,$56,$41
        .byte   $41,$41,$41,$56,$41,$41,$41,$41
        .byte   $41,$12,$12,$52,$56,$41,$12,$12
        .byte   $52,$56,$41,$12,$12,$52,$56,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $52,$41,$D2,$D2,$12,$52,$41,$12
        .byte   $12,$12,$52,$41,$D2,$D2,$D2,$52
        .byte   $41,$41,$41,$41,$52,$41,$41,$41
        .byte   $41,$41,$41,$D2,$D2,$D2,$56,$41
        .byte   $92,$92,$D2,$56,$41,$92,$92,$D2
        .byte   $56,$41,$41,$41,$41,$56,$41,$41
        .byte   $41,$41,$41,$41,$D2,$D2,$D2,$52
        .byte   $41,$D2,$D2,$D2,$52,$41,$D2,$D2
        .byte   $D2,$52,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$12,$12,$12
        .byte   $52,$41,$12,$12,$12,$52,$41,$12
        .byte   $12,$12,$52,$41,$41,$41,$41,$52
        .byte   $41,$41,$41,$41,$52,$41,$D2,$D2
        .byte   $D2,$52,$41,$D2,$92,$D2,$52,$41
        .byte   $D2,$D2,$D2,$52,$41,$41,$41,$41
        .byte   $52,$41
; Moves a cursor (metasprite 0) over the 2x2 slots with the d-pad, skipping empty ones, until A or B; leaves the slot in $0527 and tool_size = 3
ChoosePresentLoop:
        lda     #$FF
        sta     $37
        lda     #$00
        sta     chosen_slot
        jsr     DrawToolLabel
@LA64B:  jsr     WaitForNmi
        jsr     HideAllSprites
        lda     chosen_slot
        and     #$01
        asl     a
        asl     a
        asl     a
        asl     a
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        adc     #$5B
        sta     sprite_x
        lda     chosen_slot
        and     #$02
        asl     a
        asl     a
        sta     tmp0
        asl     a
        asl     a
        clc
        adc     tmp0
        adc     #$A4
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        lda     pad1_pressed
        and     #$0F
        bne     @LA68B
        lda     pad1_pressed
        and     #$C0
        beq     @LA64B
        bne     @LA6C7
@LA68B:  and     #$03
        beq     @LA6A3
        lsr     a
        lda     chosen_slot
        bcs     @LA69E
        sec
        sbc     #$01
        bcs     @LA6AF
        adc     #$04
        bne     @LA6AF
@LA69E:  clc
        adc     #$01
        bne     @LA6A9
@LA6A3:  lda     chosen_slot
        clc
        adc     #$02
@LA6A9:  cmp     #$04
        bcc     @LA6AF
        sbc     #$04
@LA6AF:  sta     chosen_slot
        tax
        lda     building_slots,x
        bne     @LA6BD
        lda     #$00
        sta     chosen_slot
@LA6BD:  lda     #$40
        sta     sfx2_request
        jsr     DrawToolLabel
        jmp     @LA64B

@LA6C7:  lda     #$03
        sta     tool_size
        jsr     HideAllSprites
        rts

        .byte   $DF,$DF,$DF,$90,$91,$92,$93,$94
        .byte   $95,$DF,$30,$26,$DF,$DF,$DF,$90
        .byte   $96,$97,$98,$99,$DF,$DF,$30,$56
        .byte   $DF,$DF,$90,$96,$3C,$9B,$9C,$A0
        .byte   $A1,$DF,$30,$27,$DF,$90,$96,$A2
        .byte   $A3,$A4,$A5,$A6,$A7,$DF,$30,$57
        .byte   $DF,$DF,$DF,$90,$96,$9A,$A8,$A9
        .byte   $DF,$DF,$30,$56,$DF,$AA,$A1,$97
        .byte   $AB,$AC,$AD,$30,$DF,$30,$26,$5A
        .byte   $DF,$AA,$A1,$31,$32,$33,$34,$35
        .byte   $36,$30,$26,$5A,$DF,$AA,$A1,$37
        .byte   $38,$39,$3A,$3B,$DF,$30,$26,$5A
        .byte   $DF,$90,$96,$3C,$3D,$3E,$40,$41
        .byte   $DF,$30,$27,$5A,$DF,$90,$96,$42
        .byte   $43,$44,$45,$46,$DF,$30,$27,$5A
        .byte   $DF,$90,$96,$47,$48,$49,$4A,$DF
        .byte   $DF,$30,$58,$5A,$DF,$90,$96,$3C
        .byte   $9B,$9C,$4B,$4C,$4D,$30,$58,$5A
        .byte   $DF,$90,$96,$4E,$4F,$50,$51,$DF
        .byte   $DF,$30,$59,$5A,$DF,$90,$96,$97
        .byte   $98,$99,$9A,$DF,$DF,$30,$26,$5A
        .byte   $DF,$90,$96,$3C,$9B,$9C,$4B,$4C
        .byte   $4D,$30,$59,$5A,$DF,$90,$96,$52
        .byte   $53,$54,$55,$DF,$30,$26,$5A,$5A
        .byte   $DF,$A3,$A4,$A5,$A6,$A7,$A8,$DF
        .byte   $DF,$DF,$DF,$DF,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$06
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$06,$02,$02,$02,$02
        .byte   $06,$02,$02,$02,$02,$02,$02,$06
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$06,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$06
        .byte   $02,$02,$02,$02,$02,$02,$02,$06
        .byte   $02,$02,$06,$06,$02,$02,$02,$06
        .byte   $06,$06,$06,$06,$06,$02,$06,$06
        .byte   $02,$02,$02,$06,$06,$06,$06,$06
        .byte   $02,$02,$06,$06,$02,$02,$02,$06
        .byte   $06,$06,$06,$06,$02,$02,$06,$06
        .byte   $02,$02,$02,$06,$06,$06,$06,$06
        .byte   $02,$02,$06,$06,$02,$02,$02,$06
        .byte   $06,$06,$06,$02,$02,$02,$06,$06
        .byte   $02,$02,$02,$06,$02,$02,$06,$06
        .byte   $06,$02,$06,$06,$02,$02,$02,$06
        .byte   $06,$06,$06,$02,$02,$02,$06,$06
        .byte   $02,$02,$02,$06,$06,$06,$06,$02
        .byte   $02,$02,$06,$06,$02,$02,$02,$06
        .byte   $02,$02,$06,$06,$06,$02,$06,$06
        .byte   $02,$02,$02,$06,$06,$06,$06,$02
        .byte   $02,$06,$06,$06,$02,$06,$06,$06
        .byte   $06,$06,$06,$02,$02,$02,$02,$02
        .byte   $0D,$0D,$0F,$0F,$0E,$0C,$0D,$10
        .byte   $0F,$0F,$0E,$10,$0F,$0F,$0F,$0F
        .byte   $10,$10,$10,$0F,$10,$10,$0F,$0F
        .byte   $0F,$0A,$0A,$0A,$0F,$0B,$09,$0F
        .byte   $0F,$0F,$0F,$09,$0A,$0A,$00,$00
        .byte   $00,$00,$00,$00,$01,$01,$01,$01
        .byte   $01,$00,$01,$01,$01,$01,$00,$00
        .byte   $00,$0D,$0D,$0F,$0F,$0E,$0C,$0A
        .byte   $0A,$0A,$0F,$0B,$10,$0F,$0F,$0F
        .byte   $0F,$10,$10,$10,$FF,$C2,$92,$82
        .byte   $63,$FF,$35,$B7,$57,$ED,$CE,$68
        .byte   $30,$30,$30,$30,$88,$18,$58,$A8
        .byte   $A9,$AA,$AB,$AC,$A8,$AD,$AD,$AE
        .byte   $AE,$AF,$B0,$7D,$7D,$7D,$7D,$B1
        .byte   $B2,$B3,$F8,$BB,$8B,$7B,$5C,$2E
        .byte   $2E,$B0,$50,$E6,$C7,$F8,$10,$10
        .byte   $10,$10,$F8,$B8,$B8,$B3,$B4,$B5
        .byte   $B6,$B7,$B8,$B8,$B8,$B9,$B9,$BA
        .byte   $B0,$7F,$7F,$7F,$7F,$B0,$B2,$B2
        .byte   $D0,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D2,$D3,$00,$00
        .byte   $00,$13,$10,$05,$05,$04,$00,$00
        .byte   $00,$D4,$D3,$00,$00,$00,$53,$50
        .byte   $45,$45,$44,$00,$00,$00,$D4,$D3
        .byte   $74,$74,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$D4,$D3,$DC,$00,$01
        .byte   $02,$DC,$DC,$DC,$03,$04,$05,$DC
        .byte   $D4,$D3,$DC,$10,$11,$12,$DC,$DC
        .byte   $DC,$13,$14,$15,$DC,$D4,$D3,$DC
        .byte   $20,$21,$22,$DC,$DC,$DC,$23,$24
        .byte   $25,$DC,$D4,$D3,$DC,$00,$01,$02
        .byte   $DC,$DC,$DC,$03,$04,$05,$A0,$D4
        .byte   $D3,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$D4,$D3,$DC,$06
        .byte   $07,$08,$DC,$DC,$DC,$09,$0A,$0B
        .byte   $DC,$D4,$D3,$DC,$16,$17,$18,$DC
        .byte   $DC,$DC,$19,$1A,$1B,$DC,$D4,$D3
        .byte   $DC,$26,$27,$28,$DC,$DC,$DC,$29
        .byte   $2A,$2B,$DC,$D4,$D3,$DC,$06,$07
        .byte   $08,$DC,$DC,$DC,$09,$0A,$0B,$DC
        .byte   $D4,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$D4,$D5,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D7,$D0,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D2
        .byte   $D3,$00,$00,$0F,$10,$14,$09,$0F
        .byte   $0E,$13,$00,$00,$D4,$D3,$00,$00
        .byte   $4F,$50,$54,$49,$4F,$4E,$53,$00
        .byte   $00,$D4,$D3,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$D4,$D3
        .byte   $DC,$0C,$0D,$0E,$DC,$DC,$DC,$30
        .byte   $31,$32,$DC,$D4,$D3,$DC,$1C,$1D
        .byte   $1E,$DC,$DC,$DC,$40,$41,$42,$DC
        .byte   $D4,$D3,$DC,$2C,$2D,$2E,$DC,$DC
        .byte   $DC,$50,$51,$52,$DC,$D4,$D3,$DC
        .byte   $0C,$0D,$0E,$DC,$DC,$DC,$0C,$0D
        .byte   $0E,$DC,$D4,$D3,$0F,$10,$11,$12
        .byte   $13,$DC,$DC,$14,$15,$16,$DC,$D4
        .byte   $D3,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$D4,$D3,$DC,$33
        .byte   $34,$35,$DC,$DC,$DC,$36,$37,$38
        .byte   $DC,$D4,$D3,$DC,$43,$44,$45,$DC
        .byte   $DC,$DC,$46,$47,$48,$DC,$D4,$D3
        .byte   $DC,$53,$54,$55,$DC,$DC,$DC,$56
        .byte   $57,$58,$DC,$D4,$D3,$DC,$0C,$0D
        .byte   $0E,$DC,$DC,$1A,$1B,$1C,$1D,$1E
        .byte   $D4,$D3,$DC,$17,$18,$19,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$D4,$D5,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D7,$D0,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D2,$D3,$00,$00,$04,$09,$13
        .byte   $01,$13,$14,$05,$12,$13,$00,$00
        .byte   $D4,$D3,$00,$00,$44,$49,$53,$41
        .byte   $53,$54,$45,$52,$53,$00,$00,$D4
        .byte   $D3,$74,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$D4,$D3
        .byte   $DC,$39,$3A,$3B,$DC,$3C,$3D,$3E
        .byte   $DC,$60,$61,$62,$DC,$D4,$D3,$DC
        .byte   $49,$4A,$4B,$DC,$4C,$4D,$4E,$DC
        .byte   $70,$71,$72,$DC,$D4,$D3,$DC,$59
        .byte   $5A,$5B,$DC,$5C,$5D,$5E,$DC,$80
        .byte   $81,$82,$DC,$D4,$D3,$DC,$1F,$20
        .byte   $21,$DC,$22,$23,$24,$25,$26,$27
        .byte   $28,$29,$D4,$D3,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$D4,$D3,$DC,$63,$64,$65,$DC
        .byte   $66,$67,$68,$DC,$69,$6A,$6B,$DC
        .byte   $D4,$D3,$DC,$73,$74,$75,$DC,$76
        .byte   $77,$78,$DC,$79,$7A,$7B,$DC,$D4
        .byte   $D3,$DC,$83,$84,$85,$DC,$86,$87
        .byte   $88,$DC,$89,$8A,$8B,$DC,$D4,$D3
        .byte   $2A,$2B,$2C,$2D,$2E,$2F,$30,$31
        .byte   $DC,$35,$36,$37,$38,$D4,$D3,$DC
        .byte   $DC,$DC,$DC,$DC,$32,$33,$34,$DC
        .byte   $39,$3A,$3B,$DC,$D4,$D3,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$D4,$D5,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D7,$D0,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D2,$D3,$00,$00,$00,$17,$09
        .byte   $0E,$04,$0F,$17,$13,$00,$00,$00
        .byte   $D4,$D3,$00,$00,$00,$57,$49,$4E
        .byte   $44,$4F,$57,$53,$00,$00,$00,$D4
        .byte   $D3,$74,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$D4,$D3
        .byte   $DC,$6C,$6D,$6E,$DC,$96,$97,$98
        .byte   $DC,$90,$91,$92,$DC,$D4,$D3,$DC
        .byte   $7C,$7D,$7E,$DC,$A6,$A7,$A8,$DC
        .byte   $A0,$A1,$A2,$DC,$D4,$D3,$DC,$8C
        .byte   $8D,$8E,$DC,$B6,$B7,$B8,$DC,$B0
        .byte   $B1,$B2,$DC,$D4,$D3,$DC,$3C,$3D
        .byte   $3E,$45,$46,$47,$48,$49,$3F,$40
        .byte   $41,$DC,$D4,$D3,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$D4,$D3,$DC,$93,$94,$95,$DC
        .byte   $82,$83,$84,$DC,$88,$89,$8A,$DC
        .byte   $D4,$D3,$DC,$A3,$A4,$A5,$DC,$92
        .byte   $93,$94,$DC,$8B,$8C,$8D,$DC,$D4
        .byte   $D3,$DC,$B3,$B4,$B5,$DC,$85,$86
        .byte   $87,$DC,$9B,$9C,$9D,$DC,$D4,$D3
        .byte   $DC,$42,$43,$44,$95,$96,$97,$98
        .byte   $99,$8E,$8F,$9E,$DC,$D4,$D3,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$D4,$D5,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D7,$D0,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D2,$D3,$00,$00,$00,$00,$07
        .byte   $01,$0D,$05,$00,$00,$00,$00,$D4
        .byte   $D3,$00,$00,$00,$00,$47,$41,$4D
        .byte   $45,$00,$00,$00,$00,$D4,$D3,$74
        .byte   $74,$74,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$D4,$D3,$DC,$DC,$9C
        .byte   $9D,$9E,$DC,$DC,$99,$9A,$9B,$DC
        .byte   $DC,$D4,$D3,$DC,$DC,$AC,$AD,$AE
        .byte   $DC,$DC,$A9,$AA,$AB,$DC,$DC,$D4
        .byte   $D3,$DC,$DC,$BC,$BD,$BE,$DC,$DC
        .byte   $B9,$BA,$BB,$DC,$DC,$D4,$D3,$DC
        .byte   $4A,$4B,$4C,$4D,$4E,$4F,$50,$51
        .byte   $4D,$4E,$DC,$D4,$D3,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$D4,$D3,$DC,$DC,$68,$69,$6A
        .byte   $DC,$DC,$C3,$C4,$C5,$DC,$DC,$D4
        .byte   $D3,$DC,$DC,$6B,$6C,$6D,$DC,$DC
        .byte   $D3,$D4,$D5,$DC,$DC,$D4,$D3,$DC
        .byte   $DC,$5D,$5E,$5F,$DC,$DC,$E3,$E4
        .byte   $E5,$DC,$DC,$D4,$D3,$DC,$70,$71
        .byte   $72,$73,$74,$DC,$5A,$5B,$5C,$DC
        .byte   $DC,$D4,$D3,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$D4
        .byte   $D5,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D7,$D0,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D5
        .byte   $D1,$20,$50,$74,$DC,$DC,$DC,$DC
        .byte   $DC,$D6,$D1,$20,$4F,$74,$E0,$F0
        .byte   $E3,$5D,$DC,$D6,$D1,$20,$57,$74
        .byte   $E1,$F1,$E4,$5E,$DC,$D6,$D1,$20
        .byte   $45,$74,$E2,$F2,$E5,$5F,$DC,$D6
        .byte   $D1,$20,$52,$74,$DC,$DC,$DC,$DC
        .byte   $DC,$D6,$D1,$20,$20,$74,$DC,$DC
        .byte   $DC,$DC,$DC,$D6,$D1,$20,$50,$74
        .byte   $DC,$DC,$DC,$60,$DC,$D6,$D1,$20
        .byte   $4C,$74,$F3,$E6,$F6,$61,$DC,$D6
        .byte   $D1,$20,$41,$74,$F4,$E7,$F7,$62
        .byte   $DC,$D6,$D1,$20,$4E,$74,$F5,$E8
        .byte   $F8,$63,$DC,$D6,$D1,$20,$54,$74
        .byte   $DC,$DC,$DC,$64,$DC,$D6,$D2,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D7
        .byte   $D0,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D5,$D1,$DC,$50,$74,$DD,$DD
        .byte   $DD,$DD,$DD,$D6,$D1,$DC,$4F,$74
        .byte   $DD,$DD,$DD,$65,$DD,$D6,$D1,$DC
        .byte   $50,$74,$C6,$D6,$E6,$66,$6A,$D6
        .byte   $D1,$DC,$55,$74,$C7,$D7,$E7,$67
        .byte   $6B,$D6,$D1,$DC,$4C,$74,$C8,$D8
        .byte   $E8,$68,$6C,$D6,$D1,$DC,$41,$74
        .byte   $DD,$DD,$DD,$69,$6D,$D6,$D1,$DC
        .byte   $54,$74,$DD,$DD,$DD,$DD,$DD,$D6
        .byte   $D1,$DC,$49,$74,$DD,$DD,$DD,$DD
        .byte   $DD,$D6,$D1,$DC,$4F,$74,$DD,$DD
        .byte   $DD,$6E,$DD,$D6,$D1,$DC,$4E,$74
        .byte   $C9,$D9,$E9,$6F,$73,$D6,$D1,$DC
        .byte   $DC,$74,$CA,$DA,$EA,$70,$74,$D6
        .byte   $D1,$DC,$4D,$74,$CB,$DB,$EB,$71
        .byte   $75,$D6,$D1,$DC,$41,$74,$DD,$DD
        .byte   $DD,$72,$B0,$D6,$D1,$DC,$50,$74
        .byte   $DD,$DD,$DD,$DD,$DD,$D6,$D2,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D7
        .byte   $D0,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D5,$D1,$DC,$43,$74,$DD,$DD
        .byte   $DD,$DD,$DD,$D6,$D1,$DC,$49,$74
        .byte   $DD,$DD,$DD,$DD,$DD,$D6,$D1,$DC
        .byte   $54,$74,$F0,$F3,$F6,$76,$79,$D6
        .byte   $D1,$DC,$59,$74,$F1,$F4,$F7,$77
        .byte   $7A,$D6,$D1,$DC,$DC,$74,$F2,$F5
        .byte   $F8,$78,$7B,$D6,$D1,$DC,$53,$74
        .byte   $DD,$DD,$DD,$DD,$DD,$D6,$D1,$DC
        .byte   $45,$74,$DD,$DD,$DD,$DD,$DD,$D6
        .byte   $D1,$DC,$52,$74,$DD,$DD,$DD,$DD
        .byte   $DD,$D6,$D1,$DC,$56,$74,$EC,$FC
        .byte   $F9,$7C,$79,$D6,$D1,$DC,$49,$74
        .byte   $ED,$FD,$FA,$7D,$7A,$D6,$D1,$DC
        .byte   $43,$74,$EE,$FE,$FB,$7E,$7B,$D6
        .byte   $D1,$DC,$45,$74,$DD,$DD,$DD,$DD
        .byte   $DD,$D6,$D1,$DC,$53,$74,$DD,$DD
        .byte   $DD,$DD,$DD,$D6,$D2,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D7,$D0,$D3
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D3,$D3,$D3,$D5,$D1,$DC,$DC
        .byte   $74,$DD,$DD,$DD,$DD,$DD,$DD,$DD
        .byte   $DD,$DD,$DD,$D6,$D1,$DC,$DC,$74
        .byte   $DD,$DD,$DD,$7F,$DD,$DD,$DD,$DD
        .byte   $8C,$DD,$D6,$D1,$DC,$43,$74,$0F
        .byte   $1F,$2F,$80,$DD,$D0,$E0,$F0,$8D
        .byte   $89,$D6,$D1,$DC,$49,$74,$3F,$4F
        .byte   $5F,$81,$DD,$D1,$E1,$F1,$8E,$8A
        .byte   $D6,$D1,$DC,$54,$74,$6F,$7F,$8F
        .byte   $82,$DD,$D2,$E2,$F2,$8F,$8B,$D6
        .byte   $D1,$DC,$59,$74,$DD,$DD,$DD,$83
        .byte   $DD,$DD,$DD,$DD,$90,$DD,$D6,$D1
        .byte   $DC,$DC,$74,$DD,$DD,$DD,$DD,$DD
        .byte   $DD,$DD,$DD,$DD,$DD,$D6,$D1,$DC
        .byte   $4D,$74,$DD,$DD,$DD,$84,$DD,$DD
        .byte   $DD,$DD,$91,$DD,$D6,$D1,$DC,$41
        .byte   $74,$9F,$AF,$BF,$85,$89,$D3,$E3
        .byte   $F3,$92,$89,$D6,$D1,$DC,$50,$74
        .byte   $CC,$CD,$CE,$86,$8A,$D4,$E4,$F4
        .byte   $93,$8A,$D6,$D1,$DC,$DC,$74,$CF
        .byte   $EF,$FF,$87,$8B,$D5,$E5,$F5,$94
        .byte   $8B,$D6,$D1,$DC,$DC,$74,$DD,$DD
        .byte   $DD,$88,$DD,$DD,$DD,$DD,$95,$DD
        .byte   $D6,$D1,$DC,$DC,$74,$DD,$DD,$DD
        .byte   $DD,$DD,$DD,$DD,$DD,$DD,$DD,$D6
        .byte   $D2,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D7,$D0
        .byte   $D3,$D3,$D3,$D3,$D3,$D3,$D3,$D3
        .byte   $D3,$D5,$D1,$20,$20,$74,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$D6,$D1,$20,$20
        .byte   $74,$E5,$E8,$EB,$DC,$96,$DC,$D6
        .byte   $D1,$20,$20,$74,$E6,$E9,$EC,$DC
        .byte   $97,$DC,$D6,$D1,$20,$20,$74,$E7
        .byte   $EA,$ED,$DC,$98,$DC,$D6,$D1,$20
        .byte   $50,$74,$DC,$DC,$DC,$DC,$99,$DC
        .byte   $D6,$D1,$20,$4F,$74,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$D6,$D1,$20,$52,$74
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$D6,$D1
        .byte   $20,$54,$74,$00,$04,$08,$0C,$9A
        .byte   $DC,$D6,$D1,$20,$20,$74,$01,$05
        .byte   $09,$0D,$9B,$DC,$D6,$D1,$20,$20
        .byte   $74,$02,$06,$0A,$0E,$98,$DC,$D6
        .byte   $D1,$20,$20,$74,$03,$07,$0B,$0F
        .byte   $99,$DC,$D6,$D1,$20,$20,$74,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$D6,$D2,$D4
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D7,$D0,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D2,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D3,$20,$44,$6F,$20,$79,$6F
        .byte   $75,$20,$77,$61,$6E,$74,$20,$20
        .byte   $D4,$D3,$20,$74,$6F,$20,$73,$61
        .byte   $76,$65,$3F,$20,$20,$20,$20,$20
        .byte   $D4,$D3,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$74,$74
        .byte   $D4,$D3,$DC,$DC,$E8,$E9,$EA,$EB
        .byte   $DC,$DC,$EC,$ED,$EE,$EF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$F8,$F9,$FA,$FB
        .byte   $DC,$DC,$FC,$FD,$FE,$FF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D5,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D7,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $81,$81,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $81,$81,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $81,$81,$41,$41,$06,$06,$06,$06
        .byte   $41,$41,$06,$06,$06,$06,$41,$41
        .byte   $81,$81,$41,$41,$06,$06,$06,$06
        .byte   $41,$41,$06,$06,$06,$06,$41,$41
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$D0,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D2,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D3,$20,$44,$6F,$20,$79,$6F
        .byte   $75,$20,$77,$61,$6E,$74,$20,$20
        .byte   $D4,$D3,$20,$74,$6F,$20,$6C,$6F
        .byte   $61,$64,$3F,$20,$20,$20,$20,$20
        .byte   $D4,$D3,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$74,$74
        .byte   $D4,$D3,$DC,$DC,$E8,$E9,$EA,$EB
        .byte   $DC,$DC,$EC,$ED,$EE,$EF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$F8,$F9,$FA,$FB
        .byte   $DC,$DC,$FC,$FD,$FE,$FF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D5,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D7,$D0,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D2,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D3,$20,$44,$6F,$20,$79,$6F
        .byte   $75,$20,$71,$75,$69,$74,$20,$20
        .byte   $D4,$D3,$20,$70,$6C,$61,$79,$69
        .byte   $6E,$67,$20,$77,$69,$74,$68,$2D
        .byte   $D4,$D3,$20,$6F,$75,$74,$20,$73
        .byte   $61,$76,$69,$6E,$67,$3F,$20,$20
        .byte   $D4,$D3,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$74,$74
        .byte   $D4,$D3,$DC,$DC,$E8,$E9,$EA,$EB
        .byte   $DC,$DC,$EC,$ED,$EE,$EF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$F8,$F9,$FA,$FB
        .byte   $DC,$DC,$FC,$FD,$FE,$FF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D5,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D7,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $81,$81,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $81,$81,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $81,$81,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $81,$81,$41,$41,$06,$06,$06,$06
        .byte   $41,$41,$06,$06,$06,$06,$41,$41
        .byte   $81,$81,$41,$41,$06,$06,$06,$06
        .byte   $41,$41,$06,$06,$06,$06,$41,$41
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$D0,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D2,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D3,$20,$44,$6F,$20,$79,$6F
        .byte   $75,$20,$77,$61,$6E,$74,$20,$20
        .byte   $D4,$D3,$20,$74,$6F,$20,$73,$74
        .byte   $61,$72,$74,$20,$6E,$65,$77,$20
        .byte   $D4,$D3,$20,$63,$69,$74,$79,$3F
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $D4,$D3,$74,$74,$74,$74,$74,$74
        .byte   $74,$74,$74,$74,$74,$74,$74,$74
        .byte   $D4,$D3,$DC,$DC,$E8,$E9,$EA,$EB
        .byte   $DC,$DC,$EC,$ED,$EE,$EF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$F8,$F9,$FA,$FB
        .byte   $DC,$DC,$FC,$FD,$FE,$FF,$DC,$DC
        .byte   $D4,$D3,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $D4,$D5,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D6,$D6,$D6,$D6,$D6,$D6,$D6,$D6
        .byte   $D7,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$81,$81,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$81
        .byte   $81,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$81,$81,$41,$49
        .byte   $49,$49,$41,$41,$41,$49,$49,$49
        .byte   $41,$81,$81,$41,$49,$49,$49,$41
        .byte   $41,$41,$49,$49,$49,$41,$81,$81
        .byte   $41,$49,$49,$49,$41,$41,$41,$49
        .byte   $49,$49,$41,$81,$81,$41,$4A,$4A
        .byte   $4A,$41,$41,$41,$4A,$4A,$4A,$4A
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$81,$81,$41
        .byte   $49,$49,$49,$41,$41,$41,$49,$49
        .byte   $49,$41,$81,$81,$41,$49,$49,$49
        .byte   $41,$41,$41,$49,$49,$49,$41,$81
        .byte   $81,$41,$49,$49,$49,$41,$41,$41
        .byte   $09,$09,$09,$41,$81,$81,$41,$4A
        .byte   $4A,$4A,$41,$41,$41,$4A,$4A,$4A
        .byte   $41,$81,$81,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$81,$81,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$81,$81,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$81
        .byte   $81,$41,$49,$49,$09,$41,$41,$41
        .byte   $49,$49,$49,$41,$81,$81,$41,$49
        .byte   $49,$09,$41,$41,$41,$49,$49,$49
        .byte   $41,$81,$81,$41,$49,$49,$09,$41
        .byte   $41,$41,$89,$89,$89,$41,$81,$81
        .byte   $41,$4A,$4A,$4A,$41,$41,$41,$4A
        .byte   $4A,$4A,$41,$81,$81,$4A,$4A,$4A
        .byte   $4A,$4A,$41,$41,$4A,$4A,$4A,$41
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$81,$81,$41
        .byte   $09,$09,$09,$41,$41,$41,$49,$49
        .byte   $49,$41,$81,$81,$41,$09,$09,$09
        .byte   $41,$41,$41,$49,$49,$49,$41,$81
        .byte   $81,$41,$09,$09,$09,$41,$41,$41
        .byte   $49,$49,$49,$41,$81,$81,$41,$4A
        .byte   $4A,$4A,$41,$41,$4A,$4A,$4A,$4A
        .byte   $4A,$81,$81,$41,$4A,$4A,$4A,$41
        .byte   $41,$41,$41,$41,$41,$41,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$81,$81,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$81
        .byte   $81,$41,$89,$89,$89,$41,$09,$09
        .byte   $09,$41,$89,$89,$89,$41,$81,$81
        .byte   $41,$89,$89,$89,$41,$09,$09,$09
        .byte   $41,$89,$89,$89,$41,$81,$81,$41
        .byte   $89,$89,$89,$41,$09,$09,$09,$41
        .byte   $89,$89,$89,$41,$81,$81,$41,$4A
        .byte   $4A,$4A,$41,$4A,$4A,$4A,$4A,$4A
        .byte   $4A,$4A,$4A,$81,$81,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$81,$81,$41,$49,$49,$49
        .byte   $41,$49,$49,$49,$41,$09,$09,$09
        .byte   $41,$81,$81,$41,$49,$49,$49,$41
        .byte   $49,$49,$49,$41,$09,$09,$09,$41
        .byte   $81,$81,$41,$49,$49,$49,$41,$89
        .byte   $89,$89,$41,$09,$09,$09,$41,$81
        .byte   $81,$4A,$4A,$4A,$4A,$4A,$4A,$4A
        .byte   $4A,$41,$4A,$4A,$4A,$4A,$81,$81
        .byte   $41,$41,$41,$41,$41,$4A,$4A,$4A
        .byte   $41,$4A,$4A,$4A,$41,$81,$81,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $98,$81,$81,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $81,$81,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$81
        .byte   $81,$41,$09,$09,$09,$41,$49,$49
        .byte   $49,$41,$89,$89,$89,$41,$81,$81
        .byte   $41,$09,$09,$09,$41,$49,$49,$49
        .byte   $41,$89,$89,$89,$41,$81,$81,$41
        .byte   $09,$09,$09,$41,$49,$49,$49,$41
        .byte   $09,$09,$09,$41,$81,$81,$41,$4A
        .byte   $4A,$4A,$4A,$4A,$4A,$4A,$4A,$4A
        .byte   $4A,$4A,$41,$81,$81,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$81,$81,$41,$89,$89,$89
        .byte   $41,$4B,$4B,$4B,$41,$0B,$0B,$0B
        .byte   $41,$81,$81,$41,$89,$89,$89,$41
        .byte   $4B,$4B,$4B,$41,$0B,$0B,$0B,$41
        .byte   $81,$81,$41,$49,$49,$49,$41,$4B
        .byte   $4B,$4B,$41,$0B,$0B,$0B,$41,$81
        .byte   $81,$41,$4A,$4A,$4A,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$4B,$41,$81,$81
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$98,$98
        .byte   $81,$81,$98,$98,$98,$98,$98,$98
        .byte   $98,$98,$98,$98,$98,$98,$81,$81
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$81,$81,$41,$41
        .byte   $89,$89,$89,$41,$41,$09,$09,$09
        .byte   $41,$41,$81,$81,$41,$41,$89,$89
        .byte   $89,$41,$41,$09,$09,$09,$41,$41
        .byte   $81,$81,$41,$41,$89,$89,$89,$41
        .byte   $41,$09,$09,$09,$41,$41,$81,$81
        .byte   $41,$4A,$4A,$4A,$4A,$4A,$4A,$4A
        .byte   $4A,$4A,$4A,$41,$81,$81,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $41,$41,$81,$81,$41,$41,$06,$06
        .byte   $06,$41,$41,$09,$09,$49,$41,$41
        .byte   $81,$81,$41,$41,$06,$06,$06,$41
        .byte   $41,$09,$09,$49,$41,$41,$81,$81
        .byte   $41,$41,$06,$06,$06,$41,$41,$49
        .byte   $49,$49,$41,$41,$81,$81,$41,$46
        .byte   $46,$46,$46,$46,$41,$4A,$4A,$4A
        .byte   $41,$41,$81,$81,$41,$41,$41,$41
        .byte   $41,$41,$41,$41,$41,$41,$41,$41
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$0B,$0B,$41,$41,$41,$41
        .byte   $41,$41,$81,$81,$0B,$0B,$41,$87
        .byte   $87,$87,$4A,$41,$81,$81,$0B,$0B
        .byte   $41,$47,$47,$87,$4A,$41,$81,$81
        .byte   $0B,$0B,$41,$47,$87,$87,$4A,$41
        .byte   $81,$81,$0B,$0B,$41,$41,$41,$41
        .byte   $41,$41,$81,$81,$0B,$0B,$41,$41
        .byte   $41,$41,$41,$41,$81,$81,$0B,$0B
        .byte   $41,$41,$41,$41,$4A,$41,$81,$81
        .byte   $0B,$0B,$41,$87,$87,$87,$4A,$41
        .byte   $81,$81,$0B,$0B,$41,$87,$87,$87
        .byte   $4A,$41,$81,$81,$0B,$0B,$41,$87
        .byte   $87,$87,$4A,$41,$81,$81,$0B,$0B
        .byte   $41,$41,$41,$41,$4A,$41,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$01,$0B,$41,$49
        .byte   $49,$49,$49,$49,$81,$81,$01,$0B
        .byte   $41,$49,$49,$49,$4A,$49,$81,$81
        .byte   $01,$0B,$41,$89,$89,$89,$4A,$4A
        .byte   $81,$81,$01,$0B,$41,$89,$89,$89
        .byte   $4A,$4A,$81,$81,$01,$0B,$41,$89
        .byte   $89,$89,$4A,$4A,$81,$81,$01,$0B
        .byte   $41,$49,$49,$49,$4A,$4A,$81,$81
        .byte   $01,$0B,$41,$49,$49,$49,$49,$49
        .byte   $81,$81,$01,$0B,$41,$49,$49,$49
        .byte   $49,$49,$81,$81,$01,$0B,$41,$49
        .byte   $49,$49,$4A,$49,$81,$81,$01,$0B
        .byte   $41,$49,$49,$49,$4A,$4A,$81,$81
        .byte   $01,$01,$41,$49,$49,$49,$4A,$4A
        .byte   $81,$81,$01,$0B,$41,$49,$49,$49
        .byte   $4A,$4A,$81,$81,$01,$0B,$41,$49
        .byte   $49,$49,$4A,$4A,$81,$81,$01,$0B
        .byte   $41,$49,$49,$49,$49,$49,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$01,$0B,$41,$49
        .byte   $49,$49,$49,$49,$81,$81,$01,$0B
        .byte   $41,$49,$49,$49,$49,$49,$81,$81
        .byte   $01,$0B,$41,$89,$89,$89,$4A,$4A
        .byte   $81,$81,$01,$0B,$41,$89,$89,$89
        .byte   $4A,$4A,$81,$81,$01,$01,$41,$89
        .byte   $89,$89,$4A,$4A,$81,$81,$01,$0B
        .byte   $41,$49,$49,$49,$49,$49,$81,$81
        .byte   $01,$0B,$41,$49,$49,$49,$49,$49
        .byte   $81,$81,$01,$0B,$41,$49,$49,$49
        .byte   $49,$49,$81,$81,$01,$0B,$41,$89
        .byte   $89,$89,$4A,$4A,$81,$81,$01,$0B
        .byte   $41,$89,$89,$89,$4A,$4A,$81,$81
        .byte   $01,$0B,$41,$89,$89,$89,$4A,$4A
        .byte   $81,$81,$01,$0B,$41,$49,$49,$49
        .byte   $49,$49,$81,$81,$01,$0B,$41,$49
        .byte   $49,$49,$49,$49,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$01
        .byte   $01,$41,$49,$49,$49,$49,$49,$49
        .byte   $49,$49,$49,$49,$81,$81,$01,$01
        .byte   $41,$49,$49,$49,$4A,$49,$49,$49
        .byte   $49,$4A,$49,$81,$81,$01,$0B,$41
        .byte   $89,$89,$49,$4A,$49,$0A,$0A,$CA
        .byte   $4A,$4A,$81,$81,$01,$0B,$41,$89
        .byte   $89,$49,$4A,$49,$0A,$0A,$CA,$4A
        .byte   $4A,$81,$81,$01,$0B,$41,$89,$89
        .byte   $49,$4A,$49,$0A,$0A,$CA,$4A,$4A
        .byte   $81,$81,$01,$0B,$41,$49,$49,$49
        .byte   $4A,$49,$49,$49,$49,$4A,$49,$81
        .byte   $81,$01,$01,$41,$49,$49,$49,$49
        .byte   $49,$49,$49,$49,$49,$49,$81,$81
        .byte   $01,$0B,$41,$49,$49,$49,$4A,$49
        .byte   $49,$49,$49,$4A,$49,$81,$81,$01
        .byte   $0B,$41,$89,$89,$C9,$4A,$4A,$4A
        .byte   $4A,$CA,$4A,$4A,$81,$81,$01,$0B
        .byte   $41,$89,$89,$C9,$4A,$4A,$4A,$4A
        .byte   $CA,$4A,$4A,$81,$81,$01,$01,$41
        .byte   $89,$89,$C9,$4A,$4A,$4A,$4A,$CA
        .byte   $4A,$4A,$81,$81,$01,$01,$41,$49
        .byte   $49,$49,$4A,$49,$49,$49,$49,$4A
        .byte   $49,$81,$81,$01,$01,$41,$49,$49
        .byte   $49,$49,$49,$49,$49,$49,$49,$49
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$81,$81,$0B,$0B,$41,$41
        .byte   $41,$41,$41,$41,$41,$81,$81,$0B
        .byte   $0B,$41,$00,$00,$00,$41,$4A,$41
        .byte   $81,$81,$0B,$0B,$41,$00,$00,$00
        .byte   $41,$4A,$41,$81,$81,$0B,$0B,$41
        .byte   $00,$00,$00,$41,$4A,$41,$81,$81
        .byte   $0B,$0B,$41,$41,$41,$41,$41,$4A
        .byte   $41,$81,$81,$0B,$0B,$41,$41,$41
        .byte   $41,$41,$41,$41,$81,$81,$0B,$0B
        .byte   $41,$41,$41,$41,$41,$41,$41,$81
        .byte   $81,$0B,$0B,$41,$01,$01,$81,$41
        .byte   $4A,$41,$81,$81,$0B,$0B,$41,$01
        .byte   $01,$81,$41,$4A,$41,$81,$81,$0B
        .byte   $0B,$41,$01,$01,$81,$81,$4A,$41
        .byte   $81,$81,$0B,$0B,$41,$01,$01,$01
        .byte   $01,$4A,$41,$81,$81,$0B,$0B,$41
        .byte   $41,$41,$41,$41,$41,$41,$81,$81
        .byte   $81,$81,$81,$81,$81,$81,$81,$81
        .byte   $81,$81,$F0,$C0,$03,$F0,$F0,$C1
        .byte   $03,$F8,$F0,$C0,$43,$00,$F8,$C2
        .byte   $03,$F0,$F8,$C2,$43,$00,$00,$C0
        .byte   $83,$F0,$00,$C1,$83,$F8,$00,$C0
        .byte   $C3,$00,$80,$F0,$C3,$03,$F0,$F0
        .byte   $C4,$03,$F8,$F0,$C3,$43,$00,$F8
        .byte   $C5,$03,$F0,$F8,$C5,$43,$00,$00
        .byte   $C3,$83,$F0,$00,$C4,$83,$F8,$00
        .byte   $C3,$C3,$00,$80,$F0,$C6,$03,$F0
        .byte   $F0,$C7,$03,$F8,$F0,$C6,$43,$00
        .byte   $F8,$C8,$03,$F0,$F8,$C8,$43,$00
        .byte   $00,$C6,$83,$F0,$00,$C7,$83,$F8
        .byte   $00,$C6,$C3,$00,$80,$F0,$C9,$03
        .byte   $F0,$F0,$CA,$03,$F8,$F0,$C9,$43
        .byte   $00,$F8,$CB,$03,$F0,$F8,$CB,$43
        .byte   $00,$00,$C9,$83,$F0,$00,$CA,$83
        .byte   $F8,$00,$C9,$C3,$00,$80,$F0,$CC
        .byte   $03,$F0,$F0,$CD,$03,$F8,$F0,$CC
        .byte   $43,$00,$F8,$CE,$03,$F0,$F8,$CE
        .byte   $43,$00,$00,$CC,$83,$F0,$00,$CD
        .byte   $83,$F8,$00,$CC,$C3,$00,$80,$F0
        .byte   $CF,$03,$F0,$F0,$D0,$03,$F8,$F0
        .byte   $CF,$43,$00,$F8,$D1,$03,$F0,$F8
        .byte   $D1,$43,$00,$00,$CF,$83,$F0,$00
        .byte   $D0,$83,$F8,$00,$CF,$C3,$00,$80
        .byte   $F0,$D2,$03,$F0,$F0,$D3,$03,$F8
        .byte   $F0,$D2,$43,$00,$F8,$D4,$03,$F0
        .byte   $F8,$D4,$43,$00,$00,$D2,$83,$F0
        .byte   $00,$D3,$83,$F8,$00,$D2,$C3,$00
        .byte   $80,$F0,$D5,$03,$F0,$F0,$D6,$03
        .byte   $F8,$F0,$D5,$43,$00,$F8,$D7,$03
        .byte   $F0,$F8,$D7,$43,$00,$00,$D5,$83
        .byte   $F0,$00,$D6,$83,$F8,$00,$D5,$C3
        .byte   $00,$80,$F0,$DA,$03,$F0,$F0,$DA
        .byte   $03,$F8,$F0,$DA,$43,$00,$F8,$DA
        .byte   $03,$F0,$F8,$D8,$03,$F8,$F8,$DA
        .byte   $43,$00,$00,$DA,$83,$F0,$00,$DA
        .byte   $83,$F8,$00,$DA,$C3,$00,$80,$F0
        .byte   $DA,$03,$F0,$F0,$DA,$03,$F8,$F0
        .byte   $DA,$43,$00,$F8,$DA,$03,$F0,$F8
        .byte   $D9,$03,$F8,$F8,$DA,$43,$00,$00
        .byte   $DA,$83,$F0,$00,$DA,$83,$F8,$00
        .byte   $DA,$C3,$00,$80,$F8,$E0,$03,$F8
        .byte   $F8,$E1,$03,$00,$00,$F0,$03,$F8
        .byte   $00,$F1,$03,$00,$80,$F8,$E2,$03
        .byte   $F8,$F8,$E3,$03,$00,$00,$F2,$03
        .byte   $F8,$00,$F3,$03,$00,$80,$F8,$E4
        .byte   $03,$F8,$F8,$E5,$03,$00,$00,$F4
        .byte   $03,$F8,$00,$F5,$03,$00,$80,$F8
        .byte   $D9,$03,$F8,$80,$F8,$E6,$03,$F8
        .byte   $F8,$E7,$03,$00,$00,$F6,$03,$F8
        .byte   $00,$F7,$03,$00,$80,$F8,$E8,$03
        .byte   $F8,$F8,$E9,$03,$00,$00,$F8,$03
        .byte   $F8,$00,$F9,$03,$00,$80,$F8,$EA
        .byte   $03,$F8,$F8,$EB,$03,$00,$00,$FA
        .byte   $03,$F8,$00,$FB,$03,$00,$80,$00
        .byte   $D0,$00,$00,$00,$D1,$00,$08,$00
        .byte   $D2,$00,$10,$00,$D3,$00,$18,$08
        .byte   $D4,$00,$00,$08,$D5,$00,$08,$08
        .byte   $D6,$00,$10,$08,$D7,$00,$18,$80
        .byte   $00,$D8,$00,$00,$00,$D9,$00,$08
        .byte   $00,$DA,$00,$10,$00,$DB,$00,$18
        .byte   $08,$DC,$00,$00,$08,$DD,$00,$08
        .byte   $08,$DE,$00,$10,$08,$DF,$00,$18
        .byte   $80,$00,$CA,$00,$00,$00,$CB,$00
        .byte   $08,$00,$CB,$00,$10,$00,$CB,$00
        .byte   $18,$00,$CB,$00,$20,$00,$CC,$00
        .byte   $28,$08,$CD,$00,$00,$08,$CD,$00
        .byte   $26,$10,$CD,$00,$00,$10,$CD,$00
        .byte   $26,$18,$CE,$00,$00,$16,$CB,$00
        .byte   $08,$16,$CB,$00,$10,$16,$CB,$00
        .byte   $18,$16,$CB,$00,$20,$18,$CF,$00
        .byte   $28,$80,$00,$F0,$00,$08,$00,$F1
        .byte   $00,$10,$08,$F2,$00,$08,$08,$F3
        .byte   $00,$10,$08,$F4,$00,$18,$10,$F8
        .byte   $00,$00,$10,$F9,$00,$08,$18,$FE
        .byte   $00,$10,$80,$F3,$FD,$00,$F4,$80
        .byte   $F0,$FC,$00,$F0,$F2,$FD,$00,$F3
        .byte   $80,$EB,$FB,$00,$EB,$EF,$FC,$00
        .byte   $EF,$80,$E5,$FA,$00,$E8,$EB,$FB
        .byte   $00,$EB,$80,$E2,$FA,$00,$E6,$80
        .byte   $E4,$EF,$00,$E8,$80,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $20,$00,$00,$00,$00,$01,$00,$00
        .byte   $00,$FF,$FF,$FF,$FF,$EB,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FB,$FF,$FF,$FF,$FF,$FF,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$04,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$01,$48,$00
        .byte   $04,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$20,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $02,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$00,$00,$00,$00,$00
        .byte   $20,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$06,$00,$00
        .byte   $02,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $BF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$02,$00
        .byte   $02,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$BF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$02,$08
        .byte   $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $BF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FB,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$02,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$40,$00
        .byte   $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$02
        .byte   $00,$00,$00,$00,$00,$08,$00,$00
        .byte   $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $EF,$FF,$FF,$FF,$FF,$FF,$BF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$00,$00,$02,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$80,$10,$00,$00
        .byte   $00,$04,$00,$00,$04,$00,$02,$88
        .byte   $00
