; PRG bank $03 (8 KiB). Messages, banners and game-flow screens.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export DrawFunds, FundsToDigits, NextFundsDigit, FundsPowLo, FundsPowMid
.export FundsPowHi, FundsDisplayAddress, QueueFundsText, ShowBannerScreen
.export BannerMusic, ResumeCityMusic, BannerMusicTable, BannerEndMusic
.export DrawBannerPage, CallDrawBanner, BannerLineAddress, QueueBannerLine
.export RestoreChrBank1, DrawBannerSideSprites, ClearPictureWhenDone
.export PictureRowAddress, QueueBlankPictureRow, AnimatePictureSprites
.export PictureAnimFrames, PictureAnimFrameTimes, PictureAnimDx
.export PictureAnimDy, PictureAnimMoveTimes, PictureAnim2Frames
.export PictureAnim2Times, BannerHasPictureAnim, RunBannerSpriteScripts
.export BannerTextEscape, InsertNameString, SelectNameString, InsertNumber
.export FormatBannerNumber, BannerNumPowLo, BannerNumPowMid, BannerNumPowHi
.export StoreBannerItem, SetBannerFollowUpYear, SimYearPlusA
.export DrawBannerFrame, FrameRowAddress, QueueFrameRow, FrameRowOffsets
.export FrameRowAttrs, FrameRowTiles, BannerQueuesBusy, DrawDate, DateToText
.export YearToDigits, NextYearDigit, MonthToText, YearDigitPowers
.export MonthNames, DateDisplayAddress, QueueDateText, RunSaveMenuChoice
.export SaveCityWithPrompt, SaveCity, AskYesNo, RunYesNoPrompt
.export DrawYesNoCursor, DrawYesChosen, DrawNoChosen, LoadCityWithPrompt
.export AskYesNoLoad, LoadCity, QuitToPowerOff, QuitToTitle, PowerOffScreen
.export ClearScreenAndExram, DrawPowerOffText, DrawPowerOffSprites
.export PowerOffAnimSteps, GenerateMap, GenBorderedMap, SetGenTile
.export ClearCityMap, PickGenStart, GenWalksFromStart, WalkWideBrush
.export WalkSmallBrush, GenScatterPatches, ScatterWalk, GenBlobs
.export StepPlotPoint, StepWalkPoint, DirectionDx, DirectionDy
.export StampWideBrush, WideBrushValues, WideBrushDx, WideBrushDy
.export StampSmallBrush, SmallBrushValues, SmallBrushDx, SmallBrushDy
.export PlotGenTile, PlotPointInBounds, WalkPointInRange, ShapeScatterEdges
.export ScatterEdgeShapes, ShapeValue3Edges, NeighbourDx, NeighbourDy
.export Value3EdgeShapes, ConvertRemainingGenValues, ConvertGenValues
.export RandomBelowX, DrawPopulation, LoadPopulationTmp, PopulationToDigits
.export NextPopulationDigit, PopDigitPowLo, PopDigitPowMid, PopDigitPowHi
.export PopulationDisplayAddress, QueuePopulationText, CheckBannerPadCombo
.export ApplyBannerPadCombo, EraseSaveAndReset, StoreSaveChecksum
.export CheckSaveRam, ClearSaveRam, SaveChecksum, CrcAddByte

; Labels other banks may use (they are auto-imported there).

.segment "BANK03"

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
; Far-called by bank $0C/$0D when the status line is redrawn: formats funds into tile_buffer and queues it at screen row 28, column 22 (relative to the scroll)
DrawFunds:
        jsr     FundsToDigits
        jsr     FundsDisplayAddress
        jsr     QueueFundsText
        rts

; Writes funds as 7 digit tiles at $0701-$0707 (leading zeros become $DF blanks) and puts tile $30 just before the first digit. Tentative: $30 is the '$' sign
FundsToDigits:
        lda     funds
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
        sta     tile_buffer
@LA026:  jsr     NextFundsDigit
        cmp     #$00
        bne     @LA03C
        lda     tmp2+1
        bne     @LA04F
        cpx     #$00
        beq     @LA03C
        lda     #$DF
        sta     tile_buffer,y
        bne     @LA04A
@LA03C:  sta     tile_buffer,y
        lda     tmp2+1
        bne     @LA04A
        lda     #$30
        sta     $06FF,y
        dec     tmp2+1
@LA04A:  iny
        dex
        bpl     @LA026
        rts

@LA04F:  lda     #$00
        sta     tile_buffer,y
        beq     @LA04A
; Digit X of the 24-bit value in tmp0-tmp2: subtracts FundsPow* entry X until it goes negative; A = count, value keeps the remainder
NextFundsDigit:
        lda     #$00
        sta     tmp4
@LA05A:  sec
        lda     tmp0
        sbc     FundsPowLo,x
        sta     tmp0
        lda     tmp0+1
        sbc     FundsPowMid,x
        sta     tmp0+1
        lda     tmp2
        sbc     FundsPowHi,x
        sta     tmp2
        bcc     @LA076
        inc     tmp4
        bne     @LA05A
@LA076:  clc
        lda     tmp0
        adc     FundsPowLo,x
        sta     tmp0
        lda     tmp0+1
        adc     FundsPowMid,x
        sta     tmp0+1
        lda     tmp2
        adc     FundsPowHi,x
        sta     tmp2
        lda     tmp4
        rts

; Low bytes of 1, 10, 100 ... 1,000,000
FundsPowLo:
        .byte   $01,$0A,$64,$E8,$10,$A0,$40
; Middle bytes of the same powers of ten
FundsPowMid:
        .byte   $00,$00,$00,$03,$27,$86,$42
; High bytes of the same powers of ten
FundsPowHi:
        .byte   $00,$00,$00,$00,$00,$01,$0F
; tmp0 = nametable address of the funds field (row 28, column 22 from the scroll); tmp2 = tiles before the row wraps, tmp2+1 = tiles after (8 in all)
FundsDisplayAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1C
        cmp     #$1E
        bcc     @LA0B0
        sbc     #$1E
@LA0B0:  sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$16
        cmp     #$20
        bcc     @LA0BE
        sbc     #$20
@LA0BE:  sta     tmp0
        clc
        adc     #$07
        cmp     #$20
        bcc     @LA0D4
        sbc     #$1F
        sta     tmp2+1
        lda     #$08
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @LA0DC
@LA0D4:  lda     #$08
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@LA0DC:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @LA0F2
        inx
@LA0F2:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

; Queues tmp2 bytes of tile_buffer to the PPU at tmp0, then tmp2+1 more at the start of the same row
QueueFundsText:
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
@LA110:  lda     tile_buffer,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @LA110
        lda     tmp2+1
        beq     @LA13D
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
        jmp     @LA110

@LA13D:  stx     ppu_queue_write
        rts

; Far-called from bank $0C with bank $04 at $8000 (the only mapping of bank $04)
ShowBannerScreen:
        ldx     #$03
        lda     #$00
@LA144:  sta     $70,x
        sta     $76,x
        sta     $78,x
        sta     $7A,x
        sta     $7C,x
        sta     $7E,x
        sta     $80,x
        dex
        bpl     @LA144
        sta     banner_side_mode
        sta     picture_anim_state
        sta     $0529
        sta     $052A
        sta     $052B
        sta     $052C
        sta     $052D
        sta     $052E
        sta     $052F
        sta     $0530
        lda     #$05
        sta     display_mode
        jsr     HideAllSprites
        jsr     BannerPalette
        lda     #$01
        sta     palette_upload_request
        jsr     BannerMusic
        jsr     DrawBannerFrame
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall SetBannerChrBanks, $F2, $F2
        lda     #$00
        sta     tmp0
        jsr     DrawBannerPage
        lda     #$00
        sta     frames_in_second
        sta     second_counter
@LA1A4:  lda     tmp0
        pha
        jsr     WaitForNmi
        lda     #$00
        sta     oam_used
        jsr     DrawBannerSideSprites
        jsr     AnimatePictureSprites
        jsr     RunBannerSpriteScripts
        jsr     HideUnusedSprites
        jsr     ClearPictureWhenDone
        jsr     CheckBannerPadCombo
        pla
        sta     tmp0
        lda     second_counter
        cmp     #$1E
        bcs     @LA1EC
        lda     pad1_pressed
        and     #$C0
        beq     @LA1A4
        lda     tmp0
        clc
        adc     #$01
        ldx     banner_number
        cmp     $8DFE,x
        bcs     @LA1EC
        sta     tmp0
        jsr     DrawBannerPage
        lda     #$00
        sta     frames_in_second
        sta     second_counter
        jmp     @LA1A4

@LA1EC:  lda     #$20
        sta     $0531
        jsr     HideAllSprites
        jsr     WaitForNmi
        lda     #$00
        sta     display_mode
        lda     #$80
        jsr     LoadPalette
        lda     #$FF
        sta     palette_upload_request
        jsr     SetDefaultChrBanks
        jsr     RestoreChrBank1
        lda     chr_bank_copy+3
        sta     MMC5_CHR_BANK3
        lda     #$FF
        sta     redraw_rect
        lda     #$00
        sta     redraw_rect+1
        sta     redraw_rect+3
        lda     #$4D
        sta     redraw_rect+2
        sta     redraw_rect+4
        jsr     ResumeCityMusic
        jsr     StoreBannerItem
        jsr     SetBannerFollowUpYear
        jsr     ApplyBannerPadCombo
        lda     #$00
        sta     banner_number
        rts

; Picks music_request for banner_number
BannerMusic:
        ldx     banner_number
        lda     BannerMusicTable,x
        beq     @LA24B
        cmp     #$01
        bne     @LA243
        lda     #$60
        sta     music_request
        bne     @LA24B
@LA243:  lda     #$10
        sta     sfx_request
        lda     #$21
        sta     music_request
@LA24B:  rts

; Stops the music, waits a frame, then requests BannerEndMusic for city_class if bit 3 of option_flags (music on) is set
ResumeCityMusic:
        lda     #$80
        sta     music_request
        jsr     WaitForNmi
        ldx     city_class
        ldy     BannerEndMusic,x
        lda     option_flags
        and     #$08
        bne     @LA262
        ldy     #$80
@LA262:  sty     music_request
        rts

; Per banner_number: 0 = no change, 1 = music $60, 2 = effect $10 plus music $21 (read by BannerMusic)
BannerMusicTable:
        .byte   $01,$01,$01,$01,$01,$01,$02,$02
        .byte   $02,$02,$02,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$01,$02,$01
        .byte   $02,$02,$02,$02
; music_request per city_class after a banner; same values as ClassSoundTable in bank $0A
BannerEndMusic:
        .byte   $08,$20,$41,$42,$44,$48
; tmp0 = page: draws the banner title (DrawBanner), then one text line per frame until the page's line count (bank $04 data), then DrawBanner1CExtras and DrawBannerPicture
DrawBannerPage:
        lda     tmp0
        pha
        jsr     CallDrawBanner
        pla
        sta     tmp0
        lda     #$00
        sta     tmp0+1
@LA29C:  lda     tmp0
        pha
        lda     tmp0+1
        pha
        jsr     WaitForNmi
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        jsr     BannerLineAddress
        jsr     QueueBannerLine
        inc     tmp0+1
        ldx     banner_number
        lda     $8E22,x
        sta     tmp2
        lda     $8E46,x
        sta     tmp2+1
        ldy     tmp0
        lda     tmp0+1
        cmp     (tmp2),y
        bcc     @LA29C
        jsr     DrawBanner1CExtras
        jsr     DrawBannerPicture
        rts

; Far-calls DrawBanner in bank $00
CallDrawBanner:
        farcall DrawBanner, $F0, $F0
        rts

; For text line tmp0+1: tmp2 = nametable offset of row 4+line, column 8 (from the scroll); tmp4 = tiles before the row wraps, tmp4+1 = tiles after (23 in all)
BannerLineAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$04
        adc     tmp0+1
        cmp     #$1E
        bcc     @LA2E4
        sbc     #$1E
@LA2E4:  sta     tmp2
        lda     scroll_x
        lsr     a
        clc
        adc     #$08
        cmp     #$20
        bcc     @LA2F2
        sbc     #$20
@LA2F2:  sta     tmp2+1
        lda     #$20
        sec
        sbc     tmp2+1
        cmp     #$17
        bcs     @LA308
        sta     tmp4
        lda     #$17
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     @LA310
@LA308:  lda     #$17
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@LA310:  lda     tmp2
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

; Queues 23 ExRAM bytes of $0B and the text of page tmp0, line tmp0+1 (pointers in bank $04); $0F pads with spaces, $40 starts a BannerTextEscape
QueueBannerLine:
        ldx     banner_number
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
@LA371:  lda     #$0B
        sta     ram_queue,x
        inx
        dec     tmp4
        bne     @LA371
        lda     tmp4+1
        beq     @LA39E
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
        jmp     @LA371

@LA39E:  stx     ram_queue_write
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
@LA3BE:  lda     (tmp6),y
        iny
        cmp     #$40
        beq     @LA3FA
        cmp     #$0F
        bne     @LA3CC
        dey
        lda     #$20
@LA3CC:  sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @LA3BE
        lda     tmp4+1
        beq     @LA3F7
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
        jmp     @LA3BE

@LA3F7:  stx     ppu_queue_write
        rts

@LA3FA:  lda     (tmp6),y
        iny
        jsr     BannerTextEscape
        bcs     @LA3F7
        jmp     @LA3BE

; Writes the CHR bank 1 copy ($05B1) back to MMC5_CHR_BANK1
RestoreChrBank1:
        lda     chr_bank_copy+1
        sta     MMC5_CHR_BANK1
        rts

; Adds two columns of 7 sprites (tile $BA, behind the background) at x $38 and $F8; $0523 picks the mode per banner: $FA none, $FC no left column, $FD no right column
DrawBannerSideSprites:
        lda     banner_side_mode
        bne     @LA419
        ldx     banner_number
        lda     $83D9,x
        sta     banner_side_mode
@LA419:  cmp     #$FA
        beq     @LA46D
        ldy     #$CF
        ldx     oam_used
        lda     #$07
        sta     tmp0
@LA425:  lda     #$F4
        sta     oam_buffer,x
        sta     oam_buffer+4,x
        lda     banner_side_mode
        cmp     #$FC
        beq     @LA438
        tya
        sta     oam_buffer,x
@LA438:  lda     banner_side_mode
        cmp     #$FD
        beq     @LA443
        tya
        sta     oam_buffer+4,x
@LA443:  lda     #$BA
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
        bne     @LA425
        stx     oam_used
@LA46D:  rts

; When $0528 is 2 (the picture animation reached its $FE mark), blanks the 3x3 picture area and sets $0528 to 3
ClearPictureWhenDone:
        lda     picture_anim_state
        cmp     #$02
        beq     @LA476
        rts

@LA476:  lda     #$02
        sta     tmp0+1
@LA47A:  jsr     PictureRowAddress
        jsr     QueueBlankPictureRow
        dec     tmp0+1
        bpl     @LA47A
        inc     picture_anim_state
        rts

; Also called from bank $04. For row tmp0+1 of the 3x3 picture: tmp2 = nametable offset of row 12+row, column 17 (from the scroll); tmp4/tmp4+1 = tiles before/after the row wraps
PictureRowAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$0C
        adc     tmp0+1
        cmp     #$1E
        bcc     @LA496
        sbc     #$1E
@LA496:  sta     tmp2
        lda     scroll_x
        lsr     a
        clc
        adc     #$11
        cmp     #$20
        bcc     @LA4A4
        sbc     #$20
@LA4A4:  sta     tmp2+1
        lda     #$20
        sec
        sbc     tmp2+1
        cmp     #$03
        bcs     @LA4BA
        sta     tmp4
        lda     #$03
        sec
        sbc     tmp4
        sta     tmp4+1
        bne     @LA4C2
@LA4BA:  lda     #$03
        sta     tmp4
        lda     #$00
        sta     tmp4+1
@LA4C2:  lda     tmp2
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

; Queues ExRAM $0B and tile $20 over the 3 tiles at tmp2 (as set by PictureRowAddress)
QueueBlankPictureRow:
        ldx     ram_queue_write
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
@LA4FB:  tya
        sta     ram_queue,x
        inx
        dec     tmp6
        bne     @LA4FB
        lda     tmp6+1
        beq     @LA527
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
        jmp     @LA4FB

@LA527:  stx     ram_queue_write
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
@LA541:  tya
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @LA541
        lda     tmp4+1
        beq     @LA56D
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
        jmp     @LA541

@LA56D:  stx     ppu_queue_write
        rts

; For banners with BannerHasPictureAnim set: steps two fixed metasprite scripts, one moving from (x $98, y $A8) by PictureAnimDx/Dy, one at (x $28, y $A8); state in $0528-$0530
AnimatePictureSprites:
        ldx     banner_number
        lda     BannerHasPictureAnim,x
        bne     @LA578
        rts

@LA578:  lda     #$FF
        sta     tool_label_request
        lda     picture_anim_state
        beq     @LA586
        bpl     @LA5A5
        jmp     @LA614

@LA586:  lda     #$98
        sta     $0529
        lda     #$A8
        sta     $052A
        inc     picture_anim_state
        lda     PictureAnimFrameTimes
        sta     $052B
        lda     PictureAnimMoveTimes
        sta     $052D
        lda     PictureAnim2Times
        sta     $052F
@LA5A5:  ldy     $052C
        ldx     $052B
        cpx     #$00
        bne     @LA5CA
        iny
        lda     PictureAnimFrameTimes,y
        tax
        cmp     #$FF
        bne     @LA5BE
        sta     picture_anim_state
        jmp     @LA614

@LA5BE:  cmp     #$FE
        bne     @LA5CA
        iny
        lda     PictureAnimFrameTimes,y
        tax
        inc     picture_anim_state
@LA5CA:  lda     PictureAnimFrames,y
        cmp     #$FD
        bne     @LA5DB
        dex
        stx     $052B
        sty     $052C
        jmp     @LA614

@LA5DB:  sta     sprite_id
        dex
        stx     $052B
        sty     $052C
        ldy     $052E
        ldx     $052D
        cpx     #$00
        bne     @LA5F2
        iny
        ldx     PictureAnimMoveTimes,y
@LA5F2:  lda     PictureAnimDx,y
        clc
        adc     $0529
        sta     $0529
        sta     sprite_x
        lda     PictureAnimDy,y
        clc
        adc     $052A
        sta     $052A
        sta     sprite_y
        dex
        stx     $052D
        sty     $052E
        jsr     DrawMetaspriteFlip
@LA614:  ldy     $0530
        ldx     $052F
        cpx     #$00
        bne     @LA622
        iny
        ldx     PictureAnim2Times,y
@LA622:  lda     PictureAnim2Frames,y
        cmp     #$FF
        beq     @LA641
        cmp     #$FE
        beq     @LA642
        sta     sprite_id
        dex
        stx     $052F
        sty     $0530
        lda     #$28
        sta     sprite_x
        lda     #$A8
        sta     sprite_y
        jsr     DrawMetaspriteFlip
@LA641:  rts

@LA642:  dex
        stx     $052F
        sty     $0530
        rts

; Metasprite numbers for the moving sprite; $FD = draw nothing this step
PictureAnimFrames:
        .byte   $FD,$FD,$90,$91,$92,$93,$94,$95
        .byte   $96,$97,$98,$00,$99,$9D,$FF
; Frames per PictureAnimFrames entry; $FE = next byte is the time and $0528 goes to 2, $FF = end
PictureAnimFrameTimes:
        .byte   $C0,$E0,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$FE,$04,$6E,$FF
; X change per move step (all $FD, i.e. -3)
PictureAnimDx:
        .byte   $00,$FD,$FD,$FD,$FD,$FD,$FD,$FD
        .byte   $FD,$FD,$FD,$FD,$FD,$FF
; Y change per move step (0 or 1)
PictureAnimDy:
        .byte   $00,$00,$01,$00,$01,$00,$01,$00
        .byte   $01,$00,$01,$00,$01,$FF
; Frames per move step
PictureAnimMoveTimes:
        .byte   $60,$05,$01,$05,$01,$05,$01,$05
        .byte   $01,$05,$01,$05,$01,$FF
; Metasprite numbers for the sprite at (x $28, y $A8); $FE = draw nothing, $FF = end
PictureAnim2Frames:
        .byte   $FE,$FE,$FE,$9A,$9B,$9C,$9E,$9F
        .byte   $9A,$A1,$A1,$A1,$A1,$A1,$A1,$FF
; Frames per PictureAnim2Frames entry
PictureAnim2Times:
        .byte   $C0,$94,$AE,$08,$08,$14,$40,$08
        .byte   $08,$E0,$E0,$E0,$E0,$E0,$E0,$FF
; Per banner_number: 1 = run AnimatePictureSprites (banners 2, 11, 13-20, 22-26: the same ones that have a picture)
BannerHasPictureAnim:
        .byte   $00,$00,$01,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$01,$00,$01,$01,$01
        .byte   $01,$01,$01,$01,$01,$00,$01,$01
        .byte   $01,$01,$01,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00
; Runs up to two scripted metasprites for banner_number (count, start positions and scripts are tables in bank $04); state per sprite in $70-$83, drawn with DrawMetaspriteClip
RunBannerSpriteScripts:
        ldx     banner_number
        lda     $8401,x
        sta     banner_sprite_count
@LA6DE:  ldx     banner_number
        lda     $8429,x
        sta     tmp0
        lda     $844D,x
        sta     tmp0+1
        ldy     banner_sprite_count
        dey
        lda     (tmp0),y
        tax
        lda     $70,y
        beq     @LA6FB
        bpl     @LA707
        jmp     @LA86E

@LA6FB:  lda     $847E,x
        sta     $72,y
        lda     $8491,x
        sta     $74,y
@LA707:  lda     $72,y
        sta     sprite_x
        lda     $74,y
        sta     sprite_y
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
        bne     @LA751
@LA748:  lda     (tmp2),y
        beq     @LA760
        cmp     #$F8
        bcs     @LA76C
        tax
@LA751:  lda     (tmp0),y
        sta     sprite_id
        dex
        bne     @LA7C5
        iny
        jmp     @LA7C5

        .byte   $B1,$02,$D0,$0C
@LA760:  ldy     banner_sprite_count
        dey
        lda     #$FF
        sta     $70,y
        jmp     @LA86E

@LA76C:  cmp     #$FE
        bne     @LA77E
        iny
        lda     (tmp2),y
        iny
        sta     $82
        tya
        sec
        sbc     $82
        tay
        jmp     @LA748

@LA77E:  cmp     #$FF
        bne     @LA7BE
        iny
        lda     (tmp2),y
        iny
        sta     $82
        sty     $83
        ldy     banner_sprite_count
        dey
        lda     $7E,y
        beq     @LA7AA
        sec
        sbc     #$01
        sta     $7E,y
        beq     @LA7A4
        lda     $83
        sec
        sbc     $82
        tay
        jmp     @LA748

@LA7A4:  ldy     $83
        iny
        jmp     @LA748

@LA7AA:  ldy     $83
        lda     (tmp2),y
        ldy     banner_sprite_count
        dey
        sta     $7E,y
        lda     $83
        sec
        sbc     $82
        tay
        jmp     @LA748

@LA7BE:  iny
        sta     banner_side_mode
        jmp     @LA748

@LA7C5:  tya
        ldy     banner_sprite_count
        dey
        sta     $78,y
        txa
        sta     $76,y
        ldx     $7A,y
        lda     $7C,y
        tay
        cpx     #$00
        bne     @LA7DE
        lda     (tmp6),y
        tax
@LA7DE:  dex
        bne     @LA837
        iny
@LA7E2:  lda     (tmp6),y
        cmp     #$FE
        bne     @LA7F6
        iny
        lda     (tmp6),y
        iny
        sta     $82
        tya
        sec
        sbc     $82
        tay
        jmp     @LA7E2

@LA7F6:  cmp     #$FF
        bne     @LA836
        iny
        lda     (tmp6),y
        iny
        sta     $82
        sty     $83
        ldy     banner_sprite_count
        dey
        lda     $80,y
        beq     @LA822
        sec
        sbc     #$01
        sta     $80,y
        beq     @LA81C
        lda     $83
        sec
        sbc     $82
        tay
        jmp     @LA7E2

@LA81C:  ldy     $83
        iny
        jmp     @LA7E2

@LA822:  ldy     $83
        lda     (tmp6),y
        ldy     banner_sprite_count
        dey
        sta     $80,y
        lda     $83
        sec
        sbc     $82
        tay
        jmp     @LA7E2

@LA836:  tax
@LA837:  lda     (tmp4),y
        pha
        tya
        ldy     banner_sprite_count
        dey
        sta     $7C,y
        txa
        sta     $7A,y
        pla
        tax
        and     #$0F
        cmp     #$08
        bcc     @LA850
        ora     #$F0
@LA850:  clc
        adc     $72,y
        sta     $72,y
        txa
        and     #$F0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$08
        bcc     @LA864
        ora     #$F0
@LA864:  clc
        adc     $74,y
        sta     $74,y
        jsr     DrawMetaspriteClip
@LA86E:  dec     banner_sprite_count
        beq     @LA876
        jmp     @LA6DE

@LA876:  rts

; After a $40 in banner text: '#' runs InsertNumber, '$' runs InsertNameString, anything else is ignored
BannerTextEscape:
        cmp     #$23
        bne     @LA87E
        jmp     InsertNumber

@LA87E:  cmp     #$24
        bne     @LA885
        jmp     InsertNameString

@LA885:  rts

; '$' + digit in banner text: copies name string N ($05B4 + 11*N) into the PPU queue; carry set if the line ran out of room
InsertNameString:
        lda     (tmp6),y
        iny
        sec
        sbc     #$30
        jsr     SelectNameString
        lda     $051A
        bne     @LA896
        clc
        rts

@LA896:  tya
        pha
        ldy     #$00
@LA89A:  lda     ($DA),y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @LA8C5
        lda     tmp4+1
        beq     @LA8CE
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
@LA8C5:  dec     $051A
        bne     @LA89A
        pla
        tay
        clc
        rts

@LA8CE:  pla
        tay
        sec
        rts

; A = 0-4: points $DA/$DB at the text of name string A ($05B5 + 11*A) and sets $051A to its length
SelectNameString:
        cmp     #$00
        beq     @LA8E4
        cmp     #$01
        beq     @LA8F6
        cmp     #$02
        beq     @LA908
        cmp     #$03
        beq     @LA91A
        bne     @LA92C
@LA8E4:  lda     name_strings
        sec
        sbc     #$01
        sta     $051A
        lda     #$B5
        sta     $DA
        lda     #$05
        sta     $DB
        rts

@LA8F6:  lda     name_strings+11
        sec
        sbc     #$01
        sta     $051A
        lda     #$C0
        sta     $DA
        lda     #$05
        sta     $DB
        rts

@LA908:  lda     name_strings+22
        sec
        sbc     #$01
        sta     $051A
        lda     #$CB
        sta     $DA
        lda     #$05
        sta     $DB
        rts

@LA91A:  lda     name_strings+33
        sec
        sbc     #$01
        sta     $051A
        lda     #$D6
        sta     $DA
        lda     #$05
        sta     $DB
        rts

@LA92C:  lda     name_strings+44
        sec
        sbc     #$01
        sta     $051A
        lda     #$E1
        sta     $DA
        lda     #$05
        sta     $DB
        rts

; '#' + digit in banner text: formats the number with FormatBannerNumber and queues it without leading zeros; carry set if the line ran out of room
InsertNumber:
        lda     (tmp6),y
        iny
        sec
        sbc     #$30
        jsr     FormatBannerNumber
        lda     #$01
        sta     $051B
        tya
        pha
        ldy     #$05
@LA950:  lda     $051C,y
        dey
        cmp     #$30
        bne     @LA963
        lda     $051B
        beq     @LA961
        cpy     #$FF
        bne     @LA950
@LA961:  lda     #$30
@LA963:  sta     ppu_queue,x
        inx
        lda     #$00
        sta     $051B
        dec     tmp4
        bne     @LA990
        lda     tmp4+1
        beq     @LA998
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
@LA990:  cpy     #$FF
        bne     @LA950
        pla
        tay
        clc
        rts

@LA998:  pla
        tay
        sec
        rts

; A = 0: population, 1: the constant 10,000; writes 6 ASCII digits ($30-$39) to $051C-$0521, most significant last
FormatBannerNumber:
        cmp     #$00
        beq     @LA9A4
        cmp     #$01
        beq     @LA9B9
@LA9A4:  lda     population
        sta     $0517
        lda     population+1
        sta     $0518
        lda     population+2
        sta     $0519
        jmp     @LA9C8

@LA9B9:  lda     #$10
        sta     $0517
        lda     #$27
        sta     $0518
        lda     #$00
        sta     $0519
@LA9C8:  tya
        pha
        ldy     #$05
@LA9CC:  lda     #$00
        sta     $051C,y
@LA9D1:  sec
        lda     $0517
        sbc     BannerNumPowLo,y
        sta     $0517
        lda     $0518
        sbc     BannerNumPowMid,y
        sta     $0518
        lda     $0519
        sbc     BannerNumPowHi,y
        sta     $0519
        bcc     @LA9FA
        lda     $051C,y
        clc
        adc     #$01
        sta     $051C,y
        bne     @LA9D1
@LA9FA:  clc
        lda     $0517
        adc     BannerNumPowLo,y
        sta     $0517
        lda     $0518
        adc     BannerNumPowMid,y
        sta     $0518
        lda     $0519
        adc     BannerNumPowHi,y
        sta     $0519
        lda     $051C,y
        clc
        adc     #$30
        sta     $051C,y
        dey
        bpl     @LA9CC
        pla
        tay
        rts

; Low bytes of 1, 10 ... 100,000
BannerNumPowLo:
        .byte   $01,$0A,$64,$E8,$10,$A0
; Middle bytes of the same powers of ten
BannerNumPowMid:
        .byte   $00,$00,$00,$03,$27,$86
; High bytes of the same powers of ten
BannerNumPowHi:
        .byte   $00,$00,$00,$00,$00,$01
; For banners 2, 11 and 13-26 (not 21) stores an item number ($0F, 1, or 2-14) in the first free slot of $0616-$0619. Tentative: the slots hold gifts the player places later, see notes
StoreBannerItem:
        ldx     #$0F
        lda     banner_number
        cmp     #$02
        beq     @LAA5A
        ldx     #$01
        cmp     #$0B
        beq     @LAA5A
        cmp     #$15
        beq     @LAA6D
        cmp     #$0D
        bcc     @LAA6D
        cmp     #$1B
        bcs     @LAA6D
        sec
        sbc     #$0B
        tax
        cpx     #$0B
        bcc     @LAA5A
        dex
@LAA5A:  txa
        pha
        ldx     #$FF
        ldy     #$04
@LAA60:  inx
        lda     building_slots,x
        beq     @LAA69
        dey
        bne     @LAA60
@LAA69:  pla
        sta     building_slots,x
@LAA6D:  rts

; Banner $0C: $0614/$0615 = sim_year + 10; banner $15: $0612/$0613 = sim_year + 1 (bank $0A milestones compare sim_year with these)
SetBannerFollowUpYear:
        lda     banner_number
        cmp     #$0C
        beq     @LAA79
        cmp     #$15
        beq     @LAA85
        rts

@LAA79:  lda     #$0A
        jsr     SimYearPlusA
        sta     $0614
        stx     $0615
        rts

@LAA85:  lda     #$01
        jsr     SimYearPlusA
        sta     $0612
        stx     $0613
        rts

; A/X = sim_year + A (low/high)
SimYearPlusA:
        ldx     sim_year+1
        clc
        adc     sim_year
        lda     sim_year
        bcc     @LAA9E
        inx
@LAA9E:  rts

; Waits until BannerQueuesBusy is clear, then queues the 21-row, 25-tile banner box one row per frame
DrawBannerFrame:
        jsr     BannerQueuesBusy
        bcs     DrawBannerFrame
        lda     #$00
        sta     tmp0
@LAAA8:  lda     tmp0
        pha
        jsr     FrameRowAddress
        jsr     QueueFrameRow
        jsr     WaitForNmi
        pla
        sta     tmp0
        inc     tmp0
        lda     tmp0
        cmp     #$15
        bcc     @LAAA8
        rts

; For frame row tmp0: tmp0+1/tmp2 = nametable offset of that row, column 7 (from the scroll); tmp2+1/tmp4 = tiles before/after the row wraps
FrameRowAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     tmp0
        cmp     #$1E
        bcc     @LAACC
        sbc     #$1E
@LAACC:  sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$07
        cmp     #$20
        bcc     @LAADA
        sbc     #$20
@LAADA:  sta     tmp2
        lda     #$20
        sec
        sbc     tmp2
        cmp     #$19
        bcs     @LAAF0
        sta     tmp2+1
        lda     #$19
        sec
        sbc     tmp2+1
        sta     tmp4
        bne     @LAAF8
@LAAF0:  lda     #$19
        sta     tmp2+1
        lda     #$00
        sta     tmp4
@LAAF8:  lda     tmp0+1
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

; Queues frame row tmp0: tiles from FrameRowTiles and ExRAM bytes from FrameRowAttrs, starting at FrameRowOffsets[tmp0]
QueueFrameRow:
        ldx     tmp0
        ldy     FrameRowOffsets,x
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
@LAB38:  lda     FrameRowTiles,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4+1
        bne     @LAB38
        lda     tmp6
        beq     @LAB67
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
        jmp     @LAB38

@LAB67:  ldy     tmp6+1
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
@LAB81:  lda     FrameRowAttrs,y
        iny
        sta     ram_queue,x
        inx
        dec     tmp2+1
        bne     @LAB81
        lda     tmp4
        beq     @LABB0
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
        jmp     @LAB81

@LABB0:  ldy     tmp6+1
        sty     ppu_queue_write
        stx     ram_queue_write
        rts

; Per frame row, offset (0, 25, 50, 75, 100) into FrameRowTiles/FrameRowAttrs: top, two plain rows, a divider, 16 inner rows, bottom
FrameRowOffsets:
        .byte   $00,$19,$19,$32,$4B,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$4B,$4B,$4B,$4B
        .byte   $4B,$4B,$4B,$4B,$64
; 5 rows of 25 ExRAM bytes for the banner box
FrameRowAttrs:
        .byte   $58,$58,$58,$58,$58,$58,$58,$58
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
; 5 rows of 25 tiles for the banner box
FrameRowTiles:
        .byte   $C0,$C1,$C1,$C1,$C1,$C1,$C1,$C1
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
; Carry set if the PPU queue or the RAM queue still holds data (same as QueuesBusy in bank $0C)
BannerQueuesBusy:
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     @LACD4
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     @LACD4
        clc
        rts

@LACD4:  sec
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
; Far-called by bank $0C/$0D: formats sim_year and the month into tile_buffer and queues it at row 26, column 22 (from the scroll)
DrawDate:
        jsr     DateToText
        jsr     DateDisplayAddress
        jsr     QueueDateText
        rts

; tile_buffer = 4 year digits, a blank ($DF), and 3 month letters; X = index in tile_buffer
DateToText:
        ldx     #$00
        jsr     YearToDigits
        lda     #$DF
        sta     tile_buffer,x
        inx
        jsr     MonthToText
        rts

; Writes sim_year as 4 digit tiles at tile_buffer+X
YearToDigits:
        lda     sim_year
        ldy     sim_year+1
        sta     tmp0
        sty     tmp0+1
        lda     #$04
        sta     tmp2
        ldy     #$00
@LADE7:  jsr     NextYearDigit
        sta     tile_buffer,x
        inx
        iny
        iny
        dec     tmp2
        bne     @LADE7
        rts

; Digit Y/2 of the 16-bit value in tmp0: subtracts YearDigitPowers entry Y until negative; A = count
NextYearDigit:
        lda     #$00
        sta     tmp2+1
@LADF9:  lda     tmp0
        sec
        sbc     YearDigitPowers,y
        sta     tmp0
        lda     tmp0+1
        sbc     YearDigitPowers+1,y
        sta     tmp0+1
        bcc     @LAE0E
        inc     tmp2+1
        bne     @LADF9
@LAE0E:  lda     tmp0
        clc
        adc     YearDigitPowers,y
        sta     tmp0
        lda     tmp0+1
        adc     YearDigitPowers+1,y
        sta     tmp0+1
        lda     tmp2+1
        rts

; Copies the 3 letters for sim_month from MonthNames to tile_buffer+X
MonthToText:
        lda     sim_month
        sta     tmp0
        asl     a
        clc
        adc     tmp0
        tay
        lda     #$03
        sta     tmp0
@LAE2E:  lda     MonthNames,y
        iny
        sta     tile_buffer,x
        inx
        dec     tmp0
        bne     @LAE2E
        rts

; Interleaved pairs (read as +0 and +1). 16-bit words 1000, 100, 10, 1
YearDigitPowers:
        .byte   $E8,$03,$64,$00,$0A,$00,$01,$00
; JAN FEB ... DEC in the status font (A = $0A)
MonthNames:
        .byte   $13,$0A,$17,$0F,$0E,$0B,$16,$0A
        .byte   $1B,$0A,$19,$1B,$16,$0A,$22,$13
        .byte   $1E,$17,$13,$1E,$15,$0A,$1E,$10
        .byte   $1C,$0E,$19,$18,$0C,$1D,$17,$18
        .byte   $1F,$0D,$0E,$0C
; tmp0 = nametable offset of the date field (row 26, column 22 from the scroll); tmp2/tmp2+1 = tiles before/after the row wraps (8 in all)
DateDisplayAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     @LAE73
        sbc     #$1E
@LAE73:  sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$16
        cmp     #$20
        bcc     @LAE81
        sbc     #$20
@LAE81:  sta     tmp0
        clc
        adc     #$07
        cmp     #$20
        bcc     @LAE97
        sbc     #$1F
        sta     tmp2+1
        lda     #$08
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @LAE9F
@LAE97:  lda     #$08
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@LAE9F:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @LAEB5
        inx
@LAEB5:  sta     tmp0
        stx     tmp0+1
        rts

; Queues the date field from tile_buffer to the PPU, splitting it where the row wraps
QueueDateText:
        ldx     ppu_queue_write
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
@LAEDA:  lda     tile_buffer,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp4
        bne     @LAEDA
        lda     tmp4+1
        beq     @LAF09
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
        jmp     @LAEDA

@LAF09:  stx     ppu_queue_write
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
; Far-called by bank $0C with X = menu item: 0 SaveCityWithPrompt, 1 LoadCityWithPrompt, 2 QuitToTitle, 3 QuitToPowerOff (each far-called with PRG RAM bank 0 at $8000)
RunSaveMenuChoice:
        txa
        pha
        lda     #$01
        sta     display_mode
        jsr     HideAllSprites
        jsr     WaitForNmi
        pla
        tax
        cpx     #$00
        bne     @LAF72
        lda     #$01
        sta     sfx_request
        farcall SaveCityWithPrompt, $00, $F3
        jmp     @LAF9B

@LAF72:  dex
        bne     @LAF7F
        farcall LoadCityWithPrompt, $00, $F3
        jmp     @LAF9B

@LAF7F:  dex
        bne     @LAF90
        lda     #$01
        sta     sfx_request
        farcall QuitToTitle, $00, $F3
        jmp     @LAF9B

@LAF90:  lda     #$01
        sta     sfx_request
        farcall QuitToPowerOff, $00, $F3
@LAF9B:  lda     #$00
        sta     display_mode
        rts

; Asks yes/no; on Yes runs SaveCity, closes the window and returns carry set; otherwise carry clear
SaveCityWithPrompt:
        jsr     AskYesNo
        bcs     @LAFBA
        jsr     SaveCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        sec
        rts

@LAFBA:  clc
        rts

; Copies city_map/power_bitmap to $88DF, $87ED-$8864 to $8867, and $05B4-$0633 to $9F6F; sets save_exists and $9FEF to 1 and stores the checksum
SaveCity:
        dec     bankswitch_lock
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
@LAFD3:  lda     (tmp0),y
        sta     (tmp2),y
        inc     tmp0
        bne     @LAFDD
        inc     tmp0+1
@LAFDD:  inc     tmp2
        bne     @LAFE3
        inc     tmp2+1
@LAFE3:  lda     tmp0
        cmp     #$90
        bne     @LAFD3
        lda     tmp0+1
        cmp     #$76
        bne     @LAFD3
        ldx     #$00
@LAFF1:  lda     $87ED,x
        sta     $8867,x
        inx
        cpx     #$78
        bne     @LAFF1
        ldx     #$00
@LAFFE:  lda     name_strings,x
        sta     $9F6F,x
        inx
        cpx     #$80
        bne     @LAFFE
        lda     #$01
        sta     save_exists
        sta     $9FEF
        jsr     StoreSaveChecksum
        jsr     WramWriteDisable
        inc     bankswitch_lock
        rts

; Sets the window parameters ($89, $8B = $0B, $94, $96) and runs RunYesNoPrompt
AskYesNo:
        lda     #$01
        sta     window_slot
        lda     #$0B
        sta     window_type+1
        lda     #$09
        sta     window_x+1
        lda     #$0C
        sta     window_y+1
; Opens the window (bank $0C $943F) and moves a cursor between two choices. A on the first: carry clear, window left open. A on the second or B: window closed, carry set, A = 0 or $FF
RunYesNoPrompt:
        lda     #$80
        sta     LoadPalette
        lda     #$01
        sta     palette_upload_request
        jsr     WaitForNmi
        lda     #$FF
        sta     bankswitch_lock
        lda     #$00
        sta     yes_no_choice
        farcall OpenWindow, $FC, $FD
@LB047:  lda     #$00
        sta     oam_used
        jsr     WaitForNmi
        lda     #$37
        sta     MMC5_CHR_BANK3
        jsr     DrawYesNoCursor
        lda     pad1_pressed
        and     #$80
        bne     @LB07B
        lda     pad1_pressed
        and     #$40
        bne     @LB09C
        lda     pad1_pressed
        and     #$0F
        beq     @LB047
        lda     #$40
        sta     sfx2_request
        lda     yes_no_choice
        beq     @LB076
        dec     yes_no_choice
        beq     @LB047
@LB076:  inc     yes_no_choice
        bne     @LB047
@LB07B:  lda     yes_no_choice
        bne     @LB097
        jsr     HideAllSprites
        jsr     DrawYesChosen
        lda     #$20
        sta     sfx2_request
        lda     #$18
        sta     tmp0
@LB08E:  jsr     WaitForNmi
        dec     tmp0
        bne     @LB08E
        clc
        rts

@LB097:  lda     #$00
        pha
        beq     @LB09F
@LB09C:  lda     #$FF
        pha
@LB09F:  jsr     HideAllSprites
        jsr     DrawNoChosen
        lda     #$20
        sta     sfx2_request
        jsr     HideAllSprites
        lda     #$00
        sta     bankswitch_lock
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        pla
        sec
        rts

; Draws metasprite 0 at y $90, x $78 or $A8 for yes_no_choice 0 or 1
DrawYesNoCursor:
        lda     #$00
        ldx     yes_no_choice
        beq     @LB0C9
        lda     #$30
@LB0C9:  clc
        adc     #$78
        sta     sprite_x
        lda     #$90
        sta     sprite_y
        lda     #$00
        sta     sprite_id
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

; Draws metasprite $0C at (x $60, y $88)
DrawYesChosen:
        lda     #$0C
        sta     sprite_id
        lda     #$60
        bne     LB0EB
; Draws metasprite $0D at (x $90, y $88)
DrawNoChosen:
        lda     #$0D
        sta     sprite_id
        lda     #$90
LB0EB:  sta     sprite_x
        lda     #$88
        sta     sprite_y
        lda     #$00
        sta     sprite_attr
        jmp     DrawMetaspriteFlip

; If save_exists is 0 plays effect 2 and returns. Otherwise sets start_type 0, asks (AskYesNoLoad), and on Yes runs LoadCity, fades out and drops 16 bytes of stack. Tentative: that restarts the game with the loaded city
LoadCityWithPrompt:
        lda     save_exists
        bne     @LB103
        lda     #$02
        sta     sfx_request
        bne     @LB12E
@LB103:  lda     #$00
        sta     start_type
        lda     #$01
        sta     sfx_request
        jsr     AskYesNoLoad
        bcs     @LB12E
        jsr     LoadCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        jsr     FadeOut
        tsx
        txa
        clc
        adc     #$10
        tax
        txs
@LB12E:  clc
        rts

; Like AskYesNo but with $8B = $10 (a different window)
AskYesNoLoad:
        lda     #$01
        sta     window_slot
        lda     #$10
        sta     window_type+1
        lda     #$09
        sta     window_x+1
        lda     #$0C
        sta     window_y+1
        jmp     RunYesNoPrompt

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
@LB15A:  lda     (tmp0),y
        sta     (tmp2),y
        inc     tmp0
        bne     @LB164
        inc     tmp0+1
@LB164:  inc     tmp2
        bne     @LB16A
        inc     tmp2+1
@LB16A:  lda     tmp2
        cmp     #$90
        bne     @LB15A
        lda     tmp2+1
        cmp     #$76
        bne     @LB15A
        ldx     #$00
@LB178:  lda     $8867,x
        sta     $87ED,x
        inx
        cpx     #$78
        bne     @LB178
        ldx     #$00
@LB185:  lda     $9F6F,x
        sta     name_strings,x
        inx
        cpx     #$80
        bne     @LB185
        jsr     WramWriteDisable
        inc     bankswitch_lock
        rts

; Asks yes/no: B returns; Yes saves first; Yes or No then goes to PowerOffScreen
QuitToPowerOff:
        jsr     AskYesNo
        bcc     @LB1A1
        cmp     #$FF
        bne     @LB1B7
        clc
        rts

@LB1A1:  jsr     SaveCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
        jsr     FadeOut
@LB1B7:  jmp     PowerOffScreen

; Asks yes/no: B returns; Yes saves first; then sets $0583 to 0 (title screen), fades out and drops 16 bytes of stack
QuitToTitle:
        jsr     AskYesNo
        bcc     @LB1C5
        cmp     #$FF
        bne     @LB1D8
        clc
        rts

@LB1C5:  jsr     SaveCity
        jsr     HideAllSprites
        jsr     WaitForNmi
        farcall CloseWindow, $FC, $FD
        jsr     SetDefaultChrBanks
@LB1D8:  lda     #$00
        sta     $0583
        jsr     FadeOut
        tsx
        txa
        clc
        adc     #$10
        tax
        txs
        rts

; Stops the music, clears the screen, prints 'Turn off power switch / with reset...', fades in and animates sprites forever
PowerOffScreen:
        lda     #$80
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
        jsr     ClearScreenAndExram
        jsr     DrawPowerOffText
        lda     #$13
        sta     bg_palette
        lda     #$0B
        sta     sprite_palette
        lda     #$80
        sta     ppuctrl_shadow
        sta     PPUCTRL
        lda     #$1E
        sta     ppumask_shadow
        sta     PPUMASK
        jsr     FadeIn
        jsr     DrawPowerOffSprites
@LB229:  lda     #$FF
        sta     main_thread_busy
        jsr     WaitForNmi
        jsr     DrawPowerOffSprites
        jsr     HideUnusedSprites
        jmp     @LB229

; Fills the 960 tiles of nametable $2000 with $20 and all of ExRAM ($5C00-$5FFF) with $59
ClearScreenAndExram:
        lda     #$20
        ldx     #$00
        sta     PPUADDR
        stx     PPUADDR
        ldy     #$1E
        lda     #$20
@LB248:  ldx     #$20
@LB24A:  sta     PPUDATA
        dex
        bne     @LB24A
        dey
        bne     @LB248
        lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$5C
        sta     tmp0+1
        lda     #$00
        sta     tmp0
        ldy     #$00
        ldx     #$04
        lda     #$59
@LB266:  sta     (tmp0),y
        iny
        bne     @LB266
        dex
        beq     @LB272
        inc     tmp0+1
        bne     @LB266
@LB272:  lda     #$01
        sta     MMC5_EXRAM_MODE
        rts

; Writes the two lines of text at $B2AC to VRAM $21E6 and $2226 (each ends with a byte >= $80)
DrawPowerOffText:
        lda     #$AC
        sta     tmp0
        lda     #$B2
        sta     tmp0+1
        ldy     #$00
        lda     #$21
        ldx     #$E6
        sta     PPUADDR
        stx     PPUADDR
@LB28C:  lda     (tmp0),y
        bmi     @LB296
        sta     PPUDATA
        iny
        bne     @LB28C
@LB296:  iny
        lda     #$22
        ldx     #$26
        sta     PPUADDR
        stx     PPUADDR
@LB2A1:  lda     (tmp0),y
        bmi     @LB2AB
        sta     PPUDATA
        iny
        bne     @LB2A1
@LB2AB:  rts

        .byte   $54,$75,$72,$6E,$20,$6F,$66,$66
        .byte   $20,$70,$6F,$77,$65,$72,$20,$73
        .byte   $77,$69,$74,$63,$68,$FF,$77,$69
        .byte   $74,$68,$20,$72,$65,$73,$65,$74
        .byte   $2E,$2E,$2E,$FF
; Draws metasprite $A2 at (x $78, y $40) and a frame from PowerOffAnimSteps at (x $78, y $48); $0582 counts 0-$51 and repeats
DrawPowerOffSprites:
        lda     #$78
        sta     sprite_x
        lda     #$40
        sta     sprite_y
        lda     #$A2
        sta     sprite_id
        jsr     DrawMetaspriteFlip
        lda     $0582
        ldx     #$00
@LB2E4:  cmp     PowerOffAnimSteps,x
        bcc     @LB2ED
        inx
        inx
        bcs     @LB2E4
@LB2ED:  lda     PowerOffAnimSteps+1,x
        cmp     #$FF
        beq     @LB301
        sta     sprite_id
        lda     #$78
        sta     sprite_x
        lda     #$48
        sta     sprite_y
        jsr     DrawMetaspriteFlip
@LB301:  ldx     $0582
        inx
        cpx     #$52
        bcc     @LB30B
        ldx     #$00
@LB30B:  stx     $0582
        rts

; Interleaved pairs (read as +0 and +1). Pairs (limit, metasprite): the first pair whose limit is above $0582 is drawn; $FF = nothing
PowerOffAnimSteps:
        .byte   $0A,$A3,$16,$A4,$24,$A5,$34,$A6
        .byte   $3F,$A7,$42,$A8,$52,$FF
; Far-called by bank $09 for a new city: seeds rng_state from map_number and builds a random map in city_map; about 1 in 6 maps use GenBorderedMap
GenerateMap:
        lda     #$FF
        sta     bankswitch_lock
        lda     map_number
        sta     rng_state
        lda     map_number+1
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
        adc     map_number
        sta     rng_state+2
        jsr     NextRandom
        jsr     NextRandom
        jsr     NextRandom
        cmp     #$2B
        bcs     @LB354
        jsr     GenBorderedMap
        lda     #$00
        sta     bankswitch_lock
        rts

@LB354:  jsr     ClearCityMap
        jsr     PickGenStart
        jsr     GenWalksFromStart
        jsr     GenBlobs
        jsr     ShapeValue3Edges
        jsr     ConvertGenValues
        jsr     GenScatterPatches
        jsr     ConvertRemainingGenValues
        lda     #$00
        sta     bankswitch_lock
        rts

; Fills a 2-tile border of value 2 around a 0 interior, roughens its inner edge with StampSmallBrush, then runs the usual finishing passes. Tentative: an island map
GenBorderedMap:
        lda     #$4B
        sta     gen_x
        sta     gen_y
@LB379:  lda     #$02
        ldx     gen_x
        cpx     #$02
        bcc     @LB393
        cpx     #$4A
        bcs     @LB393
        ldx     gen_y
        cpx     #$02
        bcc     @LB393
        cpx     #$4A
        bcs     @LB393
        lda     #$00
@LB393:  jsr     SetGenTile
        dec     gen_y
        bpl     @LB379
        dec     gen_x
        bmi     @LB3A8
        lda     #$4B
        sta     gen_y
        jmp     @LB379

@LB3A8:  lda     #$00
        sta     gen_x
@LB3AD:  ldx     #$09
        jsr     RandomBelowX
        sta     gen_walk_y
        lda     gen_x
        sta     gen_walk_x
        jsr     StampSmallBrush
        ldx     #$09
        jsr     RandomBelowX
        sta     tmp0
        lda     #$47
        sec
        sbc     tmp0
        sta     gen_walk_y
        jsr     StampSmallBrush
        lda     #$00
        sta     gen_walk_y
        jsr     StampSmallBrush
        lda     #$48
        sta     gen_walk_y
        jsr     StampSmallBrush
        ldx     gen_x
        inx
        inx
        stx     gen_x
        cpx     #$4C
        bcc     @LB3AD
        lda     #$00
        sta     gen_y
@LB3F1:  ldx     #$09
        jsr     RandomBelowX
        sta     gen_walk_x
        lda     gen_y
        sta     gen_walk_y
        jsr     StampSmallBrush
        ldx     #$09
        jsr     RandomBelowX
        sta     tmp0
        lda     #$47
        sec
        sbc     tmp0
        sta     gen_walk_x
        jsr     StampSmallBrush
        lda     #$00
        sta     gen_walk_x
        jsr     StampSmallBrush
        lda     #$48
        sta     gen_walk_x
        jsr     StampSmallBrush
        ldx     gen_y
        inx
        inx
        stx     gen_y
        cpx     #$4C
        bcc     @LB3F1
        jsr     ShapeValue3Edges
        jsr     ConvertGenValues
        jsr     GenScatterPatches
        jsr     ConvertRemainingGenValues
        rts

; Writes A to city_map at ($0573, $0574)
SetGenTile:
        pha
        lda     gen_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        pla
        sta     (tmp0),y
        rts

; Zeroes city_map and power_bitmap ($6000-$768F)
ClearCityMap:
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
@LB46A:  lda     #$00
        sta     (tmp0),y
        inc     tmp0
        bne     @LB474
        inc     tmp0+1
@LB474:  lda     tmp0+1
        cmp     #$76
        bcc     @LB46A
        lda     tmp0
        cmp     #$90
        bcc     @LB46A
        rts

; Sets ($0573, $0574) and ($0575, $0576) to the same random point, each 26-50
PickGenStart:
        ldx     #$19
        jsr     RandomBelowX
        clc
        adc     #$1A
        sta     gen_x
        sta     gen_walk_x
        ldx     #$19
        jsr     RandomBelowX
        clc
        adc     #$1A
        sta     gen_y
        sta     gen_walk_y
        rts

; From the start point: WalkWideBrush in a random direction, then in the opposite one, then WalkSmallBrush in a random direction 0-3. Tentative: a river
GenWalksFromStart:
        ldx     #$04
        jsr     RandomBelowX
        sta     gen_base_dir
        sta     gen_dir
        jsr     WalkWideBrush
        lda     gen_x
        sta     gen_walk_x
        lda     gen_y
        sta     gen_walk_y
        lda     gen_base_dir
        eor     #$04
        sta     gen_base_dir
        sta     gen_dir
        jsr     WalkWideBrush
        lda     gen_x
        sta     gen_walk_x
        lda     gen_y
        sta     gen_walk_y
        ldx     #$04
        jsr     RandomBelowX
        sta     gen_base_dir
        jsr     WalkSmallBrush
        rts

; Random walk from ($0575, $0576) in direction $057E, running StampWideBrush each step until the point leaves the map; sometimes snaps back to $057F
WalkWideBrush:
        jsr     WalkPointInRange
        bcs     @LB50D
        jsr     StampWideBrush
        jsr     NextRandom
        and     #$01
        beq     @LB4F0
        inc     gen_dir
@LB4F0:  jsr     NextRandom
        and     #$01
        beq     @LB4FA
        dec     gen_dir
@LB4FA:  jsr     NextRandom
        cmp     #$18
        bcs     @LB507
        lda     gen_base_dir
        sta     gen_dir
@LB507:  jsr     StepWalkPoint
        jmp     WalkWideBrush

@LB50D:  rts

; Same as WalkWideBrush but with StampSmallBrush
WalkSmallBrush:
        jsr     WalkPointInRange
        bcs     @LB53D
        jsr     StampSmallBrush
        jsr     NextRandom
        and     #$01
        beq     @LB520
        inc     gen_dir
@LB520:  jsr     NextRandom
        and     #$01
        beq     @LB52A
        dec     gen_dir
@LB52A:  jsr     NextRandom
        cmp     #$14
        bcs     @LB537
        lda     gen_base_dir
        sta     gen_dir
@LB537:  jsr     StepWalkPoint
        jmp     WalkSmallBrush

@LB53D:  rts

; Runs ScatterWalk at 23-72 random points, then ShapeScatterEdges twice. Tentative: forests
GenScatterPatches:
        ldx     #$32
        jsr     RandomBelowX
        clc
        adc     #$17
        sta     $057C
@LB549:  ldx     #$4C
        jsr     RandomBelowX
        sta     gen_walk_x
        ldx     #$4C
        jsr     RandomBelowX
        sta     gen_walk_y
        jsr     ScatterWalk
        dec     $057C
        bne     @LB549
        jsr     ShapeScatterEdges
        jsr     ShapeScatterEdges
        rts

; Random walk of 23-82 steps from ($0575, $0576), writing 5 to each empty (0) cell it visits
ScatterWalk:
        ldx     #$3C
        jsr     RandomBelowX
        clc
        adc     #$17
        sta     $057D
        lda     gen_walk_x
        sta     gen_plot_x
        lda     gen_walk_y
        sta     gen_plot_y
@LB57F:  ldx     #$08
        jsr     RandomBelowX
        sta     gen_dir
        jsr     StepPlotPoint
        jsr     PlotPointInBounds
        bcs     @LB5BA
        lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        bne     @LB5B5
        lda     #$05
        sta     (tmp0),y
@LB5B5:  dec     $057D
        bne     @LB57F
@LB5BA:  rts

; 1-5 random centres, each with 1-7 stamps (StampSmallBrush or, 20%, StampWideBrush) within 3 cells of it. Tentative: lakes
GenBlobs:
        ldx     #$05
        jsr     RandomBelowX
        tax
        inx
        stx     $0580
@LB5C5:  ldx     #$3E
        jsr     RandomBelowX
        clc
        adc     #$03
        sta     gen_walk_x
        ldx     #$3E
        jsr     RandomBelowX
        clc
        adc     #$03
        sta     gen_walk_y
        ldx     #$06
        jsr     RandomBelowX
        adc     #$01
        sta     $0581
@LB5E5:  ldx     #$07
        jsr     RandomBelowX
        sec
        sbc     #$03
        clc
        adc     gen_walk_x
        sta     gen_plot_x
        ldx     #$07
        jsr     RandomBelowX
        sec
        sbc     #$03
        clc
        adc     gen_walk_y
        sta     gen_plot_y
        jsr     NextRandom
        cmp     #$34
        bcc     @LB610
        jsr     StampSmallBrush
        jmp     @LB613

@LB610:  jsr     StampWideBrush
@LB613:  dec     $0581
        bne     @LB5E5
        dec     $0580
        bne     @LB5C5
        rts

; Moves ($0577, $0578) one cell in direction $057E (0-7, masked)
StepPlotPoint:
        lda     gen_dir
        and     #$07
        sta     gen_dir
        ldx     gen_dir
        lda     gen_plot_x
        clc
        adc     DirectionDx,x
        sta     gen_plot_x
        lda     gen_plot_y
        clc
        adc     DirectionDy,x
        sta     gen_plot_y
        rts

; Moves ($0575, $0576) one cell in direction $057E (0-7, masked)
StepWalkPoint:
        lda     gen_dir
        and     #$07
        sta     gen_dir
        ldx     gen_dir
        lda     gen_walk_x
        clc
        adc     DirectionDx,x
        sta     gen_walk_x
        lda     gen_walk_y
        clc
        adc     DirectionDy,x
        sta     gen_walk_y
        rts

; X step for directions 0-7 (0 = up, then clockwise)
DirectionDx:
        .byte   $00,$01,$01,$01,$00,$FF,$FF,$FF
; Y step for directions 0-7
DirectionDy:
        .byte   $FF,$FF,$00,$01,$01,$01,$00,$FF
; Writes the 7x7 pattern WideBrushValues with its top-left at ($0575, $0576) through PlotGenTile (0 entries skipped)
StampWideBrush:
        lda     #$00
        sta     $0579
@LB673:  ldx     $0579
        lda     gen_walk_x
        clc
        adc     WideBrushDx,x
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     WideBrushDy,x
        sta     gen_plot_y
        lda     WideBrushValues,x
        beq     @LB692
        jsr     PlotGenTile
@LB692:  ldx     $0579
        inx
        stx     $0579
        cpx     #$31
        bcc     @LB673
        rts

; 7x7 pattern: 4 in the centre, 2 around it, 3 at the edge, 0 at the corners
WideBrushValues:
        .byte   $00,$00,$03,$03,$03,$00,$00,$00
        .byte   $03,$02,$02,$02,$03,$00,$03,$02
        .byte   $02,$02,$02,$02,$03,$03,$02,$02
        .byte   $04,$02,$02,$03,$03,$02,$02,$02
        .byte   $02,$02,$03,$00,$03,$02,$02,$02
        .byte   $03,$00,$00,$00,$03,$03,$03,$00
        .byte   $00
; Column (0-6) of each WideBrushValues entry
WideBrushDx:
        .byte   $00,$01,$02,$03,$04,$05,$06,$00
        .byte   $01,$02,$03,$04,$05,$06,$00,$01
        .byte   $02,$03,$04,$05,$06,$00,$01,$02
        .byte   $03,$04,$05,$06,$00,$01,$02,$03
        .byte   $04,$05,$06,$00,$01,$02,$03,$04
        .byte   $05,$06,$00,$01,$02,$03,$04,$05
        .byte   $06
; Row (0-6) of each WideBrushValues entry
WideBrushDy:
        .byte   $00,$00,$00,$00,$00,$00,$00,$01
        .byte   $01,$01,$01,$01,$01,$01,$02,$02
        .byte   $02,$02,$02,$02,$02,$03,$03,$03
        .byte   $03,$03,$03,$03,$04,$04,$04,$04
        .byte   $04,$04,$04,$05,$05,$05,$05,$05
        .byte   $05,$05,$06,$06,$06,$06,$06,$06
        .byte   $06
; Writes the 4x4 pattern SmallBrushValues with its top-left at ($0575, $0576) through PlotGenTile
StampSmallBrush:
        lda     #$00
        sta     $057A
@LB736:  ldx     $057A
        lda     gen_walk_x
        clc
        adc     SmallBrushDx,x
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     SmallBrushDy,x
        sta     gen_plot_y
        lda     SmallBrushValues,x
        beq     @LB755
        jsr     PlotGenTile
@LB755:  ldx     $057A
        inx
        stx     $057A
        cpx     #$10
        bcc     @LB736
        rts

; 4x4 pattern: 2 in the middle, 3 around it, 0 at the corners
SmallBrushValues:
        .byte   $00,$03,$03,$00,$03,$02,$02,$03
        .byte   $03,$02,$02,$03,$00,$03,$03,$00
; Column (0-3) of each SmallBrushValues entry
SmallBrushDx:
        .byte   $00,$01,$02,$03,$00,$01,$02,$03
        .byte   $00,$01,$02,$03,$00,$01,$02,$03
; Row (0-3) of each SmallBrushValues entry
SmallBrushDy:
        .byte   $00,$00,$00,$00,$01,$01,$01,$01
        .byte   $02,$02,$02,$02,$03,$03,$03,$03
; Writes A to city_map at ($0577, $0578) if that is on the map; a cell holding 4 is kept, a cell holding 2 only takes 4
PlotGenTile:
        pha
        jsr     PlotPointInBounds
        bcs     @LB7C7
        lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        beq     @LB7C9
        cmp     #$04
        beq     @LB7C7
        cmp     #$02
        bne     @LB7C9
        pla
        cmp     #$04
        beq     @LB7CA
        rts

@LB7C7:  pla
        rts

@LB7C9:  pla
@LB7CA:  sta     (tmp0),y
        rts

; Carry clear if $0577 and $0578 are both below 76
PlotPointInBounds:
        lda     gen_plot_x
        cmp     #$4C
        bcs     @LB7DD
        lda     gen_plot_y
        cmp     #$4C
        bcs     @LB7DD
        clc
        rts

@LB7DD:  sec
        rts

; Carry clear if $0575 and $0576 are each in -4..73
WalkPointInRange:
        lda     gen_walk_x
        bpl     @LB7EA
        cmp     #$FC
        bcc     @LB800
        bcs     @LB7EE
@LB7EA:  cmp     #$4A
        bcs     @LB800
@LB7EE:  lda     gen_walk_y
        bpl     @LB7F9
        cmp     #$FC
        bcc     @LB800
        clc
        rts

@LB7F9:  cmp     #$4A
        bcs     @LB800
        bcs     @LB800
        rts

@LB800:  sec
        rts

; For each cell holding 1-127, builds a mask of which of its 4 neighbours are on the map and hold 1-127, and replaces it with ScatterEdgeShapes[mask] (cells with too few neighbours become 0)
ShapeScatterEdges:
        lda     #$00
        sta     gen_walk_x
        sta     gen_walk_y
@LB80A:  lda     gen_walk_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_walk_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        bmi     @LB88D
        beq     @LB88D
        lda     #$00
        sta     $057B
        sty     tmp4
@LB835:  ldy     tmp4
        cpy     #$04
        bcs     @LB883
        lda     gen_walk_x
        clc
        adc     NeighbourDx,y
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     NeighbourDy,y
        sta     gen_plot_y
        jsr     PlotPointInBounds
        bcs     @LB87B
        lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        bmi     @LB87B
        beq     @LB87B
        sec
        bcs     @LB87C
@LB87B:  clc
@LB87C:  rol     $057B
        inc     tmp4
        bne     @LB835
@LB883:  ldx     $057B
        lda     ScatterEdgeShapes,x
        ldy     #$00
        sta     (tmp0),y
@LB88D:  inc     gen_walk_x
        lda     gen_walk_x
        cmp     #$4C
        bcs     @LB89A
        jmp     @LB80A

@LB89A:  inc     gen_walk_y
        lda     gen_walk_y
        cmp     #$4C
        bcs     @LB8AC
        lda     #$00
        sta     gen_walk_x
        jmp     @LB80A

@LB8AC:  rts

; Replacement value per neighbour mask (bit 3 left, 2 right, 1 down, 0 up)
ScatterEdgeShapes:
        .byte   $00,$00,$00,$00,$00,$16,$10,$13
        .byte   $00,$18,$12,$15,$00,$17,$11,$14
; For each cell holding 3, builds a mask of its non-zero neighbours (off the map: uses the opposite neighbour, inverted) and replaces it with Value3EdgeShapes[mask]
ShapeValue3Edges:
        lda     #$00
        sta     gen_walk_x
        sta     gen_walk_y
@LB8C5:  lda     gen_walk_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_walk_x
        sta     tmp0
        txa
        adc     #$60
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        cmp     #$03
        beq     @LB8EC
        jmp     @LB991

@LB8EC:  lda     #$00
        sta     $057B
        sty     tmp4
@LB8F3:  ldy     tmp4
        cpy     #$04
        bcc     @LB8FC
        jmp     @LB987

@LB8FC:  lda     gen_walk_x
        clc
        adc     NeighbourDx,y
        sta     gen_plot_x
        lda     gen_walk_y
        clc
        adc     NeighbourDy,y
        sta     gen_plot_y
        jsr     PlotPointInBounds
        bcc     @LB957
        ldy     tmp4
        lda     NeighbourDx,y
        eor     #$FF
        clc
        adc     #$01
        clc
        adc     gen_walk_x
        sta     gen_plot_x
        lda     NeighbourDy,y
        eor     #$FF
        clc
        adc     #$01
        clc
        adc     gen_walk_y
        sta     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        bne     @LB97C
        sec
        bcs     @LB97D
@LB957:  lda     gen_plot_y
        ldx     #$4C
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     gen_plot_x
        sta     tmp2
        txa
        adc     #$60
        sta     tmp2+1
        ldy     #$00
        lda     (tmp2),y
        beq     @LB97C
        sec
        bcs     @LB97D
@LB97C:  clc
@LB97D:  rol     $057B
        inc     tmp4
        beq     @LB987
        jmp     @LB8F3

@LB987:  ldx     $057B
        lda     Value3EdgeShapes,x
        ldy     #$00
        sta     (tmp0),y
@LB991:  inc     gen_walk_x
        lda     gen_walk_x
        cmp     #$4C
        bcs     @LB99E
        jmp     @LB8C5

@LB99E:  inc     gen_walk_y
        lda     gen_walk_y
        cmp     #$4C
        bcs     @LB9B0
        lda     #$00
        sta     gen_walk_x
        jmp     @LB8C5

@LB9B0:  rts

; X offsets of the four neighbours: left, right, down, up
NeighbourDx:
        .byte   $FF,$01,$00,$00
; Y offsets of the four neighbours
NeighbourDy:
        .byte   $00,$00,$01,$FF
; Replacement value per neighbour mask for ShapeValue3Edges
Value3EdgeShapes:
        .byte   $00,$00,$00,$07,$00,$15,$10,$13
        .byte   $00,$17,$12,$14,$07,$16,$11,$07
; Last pass: 0 becomes map tile $90 (empty land); 1-127 becomes value + $BE, or + $C7 at random; tiles $80 and up are left alone
ConvertRemainingGenValues:
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
@LB9D3:  lda     (tmp0),y
        bmi     @LB9E8
        beq     @LB9FB
        clc
        adc     #$BE
        pha
        jsr     NextRandom
        lsr     a
        pla
        bcs     @LB9E6
        adc     #$09
@LB9E6:  sta     (tmp0),y
@LB9E8:  inc     tmp0
        bne     @LB9EE
        inc     tmp0+1
@LB9EE:  lda     tmp0+1
        cmp     #$76
        bcc     @LB9D3
        lda     tmp0
        cmp     #$90
        bcc     @LB9D3
        rts

@LB9FB:  lda     #$90
        sta     (tmp0),y
        bne     @LB9E8
        lda     #$D2
        sta     (tmp0),y
        bne     @LB9E8
; 2 and 7 become tile $BD, 4 becomes $FE, other 1-127 become value + $AE (or + $B6 at random); 0 is left alone (the lda #$90 there is never stored)
ConvertGenValues:
        lda     #$00
        sta     tmp0
        lda     #$60
        sta     tmp0+1
        ldy     #$00
@LBA11:  lda     (tmp0),y
        beq     @LBA43
        cmp     #$02
        beq     @LBA47
        cmp     #$07
        beq     @LBA47
        cmp     #$04
        beq     @LBA4D
        clc
        adc     #$AE
        pha
        jsr     NextRandom
        lsr     a
        pla
        bcs     @LBA2E
        adc     #$08
@LBA2E:  sta     (tmp0),y
@LBA30:  inc     tmp0
        bne     @LBA36
        inc     tmp0+1
@LBA36:  lda     tmp0+1
        cmp     #$76
        bcc     @LBA11
        lda     tmp0
        cmp     #$90
        bcc     @LBA11
        rts

@LBA43:  lda     #$90
        bne     @LBA30
@LBA47:  lda     #$BD
        sta     (tmp0),y
        bne     @LBA30
@LBA4D:  lda     #$FE
        sta     (tmp0),y
        bne     @LBA30
; A = random 0..X-1 (NextRandom * X / 256 through the MMC5 multiplier)
RandomBelowX:
        jsr     NextRandom
        sta     MMC5_MUL_B
        stx     MMC5_MUL_A
        ldx     MMC5_MUL_A
        lda     MMC5_MUL_B
        rts

; Far-called by bank $0C/$0D: formats population into tile_buffer and queues it at row 26, column 14 (from the scroll)
DrawPopulation:
        jsr     LoadPopulationTmp
        jsr     PopulationToDigits
        jsr     PopulationDisplayAddress
        jsr     QueuePopulationText
        rts

; tmp0-tmp2 = population (3 bytes)
LoadPopulationTmp:
        lda     population
        sta     tmp0
        lda     population+1
        sta     tmp0+1
        lda     population+2
        sta     tmp2
        rts

; Writes the value in tmp0-tmp2 as 6 digit tiles at tile_buffer, leading zeros as $DF blanks
PopulationToDigits:
        lda     #$00
        sta     tmp2+1
        ldy     #$00
        ldx     #$05
@LBA88:  jsr     NextPopulationDigit
        cmp     #$00
        bne     @LBA9E
        lda     tmp2+1
        bne     @LBAA8
        cpx     #$00
        beq     @LBA9E
        lda     #$DF
        sta     tile_buffer,y
        bne     @LBAA3
@LBA9E:  sta     tile_buffer,y
        dec     tmp2+1
@LBAA3:  iny
        dex
        bpl     @LBA88
        rts

@LBAA8:  lda     #$00
        sta     tile_buffer,y
        beq     @LBAA3
; Digit X of tmp0-tmp2: subtracts PopDigitPow* entry X until negative; A = count
NextPopulationDigit:
        lda     #$00
        sta     tmp4
@LBAB3:  sec
        lda     tmp0
        sbc     PopDigitPowLo,x
        sta     tmp0
        lda     tmp0+1
        sbc     PopDigitPowMid,x
        sta     tmp0+1
        lda     tmp2
        sbc     PopDigitPowHi,x
        sta     tmp2
        bcc     @LBACF
        inc     tmp4
        bne     @LBAB3
@LBACF:  clc
        lda     tmp0
        adc     PopDigitPowLo,x
        sta     tmp0
        lda     tmp0+1
        adc     PopDigitPowMid,x
        sta     tmp0+1
        lda     tmp2
        adc     PopDigitPowHi,x
        sta     tmp2
        lda     tmp4
        rts

; Low bytes of 1, 10 ... 100,000
PopDigitPowLo:
        .byte   $01,$0A,$64,$E8,$10,$A0
; Middle bytes of the same powers of ten
PopDigitPowMid:
        .byte   $00,$00,$00,$03,$27,$86
; High bytes of the same powers of ten
PopDigitPowHi:
        .byte   $00,$00,$00,$00,$00,$01
; tmp0 = nametable address of the population field (row 26, column 14 from the scroll); tmp2/tmp2+1 = tiles before/after the row wraps (6 in all)
PopulationDisplayAddress:
        lda     scroll_y
        lsr     a
        clc
        adc     #$1A
        cmp     #$1E
        bcc     @LBB06
        sbc     #$1E
@LBB06:  sta     tmp0+1
        lda     scroll_x
        lsr     a
        clc
        adc     #$0E
        cmp     #$20
        bcc     @LBB14
        sbc     #$20
@LBB14:  sta     tmp0
        clc
        adc     #$05
        cmp     #$20
        bcc     @LBB2A
        sbc     #$1F
        sta     tmp2+1
        lda     #$06
        sec
        sbc     tmp2+1
        sta     tmp2
        bne     @LBB32
@LBB2A:  lda     #$06
        sta     tmp2
        lda     #$00
        sta     tmp2+1
@LBB32:  lda     tmp0+1
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp0
        bcc     @LBB48
        inx
@LBB48:  sta     tmp0
        txa
        ora     #$20
        sta     tmp0+1
        rts

; Queues tmp2 bytes of tile_buffer to the PPU at tmp0, then tmp2+1 more at the start of the row
QueuePopulationText:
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
@LBB66:  lda     tile_buffer,y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @LBB66
        lda     tmp2+1
        beq     @LBB93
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
        jmp     @LBB66

@LBB93:  stx     ppu_queue_write
        rts

; Each banner frame: sets bit 0 of banner_pad_combo if the two pads together hold A+B+Up+Down+Left+Right, bit 1 if both pads share a button and pad1_held > pad2_held
CheckBannerPadCombo:
        lda     pad1_held
        ora     pad2_held
        and     #$CF
        cmp     #$CF
        bne     @LBBA9
        lda     banner_pad_combo
        ora     #$01
        sta     banner_pad_combo
        rts

@LBBA9:  lda     pad1_held
        and     pad2_held
        beq     @LBBBF
        lda     pad1_held
        cmp     pad2_held
        beq     @LBBBF
        bcc     @LBBBF
        lda     banner_pad_combo
        ora     #$02
        sta     banner_pad_combo
@LBBBF:  rts

; If banner_pad_combo is 3, toggles bit 4 of option_flags (with it set, bank $07 $8461 charges nothing for building)
ApplyBannerPadCombo:
        lda     banner_pad_combo
        cmp     #$03
        bne     @LBBCF
        lda     option_flags
        eor     #$10
        sta     option_flags
@LBBCF:  rts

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
        sta     scenarios_won
        lda     $9FA7
        sta     bonus_unlocked
        lda     $9FEF
        sta     save_exists
        rts

ClearSaveRam:
        lda     #$80
        sta     tmp0+1
        lda     #$00
        sta     tmp0
        sta     save_exists
        tay
@LBC1A:  sta     (tmp0),y
        iny
        bne     @LBC1A
        inc     tmp0+1
        ldx     tmp0+1
        cpx     #$A0
        bne     @LBC1A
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
@LBC3F:  lda     (tmp0),y
        jsr     CrcAddByte
        iny
        bne     @LBC3F
        inc     tmp0+1
        lda     tmp0+1
        cmp     #$A0
        bne     @LBC3F
        lda     #$00
        jsr     CrcAddByte
        lda     #$00
; Adds A to the running SaveChecksum value in tmp2/tmp2+1 (8 shift-right steps, XOR $C005 when a 1 falls out)
CrcAddByte:
        sta     tmp6
        lda     tmp2
        sta     tmp4
        lda     tmp2+1
        sta     tmp4+1
        ldx     #$00
@LBC62:  lsr     tmp6
        ror     tmp4+1
        ror     tmp4
        bcc     @LBC76
        lda     tmp4
        eor     #$05
        sta     tmp4
        lda     tmp4+1
        eor     #$C0
        sta     tmp4+1
@LBC76:  inx
        cpx     #$08
        bne     @LBC62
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
