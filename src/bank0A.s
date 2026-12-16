; PRG bank $0A (8 KiB). Simulation: evaluation, budget, power, messages.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export YearLastDigit, PowersOfTenLo, PowersOfTenHi, UpdateDemand
.export AdjustDemand, TaxDemandEffect, SpreadPower, StepCursorDir
.export PushPowerTile, MarkPowered, BitMaskTable, InitNewGame
.export InitNewGameCommon, ClassSoundTable, StartFundsLo, StartFundsHi
.export ScenarioYearLo, ScenarioYearHi, ScenarioValue, ScenarioLength
.export ScenarioNoticeMask, ScenarioCityClass, ShiftHistory10
.export ShiftHistory100, YearlyBudget, DifficultyTaxLo, DifficultyTaxHi
.export DifficultyCostLo, DifficultyCostHi, EvaluateCity, ClearEvaluation
.export AssessCityValue, UpdatePopulationClass, ClassThresholdHi
.export ClassThresholdMid, ClassThresholdLo, SurveyProblems
.export CastProblemVotes, ZoneBalanceProblem, Problem6Value, UpdateCityScore
.export ScaleScore85, ScaleScoreByFunding, PollApproval, CheckMessages
.export RunMilestoneCheck, MilestoneReached, QueueMessage, PresentListFull
.export LogEvent, ComparePopulation, BitTable, MilestoneCheckLo
.export MilestoneCheckHi, MilestonePopLo, MilestonePopMid, MilestonePopHi
.export AdvisorRequest, QueueAdvisorMessage, CheckScenarioEnd
.export CheckPracticeMessages, PracticeGoalCheck, CheckAdvisors
.export RunAdvisorCheck, AdvisorCheckTable, PackedScreenA, PackedScreenB
.export Bank0A_Filler, Sfx9800, Sfx9818, Sfx9800TriNotes, Sfx9800Sq2Notes
.export Sfx9840, Sfx9857, Sfx9877, Sfx9880, Sfx9877TriNotes, Sfx98AD
.export Sfx98BB, Sfx98ADTriNotes, SfxDispatch, Sfx2_02Start, Sfx2_02Step
.export Sfx2_01Start, Sfx2_01Step, Sfx2_04Start, Sfx2_04Step, Sfx2_04Periods
.export Sfx2_30Noise, Sfx2_30Start, Sfx2_30Step, Sfx2_08Start, Sfx2_08Step
.export Sfx2_08Vols, Sfx2_08Periods, Sfx2_10Start, Sfx2_10Step
.export Sfx2_10TriLinear, Sfx2_10Sq2Vol, Sfx2_20Start, Sfx2_20Step
.export Sfx2_40Start, Sfx2_40Step, Sfx2_80Start, Sfx2_80Step, SoundFiller
.export EnvelopesShort, EnvelopesLong, EnvelopeFiller, NotePeriods
.export NoteLengths, SilenceForSfx, SilenceForSample, SfxDone
.export SoundEndFiller

.segment "BANK0A"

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
; Returns sim_year mod 10 in $E6 (subtracts 1000s, 100s, then 10s)
YearLastDigit:
        lda     sim_year
        sta     sim_tmp
        lda     sim_year+1
        sta     sim_tmp+1
        ldy     #$02
@LA00C:  lda     sim_tmp
        cmp     PowersOfTenLo,y
        lda     sim_tmp+1
        sbc     PowersOfTenHi,y
        bcc     @LA028
        lda     sim_tmp
        sbc     PowersOfTenLo,y
        sta     sim_tmp
        lda     sim_tmp+1
        sbc     PowersOfTenHi,y
        sta     sim_tmp+1
        bcs     @LA00C
@LA028:  dey
        bpl     @LA00C
        lda     sim_tmp
        rts

; 10, 100, 1000
PowersOfTenLo:
        .byte   $0A,$64,$E8
PowersOfTenHi:
        .byte   $00,$00,$03
; Recomputes the residential, commercial and industrial demand values ($05F3-$05F5)
UpdateDemand:
        lda     res_pop
        sta     $06AA
        lda     res_pop+1
        lsr     a
        ror     $06AA
        lsr     a
        ror     $06AA
        lsr     a
        ror     $06AA
        sta     $06AB
        lda     $0672
        sta     $06B2
        lda     $0673
        sta     $06B3
        lda     ind_pop
        clc
        adc     com_pop
        sta     $06AC
        sta     sim_tmp+1
        lda     ind_pop+1
        adc     com_pop+1
        sta     $06AD
        sta     sim_tmp+2
        lda     $06AA
        sta     sim_tmp+4
        clc
        adc     sim_tmp+1
        sta     $0672
        lda     $06AB
        sta     sim_tmp+5
        adc     sim_tmp+2
        sta     $0673
        lda     #$00
        sta     sim_tmp+3
        sta     sim_tmp
        jsr     Divide16
        bcc     @LA09D
        lda     #$00
        sta     sim_tmp+2
        sta     sim_tmp+3
        lda     #$01
        sta     sim_tmp+1
        lda     #$4D
        sta     sim_tmp
@LA09D:  lda     sim_tmp
        clc
        adc     #$05
        sta     sim_tmp
        bcc     @LA0A8
        inc     sim_tmp+1
@LA0A8:  ldx     #$00
        jsr     AdjustDemand
        lda     $06AA
        sta     sim_tmp+1
        lda     $06AB
        sta     sim_tmp+2
        lda     $06AC
        sta     sim_tmp+4
        lda     $06AD
        sta     sim_tmp+5
        lda     #$00
        sta     sim_tmp+3
        sta     sim_tmp
        jsr     Divide16
        bcc     @LA0D8
        lda     #$01
        sta     sim_tmp+1
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+2
        sta     sim_tmp+3
@LA0D8:  lda     sim_tmp
        cmp     #$4C
        lda     sim_tmp+1
        sbc     #$01
        bcc     @LA0EA
        lda     #$4C
        sta     sim_tmp
        lda     #$01
        sta     sim_tmp+1
@LA0EA:  lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$33
        sta     sim_tmp+2
        lda     #$01
        sta     sim_tmp+3
        lda     sim_tmp+3
        pha
        lda     sim_tmp+2
        pha
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        pla
        ldx     #$02
        jsr     AdjustDemand
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        lda     $0672
        sta     sim_tmp+2
        lda     $0673
        sta     sim_tmp+3
        lda     sim_tmp+3
        pha
        lda     sim_tmp+2
        pha
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        jsr     Multiply16x16
        lda     #$45
        pha
        jsr     Multiply32x8
        pla
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        pla
        sta     sim_tmp+2
        pla
        sta     sim_tmp+3
        lda     com_pop
        sta     sim_tmp+4
        lda     com_pop+1
        sta     sim_tmp+5
@LA150:  jsr     Divide16
        bcc     @LA15F
        lda     #$00
        sta     sim_tmp+5
        lda     #$01
        sta     sim_tmp+4
        beq     @LA150
@LA15F:  ldx     #$01
; X = 0-2 picks which of the three demand values to change
AdjustDemand:
        lda     res_demand,x
        bmi     @LA16D
        lda     #$00
        ldy     $06AE,x
        bne     @LA1BD
@LA16D:  lda     sim_tmp
        ldy     sim_tmp+1
        bne     @LA17B
        eor     #$FF
        clc
        adc     #$01
        jmp     @LA181

@LA17B:  cpy     #$02
        bcc     @LA181
        lda     #$FF
@LA181:  pha
        lda     #$19
        cpx     #$00
        beq     @LA18A
        lda     #$14
@LA18A:  pha
        jsr     Multiply8x8
        pla
        pla
        ldy     sim_tmp+1
        bne     @LA199
        eor     #$FF
        clc
        adc     #$01
@LA199:  sta     sim_tmp+2
        lda     tax_rate
        clc
        adc     difficulty
        cmp     #$14
        bcc     @LA1A8
        lda     #$14
@LA1A8:  tay
        lda     TaxDemandEffect,y
        clc
        adc     sim_tmp+2
        clc
        adc     res_demand,x
        bvc     @LA1BD
        bmi     @LA1BB
        lda     #$80
        bne     @LA1BD
@LA1BB:  lda     #$7F
@LA1BD:  sta     res_demand,x
        lda     res_demand,x
        bpl     @LA1DB
        eor     #$FF
        clc
        adc     #$01
        pha
        lda     #$1B
        pha
        jsr     Multiply8x8
        pla
        pla
        eor     #$FF
        clc
        adc     #$01
        jmp     @LA1E4

@LA1DB:  pha
        lda     #$1B
        pha
        jsr     Multiply8x8
        pla
        pla
@LA1E4:  sta     $0502,x
        rts

; Signed demand change, indexed by tax rate + difficulty (0-20)
TaxDemandEffect:
        .byte   $0D,$0A,$08,$06,$05,$03,$02,$00
        .byte   $FF,$FD,$FA,$F6,$F3,$F0,$ED,$EA
        .byte   $E6,$E3,$E0,$DD,$DA
; Clears the power bitmap, then floods power outwards from every power plant
SpreadPower:
        jsr     WramWriteEnable
        lda     #$00
        tay
@LA203:  sta     power_bitmap,y
        sta     power_bitmap+256,y
        iny
        bne     @LA203
        lda     #$00
        tay
@LA20F:  sta     power_bitmap+512,y
        iny
        cpy     #$D2
        bne     @LA20F
        jsr     WramWriteDisable
        lda     #$02
        pha
        lda     #$BC
        pha
        lda     coal_plant_count
        pha
        jsr     Multiply16x8
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        pla
        sta     sim_tmp+2
        lda     #$07
        pha
        lda     #$D0
        pha
        lda     nuclear_plant_count
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        beq     @LA253
        lda     #$FF
        sta     sim_tmp
        sta     sim_tmp+1
@LA253:  lda     sim_tmp
        sta     shared_tmp_a
        lda     sim_tmp+1
        sta     $06CD
        lda     #$00
        sta     shared_tmp_b
        sta     $06CF
@LA265:  lda     $06C5
        ora     $06C6
        bne     @LA26E
        rts

@LA26E:  ldy     $06C5
        lda     $06C6
        beq     @LA27F
        ldx     $83ED,y
        lda     $86ED,y
        jmp     @LA285

@LA27F:  ldx     $84ED,y
        lda     $85ED,y
@LA285:  stx     map_x
        sta     map_y
        dey
        sty     $06C5
        cpy     #$FF
        bne     @LA296
        dec     $06C6
@LA296:  lda     #$04
        sta     menu_cursor_timer
@LA29B:  inc     shared_tmp_b
        bne     @LA2A3
        inc     $06CF
@LA2A3:  lda     shared_tmp_b
        cmp     shared_tmp_a
        lda     $06CF
        sbc     $06CD
        bcs     @LA2F9
        ldx     menu_cursor_timer
        jsr     StepCursorDir
        jsr     MarkPowered
        lda     #$00
        sta     menu_col
        sta     menu_cursor_shown
@LA2C2:  lda     menu_cursor_shown
        cmp     #$04
        bcs     @LA2E7
        lda     menu_col
        cmp     #$02
        bcs     @LA2E7
        farcall_xy CanPowerNeighbour, $00, $FB
        bcs     @LA2E2
        inc     menu_col
        lda     menu_cursor_shown
        sta     menu_cursor_timer
@LA2E2:  inc     menu_cursor_shown
        bne     @LA2C2
@LA2E7:  lda     menu_col
        cmp     #$02
        bcc     @LA2F1
        jsr     PushPowerTile
@LA2F1:  lda     menu_col
        bne     @LA29B
        jmp     @LA265

@LA2F9:  rts

; X = direction 0-3 (up, right, down, left); stops at the map edge
StepCursorDir:
        cpx     #$00
        bne     @LA307
        lda     map_y
        beq     @LA32E
        dec     map_y
        rts

@LA307:  dex
        bne     @LA315
        lda     map_x
        cmp     #$4B
        beq     @LA32E
        inc     map_x
        rts

@LA315:  dex
        bne     @LA323
        lda     map_y
        cmp     #$4B
        beq     @LA32E
        inc     map_y
        rts

@LA323:  dex
        bne     @LA32E
        lda     map_x
        beq     @LA32E
        dec     map_x
@LA32E:  rts

; Adds the cursor position to the list of tiles still to visit
PushPowerTile:
        jsr     WramWriteEnable
        ldy     $06C5
        ldx     $06C6
        iny
        bne     @LA33C
        inx
@LA33C:  cpx     #$02
        beq     @LA368
        sty     $06C5
        stx     $06C6
        ldy     $06C5
        cpx     #$00
        beq     @LA35C
        lda     map_x
        sta     $83ED,y
        lda     map_y
        sta     $86ED,y
        jmp     @LA368

@LA35C:  lda     map_x
        sta     $84ED,y
        lda     map_y
        sta     $85ED,y
@LA368:  jmp     WramWriteDisable

; Sets the cursor tile's bit in the power bitmap
MarkPowered:
        lda     map_y
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$4C
        sta     $05A3
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        clc
        adc     map_x
        sta     sim_tmp
        pha
        lda     MMC5_MUL_B
        adc     #$00
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        sta     sim_tmp+1
        lda     sim_tmp
        clc
        adc     #$90
        sta     sim_tmp
        lda     sim_tmp+1
        adc     #$76
        sta     sim_tmp+1
        pla
        and     #$07
        tax
        ldy     #$00
        lda     (sim_tmp),y
        ora     BitMaskTable,x
        jsr     WramWriteEnable
        sta     (sim_tmp),y
        jmp     WramWriteDisable

BitMaskTable:
        .byte   $80,$40,$20,$10,$08,$04,$02,$01
; Sets up a city for the start type in $05A1 (called from bank $0F)
InitNewGame:
        jsr     WramWriteEnable
        ldx     #$00
        txa
@LA3C4:  sta     $87ED,x
        inx
        cpx     #$78
        bne     @LA3C4
        jsr     WramWriteDisable
        ldx     #$00
@LA3D1:  sta     res_pop,x
        inx
        cpx     #$DF
        bne     @LA3D1
        sta     movers_active
        lda     #$FF
        sta     slot_due_year
        sta     slot_due_year+1
        sta     $0612
        sta     $0613
        sta     $0614
        sta     $0615
        ldx     start_type
        bne     @LA3FF
        farcall LoadCity, $00, $F3
        jmp     InitNewGameCommon

@LA3FF:  dex
        bne     @LA428
        ldy     difficulty
        lda     StartFundsLo,y
        sta     funds
        lda     StartFundsHi,y
        sta     funds+1
        lda     #$6C
        sta     sim_year
        lda     #$07
        sta     sim_year+1
        lda     #$09
        sta     option_flags
        lda     #$00
        sta     city_class
        jmp     InitNewGameCommon

@LA428:  dex
        bne     @LA476
        lda     #$20
        sta     funds
        lda     #$4E
        sta     funds+1
        ldy     scenario
        lda     ScenarioYearHi,y
        sta     sim_year+1
        lda     ScenarioYearLo,y
        sta     sim_year
        clc
        adc     ScenarioLength,y
        sta     $05A0
        lda     ScenarioValue,y
        sta     scenario_timer
        lda     ScenarioCityClass,y
        sta     city_class
        tya
        asl     a
        asl     a
        tay
        ldx     #$00
@LA45D:  lda     ScenarioNoticeMask,y
        sta     $060C,x
        iny
        inx
        cpx     #$04
        bne     @LA45D
        lda     #$02
        sta     game_speed
        lda     #$09
        sta     option_flags
        jmp     InitNewGameCommon

@LA476:  lda     #$20
        sta     funds
        lda     #$4E
        sta     funds+1
        lda     #$6C
        sta     sim_year
        lda     #$07
        sta     sim_year+1
        lda     #$00
        sta     city_class
        lda     #$09
        sta     option_flags
; Shared tail of InitNewGame: music by class, tax rate 7, funding levels, centre, then clears work RAM tables
InitNewGameCommon:
        ldy     city_class
        lda     option_flags
        and     #$08
        beq     @LA4A3
        lda     ClassSoundTable,y
        sta     music_request
@LA4A3:  lda     #$07
        sta     tax_rate
        sta     budget_values
        lda     #$0F
        sta     police_funding
        sta     fire_funding
        lda     #$20
        sta     road_funding
        lda     #$26
        sta     city_centre_x
        sta     city_centre_y
        jsr     WramWriteEnable
        lda     #$90
        sta     sim_tmp
        lda     #$76
        sta     sim_tmp+1
        ldx     #$05
        ldy     #$00
        tya
@LA4D0:  sta     (sim_tmp),y
        iny
        bne     @LA4D0
        inc     sim_tmp+1
        dex
        bne     @LA4D0
@LA4DA:  sta     (sim_tmp),y
        iny
        cpy     #$70
        bne     @LA4DA
        lda     #$00
        sta     sim_tmp
        lda     #$80
        sta     sim_tmp+1
        ldx     #$03
        ldy     #$00
        tya
@LA4EE:  sta     (sim_tmp),y
        iny
        bne     @LA4EE
        inc     sim_tmp+1
        dex
        bne     @LA4EE
@LA4F8:  sta     (sim_tmp),y
        iny
        cpy     #$ED
        bne     @LA4F8
        jsr     WramWriteDisable
        jmp     ClearEvaluation

; Value for $F0 (sound driver), by city class
ClassSoundTable:
        .byte   $08,$20,$41,$42,$44,$48
; New city funds by difficulty: 20000, 10000, 5000
StartFundsLo:
        .byte   $20,$10,$88
StartFundsHi:
        .byte   $4E,$27,$13
; Scenario start years: 1906, 1965, 1972, 1961, 2010, 2047, 2100
ScenarioYearLo:
        .byte   $72,$AD,$B4,$A9,$DA,$FF,$34
ScenarioYearHi:
        .byte   $07,$07,$07,$07,$07,$07,$08
ScenarioValue:
        .byte   $0A,$14,$05,$03,$05,$F0,$03
; Years until the scenario is judged
ScenarioLength:
        .byte   $05,$0A,$0A,$05,$05,$0A,$0A
; Four bytes per scenario, copied to $060C
ScenarioNoticeMask:
        .byte   $0E,$1F,$FF,$FF,$0E,$1F,$FF,$FF
        .byte   $0E,$1F,$FF,$FF,$1E,$1F,$FF,$FF
        .byte   $0E,$1F,$FF,$FF,$0E,$1F,$FF,$FF
        .byte   $0E,$1F,$FF,$FF
ScenarioCityClass:
        .byte   $03,$03,$03,$04,$03,$03,$03
; Yearly: scrolls the six 10-year graph series and adds this year's values
ShiftHistory10:
        lda     #$00
        sta     sim_tmp
        jsr     WramWriteEnable
        ldx     #$00
@LA559:  lda     $87EE,x
        sta     $87ED,x
        cmp     sim_tmp
        bcc     @LA565
        sta     sim_tmp
@LA565:  lda     $87F8,x
        sta     $87F7,x
        cmp     sim_tmp
        bcc     @LA571
        sta     sim_tmp
@LA571:  lda     $8802,x
        sta     $8801,x
        cmp     sim_tmp
        bcc     @LA57D
        sta     sim_tmp
@LA57D:  lda     $880C,x
        sta     $880B,x
        lda     $8816,x
        sta     $8815,x
        lda     $8820,x
        sta     $881F,x
        inx
        cpx     #$09
        bne     @LA559
        lda     sim_tmp
        sta     $06C7
        lda     res_pop
        sta     sim_tmp
        lda     res_pop+1
        sta     sim_tmp
        asl     sim_tmp
        rol     a
        sta     $87F6
        lda     com_pop+1
        sta     sim_tmp
        lda     com_pop
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        sta     $8800
        lda     ind_pop+1
        sta     sim_tmp
        lda     ind_pop
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        sta     $880A
        lda     avg_crime+1
        and     #$7F
        sec
        sbc     $8813
        lsr     a
        lsr     a
        adc     $8813
        bcc     @LA5E9
        lda     #$FF
@LA5E9:  sta     $8814
        lda     funds+2
        and     #$7F
        sec
        sbc     $881D
        lsr     a
        lsr     a
        adc     $881D
        bcc     @LA5FE
        lda     #$FF
@LA5FE:  sta     $881E
        lda     $0137
        bne     @LA625
        lda     $0136
        sta     sim_tmp
        lda     $0135
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        lsr     sim_tmp
        ror     a
        ldy     sim_tmp
        bne     @LA625
        adc     #$80
        bcc     @LA627
@LA625:  lda     #$FF
@LA627:  sta     $8828
        jsr     WramWriteDisable
        ldx     #$00
        lda     res_pop+1
        cmp     $067F
        bcc     @LA63B
        bne     @LA63F
        beq     @LA641
@LA63B:  ldx     #$FF
        bne     @LA641
@LA63F:  ldx     #$01
@LA641:  stx     $06A8
        ldx     #$00
        lda     res_pop+1
        cmp     $0681
        bcc     @LA652
        bne     @LA656
        beq     @LA658
@LA652:  ldx     #$FF
        bne     @LA658
@LA656:  ldx     #$01
@LA658:  stx     $06A9
        rts

; Once a decade: scrolls the long graph series
ShiftHistory100:
        lda     #$00
        sta     sim_tmp
        jsr     WramWriteEnable
        ldx     #$00
@LA665:  lda     $882A,x
        sta     $8829,x
        cmp     sim_tmp
        bcc     @LA671
        sta     sim_tmp
@LA671:  lda     $8834,x
        sta     $8833,x
        cmp     sim_tmp
        bcc     @LA67D
        sta     sim_tmp
@LA67D:  lda     $883E,x
        sta     $883D,x
        cmp     sim_tmp
        bcc     @LA689
        sta     sim_tmp
@LA689:  lda     $8848,x
        sta     $8847,x
        lda     $8852,x
        sta     $8851,x
        lda     $885C,x
        sta     $885B,x
        inx
        cpx     #$09
        bne     @LA665
        lda     sim_tmp
        sta     $06C8
        lda     $87F6
        sta     $8832
        lda     $8800
        sta     $883C
        lda     $880A
        sta     $8846
        lda     $8814
        sta     $8850
        lda     $881E
        sta     $885A
        lda     $8828
        sta     $8864
        jmp     WramWriteDisable

; Collects taxes and pays for roads, rails, police and fire
YearlyBudget:
        lda     #$00
        sta     $0135
        lda     tax_rate_total
        sta     shared_tmp_a
        lda     tax_rate_total+1
        sta     $06CD
        lda     #$00
        sta     tax_rate_total
        sta     tax_rate_total+1
        lda     budget_due
        beq     @LA6EB
        rts

@LA6EB:  lda     rail_count+1
        sta     sim_tmp+1
        lda     rail_count
        asl     a
        rol     sim_tmp+1
        clc
        adc     road_count
        sta     sim_tmp
        lda     sim_tmp+1
        adc     road_count+1
        sta     sim_tmp+1
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        ldy     difficulty
        lda     DifficultyTaxHi,y
        pha
        ldy     difficulty
        lda     DifficultyTaxLo,y
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     $063D
        pla
        sta     $063E
        pla
        lda     police_count
        pha
        lda     #$64
        pha
        jsr     Multiply8x8
        pla
        sta     $0650
        pla
        sta     $0651
        lda     fire_station_count
        pha
        lda     #$64
        pha
        jsr     Multiply8x8
        pla
        sta     $0652
        pla
        sta     $0653
        lda     $0681
        pha
        lda     #$32
        pha
        jsr     Multiply8x8
        pla
        sta     $0654
        pla
        sta     $0655
        lda     $0673
        pha
        lda     $0672
        pha
        lda     avg_land_value+1
        pha
        lda     avg_land_value
        pha
        jsr     Multiply16x16
        pla
        pla
        tax
        pla
        tay
        pla
        tya
        pha
        txa
        pha
        ldy     difficulty
        lda     DifficultyCostHi,y
        pha
        lda     DifficultyCostLo,y
        pha
        jsr     Multiply16x16
        pla
        pla
        tax
        pla
        tay
        pla
        tya
        pha
        txa
        pha
        lda     #$B6
        pha
        jsr     Multiply16x8
        pla
        lda     $06CD
        pha
        lda     shared_tmp_a
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     budget_income
        pla
        sta     budget_income+1
        pla
        sta     budget_income+2
        lda     $0672
        ora     $0673
        bne     @LA7BF
        lda     #$0F
        sta     police_funding
        sta     fire_funding
        rts

@LA7BF:  lda     #$01
        sta     budget_due
        sta     main_thread_busy
@LA7C7:  lda     budget_due
        bne     @LA7C7
        lda     funds
        clc
        adc     budget_income
        sta     funds
        lda     funds+1
        adc     budget_income+1
        sta     funds+1
        bcc     @LA7E4
        inc     funds+2
@LA7E4:  lda     funds
        sec
        sbc     $063F
        sta     funds
        lda     funds+1
        sbc     $0640
        sta     funds+1
        bcs     @LA7FC
        dec     funds+2
@LA7FC:  lda     funds
        sec
        sbc     $0643
        sta     funds
        lda     funds+1
        sbc     $0644
        sta     funds+1
        bcs     @LA814
        dec     funds+2
@LA814:  lda     funds
        sec
        sbc     $0641
        sta     funds
        lda     funds+1
        sbc     $0642
        sta     funds+1
        bcs     @LA82C
        dec     funds+2
@LA82C:  lda     funds
        sec
        sbc     $0645
        sta     funds
        lda     funds+1
        sbc     $0646
        sta     funds+1
        bcs     @LA844
        dec     funds+2
@LA844:  lda     loan_payments_left
        beq     @LA86C
        dec     loan_payments_left
        bne     @LA856
        lda     loan_flags
        and     #$BF
        sta     loan_flags
@LA856:  lda     funds
        sec
        sbc     #$F4
        sta     funds
        lda     funds+1
        sbc     #$01
        sta     funds+1
        bcs     @LA86C
        dec     funds+2
@LA86C:  lda     budget_income
        sec
        sbc     $063D
        sta     sim_tmp
        lda     budget_income+1
        sbc     $063E
        sta     sim_tmp+1
        lda     sim_tmp
        sec
        sbc     $0652
        sta     sim_tmp
        lda     sim_tmp+1
        sbc     $0653
        sta     sim_tmp+1
        lda     sim_tmp
        sec
        sbc     $0650
        sta     $0135
        lda     sim_tmp+1
        sbc     $0651
        sta     $0136
        lda     $063D
        ora     $063E
        bne     @LA8A9
        lda     #$20
        bne     @LA8D7
@LA8A9:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     $063F
        sta     sim_tmp+1
        lda     $0640
        sta     sim_tmp+2
        lda     $063D
        sta     sim_tmp+4
        lda     $063E
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$21
        pha
        jsr     Multiply16x8
        pla
        pla
        tax
        pla
        txa
@LA8D7:  sta     road_funding
        lda     $0650
        ora     $0651
        bne     @LA8E6
        lda     #$0F
        bne     @LA914
@LA8E6:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     $0641
        sta     sim_tmp+1
        lda     $0642
        sta     sim_tmp+2
        lda     $0650
        sta     sim_tmp+4
        lda     $0651
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp
        ldy     sim_tmp+1
        beq     @LA90B
        lda     #$FF
@LA90B:  pha
        lda     #$10
        pha
        jsr     Multiply8x8
        pla
        pla
@LA914:  sta     police_funding
        lda     $0652
        ora     $0653
        bne     @LA923
        lda     #$0F
        bne     @LA951
@LA923:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     $0643
        sta     sim_tmp+1
        lda     $0644
        sta     sim_tmp+2
        lda     $0652
        sta     sim_tmp+4
        lda     $0653
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp
        ldy     sim_tmp+1
        beq     @LA948
        lda     #$FF
@LA948:  pha
        lda     #$10
        pha
        jsr     Multiply8x8
        pla
        pla
@LA951:  sta     fire_funding
        rts

DifficultyTaxLo:
        .byte   $B3,$E6,$33
DifficultyTaxHi:
        .byte   $00,$00,$01
DifficultyCostLo:
        .byte   $66,$33,$CC
DifficultyCostHi:
        .byte   $01,$01,$00
; Yearly evaluation: assessed value, population, problems, score and poll
EvaluateCity:
        lda     $0672
        ora     $0673
        beq     @LA97B
        jsr     AssessCityValue
        jsr     UpdatePopulationClass
        jsr     SurveyProblems
        jsr     UpdateCityScore
        jsr     PollApproval
        jmp     @LA97E

@LA97B:  jsr     ClearEvaluation
@LA97E:  lda     #$01
        rts

ClearEvaluation:
        lda     #$00
        sta     $065B
        sta     $065C
        sta     population
        sta     population+1
        sta     population+2
        sta     $0660
        sta     $0661
        sta     $0662
        sta     $06B6
        sta     $06B7
        sta     $06B8
        sta     $0663
        sta     $0666
        sta     $0667
        lda     #$F4
        sta     city_score
        lda     #$01
        sta     city_score+1
        rts

; Weighted sum of roads, rails and buildings into $0663-$0665
AssessCityValue:
        lda     road_count+1
        pha
        lda     road_count
        pha
        lda     #$05
        pha
        jsr     Multiply16x8
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        pla
        sta     sim_tmp+2
        lda     rail_count+1
        pha
        lda     rail_count
        pha
        lda     #$0A
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$03
        pha
        lda     #$E8
        pha
        lda     police_count
        clc
        adc     $067D
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$90
        pha
        lda     #$01
        pha
        lda     $067F
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$B8
        pha
        lda     #$0B
        pha
        lda     stadium_count
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$88
        pha
        lda     #$13
        pha
        lda     seaport_count
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$10
        pha
        lda     #$27
        pha
        lda     airport_count
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$B8
        pha
        lda     #$0B
        pha
        lda     coal_plant_count
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     sim_tmp
        pla
        adc     sim_tmp+1
        sta     sim_tmp+1
        pla
        adc     sim_tmp+2
        sta     sim_tmp+2
        lda     #$70
        pha
        lda     #$17
        pha
        lda     nuclear_plant_count
        pha
        jsr     Multiply16x8
        pla
        clc
        adc     sim_tmp
        sta     $0663
        pla
        adc     sim_tmp+1
        sta     $0664
        pla
        adc     sim_tmp+2
        sta     $0665
        rts

; Population change and city class ($05FF)
UpdatePopulationClass:
        lda     population
        sec
        sbc     $06B6
        sta     $0660
        lda     population+1
        sbc     $06B7
        sta     $0661
        lda     population+2
        sbc     $06B8
        sta     $0662
        lda     population
        sta     $06B6
        lda     population+1
        sta     $06B7
        lda     population+2
        sta     $06B8
        ldy     #$05
@LAAF0:  lda     population
        cmp     ClassThresholdLo,y
        lda     population+1
        sbc     ClassThresholdMid,y
        lda     population+2
        sbc     ClassThresholdHi,y
        bcs     @LAB07
        dey
        bpl     @LAAF0
@LAB07:  sty     city_class
        rts

; Populations 0, 2000, 10000, 50000, 100000, 500000 (24-bit)
ClassThresholdHi:
        .byte   $00,$00,$00,$00,$01,$07
ClassThresholdMid:
        .byte   $00,$07,$27,$C3,$86,$A1
ClassThresholdLo:
        .byte   $00,$D0,$10,$50,$A0,$20
; Ranks seven problems by a random survey; top four go to $066A/$066E
SurveyProblems:
        lda     avg_crime
        sta     shared_tmp_b
        lda     avg_crime+1
        and     #$7F
        sta     $06CF
        lda     avg_pollution
        sta     menu_cursor_timer
        lda     avg_pollution+1
        and     #$7F
        sta     menu_cursor_shown
        lda     avg_land_value+1
        pha
        lda     avg_land_value
        pha
        lda     #$A0
        pha
        jsr     Multiply16x8
        pla
        pla
        sta     menu_col
        pla
        sta     menu_row
        lda     tax_rate
        pha
        lda     #$0A
        pha
        jsr     Multiply8x8
        pla
        sta     $06D4
        pla
        sta     $06D5
        farcall_xy MeasureTraffic, $00, $FB
        lda     traffic_level
        sta     text_ptr
        lda     traffic_level+1
        sta     text_ptr+1
        jsr     ZoneBalanceProblem
        sta     text_word_pos
        jsr     Problem6Value
        sta     text_row
        lda     #$00
        sta     text_col
        sta     $06DB
        jsr     CastProblemVotes
        ldy     #$00
        tya
@LAB8F:  sta     $06DC,y
        iny
        cpy     #$07
        bne     @LAB8F
        ldx     #$00
@LAB99:  ldy     #$00
        sty     sim_tmp
@LAB9D:  lda     $06DC,y
        bne     @LABB7
        lda     $06E3,y
        cmp     sim_tmp
        bcc     @LABB7
        sta     sim_tmp
        sta     $066E,x
        tya
        sta     $066A,x
        lda     #$01
        sta     $06DC,y
@LABB7:  iny
        cpy     #$07
        bne     @LAB9D
        lda     sim_tmp
        bne     @LABC8
        lda     #$FF
        sta     $066E,x
        sta     $066A,x
@LABC8:  inx
        cpx     #$04
        bne     @LAB99
        rts

CastProblemVotes:
        ldy     #$00
        tya
@LABD1:  sta     $06E3,y
        iny
        cpy     #$07
        bne     @LABD1
        sta     sim_tmp+2
        sta     sim_tmp+3
        sta     sim_tmp+4
        sta     sim_tmp+5
@LABE1:  lda     #$01
        pha
        lda     #$90
        pha
        jsr     NextRandom
        pha
        jsr     Multiply16x8
        pla
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        lda     sim_tmp+2
        asl     a
        tax
        lda     sim_tmp
        cmp     shared_tmp_b,x
        lda     sim_tmp+1
        sbc     $06CF,x
        bcs     @LAC0C
        ldx     sim_tmp+2
        inc     $06E3,x
        inc     sim_tmp+3
@LAC0C:  inc     sim_tmp+2
        lda     sim_tmp+2
        cmp     #$07
        bcc     @LAC18
        lda     #$00
        sta     sim_tmp+2
@LAC18:  inc     sim_tmp+4
        bne     @LAC1E
        inc     sim_tmp+5
@LAC1E:  lda     sim_tmp+5
        cmp     #$02
        bcs     @LAC2A
        lda     sim_tmp+3
        cmp     #$64
        bcc     @LABE1
@LAC2A:  rts

; Residential count compared with commercial + industrial
ZoneBalanceProblem:
        lda     com_pop
        clc
        adc     ind_pop
        sta     sim_tmp
        lda     com_pop+1
        adc     ind_pop+1
        asl     sim_tmp
        rol     a
        asl     sim_tmp
        rol     a
        asl     sim_tmp
        rol     a
        sta     sim_tmp+1
        ora     sim_tmp
        bne     @LAC4C
        lda     #$00
        rts

@LAC4C:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     res_pop
        sta     sim_tmp+1
        lda     res_pop+1
        sta     sim_tmp+2
        jsr     Divide16
        lda     sim_tmp
        ldy     sim_tmp+1
        beq     @LAC67
        lda     #$FF
@LAC67:  rts

; 5 x $067D
Problem6Value:
        lda     $067D
        asl     a
        asl     a
        clc
        adc     $067D
        bcc     @LAC75
        lda     #$FF
@LAC75:  rts

; City score 0-1000 in $0600, averaged with last year's
UpdateCityScore:
        lda     city_score
        sta     $0668
        lda     city_score+1
        sta     $0669
        ldy     #$00
        sty     sim_tmp
        sty     sim_tmp+1
        sty     sim_tmp+2
        sty     sim_tmp+3
        sty     sim_tmp+4
@LAC8E:  lda     shared_tmp_b,y
        clc
        adc     sim_tmp
        sta     sim_tmp
        lda     $06CF,y
        adc     sim_tmp+1
        sta     sim_tmp+1
        iny
        cpy     #$07
        bne     @LAC8E
        lda     #$03
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp+1
        beq     @LACB1
        lda     #$FF
        sta     sim_tmp
@LACB1:  lda     #$00
        sta     sim_tmp+1
        lda     sim_tmp
        eor     #$FF
        clc
        adc     #$01
        asl     a
        rol     sim_tmp+1
        asl     a
        rol     sim_tmp+1
        lda     sim_tmp
        cmp     #$E8
        lda     sim_tmp+1
        sbc     #$03
        bcc     @LACD4
        lda     #$E8
        sta     sim_tmp
        lda     #$03
        sta     sim_tmp+1
@LACD4:  lda     $06AE
        beq     @LACDC
        jsr     ScaleScore85
@LACDC:  lda     $06AF
        beq     @LACE4
        jsr     ScaleScore85
@LACE4:  lda     $06B0
        beq     @LACEC
        jsr     ScaleScore85
@LACEC:  lda     road_funding
        cmp     #$20
        beq     @LAD0A
        lda     sim_tmp
        clc
        adc     #$20
        sta     sim_tmp
        bcc     @LACFE
        inc     sim_tmp+1
@LACFE:  lda     sim_tmp
        sec
        sbc     road_funding
        sta     sim_tmp
        bcs     @LAD0A
        dec     sim_tmp+1
@LAD0A:  lda     police_funding
        cmp     #$0F
        bcs     @LAD14
        jsr     ScaleScoreByFunding
@LAD14:  lda     fire_funding
        cmp     #$0F
        bcs     @LAD1E
        jsr     ScaleScoreByFunding
@LAD1E:  lda     res_demand
        cmp     #$40
        bvc     @LAD28
        jsr     ScaleScore85
@LAD28:  lda     com_demand
        cmp     #$40
        bvc     @LAD32
        jsr     ScaleScore85
@LAD32:  lda     ind_demand
        cmp     #$40
        bvc     @LAD3C
        jsr     ScaleScore85
@LAD3C:  lda     population
        ora     population+1
        ora     population+2
        beq     @LAD6A
        lda     $0660
        ora     $0661
        ora     $0662
        beq     @LAD6A
        lda     population
        cmp     $0660
        bne     @LAD6D
        lda     population+1
        cmp     $0661
        bne     @LAD6D
        lda     population+2
        cmp     $0662
        bne     @LAD6D
@LAD6A:  jmp     @LADF9

@LAD6D:  lda     $0662
        bmi     @LADAE
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$00
        sta     sim_tmp+3
        lda     $0660
        sta     sim_tmp
        lda     $0661
        sta     sim_tmp+1
        lda     $0662
        sta     sim_tmp+2
        lda     population+1
        sta     sim_tmp+4
        lda     population+2
        sta     sim_tmp+5
        jsr     Divide16
        inc     sim_tmp+1
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     sim_tmp+2
        pla
        sta     sim_tmp+3
        pla
        jmp     @LADF9

@LADAE:  lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$00
        sta     sim_tmp+3
        lda     #$00
        sec
        sbc     $0660
        sta     sim_tmp
        lda     #$00
        sbc     $0661
        sta     sim_tmp+1
        lda     #$00
        sbc     $0662
        sta     sim_tmp+2
        lda     population+1
        sta     sim_tmp+4
        lda     population+2
        sta     sim_tmp+5
        jsr     Divide16
        lda     #$01
        sec
        sbc     sim_tmp+1
        sta     sim_tmp+1
        lda     #$00
        sbc     sim_tmp
        sta     sim_tmp
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     sim_tmp+2
        pla
        sta     sim_tmp+3
        pla
@LADF9:  lda     sim_tmp+1
        bpl     @LAE05
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
        beq     @LAE17
@LAE05:  lda     sim_tmp
        cmp     #$E8
        lda     sim_tmp+1
        sbc     #$03
        bcc     @LAE17
        lda     #$E8
        sta     sim_tmp
        lda     #$03
        sta     sim_tmp+1
@LAE17:  lda     city_score
        clc
        adc     sim_tmp
        sta     city_score
        lda     city_score+1
        adc     sim_tmp+1
        lsr     a
        sta     city_score+1
        ror     city_score
        lda     city_score
        sec
        sbc     $0668
        sta     $0666
        lda     city_score+1
        sbc     $0669
        sta     $0667
        rts

; tmp = tmp x $D9 / 256 (about 85%)
ScaleScore85:
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$D9
        pha
        jsr     Multiply16x8
        pla
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        rts

ScaleScoreByFunding:
        clc
        adc     #$F1
        tax
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        txa
        pha
        jsr     Multiply16x8
        pla
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        rts

; 100 random votes against the score: yes in $065B, no in $065C
PollApproval:
        lda     #$00
        sta     $065B
        sta     $065C
        ldy     #$64
@LAE75:  lda     #$03
        pha
        lda     #$E8
        pha
        jsr     NextRandom
        pha
        jsr     Multiply16x8
        pla
        pla
        sta     sim_tmp
        pla
        sta     sim_tmp+1
        lda     sim_tmp
        cmp     city_score
        lda     sim_tmp+1
        sbc     city_score+1
        bcs     @LAE9A
        inc     $065B
        bne     @LAE9D
@LAE9A:  inc     $065C
@LAE9D:  dey
        bne     @LAE75
        rts

; Scenario end, practice-game messages, advisor demands and milestones
CheckMessages:
        jsr     CheckScenarioEnd
        jsr     CheckPracticeMessages
        jsr     CheckAdvisors
        lda     banner_request
        bne     @LAED8
        lda     banner_number
        sta     $D9
        ldx     #$00
        ldy     #$00
@LAEB7:  lda     $060C,x
        sta     sim_tmp
@LAEBC:  lsr     sim_tmp
        bcs     @LAECB
        txa
        pha
        tya
        pha
        jsr     RunMilestoneCheck
        pla
        tay
        pla
        tax
@LAECB:  iny
        cpy     #$1B
        beq     @LAED8
        tya
        and     #$07
        bne     @LAEBC
        inx
        bne     @LAEB7
@LAED8:  rts

; Y = check number 0-26, jumps through MilestoneCheckLo/Hi
RunMilestoneCheck:
        lda     MilestoneCheckLo,y
        sta     sim_tmp+1
        lda     MilestoneCheckHi,y
        sta     sim_tmp+2
        jmp     (sim_tmp+1)

LAEE6:  rts

LAEE7:  tya
        tax
        dex
        jsr     ComparePopulation
        bcc     LAF46
        tya
        pha
        sty     city_class
        jsr     LogEvent
        pla
        tay
        jmp     MilestoneReached

LAEFC:  lda     traffic_level+1
        bmi     LAF46
        cmp     #$07
        bcc     LAF46
        ora     #$80
        sta     traffic_level+1
        jmp     QueueMessage

LAF0D:  lda     traffic_level+1
        bmi     LAF46
        cmp     #$02
        bcc     LAF46
        ora     #$80
        sta     traffic_level+1
        jmp     QueueMessage

LAF1E:  lda     avg_crime+1
        bmi     LAF46
        cmp     #$07
        bcc     LAF46
        ora     #$80
        sta     avg_crime+1
        jmp     QueueMessage

LAF2F:  rts

LAF30:  jsr     PresentListFull
        bne     LAF46
        lda     sim_year
        cmp     slot_due_year
        lda     sim_year+1
        sbc     slot_due_year+1
        bcc     LAF46
        jmp     MilestoneReached

LAF46:  rts

LAF47:  ldx     #$05
        jsr     ComparePopulation
        bcc     LAF46
        jmp     MilestoneReached

LAF51:  jsr     PresentListFull
        bne     LAF46
        ldx     #$06
        jsr     ComparePopulation
        bcc     LAF46
        jmp     MilestoneReached

LAF60:  jsr     PresentListFull
        bne     LAF46
        ldx     #$07
        jsr     ComparePopulation
        bcc     LAF46
        jmp     MilestoneReached

LAF6F:  jsr     PresentListFull
        bne     LAF46
        ldx     #$08
        jsr     ComparePopulation
        bcc     LAF46
        jmp     MilestoneReached

LAF7E:  jsr     PresentListFull
        bne     LAF46
        lda     seaport_count
        cmp     #$02
        bcc     LAF46
        jmp     MilestoneReached

LAF8D:  jsr     PresentListFull
        bne     LAF46
        lda     police_count
        cmp     #$0A
        bcc     LAF46
        jmp     MilestoneReached

LAF9C:  jsr     PresentListFull
        bne     LAF46
        lda     fire_station_count
        cmp     #$0A
        bcc     LAF46
        jmp     MilestoneReached

LAFAB:  jsr     PresentListFull
        bne     LAF46
        lda     sim_year
        cmp     #$76
        lda     sim_year+1
        sbc     #$07
        bcc     LAF46
        jmp     MilestoneReached

LAFBF:  jsr     PresentListFull
        bne     LB037
        lda     sim_year
        cmp     #$D0
        lda     sim_year+1
        sbc     #$07
        bcc     LB037
        jmp     MilestoneReached

LAFD3:  lda     sim_year
        cmp     #$9E
        bne     LB037
        lda     sim_year+1
        cmp     #$07
        bne     LB037
        beq     MilestoneReached
LAFE3:  jsr     PresentListFull
        bne     LB037
        lda     sim_year
        cmp     $0612
        lda     sim_year+1
        sbc     $0613
        bcc     LB037
        bcs     MilestoneReached
LAFF8:  jsr     PresentListFull
        bne     LB037
        lda     sim_year
        cmp     $0614
        lda     sim_year+1
        sbc     $0615
        bcc     LB037
        bcs     MilestoneReached
LB00D:  jsr     PresentListFull
        bne     LB037
        ldx     #$09
        jsr     ComparePopulation
        bcc     LB037
        bcs     MilestoneReached
LB01B:  jsr     PresentListFull
        bne     LB037
        lda     $0698
        cmp     #$C8
        bcc     LB037
        bcs     MilestoneReached
LB029:  jsr     PresentListFull
        bne     LB037
        lda     rail_count
        cmp     #$96
        bcc     LB037
        bcs     MilestoneReached
LB037:  rts

; Marks check Y done in $060C and queues its message
MilestoneReached:
        sty     banner_number
        tya
        lsr     a
        lsr     a
        lsr     a
        tax
        tya
        and     #$07
        tay
        lda     $060C,x
        ora     BitTable,y
        sta     $060C,x
        bne     LB050
QueueMessage:
        sty     banner_number
LB050:  cpy     $D9
        beq     @LB059
        lda     #$01
        sta     banner_request
@LB059:  pla
        pla
        pla
        pla
        rts

; Z clear if present slot 2 (slot 3 when $060C bit 2 is set) is taken; milestone checks then give no present
PresentListFull:
        ldx     #$02
        lda     $060C
        and     #$04
        beq     @LB069
        ldx     #$03
@LB069:  lda     building_slots,x
        beq     @LB071
        dey
        bpl     @LB069
@LB071:  rts

; Adds event Y with the current year to the 7-entry log at $061A
LogEvent:
        tya
        pha
        ldy     #$00
@LB076:  lda     event_log,y
        beq     @LB08F
        iny
        iny
        iny
        cpy     #$15
        bne     @LB076
        ldy     #$00
@LB084:  lda     event_log+3,y
        sta     event_log,y
        iny
        cpy     #$12
        bne     @LB084
@LB08F:  pla
        sta     event_log,y
        lda     sim_year
        sta     event_log+1,y
        lda     sim_year+1
        sta     event_log+2,y
        rts

; Carry set if population >= threshold X
ComparePopulation:
        lda     population
        cmp     MilestonePopLo,x
        lda     population+1
        sbc     MilestonePopMid,x
        lda     population+2
        sbc     MilestonePopHi,x
        rts

BitTable:
        .byte   $01,$02,$04,$08,$10,$20,$40,$80
MilestoneCheckLo:
        .byte   $E6,$E7,$E7,$E7,$E7,$E7,$FC,$0D
        .byte   $1E,$2F,$2F,$30,$47,$51,$60,$6F
        .byte   $7E,$8D,$9C,$AB,$BF,$D3,$E3,$F8
        .byte   $0D,$1B,$29
MilestoneCheckHi:
        .byte   $AE,$AE,$AE,$AE,$AE,$AE,$AE,$AF
        .byte   $AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF
        .byte   $AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF
        .byte   $B0,$B0,$B0
MilestonePopLo:
        .byte   $D0,$10,$50,$A0,$20,$F0,$C0,$90
        .byte   $40,$70
MilestonePopMid:
        .byte   $07,$27,$C3,$86,$A1,$49,$D4,$D0
        .byte   $0D,$11
MilestonePopHi:
        .byte   $00,$00,$00,$01,$07,$02,$01,$03
        .byte   $03,$01
; Drops the caller's return address and asks for message $EA
AdvisorRequest:
        pla
        pla
        lda     sim_tmp+4
        cmp     ticker_message
        beq     LB124
; A = advisor message: stores it in $053B, clears $053C, sets $0539 to $FF (no repeat check)
QueueAdvisorMessage:
        sta     ticker_message
        ldy     #$00
        sty     ticker_count
        dey
        sty     ticker_active
LB124:  rts

; In the scenario's last year, sets $059E to 1 (won) or 2 (lost)
CheckScenarioEnd:
        lda     start_type
        cmp     #$02
        bne     @LB197
        lda     $05A0
        cmp     sim_year
        bne     @LB197
        ldx     scenario
        bne     @LB142
        lda     city_class
        cmp     #$04
        bcc     @LB19C
        bcs     @LB198
@LB142:  dex
        bne     @LB153
        lda     traffic_level+1
        bne     @LB19C
        lda     traffic_level
        cmp     #$50
        bcs     @LB19C
        bcc     @LB198
@LB153:  dex
        bne     @LB164
        lda     avg_crime+1
        bne     @LB19C
        lda     avg_crime
        cmp     #$3C
        bcs     @LB19C
        bcc     @LB198
@LB164:  dex
        bne     @LB175
        lda     city_score
        cmp     #$F4
        lda     city_score+1
        sbc     #$01
        bcc     @LB19C
        bcs     @LB198
@LB175:  dex
        bne     @LB186
        lda     city_score
        cmp     #$F4
        lda     city_score+1
        sbc     #$01
        bcc     @LB19C
        bcs     @LB198
@LB186:  dex
        bne     @LB197
        lda     city_score
        cmp     #$F4
        lda     city_score+1
        sbc     #$01
        bcc     @LB19C
        bcs     @LB198
@LB197:  rts

@LB198:  lda     #$01
        bne     @LB19E
@LB19C:  lda     #$02
@LB19E:  sta     scenario_result
        lda     #$0B
        sta     front_end_state
        dec     $0583
        rts

; Start type 3: messages in January 1900 and 1901
CheckPracticeMessages:
        lda     start_type
        cmp     #$03
        bne     LB1FB
        lda     sim_pass
        and     #$03
        bne     LB1FB
        lda     sim_year+1
        cmp     #$07
        bne     LB1FB
        lda     sim_month
        cmp     #$01
        bne     LB1FB
        lda     sim_year
        cmp     #$6C
        bne     @LB1D1
        ldx     #$1B
        bne     LB1F4
@LB1D1:  cmp     #$6D
        bne     LB1FB
        ldx     #$1C
        bne     LB1F4
; Unreachable: would judge the practice city in January 1905
PracticeGoalCheck:
        lda     sim_year
        cmp     #$71
        bne     LB1FB
        ldx     #$1D
        lda     population+2
        bne     LB1F4
        lda     population
        cmp     #$30
        lda     population+1
        sbc     #$75
        bcs     LB1F4
        inx
LB1F4:  stx     banner_number
        lda     #$01
        sta     banner_request
LB1FB:  rts

; Runs the 16 advisor checks, starting from a random one
CheckAdvisors:
        lda     #$10
        jsr     RandomBelow
        sta     sim_tmp+5
        tay
@LB204:  sty     sim_tmp+4
        jsr     RunAdvisorCheck
        ldy     sim_tmp+4
        iny
        cpy     #$10
        bne     @LB212
        ldy     #$00
@LB212:  cpy     sim_tmp+5
        bne     @LB204
        rts

; $EA = check number 0-15
RunAdvisorCheck:
        lda     sim_tmp+4
        asl     a
        tay
        lda     AdvisorCheckTable,y
        sta     sim_tmp+2
        lda     AdvisorCheckTable+1,y
        sta     sim_tmp+3
        lda     $0675
        sta     sim_tmp
        lda     $0676
        sta     sim_tmp+1
        jmp     (sim_tmp+2)

AdvisorCheckTable:
        .byte   $52,$B2,$6B,$B2,$87,$B2,$A3,$B2
        .byte   $C1,$B2,$DE,$B2,$F2,$B2,$10,$B3
        .byte   $2E,$B3,$4C,$B3,$60,$B3,$74,$B3
        .byte   $75,$B3,$7F,$B3,$95,$B3,$AB,$B3
LB252:  lda     sim_tmp+1
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        sta     sim_tmp+1
        lda     sim_tmp
        cmp     res_zones
        lda     sim_tmp+1
        sbc     res_zones+1
        bcc     LB2C0
        jmp     AdvisorRequest

LB26B:  lda     sim_tmp+1
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        sta     sim_tmp+1
        lda     sim_tmp
        cmp     com_zones
        lda     sim_tmp+1
        sbc     com_zones+1
        bcc     LB2C0
        jmp     AdvisorRequest

LB287:  lda     sim_tmp+1
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        sta     sim_tmp+1
        lda     sim_tmp
        cmp     ind_zones
        lda     sim_tmp+1
        sbc     ind_zones+1
        bcc     LB2C0
        jmp     AdvisorRequest

LB2A3:  lda     $0675
        cmp     #$0A
        lda     $0676
        sbc     #$00
        bcc     LB2C0
        lda     road_count
        cmp     $0675
        lda     road_count+1
        sbc     $0676
        bcs     LB2C0
        jmp     AdvisorRequest

LB2C0:  rts

LB2C1:  lda     $0675
        cmp     #$32
        lda     $0676
        sbc     #$00
        bcc     LB2C0
        lda     rail_count
        cmp     $0675
        lda     rail_count+1
        sbc     $0676
        bcs     LB2C0
        jmp     AdvisorRequest

LB2DE:  lda     $0676
        bne     @LB2EA
        lda     $0675
        cmp     #$0A
        bcc     LB2C0
@LB2EA:  lda     shared_tmp_a
        bne     LB2C0
        jmp     AdvisorRequest

LB2F2:  lda     #$00
        sta     $06AE
        lda     res_pop
        cmp     #$F4
        lda     res_pop+1
        sbc     #$01
        bcc     LB2C0
        lda     stadium_count
        bne     LB2C0
        inc     $06AE
        lda     sim_tmp+4
        jmp     QueueAdvisorMessage

LB310:  lda     #$00
        sta     $06B0
        lda     ind_pop
        cmp     #$64
        lda     ind_pop+1
        sbc     #$00
        bcc     LB2C0
        lda     seaport_count
        bne     LB2C0
        inc     $06B0
        lda     sim_tmp+4
        jmp     QueueAdvisorMessage

LB32E:  lda     #$00
        sta     $06AF
        lda     com_pop
        cmp     #$96
        lda     com_pop+1
        sbc     #$00
        bcc     LB2C0
        lda     airport_count
        bne     LB3C1
        inc     $06AF
        lda     sim_tmp+4
        jmp     QueueAdvisorMessage

LB34C:  lda     $0672
        cmp     #$3C
        lda     $0673
        sbc     #$00
        bcc     LB3C1
        lda     fire_station_count
        bne     LB3C1
        jmp     AdvisorRequest

LB360:  lda     $0672
        cmp     #$3C
        lda     $0673
        sbc     #$00
        bcc     LB3C1
        lda     police_count
        bne     LB3C1
        jmp     AdvisorRequest

LB374:  rts

LB375:  lda     tax_rate
        cmp     #$0C
        bcc     LB3C1
        jmp     AdvisorRequest

LB37F:  lda     road_funding
        cmp     #$16
        bcs     LB3C1
        lda     road_count
        cmp     #$1E
        lda     road_count+1
        sbc     #$00
        bcc     LB3C1
        jmp     AdvisorRequest

LB395:  lda     fire_funding
        cmp     #$0B
        bcs     LB3C1
        lda     $0672
        cmp     #$14
        lda     $0673
        sbc     #$00
        bcc     LB3C1
        jmp     AdvisorRequest

LB3AB:  lda     police_funding
        cmp     #$0B
        bcs     LB3C1
        lda     $0672
        cmp     #$14
        lda     $0673
        sbc     #$00
        bcc     LB3C1
        jmp     AdvisorRequest

LB3C1:  rts

; Packed nametable for UnpackToVram (far-called from bank $01)
PackedScreenA:
        .byte   $00,$20,$01,$C7,$B3,$E4,$61,$DD
        .byte   $00,$A5,$3A,$A6,$00,$A7,$22,$DD
        .byte   $1C,$B5,$DF,$DF,$AA,$AF,$C9,$AF
        .byte   $C1,$AB,$DF,$AA,$8C,$AF,$C1,$C2
        .byte   $AC,$C9,$DF,$AA,$C1,$AF,$8C,$AC
        .byte   $AD,$C2,$8D,$DF,$DF,$B7,$85,$00
        .byte   $7F,$16,$BA,$BF,$D9,$BF,$D1,$BB
        .byte   $DF,$BA,$89,$BF,$D1,$D2,$BC,$D9
        .byte   $DF,$BA,$D1,$BF,$9C,$BC,$BD,$D2
        .byte   $9D,$86,$00,$9C,$29,$F9,$00,$99
        .byte   $2F,$F9,$84,$00,$9E,$01,$DC,$A0
        .byte   $23,$A1,$00,$A2,$85,$00,$E4,$85
        .byte   $00,$E4,$86,$00,$E3,$00,$DC,$85
        .byte   $00,$DE,$00,$B0,$63,$84,$01,$B2
        .byte   $B0,$63,$8C,$01,$B2,$B0,$63,$C4
        .byte   $02,$B2,$DC,$B0,$63,$80,$00,$B2
        .byte   $87,$00,$FD,$63,$94,$01,$B2,$B0
        .byte   $63,$9C,$01,$B2,$B0,$63,$D4,$02
        .byte   $B2,$DC,$B0,$63,$90,$88,$01,$1C
        .byte   $63,$A4,$01,$B2,$B0,$63,$AC,$01
        .byte   $B2,$B0,$63,$E4,$02,$B2,$DC,$B0
        .byte   $63,$A0,$88,$01,$1C,$63,$B4,$01
        .byte   $B2,$B0,$63,$BC,$01,$B2,$B0,$63
        .byte   $F4,$02,$B2,$DC,$B0,$63,$B0,$87
        .byte   $01,$1C,$00,$C0,$23,$C1,$00,$C2
        .byte   $85,$01,$84,$85,$01,$84,$86,$01
        .byte   $83,$86,$00,$FD,$62,$CD,$62,$D3
        .byte   $03,$DC,$DC,$28,$F3,$22,$DC,$63
        .byte   $FC,$01,$DC,$DC,$63,$9C,$01,$A9
        .byte   $AA,$86,$00,$FD,$03,$DC,$DC,$C7
        .byte   $D6,$23,$DC,$01,$C7,$9B,$84,$01
        .byte   $C8,$00,$85,$24,$DC,$03,$0F,$AC
        .byte   $DC,$DC,$86,$00,$FD,$64,$D7,$01
        .byte   $D1,$DC,$63,$F4,$01,$DC,$DC,$63
        .byte   $F8,$23,$DC,$04,$AD,$AE,$DC,$DC
        .byte   $DC,$F0,$26,$00,$DE,$63,$C0,$01
        .byte   $B2,$B0,$63,$C8,$01,$B2,$B0,$63
        .byte   $CC,$02,$B2,$DC,$B0,$23,$88,$88
        .byte   $01,$1C,$63,$D0,$01,$B2,$B0,$63
        .byte   $D8,$01,$B2,$B0,$63,$DC,$8F,$02
        .byte   $35,$63,$E0,$01,$B2,$B0,$63,$E8
        .byte   $01,$B2,$B0,$63,$EC,$8F,$02,$35
        .byte   $63,$F0,$01,$B2,$B0,$63,$F8,$01
        .byte   $B2,$B0,$63,$FC,$06,$B2,$DC,$B0
        .byte   $88,$88,$88,$88,$F0,$27,$01,$7C
        .byte   $00,$DC,$63,$8C,$83,$01,$F7,$02
        .byte   $AF,$D6,$DC,$63,$2B,$03,$60,$61
        .byte   $DC,$DC,$63,$C3,$00,$DC,$89,$01
        .byte   $BD,$00,$AB,$84,$01,$D5,$00,$7C
        .byte   $84,$01,$D5,$00,$6E,$29,$DC,$86
        .byte   $01,$BE,$63,$D6,$07,$DC,$DC,$85
        .byte   $86,$88,$89,$DC,$DC,$63,$F0,$8F
        .byte   $02,$F5,$06,$DA,$DB,$CE,$CF,$DC
        .byte   $DC,$8A,$62,$9D,$06,$DC,$DC,$DC
        .byte   $F4,$F5,$F6,$F7,$8B,$02,$F6,$00
        .byte   $C5,$3A,$C6,$00,$C7,$E4,$60,$DD
        .byte   $32,$FF,$00,$42,$22,$00,$87,$03
        .byte   $CF,$0F,$FF,$81,$24,$18,$42,$00
        .byte   $00,$00,$00,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$8F,$03,$DF,$00,$FF,$E4
        .byte   $61,$81,$3C,$CA,$83,$04,$5F,$01
        .byte   $01,$01,$25,$00,$02,$01,$00,$01
        .byte   $86,$04,$86,$00,$00,$84,$04,$8C
        .byte   $22,$01,$9F,$04,$7E,$84,$04,$7E
        .byte   $29,$80,$00,$01,$2F,$80,$04,$CA
        .byte   $81,$81,$81,$CA,$3A,$01,$86,$04
        .byte   $7E,$23,$53,$85,$05,$03,$87,$05
        .byte   $03,$04,$01,$53,$53,$53,$53,$9F
        .byte   $04,$FC,$F0,$3F,$04,$FC,$01,$01
        .byte   $01,$F0,$25,$04,$DE,$25,$06,$01
        .byte   $01,$01,$83,$05,$A8,$00,$01,$23
        .byte   $03,$07,$01,$01,$06,$06,$06,$06
        .byte   $06,$06,$88,$05,$7D,$08,$06,$06
        .byte   $01,$01,$01,$01,$06,$06,$01,$88
        .byte   $05,$C3,$02,$01,$06,$06,$8F,$05
        .byte   $9B,$10,$06,$06,$06,$06,$01,$01
        .byte   $03,$03,$03,$03,$01,$01,$01,$01
        .byte   $06,$06,$01,$F0,$27,$05,$7C,$F0
        .byte   $9F,$05,$04,$00,$01,$23,$02,$86
        .byte   $05,$AF,$25,$05,$06,$01,$01,$06
        .byte   $06,$06,$06,$01,$9B,$05,$BD,$91
        .byte   $06,$B9,$09,$02,$02,$02,$02,$01
        .byte   $01,$03,$03,$03,$03,$9B,$06,$F5
        .byte   $8C,$07,$10,$00,$CA,$F0,$22,$04
        .byte   $5F,$E4,$5D,$81,$32,$00,$87,$07
        .byte   $BF,$84,$07,$BF,$0B,$42,$18,$24
        .byte   $81,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$8F,$07,$DC,$23,$00,$FF
; Packed nametable for UnpackToVram (far-called from bank $01)
PackedScreenB:
        .byte   $00,$20,$01,$86,$B6,$E5,$E1,$DD
        .byte   $00,$60,$39,$61,$00,$62,$23,$DD
        .byte   $01,$66,$C0,$4A,$C1,$0C,$03,$C1
        .byte   $C1,$C2,$67,$84,$01,$FE,$19,$D0
        .byte   $31,$1C,$32,$1C,$33,$1C,$34,$1C
        .byte   $35,$1C,$36,$1C,$37,$1C,$38,$1C
        .byte   $39,$1C,$30,$1C,$7D,$1C,$43,$4C
        .byte   $D2,$85,$02,$1D,$00,$3A,$49,$2A
        .byte   $3C,$04,$2A,$4E,$2A,$2A,$3D,$86
        .byte   $02,$1D,$13,$51,$1C,$57,$1C,$45
        .byte   $1C,$52,$1C,$54,$1C,$59,$1C,$55
        .byte   $1C,$49,$1C,$4F,$1C,$50,$1C,$23
        .byte   $DD,$9A,$02,$3C,$00,$29,$23,$E1
        .byte   $00,$E2,$86,$02,$1D,$18,$41,$1C
        .byte   $53,$1C,$44,$1C,$46,$1C,$47,$1C
        .byte   $48,$1C,$4A,$1C,$4B,$1C,$4C,$1C
        .byte   $3A,$1A,$C1,$C1,$C1,$C1,$C2,$99
        .byte   $02,$3D,$00,$1D,$63,$A1,$86,$02
        .byte   $3C,$14,$D0,$5A,$1C,$58,$1C,$43
        .byte   $1C,$56,$1C,$42,$1C,$4E,$1C,$4D
        .byte   $1C,$2C,$1C,$2E,$1C,$2D,$1C,$63
        .byte   $B1,$86,$02,$3C,$00,$E0,$49,$E1
        .byte   $2C,$89,$02,$98,$00,$63,$39,$64
        .byte   $00,$65,$E4,$81,$DD,$2B,$FF,$23
        .byte   $00,$8F,$03,$C0,$9B,$03,$C4,$23
        .byte   $FF,$E5,$E1,$86,$3B,$06,$05,$86
        .byte   $86,$86,$86,$06,$06,$4A,$06,$07
        .byte   $89,$05,$FA,$49,$0B,$07,$03,$8B
        .byte   $07,$8B,$8B,$86,$05,$FC,$39,$07
        .byte   $86,$05,$FD,$49,$8B,$07,$23,$89
        .byte   $9B,$06,$3C,$04,$06,$06,$06,$06
        .byte   $06,$9A,$06,$5D,$03,$06,$06,$06
        .byte   $06,$9B,$06,$3C,$23,$CA,$9B,$06
        .byte   $9C,$03,$CA,$CA,$CA,$CA,$9C,$05
        .byte   $FC,$04,$06,$06,$06,$06,$06,$F0
        .byte   $23,$05,$DE,$E4,$7D,$86,$27,$00
        .byte   $07,$FF,$FF,$FF,$FF,$00,$00,$00
        .byte   $00,$8F,$07,$C0,$93,$07,$CC,$8B
        .byte   $07,$C0,$FF
; Not used; looks like leftover data
Bank0A_Filler:
        .byte   $00,$04,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FE
        .byte   $FF,$EF,$FF,$FE,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$7F,$FF,$00,$01,$00,$00
        .byte   $00,$88,$02,$01,$40,$00,$80,$00
        .byte   $00,$00,$20,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00

; Labels other banks may use (they are auto-imported there).

.segment "BANK0A_SOUND"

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
; Sound effect routine, jumped to from bank $00
Sfx9800:
        sty     sfx_current
        lda     #$0A
        sta     sfx_timer
        jsr     SilenceForSfx
        lda     #$01
        sta     TRI_LINEAR
        lda     #$88
        sta     SQ2_VOL
        lda     #$D7
        sta     SQ2_SWEEP
Sfx9818:
        ldy     sfx_timer
        lda     Sfx9800TriNotes,y
        jsr     PlayNoteTri
        ldy     sfx_timer
        lda     Sfx9800Sq2Notes,y
        jsr     PlayNoteSq2
        dec     sfx_timer
        bne     Sfx9800TriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before Sfx9800Sq2Notes; read with Y = 1-10, so the triangle notes are that table one byte earlier
Sfx9800TriNotes:
        rts

Sfx9800Sq2Notes:
        .byte   $02,$3E,$3A,$36,$46,$3C,$02,$46
        .byte   $46,$3C,$34,$34
; Never reached: its jump pair in bank $00 ($A4A9) is past the last request bit
Sfx9840:
        jsr     SfxDone
        sty     sfx_current
        lda     $FD
        bne     @L984D
        lda     #$14
        sta     $FD
@L984D:  lda     #$C6
        sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
; Never reached (see Sfx9840)
Sfx9857:
        lda     $FD
        asl     a
        asl     a
        asl     a
        asl     a
        bcs     @L9861
        eor     #$F0
@L9861:  sta     SQ2_LO
        lda     #$08
        sta     SQ2_HI
        dec     $FD
        dec     $FD
        bne     @L9876
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
@L9876:  rts

Sfx9877:
        jsr     SilenceForSfx
        sty     sfx_current
        lda     #$14
        sta     sfx_timer
Sfx9880:
        lda     #$07
        sta     TRI_LINEAR
        ldy     sfx_timer
        lda     Sfx9877TriNotes,y
        jsr     PlayNoteTri
        dec     sfx_timer
        bne     Sfx9877TriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before 20 triangle notes; read with Y = 1-20
Sfx9877TriNotes:
        rts

        .byte   $02,$68,$68,$68,$02,$18,$18,$18
        .byte   $02,$0E,$0E,$0E,$02,$08,$08,$08
        .byte   $02,$04,$04,$04
Sfx98AD:
        jsr     SilenceForSfx
        sty     sfx_current
        lda     #$14
        sta     sfx_timer
        lda     #$07
        sta     TRI_LINEAR
Sfx98BB:
        ldy     sfx_timer
        lda     Sfx98ADTriNotes,y
        jsr     PlayNoteTri
        dec     sfx_timer
        bne     Sfx98ADTriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before 20 triangle notes; read with Y = 1-20
Sfx98ADTriNotes:
        rts

        .byte   $02,$16,$16,$16,$02,$1A,$1A,$1A
        .byte   $02,$6C,$6C,$6C,$02,$74,$74,$74
        .byte   $02,$76,$76,$76
; Starts or continues the effect whose bit is set in $F2
SfxDispatch:
        ldy     sfx2_request
        tya
        cmp     #$30
        beq     @L9953
        lda     sfx2_current
        cmp     #$30
        beq     @L9956
        lsr     sfx2_request
        bcs     @L9929
        lsr     a
        bcs     @L992C
        lsr     sfx2_request
        bcs     Sfx2_02Start
        lsr     a
        bcs     Sfx2_02Step
        lsr     sfx2_request
        bcs     @L992F
        lsr     a
        bcs     @L9932
        lsr     sfx2_request
        bcs     @L9935
        lsr     a
        bcs     @L9938
        lsr     sfx2_request
        bcs     @L993B
        lsr     a
        bcs     @L993E
        lsr     sfx2_request
        bcs     @L9941
        lsr     a
        bcs     @L9944
        lsr     sfx2_request
        bcs     @L9947
        lsr     a
        bcs     @L994A
        lsr     sfx2_request
        bcs     @L994D
        lsr     a
        bcs     @L9950
        rts

@L9929:  jmp     Sfx2_01Start

@L992C:  jmp     Sfx2_01Step

@L992F:  jmp     Sfx2_04Start

@L9932:  jmp     Sfx2_04Step

@L9935:  jmp     Sfx2_08Start

@L9938:  jmp     Sfx2_08Step

@L993B:  jmp     Sfx2_10Start

@L993E:  jmp     Sfx2_10Step

@L9941:  jmp     Sfx2_20Start

@L9944:  jmp     Sfx2_20Step

@L9947:  jmp     Sfx2_40Start

@L994A:  jmp     Sfx2_40Step

@L994D:  jmp     Sfx2_80Start

@L9950:  jmp     Sfx2_80Step

@L9953:  jmp     Sfx2_30Start

@L9956:  jmp     Sfx2_30Step

; sfx2 bit 1: plays the DMC sample at $C000. Not in the candidate list (branch target)
Sfx2_02Start:
        sty     sfx2_current
        jsr     SilenceForSample
        lda     #$00
        sta     DMC_START
        lda     #$FF
        sta     DMC_LEN
        lda     #$0C
        sta     DMC_FREQ
        lda     APUSTATUS
        and     #$09
        ldx     sound_flags
        bmi     @L9978
        ora     #$10
@L9978:  sta     APUSTATUS
; Not in the candidate list (branch target)
Sfx2_02Step:
        lda     APUSTATUS
        and     #$10
        bne     @L998E
        ora     #$0F
        sta     APUSTATUS
        jsr     SilenceForSample
        lda     #$00
        sta     sfx2_current
@L998E:  rts

; sfx2 bit 0: plays the DMC sample at $D000
Sfx2_01Start:
        sty     sfx2_current
        jsr     SilenceForSample
        lda     #$40
        sta     DMC_START
        lda     #$DF
        sta     DMC_LEN
        lda     #$0D
        sta     DMC_FREQ
        lda     APUSTATUS
        and     #$09
        ldx     sound_flags
        bmi     @L99AE
        ora     #$19
@L99AE:  sta     APUSTATUS
; Waits for the sample to end, then restores the channels
Sfx2_01Step:
        lda     APUSTATUS
        and     #$10
        bne     @L99C4
        ora     #$0F
        sta     APUSTATUS
        jsr     SilenceForSample
        lda     #$00
        sta     sfx2_current
@L99C4:  rts

; sfx2 bit 2: falling noise, 122 frames
Sfx2_04Start:
        sty     sfx2_current
        lda     #$7A
        sta     sfx2_timer
        jsr     SilenceForSfx
Sfx2_04Step:
        ldy     sfx2_timer
        lda     Sfx2_04Periods,y
        ora     #$0C
        sta     NOISE_LO
        lda     sfx2_timer
        lsr     a
        lsr     a
        lsr     a
        and     #$1F
        ora     #$18
        sta     NOISE_VOL
        lda     #$18
        sta     NOISE_HI
        dec     sfx2_timer
        bne     Sfx2_04Periods
        jsr     SilenceForSfx
        lda     #$00
        sta     sfx2_current
        lda     #$10
        sta     NOISE_VOL
; The RTS before Sfx2_30Noise; read with Y = 1-122, so it runs on into Sfx2_30Start's code
Sfx2_04Periods:
        rts

; Per 4 frames: high nibble = noise period, low nibble = volume
Sfx2_30Noise:
        .byte   $10,$63,$63,$93,$74,$B5,$A6,$97
        .byte   $87,$78,$68,$59,$59,$4A,$4A,$3B
        .byte   $3C,$3D,$2D,$2E,$2F,$1F,$2E,$2D
        .byte   $2C,$2B,$3B,$3A,$49,$48,$58,$67
        .byte   $77,$86,$95,$A5,$B4,$54,$54,$63
        .byte   $63
; Request exactly $30 (bits 4 and 5): 160-frame noise effect (tornado)
Sfx2_30Start:
        sty     sfx2_current
        lda     #$A0
        sta     sfx2_timer
Sfx2_30Step:
        lda     sfx2_timer
        lsr     a
        lsr     a
        tay
        lda     Sfx2_30Noise,y
        ora     #$10
        sta     NOISE_VOL
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     NOISE_LO
        lda     #$18
        sta     NOISE_HI
        dec     sfx2_timer
        bne     @L9A4A
        lda     #$00
        sta     sfx2_current
@L9A4A:  rts

; sfx2 bit 3: 10-frame noise burst
Sfx2_08Start:
        sty     sfx2_current
        lda     #$0A
        sta     sfx2_timer
        jsr     SilenceForSfx
Sfx2_08Step:
        ldy     sfx2_timer
        lda     Sfx2_08Vols,y
        ldx     Sfx2_08Periods,y
        sta     NOISE_VOL
        stx     NOISE_LO
        lda     #$08
        sta     NOISE_HI
        dec     sfx2_timer
        bne     Sfx2_08Vols
        jsr     SfxDone
        lda     #$00
        sta     sfx2_current
; The RTS before the noise volumes; read with Y = 1-10
Sfx2_08Vols:
        rts

        .byte   $01,$02,$00,$03,$01,$00,$03,$01
        .byte   $00
; Noise periods, read with Y = 1-10
Sfx2_08Periods:
        .byte   $03,$0F,$0F,$0E,$0E,$0F,$0F,$0F
        .byte   $0F,$0F,$8F
; sfx2 bit 4: 64-frame triangle and pulse 2 tone
Sfx2_10Start:
        jsr     SilenceForSfx
        sty     sfx2_current
        lda     #$40
        sta     sfx2_timer
        lda     #$7F
        sta     SQ2_SWEEP
; Pauses while a bank $00 effect plays (sfx_timer)
Sfx2_10Step:
        lda     sfx_timer
        bne     @L9AB1
        ldy     sfx2_timer
        lda     Sfx2_10TriLinear,y
        sta     TRI_LINEAR
        lda     Sfx2_10Sq2Vol,y
        sta     SQ2_VOL
        lda     #$28
        jsr     PlayNoteTri
        lda     #$38
        jsr     PlayNoteSq2
@L9AB1:  dec     sfx2_timer
        bne     Sfx2_10TriLinear
        lda     #$00
        sta     sfx2_current
        jsr     SfxDone
; The RTS before the TRI_LINEAR values; read with Y = 1-64
Sfx2_10TriLinear:
        rts

        .byte   $01,$41,$41,$41,$42,$42,$43,$44
        .byte   $43,$44,$45,$44,$45,$46,$46,$46
        .byte   $45,$45,$44,$44,$43,$42,$41,$41
        .byte   $01,$41,$41,$41,$41,$00,$00,$00
        .byte   $00,$00,$00,$00,$41,$41,$41,$41
        .byte   $41,$42,$41,$42,$43,$42,$43,$44
        .byte   $43,$44,$45,$44,$45,$46,$46,$46
        .byte   $45,$45,$44,$44,$43,$42,$00
; SQ2_VOL values, read with Y = 1-64
Sfx2_10Sq2Vol:
        .byte   $41,$D8,$D8,$D8,$D8,$D7,$D7,$D7
        .byte   $D7,$D6,$D6,$D6,$D6,$D6,$D5,$D5
        .byte   $D5,$D5,$D4,$D4,$D4,$D4,$D3,$D2
        .byte   $D1,$D0,$D0,$D0,$D0,$D0,$D0,$D0
        .byte   $D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0
        .byte   $D0,$D8,$D8,$D8,$D8,$D7,$D7,$D7
        .byte   $D7,$D6,$D6,$D6,$D6,$D6,$D5,$D5
        .byte   $D5,$D5,$D4,$D4,$D4,$D4,$D3,$D2
        .byte   $D1
; sfx2 bit 5: 20-frame pulse 2 and triangle sweep
Sfx2_20Start:
        sty     sfx2_current
        lda     #$14
        sta     sfx2_timer
        jsr     SilenceForSfx
        lda     #$83
        sta     SQ2_VOL
        lda     #$9D
        sta     SQ2_SWEEP
        lda     #$01
        sta     TRI_LINEAR
        lda     #$FE
        sta     SQ2_LO
        sta     TRI_LO
        lda     #$08
        sta     SQ2_HI
        sta     TRI_HI
Sfx2_20Step:
        dec     sfx2_timer
        bne     @L9B70
        lda     #$00
        sta     sfx2_current
        jsr     SfxDone
@L9B70:  rts

; sfx2 bit 6: like Sfx2_20Start, 10 frames, lower pitch
Sfx2_40Start:
        sty     sfx2_current
        lda     #$0A
        sta     sfx2_timer
        jsr     SilenceForSfx
        lda     #$83
        sta     SQ2_VOL
        lda     #$9D
        sta     SQ2_SWEEP
        lda     #$01
        sta     TRI_LINEAR
        lda     #$FE
        sta     SQ2_LO
        sta     TRI_LO
        lda     #$09
        sta     SQ2_HI
        sta     TRI_HI
Sfx2_40Step:
        dec     sfx2_timer
        bne     @L9BA4
        lda     #$00
        sta     sfx2_current
        jsr     SfxDone
@L9BA4:  rts

; sfx2 bit 7: 21-frame pulse 2 and triangle note
Sfx2_80Start:
        sty     sfx2_current
        lda     #$15
        sta     sfx2_timer
        jsr     SilenceForSfx
        lda     #$01
        sta     TRI_LINEAR
        lda     #$83
        sta     SQ2_VOL
        lda     #$A1
        sta     SQ2_SWEEP
        lda     #$64
        jsr     PlayNoteTri
        lda     #$64
        jsr     PlayNoteSq2
Sfx2_80Step:
        dec     sfx2_timer
        bne     @L9BD2
        jsr     SfxDone
        lda     #$00
        sta     sfx2_current
@L9BD2:  rts

SoundFiller:
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF
; Seven 24-step volume envelopes for short notes (bank $00, GetEnvelope)
EnvelopesShort:
        .byte   $D0,$D0,$D0,$D1,$D1,$D1,$D1,$D2
        .byte   $D2,$D2,$D2,$D3,$D3,$D3,$D4,$D5
        .byte   $D6,$D7,$D6,$D6,$D6,$D5,$D5,$D4
        .byte   $90,$90,$90,$91,$91,$91,$92,$92
        .byte   $92,$92,$92,$93,$93,$93,$94,$95
        .byte   $96,$97,$96,$96,$96,$95,$95,$94
        .byte   $50,$50,$50,$50,$50,$51,$52,$52
        .byte   $52,$52,$52,$52,$53,$53,$53,$53
        .byte   $54,$95,$56,$56,$57,$97,$D7,$17
        .byte   $D0,$D0,$D1,$D1,$D2,$D2,$D2,$D2
        .byte   $D2,$D3,$D3,$D3,$D3,$D4,$D3,$D2
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $91,$91,$91,$91,$91,$91,$91,$91
        .byte   $91,$92,$92,$92,$92,$93,$93,$94
        .byte   $95,$96,$97,$97,$96,$94,$93,$91
        .byte   $50,$50,$50,$51,$51,$51,$51,$51
        .byte   $51,$51,$51,$51,$51,$51,$51,$51
        .byte   $51,$51,$52,$53,$54,$55,$56,$57
        .byte   $90,$90,$90,$91,$91,$91,$92,$92
        .byte   $92,$93,$93,$93,$93,$94,$93,$92
        .byte   $91,$91,$91,$91,$91,$91,$91,$91
; Seven 64-step volume envelopes for long notes
EnvelopesLong:
        .byte   $D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0
        .byte   $D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D2,$D2
        .byte   $D2,$D2,$D2,$D2,$D2,$D2,$D2,$D2
        .byte   $D2,$D2,$D2,$D2,$D2,$D2,$D2,$D2
        .byte   $D2,$D3,$D3,$D4,$D5,$D5,$D6,$D6
        .byte   $D7,$D7,$D7,$D7,$D7,$D7,$D7,$D7
        .byte   $90,$90,$90,$90,$90,$90,$90,$90
        .byte   $90,$90,$90,$90,$90,$90,$90,$90
        .byte   $90,$90,$90,$90,$90,$90,$90,$90
        .byte   $90,$90,$90,$90,$90,$90,$90,$90
        .byte   $91,$91,$91,$91,$91,$91,$91,$91
        .byte   $91,$92,$92,$92,$92,$93,$93,$93
        .byte   $94,$94,$94,$94,$95,$95,$95,$95
        .byte   $95,$96,$96,$97,$97,$97,$96,$94
        .byte   $50,$50,$50,$51,$51,$51,$51,$51
        .byte   $51,$51,$51,$51,$51,$51,$51,$51
        .byte   $51,$51,$51,$51,$51,$51,$51,$51
        .byte   $51,$51,$51,$51,$51,$51,$51,$51
        .byte   $51,$51,$51,$51,$51,$51,$52,$52
        .byte   $52,$52,$52,$53,$53,$53,$53,$53
        .byte   $53,$54,$54,$54,$54,$94,$D4,$15
        .byte   $15,$56,$16,$57,$57,$97,$D6,$14
        .byte   $F0,$D0,$D0,$D0,$D0,$D0,$D0,$D0
        .byte   $D0,$D0,$D0,$D0,$D0,$D0,$D0,$D0
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D2,$D2,$D3,$D3,$D3,$D3,$D4,$D4
        .byte   $D3,$D3,$D3,$D2,$D2,$D2,$D2,$D2
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $D1,$D1,$D1,$D1,$D1,$D1,$D1,$D1
        .byte   $B2,$92,$92,$92,$92,$92,$92,$92
        .byte   $92,$92,$92,$92,$92,$92,$92,$92
        .byte   $92,$92,$92,$92,$92,$92,$92,$92
        .byte   $93,$93,$93,$93,$93,$93,$93,$93
        .byte   $93,$93,$94,$94,$94,$94,$94,$95
        .byte   $95,$95,$95,$96,$96,$96,$96,$96
        .byte   $96,$97,$97,$97,$97,$97,$97,$97
        .byte   $97,$97,$97,$96,$95,$94,$92,$91
        .byte   $50,$50,$50,$51,$51,$51,$51,$51
        .byte   $51,$51,$51,$51,$52,$52,$52,$53
        .byte   $50,$50,$51,$51,$51,$51,$52,$52
        .byte   $52,$52,$53,$53,$53,$54,$54,$55
        .byte   $50,$51,$51,$52,$52,$52,$53,$53
        .byte   $53,$54,$54,$55,$55,$56,$56,$57
        .byte   $51,$52,$52,$52,$53,$53,$54,$55
        .byte   $55,$55,$56,$56,$57,$58,$59,$5A
        .byte   $B0,$90,$90,$90,$90,$90,$90,$90
        .byte   $90,$90,$90,$90,$90,$90,$90,$90
        .byte   $91,$91,$91,$91,$91,$91,$91,$91
        .byte   $92,$92,$93,$93,$93,$93,$94,$94
        .byte   $93,$93,$93,$92,$92,$92,$92,$92
        .byte   $91,$91,$91,$91,$91,$91,$91,$91
        .byte   $91,$91,$91,$91,$91,$91,$91,$91
        .byte   $91,$91,$91,$91,$91,$91,$90,$90
EnvelopeFiller:
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
; Pulse/triangle timer values: high byte, low byte; 60 notes
NotePeriods:
        .byte   $07,$F0,$00,$00,$00,$D4,$00,$C8
        .byte   $00,$BD,$00,$B2,$00,$A8,$00,$9F
        .byte   $00,$96,$00,$8D,$00,$85,$00,$7E
        .byte   $00,$76,$00,$70,$01,$AB,$01,$93
        .byte   $01,$7C,$01,$67,$01,$52,$01,$3F
        .byte   $01,$2D,$01,$1C,$01,$0C,$00,$FD
        .byte   $00,$EE,$00,$E1,$03,$57,$03,$27
        .byte   $02,$F9,$02,$CF,$02,$A6,$02,$80
        .byte   $02,$5C,$02,$3A,$02,$1A,$01,$FC
        .byte   $01,$DF,$01,$C4,$06,$AE,$06,$4E
        .byte   $05,$F3,$05,$9E,$05,$4D,$05,$01
        .byte   $04,$B9,$04,$75,$04,$35,$03,$F8
        .byte   $03,$BF,$03,$89,$00,$69,$00,$63
        .byte   $00,$5E,$00,$58,$00,$53,$00,$4F
        .byte   $00,$4A,$00,$46,$00,$42,$00,$3E
; Frames per note, indexed by length code + pattern offset
NoteLengths:
        .byte   $03,$06,$0C,$18,$30,$12,$24,$09
        .byte   $01,$04,$08,$10,$20,$40,$18,$30
        .byte   $0C,$00,$05,$0A,$14,$28,$50,$1E
        .byte   $3C,$0F,$08,$06,$0C,$18,$30,$60
        .byte   $24,$48,$12,$08,$07,$0E,$1C,$38
        .byte   $70,$2A,$54,$15,$0C,$09,$12,$24
        .byte   $48,$90,$36,$6C,$1B,$03,$0A,$14
        .byte   $28,$50,$A0,$3C,$78,$1E,$11
; Stops the triangle and DMC channels before an effect
SilenceForSfx:
        lda     APUSTATUS
        and     #$19
        sta     APUSTATUS
        ora     #$0F
        sta     APUSTATUS
        lda     #$01
        sta     TRI_LINEAR
        lda     #$FF
        sta     TRI_LO
        lda     #$0F
        sta     TRI_HI
        rts

SilenceForSample:
        lda     APUSTATUS
        and     #$0F
        ora     #$0F
        sta     APUSTATUS
        lda     #$01
        sta     TRI_LINEAR
        lda     #$FF
        sta     TRI_LO
        lda     #$0F
        sta     TRI_HI
        rts

; Re-enables the channels after an effect
SfxDone:
        lda     APUSTATUS
        and     #$1D
        sta     APUSTATUS
        ora     #$0F
        sta     APUSTATUS
        rts

SoundEndFiller:
        .byte   $FF,$FF,$FF,$FF
