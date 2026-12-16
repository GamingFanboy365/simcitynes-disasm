; PRG bank $04 (8 KiB). Banner screen helpers, mapped beside bank $03.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export BannerPalette, DrawBanner1CExtras, DrawBanner1CStrip0
.export DrawBanner1CStrip1, DrawBanner1CStrip2, DrawBanner1CStrip3
.export DrawBanner1CStrip4, DrawBanner1CStrip5, SetStripWidth4
.export StripVramOffset, QueueBanner1CStrip, Banner1CStripAttrs
.export Banner1CStripTiles, DrawBannerPicture, PictureRowOffsets
.export BannerPictureIndex, QueuePictureRow, Bank04Data

; Labels other banks may use (they are auto-imported there).

.segment "BANK04"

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
; Picks a palette for banner_number
BannerPalette:
        lda     banner_number
        cmp     #$08
        beq     @L800E
        cmp     #$09
        beq     @L8012
        lda     #$81
        bne     @L8014
@L800E:  lda     #$89
        bne     @L8014
@L8012:  lda     #$8A
@L8014:  jmp     LoadPalette

; Called from DrawBannerPage. Only for banner $1C: on page 0 draws strips 0-3, on later pages strips 4-5
DrawBanner1CExtras:
        lda     banner_number
        cmp     #$1C
        beq     @L801E
        rts

@L801E:  lda     tmp0
        bne     @L802F
        jsr     DrawBanner1CStrip0
        jsr     DrawBanner1CStrip1
        jsr     DrawBanner1CStrip2
        jsr     DrawBanner1CStrip3
        rts

@L802F:  jsr     DrawBanner1CStrip4
        jsr     DrawBanner1CStrip5
        rts

; 4-tile strip at row 6, column $11 (from the scroll), tiles 0-3 of Banner1CStripTiles
DrawBanner1CStrip0:
        jsr     SetStripWidth4
        lda     #$06
        sta     tmp0+1
        lda     #$11
        sta     tmp2
        jsr     StripVramOffset
        ldy     #$00
        jmp     QueueBanner1CStrip

; 4-tile strip at row 7, column $11, tiles 4-7
DrawBanner1CStrip1:
        jsr     SetStripWidth4
        lda     #$07
        sta     tmp0+1
        lda     #$11
        sta     tmp2
        jsr     StripVramOffset
        ldy     #$04
        jmp     QueueBanner1CStrip

; 4-tile strip at row 9, column $1A, tiles 8-11
DrawBanner1CStrip2:
        jsr     SetStripWidth4
        lda     #$09
        sta     tmp0+1
        lda     #$1A
        sta     tmp2
        jsr     StripVramOffset
        ldy     #$08
        jmp     QueueBanner1CStrip

; 4-tile strip at row $0A, column $1A, tiles 12-15
DrawBanner1CStrip3:
        jsr     SetStripWidth4
        lda     #$0A
        sta     tmp0+1
        lda     #$1A
        sta     tmp2
        jsr     StripVramOffset
        ldy     #$0C
        jmp     QueueBanner1CStrip

; 4-tile strip at row 6, column $16, tiles 16-19
DrawBanner1CStrip4:
        jsr     SetStripWidth4
        lda     #$06
        sta     tmp0+1
        lda     #$16
        sta     tmp2
        jsr     StripVramOffset
        ldy     #$10
        jmp     QueueBanner1CStrip

; 4-tile strip at row 7, column $16, tiles 20-23
DrawBanner1CStrip5:
        jsr     SetStripWidth4
        lda     #$07
        sta     tmp0+1
        lda     #$16
        sta     tmp2
        jsr     StripVramOffset
        ldy     #$14
        jmp     QueueBanner1CStrip

; tmp2+1 = 4
SetStripWidth4:
        lda     #$04
        sta     tmp2+1
        rts

; Row tmp0+1 and column tmp2 (from the scroll) with width tmp2+1 -> nametable offset in tmp2/tmp2+1; tmp4 = tiles before the row wraps, tmp4+1 = tiles after
StripVramOffset:
        lda     scroll_y
        lsr     a
        clc
        adc     tmp0+1
        cmp     #$1E
        bcc     @L80B9
        sbc     #$1E
@L80B9:  sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     tmp2
        cmp     #$20
        bcc     @L80C7
        sbc     #$20
@L80C7:  sta     tmp2
        lda     #$20
        sec
        sbc     tmp2
        cmp     tmp2+1
        bcs     @L80DD
        sta     tmp4
        lda     tmp2+1
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     @L80E5
@L80DD:  lda     tmp2+1
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@L80E5:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp2
        sta     tmp2
        txa
        adc     #$00
        sta     tmp2+1
        rts

; Y = offset: queues 4 ExRAM bytes from Banner1CStripAttrs and 4 tiles from Banner1CStripTiles at the place StripVramOffset found
QueueBanner1CStrip:
        sty     tmp0+1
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
        sta     tmp6
        lda     tmp4+1
        sta     tmp6+1
        inx
@L811E:  lda     Banner1CStripAttrs,y
        sta     ram_queue,x
        inx
        iny
        dec     tmp6
        bne     @L811E
        lda     tmp6+1
        beq     @L814D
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
        jmp     @L811E

@L814D:  stx     ram_queue_write
        ldy     tmp0+1
        ldx     ppu_queue_write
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
@L8167:  lda     Banner1CStripTiles,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp4
        bne     @L8167
        lda     tmp4+1
        beq     @L8196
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
        jmp     @L8167

@L8196:  stx     ppu_queue_write
        rts

; ExRAM bytes for the six strips (all $8B)
Banner1CStripAttrs:
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
        .byte   $8B,$8B,$8B,$8B,$8B,$8B,$8B,$8B
; Tiles for the six strips, 4 each
Banner1CStripTiles:
        .byte   $04,$05,$06,$09,$14,$15,$16,$19
        .byte   $04,$07,$08,$09,$14,$17,$18,$19
        .byte   $00,$01,$02,$03,$10,$11,$12,$13
; Called from DrawBannerPage. If BannerPictureIndex has a picture for banner_number, queues its 3x3 tiles and ExRAM bytes (data at $82CB and $8352, 9 bytes per picture) row by row
DrawBannerPicture:
        ldx     banner_number
        lda     BannerPictureIndex,x
        bpl     @L81D1
        rts

@L81D1:  ldx     #$02
        stx     tmp0+1
@L81D5:  pha
        ldx     #$09
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        sta     tmp2
        clc
        adc     #$CB
        sta     cursor_map_ptr
        txa
        adc     #$82
        sta     cursor_map_ptr+1
        lda     tmp2
        clc
        adc     #$52
        sta     tool_tiles_ptr
        txa
        adc     #$83
        sta     tool_tiles_ptr+1
        jsr     PictureRowAddress
        ldx     tmp0+1
        ldy     PictureRowOffsets,x
        jsr     QueuePictureRow
        pla
        dec     tmp0+1
        bpl     @L81D5
        rts

; Offset of each picture row in its 9 bytes (0, 3, 6)
PictureRowOffsets:
        .byte   $00,$03,$06
; Per banner_number: picture 0-14, or $80 for none
BannerPictureIndex:
        .byte   $80,$80,$00,$80,$80,$80,$80,$80
        .byte   $80,$80,$80,$01,$80,$02,$03,$04
        .byte   $05,$06,$07,$08,$09,$80,$0A,$0B
        .byte   $0C,$0D,$0E,$80,$80,$80,$80,$80
        .byte   $80,$80,$80,$80
; Queues 3 ExRAM bytes from ($C3),Y and 3 tiles from ($C1),Y at the place PictureRowAddress found
QueuePictureRow:
        tya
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
        sta     tmp6
        lda     tmp4+1
        sta     tmp6+1
        inx
@L8252:  lda     (tool_tiles_ptr),y
        sta     ram_queue,x
        inx
        iny
        dec     tmp6
        bne     @L8252
        lda     tmp6+1
        beq     @L8280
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
        jmp     @L8252

@L8280:  stx     ram_queue_write
        pla
        tay
        ldx     ppu_queue_write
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
@L829A:  lda     (cursor_map_ptr),y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp4
        bne     @L829A
        lda     tmp4+1
        beq     @L82C8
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
        jmp     @L829A

@L82C8:  stx     ppu_queue_write
        rts

; Screen and tile data for the banner screens; not decoded yet
Bank04Data:
        .byte   $3A,$3B,$3C,$4A,$4B,$4C,$5A,$5B
        .byte   $5C,$03,$04,$05,$13,$14,$15,$23
        .byte   $24,$25,$31,$32,$33,$41,$42,$43
        .byte   $51,$52,$53,$09,$0A,$0B,$19,$1A
        .byte   $1B,$29,$2A,$2B,$06,$07,$08,$16
        .byte   $17,$18,$26,$27,$28,$DD,$DE,$DF
        .byte   $ED,$EE,$EF,$FD,$FE,$FF,$A6,$A7
        .byte   $A8,$B6,$B7,$B8,$C6,$C7,$C8,$A9
        .byte   $AA,$AB,$B9,$BA,$BB,$C9,$CA,$CB
        .byte   $A0,$A1,$A2,$B0,$B1,$B2,$C0,$C1
        .byte   $C2,$A3,$A4,$A5,$B3,$B4,$B5,$C3
        .byte   $C4,$C5,$D0,$D1,$D2,$E0,$E1,$E2
        .byte   $F0,$F1,$F2,$00,$01,$02,$10,$11
        .byte   $12,$20,$21,$22,$AC,$AD,$AE,$BC
        .byte   $BD,$BE,$CC,$CD,$CE,$0C,$0D,$0E
        .byte   $1C,$1D,$1E,$2C,$2D,$2E,$37,$38
        .byte   $39,$47,$48,$49,$57,$58,$59,$D2
        .byte   $D2,$D2,$D2,$92,$D2,$D2,$D2,$D2
        .byte   $92,$92,$92,$92,$92,$92,$92,$92
        .byte   $92,$92,$92,$92,$92,$92,$92,$12
        .byte   $12,$12,$D2,$D2,$D2,$D2,$D2,$D2
        .byte   $D2,$D2,$D2,$92,$D2,$D2,$92,$92
        .byte   $92,$92,$92,$92,$12,$92,$92,$12
        .byte   $92,$92,$12,$12,$12,$12,$12,$12
        .byte   $12,$12,$12,$52,$12,$12,$92,$92
        .byte   $92,$92,$92,$92,$12,$92,$92,$D2
        .byte   $52,$52,$D2,$52,$52,$D2,$D2,$D2
        .byte   $D2,$D2,$D2,$52,$52,$52,$52,$52
        .byte   $D2,$12,$12,$12,$12,$12,$12,$52
        .byte   $52,$52,$D2,$12,$D2,$D2,$12,$D2
        .byte   $12,$12,$D2,$D2,$92,$92,$D2,$92
        .byte   $92,$D2,$D2,$D2,$D2,$D2,$D2,$92
        .byte   $92,$92,$D2,$92,$D2,$12,$12,$12
        .byte   $12,$12,$12,$12,$12,$12,$FB,$FB
        .byte   $FC,$FB,$FB,$FB,$FC,$FB,$FC,$FB
        .byte   $FB,$FC,$FB,$FC,$FC,$FC,$FC,$FC
        .byte   $FC,$FC,$FC,$FB,$FC,$FC,$FC,$FC
        .byte   $FC,$FC,$FC,$FC,$FB,$FB,$FB,$FB
        .byte   $FB,$FB,$FB,$FB,$FB,$FB,$01,$01
        .byte   $01,$01,$01,$01,$02,$01,$02,$02
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$71,$71
        .byte   $7B,$72,$72,$72,$73,$75,$76,$78
        .byte   $7A,$7B,$75,$7B,$7B,$7B,$7B,$7B
        .byte   $7B,$7B,$7B,$71,$7B,$7B,$7B,$7B
        .byte   $7B,$7C,$7D,$7C,$7A,$7D,$7A,$7A
        .byte   $7A,$7A,$84,$84,$84,$84,$84,$84
        .byte   $84,$84,$84,$84,$84,$84,$84,$84
        .byte   $84,$84,$84,$84,$84,$84,$84,$84
        .byte   $84,$84,$84,$84,$84,$84,$84,$84
        .byte   $84,$84,$84,$84,$84,$84,$03,$04
        .byte   $02,$05,$00,$0E,$0F,$0C,$0D,$01
        .byte   $10,$11,$12,$20,$20,$9C,$20,$20
        .byte   $1F,$C8,$A0,$9C,$9C,$D4,$D4,$20
        .byte   $20,$20,$20,$20,$20,$20,$B8,$B8
        .byte   $B8,$B8,$B8,$C0,$B8,$B8,$B8,$B8
        .byte   $B8,$B8,$B8,$B8,$B8,$B8,$B8,$B8
        .byte   $B8,$3C,$D3,$68,$57,$DD,$B3,$13
        .byte   $7C,$A0,$E7,$70,$CF,$12,$7E,$D3
        .byte   $20,$8B,$FF,$96,$85,$85,$86,$87
        .byte   $87,$88,$89,$89,$89,$89,$8A,$8A
        .byte   $8B,$8B,$8B,$8C,$8C,$8C,$8D,$7B
        .byte   $12,$B4,$90,$3B,$B7,$C5,$63,$97
        .byte   $AB,$25,$CA,$E0,$55,$B7,$F5,$53
        .byte   $CE,$3C,$85,$86,$86,$87,$88,$88
        .byte   $88,$89,$89,$89,$8A,$8A,$8A,$8B
        .byte   $8B,$8B,$8C,$8C,$8D,$BE,$55,$04
        .byte   $CA,$9A,$BC,$5E,$92,$A8,$21,$B9
        .byte   $D1,$40,$A6,$EE,$4A,$C1,$2F,$EF
        .byte   $85,$86,$87,$87,$88,$88,$89,$89
        .byte   $89,$8A,$8A,$8A,$8B,$8B,$8B,$8C
        .byte   $8C,$8D,$8D,$C8,$5E,$2D,$D3,$A6
        .byte   $C0,$5F,$93,$A9,$22,$C0,$D7,$4A
        .byte   $AE,$F1,$4E,$C7,$35,$F5,$85,$86
        .byte   $87,$87,$88,$88,$89,$89,$89,$8A
        .byte   $8A,$8A,$8B,$8B,$8B,$8C,$8C,$8D
        .byte   $8D,$26,$10,$11,$29,$11,$10,$00
        .byte   $00,$00,$2A,$12,$13,$14,$13,$14
        .byte   $00,$00,$00,$15,$13,$14,$13,$14
        .byte   $13,$14,$13,$14,$12,$16,$13,$14
        .byte   $13,$14,$13,$14,$13,$14,$18,$19
        .byte   $18,$19,$18,$19,$18,$19,$14,$15
        .byte   $17,$15,$12,$15,$17,$15,$12,$00
        .byte   $00,$00,$26,$10,$11,$29,$11,$10
        .byte   $06,$04,$04,$06,$04,$04,$FF,$08
        .byte   $01,$10,$10,$08,$08,$0C,$0C,$FF
        .byte   $06,$03,$10,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$40,$80,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$10,$10,$10
        .byte   $10,$10,$10,$10,$10,$20,$04,$0C
        .byte   $04,$08,$04,$0C,$04,$08,$FF,$26
        .byte   $01,$06,$04,$04,$06,$04,$04,$FF
        .byte   $08,$01,$00,$0E,$0F,$00,$00,$00
        .byte   $00,$00,$00,$00,$0E,$38,$10,$B0
        .byte   $F0,$F0,$68,$FF,$05,$01,$38,$00
        .byte   $26,$10,$11,$29,$11,$10,$00,$00
        .byte   $00,$2A,$18,$19,$18,$19,$00,$00
        .byte   $00,$1A,$14,$13,$14,$13,$14,$13
        .byte   $14,$13,$16,$15,$14,$15,$16,$18
        .byte   $19,$18,$19,$18,$19,$18,$19,$16
        .byte   $15,$17,$16,$15,$17,$16,$18,$19
        .byte   $18,$19,$18,$19,$18,$19,$00,$00
        .byte   $00,$26,$10,$11,$29,$11,$10,$06
        .byte   $04,$04,$06,$04,$04,$FF,$08,$01
        .byte   $10,$08,$08,$0C,$0C,$FF,$06,$01
        .byte   $40,$10,$08,$08,$0C,$0C,$08,$08
        .byte   $0C,$0C,$10,$10,$10,$10,$08,$08
        .byte   $0C,$0C,$08,$08,$0C,$0C,$08,$04
        .byte   $10,$08,$04,$10,$40,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$FF,$25,$01
        .byte   $06,$04,$04,$06,$04,$04,$FF,$08
        .byte   $01,$00,$0E,$0F,$00,$00,$00,$00
        .byte   $00,$00,$0E,$38,$10,$A0,$F0,$B8
        .byte   $FF,$04,$01,$38,$00,$1B,$1E,$1B
        .byte   $1E,$1B,$1E,$1B,$1C,$1F,$20,$1F
        .byte   $20,$1B,$1E,$1B,$1E,$1B,$1E,$1B
        .byte   $1C,$1B,$1B,$1E,$1B,$1E,$1B,$1E
        .byte   $1B,$1C,$1F,$20,$1F,$20,$00,$00
        .byte   $00,$1B,$1E,$1B,$1E,$1B,$1E,$1B
        .byte   $1C,$21,$15,$21,$15,$21,$21,$22
        .byte   $15,$1D,$2E,$23,$2E,$1D,$15,$24
        .byte   $12,$1C,$1B,$1E,$1B,$1E,$00,$00
        .byte   $00,$12,$00,$26,$27,$28,$29,$28
        .byte   $27,$08,$08,$0C,$0C,$08,$08,$0C
        .byte   $0C,$08,$08,$08,$08,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$40,$08,$08
        .byte   $0C,$0C,$08,$08,$0C,$0C,$08,$08
        .byte   $0C,$0C,$FF,$06,$01,$08,$08,$08
        .byte   $08,$08,$08,$08,$08,$40,$0C,$0C
        .byte   $08,$08,$30,$30,$04,$04,$04,$40
        .byte   $04,$04,$04,$30,$40,$20,$08,$08
        .byte   $0C,$0C,$FF,$06,$03,$40,$FD,$06
        .byte   $04,$04,$06,$04,$04,$FF,$08,$01
        .byte   $00,$00,$00,$00,$F0,$E0,$F0,$E0
        .byte   $F0,$E0,$F0,$00,$F0,$00,$F0,$00
        .byte   $F0,$00,$F0,$00,$F0,$00,$10,$00
        .byte   $10,$00,$10,$00,$10,$00,$10,$00
        .byte   $10,$20,$10,$20,$10,$20,$10,$00
        .byte   $00,$0E,$F0,$F0,$D4,$01,$01,$02
        .byte   $01,$03,$01,$04,$01,$03,$01,$02
        .byte   $01,$01,$01,$01,$01,$01,$0C,$01
        .byte   $01,$01,$01,$01,$01,$02,$01,$03
        .byte   $01,$04,$01,$03,$01,$02,$01,$01
        .byte   $F0,$8C,$38,$00,$26,$27,$28,$29
        .byte   $28,$27,$00,$00,$00,$2A,$14,$13
        .byte   $14,$13,$14,$13,$14,$13,$15,$2B
        .byte   $2E,$15,$2B,$2E,$15,$2B,$2E,$15
        .byte   $2B,$2E,$14,$13,$15,$14,$13,$15
        .byte   $14,$13,$14,$13,$14,$13,$14,$13
        .byte   $14,$00,$00,$00,$26,$27,$28,$29
        .byte   $28,$27,$00,$00,$00,$06,$04,$04
        .byte   $06,$04,$04,$FF,$08,$01,$10,$08
        .byte   $08,$08,$08,$08,$08,$08,$08,$08
        .byte   $04,$14,$08,$04,$14,$08,$04,$14
        .byte   $08,$04,$14,$18,$08,$10,$18,$08
        .byte   $10,$08,$08,$08,$08,$08,$08,$08
        .byte   $08,$40,$FF,$25,$02,$06,$04,$04
        .byte   $06,$04,$04,$FF,$08,$01,$00,$0E
        .byte   $0F,$00,$00,$00,$00,$00,$00,$0E
        .byte   $38,$10,$F0,$F0,$F0,$F0,$F0,$30
        .byte   $38,$00,$26,$27,$28,$29,$28,$27
        .byte   $26,$27,$28,$29,$28,$27,$26,$27
        .byte   $28,$29,$28,$27,$2A,$12,$15,$2B
        .byte   $2E,$30,$12,$15,$2B,$2E,$30,$48
        .byte   $49,$4A,$4B,$4A,$49,$48,$49,$4A
        .byte   $64,$12,$15,$2B,$2E,$30,$12,$15
        .byte   $2B,$2E,$30,$12,$14,$13,$14,$13
        .byte   $14,$13,$14,$13,$15,$2B,$2E,$15
        .byte   $2B,$2E,$15,$2B,$2E,$14,$13,$14
        .byte   $13,$14,$13,$14,$13,$14,$13,$12
        .byte   $00,$00,$00,$26,$27,$28,$29,$28
        .byte   $27,$00,$00,$00,$26,$27,$28,$29
        .byte   $06,$04,$04,$06,$04,$04,$06,$04
        .byte   $04,$06,$04,$04,$06,$04,$04,$06
        .byte   $04,$04,$10,$08,$04,$04,$04,$10
        .byte   $08,$04,$04,$04,$10,$06,$04,$04
        .byte   $06,$04,$04,$06,$04,$04,$10,$08
        .byte   $04,$04,$04,$10,$08,$04,$04,$04
        .byte   $10,$08,$08,$08,$08,$08,$08,$08
        .byte   $08,$08,$08,$04,$14,$08,$04,$14
        .byte   $08,$04,$14,$08,$08,$08,$08,$08
        .byte   $08,$08,$08,$08,$08,$40,$FF,$47
        .byte   $01,$06,$04,$04,$06,$04,$04,$FF
        .byte   $08,$01,$06,$04,$04,$06,$00,$0E
        .byte   $0E,$0F,$00,$02,$01,$00,$00,$00
        .byte   $00,$00,$0E,$2A,$2A,$10,$48,$2A
        .byte   $10,$F0,$90,$FF,$09,$01,$4C,$00
        .byte   $25,$25,$25,$25,$F0,$F0,$D4,$3C
        .byte   $00,$00,$00,$00,$04,$F0,$F0,$D4
        .byte   $3C,$00,$20,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$FF,$0A,$01,$08,$30
        .byte   $10,$10,$08,$08,$0C,$0C,$08,$08
        .byte   $0C,$0C,$FF,$0A,$01,$20,$20,$10
        .byte   $10,$10,$10,$10,$10,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$40,$10,$10
        .byte   $10,$10,$10,$10,$10,$FE,$32,$00
        .byte   $31,$13,$14,$13,$14,$13,$14,$13
        .byte   $1C,$00,$00,$00,$31,$32,$31,$32
        .byte   $13,$14,$13,$14,$13,$14,$13,$1C
        .byte   $00,$00,$00,$31,$32,$31,$32,$31
        .byte   $32,$31,$32,$33,$34,$33,$34,$33
        .byte   $34,$33,$34,$13,$14,$13,$1C,$13
        .byte   $14,$13,$1C,$13,$14,$13,$1C,$13
        .byte   $14,$13,$1C,$13,$14,$13,$1C,$13
        .byte   $14,$13,$1C,$37,$32,$37,$32,$37
        .byte   $32,$37,$32,$00,$F0,$FE,$03,$00
        .byte   $40,$20,$20,$10,$10,$10,$10,$10
        .byte   $10,$10,$08,$08,$08,$08,$08,$08
        .byte   $08,$08,$08,$08,$08,$08,$FE,$05
        .byte   $00,$38,$38,$39,$38,$39,$38,$3A
        .byte   $38,$3A,$3B,$38,$3A,$3B,$38,$3A
        .byte   $3B,$38,$3A,$3B,$38,$3A,$3B,$00
        .byte   $F0,$FE,$03,$00,$10,$10,$10,$10
        .byte   $10,$10,$10,$10,$00,$3C,$3D,$3C
        .byte   $3D,$3C,$3D,$3C,$3D,$00,$80,$00
        .byte   $08,$08,$0C,$0C,$08,$08,$0C,$0C
        .byte   $08,$08,$0C,$0C,$08,$08,$0C,$0C
        .byte   $08,$08,$0C,$0C,$08,$08,$0C,$0C
        .byte   $08,$08,$0C,$0C,$08,$08,$0C,$0C
        .byte   $40,$30,$0C,$A0,$60,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$08,$08,$0C
        .byte   $0C,$08,$08,$0C,$0C,$40,$30,$0C
        .byte   $A0,$60,$FE,$3C,$3E,$3F,$3E,$3F
        .byte   $3E,$3F,$3E,$41,$3E,$3F,$3E,$3F
        .byte   $3E,$3F,$3E,$41,$3E,$3F,$3E,$3F
        .byte   $3E,$3F,$3E,$3F,$3E,$3F,$3E,$3F
        .byte   $3E,$3F,$3E,$3F,$3E,$40,$3E,$41
        .byte   $3E,$3E,$3F,$3E,$3F,$3E,$3F,$3E
        .byte   $41,$3E,$3F,$3E,$3F,$3E,$3F,$3E
        .byte   $41,$3E,$40,$3E,$41,$3E,$00,$F0
        .byte   $FE,$03,$10,$10,$10,$10,$10,$10
        .byte   $10,$10,$30,$08,$08,$08,$08,$08
        .byte   $08,$08,$08,$10,$06,$04,$04,$06
        .byte   $04,$04,$06,$04,$04,$06,$04,$04
        .byte   $10,$0C,$0C,$0C,$0C,$0C,$0C,$0C
        .byte   $0C,$0C,$0C,$10,$10,$10,$10,$10
        .byte   $10,$10,$10,$10,$06,$04,$04,$06
        .byte   $04,$04,$06,$04,$04,$06,$04,$04
        .byte   $10,$0C,$0C,$0C,$0C,$0C,$0C,$0C
        .byte   $0C,$0C,$0C,$FE,$4B,$46,$47,$4C
        .byte   $4D,$46,$47,$4C,$4D,$47,$56,$57
        .byte   $56,$57,$56,$57,$56,$57,$58,$42
        .byte   $43,$44,$45,$44,$43,$42,$43,$44
        .byte   $45,$44,$43,$4E,$4F,$50,$51,$4F
        .byte   $50,$51,$4F,$50,$4F,$50,$46,$47
        .byte   $4C,$4D,$46,$47,$4C,$4D,$59,$48
        .byte   $49,$4A,$4B,$4A,$49,$48,$49,$4A
        .byte   $4B,$4A,$49,$55,$4F,$50,$54,$4F
        .byte   $50,$54,$4F,$50,$4F,$50,$00,$00
        .byte   $0E,$00,$00,$02,$00,$80,$80,$38
        .byte   $80,$98,$38,$88,$FE,$09,$00,$10
        .byte   $10,$FE,$04,$00,$52,$53,$00,$00
        .byte   $0F,$00,$01,$00,$80,$88,$70,$E0
        .byte   $70,$48,$FE,$08,$00,$06,$04,$04
        .byte   $06,$04,$04,$FF,$08,$02,$04,$04
        .byte   $04,$04,$06,$04,$04,$06,$10,$1A
        .byte   $08,$08,$0A,$0A,$08,$08,$0A,$5A
        .byte   $FF,$0A,$03,$0A,$0A,$06,$06,$3A
        .byte   $04,$04,$FF,$04,$07,$06,$04,$04
        .byte   $06,$04,$04,$FF,$08,$02,$00,$5A
        .byte   $5B,$5C,$5D,$5C,$5B,$00,$00,$00
        .byte   $5E,$5F,$5E,$5F,$60,$61,$62,$63
        .byte   $64,$65,$66,$67,$66,$67,$66,$67
        .byte   $66,$67,$00,$00,$00,$6E,$65,$6E
        .byte   $65,$68,$68,$6D,$00,$00,$00,$5A
        .byte   $5B,$5C,$5D,$5C,$5B,$0E,$0F,$02
        .byte   $01,$00,$00,$00,$00,$0E,$00,$54
        .byte   $10,$14,$2A,$F0,$F0,$30,$EA,$49
        .byte   $0B,$00,$E0,$E4,$F0,$F0,$30,$02
        .byte   $02,$FF,$04,$0A,$02,$02,$FF,$04
        .byte   $05,$02,$02,$FF,$04,$05,$02,$02
        .byte   $FF,$04,$04,$02,$02,$FF,$04,$04
        .byte   $02,$02,$FF,$04,$04,$02,$02,$FF
        .byte   $04,$15,$00,$69,$69,$69,$69,$69
        .byte   $69,$6A,$00,$00,$00,$6B,$6C,$00
        .byte   $00,$00,$71,$72,$00,$00,$00,$75
        .byte   $76,$00,$00,$00,$6F,$70,$00,$00
        .byte   $00,$73,$74,$00,$00,$00,$6B,$6C
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $0E,$02,$0E,$E0,$E4,$F0,$F0,$30
        .byte   $5C,$3C,$54,$00,$06,$04,$04,$06
        .byte   $04,$04,$FF,$08,$03,$06,$04,$04
        .byte   $06,$3C,$06,$04,$04,$06,$04,$04
        .byte   $FF,$08,$03,$06,$04,$04,$06,$00
        .byte   $77,$78,$79,$7A,$79,$78,$00,$00
        .byte   $00,$77,$78,$79,$7A,$7D,$7D,$7E
        .byte   $7F,$80,$7F,$7E,$00,$00,$00,$7D
        .byte   $7E,$7F,$80,$0E,$00,$02,$84,$3C
        .byte   $84,$00,$3C,$06,$04,$04,$06,$04
        .byte   $04,$06,$04,$04,$FD,$06,$04,$04
        .byte   $06,$04,$04,$FF,$08,$02,$06,$3C
        .byte   $06,$04,$04,$06,$04,$04,$FC,$06
        .byte   $04,$04,$06,$04,$04,$FF,$08,$02
        .byte   $06,$04,$04,$06,$00,$81,$81,$82
        .byte   $83,$84,$83,$82,$81,$82,$83,$00
        .byte   $84,$83,$82,$81,$82,$83,$00,$00
        .byte   $00,$84,$85,$85,$86,$87,$88,$87
        .byte   $86,$00,$85,$86,$87,$88,$87,$86
        .byte   $00,$00,$00,$85,$86,$87,$88,$00
        .byte   $0E,$00,$02,$3C,$84,$3C,$84,$00
        .byte   $06,$04,$04,$06,$04,$04,$06,$04
        .byte   $04,$10,$20,$40,$08,$30,$08,$08
        .byte   $0C,$0C,$08,$10,$08,$08,$08,$08
        .byte   $0C,$0C,$40,$08,$08,$08,$0C,$0C
        .byte   $FF,$06,$02,$06,$08,$08,$0C,$0C
        .byte   $FF,$06,$01,$10,$30,$06,$04,$04
        .byte   $06,$04,$04,$FF,$06,$01,$00,$00
        .byte   $26,$27,$28,$29,$28,$27,$26,$27
        .byte   $28,$2A,$14,$2E,$2F,$14,$13,$14
        .byte   $13,$14,$15,$2F,$15,$14,$13,$14
        .byte   $13,$14,$12,$13,$1F,$20,$1F,$20
        .byte   $00,$00,$00,$15,$13,$14,$13,$14
        .byte   $00,$00,$00,$14,$12,$48,$49,$4A
        .byte   $4B,$4A,$49,$FF,$06,$01,$0E,$0F
        .byte   $00,$00,$00,$02,$2A,$10,$E0,$E0
        .byte   $A6,$38,$00,$06,$04,$04,$06,$04
        .byte   $04,$FF,$08,$01,$06,$04,$04,$10
        .byte   $20,$40,$08,$30,$08,$08,$0C,$0C
        .byte   $FF,$06,$03,$08,$10,$08,$08,$08
        .byte   $08,$0C,$0C,$FF,$06,$02,$40,$06
        .byte   $04,$04,$06,$04,$04,$FF,$08,$01
        .byte   $06,$04,$04,$00,$26,$27,$28,$29
        .byte   $28,$27,$00,$00,$00,$26,$27,$28
        .byte   $2A,$14,$2E,$2F,$14,$13,$14,$13
        .byte   $14,$00,$00,$00,$15,$2F,$15,$14
        .byte   $13,$14,$13,$14,$00,$00,$00,$12
        .byte   $48,$49,$4A,$4B,$4A,$49,$00,$00
        .byte   $00,$48,$49,$4A,$0E,$0F,$00,$00
        .byte   $00,$02,$46,$10,$F0,$F0,$38,$46
        .byte   $00,$06,$04,$04,$06,$04,$04,$FF
        .byte   $08,$01,$06,$04,$04,$10,$50,$08
        .byte   $08,$0C,$0C,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$08,$08,$0C,$0C,$08
        .byte   $10,$08,$08,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$08,$10,$08,$08,$08
        .byte   $10,$08,$08,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$08,$08,$0C,$0C,$08
        .byte   $08,$0C,$0C,$40,$FE,$40,$06,$04
        .byte   $04,$06,$04,$04,$FF,$08,$01,$06
        .byte   $04,$04,$00,$26,$27,$28,$29,$28
        .byte   $27,$00,$00,$00,$26,$27,$28,$2A
        .byte   $14,$13,$14,$13,$14,$13,$14,$13
        .byte   $14,$13,$14,$13,$14,$13,$14,$13
        .byte   $14,$15,$2F,$15,$14,$13,$14,$13
        .byte   $14,$13,$14,$13,$14,$13,$14,$13
        .byte   $14,$13,$14,$13,$14,$15,$2F,$15
        .byte   $14,$15,$2F,$15,$14,$13,$14,$13
        .byte   $14,$13,$14,$13,$14,$13,$14,$13
        .byte   $14,$13,$14,$13,$14,$12,$00,$00
        .byte   $48,$49,$4A,$4B,$4A,$49,$00,$00
        .byte   $00,$48,$49,$4A,$0E,$0F,$00,$00
        .byte   $00,$00,$46,$10,$E0,$E0,$E0,$48
        .byte   $FE,$06,$00,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$03,$02
        .byte   $01,$01,$01,$01,$01,$01,$01,$6E
        .byte   $6D,$6D,$6D,$6D,$6D,$6B,$6C,$6E
        .byte   $6B,$6E,$6E,$6D,$6D,$6C,$70,$6B
        .byte   $6F,$6D,$6C,$6C,$6C,$6D,$6F,$6B
        .byte   $6B,$6D,$72,$75,$71,$71,$6A,$6E
        .byte   $6D,$6D,$6F,$8E,$8E,$8E,$8E,$8E
        .byte   $8E,$8E,$8E,$8E,$8E,$8E,$8E,$8E
        .byte   $8E,$8E,$8E,$8E,$8E,$8E,$8E,$8E
        .byte   $8E,$8E,$8E,$8E,$8E,$8E,$8E,$8E
        .byte   $8E,$8E,$8E,$8E,$8E,$8E,$8E,$02
        .byte   $03,$04,$05,$06,$07,$08,$09,$09
        .byte   $08,$09,$09,$09,$BF,$41,$8D,$D6
        .byte   $ED,$07,$22,$68,$C6,$47,$88,$0E
        .byte   $8B,$F8,$6A,$CC,$8E,$D6,$70,$E5
        .byte   $3A,$92,$E2,$4C,$E6,$21,$67,$CF
        .byte   $EE,$02,$D4,$AB,$DF,$64,$D1,$48
        .byte   $8E,$8F,$8F,$8F,$8F,$90,$90,$90
        .byte   $90,$91,$91,$92,$92,$92,$93,$93
        .byte   $94,$94,$95,$95,$96,$96,$96,$97
        .byte   $97,$98,$98,$98,$9A,$9C,$9C,$9D
        .byte   $9D,$9E,$9E,$9F,$C1,$8E,$CD,$8E
        .byte   $E1,$8E,$F8,$8E,$09,$8F,$20,$8F
        .byte   $36,$8F,$20,$47,$6F,$6F,$64,$20
        .byte   $6A,$6F,$62,$20,$4D,$72,$2E,$4D
        .byte   $61,$79,$6F,$72,$21,$0F,$59,$6F
        .byte   $75,$72,$20,$66,$69,$6E,$65,$20
        .byte   $63,$69,$74,$79,$20,$69,$73,$20
        .byte   $67,$72,$6F,$77,$2D,$69,$6E,$67
        .byte   $20,$76,$65,$72,$79,$20,$6E,$69
        .byte   $63,$65,$6C,$79,$2E,$0F,$49,$20
        .byte   $64,$6F,$6E,$2A,$74,$20,$73,$65
        .byte   $65,$20,$61,$6E,$79,$20,$70,$72
        .byte   $6F,$62,$6C,$65,$6D,$61,$72,$65
        .byte   $61,$73,$2C,$20,$73,$6F,$20,$6B
        .byte   $65,$65,$70,$20,$75,$70,$20,$74
        .byte   $68,$65,$0F,$67,$6F,$6F,$64,$20
        .byte   $77,$6F,$72,$6B,$21,$0F,$43,$8F
        .byte   $4D,$8F,$5F,$8F,$6C,$8F,$74,$8F
        .byte   $88,$8F,$20,$43,$6F,$6E,$67,$72
        .byte   $61,$74,$75,$6C,$61,$74,$69,$6F
        .byte   $6E,$73,$21,$0F,$20,$40,$24,$30
        .byte   $20,$62,$65,$63,$6F,$6D,$65,$73
        .byte   $0F,$61,$20,$74,$6F,$77,$6E,$2E
        .byte   $0F,$20,$59,$6F,$75,$72,$20,$70
        .byte   $6F,$70,$75,$6C,$61,$74,$69,$6F
        .byte   $6E,$20,$69,$73,$0F,$40,$23,$30
        .byte   $2E,$0F,$8F,$8F,$4D,$8F,$99,$8F
        .byte   $A9,$8F,$B1,$8F,$C6,$8F,$20,$40
        .byte   $24,$30,$20,$68,$61,$73,$20,$62
        .byte   $65,$63,$6F,$6D,$65,$0F,$61,$20
        .byte   $63,$69,$74,$79,$2E,$0F,$20,$53
        .byte   $65,$74,$74,$6C,$65,$20,$69,$6E
        .byte   $20,$61,$6E,$64,$20,$62,$75,$69
        .byte   $6C,$64,$0F,$79,$6F,$75,$72,$20
        .byte   $6F,$77,$6E,$20,$68,$6F,$75,$73
        .byte   $65,$3F,$0F,$D8,$8F,$4D,$8F,$5F
        .byte   $8F,$E2,$8F,$74,$8F,$88,$8F,$61
        .byte   $20,$63,$61,$70,$69,$74,$61,$6C
        .byte   $2E,$0F,$EF,$8F,$4D,$8F,$5F,$8F
        .byte   $F9,$8F,$74,$8F,$88,$8F,$61,$20
        .byte   $6D,$65,$74,$72,$6F,$70,$6F,$6C
        .byte   $69,$73,$2E,$0F,$09,$90,$4D,$8F
        .byte   $5F,$8F,$13,$90,$74,$8F,$88,$8F
        .byte   $61,$20,$6D,$65,$67,$61,$6C,$6F
        .byte   $70,$6F,$6C,$69,$73,$2E,$0F,$24
        .byte   $90,$2A,$90,$40,$90,$56,$90,$20
        .byte   $54,$72,$61,$66,$66,$69,$63,$20
        .byte   $69,$73,$20,$62,$75,$6D,$70,$65
        .byte   $72,$20,$74,$6F,$0F,$62,$75,$6D
        .byte   $70,$65,$72,$2E,$20,$52,$65,$73
        .byte   $69,$64,$65,$6E,$74,$73,$20,$61
        .byte   $72,$65,$0F,$62,$65,$63,$6F,$6D
        .byte   $69,$6E,$67,$20,$68,$6F,$73,$74
        .byte   $69,$6C,$65,$2E,$0F,$6A,$90,$72
        .byte   $90,$87,$90,$9E,$90,$B4,$90,$20
        .byte   $43,$6F,$6D,$6D,$75,$74,$65,$72
        .byte   $73,$20,$61,$72,$65,$20,$67,$72
        .byte   $69,$64,$2D,$0F,$6C,$6F,$63,$6B
        .byte   $65,$64,$2E,$20,$4D,$61,$73,$73
        .byte   $20,$74,$72,$61,$6E,$73,$69,$74
        .byte   $20,$69,$6E,$63,$6F,$6E,$67,$65
        .byte   $73,$74,$65,$64,$20,$61,$72,$65
        .byte   $61,$73,$20,$77,$6F,$75,$6C,$64
        .byte   $0F,$65,$61,$73,$65,$20,$74,$68
        .byte   $65,$20,$74,$65,$6E,$73,$69,$6F
        .byte   $6E,$2E,$0F,$C8,$90,$D4,$90,$EB
        .byte   $90,$01,$91,$18,$91,$2A,$91,$3F
        .byte   $91,$20,$54,$68,$65,$20,$63,$72
        .byte   $69,$6D,$65,$20,$72,$61,$74,$65
        .byte   $20,$69,$73,$20,$6D,$75,$63,$68
        .byte   $74,$6F,$6F,$20,$68,$69,$67,$68
        .byte   $2E,$20,$4D,$6F,$72,$65,$20,$70
        .byte   $6F,$6C,$69,$63,$65,$0F,$73,$74
        .byte   $61,$74,$69,$6F,$6E,$73,$20,$61
        .byte   $72,$65,$20,$6E,$65,$65,$64,$65
        .byte   $64,$20,$69,$6E,$20,$68,$69,$67
        .byte   $68,$20,$63,$72,$69,$6D,$65,$20
        .byte   $61,$72,$65,$61,$73,$2E,$0F,$20
        .byte   $41,$72,$65,$20,$74,$68,$65,$20
        .byte   $70,$6F,$6C,$69,$63,$65,$20,$31
        .byte   $30,$30,$25,$0F,$66,$75,$6E,$64
        .byte   $65,$64,$3F,$0F,$49,$91,$4F,$91
        .byte   $64,$91,$7A,$91,$20,$41,$20,$67
        .byte   $69,$61,$6E,$74,$20,$6D,$6F,$6E
        .byte   $73,$74,$65,$72,$20,$68,$61,$73
        .byte   $0F,$62,$65,$65,$6E,$20,$73,$69
        .byte   $67,$68,$74,$65,$64,$20,$6C,$65
        .byte   $76,$65,$6C,$69,$6E,$67,$0F,$70
        .byte   $61,$72,$74,$73,$20,$6F,$66,$20
        .byte   $40,$24,$30,$2E,$0F,$8A,$91,$96
        .byte   $91,$AA,$91,$C1,$91,$D8,$91,$EE
        .byte   $91,$03,$92,$20,$59,$6F,$75,$72
        .byte   $20,$63,$69,$74,$79,$20,$69,$73
        .byte   $20,$62,$65,$69,$6E,$67,$0F,$73
        .byte   $68,$61,$6B,$65,$6E,$20,$74,$6F
        .byte   $20,$72,$75,$62,$62,$6C,$65,$20
        .byte   $62,$79,$20,$61,$6E,$20,$65,$61
        .byte   $72,$74,$68,$71,$75,$61,$6B,$65
        .byte   $21,$20,$57,$65,$20,$6E,$65,$65
        .byte   $64,$20,$74,$6F,$20,$62,$65,$20
        .byte   $73,$75,$72,$65,$20,$61,$6E,$79
        .byte   $20,$66,$69,$72,$65,$73,$20,$61
        .byte   $72,$65,$0F,$70,$75,$74,$20,$6F
        .byte   $75,$74,$20,$61,$6E,$64,$20,$65
        .byte   $76,$65,$72,$79,$6F,$6E,$65,$0F
        .byte   $68,$61,$73,$20,$70,$6F,$77,$65
        .byte   $72,$2E,$0F,$10,$92,$1C,$92,$2A
        .byte   $92,$40,$92,$4F,$92,$64,$92,$78
        .byte   $92,$20,$4D,$72,$2E,$4D,$61,$79
        .byte   $6F,$72,$2C,$40,$24,$32,$0F,$62
        .byte   $61,$6E,$6B,$20,$77,$61,$6E,$74
        .byte   $73,$20,$74,$6F,$20,$62,$75,$69
        .byte   $6C,$64,$20,$61,$0F,$62,$72,$61
        .byte   $6E,$63,$68,$20,$6F,$66,$66,$69
        .byte   $63,$65,$2E,$0F,$20,$49,$66,$20
        .byte   $74,$68,$65,$72,$65,$20,$69,$73
        .byte   $20,$61,$6E,$6F,$74,$68,$65,$72
        .byte   $0F,$42,$61,$6E,$6B,$20,$62,$75
        .byte   $69,$6C,$74,$2C,$20,$79,$6F,$75
        .byte   $20,$63,$61,$6E,$0F,$62,$6F,$72
        .byte   $72,$6F,$77,$20,$6D,$6F,$72,$65
        .byte   $20,$6D,$6F,$6E,$65,$79,$2E,$0F
        .byte   $8D,$92,$97,$92,$A5,$92,$BC,$92
        .byte   $D3,$92,$EA,$92,$20,$4D,$72,$2E
        .byte   $4D,$61,$79,$6F,$72,$2C,$40,$24
        .byte   $31,$0F,$63,$69,$74,$79,$20,$77
        .byte   $61,$6E,$74,$73,$20,$74,$6F,$20
        .byte   $65,$73,$74,$61,$62,$6C,$69,$73
        .byte   $68,$61,$20,$73,$69,$73,$74,$65
        .byte   $72,$2D,$63,$69,$74,$79,$20,$72
        .byte   $65,$6C,$61,$74,$69,$6F,$6E,$2D
        .byte   $73,$68,$69,$70,$2E,$20,$57,$6F
        .byte   $75,$6C,$64,$20,$79,$6F,$75,$20
        .byte   $6C,$69,$6B,$65,$20,$74,$6F,$70
        .byte   $61,$72,$74,$69,$63,$69,$70,$61
        .byte   $74,$65,$3F,$0F,$0F,$FA,$92,$04
        .byte   $93,$1B,$93,$32,$93,$49,$93,$5F
        .byte   $93,$20,$4D,$72,$2E,$4D,$61,$79
        .byte   $6F,$72,$2C,$74,$68,$65,$20,$63
        .byte   $69,$74,$69,$7A,$65,$6E,$73,$20
        .byte   $6F,$66,$20,$74,$68,$65,$20,$63
        .byte   $69,$74,$79,$20,$64,$65,$6D,$61
        .byte   $6E,$64,$20,$65,$6E,$2D,$20,$74
        .byte   $65,$72,$74,$61,$69,$6E,$6D,$65
        .byte   $6E,$74,$2E,$20,$50,$65,$72,$68
        .byte   $61,$70,$73,$20,$77,$65,$73,$68
        .byte   $6F,$75,$6C,$64,$20,$6F,$70,$65
        .byte   $6E,$20,$61,$6E,$20,$41,$6D,$75
        .byte   $73,$65,$2D,$0F,$6D,$65,$6E,$74
        .byte   $20,$50,$61,$72,$6B,$2E,$0F,$6C
        .byte   $93,$74,$93,$8B,$93,$A2,$93,$B9
        .byte   $93,$20,$4D,$72,$2E,$4D,$61,$79
        .byte   $6F,$72,$2C,$74,$68,$65,$20,$63
        .byte   $69,$74,$69,$7A,$65,$6E,$73,$20
        .byte   $6F,$66,$20,$74,$68,$65,$20,$63
        .byte   $69,$74,$79,$20,$64,$65,$6D,$61
        .byte   $6E,$64,$20,$65,$6E,$2D,$20,$74
        .byte   $65,$72,$74,$61,$69,$6E,$6D,$65
        .byte   $6E,$74,$2E,$20,$50,$65,$72,$68
        .byte   $61,$70,$73,$20,$77,$65,$73,$68
        .byte   $6F,$75,$6C,$64,$20,$6F,$70,$65
        .byte   $6E,$20,$61,$20,$5A,$6F,$6F,$2E
        .byte   $0F,$CE,$93,$DE,$93,$F5,$93,$0C
        .byte   $94,$23,$94,$3A,$94,$51,$94,$68
        .byte   $94,$7E,$94,$20,$4D,$72,$2E,$4D
        .byte   $61,$79,$6F,$72,$2C,$74,$68,$65
        .byte   $20,$63,$69,$74,$69,$7A,$65,$6E
        .byte   $73,$20,$6F,$66,$20,$74,$68,$65
        .byte   $20,$63,$69,$74,$79,$20,$64,$65
        .byte   $6D,$61,$6E,$64,$20,$65,$6E,$2D
        .byte   $20,$74,$65,$72,$74,$61,$69,$6E
        .byte   $6D,$65,$6E,$74,$2E,$20,$50,$65
        .byte   $72,$68,$61,$70,$73,$20,$77,$65
        .byte   $73,$68,$6F,$75,$6C,$64,$20,$62
        .byte   $75,$69,$6C,$64,$20,$61,$20,$43
        .byte   $61,$73,$69,$6E,$6F,$2E,$20,$20
        .byte   $43,$61,$73,$69,$6E,$6F,$2A,$73
        .byte   $20,$67,$65,$6E,$65,$72,$61,$74
        .byte   $65,$20,$72,$65,$76,$2D,$65,$6E
        .byte   $75,$65,$2C,$62,$75,$74,$20,$73
        .byte   $6F,$6D,$65,$74,$69,$6D,$65,$73
        .byte   $20,$74,$68,$65,$20,$6E,$65,$69
        .byte   $67,$68,$62,$6F,$72,$73,$20,$63
        .byte   $6F,$6D,$70,$6C,$61,$69,$6E,$20
        .byte   $61,$2D,$0F,$62,$6F,$75,$74,$20
        .byte   $74,$68,$65,$20,$6E,$6F,$69,$73
        .byte   $65,$2E,$0F,$90,$94,$96,$94,$AD
        .byte   $94,$C4,$94,$20,$4E,$6F,$77,$20
        .byte   $74,$68,$61,$74,$20,$79,$6F,$75
        .byte   $20,$63,$61,$6E,$20,$63,$72,$65
        .byte   $2D,$20,$61,$74,$65,$20,$6D,$6F
        .byte   $72,$65,$20,$6C,$61,$6E,$64,$2C
        .byte   $20,$62,$65,$20,$73,$75,$72,$65
        .byte   $20,$74,$6F,$20,$75,$73,$65,$20
        .byte   $69,$74,$20,$77,$69,$73,$65,$6C
        .byte   $79,$2E,$0F,$D8,$94,$E6,$94,$FB
        .byte   $94,$12,$95,$29,$95,$37,$95,$44
        .byte   $95,$59,$95,$20,$4D,$72,$2E,$4D
        .byte   $61,$79,$6F,$72,$2C,$70,$65,$72
        .byte   $68,$61,$70,$73,$20,$77,$65,$0F
        .byte   $63,$61,$6E,$20,$62,$75,$69,$6C
        .byte   $64,$20,$61,$20,$6E,$65,$77,$20
        .byte   $50,$6F,$6C,$69,$63,$65,$20,$53
        .byte   $74,$61,$74,$69,$6F,$6E,$20,$66
        .byte   $6F,$72,$20,$74,$68,$65,$20,$50
        .byte   $6F,$6C,$69,$63,$65,$20,$44,$65
        .byte   $70,$61,$72,$74,$6D,$65,$6E,$74
        .byte   $20,$6F,$66,$0F,$40,$24,$30,$20
        .byte   $63,$69,$74,$79,$2E,$20,$49,$74
        .byte   $0F,$77,$69,$6C,$6C,$20,$73,$75
        .byte   $72,$65,$6C,$79,$20,$69,$6E,$63
        .byte   $72,$65,$61,$73,$65,$0F,$74,$68
        .byte   $65,$20,$6D,$6F,$72,$61,$6C,$20
        .byte   $6F,$66,$20,$74,$68,$65,$20,$66
        .byte   $6F,$72,$63,$65,$2E,$72,$95,$7C
        .byte   $95,$92,$95,$A9,$95,$BE,$95,$D3
        .byte   $95,$20,$4D,$72,$2E,$4D,$61,$79
        .byte   $6F,$72,$2C,$6F,$75,$72,$20,$66
        .byte   $69,$72,$65,$6D,$65,$6E,$0F,$6E
        .byte   $65,$65,$64,$20,$61,$20,$6E,$65
        .byte   $77,$20,$46,$69,$72,$65,$53,$74
        .byte   $61,$74,$69,$6F,$6E,$2E,$20,$57
        .byte   $69,$74,$68,$20,$62,$65,$74,$74
        .byte   $65,$72,$20,$77,$6F,$72,$6B,$69
        .byte   $6E,$67,$0F,$63,$6F,$6E,$64,$69
        .byte   $74,$69,$6F,$6E,$73,$2C,$74,$68
        .byte   $65,$79,$20,$77,$69,$6C,$6C,$0F
        .byte   $77,$6F,$72,$6B,$20,$6D,$75,$63
        .byte   $68,$20,$68,$61,$72,$64,$65,$72
        .byte   $2E,$0F,$E7,$95,$EF,$95,$06,$96
        .byte   $1D,$96,$34,$96,$20,$4C,$65,$74
        .byte   $2A,$73,$20,$65,$72,$65,$63,$74
        .byte   $20,$61,$20,$4D,$6F,$6E,$75,$6D
        .byte   $65,$6E,$74,$74,$6F,$20,$63,$6F
        .byte   $6D,$6D,$65,$6D,$6F,$72,$61,$74
        .byte   $65,$20,$74,$68,$65,$20,$31,$30
        .byte   $74,$68,$61,$6E,$6E,$69,$76,$65
        .byte   $72,$73,$61,$72,$79,$20,$6F,$66
        .byte   $20,$6F,$75,$72,$20,$66,$69,$6E
        .byte   $65,$74,$6F,$77,$6E,$2E,$0F,$3C
        .byte   $96,$44,$96,$5B,$96,$6E,$96,$83
        .byte   $96,$20,$4C,$65,$74,$2A,$73,$20
        .byte   $65,$72,$65,$63,$74,$20,$61,$20
        .byte   $4D,$6F,$6E,$75,$6D,$65,$6E,$74
        .byte   $74,$6F,$20,$63,$6F,$6D,$6D,$65
        .byte   $6D,$6F,$72,$61,$74,$65,$20,$74
        .byte   $68,$65,$0F,$31,$30,$30,$74,$68
        .byte   $20,$61,$6E,$6E,$69,$76,$65,$72
        .byte   $73,$61,$72,$79,$20,$6F,$66,$0F
        .byte   $6F,$75,$72,$20,$66,$61,$69,$72
        .byte   $20,$63,$69,$74,$79,$2E,$0F,$94
        .byte   $96,$9C,$96,$B0,$96,$C7,$96,$D3
        .byte   $96,$20,$4D,$72,$2E,$4D,$61,$79
        .byte   $6F,$72,$2C,$68,$6F,$77,$20,$61
        .byte   $62,$6F,$75,$74,$0F,$68,$6F,$6C
        .byte   $64,$69,$6E,$67,$20,$61,$20,$57
        .byte   $6F,$72,$6C,$64,$20,$45,$78,$70
        .byte   $6F,$73,$69,$2D,$74,$69,$6F,$6E
        .byte   $20,$69,$6E,$20,$40,$24,$30,$0F
        .byte   $63,$69,$74,$79,$2E,$20,$41,$6E
        .byte   $20,$45,$78,$70,$6F,$21,$0F,$E4
        .byte   $96,$EE,$96,$05,$97,$18,$97,$2C
        .byte   $97,$40,$97,$20,$4E,$65,$74,$20
        .byte   $45,$61,$72,$6E,$69,$6E,$67,$73
        .byte   $20,$66,$72,$6F,$6D,$20,$74,$68
        .byte   $65,$20,$45,$78,$70,$6F,$20,$69
        .byte   $73,$20,$40,$23,$31,$2E,$20,$4C
        .byte   $65,$74,$2A,$73,$0F,$65,$72,$65
        .byte   $63,$74,$20,$61,$20,$4D,$6F,$6E
        .byte   $75,$6D,$65,$6E,$74,$20,$74,$6F
        .byte   $0F,$63,$65,$6C,$65,$62,$72,$61
        .byte   $74,$65,$20,$74,$68,$65,$20,$57
        .byte   $6F,$72,$6C,$64,$0F,$45,$78,$70
        .byte   $6F,$73,$69,$74,$69,$6F,$6E,$2E
        .byte   $0F,$4E,$97,$5C,$97,$6F,$97,$7F
        .byte   $97,$96,$97,$AC,$97,$C3,$97,$DA
        .byte   $97,$20,$59,$6F,$75,$72,$20,$73
        .byte   $69,$73,$74,$65,$72,$20,$63,$69
        .byte   $74,$79,$2C,$0F,$40,$24,$31,$20
        .byte   $63,$69,$74,$79,$20,$73,$65,$6E
        .byte   $74,$20,$61,$0F,$53,$74,$61,$74
        .byte   $75,$65,$20,$6F,$66,$20,$4C,$69
        .byte   $62,$65,$72,$74,$79,$20,$61,$73
        .byte   $20,$61,$20,$67,$6F,$6F,$64,$77
        .byte   $69,$6C,$6C,$20,$67,$65,$73,$74
        .byte   $75,$72,$65,$2C,$63,$6F,$6D,$2D
        .byte   $0F,$6D,$65,$6D,$6F,$72,$61,$74
        .byte   $69,$6E,$67,$20,$35,$30,$20,$79
        .byte   $65,$61,$72,$73,$20,$6F,$66,$20
        .byte   $63,$6F,$6F,$70,$65,$72,$61,$74
        .byte   $69,$6F,$6E,$20,$62,$65,$74,$77
        .byte   $65,$65,$6E,$20,$6F,$75,$72,$74
        .byte   $77,$6F,$20,$63,$69,$74,$69,$65
        .byte   $73,$2E,$0F,$E8,$97,$EE,$97,$05
        .byte   $98,$1B,$98,$20,$4D,$72,$2E,$4D
        .byte   $61,$79,$6F,$72,$2C,$6C,$65,$74
        .byte   $2A,$73,$20,$62,$75,$69,$6C,$64
        .byte   $20,$61,$4C,$69,$62,$72,$61,$72
        .byte   $79,$20,$66,$6F,$72,$20,$74,$68
        .byte   $65,$20,$63,$69,$74,$69,$2D,$0F
        .byte   $7A,$65,$6E,$73,$2E,$0F,$23,$98
        .byte   $29,$98,$3E,$98,$55,$98,$20,$4D
        .byte   $72,$2E,$4D,$61,$79,$6F,$72,$2C
        .byte   $70,$65,$72,$68,$61,$70,$73,$20
        .byte   $77,$65,$0F,$73,$68,$6F,$75,$6C
        .byte   $64,$20,$65,$78,$70,$61,$6E,$64
        .byte   $20,$74,$68,$65,$20,$50,$61,$72
        .byte   $6B,$73,$69,$6E,$20,$6F,$75,$72
        .byte   $20,$66,$61,$69,$72,$20,$63,$69
        .byte   $74,$79,$2E,$0F,$69,$98,$73,$98
        .byte   $8A,$98,$93,$98,$A8,$98,$BF,$98
        .byte   $20,$4C,$65,$74,$2A,$73,$20,$62
        .byte   $75,$69,$6C,$64,$20,$61,$20,$52
        .byte   $61,$69,$6C,$72,$6F,$61,$64,$53
        .byte   $74,$61,$74,$69,$6F,$6E,$2E,$0F
        .byte   $20,$54,$68,$65,$20,$61,$72,$65
        .byte   $61,$20,$61,$72,$6F,$75,$6E,$64
        .byte   $20,$74,$68,$65,$0F,$53,$74,$61
        .byte   $74,$69,$6F,$6E,$20,$77,$69,$6C
        .byte   $6C,$20,$73,$75,$72,$65,$6C,$79
        .byte   $20,$62,$65,$20,$77,$65,$6C,$6C
        .byte   $2D,$64,$65,$76,$65,$6C,$6F,$70
        .byte   $65,$64,$2E,$0F,$D5,$98,$E7,$98
        .byte   $F7,$98,$09,$99,$1E,$99,$34,$99
        .byte   $42,$99,$56,$99,$6D,$99,$84,$99
        .byte   $99,$99,$D9,$9A,$AF,$99,$C3,$99
        .byte   $DA,$99,$F1,$99,$07,$9A,$1E,$9A
        .byte   $35,$9A,$F7,$92,$48,$9A,$5F,$9A
        .byte   $74,$9A,$88,$9A,$9F,$9A,$B6,$9A
        .byte   $CD,$9A,$F7,$92,$F7,$92,$20,$43
        .byte   $6F,$6E,$67,$72,$61,$74,$75,$6C
        .byte   $61,$74,$69,$6F,$6E,$73,$20,$4D
        .byte   $72,$2E,$0F,$4D,$61,$79,$6F,$72
        .byte   $21,$20,$41,$20,$6E,$65,$77,$20
        .byte   $74,$6F,$77,$6E,$20,$68,$61,$73
        .byte   $0F,$62,$65,$65,$6E,$20,$63,$72
        .byte   $65,$61,$74,$65,$64,$2E,$0F,$20
        .byte   $49,$2A,$6D,$20,$44,$72,$2E,$57
        .byte   $72,$69,$67,$68,$74,$2C,$20,$61
        .byte   $6E,$64,$0F,$49,$2A,$76,$65,$20
        .byte   $62,$65,$65,$6E,$20,$73,$65,$6E
        .byte   $74,$20,$74,$6F,$20,$68,$65,$6C
        .byte   $70,$20,$79,$6F,$75,$2E,$20,$57
        .byte   $68,$79,$20,$64,$6F,$6E,$2A,$74
        .byte   $20,$79,$6F,$75,$20,$67,$65,$74
        .byte   $20,$69,$6E,$76,$6F,$6C,$76,$65
        .byte   $64,$20,$61,$6E,$64,$20,$64,$65
        .byte   $76,$65,$6C,$6F,$70,$0F,$74,$68
        .byte   $65,$20,$74,$6F,$77,$6E,$20,$6F
        .byte   $6E,$20,$79,$6F,$75,$72,$20,$6F
        .byte   $77,$6E,$3F,$0F,$20,$53,$74,$61
        .byte   $72,$74,$20,$77,$69,$74,$68,$20
        .byte   $61,$20,$70,$6F,$77,$65,$72,$0F
        .byte   $70,$6C,$61,$6E,$74,$2C,$20,$74
        .byte   $68,$65,$6E,$20,$62,$75,$69,$6C
        .byte   $64,$20,$73,$6F,$6D,$65,$20,$72
        .byte   $6F,$61,$64,$73,$2E,$20,$41,$6C
        .byte   $6F,$6E,$67,$20,$74,$68,$65,$20
        .byte   $72,$6F,$61,$64,$73,$2C,$7A,$6F
        .byte   $6E,$65,$20,$66,$6F,$72,$20,$72
        .byte   $65,$73,$69,$64,$65,$6E,$74,$69
        .byte   $61,$6C,$2C,$0F,$63,$6F,$6D,$6D
        .byte   $65,$72,$63,$69,$61,$6C,$2C,$61
        .byte   $6E,$64,$20,$69,$6E,$64,$75,$73
        .byte   $72,$69,$2D,$61,$6C,$20,$61,$72
        .byte   $65,$61,$73,$2E,$20,$4E,$65,$78
        .byte   $74,$20,$63,$6F,$6E,$6E,$65,$63
        .byte   $74,$20,$70,$6F,$77,$65,$72,$20
        .byte   $6C,$69,$6E,$65,$73,$20,$74,$6F
        .byte   $20,$61,$6C,$6C,$0F,$7A,$6F,$6E
        .byte   $65,$73,$20,$74,$6F,$20,$6D,$61
        .byte   $6B,$65,$20,$79,$6F,$75,$72,$20
        .byte   $74,$6F,$77,$6E,$66,$75,$6E,$63
        .byte   $74,$69,$6F,$6E,$61,$6C,$2E,$20
        .byte   $63,$6F,$6E,$74,$69,$6E,$75,$65
        .byte   $0F,$64,$65,$76,$65,$6C,$6F,$70
        .byte   $6D,$65,$6E,$74,$20,$69,$6E,$20
        .byte   $74,$68,$69,$73,$0F,$77,$61,$79
        .byte   $2C,$20,$6D,$61,$69,$6E,$74,$61
        .byte   $69,$6E,$69,$6E,$67,$20,$61,$20
        .byte   $62,$61,$6C,$2D,$61,$6E,$63,$65
        .byte   $64,$20,$73,$6F,$63,$69,$65,$74
        .byte   $79,$20,$61,$6E,$64,$20,$77,$6F
        .byte   $72,$6B,$2D,$69,$6E,$67,$20,$74
        .byte   $6F,$77,$61,$72,$64,$73,$20,$61
        .byte   $20,$74,$68,$72,$69,$76,$69,$6E
        .byte   $67,$20,$6D,$65,$74,$72,$6F,$70
        .byte   $6F,$6C,$69,$73,$2E,$0F,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$B0,$0F,$F2,$9A,$04,$9B,$16
        .byte   $9B,$2C,$9B,$41,$9B,$58,$9B,$65
        .byte   $9B,$7C,$9B,$58,$9B,$93,$9B,$D9
        .byte   $9A,$AA,$9B,$C1,$9B,$D8,$9B,$58
        .byte   $9B,$EB,$9B,$F7,$92,$F7,$92,$F7
        .byte   $92,$F7,$92,$20,$4D,$72,$2E,$20
        .byte   $4D,$61,$79,$6F,$72,$21,$20,$49
        .byte   $73,$20,$65,$76,$65,$72,$79,$2D
        .byte   $0F,$74,$68,$69,$6E,$67,$20,$67
        .byte   $6F,$69,$6E,$67,$20,$61,$6C,$72
        .byte   $69,$67,$68,$74,$3F,$0F,$20,$54
        .byte   $68,$65,$20,$49,$43,$4F,$4E,$20
        .byte   $20,$20,$20,$67,$69,$76,$65,$73
        .byte   $20,$79,$6F,$75,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$0F,$69,$6E,$66,$6F,$72,$6D
        .byte   $61,$74,$69,$6F,$6E,$20,$61,$62
        .byte   $6F,$75,$74,$20,$79,$6F,$75,$72
        .byte   $20,$63,$69,$74,$79,$2E,$20,$55
        .byte   $73,$65,$20,$74,$68,$65,$20,$49
        .byte   $43,$4F,$4E,$20,$20,$20,$20,$20
        .byte   $74,$6F,$20,$73,$61,$76,$65,$20
        .byte   $74,$68,$65,$20,$63,$69,$74,$79
        .byte   $20,$61,$74,$20,$69,$74,$73,$63
        .byte   $75,$72,$72,$65,$6E,$74,$20,$73
        .byte   $74,$61,$67,$65,$20,$6F,$66,$20
        .byte   $64,$65,$76,$65,$6C,$2D,$6F,$70
        .byte   $6D,$65,$6E,$74,$2E,$20,$49,$66
        .byte   $20,$79,$6F,$75,$20,$77,$61,$6E
        .byte   $74,$20,$74,$6F,$20,$73,$65,$65
        .byte   $20,$6D,$65,$2C,$20,$50,$72,$65
        .byte   $73,$73,$20,$20,$20,$20,$20,$0F
        .byte   $77,$68,$65,$6E,$65,$76,$65,$72
        .byte   $20,$79,$6F,$75,$20,$67,$65,$74
        .byte   $20,$73,$74,$75,$63,$6B,$21,$04
        .byte   $9C,$16,$9C,$28,$9C,$3D,$9C,$54
        .byte   $9C,$68,$9C,$7E,$9C,$92,$9C,$A9
        .byte   $9C,$C0,$9C,$20,$43,$6F,$6E,$67
        .byte   $72,$61,$74,$75,$6C,$61,$74,$69
        .byte   $6F,$6E,$73,$2C,$0F,$4D,$72,$2E
        .byte   $20,$4D,$61,$79,$6F,$72,$21,$20
        .byte   $59,$6F,$75,$72,$20,$63,$69,$74
        .byte   $79,$0F,$6E,$6F,$77,$20,$68,$61
        .byte   $73,$20,$61,$20,$70,$6F,$70,$75
        .byte   $6C,$61,$74,$69,$6F,$6E,$20,$6F
        .byte   $66,$33,$30,$2C,$30,$30,$30,$2E
        .byte   $20,$59,$6F,$75,$72,$20,$65,$78
        .byte   $70,$65,$72,$74,$0F,$70,$6C,$61
        .byte   $6E,$6E,$69,$6E,$67,$20,$61,$6E
        .byte   $64,$20,$6B,$69,$6E,$64,$6E,$65
        .byte   $73,$73,$0F,$68,$61,$76,$65,$20
        .byte   $6D,$61,$64,$65,$20,$79,$6F,$75
        .byte   $20,$61,$20,$72,$65,$2D,$0F,$73
        .byte   $70,$65,$63,$74,$61,$62,$6C,$65
        .byte   $20,$6D,$61,$79,$6F,$72,$2E,$20
        .byte   $42,$75,$69,$6C,$64,$20,$61,$20
        .byte   $6E,$65,$77,$20,$74,$6F,$77,$6E
        .byte   $20,$62,$79,$20,$63,$68,$6F,$6F
        .byte   $73,$69,$6E,$67,$20,$74,$68,$65
        .byte   $20,$53,$54,$41,$52,$54,$20,$4E
        .byte   $45,$57,$20,$43,$49,$54,$59,$2E
        .byte   $0F,$D6,$9C,$E8,$9C,$FF,$9C,$16
        .byte   $9D,$2D,$9D,$44,$9D,$5B,$9D,$70
        .byte   $9D,$84,$9D,$9A,$9D,$20,$53,$6F
        .byte   $72,$72,$79,$20,$4D,$72,$2E,$20
        .byte   $4D,$61,$79,$6F,$72,$2C,$20,$79
        .byte   $6F,$75,$72,$20,$63,$69,$74,$79
        .byte   $20,$77,$61,$73,$6E,$2A,$74,$20
        .byte   $73,$75,$63,$63,$65,$73,$73,$66
        .byte   $75,$6C,$2E,$44,$69,$64,$20,$79
        .byte   $6F,$75,$20,$68,$61,$76,$65,$20
        .byte   $65,$76,$65,$6E,$20,$7A,$6F,$6E
        .byte   $2D,$20,$69,$6E,$67,$3F,$20,$57
        .byte   $61,$73,$20,$74,$68,$65,$20,$62
        .byte   $75,$64,$67,$65,$74,$20,$4F,$4B
        .byte   $3F,$44,$69,$64,$20,$79,$6F,$75
        .byte   $20,$6C,$6F,$77,$65,$72,$20,$74
        .byte   $68,$65,$20,$63,$72,$69,$6D,$65
        .byte   $6C,$65,$76,$65,$6C,$73,$3F,$20
        .byte   $44,$69,$64,$20,$79,$6F,$75,$20
        .byte   $74,$61,$6B,$65,$0F,$63,$61,$72
        .byte   $65,$20,$6F,$66,$20,$74,$68,$65
        .byte   $20,$74,$72,$61,$66,$66,$69,$63
        .byte   $0F,$73,$6E,$61,$72,$6C,$73,$3F
        .byte   $20,$50,$6C,$65,$61,$73,$65,$20
        .byte   $74,$72,$79,$20,$61,$2D,$0F,$67
        .byte   $61,$69,$6E,$2E,$20,$47,$6F,$6F
        .byte   $64,$20,$6C,$75,$63,$6B,$2E,$0F
        .byte   $AD,$9D,$B1,$9D,$C8,$9D,$20,$59
        .byte   $6F,$75,$20,$63,$61,$6E,$20,$67
        .byte   $6F,$20,$74,$6F,$20,$74,$68,$65
        .byte   $20,$62,$61,$6E,$6B,$66,$72,$6F
        .byte   $6D,$20,$74,$68,$65,$20,$62,$75
        .byte   $64,$67,$65,$74,$20,$73,$63,$72
        .byte   $65,$65,$6E,$2E,$E1,$9D,$ED,$9D
        .byte   $04,$9E,$1B,$9E,$32,$9E,$48,$9E
        .byte   $5D,$9E,$20,$48,$61,$76,$65,$20
        .byte   $79,$6F,$75,$20,$62,$75,$69,$6C
        .byte   $74,$20,$61,$20,$66,$69,$72,$65
        .byte   $20,$64,$65,$70,$61,$72,$74,$6D
        .byte   $65,$6E,$74,$20,$79,$65,$74,$3F
        .byte   $20,$49,$20,$77,$6F,$75,$6C,$64
        .byte   $73,$74,$72,$6F,$6E,$67,$6C,$79
        .byte   $20,$73,$75,$67,$67,$65,$73,$74
        .byte   $20,$64,$6F,$69,$6E,$67,$20,$73
        .byte   $6F,$20,$62,$65,$66,$6F,$72,$65
        .byte   $20,$74,$68,$65,$20,$72,$65,$73
        .byte   $74,$20,$6F,$66,$0F,$74,$68,$65
        .byte   $20,$63,$69,$74,$79,$20,$69,$73
        .byte   $20,$61,$6E,$20,$61,$73,$68,$65
        .byte   $6E,$0F,$65,$6D,$62,$65,$72,$2E
        .byte   $0F,$66,$9E,$70,$9E,$87,$9E,$9E
        .byte   $9E,$B5,$9E,$CC,$9E,$20,$4D,$72
        .byte   $2E,$20,$4D,$61,$79,$6F,$72,$21
        .byte   $20,$54,$68,$65,$20,$6C,$61,$6E
        .byte   $64,$20,$69,$73,$62,$65,$69,$6E
        .byte   $67,$20,$66,$6C,$6F,$6F,$64,$65
        .byte   $64,$2E,$20,$44,$65,$76,$65,$6C
        .byte   $6F,$70,$2D,$69,$6E,$67,$20,$74
        .byte   $68,$65,$20,$73,$68,$6F,$72,$65
        .byte   $6C,$69,$6E,$65,$20,$77,$69,$6C
        .byte   $6C,$20,$68,$65,$6C,$70,$20,$70
        .byte   $72,$65,$76,$65,$6E,$74,$20,$74
        .byte   $68,$69,$73,$20,$70,$72,$6F,$62
        .byte   $2D,$6C,$65,$6D,$2E,$0F,$D3,$9E
        .byte   $DD,$9E,$F4,$9E,$0A,$9F,$21,$9F
        .byte   $36,$9F,$20,$41,$6E,$20,$61,$69
        .byte   $72,$70,$6C,$61,$6E,$65,$20,$63
        .byte   $72,$61,$73,$68,$20,$68,$61,$73
        .byte   $20,$73,$74,$61,$72,$74,$65,$64
        .byte   $20,$61,$20,$66,$69,$72,$65,$2E
        .byte   $20,$44,$6F,$6E,$2A,$74,$0F,$6C
        .byte   $65,$74,$20,$74,$68,$65,$20,$66
        .byte   $69,$72,$65,$20,$67,$65,$74,$20
        .byte   $6F,$75,$74,$20,$6F,$66,$63,$6F
        .byte   $6E,$74,$72,$6F,$6C,$20,$6F,$72
        .byte   $20,$74,$68,$65,$20,$77,$68,$6F
        .byte   $6C,$65,$0F,$63,$69,$74,$79,$20
        .byte   $6D,$61,$79,$20,$62,$65,$20,$6C
        .byte   $6F,$73,$74,$2E,$0F,$4A,$9F,$58
        .byte   $9F,$6C,$9F,$83,$9F,$9A,$9F,$B0
        .byte   $9F,$C3,$9F,$DA,$9F,$20,$41,$20
        .byte   $74,$6F,$72,$6E,$61,$64,$6F,$20
        .byte   $68,$61,$73,$20,$62,$65,$65,$6E
        .byte   $0F,$73,$70,$6F,$74,$74,$65,$64
        .byte   $20,$61,$6E,$64,$20,$69,$73,$20
        .byte   $63,$61,$75,$73,$69,$6E,$67,$20
        .byte   $74,$72,$65,$6D,$65,$6E,$64,$6F
        .byte   $75,$73,$20,$64,$61,$6D,$65,$67
        .byte   $65,$2E,$20,$49,$2A,$6D,$20,$61
        .byte   $66,$72,$61,$69,$64,$20,$74,$68
        .byte   $65,$20,$6F,$6E,$6C,$79,$20,$74
        .byte   $68,$69,$6E,$67,$0F,$79,$6F,$75
        .byte   $20,$63,$61,$6E,$20,$64,$6F,$20
        .byte   $69,$73,$20,$77,$61,$69,$74,$0F
        .byte   $77,$68,$69,$6C,$65,$20,$69,$74
        .byte   $20,$64,$65,$73,$74,$72,$6F,$79
        .byte   $73,$20,$65,$76,$65,$72,$79,$74
        .byte   $68,$69,$6E,$67,$20,$69,$6E,$20
        .byte   $69,$74,$2A,$73,$20,$70,$61,$74
        .byte   $68,$2E,$0F,$FF,$FF,$FF,$FF,$FF
        .byte   $FE,$FF,$DF,$FF,$DF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF
