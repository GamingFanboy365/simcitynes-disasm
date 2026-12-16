; PRG bank $01 (8 KiB). Title and front-end screens.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export FrontEndLoop, FrontEndStartState, RunFrontEndState, FrontEndStateLo
.export FrontEndStateHi, StateScenarioSelectInit, MarkWonScenarios
.export QueueScenarioMark, ScenarioSlotAddrLo, ScenarioSlotAddrHi
.export ScenarioMarkTiles, ScenarioMarkExram, StateScenarioSelect
.export MoveScenarioCursor, ScenarioCursorX, ScenarioCursorXBonus
.export ScenarioCursorY, ScenarioByCursor, StateScenarioInfoInit
.export StateScenarioInfo, TypeTwoChars, TypeOneChar, TextRowAddrLo
.export TextRowAddrHi, LoadScenarioCity, DecodeMapFromChr, PlaceDecodedTile
.export UnusedIncTmp0, StateNameEntryInit, StateNameEntry, NameEntryDone
.export NameEntryBack, ClearNameBox, FrontEndWaitQueues, DrawBlinkingCursor
.export DrawKeyPress, MoveKeyboardCursor, PressKeyboardKey, KeyboardText
.export ApplyKeyToName, QueueNameText, QueueNameColours, NameBufferLo
.export NameTextAddrLo, NameTextAddrHi, StateDifficultyInit, StateDifficulty
.export MoveDifficultyCursor, DrawDifficultyChoice, DifficultyRowAddrLo
.export DifficultyRowAddrHi, DifficultyRowLen, DifficultyCursorY
.export StateLoadCity, StateStartGame, StateNewCity, UnpackToPpuQueue
.export UnpackToRamQueue, FrontEndQueuesBusy, StatePracticeInit
.export StatePractice, StateResultInit, ScenarioWonBits, StateResult
.export StateBonusInit, StateBonus, CityNameOffsets, CityNames
.export ScenarioScreenLo, ScenarioScreenHi, ScenarioTextLo, ScenarioTextHi
.export ResultTextLo, ResultTextHi, MapChrBank, MapChrAddrLo, MapChrAddrHi
.export MapPairsLo, MapPairsHi, TextWords

; Labels other banks may use (they are auto-imported there).

.segment "BANK01"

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
; Far-called by Reset: runs the front-end screens until $0583 changes
FrontEndLoop:
        lda     #$80
        sta     music_request
        jsr     WaitForNmi
        lda     #$04
        sta     music_request
        lda     #$00
        sta     $06D5
        sta     menu_col
        sta     menu_row
        lda     scenario_result
        bne     @LA02A
        ldy     start_type
        bne     @LA024
        lda     #$80
        sta     music_request
@LA024:  lda     FrontEndStartState,y
        sta     front_end_state
@LA02A:  jsr     WaitForNmi
        jsr     RunFrontEndState
        lda     $0583
        cmp     #$01
        beq     @LA02A
        rts

; First $059C state for each start_type: load 3, new city 0, scenario 5, practice 9
FrontEndStartState:
        .byte   $03,$00,$05,$09
; Jumps to the handler for state $059C
RunFrontEndState:
        ldy     front_end_state
        lda     FrontEndStateLo,y
        sta     tmp0
        lda     FrontEndStateHi,y
        sta     tmp0+1
        jmp     (tmp0)

FrontEndStateLo:
        .byte   $CA,$F8,$8A,$BC,$C0,$6E,$FA,$85
        .byte   $D6,$6F,$D2,$0E,$A0,$C3,$EB,$C2
        .byte   $31
FrontEndStateHi:
        .byte   $A9,$A4,$A5,$A9,$A9,$A0,$A1,$A2
        .byte   $A2,$AA,$AA,$AB,$AB,$A8,$A8,$AB
        .byte   $AC
; State 5: draws the scenario-select screen (bonus layout when $05EC is set), marks won scenarios, then state 6
StateScenarioSelectInit:
        lda     #$01
        sta     main_thread_busy
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        ldy     #$80
        sty     $012D
        sty     ppuctrl_shadow
        ldy     #$01
        sty     display_mode
        iny
        sty     menu_screen
        dec     bankswitch_lock
        lda     #$08
        sta     MMC5_NT_MAPPING
        sta     $0100
        lda     bonus_unlocked
        bne     @LA0A5
        ldx     #$2A
        ldy     #$BC
        jsr     UnpackToVram
        ldy     #$03
        bne     @LA0B2
@LA0A5:  ldx     #$C2
        ldy     #$B3
        farcall UnpackToVram, $00, $FA
        ldy     #$04
@LA0B2:  sty     $06D4
        jsr     ResetUpdateQueues
        lda     #$02
        sta     MMC5_EXRAM_MODE
        jsr     MarkWonScenarios
        lda     #$01
        sta     MMC5_EXRAM_MODE
        lda     #$00
        sta     menu_cursor_shown
        sta     menu_cursor_timer
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$02
        sta     sprite_palette
        lda     #$08
        sta     bg_palette
        inc     front_end_state
        jmp     FadeIn

; For each bit set in $05EB (bits 0-5, or 6-7 on the bonus screen) queues QueueScenarioMark over that slot and flushes the queues directly (rendering is off)
MarkWonScenarios:
        ldy     #$00
        ldx     #$06
        lda     bonus_unlocked
        beq     @LA0FA
        ldy     #$06
        ldx     #$08
        lda     scenarios_won
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bpl     @LA0FD
@LA0FA:  lda     scenarios_won
@LA0FD:  stx     tmp2+1
@LA0FF:  sty     tmp2
        lsr     a
        bcc     @LA11A
        pha
        lda     tmp2
        pha
        jsr     QueueScenarioMark
@LA10B:  jsr     FlushPpuQueue
        jsr     FlushRamQueue
        jsr     FrontEndQueuesBusy
        bne     @LA10B
        pla
        sta     tmp2
        pla
@LA11A:  ldy     tmp2
        iny
        cpy     tmp2+1
        bne     @LA0FF
        rts

; Y = slot: queues the 6x6 tiles of ScenarioMarkTiles at that slot's nametable address and their ExRAM colours (ScenarioMarkExram)
QueueScenarioMark:
        ldx     ppu_queue_write
        lda     ScenarioSlotAddrHi,y
        sta     tmp0+1
        lda     ScenarioSlotAddrLo,y
        sta     tmp0
        ldy     #$00
@LA130:  lda     tmp0
        sta     ppu_queue,x
        inx
        lda     tmp0+1
        sta     ppu_queue,x
        inx
        lda     #$06
        sta     ppu_queue,x
        sta     tmp2+1
        inx
@LA144:  lda     ScenarioMarkTiles,y
        sta     ppu_queue,x
        iny
        inx
        dec     tmp2+1
        bne     @LA144
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        bcc     @LA15B
        inc     tmp0+1
@LA15B:  cpy     #$24
        bne     @LA130
        stx     ppu_queue_write
        ldy     tmp2
        ldx     ram_queue_write
        lda     ScenarioSlotAddrHi,y
        clc
        adc     #$3C
        sta     tmp0+1
        lda     ScenarioSlotAddrLo,y
        sta     tmp0
        ldy     #$00
@LA174:  lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     #$06
        sta     ram_queue,x
        sta     tmp2+1
        inx
@LA188:  lda     ScenarioMarkExram,y
        sta     ram_queue,x
        iny
        inx
        dec     tmp2+1
        bne     @LA188
        lda     tmp0
        clc
        adc     #$20
        sta     tmp0
        bcc     @LA19F
        inc     tmp0+1
@LA19F:  cpy     #$24
        bne     @LA174
        stx     ram_queue_write
        rts

; Nametable address low bytes of the scenario slots
ScenarioSlotAddrLo:
        .byte   $E5,$ED,$F5,$05,$0D,$15
; Nametable address high bytes of the scenario slots (+$3C gives the ExRAM address)
ScenarioSlotAddrHi:
        .byte   $20,$20,$20,$22,$22,$22
; 6x6 tiles drawn over a won scenario's picture
ScenarioMarkTiles:
        .byte   $E0,$E1,$A1,$A1,$E4,$E5,$F0,$F1
        .byte   $F2,$F3,$F4,$F5,$B0,$E6,$E7,$E8
        .byte   $E9,$B2,$B0,$F6,$F7,$F8,$F9,$B2
        .byte   $EA,$EB,$EC,$ED,$EE,$EF,$FA,$FB
        .byte   $C1,$C1,$FE,$FF
; ExRAM colour bytes for ScenarioMarkTiles
ScenarioMarkExram:
        .byte   $0B,$0B,$01,$01,$0B,$0B,$0B,$0B
        .byte   $0B,$0B,$0B,$0B,$01,$0B,$0B,$0B
        .byte   $0B,$01,$01,$0B,$0B,$0B,$0B,$01
        .byte   $0B,$0B,$0B,$0B,$0B,$0B,$0B,$0B
        .byte   $01,$01,$0B,$0B
; State 6: runs MoveScenarioCursor and the blinking cursor; B returns to the title ($0142=2, $0583-1)
StateScenarioSelect:
        jsr     MoveScenarioCursor
        bit     pad1_pressed
        bvc     @LA20C
        lda     #$02
        sta     menu_state
        dec     $0583
        jmp     FadeOut

@LA20C:  jmp     DrawBlinkingCursor

; Moves the scenario cursor ($06D2 column, $06D3 row) with the pad and sets its sprite position; A stores the scenario and goes to the next state
MoveScenarioCursor:
        lda     pad1_repeat
        and     #$0F
        beq     @LA219
        lda     #$40
        sta     sfx2_request
@LA219:  ldx     menu_col
        lda     pad1_repeat
        lsr     a
        bcc     @LA229
        inx
        cpx     $06D4
        bne     @LA229
        ldx     #$00
@LA229:  lsr     a
        bcc     @LA233
        dex
        bpl     @LA233
        ldx     $06D4
        dex
@LA233:  and     #$03
        beq     @LA23F
        lda     menu_row
        eor     #$01
        sta     menu_row
@LA23F:  stx     menu_col
        ldy     menu_row
        lda     ScenarioCursorY,y
        sta     shared_tmp_b
        lda     ScenarioCursorX,x
        ldy     bonus_unlocked
        beq     @LA256
        lda     ScenarioCursorXBonus,x
@LA256:  sta     shared_tmp_a
        lda     pad1_pressed
        bpl     @LA273
        lda     menu_row
        asl     a
        asl     a
        adc     menu_col
        tay
        lda     ScenarioByCursor,y
        sta     scenario
        lda     #$01
        sta     sfx_request
        inc     front_end_state
@LA273:  rts

; Cursor X for the 3 columns of the normal scenario screen
ScenarioCursorX:
        .byte   $4D,$8D,$CD
; Cursor X for the 4 columns of the bonus scenario screen
ScenarioCursorXBonus:
        .byte   $45,$75,$A5,$DD
; Cursor Y for the 2 rows
ScenarioCursorY:
        .byte   $5D,$A5
; Scenario number for row*4 + column
ScenarioByCursor:
        .byte   $00,$01,$02,$06,$03,$04,$05,$07
; State 7: draws the chosen scenario's screen (ScenarioScreenLo/Hi) and starts its text (ScenarioTextLo/Hi), then state 8
StateScenarioInfoInit:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        dec     bankswitch_lock
        jsr     HideAllSprites
        ldx     #$82
        ldy     #$BB
        jsr     UnpackToVram
        ldy     scenario
        lda     ScenarioScreenLo,y
        sta     tmp0
        lda     ScenarioScreenHi,y
        sta     tmp0+1
        jsr     WritePpuStrings
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$11
        sta     bg_palette
        jsr     FadeIn
        ldy     scenario
        lda     ScenarioTextLo,y
        sta     text_ptr
        lda     ScenarioTextHi,y
        sta     text_ptr+1
        ldy     #$00
        sty     text_row
        sty     text_col
        dey
        sty     text_word_pos
        inc     front_end_state
        rts

; State 8: types the text; A loads the scenario city and starts the game, B goes back to state 5
StateScenarioInfo:
        jsr     TypeTwoChars
        bit     pad1_pressed
        bpl     @LA2EC
        lda     #$01
        sta     sfx_request
        jsr     LoadScenarioCity
        inc     $0583
        lda     #$80
        sta     music_request
        rts

@LA2EC:  bvc     @LA2F7
        dec     front_end_state
        dec     front_end_state
        dec     front_end_state
@LA2F7:  rts

; Calls TypeOneChar twice
TypeTwoChars:
        jsr     TypeOneChar
; Queues the next character of the text at $06D6/$06D7 (bytes $80+ insert a word from TextWords, $0A new line, $5B end) at row $06DA, column $06D9
TypeOneChar:
        ldy     text_word_pos
        cpy     #$FF
        beq     @LA30D
        inc     text_word_pos
        lda     TextWords,y
        bpl     @LA347
        sta     text_word_pos
@LA30D:  lda     text_ptr+1
        cmp     #$FF
        beq     @LA36F
        sta     tmp0+1
        lda     text_ptr
        sta     tmp0
        inc     text_ptr
        bne     @LA323
        inc     text_ptr+1
@LA323:  ldy     #$00
        lda     (tmp0),y
        bpl     @LA330
        and     #$7F
        sta     text_word_pos
        bpl     TypeOneChar
@LA330:  cmp     #$0A
        bne     @LA33D
        lda     #$00
        sta     text_col
        inc     text_row
        rts

@LA33D:  cmp     #$5B
        bne     @LA347
        lda     #$FF
        sta     text_ptr+1
        rts

@LA347:  pha
        ldx     ppu_queue_write
        ldy     text_row
        lda     TextRowAddrLo,y
        clc
        adc     text_col
        sta     ppu_queue,x
        inx
        lda     TextRowAddrHi,y
        sta     ppu_queue,x
        inx
        lda     #$01
        sta     ppu_queue,x
        inx
        pla
        sta     ppu_queue,x
        inx
        stx     ppu_queue_write
        inc     text_col
@LA36F:  rts

; Nametable address low bytes of the 17 text rows (from $2104, 32 apart)
TextRowAddrLo:
        .byte   $04,$24,$44,$64,$84,$A4,$C4,$E4
        .byte   $04,$24,$44,$64,$84,$A4,$C4,$E4
        .byte   $04
; Nametable address high bytes of the 17 text rows
TextRowAddrHi:
        .byte   $21,$21,$21,$21,$21,$21,$21,$21
        .byte   $22,$22,$22,$22,$22,$22,$22,$22
        .byte   $23
; Decodes scenario `scenario`'s map from CHR ROM into city_map and copies its name into $05B4
LoadScenarioCity:
        jsr     FadeOut
        jsr     RenderingOff
        dec     bankswitch_lock
        jsr     ClearWram
        lda     #$01
        sta     MMC5_CHR_MODE
        jsr     SoundSuspend
        ldy     scenario
        ldx     MapChrBank,y
        stx     MMC5_CHR_BANK3
        inx
        stx     MMC5_CHR_BANK7
        lda     PPUSTATUS
        lda     MapChrAddrHi,y
        and     #$0F
        sta     PPUADDR
        lda     MapChrAddrLo,y
        sta     PPUADDR
        lda     PPUDATA
        lda     MapPairsLo,y
        sta     tmp2
        lda     MapPairsHi,y
        sta     tmp2+1
        lda     #$00
        sta     tmp4
        lda     #$60
        sta     tmp4+1
        jsr     WramWriteEnable
        jsr     DecodeMapFromChr
        jsr     WramWriteDisable
        lda     #$03
        sta     MMC5_CHR_MODE
        jsr     SoundResume
        ldy     scenario
        ldx     CityNameOffsets,y
        ldy     #$01
@LA3F1:  lda     CityNames,x
        bmi     @LA3FD
        sta     name_strings,y
        inx
        iny
        bne     @LA3F1
@LA3FD:  sty     name_strings
        inc     bankswitch_lock
        lda     chr_bank_copy+3
        sta     MMC5_CHR_BANK3
        jmp     RenderingOn

; Reads the packed map through PPUDATA: $8F n t = n copies of t, $80-$8E = a tile pair from the table at tmp2, else one tile; ends at $7690
DecodeMapFromChr:
        ldy     #$00
        lda     PPUDATA
        sta     tmp6
        and     #$F0
        cmp     #$80
        bne     @LA449
        lda     tmp6
        cmp     #$8F
        bne     @LA42D
        ldx     PPUDATA
        lda     PPUDATA
@LA424:  jsr     PlaceDecodedTile
        dex
        bne     @LA424
        jmp     DecodeMapFromChr

@LA42D:  lda     tmp6
        sec
        sbc     #$80
        asl     a
        tay
        lda     (tmp2),y
        jsr     PlaceDecodedTile
        lda     tmp6
        sec
        sbc     #$80
        asl     a
        tay
        iny
        lda     (tmp2),y
        jsr     PlaceDecodedTile
        jmp     DecodeMapFromChr

@LA449:  lda     tmp6
        jsr     PlaceDecodedTile
        jmp     DecodeMapFromChr

; Stores tile A in the next city_map cell (from tmp4) still holding $90; tiles below $80 also fill a 2x2, 3x3 ($60+) or 4x4 ($64) block
PlaceDecodedTile:
        sta     tmp6+1
@LA453:  ldy     #$00
        lda     (tmp4),y
        cmp     #$90
        beq     @LA46F
        inc     tmp4
        bne     @LA461
        inc     tmp4+1
@LA461:  lda     tmp4
        cmp     #$90
        bne     @LA453
        lda     tmp4+1
        cmp     #$76
        bne     @LA453
        beq     @LA4EC
@LA46F:  lda     tmp6+1
        bmi     @LA4D6
        cmp     #$64
        bne     @LA49E
        ldy     #$03
        lda     #$8E
        sta     (tmp4),y
        ldy     #$4F
        lda     #$8D
        sta     (tmp4),y
        ldy     #$9B
        lda     #$8C
        sta     (tmp4),y
        ldy     #$E4
        lda     #$88
        sta     (tmp4),y
        iny
        lda     #$89
        sta     (tmp4),y
        iny
        lda     #$8A
        sta     (tmp4),y
        iny
        lda     #$8B
        sta     (tmp4),y
@LA49E:  cmp     #$60
        bcc     @LA4BE
        ldy     #$02
        lda     #$87
        sta     (tmp4),y
        ldy     #$4E
        lda     #$86
        sta     (tmp4),y
        ldy     #$98
        lda     #$83
        sta     (tmp4),y
        iny
        lda     #$84
        sta     (tmp4),y
        iny
        lda     #$85
        sta     (tmp4),y
@LA4BE:  ldy     #$00
        lda     tmp6+1
        sta     (tmp4),y
        iny
        lda     #$82
        sta     (tmp4),y
        lda     #$80
        ldy     #$4C
        sta     (tmp4),y
        iny
        lda     #$81
        sta     (tmp4),y
        bne     @LA4DA
@LA4D6:  ldy     #$00
        sta     (tmp4),y
@LA4DA:  inc     tmp4
        bne     @LA4E0
        inc     tmp4+1
@LA4E0:  lda     tmp4
        cmp     #$90
        bne     @LA4EE
        lda     tmp4+1
        cmp     #$76
        bne     @LA4EE
@LA4EC:  pla
        pla
@LA4EE:  lda     tmp6+1
        rts

; inc tmp0 / bne / inc tmp0+1 / rts; nothing calls it
UnusedIncTmp0:
        inc     tmp0
        bne     @LA4F7
        inc     tmp0+1
@LA4F7:  rts

; State 1: draws the name-entry screen with the on-screen keyboard and the first name, then state 2
StateNameEntryInit:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        lda     #$08
        sta     MMC5_NT_MAPPING
        sta     $0100
        ldy     #$80
        sty     $012D
        sty     ppuctrl_shadow
        ldy     #$01
        sty     display_mode
        sty     main_thread_busy
        iny
        sty     menu_screen
        dec     bankswitch_lock
        jsr     HideAllSprites
        ldx     #$81
        ldy     #$B6
        farcall UnpackToVram, $00, $FA
        lda     #$00
        sta     $06DE
        lda     #$02
        sta     MMC5_EXRAM_MODE
        ldx     #$53
        ldy     #$AD
        jsr     UnpackToPpuQueue
        ldx     #$BF
        ldy     #$AD
        jsr     UnpackToRamQueue
        jsr     QueueNameText
        jsr     QueueNameColours
@LA549:  jsr     FlushPpuQueue
        jsr     FlushRamQueue
        jsr     FrontEndQueuesBusy
        bne     @LA549
        lda     #$01
        sta     MMC5_EXRAM_MODE
        lda     #$2C
        sta     MMC5_CHR_BANK2
        lda     #$2D
        sta     MMC5_CHR_BANK3
        inc     bankswitch_lock
        jsr     RenderingOn
        lda     #$CD
        sta     shared_tmp_a
        lda     #$A6
        sta     shared_tmp_b
        lda     #$00
        sta     menu_cursor_shown
        sta     menu_cursor_timer
        inc     front_end_state
        lda     #$09
        sta     bg_palette
        lda     #$07
        sta     sprite_palette
        jmp     FadeIn

; State 2: keyboard cursor, key presses and name editing; B goes to NameEntryBack
StateNameEntry:
        jsr     MoveKeyboardCursor
        jsr     DrawBlinkingCursor
        jsr     PressKeyboardKey
        jsr     DrawKeyPress
        jsr     ApplyKeyToName
        jsr     QueueNameText
        jsr     QueueNameColours
        jsr     HideUnusedSprites
        bit     pad1_pressed
        bvc     @LA5A9
        jsr     NameEntryBack
@LA5A9:  rts

; END key: moves from the first name ($05B4) to the second ($05BF), or from the second to state $0D
NameEntryDone:
        lda     $06DE
        bne     @LA5C9
        inc     $06DE
        jsr     ResetUpdateQueues
        jsr     ClearNameBox
        ldx     #$2B
        ldy     #$AE
        jsr     UnpackToPpuQueue
        ldx     #$97
        ldy     #$AE
        jsr     UnpackToRamQueue
        jmp     FrontEndWaitQueues

@LA5C9:  lda     #$0D
        sta     front_end_state
        rts

; B: moves from the second name back to the first, or from the first to state 0
NameEntryBack:
        lda     $06DE
        beq     @LA5EE
        dec     $06DE
        jsr     ResetUpdateQueues
        jsr     ClearNameBox
        ldx     #$53
        ldy     #$AD
        jsr     UnpackToPpuQueue
        ldx     #$BF
        ldy     #$AD
        jsr     UnpackToRamQueue
        jmp     FrontEndWaitQueues

@LA5EE:  lda     #$00
        sta     front_end_state
        rts

; Queues blank tiles ($DD) and colours over the name box, then waits for the queues to empty
ClearNameBox:
        ldx     #$FD
        ldy     #$AC
        jsr     UnpackToPpuQueue
        ldx     #$28
        ldy     #$AD
        jsr     UnpackToRamQueue
; Waits for NMIs until both the PPU and RAM queues are empty
FrontEndWaitQueues:
        jsr     WaitForNmi
        jsr     FrontEndQueuesBusy
        bne     FrontEndWaitQueues
LA60A:  rts

; Draws metasprite 0 at $06CC/$06CE, blinking on $06D1/$06D0; stays on once any pad 1 button is pressed
DrawBlinkingCursor:
        lda     pad1_pressed
        beq     @LA614
        lda     #$FF
        sta     menu_cursor_shown
@LA614:  lda     menu_cursor_shown
        bmi     @LA632
        lda     menu_cursor_timer
        bne     @LA62F
        ldy     #$08
        lda     menu_cursor_shown
        eor     #$01
        sta     menu_cursor_shown
        beq     @LA62C
        ldy     #$10
@LA62C:  sty     menu_cursor_timer
@LA62F:  dec     menu_cursor_timer
@LA632:  lda     #$00
        sta     sprite_id
        sta     oam_used
        lda     menu_cursor_shown
        beq     @LA64A
        lda     shared_tmp_a
        sta     sprite_x
        lda     shared_tmp_b
        sta     sprite_y
        jmp     DrawMetaspriteFlip

@LA64A:  jmp     HideUnusedSprites

; While $06DF counts down, draws the pressed-key sprite (metasprite $A0) at $06E0/$06E1 and swaps the images of the wide keys
DrawKeyPress:
        lda     $06DF
        beq     LA60A
        dec     $06DF
        ldy     $06E2
        cpy     #$21
        bcs     @LA69A
        cpy     #$08
        beq     @LA69A
        cmp     #$10
        bne     @LA688
        cpy     #$20
        bne     @LA676
        ldx     #$5D
        ldy     #$AC
        jsr     UnpackToPpuQueue
        ldx     #$6A
        ldy     #$AC
        jmp     UnpackToRamQueue

@LA676:  cpy     #$0C
        bne     @LA6DB
        ldx     #$45
        ldy     #$AC
        jsr     UnpackToPpuQueue
        ldx     #$51
        ldy     #$AC
        jmp     UnpackToRamQueue

@LA688:  cmp     #$01
        bne     @LA6DB
        ldx     #$A5
        ldy     #$AC
        jsr     UnpackToPpuQueue
        ldx     #$D1
        ldy     #$AC
        jmp     UnpackToRamQueue

@LA69A:  cmp     #$10
        bne     @LA6AC
        ldx     #$A5
        ldy     #$AC
        jsr     UnpackToPpuQueue
        ldx     #$D1
        ldy     #$AC
        jsr     UnpackToRamQueue
@LA6AC:  lda     #$A0
        sta     sprite_id
        lda     $06E0
        sta     sprite_x
        lda     $06E1
        sta     sprite_y
        jsr     DrawMetaspriteFlip
        ldx     #$FD
        lda     $06E2
        cmp     #$08
        beq     @LA6C9
        ora     #$80
        tax
@LA6C9:  stx     oam_buffer+25
        lda     $06E2
        sec
        sbc     #$30
        cmp     #$0A
        bcs     @LA6DB
        lda     #$02
        sta     oam_buffer+26
@LA6DB:  rts

; Moves the keyboard cursor ($06D2 column 0-11, $06D3 row 0-3, skipping the halves of wide keys) and sets its sprite position
MoveKeyboardCursor:
        lda     pad1_repeat
        and     #$0F
        beq     @LA6E6
        lda     #$40
        sta     sfx2_request
@LA6E6:  ldx     menu_col
        ldy     menu_row
        lda     pad1_repeat
        lsr     a
        bcc     @LA706
        inx
        cpx     #$0A
        bne     @LA700
        cpy     #$00
        beq     @LA700
        cpy     #$02
        bne     @LA6FF
        inx
@LA6FF:  inx
@LA700:  cpx     #$0C
        bne     @LA706
        ldx     #$00
@LA706:  lsr     a
        bcc     @LA71C
        dex
        bpl     @LA713
        ldx     #$0B
        cpy     #$02
        bne     @LA713
        dex
@LA713:  cpx     #$0A
        bne     @LA71C
        cpy     #$00
        beq     @LA71C
        dex
@LA71C:  lsr     a
        bcc     @LA732
        iny
        cpx     #$0A
        bcc     @LA72C
        bne     @LA727
        inx
@LA727:  cpy     #$02
        bne     @LA72C
        iny
@LA72C:  cpy     #$04
        bne     @LA732
        ldy     #$00
@LA732:  lsr     a
        bcc     @LA746
        dey
        bpl     @LA73A
        ldy     #$03
@LA73A:  cpx     #$0A
        bcc     @LA746
        bne     @LA741
        inx
@LA741:  cpy     #$02
        bne     @LA746
        dey
@LA746:  stx     menu_col
        sty     menu_row
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$25
        sta     shared_tmp_a
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$8D
        sta     shared_tmp_b
        rts

; A: reads the key under the cursor from KeyboardText into $06DD; $FF (END) runs NameEntryDone
PressKeyboardKey:
        lda     pad1_pressed
        bpl     @LA7BD
        lda     menu_row
        asl     a
        adc     menu_row
        asl     a
        asl     a
        adc     menu_col
        tay
        lda     KeyboardText,y
        sta     $06DD
        sta     $06E2
        bpl     @LA7A1
        ldy     #$00
        sty     $06DD
        iny
        sty     $06E2
        sty     sfx_request
        lda     #$08
        sta     $06DF
        ldx     #$77
        ldy     #$AC
        jsr     UnpackToPpuQueue
        ldx     #$8E
        ldy     #$AC
        jsr     UnpackToRamQueue
        jsr     FrontEndWaitQueues
        jmp     NameEntryDone

@LA7A1:  lda     shared_tmp_a
        sec
        sbc     #$04
        sta     $06E0
        lda     shared_tmp_b
        sec
        sbc     #$04
        sta     $06E1
        lda     #$10
        sta     $06DF
        lda     #$01
        sta     sfx_request
        rts

@LA7BD:  lda     #$00
        sta     $06DD
        rts

; Characters for the on-screen keyboard: digits, then QWERTY rows
KeyboardText:
        .byte   $31,$32,$33,$34,$35,$36,$37,$38
        .byte   $39,$30,$08,$0C,$51,$57,$45,$52
        .byte   $54,$59,$55,$49,$4F,$50,$00,$20
        .byte   $41,$53,$44,$46,$47,$48,$4A,$4B
        .byte   $4C,$3A,$00,$00,$5A,$58,$43,$56
        .byte   $42,$4E,$4D,$2C,$2E,$2D,$00,$FF
; Applies key $06DD to the current name: $08 deletes, $0C clears, other keys append up to 10 characters
ApplyKeyToName:
        lda     $06DD
        beq     @LA842
        ldx     $06DE
        lda     NameBufferLo,x
        sta     tmp0
        lda     #$05
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        sta     tmp2
        lda     $06DD
        cmp     #$08
        bne     @LA821
        ldy     tmp2
        dey
        beq     @LA842
        lda     #$7C
        sta     (tmp0),y
        tya
        ldy     #$00
        sta     (tmp0),y
        beq     @LA842
@LA821:  cmp     #$0C
        bne     @LA834
        lda     #$7C
        ldy     #$0A
@LA829:  sta     (tmp0),y
        dey
        bne     @LA829
        lda     #$01
        sta     (tmp0),y
        bne     @LA842
@LA834:  ldy     tmp2
        cpy     #$0B
        beq     @LA842
        sta     (tmp0),y
        iny
        tya
        ldy     #$00
        sta     (tmp0),y
@LA842:  rts

; Queues the current name's 10 characters to the nametable
QueueNameText:
        ldx     $06DE
        lda     NameBufferLo,x
        sta     tmp0
        lda     #$05
        sta     tmp0+1
        ldx     ppu_queue_write
        ldy     $06DE
        lda     NameTextAddrLo,y
        sta     ppu_queue,x
        inx
        lda     NameTextAddrHi,y
        sta     ppu_queue,x
        inx
        lda     #$0A
        sta     ppu_queue,x
        inx
        ldy     #$01
@LA86A:  lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        cpy     #$0B
        bne     @LA86A
        stx     ppu_queue_write
        rts

; Queues ExRAM colours for the current name ($8B for blank $7C, $0B otherwise)
QueueNameColours:
        ldx     $06DE
        lda     NameBufferLo,x
        sta     tmp0
        lda     #$05
        sta     tmp0+1
        ldx     ram_queue_write
        ldy     $06DE
        lda     NameTextAddrLo,y
        sta     ram_queue,x
        inx
        lda     NameTextAddrHi,y
        clc
        adc     #$3C
        sta     ram_queue,x
        inx
        lda     #$0A
        sta     ram_queue,x
        inx
        ldy     #$01
@LA8A2:  stx     tmp2+1
        ldx     #$8B
        lda     (tmp0),y
        cmp     #$7C
        beq     @LA8AE
        ldx     #$0B
@LA8AE:  txa
        ldx     tmp2+1
        sta     ram_queue,x
        inx
        iny
        cpy     #$0B
        bne     @LA8A2
        stx     ram_queue_write
        rts

; Low bytes of the two name buffers in page $05 ($05B4, $05BF)
NameBufferLo:
        .byte   $B4,$BF
; Nametable address low byte for each name
NameTextAddrLo:
        .byte   $0B,$0B
; Nametable address high byte for each name
NameTextAddrHi:
        .byte   $21,$21
; State $0D: draws the difficulty screen, then state $0E
StateDifficultyInit:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        dec     bankswitch_lock
        ldx     #$48
        ldy     #$BE
        jsr     UnpackToVram
        jsr     DrawDifficultyChoice
        lda     #$00
        sta     menu_cursor_shown
        sta     menu_cursor_timer
        inc     bankswitch_lock
        jsr     RenderingOn
        inc     front_end_state
        jmp     FadeIn

; State $0E: A fills empty names with 'SIMCITY' and starts the game; B goes back to state 1
StateDifficulty:
        jsr     MoveDifficultyCursor
        jsr     DrawBlinkingCursor
        bit     pad1_pressed
        bpl     @LA93D
        lda     #$01
        sta     sfx_request
        lda     name_strings
        cmp     #$01
        bne     @LA916
        ldy     #$08
        ldx     CityNameOffsets,y
        ldy     #$01
@LA907:  lda     CityNames,x
        bmi     @LA913
        sta     name_strings,y
        inx
        iny
        bne     @LA907
@LA913:  sty     name_strings
@LA916:  lda     name_strings+11
        cmp     #$01
        bne     @LA933
        ldy     #$08
        ldx     CityNameOffsets,y
        ldy     #$01
@LA924:  lda     CityNames,x
        bmi     @LA930
        sta     name_strings+11,y
        inx
        iny
        bne     @LA924
@LA930:  sty     name_strings+11
@LA933:  inc     $0583
        lda     #$80
        sta     music_request
        jmp     FadeOut

@LA93D:  bvc     @LA944
        lda     #$01
        sta     front_end_state
@LA944:  rts

; Up/Down changes difficulty $05FE (0-2) and redraws
MoveDifficultyCursor:
        lda     pad1_pressed
        and     #$0C
        beq     @LA96C
        ldy     difficulty
        cmp     #$04
        bne     @LA95D
        cpy     #$02
        beq     @LA96C
        lda     #$01
        sta     sfx_request
        iny
        bne     @LA966
@LA95D:  cpy     #$00
        beq     @LA96C
        lda     #$01
        sta     sfx_request
        dey
@LA966:  sty     difficulty
        jsr     DrawDifficultyChoice
@LA96C:  rts

; Queues ExRAM colours that highlight the chosen difficulty row and moves the cursor to it
DrawDifficultyChoice:
        ldx     ram_queue_write
        ldy     #$02
@LA971:  lda     DifficultyRowAddrLo,y
        sta     ram_queue,x
        inx
        lda     DifficultyRowAddrHi,y
        sta     ram_queue,x
        inx
        lda     DifficultyRowLen,y
        sta     ram_queue,x
        sta     tmp2
        inx
        lda     #$8B
        cpy     difficulty
        bne     @LA991
        lda     #$4B
@LA991:  sta     ram_queue,x
        inx
        dec     tmp2
        bne     @LA991
        dey
        bpl     @LA971
        stx     ram_queue_write
        ldy     difficulty
        lda     DifficultyCursorY,y
        sta     shared_tmp_b
        lda     #$50
        sta     shared_tmp_a
        jsr     DrawBlinkingCursor
        rts

; ExRAM address low bytes of the 3 difficulty rows
DifficultyRowAddrLo:
        .byte   $A6,$E6,$26
; ExRAM address high bytes of the 3 difficulty rows
DifficultyRowAddrHi:
        .byte   $5D,$5D,$5E
; Length in bytes of each difficulty row
DifficultyRowLen:
        .byte   $04,$06,$04
; Cursor Y for each difficulty row
DifficultyCursorY:
        .byte   $6E,$7E,$8E
; State 3: goes straight to state 4
StateLoadCity:
        inc     front_end_state
        rts

; State 4: leaves the front end ($0583+1) and fades out
StateStartGame:
        inc     $0583
        lda     #$80
        sta     music_request
        jmp     FadeOut

; State 0: runs bank $09's menu (screen 7 in $0117) through $A000; if $0142 is then set goes back to the title, else state 1
StateNewCity:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        lda     #$24
        sta     MMC5_NT_MAPPING
        sta     $0100
        lda     #$07
        sta     menu_screen
        lda     #$00
        sta     menu_flags
        farcall RunMenuScreen, $00, $F9
        lda     menu_state
        beq     @LA9F4
        dec     $0583
        jsr     FadeOut
@LA9F4:  inc     front_end_state
        rts

; X/Y = data pointer: copies a run-length packed stream (n + n bytes, or $80+n + byte; 0 ends) into ppu_queue
UnpackToPpuQueue:
        sty     tmp0+1
        stx     tmp0
        ldy     #$00
        ldx     ppu_queue_write
@LAA00:  lda     (tmp0),y
        beq     @LAA28
        bmi     @LAA16
        iny
        sta     tmp2
@LAA09:  lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp2
        bne     @LAA09
        beq     @LAA00
@LAA16:  iny
        and     #$7F
        sta     tmp2
        lda     (tmp0),y
@LAA1D:  sta     ppu_queue,x
        inx
        dec     tmp2
        bne     @LAA1D
        iny
        bne     @LAA00
@LAA28:  sta     ppu_queue,x
        stx     ppu_queue_write
        rts

; Same as UnpackToPpuQueue, into ram_queue
UnpackToRamQueue:
        sty     tmp0+1
        stx     tmp0
        ldy     #$00
        ldx     ram_queue_write
@LAA36:  lda     (tmp0),y
        beq     @LAA5E
        bmi     @LAA4C
        iny
        sta     tmp2
@LAA3F:  lda     (tmp0),y
        sta     ram_queue,x
        inx
        iny
        dec     tmp2
        bne     @LAA3F
        beq     @LAA36
@LAA4C:  iny
        and     #$7F
        sta     tmp2
        lda     (tmp0),y
@LAA53:  sta     ram_queue,x
        inx
        dec     tmp2
        bne     @LAA53
        iny
        bne     @LAA36
@LAA5E:  sta     ram_queue,x
        stx     ram_queue_write
        rts

; Returns Z clear while the PPU or RAM queue still has unread data (like bank $0C QueuesBusy, but the result is in Z, not carry)
FrontEndQueuesBusy:
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     @LAA6E
        lda     ram_queue_read
        cmp     ram_queue_write
@LAA6E:  rts

; State 9: draws the practice text screen and starts page 1 or 2 by $06D5, then state $0A
StatePracticeInit:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        ldy     #$80
        sty     $012D
        sty     ppuctrl_shadow
        ldy     #$01
        sty     display_mode
        iny
        sty     menu_screen
        dec     bankswitch_lock
        jsr     HideAllSprites
        lda     #$08
        sta     MMC5_NT_MAPPING
        ldx     #$82
        ldy     #$BB
        jsr     UnpackToVram
        lda     #$0E
        sta     tmp0
        lda     #$B1
        sta     tmp0+1
        jsr     WritePpuStrings
        ldy     #$96
        ldx     #$B9
        lda     $06D5
        beq     @LAAB0
        ldy     #$DB
        ldx     #$BA
@LAAB0:  sty     text_ptr
        stx     text_ptr+1
        ldy     #$00
        sty     text_row
        sty     text_col
        dey
        sty     text_word_pos
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$08
        sta     bg_palette
        inc     front_end_state
        jmp     FadeIn

; State $0A: types the text; A on page 1 goes to page 2, on page 2 loads map 8 and starts the game; B returns to the title
StatePractice:
        jsr     TypeTwoChars
        bit     pad1_pressed
        bvc     @LAAE4
        lda     #$02
        sta     menu_state
        dec     $0583
        jmp     FadeOut

@LAAE4:  bpl     @LAB0D
        lda     #$01
        sta     sfx_request
        lda     $06D5
        bne     @LAAF6
        inc     $06D5
        dec     front_end_state
        rts

@LAAF6:  lda     #$08
        sta     scenario
        jsr     LoadScenarioCity
        lda     #$00
        sta     scenario
        inc     $0583
        lda     #$80
        sta     music_request
        jsr     FadeOut
@LAB0D:  rts

; State $0B: scenario over; if won sets the scenario's bit in $05EB and saves it, else shows the impeachment heading; starts the won/lost text
StateResultInit:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        ldy     #$80
        sty     $012D
        sty     ppuctrl_shadow
        ldy     #$01
        sty     display_mode
        iny
        sty     menu_screen
        dec     bankswitch_lock
        lda     #$08
        sta     MMC5_NT_MAPPING
        jsr     HideAllSprites
        ldx     #$82
        ldy     #$BB
        jsr     UnpackToVram
        lda     scenario_result
        cmp     #$01
        beq     @LAB49
        lda     #$E3
        sta     tmp0
        lda     #$B0
        sta     tmp0+1
        jsr     WritePpuStrings
@LAB49:  lda     scenario_result
        cmp     #$01
        bne     @LAB6C
        jsr     WramWriteEnable
        ldy     scenario
        lda     scenarios_won
        ora     ScenarioWonBits,y
        sta     scenarios_won
        sta     $9FA6
        farcall StoreSaveChecksum, $00, $F3
        jsr     WramWriteDisable
@LAB6C:  ldy     scenario_result
        dey
        lda     ResultTextLo,y
        sta     text_ptr
        lda     ResultTextHi,y
        sta     text_ptr+1
        ldy     #$00
        sty     text_row
        sty     text_col
        dey
        sty     text_word_pos
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$10
        sta     bg_palette
        inc     front_end_state
        jmp     FadeIn

; $01, $02 ... $80: the $05EB bit for each scenario
ScenarioWonBits:
        .byte   $01,$02,$04,$08,$10,$20,$40,$80
; State $0C: types the text; A or B goes to state 5, or to $0F when all six scenarios are won and $05EC is clear
StateResult:
        jsr     TypeTwoChars
        lda     pad1_pressed
        and     #$C0
        beq     @LABC1
        lda     #$00
        sta     scenario_result
        ldx     #$05
        lda     bonus_unlocked
        bne     @LABBE
        lda     scenarios_won
        cmp     #$3F
        bne     @LABBE
        ldx     #$0F
@LABBE:  stx     front_end_state
@LABC1:  rts

; State $0F: shows the all-scenarios-cleared text, sets $05EC and saves it, then state $10
StateBonusInit:
        jsr     ResetUpdateQueues
        jsr     FadeOut
        jsr     RenderingOff
        ldy     #$80
        sty     $012D
        sty     ppuctrl_shadow
        ldy     #$01
        sty     display_mode
        iny
        sty     menu_screen
        dec     bankswitch_lock
        lda     #$08
        sta     MMC5_NT_MAPPING
        jsr     HideAllSprites
        ldx     #$82
        ldy     #$BB
        jsr     UnpackToVram
        lda     #$45
        sta     tmp0
        lda     #$B1
        sta     tmp0+1
        jsr     WritePpuStrings
        lda     #$26
        sta     text_ptr
        lda     #$BB
        sta     text_ptr+1
        ldy     #$00
        sty     text_row
        sty     text_col
        dey
        sty     text_word_pos
        jsr     WramWriteEnable
        lda     #$01
        sta     bonus_unlocked
        sta     $9FA7
        farcall StoreSaveChecksum, $00, $F3
        jsr     WramWriteDisable
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$08
        sta     bg_palette
        inc     front_end_state
        jmp     FadeIn

; State $10: types the text; A or B goes to state 5
StateBonus:
        jsr     TypeTwoChars
        lda     pad1_pressed
        and     #$C0
        beq     @LAC44
        lda     #$00
        sta     scenario_result
        lda     #$05
        sta     front_end_state
@LAC44:  rts

        .byte   $0A,$1A,$22,$02,$C0,$C0,$3A,$22
        .byte   $02,$C4,$DA,$00,$0A,$1A,$5E,$02
        .byte   $0A,$0A,$3A,$5E,$02,$0A,$0A,$00
        .byte   $0B,$58,$22,$04,$C2,$C3,$C2,$C2
        .byte   $78,$22,$01,$C1,$00,$0B,$58,$5E
        .byte   $04,$0A,$0A,$0A,$0A,$78,$5E,$01
        .byte   $0A,$00,$15,$B8,$22,$04,$C0,$C0
        .byte   $C0,$C0,$D8,$22,$04,$B0,$B1,$B2
        .byte   $B3,$F8,$22,$04,$C0,$C1,$C2,$C3
        .byte   $00,$15,$B8,$5E,$04,$0A,$0A,$0A
        .byte   $0A,$D8,$5E,$04,$C8,$C8,$C8,$C8
        .byte   $F8,$5E,$04,$C8,$C8,$C8,$C8,$00
        .byte   $2A,$1A,$22,$02,$C1,$C1,$3A,$22
        .byte   $02,$43,$4C,$58,$22,$04,$2A,$4E
        .byte   $2A,$2A,$78,$22,$01,$DD,$B8,$22
        .byte   $04,$C1,$C1,$C1,$C1,$D8,$22,$04
        .byte   $A1,$A2,$A3,$A4,$F8,$22,$04,$B1
        .byte   $B2,$B3,$B4,$00,$2A,$1A,$5E,$02
        .byte   $06,$06,$3A,$5E,$02,$8B,$8B,$58
        .byte   $5E,$04,$07,$07,$07,$07,$78,$5E
        .byte   $01,$89,$B8,$5E,$04,$06,$06,$06
        .byte   $06,$D8,$5E,$04,$CA,$CA,$CA,$CA
        .byte   $F8,$5E,$04,$CA,$CA,$CA,$CA,$00
        .byte   $03,$42,$21,$1C,$9C,$DD,$03,$22
        .byte   $21,$1C,$9C,$DD,$03,$02,$21,$1C
        .byte   $9C,$DD,$03,$E2,$20,$1C,$9C,$DD
        .byte   $03,$C2,$20,$1C,$9C,$DD,$03,$A2
        .byte   $20,$1C,$9C,$DD,$03,$82,$20,$1C
        .byte   $9C,$DD,$00,$03,$42,$5D,$1C,$9C
        .byte   $86,$03,$22,$5D,$1C,$9C,$86,$03
        .byte   $02,$5D,$1C,$9C,$86,$03,$E2,$5C
        .byte   $1C,$9C,$86,$03,$C2,$5C,$1C,$9C
        .byte   $86,$03,$A2,$5C,$1C,$9C,$86,$03
        .byte   $82,$5C,$1C,$9C,$86,$00,$04,$83
        .byte   $20,$1A,$A5,$98,$A6,$43,$A7,$A3
        .byte   $20,$1A,$B5,$DF,$86,$8C,$8C,$C5
        .byte   $AB,$DF,$88,$8D,$C5,$AD,$DF,$8A
        .byte   $C2,$AB,$7B,$79,$C4,$DF,$AE,$AC
        .byte   $C6,$87,$DF,$B7,$C3,$20,$1A,$B5
        .byte   $DF,$96,$9C,$89,$D5,$BB,$DF,$98
        .byte   $9D,$D5,$BD,$DF,$9A,$D2,$BB,$8B
        .byte   $DF,$D4,$DF,$BE,$BC,$D6,$97,$DF
        .byte   $B7,$E3,$20,$1A,$B5,$F9,$F9,$F9
        .byte   $99,$8B,$F9,$01,$7A,$88,$F9,$05
        .byte   $B7,$03,$21,$1A,$B5,$98,$DC,$05
        .byte   $B7,$23,$21,$1A,$B5,$98,$DC,$05
        .byte   $B7,$43,$21,$1A,$C5,$98,$C6,$01
        .byte   $C7,$00,$03,$83,$5C,$1A,$9A,$CA
        .byte   $42,$A3,$5C,$1A,$CA,$01,$01,$01
        .byte   $01,$00,$00,$01,$01,$01,$00,$00
        .byte   $01,$01,$00,$00,$01,$01,$00,$01
        .byte   $00,$00,$00,$01,$01,$CA,$C3,$5C
        .byte   $1A,$CA,$01,$01,$01,$01,$00,$00
        .byte   $01,$01,$01,$00,$00,$01,$01,$00
        .byte   $00,$01,$01,$00,$01,$00,$00,$00
        .byte   $01,$01,$CA,$E3,$5C,$1A,$CA,$80
        .byte   $80,$80,$01,$8B,$80,$0E,$01,$80
        .byte   $80,$80,$80,$80,$80,$80,$80,$CA
        .byte   $03,$5D,$1A,$CA,$98,$06,$05,$CA
        .byte   $23,$5D,$1A,$CA,$98,$06,$04,$CA
        .byte   $43,$5D,$1A,$9A,$CA,$00,$04,$82
        .byte   $20,$1C,$A5,$9A,$A6,$47,$A7,$A2
        .byte   $20,$1C,$B5,$DF,$86,$8C,$8C,$C5
        .byte   $AB,$DF,$88,$8D,$C5,$AD,$DF,$A6
        .byte   $AC,$C7,$8D,$AD,$C2,$AB,$AF,$76
        .byte   $77,$8D,$AD,$C8,$DF,$B7,$C2,$20
        .byte   $1C,$B5,$DF,$96,$9C,$89,$D5,$BB
        .byte   $DF,$98,$9D,$D5,$BD,$DF,$B6,$BC
        .byte   $D7,$9D,$BD,$D2,$BB,$BF,$A7,$78
        .byte   $9D,$BD,$D8,$DF,$B7,$E2,$20,$1C
        .byte   $B5,$F9,$F9,$F9,$99,$96,$F9,$05
        .byte   $B7,$02,$21,$1C,$B5,$9A,$DC,$05
        .byte   $B7,$22,$21,$1C,$B5,$9A,$DC,$05
        .byte   $B7,$42,$21,$1C,$C5,$9A,$C6,$01
        .byte   $C7,$00,$03,$82,$5C,$1C,$9C,$CA
        .byte   $46,$A2,$5C,$1C,$CA,$01,$01,$01
        .byte   $01,$00,$00,$01,$01,$01,$00,$00
        .byte   $01,$01,$00,$00,$01,$00,$00,$00
        .byte   $00,$01,$01,$01,$00,$00,$01,$CA
        .byte   $C2,$5C,$1C,$CA,$01,$01,$01,$01
        .byte   $00,$00,$01,$01,$01,$00,$00,$01
        .byte   $01,$00,$00,$01,$00,$00,$00,$00
        .byte   $01,$01,$01,$00,$00,$01,$CA,$E2
        .byte   $5C,$1C,$CA,$80,$80,$80,$01,$96
        .byte   $80,$05,$CA,$02,$5D,$1C,$CA,$9A
        .byte   $06,$05,$CA,$22,$5D,$1C,$CA,$9A
        .byte   $06,$04,$CA,$42,$5D,$1C,$9C,$CA
        .byte   $00
; Offset in CityNames of each scenario's city name, plus 8 for the default
CityNameOffsets:
        .byte   $00,$06,$0B,$13,$19,$20,$24,$2E
        .byte   $36
; $FF-terminated ASCII city names: CISCO, BERN, DETROIT, TOKYO, BOSTON, RIO, LAS VEGAS, FREEDOM, SIMCITY
CityNames:
        .byte   $43,$49,$53,$43,$4F,$FF,$42,$45
        .byte   $52,$4E,$FF,$44,$45,$54,$52,$4F
        .byte   $49,$54,$FF,$54,$4F,$4B,$59,$4F
        .byte   $FF,$42,$4F,$53,$54,$4F,$4E,$FF
        .byte   $52,$49,$4F,$FF,$4C,$41,$53,$20
        .byte   $56,$45,$47,$41,$53,$FF,$46,$52
        .byte   $45,$45,$44,$4F,$4D,$FF,$53,$49
        .byte   $4D,$43,$49,$54,$59,$FF
; WritePpuStrings data for each scenario's information screen, low bytes
ScenarioScreenLo:
        .byte   $CF,$02,$33,$5A,$81,$A8,$69,$9C
; Same, high bytes
ScenarioScreenHi:
        .byte   $AF,$B0,$B0,$B0,$B0,$B0,$AF,$AF
; Typed text for each scenario, low bytes
ScenarioTextLo:
        .byte   $9D,$6A,$54,$55,$19,$F5,$9B,$9C
; Typed text for each scenario, high bytes
ScenarioTextHi:
        .byte   $B2,$B3,$B4,$B5,$B6,$B6,$B2,$B2
; Typed text for a won and a lost scenario, low bytes
ResultTextLo:
        .byte   $D8,$92
; Typed text for a won and a lost scenario, high bytes
ResultTextHi:
        .byte   $B7,$B8,$20,$85,$16,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$20,$A5,$16,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$20,$85,$16
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$20,$A5
        .byte   $16,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $20,$85,$16,$13,$21,$2E,$00,$06
        .byte   $32,$21,$2E,$23,$29,$33,$23,$2F
        .byte   $00,$03,$01,$00,$00,$1C,$3F,$1B
        .byte   $3C,$20,$A5,$16,$53,$61,$6E,$00
        .byte   $46,$72,$61,$6E,$63,$69,$73,$63
        .byte   $6F,$00,$43,$41,$BC,$00,$5C,$7F
        .byte   $7C,$7C,$00,$20,$86,$15,$02,$25
        .byte   $32,$2E,$9B,$13,$37,$29,$34,$3A
        .byte   $25,$32,$2C,$21,$2E,$24,$00,$1C
        .byte   $3F,$3C,$3B,$20,$A6,$15,$42,$65
        .byte   $72,$6E,$BB,$53,$77,$69,$74,$7A
        .byte   $65,$72,$6C,$61,$6E,$64,$00,$5C
        .byte   $7F,$7C,$7B,$00,$20,$88,$10,$04
        .byte   $25,$34,$32,$2F,$29,$34,$9B,$0D
        .byte   $09,$9C,$1C,$3F,$3D,$1D,$00,$20
        .byte   $A8,$10,$44,$65,$74,$72,$6F,$69
        .byte   $74,$BB,$6D,$49,$BC,$5C,$7F,$7D
        .byte   $5D,$00,$00,$20,$88,$10,$14,$2F
        .byte   $2B,$39,$2F,$00,$0A,$21,$30,$21
        .byte   $2E,$00,$1C,$3F,$3C,$1C,$20,$A8
        .byte   $10,$54,$6F,$6B,$79,$6F,$BB,$4A
        .byte   $61,$70,$61,$6E,$00,$5C,$7F,$7C
        .byte   $5C,$00,$20,$88,$10,$02,$2F,$23
        .byte   $34,$2F,$2E,$9B,$0D,$01,$00,$00
        .byte   $1D,$1B,$1C,$1B,$00,$20,$A8,$10
        .byte   $42,$6F,$73,$74,$6F,$6E,$BB,$6D
        .byte   $41,$BC,$00,$5D,$5B,$5C,$5B,$00
        .byte   $00,$20,$83,$1A,$12,$29,$2F,$00
        .byte   $24,$25,$00,$0A,$21,$2E,$25,$29
        .byte   $32,$2F,$9B,$02,$32,$21,$3A,$29
        .byte   $2C,$00,$1D,$1B,$1F,$3D,$20,$A3
        .byte   $1A,$52,$69,$6F,$00,$64,$65,$00
        .byte   $4A,$61,$6E,$65,$69,$72,$6F,$BB
        .byte   $42,$72,$61,$7A,$69,$6C,$00,$5D
        .byte   $5B,$5F,$7D,$00,$20,$87,$12,$09
        .byte   $2D,$30,$25,$21,$23,$28,$2D,$25
        .byte   $2E,$34,$00,$2E,$2F,$34,$29,$23
        .byte   $25,$20,$A7,$12,$49,$6D,$70,$65
        .byte   $61,$63,$68,$6D,$65,$6E,$74,$00
        .byte   $6E,$6F,$74,$69,$63,$65,$00,$20
        .byte   $83,$5A,$DF,$20,$A3,$5A,$DF,$20
        .byte   $C3,$5A,$F9,$20,$8C,$08,$8E,$AD
        .byte   $AC,$C1,$AB,$C2,$C1,$AF,$20,$AC
        .byte   $08,$9E,$BD,$BC,$D1,$BB,$D2,$D1
        .byte   $BF,$24,$83,$5A,$01,$24,$A3,$5A
        .byte   $01,$24,$C3,$5A,$00,$24,$8D,$47
        .byte   $00,$24,$AD,$47,$00,$00,$20,$83
        .byte   $5A,$DF,$20,$A3,$5A,$DF,$20,$C3
        .byte   $5A,$F9,$20,$89,$0E,$8A,$8D,$8C
        .byte   $8F,$AD,$AC,$AB,$C5,$C9,$AC,$AB
        .byte   $C2,$8D,$8C,$20,$A9,$0E,$9A,$9D
        .byte   $9C,$8B,$BD,$BC,$BB,$D5,$D9,$BC
        .byte   $BB,$D2,$9D,$9C,$24,$83,$5A,$01
        .byte   $24,$A3,$5A,$01,$24,$C3,$5A,$00
        .byte   $24,$8D,$48,$00,$24,$AD,$48,$00
        .byte   $00
; CHR bank holding each packed scenario map (0-7, 8 = practice map)
MapChrBank:
        .byte   $1B,$1A,$1C,$1A,$1D,$1D,$1E,$1F
        .byte   $1F
; PPU address low byte of each packed map in that bank
MapChrAddrLo:
        .byte   $A2,$00,$36,$D3,$36,$C2,$12,$9E
        .byte   $E3
; PPU address high byte of each packed map (low nibble used)
MapChrAddrHi:
        .byte   $18,$00,$24,$0D,$31,$3D,$4A,$56
        .byte   $56
; Low bytes of each map's tile-pair table for codes $80-$8E
MapPairsLo:
        .byte   $B5,$D3,$F1,$0F,$2D,$4B,$F1,$B5
        .byte   $2D
; High bytes of each map's tile-pair table
MapPairsHi:
        .byte   $B1,$B1,$B1,$B2,$B2,$B2,$B1,$B1
        .byte   $B2,$90,$90,$90,$92,$92,$90,$91
        .byte   $91,$91,$98,$97,$91,$92,$9D,$99
        .byte   $91,$91,$99,$9D,$90,$9D,$92,$90
        .byte   $9D,$DB,$D1,$95,$91,$93,$91,$9B
        .byte   $91,$91,$9B,$91,$91,$90,$90,$DA
        .byte   $DB,$92,$90,$DE,$DB,$90,$92,$DB
        .byte   $DE,$DD,$DE,$DE,$DF,$9A,$91,$91
        .byte   $99,$D7,$D8,$97,$91,$9B,$91,$91
        .byte   $9B,$91,$91,$BD,$BD,$90,$90,$91
        .byte   $BA,$9D,$92,$BD,$AE,$92,$9D,$90
        .byte   $92,$AE,$BD,$B8,$9C,$B7,$9B,$92
        .byte   $90,$91,$B7,$91,$BA,$9B,$91,$BA
        .byte   $9B,$90,$90,$9C,$BC,$91,$91,$9D
        .byte   $92,$BD,$BD,$DA,$DB,$90,$92,$92
        .byte   $92,$DB,$DC,$D9,$90,$9A,$91,$DB
        .byte   $DE,$90,$90,$CC,$C4,$C4,$CC,$C7
        .byte   $BF,$D1,$D2,$BF,$C7,$BD,$BD,$DD
        .byte   $DE,$DA,$DB,$DE,$DF,$D8,$D9,$DB
        .byte   $DC,$CD,$90,$C9,$BD,$D7,$D8,$DD
        .byte   $DE,$DA,$DB,$91,$91,$92,$90,$92
        .byte   $92,$9A,$91,$DE,$DF,$BA,$91,$B2
        .byte   $92,$9D,$92,$90,$92,$DE,$DB,$B2
        .byte   $B2,$99,$91,$91,$99
; $FF-terminated words a text byte $80+offset inserts: the, to, and, of, have, city, You, years, in, your, you, con
TextWords:
        .byte   $74,$68,$65,$FF,$74,$6F,$FF,$61
        .byte   $6E,$64,$FF,$6F,$66,$FF,$68,$61
        .byte   $76,$65,$FF,$63,$69,$74,$79,$FF
        .byte   $59,$6F,$75,$FF,$79,$65,$61,$72
        .byte   $73,$FF,$69,$6E,$FF,$79,$6F,$75
        .byte   $72,$FF,$79,$6F,$75,$FF,$63,$6F
        .byte   $6E,$FF,$5B,$5B,$20,$44,$61,$6D
        .byte   $61,$67,$65,$20,$66,$72,$6F,$6D
        .byte   $20,$80,$20,$65,$61,$72,$74,$68
        .byte   $2D,$0A,$71,$75,$61,$6B,$65,$20
        .byte   $77,$61,$73,$20,$6D,$A2,$6F,$72
        .byte   $20,$63,$6F,$6D,$70,$61,$72,$65
        .byte   $64,$0A,$84,$20,$74,$68,$61,$74
        .byte   $20,$8B,$20,$80,$20,$65,$6E,$73
        .byte   $75,$A2,$67,$0A,$66,$69,$72,$65
        .byte   $73,$2C,$77,$68,$69,$63,$68,$20
        .byte   $84,$6F,$6B,$20,$64,$61,$79,$73
        .byte   $20,$84,$0A,$AE,$74,$72,$6F,$6C
        .byte   $2E,$31,$35,$30,$30,$70,$65,$6F
        .byte   $70,$6C,$65,$20,$64,$69,$65,$64
        .byte   $2E,$0A,$20,$43,$6F,$6E,$74,$72
        .byte   $6F,$6C,$6C,$A2,$67,$20,$80,$20
        .byte   $66,$69,$72,$65,$73,$0A,$73,$68
        .byte   $6F,$75,$6C,$64,$20,$62,$65,$20
        .byte   $A5,$20,$A2,$69,$74,$69,$61,$6C
        .byte   $0A,$AE,$63,$65,$72,$6E,$2E,$54
        .byte   $68,$65,$6E,$20,$63,$6C,$65,$61
        .byte   $72,$20,$80,$0A,$72,$75,$62,$62
        .byte   $6C,$65,$20,$87,$20,$73,$74,$61
        .byte   $72,$74,$20,$72,$65,$62,$75,$69
        .byte   $6C,$64,$2D,$0A,$A2,$67,$2E,$98
        .byte   $20,$8E,$20,$35,$20,$9C,$2E,$0A
        .byte   $5B,$54,$68,$65,$20,$72,$6F,$61
        .byte   $64,$73,$20,$68,$65,$72,$65,$20
        .byte   $61,$72,$65,$20,$62,$65,$63,$6F
        .byte   $6D,$2D,$0A,$A2,$67,$20,$6D,$6F
        .byte   $72,$65,$20,$AE,$67,$65,$73,$74
        .byte   $65,$64,$20,$65,$76,$65,$72,$79
        .byte   $0A,$64,$61,$79,$2C,$87,$20,$80
        .byte   $20,$72,$65,$73,$69,$64,$65,$6E
        .byte   $74,$73,$0A,$61,$72,$65,$20,$75
        .byte   $70,$73,$65,$74,$2E,$54,$68,$65
        .byte   $79,$20,$64,$65,$6D,$87,$0A,$74
        .byte   $68,$61,$74,$20,$AA,$20,$64,$6F
        .byte   $20,$73,$6F,$6D,$65,$74,$68,$A2
        .byte   $67,$0A,$61,$62,$6F,$75,$74,$20
        .byte   $69,$74,$2E,$0A,$20,$53,$6F,$6D
        .byte   $65,$20,$8E,$20,$73,$75,$67,$67
        .byte   $65,$73,$74,$65,$64,$20,$61,$0A
        .byte   $6D,$61,$73,$73,$20,$74,$72,$61
        .byte   $6E,$73,$69,$74,$20,$73,$79,$73
        .byte   $74,$65,$6D,$20,$61,$73,$0A,$80
        .byte   $20,$61,$6E,$73,$77,$65,$72,$2C
        .byte   $62,$75,$74,$20,$74,$68,$69,$73
        .byte   $0A,$77,$6F,$75,$6C,$64,$20,$72
        .byte   $65,$71,$75,$69,$72,$65,$20,$6D
        .byte   $61,$6A,$6F,$72,$20,$72,$65,$2D
        .byte   $0A,$7A,$6F,$6E,$A2,$67,$20,$A2
        .byte   $20,$80,$20,$64,$6F,$77,$6E,$84
        .byte   $77,$6E,$0A,$61,$72,$65,$61,$2E
        .byte   $98,$20,$8E,$20,$31,$30,$20,$9C
        .byte   $2E,$0A,$5B,$20,$42,$79,$20,$31
        .byte   $39,$37,$30,$2C,$63,$6F,$6D,$70
        .byte   $65,$74,$69,$74,$69,$6F,$6E,$20
        .byte   $66,$72,$6F,$6D,$0A,$6F,$76,$65
        .byte   $72,$73,$65,$61,$73,$20,$87,$20
        .byte   $6F,$80,$72,$20,$65,$AE,$6F,$2D
        .byte   $0A,$6D,$69,$63,$20,$66,$61,$63
        .byte   $84,$72,$73,$20,$70,$75,$73,$68
        .byte   $65,$64,$20,$80,$0A,$6F,$6E,$63
        .byte   $65,$22,$61,$75,$84,$6D,$6F,$62
        .byte   $69,$6C,$20,$63,$61,$70,$69,$74
        .byte   $61,$6C,$0A,$8B,$20,$80,$20,$77
        .byte   $6F,$72,$6C,$64,$22,$A2,$84,$20
        .byte   $72,$65,$63,$65,$73,$2D,$0A,$73
        .byte   $69,$6F,$6E,$2E,$50,$6C,$75,$6D
        .byte   $6D,$65,$74,$A2,$67,$20,$6C,$87
        .byte   $20,$76,$61,$6C,$2D,$0A,$75,$65
        .byte   $73,$20,$87,$20,$75,$6E,$65,$6D
        .byte   $70,$6C,$6F,$79,$6D,$65,$6E,$74
        .byte   $20,$80,$6E,$0A,$A2,$63,$72,$65
        .byte   $61,$73,$65,$64,$20,$63,$72,$69
        .byte   $6D,$65,$20,$A2,$20,$80,$0A,$A2
        .byte   $6E,$65,$72,$2D,$93,$20,$84,$20
        .byte   $63,$68,$72,$6F,$6E,$69,$63,$0A
        .byte   $6C,$65,$76,$65,$6C,$73,$2E,$98
        .byte   $20,$8E,$20,$31,$30,$20,$9C,$0A
        .byte   $84,$20,$72,$65,$64,$75,$63,$65
        .byte   $20,$63,$72,$69,$6D,$65,$20,$87
        .byte   $20,$72,$65,$2D,$0A,$62,$75,$69
        .byte   $6C,$64,$20,$80,$20,$A2,$64,$75
        .byte   $73,$74,$72,$69,$61,$6C,$20,$62
        .byte   $61,$73,$65,$0A,$8B,$20,$80,$20
        .byte   $93,$2E,$0A,$5B,$20,$41,$20,$6C
        .byte   $61,$72,$67,$65,$20,$72,$65,$70
        .byte   $74,$69,$6C,$69,$61,$6E,$20,$63
        .byte   $72,$65,$61,$2D,$0A,$74,$75,$72
        .byte   $65,$20,$68,$61,$73,$20,$62,$65
        .byte   $65,$6E,$20,$73,$70,$6F,$6F,$74
        .byte   $65,$64,$0A,$68,$65,$61,$64,$A2
        .byte   $67,$20,$66,$6F,$72,$20,$54,$6F
        .byte   $6B,$79,$6F,$2E,$20,$49,$74,$0A
        .byte   $73,$65,$65,$6D,$73,$20,$84,$20
        .byte   $62,$65,$20,$61,$74,$74,$72,$61
        .byte   $63,$74,$65,$64,$20,$84,$0A,$80
        .byte   $20,$68,$65,$61,$76,$79,$20,$6C
        .byte   $65,$76,$65,$6C,$73,$20,$8B,$20
        .byte   $A2,$2D,$0A,$64,$75,$73,$74,$72
        .byte   $69,$61,$6C,$20,$70,$6F,$6C,$6C
        .byte   $75,$74,$69,$6F,$6E,$20,$80,$72
        .byte   $65,$2E,$0A,$20,$54,$72,$79,$20
        .byte   $84,$20,$AE,$74,$72,$6F,$6C,$20
        .byte   $80,$0A,$66,$69,$72,$65,$73,$2C
        .byte   $80,$6E,$20,$72,$65,$62,$75,$69
        .byte   $6C,$64,$20,$80,$0A,$A2,$64,$75
        .byte   $73,$74,$72,$69,$61,$6C,$20,$63
        .byte   $65,$6E,$74,$65,$72,$2E,$98,$0A
        .byte   $8E,$20,$35,$20,$9C,$2E,$0A,$5B
        .byte   $20,$41,$20,$6D,$61,$6A,$6F,$72
        .byte   $20,$6D,$65,$6C,$74,$64,$6F,$77
        .byte   $6E,$20,$84,$0A,$6F,$63,$63,$75
        .byte   $72,$20,$61,$74,$20,$6F,$6E,$65
        .byte   $20,$8B,$20,$80,$20,$6E,$65,$77
        .byte   $0A,$64,$6F,$77,$6E,$84,$77,$6E
        .byte   $20,$6E,$75,$63,$6C,$65,$61,$72
        .byte   $20,$72,$65,$61,$63,$2D,$0A,$84
        .byte   $72,$73,$2E,$54,$68,$65,$20,$61
        .byte   $72,$65,$61,$20,$A2,$20,$80,$0A
        .byte   $76,$69,$63,$A2,$69,$74,$79,$20
        .byte   $8B,$20,$80,$20,$72,$65,$61,$63
        .byte   $84,$72,$0A,$77,$69,$6C,$6C,$20
        .byte   $62,$65,$20,$73,$65,$76,$65,$72
        .byte   $65,$6C,$79,$20,$AE,$74,$61,$6D
        .byte   $2D,$0A,$A2,$61,$74,$65,$64,$20
        .byte   $62,$79,$20,$72,$65,$64,$69,$61
        .byte   $74,$69,$6F,$6E,$2C,$66,$6F,$72
        .byte   $63,$2D,$0A,$A2,$67,$20,$AA,$20
        .byte   $84,$20,$72,$65,$73,$74,$72,$75
        .byte   $63,$74,$75,$72,$65,$0A,$80,$20
        .byte   $93,$20,$61,$72,$6F,$75,$6E,$64
        .byte   $20,$69,$74,$2E,$98,$0A,$8E,$20
        .byte   $35,$20,$9C,$20,$84,$20,$67,$65
        .byte   $74,$20,$80,$0A,$73,$69,$74,$75
        .byte   $61,$74,$69,$6F,$6E,$20,$75,$6E
        .byte   $64,$65,$72,$20,$AE,$74,$72,$6F
        .byte   $6C,$2E,$0A,$5B,$20,$42,$79,$20
        .byte   $80,$20,$6D,$69,$64,$2D,$32,$31
        .byte   $73,$74,$20,$63,$65,$6E,$74,$75
        .byte   $72,$79,$2C,$0A,$80,$20,$67,$72
        .byte   $65,$65,$6E,$68,$6F,$75,$73,$65
        .byte   $20,$65,$66,$66,$65,$63,$74,$0A
        .byte   $A2,$63,$72,$65,$61,$73,$65,$64
        .byte   $20,$67,$6C,$6F,$62,$61,$6C,$20
        .byte   $74,$65,$6D,$70,$65,$72,$61,$2D
        .byte   $0A,$74,$75,$72,$65,$73,$20,$34
        .byte   $27,$46,$2E,$50,$6F,$6C,$61,$72
        .byte   $20,$69,$63,$65,$63,$61,$70,$73
        .byte   $0A,$6D,$65,$6C,$74,$65,$64,$20
        .byte   $87,$20,$72,$61,$69,$73,$65,$64
        .byte   $20,$73,$65,$61,$0A,$6C,$65,$76
        .byte   $65,$6C,$73,$20,$77,$6F,$72,$6C
        .byte   $64,$77,$69,$64,$65,$2E,$43,$6F
        .byte   $61,$73,$74,$61,$6C,$0A,$61,$72
        .byte   $65,$61,$73,$20,$77,$65,$72,$65
        .byte   $20,$64,$65,$76,$61,$73,$74,$61
        .byte   $74,$65,$64,$20,$62,$79,$0A,$66
        .byte   $6C,$6F,$6F,$64,$20,$87,$20,$65
        .byte   $72,$6F,$73,$69,$6F,$6E,$2E,$0A
        .byte   $20,$98,$20,$8E,$20,$31,$30,$20
        .byte   $9C,$20,$84,$0A,$74,$75,$72,$6E
        .byte   $20,$74,$68,$69,$73,$20,$73,$77
        .byte   $61,$6D,$70,$20,$62,$61,$63,$6B
        .byte   $20,$A2,$84,$0A,$61,$20,$93,$20
        .byte   $61,$67,$61,$A2,$2E,$0A,$5B,$20
        .byte   $98,$72,$20,$6D,$61,$79,$6F,$72
        .byte   $69,$61,$6C,$20,$73,$6B,$69,$6C
        .byte   $6C,$20,$87,$0A,$93,$20,$70,$6C
        .byte   $61,$6E,$6E,$A2,$67,$20,$65,$78
        .byte   $70,$65,$72,$74,$69,$73,$65,$0A
        .byte   $8E,$20,$65,$61,$72,$6E,$65,$64
        .byte   $20,$AA,$0A,$80,$20,$4B,$45,$59
        .byte   $20,$54,$4F,$20,$54,$48,$45,$20
        .byte   $43,$49,$54,$59,$2E,$0A,$20,$4C
        .byte   $6F,$63,$61,$6C,$20,$72,$65,$73
        .byte   $69,$64,$65,$6E,$74,$73,$20,$77
        .byte   $69,$6C,$6C,$0A,$65,$72,$65,$63
        .byte   $74,$20,$6D,$6F,$6E,$75,$6D,$65
        .byte   $6E,$74,$73,$20,$84,$20,$A5,$0A
        .byte   $67,$6C,$6F,$72,$79,$20,$87,$20
        .byte   $6E,$61,$6D,$65,$20,$80,$69,$72
        .byte   $0A,$66,$69,$72,$73,$74,$2D,$62
        .byte   $6F,$72,$6E,$20,$63,$68,$69,$6C
        .byte   $64,$72,$65,$6E,$20,$61,$66,$74
        .byte   $65,$72,$0A,$AA,$2E,$20,$57,$68
        .byte   $79,$20,$6E,$6F,$74,$20,$72,$75
        .byte   $6E,$20,$66,$6F,$72,$0A,$67,$6F
        .byte   $76,$65,$72,$6E,$6F,$72,$3F,$0A
        .byte   $5B,$20,$54,$68,$65,$20,$65,$6E
        .byte   $74,$69,$72,$65,$20,$70,$6F,$70
        .byte   $75,$6C,$61,$74,$69,$6F,$6E,$20
        .byte   $8B,$0A,$74,$68,$69,$73,$20,$93
        .byte   $20,$68,$61,$73,$20,$66,$A2,$61
        .byte   $6C,$6C,$79,$20,$68,$61,$64,$0A
        .byte   $65,$6E,$6F,$75,$67,$68,$20,$8B
        .byte   $20,$A5,$20,$A2,$65,$70,$74,$0A
        .byte   $70,$6C,$61,$6E,$6E,$A2,$67,$20
        .byte   $87,$20,$A2,$63,$6F,$6D,$70,$65
        .byte   $74,$61,$6E,$74,$0A,$6D,$61,$6E
        .byte   $61,$67,$65,$6D,$65,$6E,$74,$2E
        .byte   $20,$41,$6E,$20,$61,$6E,$67,$72
        .byte   $79,$20,$6D,$6F,$62,$0A,$2D,$20
        .byte   $6C,$65,$61,$64,$20,$62,$79,$20
        .byte   $A5,$20,$6D,$6F,$80,$72,$20,$2D
        .byte   $0A,$68,$61,$73,$20,$62,$65,$65
        .byte   $6E,$20,$73,$70,$6F,$74,$74,$65
        .byte   $64,$20,$A2,$20,$80,$0A,$76,$69
        .byte   $63,$A2,$69,$74,$79,$20,$8B,$20
        .byte   $93,$20,$68,$61,$6C,$6C,$2E,$0A
        .byte   $98,$20,$73,$68,$6F,$75,$6C,$64
        .byte   $20,$73,$65,$72,$69,$6F,$75,$73
        .byte   $6C,$79,$0A,$AE,$73,$69,$64,$65
        .byte   $72,$20,$74,$61,$6B,$A2,$67,$20
        .byte   $61,$6E,$20,$0A,$65,$78,$74,$65
        .byte   $6E,$64,$65,$64,$20,$76,$61,$63
        .byte   $61,$74,$69,$6F,$6E,$20,$2D,$20
        .byte   $4E,$4F,$57,$2E,$0A,$28,$4F,$72
        .byte   $20,$72,$65,$61,$64,$20,$80,$20
        .byte   $6D,$61,$6E,$75,$61,$6C,$0A,$87
        .byte   $20,$74,$72,$79,$20,$61,$67,$61
        .byte   $A2,$29,$2E,$0A,$5B,$57,$65,$6C
        .byte   $63,$6F,$6D,$65,$20,$84,$20,$80
        .byte   $20,$77,$6F,$72,$6C,$64,$20,$8B
        .byte   $0A,$53,$49,$4D,$20,$43,$49,$54
        .byte   $59,$21,$20,$20,$53,$49,$4D,$20
        .byte   $43,$49,$54,$59,$20,$69,$73,$20
        .byte   $61,$0A,$93,$20,$62,$75,$69,$6C
        .byte   $64,$A2,$67,$20,$67,$61,$6D,$65
        .byte   $2C,$0A,$77,$68,$65,$72,$65,$20
        .byte   $AA,$20,$61,$72,$65,$20,$80,$20
        .byte   $6D,$61,$79,$6F,$72,$2E,$0A,$98
        .byte   $20,$64,$6F,$20,$80,$20,$6C,$87
        .byte   $20,$7A,$6F,$6E,$A2,$67,$2C,$0A
        .byte   $61,$64,$6A,$75,$73,$74,$20,$80
        .byte   $20,$62,$75,$64,$67,$65,$74,$2C
        .byte   $0A,$6C,$6F,$77,$65,$72,$20,$73
        .byte   $6B,$79,$72,$6F,$63,$6B,$65,$74
        .byte   $A2,$67,$20,$20,$63,$72,$69,$6D
        .byte   $65,$0A,$72,$61,$74,$65,$73,$2C
        .byte   $20,$69,$72,$6F,$6E,$20,$6F,$75
        .byte   $74,$20,$74,$72,$61,$66,$66,$69
        .byte   $63,$0A,$73,$6E,$61,$72,$6C,$73
        .byte   $AE,$74,$72,$6F,$6C,$20,$65,$6E
        .byte   $76,$69,$72,$6F,$2D,$0A,$6E,$6D
        .byte   $65,$6E,$74,$61,$6C,$20,$70,$6F
        .byte   $6C,$6C,$75,$74,$69,$6F,$6E,$2C
        .byte   $20,$87,$0A,$6D,$61,$6E,$79,$20
        .byte   $6F,$80,$72,$20,$65,$6C,$65,$6D
        .byte   $65,$6E,$74,$73,$20,$74,$68,$61
        .byte   $74,$0A,$72,$65,$71,$75,$69,$72
        .byte   $65,$20,$A5,$20,$61,$74,$74,$65
        .byte   $6E,$74,$69,$6F,$6E,$2E,$0A,$54
        .byte   $6F,$20,$62,$65,$67,$A2,$20,$77
        .byte   $69,$74,$68,$2C,$20,$20,$6C,$65
        .byte   $74,$73,$20,$61,$69,$6D,$0A,$61
        .byte   $74,$20,$62,$75,$69,$6C,$64,$A2
        .byte   $67,$20,$61,$20,$93,$20,$77,$69
        .byte   $74,$68,$0A,$61,$20,$70,$6F,$70
        .byte   $75,$6C,$61,$74,$69,$6F,$6E,$20
        .byte   $8B,$20,$33,$30,$2C,$30,$30,$30
        .byte   $0A,$70,$65,$6F,$70,$6C,$65,$2E
        .byte   $0A,$5B,$98,$20,$63,$61,$6E,$20
        .byte   $73,$65,$65,$20,$80,$20,$65,$6E
        .byte   $74,$69,$65,$72,$0A,$6D,$61,$70
        .byte   $20,$62,$79,$20,$70,$72,$65,$73
        .byte   $73,$A2,$67,$20,$80,$20,$42,$0A
        .byte   $62,$75,$74,$84,$6E,$20,$87,$20
        .byte   $80,$20,$AE,$74,$72,$6F,$6C,$0A
        .byte   $70,$61,$64,$20,$73,$69,$6D,$75
        .byte   $6C,$74,$61,$6E,$65,$6F,$75,$73
        .byte   $6C,$79,$2E,$0A,$5B,$20,$98,$20
        .byte   $61,$72,$65,$20,$67,$72,$65,$61
        .byte   $74,$2E,$0A,$41,$6C,$6C,$20,$73
        .byte   $63,$65,$6E,$61,$72,$69,$6F,$73
        .byte   $20,$61,$72,$65,$20,$63,$6C,$65
        .byte   $61,$72,$65,$64,$0A,$42,$75,$74
        .byte   $20,$80,$72,$65,$20,$69,$73,$20
        .byte   $6D,$6F,$72,$65,$0A,$73,$63,$65
        .byte   $6E,$61,$72,$69,$6F,$73,$20,$87
        .byte   $20,$80,$79,$20,$61,$72,$65,$0A
        .byte   $76,$65,$72,$79,$20,$64,$69,$66
        .byte   $66,$69,$63,$75,$6C,$74,$2E,$0A
        .byte   $5B,$00,$20,$01,$87,$BB,$E4,$61
        .byte   $DD,$00,$A5,$39,$A6,$00,$A7,$23
        .byte   $DD,$00,$B5,$24,$00,$0F,$19,$2F
        .byte   $35,$00,$21,$32,$25,$00,$21,$00
        .byte   $37,$29,$2E,$2E,$25,$32,$24,$00
        .byte   $00,$B7,$89,$00,$7E,$0F,$59,$6F
        .byte   $75,$00,$61,$72,$65,$00,$61,$00
        .byte   $77,$69,$6E,$6E,$65,$72,$8A,$00
        .byte   $98,$24,$81,$0F,$99,$AF,$B5,$81
        .byte   $A1,$A3,$85,$81,$A1,$81,$B7,$A9
        .byte   $AE,$AE,$85,$A3,$24,$81,$85,$00
        .byte   $9D,$39,$20,$9F,$00,$DD,$F0,$3F
        .byte   $00,$DD,$F0,$7F,$00,$DD,$F0,$FF
        .byte   $00,$DD,$F0,$64,$00,$DD,$00,$C5
        .byte   $39,$C6,$00,$C7,$E4,$61,$DD,$E4
        .byte   $3F,$FF,$E4,$61,$81,$3B,$CA,$84
        .byte   $04,$5E,$39,$98,$9F,$04,$7D,$F0
        .byte   $25,$04,$7D,$39,$0B,$9F,$04,$DD
        .byte   $F0,$3F,$04,$DD,$F0,$7F,$04,$DD
        .byte   $F0,$FF,$04,$DD,$F0,$65,$04,$DD
        .byte   $3A,$CA,$E4,$61,$81,$E4,$3F,$00
        .byte   $FF,$00,$20,$01,$2F,$BC,$E4,$62
        .byte   $DD,$00,$A5,$37,$A6,$00,$A7,$25
        .byte   $DD,$00,$B5,$23,$DF,$0F,$AA,$AF
        .byte   $C9,$AF,$C1,$AB,$DF,$DF,$AA,$C1
        .byte   $AF,$8C,$AC,$AD,$C2,$8D,$23,$DF
        .byte   $00,$B7,$8A,$00,$7D,$0F,$BA,$BF
        .byte   $D9,$BF,$D1,$BB,$DF,$DF,$BA,$D1
        .byte   $BF,$9C,$BC,$BD,$D2,$9D,$8B,$00
        .byte   $98,$37,$F9,$87,$00,$9C,$01,$DC
        .byte   $A0,$23,$A1,$01,$A2,$DC,$87,$00
        .byte   $E4,$87,$00,$E4,$88,$00,$DC,$00
        .byte   $B0,$63,$84,$03,$B2,$DC,$DC,$B0
        .byte   $63,$8C,$83,$01,$0A,$63,$C4,$00
        .byte   $B2,$8A,$00,$FB,$63,$94,$83,$01
        .byte   $0A,$63,$9C,$83,$01,$0A,$63,$D4
        .byte   $8B,$01,$1A,$63,$A4,$83,$01,$0A
        .byte   $63,$AC,$83,$01,$0A,$63,$E4,$8B
        .byte   $01,$1A,$63,$B4,$83,$01,$0A,$63
        .byte   $BC,$83,$01,$0A,$63,$F4,$8A,$01
        .byte   $1A,$00,$C0,$23,$C1,$01,$C2,$DC
        .byte   $87,$01,$84,$06,$DC,$C0,$C1,$C1
        .byte   $C1,$C1,$C2,$89,$00,$FB,$62,$CD
        .byte   $62,$D3,$23,$DC,$01,$28,$F3,$24
        .byte   $DC,$63,$FC,$00,$DC,$89,$00,$FB
        .byte   $03,$DC,$DC,$C7,$D6,$25,$DC,$01
        .byte   $C7,$9B,$86,$01,$C9,$01,$85,$DC
        .byte   $8A,$01,$BA,$64,$D7,$00,$D1,$22
        .byte   $DC,$63,$F4,$23,$DC,$63,$F8,$01
        .byte   $DC,$DC,$F0,$29,$00,$DC,$63,$C0
        .byte   $83,$01,$0A,$63,$C8,$83,$01,$0A
        .byte   $63,$CC,$8B,$01,$1A,$63,$D0,$83
        .byte   $01,$0A,$63,$D8,$83,$01,$0A,$63
        .byte   $DC,$8B,$01,$1A,$63,$E0,$83,$01
        .byte   $0A,$63,$E8,$83,$01,$0A,$63,$EC
        .byte   $8B,$01,$1A,$63,$F0,$83,$01,$0A
        .byte   $63,$F8,$83,$01,$0A,$63,$FC,$F0
        .byte   $2A,$01,$7A,$00,$DC,$63,$8C,$23
        .byte   $DC,$62,$AD,$83,$01,$C8,$63,$2B
        .byte   $01,$60,$61,$8C,$01,$BB,$00,$AB
        .byte   $25,$DC,$01,$0F,$7C,$86,$02,$E9
        .byte   $00,$6E,$8B,$01,$D9,$00,$DC,$63
        .byte   $D6,$23,$DC,$03,$85,$86,$88,$89
        .byte   $23,$DC,$63,$F0,$8B,$01,$BA,$03
        .byte   $DA,$DB,$CE,$CF,$23,$DC,$00,$8A
        .byte   $62,$9D,$00,$DC,$88,$01,$EB,$86
        .byte   $00,$9C,$00,$C5,$37,$C6,$00,$C7
        .byte   $E4,$62,$DD,$27,$00,$2F,$FF,$8F
        .byte   $03,$C0,$8F,$03,$C0,$27,$00,$E4
        .byte   $62,$81,$39,$CA,$86,$04,$5D,$23
        .byte   $01,$25,$00,$84,$04,$86,$00,$01
        .byte   $84,$04,$8B,$22,$01,$9F,$04,$7C
        .byte   $87,$04,$7C,$37,$80,$07,$CA,$81
        .byte   $81,$81,$81,$81,$81,$CA,$37,$01
        .byte   $89,$04,$7C,$23,$53,$01,$01,$01
        .byte   $87,$05,$04,$05,$01,$01,$53,$53
        .byte   $53,$53,$9F,$04,$FA,$F0,$3F,$04
        .byte   $FA,$01,$01,$01,$F0,$28,$04,$DC
        .byte   $25,$06,$23,$01,$85,$05,$A9,$00
        .byte   $01,$23,$03,$8C,$04,$9A,$03,$06
        .byte   $06,$01,$01,$8A,$05,$AB,$02,$01
        .byte   $06,$06,$94,$05,$99,$03,$06,$06
        .byte   $06,$06,$94,$05,$B2,$34,$01,$F0
        .byte   $A8,$04,$FC,$00,$01,$23,$02,$89
        .byte   $05,$B2,$00,$01,$25,$05,$F0,$29
        .byte   $05,$BB,$0C,$01,$02,$02,$02,$02
        .byte   $01,$01,$01,$01,$02,$02,$02,$02
        .byte   $93,$05,$B2,$9D,$07,$06,$38,$CA
        .byte   $E4,$62,$81,$E4,$3F,$00,$FF,$00
        .byte   $20,$01,$4D,$BE,$E5,$03,$DD,$00
        .byte   $A5,$35,$A6,$00,$A7,$27,$DD,$00
        .byte   $B5,$23,$DF,$0E,$8A,$AC,$C6,$87
        .byte   $DF,$8E,$C9,$AC,$7B,$DF,$FA,$AF
        .byte   $C7,$AF,$C9,$22,$DF,$00,$B7,$8C
        .byte   $01,$1C,$0E,$9F,$BC,$D6,$97,$DF
        .byte   $9E,$D9,$BC,$8B,$DF,$FB,$BF,$D7
        .byte   $BF,$D9,$8C,$01,$38,$2B,$F9,$00
        .byte   $7A,$28,$F9,$89,$01,$3B,$35,$DD
        .byte   $8A,$01,$7B,$03,$45,$61,$73,$79
        .byte   $22,$DD,$64,$C4,$08,$B7,$7B,$24
        .byte   $32,$30,$9C,$9D,$9D,$DD,$F0,$2A
        .byte   $01,$7B,$05,$4D,$65,$64,$69,$75
        .byte   $6D,$88,$01,$AC,$00,$31,$F0,$2F
        .byte   $01,$B6,$03,$48,$61,$72,$64,$8A
        .byte   $01,$AA,$01,$DD,$35,$F0,$2C,$01
        .byte   $B7,$00,$C5,$35,$C6,$00,$C7,$E5
        .byte   $43,$DD,$27,$FF,$01,$00,$00,$83
        .byte   $03,$C6,$01,$00,$00,$27,$FF,$23
        .byte   $C3,$23,$3F,$0F,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$00,$00,$00,$00
        .byte   $FF,$FF,$FF,$FF,$8F,$03,$E0,$E5
        .byte   $03,$86,$37,$CA,$88,$04,$FC,$24
        .byte   $01,$01,$00,$00,$84,$05,$27,$01
        .byte   $01,$01,$24,$00,$22,$01,$9F,$05
        .byte   $1B,$89,$05,$1B,$2B,$80,$00,$01
        .byte   $28,$80,$89,$05,$1B,$35,$89,$8A
        .byte   $05,$7B,$23,$8B,$22,$89,$25,$88
        .byte   $23,$8B,$22,$8A,$00,$89,$F0,$2E
        .byte   $05,$7B,$01,$8B,$8B,$F0,$3D,$05
        .byte   $AC,$8A,$05,$AA,$00,$89,$F0,$2E
        .byte   $05,$B6,$36,$CA,$E5,$43,$86,$28
        .byte   $00,$02,$FF,$FF,$FF,$2B,$00,$87
        .byte   $03,$D8,$2B,$00,$03,$FF,$FF,$FF
        .byte   $FF,$8F,$07,$E0,$FF,$02,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$FE,$BF,$FF,$FF
        .byte   $BF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $DF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$80,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$04,$00,$00,$00,$20
        .byte   $00,$08,$00,$00,$02,$00,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$BF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$0C,$00,$00,$00,$40
        .byte   $00,$00,$00,$00,$00,$40,$60,$FF
        .byte   $FF,$FF,$FF,$FF,$7F,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$7F,$FF,$FF,$FF,$FF
