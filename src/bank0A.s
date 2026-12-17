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
.export RunMilestoneCheck, MilestoneNoCheck0, MilestoneCityClass
.export MilestoneHeavyTraffic, MilestoneTraffic, MilestoneHighCrime
.export MilestoneNoCheck9, MilestonePresentDue, MilestoneNotMet
.export MilestonePop150k, MilestonePop120k, MilestonePop250k
.export MilestonePop200k, MilestoneTwoSeaports, MilestoneTenPolice
.export MilestoneTenFireStations, MilestoneYear1910, MilestoneYear2000
.export MilestoneYear1950, MilestoneFollowUp15, MilestoneFollowUp0C
.export MilestonePop70k, MilestoneTileB2Count, MilestoneRails150
.export MilestoneNotMet2, MilestoneReached, QueueMessage, RequestBannerIfNew
.export PresentListFull, LogEvent, ComparePopulation, BitTable
.export MilestoneCheckLo, MilestoneCheckHi, MilestonePopLo, MilestonePopMid
.export MilestonePopHi, AdvisorRequest, QueueAdvisorMessage
.export AdvisorRequestDone, CheckScenarioEnd, CheckPracticeMessages
.export PracticeGoalCheck, PracticeShowBanner, PracticeNoMessage
.export CheckAdvisors, RunAdvisorCheck, AdvisorCheckTable
.export AdvisorFewResZones, AdvisorFewComZones, AdvisorFewIndZones
.export AdvisorFewRoads, AdvisorNoRequest, AdvisorFewRails, AdvisorCheck5
.export AdvisorNeedStadium, AdvisorNeedSeaport, AdvisorNeedAirport
.export AdvisorNeedFireDept, AdvisorNeedPolice, AdvisorNoCheck11
.export AdvisorHighTax, AdvisorLowRoadFunding, AdvisorLowFireFunding
.export AdvisorLowPoliceFunding, AdvisorNoRequest2, PackedScreenA
.export PackedScreenB, Bank0A_Filler, Sfx08Start, Sfx08Step, Sfx08TriNotes
.export Sfx08Sq2Notes, SfxUnusedStart, SfxUnusedStep, Sfx20Start, Sfx20Step
.export Sfx20TriNotes, Sfx40Start, Sfx40Step, Sfx40TriNotes, SfxDispatch
.export Sfx2_02Start, Sfx2_02Step, Sfx2_01Start, Sfx2_01Step, Sfx2_04Start
.export Sfx2_04Step, Sfx2_04Periods, Sfx2_30Noise, Sfx2_30Start, Sfx2_30Step
.export Sfx2_08Start, Sfx2_08Step, Sfx2_08Vols, Sfx2_08Periods, Sfx2_10Start
.export Sfx2_10Step, Sfx2_10TriLinear, Sfx2_10Sq2Vol, Sfx2_20Start
.export Sfx2_20Step, Sfx2_40Start, Sfx2_40Step, Sfx2_80Start, Sfx2_80Step
.export SoundFiller, EnvelopesShort, EnvelopesLong, EnvelopeFiller
.export NotePeriods, NoteLengths, SilenceForSfx, SilenceForSample, SfxDone
.export SoundEndFiller

.segment "BANK0A"

; Returns sim_year mod 10 in $E6 (subtracts 1000s, 100s, then 10s)
YearLastDigit:
        lda     sim_year
        sta     sim_tmp
        lda     sim_year+1
        sta     sim_tmp+1
        ldy     #$02
@subtract_loop:
        lda     sim_tmp
        cmp     PowersOfTenLo,y
        lda     sim_tmp+1
        sbc     PowersOfTenHi,y
        bcc     @next_power
        lda     sim_tmp
        sbc     PowersOfTenLo,y
        sta     sim_tmp
        lda     sim_tmp+1
        sbc     PowersOfTenHi,y
        sta     sim_tmp+1
        bcs     @subtract_loop
@next_power:
        dey
        bpl     @subtract_loop
        lda     sim_tmp
        rts

; 10, 100, 1000
PowersOfTenLo:
        .byte   $0A,$64,$E8
; High bytes of 10, 100, 1000 for YearLastDigit
PowersOfTenHi:
        .byte   $00,$00,$03
; Recomputes the residential, commercial and industrial demand values ($05F3-$05F5)
UpdateDemand:
        lda     res_pop
        sta     res_pop_div8
        lda     res_pop+1
        lsr     a
        ror     res_pop_div8
        lsr     a
        ror     res_pop_div8
        lsr     a
        ror     res_pop_div8
        sta     res_pop_div8+1
        lda     pop_units
        sta     prev_pop_units
        lda     pop_units+1
        sta     prev_pop_units+1
        lda     ind_pop
        clc
        adc     com_pop
        sta     com_ind_pop
        sta     sim_tmp+1
        lda     ind_pop+1
        adc     com_pop+1
        sta     com_ind_pop+1
        sta     sim_tmp+2
        lda     res_pop_div8
        sta     sim_tmp+4
        clc
        adc     sim_tmp+1
        sta     pop_units
        lda     res_pop_div8+1
        sta     sim_tmp+5
        adc     sim_tmp+2
        sta     pop_units+1
        lda     #$00
        sta     sim_tmp+3
        sta     sim_tmp
        jsr     Divide16
        bcc     @res_ratio_ok
        lda     #$00
        sta     sim_tmp+2
        sta     sim_tmp+3
        lda     #$01
        sta     sim_tmp+1
        lda     #$4D
        sta     sim_tmp
@res_ratio_ok:
        lda     sim_tmp
        clc
        adc     #$05
        sta     sim_tmp
        bcc     @adjust_res
        inc     sim_tmp+1
@adjust_res:
        ldx     #$00
        jsr     AdjustDemand
        lda     res_pop_div8
        sta     sim_tmp+1
        lda     res_pop_div8+1
        sta     sim_tmp+2
        lda     com_ind_pop
        sta     sim_tmp+4
        lda     com_ind_pop+1
        sta     sim_tmp+5
        lda     #$00
        sta     sim_tmp+3
        sta     sim_tmp
        jsr     Divide16
        bcc     @ind_ratio_ok
        lda     #$01
        sta     sim_tmp+1
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+2
        sta     sim_tmp+3
@ind_ratio_ok:
        lda     sim_tmp
        cmp     #$4C
        lda     sim_tmp+1
        sbc     #$01
        bcc     @ind_ratio_capped
        lda     #$4C
        sta     sim_tmp
        lda     #$01
        sta     sim_tmp+1
@ind_ratio_capped:
        lda     sim_tmp+1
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
        lda     pop_units
        sta     sim_tmp+2
        lda     pop_units+1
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
@divide_by_com:
        jsr     Divide16
        bcc     @adjust_com
        lda     #$00
        sta     sim_tmp+5
        lda     #$01
        sta     sim_tmp+4
        beq     @divide_by_com
@adjust_com:
        ldx     #$01
; X = 0-2 picks which of the three demand values to change
AdjustDemand:
        lda     res_demand,x
        bmi     @apply_change
        lda     #$00
        ldy     stadium_wanted,x
        bne     @store_demand
@apply_change:
        lda     sim_tmp
        ldy     sim_tmp+1
        bne     @high_byte_set
        eor     #$FF
        clc
        adc     #$01
        jmp     @have_magnitude

@high_byte_set:
        cpy     #$02
        bcc     @have_magnitude
        lda     #$FF
@have_magnitude:
        pha
        lda     #$19
        cpx     #$00
        beq     @have_weight
        lda     #$14
@have_weight:
        pha
        jsr     Multiply8x8
        pla
        pla
        ldy     sim_tmp+1
        bne     @have_change
        eor     #$FF
        clc
        adc     #$01
@have_change:
        sta     sim_tmp+2
        lda     tax_rate
        clc
        adc     difficulty
        cmp     #$14
        bcc     @tax_capped
        lda     #$14
@tax_capped:
        tay
        lda     TaxDemandEffect,y
        clc
        adc     sim_tmp+2
        clc
        adc     res_demand,x
        bvc     @store_demand
        bmi     @clamp_max
        lda     #$80
        bne     @store_demand
@clamp_max:
        lda     #$7F
@store_demand:
        sta     res_demand,x
        lda     res_demand,x
        bpl     @scale_positive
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
        jmp     @store_scaled

@scale_positive:
        pha
        lda     #$1B
        pha
        jsr     Multiply8x8
        pla
        pla
@store_scaled:
        sta     demand_meter_values,x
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
@clear_bitmap:
        sta     power_bitmap,y
        sta     power_bitmap+256,y
        iny
        bne     @clear_bitmap
        lda     #$00
        tay
@clear_bitmap_tail:
        sta     power_bitmap+512,y
        iny
        cpy     #$D2
        bne     @clear_bitmap_tail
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
        beq     @capacity_fits
        lda     #$FF
        sta     sim_tmp
        sta     sim_tmp+1
@capacity_fits:
        lda     sim_tmp
        sta     shared_tmp_a
        lda     sim_tmp+1
        sta     shared_tmp_a+1
        lda     #$00
        sta     shared_tmp_b
        sta     shared_tmp_b+1
@pop_tile:
        lda     power_stack_count
        ora     power_stack_count+1
        bne     @list_not_empty
        rts

@list_not_empty:
        ldy     power_stack_count
        lda     power_stack_count+1
        beq     @low_half
        ldx     power_stack_x2,y
        lda     power_stack_y2,y
        jmp     @have_tile

@low_half:
        ldx     power_stack_x,y
        lda     power_stack_y,y
@have_tile:
        stx     map_x
        sta     map_y
        dey
        sty     power_stack_count
        cpy     #$FF
        bne     @no_borrow
        dec     power_stack_count+1
@no_borrow:
        lda     #$04
        sta     menu_cursor_timer
@walk_step:
        inc     shared_tmp_b
        bne     @check_capacity
        inc     shared_tmp_b+1
@check_capacity:
        lda     shared_tmp_b
        cmp     shared_tmp_a
        lda     shared_tmp_b+1
        sbc     shared_tmp_a+1
        bcs     @capacity_used
        ldx     menu_cursor_timer
        jsr     StepCursorDir
        jsr     MarkPowered
        lda     #$00
        sta     menu_col
        sta     menu_cursor_shown
@neighbour_loop:
        lda     menu_cursor_shown
        cmp     #$04
        bcs     @neighbours_done
        lda     menu_col
        cmp     #$02
        bcs     @neighbours_done
        farcall_xy CanPowerNeighbour, $00, $FB
        bcs     @next_dir
        inc     menu_col
        lda     menu_cursor_shown
        sta     menu_cursor_timer
@next_dir:
        inc     menu_cursor_shown
        bne     @neighbour_loop
@neighbours_done:
        lda     menu_col
        cmp     #$02
        bcc     @no_branch_point
        jsr     PushPowerTile
@no_branch_point:
        lda     menu_col
        bne     @walk_step
        jmp     @pop_tile

@capacity_used:
        rts

; X = direction 0-3 (up, right, down, left); stops at the map edge
StepCursorDir:
        cpx     #$00
        bne     @not_up
        lda     map_y
        beq     @done
        dec     map_y
        rts

@not_up:dex
        bne     @not_right
        lda     map_x
        cmp     #$4B
        beq     @done
        inc     map_x
        rts

@not_right:
        dex
        bne     @not_down
        lda     map_y
        cmp     #$4B
        beq     @done
        inc     map_y
        rts

@not_down:
        dex
        bne     @done
        lda     map_x
        beq     @done
        dec     map_x
@done:  rts

; Adds the cursor position to the list of tiles still to visit
PushPowerTile:
        jsr     WramWriteEnable
        ldy     power_stack_count
        ldx     power_stack_count+1
        iny
        bne     @no_carry
        inx
@no_carry:
        cpx     #$02
        beq     @done
        sty     power_stack_count
        stx     power_stack_count+1
        ldy     power_stack_count
        cpx     #$00
        beq     @low_half
        lda     map_x
        sta     power_stack_x2,y
        lda     map_y
        sta     power_stack_y2,y
        jmp     @done

@low_half:
        lda     map_x
        sta     power_stack_x,y
        lda     map_y
        sta     power_stack_y,y
@done:  jmp     WramWriteDisable

; Sets the cursor tile's bit in the power bitmap
MarkPowered:
        lda     map_y
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$4C
        sta     mul_a_shadow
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

; $80 down to $01: MarkPowered's bit for map_x and 7 in power_bitmap
BitMaskTable:
        .byte   $80,$40,$20,$10,$08,$04,$02,$01
; Sets up a city for the start type in $05A1 (called from bank $0F)
InitNewGame:
        jsr     WramWriteEnable
        ldx     #$00
        txa
@clear_history:
        sta     graph_history,x
        inx
        cpx     #$78
        bne     @clear_history
        jsr     WramWriteDisable
        ldx     #$00
; Clears $05ED-$06CB, which includes difficulty ($05FE): the choice is wiped before it is read below
@clear_stats:
        sta     res_pop,x
        inx
        cpx     #$DF
        bne     @clear_stats
        sta     movers_active
        lda     #$FF
        sta     slot_due_year
        sta     slot_due_year+1
        sta     followup15_year
        sta     followup15_year+1
        sta     followup0c_year
        sta     followup0c_year+1
        ldx     start_type
        bne     @not_saved_city
        farcall LoadCity, $00, $F3
        jmp     InitNewGameCommon

@not_saved_city:
        dex
        bne     @not_new_city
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

@not_new_city:
        dex
        bne     @practice_game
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
        sta     scenario_end_year
        lda     ScenarioValue,y
        sta     scenario_timer
        lda     ScenarioCityClass,y
        sta     city_class
        tya
        asl     a
        asl     a
        tay
        ldx     #$00
@copy_notice_mask:
        lda     ScenarioNoticeMask,y
        sta     milestones_done,x
        iny
        inx
        cpx     #$04
        bne     @copy_notice_mask
        lda     #$02
        sta     game_speed
        lda     #$09
        sta     option_flags
        jmp     InitNewGameCommon

@practice_game:
        lda     #$20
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
        beq     @no_music
        lda     ClassSoundTable,y
        sta     music_request
@no_music:
        lda     #$07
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
@clear_wram_pages:
        sta     (sim_tmp),y
        iny
        bne     @clear_wram_pages
        inc     sim_tmp+1
        dex
        bne     @clear_wram_pages
@clear_wram_tail:
        sta     (sim_tmp),y
        iny
        cpy     #$70
        bne     @clear_wram_tail
        lda     #$00
        sta     sim_tmp
        lda     #$80
        sta     sim_tmp+1
        ldx     #$03
        ldy     #$00
        tya
@clear_prg_ram_pages:
        sta     (sim_tmp),y
        iny
        bne     @clear_prg_ram_pages
        inc     sim_tmp+1
        dex
        bne     @clear_prg_ram_pages
@clear_prg_ram_tail:
        sta     (sim_tmp),y
        iny
        cpy     #$ED
        bne     @clear_prg_ram_tail
        jsr     WramWriteDisable
        jmp     ClearEvaluation

; Value for $F0 (sound driver), by city class
ClassSoundTable:
        .byte   $08,$20,$41,$42,$44,$48
; New city funds by difficulty: 20000, 10000, 5000
StartFundsLo:
        .byte   $20,$10,$88
; High bytes of the new-city funds, by difficulty
StartFundsHi:
        .byte   $4E,$27,$13
; Scenario start years: 1906, 1965, 1972, 1961, 2010, 2047, 2100
ScenarioYearLo:
        .byte   $72,$AD,$B4,$A9,$DA,$FF,$34
; High bytes of the scenario start years, by scenario
ScenarioYearHi:
        .byte   $07,$07,$07,$07,$07,$07,$08
; Starting scenario_timer for each scenario, which RunScenarioDisaster counts down before starting the scenario's disaster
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
; city_class each scenario starts with (3, or 4 for scenario 3)
ScenarioCityClass:
        .byte   $03,$03,$03,$04,$03,$03,$03
; Yearly: scrolls the six 10-year graph series and adds this year's values
ShiftHistory10:
        lda     #$00
        sta     sim_tmp
        jsr     WramWriteEnable
        ldx     #$00
@scroll_loop:
        lda     hist10_res+1,x
        sta     hist10_res,x
        cmp     sim_tmp
        bcc     @res_not_max
        sta     sim_tmp
@res_not_max:
        lda     hist10_com+1,x
        sta     hist10_com,x
        cmp     sim_tmp
        bcc     @com_not_max
        sta     sim_tmp
@com_not_max:
        lda     hist10_ind+1,x
        sta     hist10_ind,x
        cmp     sim_tmp
        bcc     @ind_not_max
        sta     sim_tmp
@ind_not_max:
        lda     hist10_crime+1,x
        sta     hist10_crime,x
        lda     hist10_funds+1,x
        sta     hist10_funds,x
        lda     hist10_cashflow+1,x
        sta     hist10_cashflow,x
        inx
        cpx     #$09
        bne     @scroll_loop
        lda     sim_tmp
        sta     graph10_peak
        lda     res_pop
        sta     sim_tmp
        lda     res_pop+1
        sta     sim_tmp
        asl     sim_tmp
        rol     a
        sta     hist10_res+9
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
        sta     hist10_com+9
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
        sta     hist10_ind+9
        lda     avg_crime+1
        and     #$7F
        sec
        sbc     hist10_crime+8
        lsr     a
        lsr     a
        adc     hist10_crime+8
        bcc     @crime_no_clip
        lda     #$FF
@crime_no_clip:
        sta     hist10_crime+9
        lda     funds+2
        and     #$7F
        sec
        sbc     hist10_funds+8
        lsr     a
        lsr     a
        adc     hist10_funds+8
        bcc     @funds_no_clip
        lda     #$FF
@funds_no_clip:
        sta     hist10_funds+9
        lda     cash_flow+2
        bne     @cashflow_clip
        lda     cash_flow+1
        sta     sim_tmp
        lda     cash_flow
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
        bne     @cashflow_clip
        adc     #$80
        bcc     @store_cashflow
@cashflow_clip:
        lda     #$FF
@store_cashflow:
        sta     hist10_cashflow+9
        jsr     WramWriteDisable
        ldx     #$00
        lda     res_pop+1
        cmp     hospital_count
        bcc     @below_a
        bne     @above_a
        beq     @store_a
@below_a:
        ldx     #$FF
        bne     @store_a
@above_a:
        ldx     #$01
@store_a:
        stx     hospital_need
        ldx     #$00
        lda     res_pop+1
        cmp     school_count
        bcc     @below_b
        bne     @above_b
        beq     @store_b
@below_b:
        ldx     #$FF
        bne     @store_b
@above_b:
        ldx     #$01
@store_b:
        stx     school_need
        rts

; Once a decade: scrolls the long graph series
ShiftHistory100:
        lda     #$00
        sta     sim_tmp
        jsr     WramWriteEnable
        ldx     #$00
@scroll_loop:
        lda     hist100_res+1,x
        sta     hist100_res,x
        cmp     sim_tmp
        bcc     @res_not_max
        sta     sim_tmp
@res_not_max:
        lda     hist100_com+1,x
        sta     hist100_com,x
        cmp     sim_tmp
        bcc     @com_not_max
        sta     sim_tmp
@com_not_max:
        lda     hist100_ind+1,x
        sta     hist100_ind,x
        cmp     sim_tmp
        bcc     @ind_not_max
        sta     sim_tmp
@ind_not_max:
        lda     hist100_crime+1,x
        sta     hist100_crime,x
        lda     hist100_funds+1,x
        sta     hist100_funds,x
        lda     hist100_cashflow+1,x
        sta     hist100_cashflow,x
        inx
        cpx     #$09
        bne     @scroll_loop
        lda     sim_tmp
        sta     graph100_peak
        lda     hist10_res+9
        sta     hist100_res+9
        lda     hist10_com+9
        sta     hist100_com+9
        lda     hist10_ind+9
        sta     hist100_ind+9
        lda     hist10_crime+9
        sta     hist100_crime+9
        lda     hist10_funds+9
        sta     hist100_funds+9
        lda     hist10_cashflow+9
        sta     hist100_cashflow+9
        jmp     WramWriteDisable

; Collects taxes and pays for roads, rails, police and fire
YearlyBudget:
        lda     #$00
        sta     cash_flow
        lda     tax_rate_total
        sta     shared_tmp_a
        lda     tax_rate_total+1
        sta     shared_tmp_a+1
        lda     #$00
        sta     tax_rate_total
        sta     tax_rate_total+1
        lda     budget_due
        beq     @budget_not_pending
        rts

@budget_not_pending:
        lda     rail_count+1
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
        sta     road_request
        pla
        sta     road_request+1
        pla
        lda     police_count
        pha
        lda     #$64
        pha
        jsr     Multiply8x8
        pla
        sta     police_request
        pla
        sta     police_request+1
        lda     fire_station_count
        pha
        lda     #$64
        pha
        jsr     Multiply8x8
        pla
        sta     fire_request
        pla
        sta     fire_request+1
        lda     school_count
        pha
        lda     #$32
        pha
        jsr     Multiply8x8
        pla
        sta     budget_row4_request
        pla
        sta     budget_row4_request+1
        lda     pop_units+1
        pha
        lda     pop_units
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
        lda     shared_tmp_a+1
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
        lda     pop_units
        ora     pop_units+1
        bne     @have_population
        lda     #$0F
        sta     police_funding
        sta     fire_funding
        rts

@have_population:
        lda     #$01
        sta     budget_due
        sta     main_thread_busy
@wait_budget_screen:
        lda     budget_due
        bne     @wait_budget_screen
        lda     funds
        clc
        adc     budget_income
        sta     funds
        lda     funds+1
        adc     budget_income+1
        sta     funds+1
        bcc     @income_no_carry
        inc     funds+2
@income_no_carry:
        lda     funds
        sec
        sbc     road_payment
        sta     funds
        lda     funds+1
        sbc     road_payment+1
        sta     funds+1
        bcs     @roads_paid
        dec     funds+2
@roads_paid:
        lda     funds
        sec
        sbc     fire_payment
        sta     funds
        lda     funds+1
        sbc     fire_payment+1
        sta     funds+1
        bcs     @fire_paid
        dec     funds+2
@fire_paid:
        lda     funds
        sec
        sbc     police_payment
        sta     funds
        lda     funds+1
        sbc     police_payment+1
        sta     funds+1
        bcs     @police_paid
        dec     funds+2
@police_paid:
        lda     funds
        sec
        sbc     budget_row4_paid
        sta     funds
        lda     funds+1
        sbc     budget_row4_paid+1
        sta     funds+1
        bcs     @cost_0645_paid
        dec     funds+2
@cost_0645_paid:
        lda     loan_payments_left
        beq     @loan_done
        dec     loan_payments_left
        bne     @loan_flag_kept
        lda     loan_flags
        and     #$BF
        sta     loan_flags
@loan_flag_kept:
        lda     funds
        sec
        sbc     #$F4
        sta     funds
        lda     funds+1
        sbc     #$01
        sta     funds+1
        bcs     @loan_done
        dec     funds+2
@loan_done:
        lda     budget_income
        sec
        sbc     road_request
        sta     sim_tmp
        lda     budget_income+1
        sbc     road_request+1
        sta     sim_tmp+1
        lda     sim_tmp
        sec
        sbc     fire_request
        sta     sim_tmp
        lda     sim_tmp+1
        sbc     fire_request+1
        sta     sim_tmp+1
        lda     sim_tmp
        sec
        sbc     police_request
        sta     cash_flow
        lda     sim_tmp+1
        sbc     police_request+1
        sta     cash_flow+1
        lda     road_request
        ora     road_request+1
        bne     @road_cost_nonzero
        lda     #$20
        bne     @store_road_funding
@road_cost_nonzero:
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     road_payment
        sta     sim_tmp+1
        lda     road_payment+1
        sta     sim_tmp+2
        lda     road_request
        sta     sim_tmp+4
        lda     road_request+1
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
@store_road_funding:
        sta     road_funding
        lda     police_request
        ora     police_request+1
        bne     @police_cost_nonzero
        lda     #$0F
        bne     @store_police_funding
@police_cost_nonzero:
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     police_payment
        sta     sim_tmp+1
        lda     police_payment+1
        sta     sim_tmp+2
        lda     police_request
        sta     sim_tmp+4
        lda     police_request+1
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp
        ldy     sim_tmp+1
        beq     @police_ratio_ok
        lda     #$FF
@police_ratio_ok:
        pha
        lda     #$10
        pha
        jsr     Multiply8x8
        pla
        pla
@store_police_funding:
        sta     police_funding
        lda     fire_request
        ora     fire_request+1
        bne     @fire_cost_nonzero
        lda     #$0F
        bne     @store_fire_funding
@fire_cost_nonzero:
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     fire_payment
        sta     sim_tmp+1
        lda     fire_payment+1
        sta     sim_tmp+2
        lda     fire_request
        sta     sim_tmp+4
        lda     fire_request+1
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp
        ldy     sim_tmp+1
        beq     @fire_ratio_ok
        lda     #$FF
@fire_ratio_ok:
        pha
        lda     #$10
        pha
        jsr     Multiply8x8
        pla
        pla
@store_fire_funding:
        sta     fire_funding
        rts

; By difficulty: $00B3, $00E6, $0133 (low bytes); YearlyBudget multiplies roads + 2 x rails by it for road_request
DifficultyTaxLo:
        .byte   $B3,$E6,$33
; High bytes of DifficultyTaxLo, by difficulty
DifficultyTaxHi:
        .byte   $00,$00,$01
; By difficulty: $0166, $0133, $00CC (low bytes); one factor of the tax income (budget_income) in YearlyBudget
DifficultyCostLo:
        .byte   $66,$33,$CC
; High bytes of DifficultyCostLo, by difficulty
DifficultyCostHi:
        .byte   $01,$01,$00
; Yearly evaluation: assessed value, population, problems, score and poll
EvaluateCity:
        lda     pop_units
        ora     pop_units+1
        beq     @no_population
        jsr     AssessCityValue
        jsr     UpdatePopulationClass
        jsr     SurveyProblems
        jsr     UpdateCityScore
        jsr     PollApproval
        jmp     @done

@no_population:
        jsr     ClearEvaluation
@done:  lda     #$01
        rts

; EvaluateCity with no population: zeroes the poll, population, its change, assessed value and score change; city_score = 500
ClearEvaluation:
        lda     #$00
        sta     poll_yes
        sta     poll_no
        sta     population
        sta     population+1
        sta     population+2
        sta     population_change
        sta     population_change+1
        sta     population_change+2
        sta     prev_population
        sta     prev_population+1
        sta     prev_population+2
        sta     assessed_value
        sta     score_change
        sta     score_change+1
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
        adc     problem6_count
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
        lda     hospital_count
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
        sta     assessed_value
        pla
        adc     sim_tmp+1
        sta     assessed_value+1
        pla
        adc     sim_tmp+2
        sta     assessed_value+2
        rts

; Population change and city class ($05FF)
UpdatePopulationClass:
        lda     population
        sec
        sbc     prev_population
        sta     population_change
        lda     population+1
        sbc     prev_population+1
        sta     population_change+1
        lda     population+2
        sbc     prev_population+2
        sta     population_change+2
        lda     population
        sta     prev_population
        lda     population+1
        sta     prev_population+1
        lda     population+2
        sta     prev_population+2
        ldy     #$05
@find_class:
        lda     population
        cmp     ClassThresholdLo,y
        lda     population+1
        sbc     ClassThresholdMid,y
        lda     population+2
        sbc     ClassThresholdHi,y
        bcs     @store_class
        dey
        bpl     @find_class
@store_class:
        sty     city_class
        rts

; Populations 0, 2000, 10000, 50000, 100000, 500000 (24-bit)
ClassThresholdHi:
        .byte   $00,$00,$00,$00,$01,$07
; Middle bytes of the six city-class population thresholds
ClassThresholdMid:
        .byte   $00,$07,$27,$C3,$86,$A1
; Low bytes of the six city-class population thresholds
ClassThresholdLo:
        .byte   $00,$D0,$10,$50,$A0,$20
; Ranks seven problems by a random survey; top four go to $066A/$066E
SurveyProblems:
        lda     avg_crime
        sta     shared_tmp_b
        lda     avg_crime+1
        and     #$7F
        sta     shared_tmp_b+1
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
        sta     scenario_columns
        pla
        sta     practice_page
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
        sta     problem6_hi
        jsr     CastProblemVotes
        ldy     #$00
        tya
@clear_picked:
        sta     problem_picked,y
        iny
        cpy     #$07
        bne     @clear_picked
        ldx     #$00
@pick_next_rank:
        ldy     #$00
        sty     sim_tmp
@scan_problem:
        lda     problem_picked,y
        bne     @not_better
        lda     problem_votes,y
        cmp     sim_tmp
        bcc     @not_better
        sta     sim_tmp
        sta     top_problem_votes,x
        tya
        sta     top_problems,x
        lda     #$01
        sta     problem_picked,y
@not_better:
        iny
        cpy     #$07
        bne     @scan_problem
        lda     sim_tmp
        bne     @next_rank
        lda     #$FF
        sta     top_problem_votes,x
        sta     top_problems,x
@next_rank:
        inx
        cpx     #$04
        bne     @pick_next_rank
        rts

; Called by SurveyProblems: problem i gets a vote when a random 0-399 is below its level, cycling the 7 problems; stops at 100 votes or 512 tries
CastProblemVotes:
        ldy     #$00
        tya
@clear_votes:
        sta     problem_votes,y
        iny
        cpy     #$07
        bne     @clear_votes
        sta     sim_tmp+2
        sta     sim_tmp+3
        sta     sim_tmp+4
        sta     sim_tmp+5
@vote_loop:
        lda     #$01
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
        sbc     shared_tmp_b+1,x
        bcs     @no_vote
        ldx     sim_tmp+2
        inc     problem_votes,x
        inc     sim_tmp+3
@no_vote:
        inc     sim_tmp+2
        lda     sim_tmp+2
        cmp     #$07
        bcc     @no_wrap
        lda     #$00
        sta     sim_tmp+2
@no_wrap:
        inc     sim_tmp+4
        bne     @no_carry
        inc     sim_tmp+5
@no_carry:
        lda     sim_tmp+5
        cmp     #$02
        bcs     @done
        lda     sim_tmp+3
        cmp     #$64
        bcc     @vote_loop
@done:  rts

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
        bne     @have_jobs
        lda     #$00
        rts

@have_jobs:
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     res_pop
        sta     sim_tmp+1
        lda     res_pop+1
        sta     sim_tmp+2
        jsr     Divide16
        lda     sim_tmp
        ldy     sim_tmp+1
        beq     @done
        lda     #$FF
@done:  rts

; 5 x $067D
Problem6Value:
        lda     problem6_count
        asl     a
        asl     a
        clc
        adc     problem6_count
        bcc     @done
        lda     #$FF
@done:  rts

; City score 0-1000 in $0600, averaged with last year's
UpdateCityScore:
        lda     city_score
        sta     prev_city_score
        lda     city_score+1
        sta     prev_city_score+1
        ldy     #$00
        sty     sim_tmp
        sty     sim_tmp+1
        sty     sim_tmp+2
        sty     sim_tmp+3
        sty     sim_tmp+4
@sum_problems:
        lda     shared_tmp_b,y
        clc
        adc     sim_tmp
        sta     sim_tmp
        lda     shared_tmp_b+1,y
        adc     sim_tmp+1
        sta     sim_tmp+1
        iny
        cpy     #$07
        bne     @sum_problems
        lda     #$03
        sta     sim_tmp+5
        jsr     Divide16
        lda     sim_tmp+1
        beq     @average_fits
        lda     #$FF
        sta     sim_tmp
@average_fits:
        lda     #$00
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
        bcc     @score_capped
        lda     #$E8
        sta     sim_tmp
        lda     #$03
        sta     sim_tmp+1
@score_capped:
        lda     stadium_wanted
        beq     @stadium_ok
        jsr     ScaleScore85
@stadium_ok:
        lda     airport_wanted
        beq     @airport_ok
        jsr     ScaleScore85
@airport_ok:
        lda     seaport_wanted
        beq     @seaport_ok
        jsr     ScaleScore85
@seaport_ok:
        lda     road_funding
        cmp     #$20
        beq     @road_funding_done
        lda     sim_tmp
        clc
        adc     #$20
        sta     sim_tmp
        bcc     @no_carry
        inc     sim_tmp+1
@no_carry:
        lda     sim_tmp
        sec
        sbc     road_funding
        sta     sim_tmp
        bcs     @road_funding_done
        dec     sim_tmp+1
@road_funding_done:
        lda     police_funding
        cmp     #$0F
        bcs     @police_funding_done
        jsr     ScaleScoreByFunding
@police_funding_done:
        lda     fire_funding
        cmp     #$0F
        bcs     @fire_funding_done
        jsr     ScaleScoreByFunding
@fire_funding_done:
        lda     res_demand
        cmp     #$40
        bvc     @res_demand_done
        jsr     ScaleScore85
@res_demand_done:
        lda     com_demand
        cmp     #$40
        bvc     @com_demand_done
        jsr     ScaleScore85
@com_demand_done:
        lda     ind_demand
        cmp     #$40
        bvc     @ind_demand_done
        jsr     ScaleScore85
@ind_demand_done:
        lda     population
        ora     population+1
        ora     population+2
        beq     @no_growth_scale
        lda     population_change
        ora     population_change+1
        ora     population_change+2
        beq     @no_growth_scale
        lda     population
        cmp     population_change
        bne     @scale_by_growth
        lda     population+1
        cmp     population_change+1
        bne     @scale_by_growth
        lda     population+2
        cmp     population_change+2
        bne     @scale_by_growth
@no_growth_scale:
        jmp     @clamp

@scale_by_growth:
        lda     population_change+2
        bmi     @shrinking
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$00
        sta     sim_tmp+3
        lda     population_change
        sta     sim_tmp
        lda     population_change+1
        sta     sim_tmp+1
        lda     population_change+2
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
        jmp     @clamp

@shrinking:
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$00
        sta     sim_tmp+3
        lda     #$00
        sec
        sbc     population_change
        sta     sim_tmp
        lda     #$00
        sbc     population_change+1
        sta     sim_tmp+1
        lda     #$00
        sbc     population_change+2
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
@clamp: lda     sim_tmp+1
        bpl     @not_negative
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
        beq     @average_with_last
@not_negative:
        lda     sim_tmp
        cmp     #$E8
        lda     sim_tmp+1
        sbc     #$03
        bcc     @average_with_last
        lda     #$E8
        sta     sim_tmp
        lda     #$03
        sta     sim_tmp+1
@average_with_last:
        lda     city_score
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
        sbc     prev_city_score
        sta     score_change
        lda     city_score+1
        sbc     prev_city_score+1
        sta     score_change+1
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

; UpdateCityScore when police or fire funding (A) is under 15: sim_tmp = sim_tmp x (A + $F1) / 256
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
        sta     poll_yes
        sta     poll_no
        ldy     #$64
@vote_loop:
        lda     #$03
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
        bcs     @vote_no
        inc     poll_yes
        bne     @next_vote
@vote_no:
        inc     poll_no
@next_vote:
        dey
        bne     @vote_loop
        rts

; Scenario end, practice-game messages, advisor demands and milestones
CheckMessages:
        jsr     CheckScenarioEnd
        jsr     CheckPracticeMessages
        jsr     CheckAdvisors
        lda     banner_request
        bne     @done
        lda     banner_number
        sta     prev_banner_number
        ldx     #$00
        ldy     #$00
@next_byte:
        lda     milestones_done,x
        sta     sim_tmp
@next_bit:
        lsr     sim_tmp
        bcs     @skip_check
        txa
        pha
        tya
        pha
        jsr     RunMilestoneCheck
        pla
        tay
        pla
        tax
@skip_check:
        iny
        cpy     #$1B
        beq     @done
        tya
        and     #$07
        bne     @next_bit
        inx
        bne     @next_byte
@done:  rts

; Y = check number 0-26, jumps through MilestoneCheckLo/Hi
RunMilestoneCheck:
        lda     MilestoneCheckLo,y
        sta     sim_tmp+1
        lda     MilestoneCheckHi,y
        sta     sim_tmp+2
        jmp     (sim_tmp+1)

; check 0: does nothing
MilestoneNoCheck0:
        rts

; checks 1-5: population reaches MilestonePop entry Y-1; sets city_class = Y, logs event Y
MilestoneCityClass:
        tya
        tax
        dex
        jsr     ComparePopulation
        bcc     MilestoneNotMet
        tya
        pha
        sty     city_class
        jsr     LogEvent
        pla
        tay
        jmp     MilestoneReached

; check 6: traffic_level >= $0700; sets bit 7 of its high byte as a 'told' flag, QueueMessage (not one-time)
MilestoneHeavyTraffic:
        lda     traffic_level+1
        bmi     MilestoneNotMet
        cmp     #$07
        bcc     MilestoneNotMet
        ora     #$80
        sta     traffic_level+1
        jmp     QueueMessage

; check 7: traffic_level >= $0200, same flag scheme as MilestoneHeavyTraffic
MilestoneTraffic:
        lda     traffic_level+1
        bmi     MilestoneNotMet
        cmp     #$02
        bcc     MilestoneNotMet
        ora     #$80
        sta     traffic_level+1
        jmp     QueueMessage

; check 8: avg_crime >= $0700, sets bit 7 of avg_crime+1, QueueMessage
MilestoneHighCrime:
        lda     avg_crime+1
        bmi     MilestoneNotMet
        cmp     #$07
        bcc     MilestoneNotMet
        ora     #$80
        sta     avg_crime+1
        jmp     QueueMessage

; checks 9 and 10: do nothing
MilestoneNoCheck9:
        rts

; check 11: present slot free and sim_year >= slot_due_year
MilestonePresentDue:
        jsr     PresentListFull
        bne     MilestoneNotMet
        lda     sim_year
        cmp     slot_due_year
        lda     sim_year+1
        sbc     slot_due_year+1
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; shared rts for checks that don't fire
MilestoneNotMet:
        rts

; check 12: population >= 150,000
MilestonePop150k:
        ldx     #$05
        jsr     ComparePopulation
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 13: present slot free and population >= 120,000
MilestonePop120k:
        jsr     PresentListFull
        bne     MilestoneNotMet
        ldx     #$06
        jsr     ComparePopulation
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 14: present slot free and population >= 250,000
MilestonePop250k:
        jsr     PresentListFull
        bne     MilestoneNotMet
        ldx     #$07
        jsr     ComparePopulation
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 15: present slot free and population >= 200,000
MilestonePop200k:
        jsr     PresentListFull
        bne     MilestoneNotMet
        ldx     #$08
        jsr     ComparePopulation
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 16: present slot free and seaport_count >= 2
MilestoneTwoSeaports:
        jsr     PresentListFull
        bne     MilestoneNotMet
        lda     seaport_count
        cmp     #$02
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 17: present slot free and police_count >= 10
MilestoneTenPolice:
        jsr     PresentListFull
        bne     MilestoneNotMet
        lda     police_count
        cmp     #$0A
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 18: present slot free and fire_station_count >= 10
MilestoneTenFireStations:
        jsr     PresentListFull
        bne     MilestoneNotMet
        lda     fire_station_count
        cmp     #$0A
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 19: present slot free and sim_year >= 1910
MilestoneYear1910:
        jsr     PresentListFull
        bne     MilestoneNotMet
        lda     sim_year
        cmp     #$76
        lda     sim_year+1
        sbc     #$07
        bcc     MilestoneNotMet
        jmp     MilestoneReached

; check 20: present slot free and sim_year >= 2000
MilestoneYear2000:
        jsr     PresentListFull
        bne     MilestoneNotMet2
        lda     sim_year
        cmp     #$D0
        lda     sim_year+1
        sbc     #$07
        bcc     MilestoneNotMet2
        jmp     MilestoneReached

; check 21: sim_year = 1950
MilestoneYear1950:
        lda     sim_year
        cmp     #$9E
        bne     MilestoneNotMet2
        lda     sim_year+1
        cmp     #$07
        bne     MilestoneNotMet2
        beq     MilestoneReached
; check 22: present slot free and sim_year >= $0612 (banner $15's year + 1, set in bank $03)
MilestoneFollowUp15:
        jsr     PresentListFull
        bne     MilestoneNotMet2
        lda     sim_year
        cmp     followup15_year
        lda     sim_year+1
        sbc     followup15_year+1
        bcc     MilestoneNotMet2
        bcs     MilestoneReached
; check 23: present slot free and sim_year >= $0614 (banner $0C's year + 10, set in bank $03)
MilestoneFollowUp0C:
        jsr     PresentListFull
        bne     MilestoneNotMet2
        lda     sim_year
        cmp     followup0c_year
        lda     sim_year+1
        sbc     followup0c_year+1
        bcc     MilestoneNotMet2
        bcs     MilestoneReached
; check 24: present slot free and population >= 70,000
MilestonePop70k:
        jsr     PresentListFull
        bne     MilestoneNotMet2
        ldx     #$09
        jsr     ComparePopulation
        bcc     MilestoneNotMet2
        bcs     MilestoneReached
; check 25: present slot free and $0698 (count of tiles $B2-$B3) >= 200
MilestoneTileB2Count:
        jsr     PresentListFull
        bne     MilestoneNotMet2
        lda     park_count
        cmp     #$C8
        bcc     MilestoneNotMet2
        bcs     MilestoneReached
; check 26: present slot free and rail_count low byte >= 150
MilestoneRails150:
        jsr     PresentListFull
        bne     MilestoneNotMet2
        lda     rail_count
        cmp     #$96
        bcc     MilestoneNotMet2
        bcs     MilestoneReached
; shared rts for checks 20-26
MilestoneNotMet2:
        rts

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
        lda     milestones_done,x
        ora     BitTable,y
        sta     milestones_done,x
        bne     RequestBannerIfNew
; Y = message: shows it like MilestoneReached but marks no check done, so it can come again
QueueMessage:
        sty     banner_number
; shared tail of MilestoneReached/QueueMessage: sets banner_request unless Y = $D9, then returns from CheckMessages
RequestBannerIfNew:
        cpy     prev_banner_number
        beq     @same_banner
        lda     #$01
        sta     banner_request
@same_banner:
        pla
        pla
        pla
        pla
        rts

; Z clear if present slot 2 (slot 3 when $060C bit 2 is set) is taken; milestone checks then give no present
PresentListFull:
        ldx     #$02
        lda     milestones_done
        and     #$04
        beq     @check_slot
        ldx     #$03
@check_slot:
        lda     building_slots,x
        beq     @done
        dey
        bpl     @check_slot
@done:  rts

; Adds event Y with the current year to the 7-entry log at $061A
LogEvent:
        tya
        pha
        ldy     #$00
@find_free:
        lda     event_log,y
        beq     @store_event
        iny
        iny
        iny
        cpy     #$15
        bne     @find_free
        ldy     #$00
@drop_oldest:
        lda     event_log+3,y
        sta     event_log,y
        iny
        cpy     #$12
        bne     @drop_oldest
@store_event:
        pla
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

; $01 up to $80: MilestoneReached's bit for check Y and 7 in milestones_done
BitTable:
        .byte   $01,$02,$04,$08,$10,$20,$40,$80
; Low bytes of milestone checks 0-26, used by RunMilestoneCheck
MilestoneCheckLo:
        .byte   $E6,$E7,$E7,$E7,$E7,$E7,$FC,$0D
        .byte   $1E,$2F,$2F,$30,$47,$51,$60,$6F
        .byte   $7E,$8D,$9C,$AB,$BF,$D3,$E3,$F8
        .byte   $0D,$1B,$29
; High bytes of milestone checks 0-26, used by RunMilestoneCheck
MilestoneCheckHi:
        .byte   $AE,$AE,$AE,$AE,$AE,$AE,$AE,$AF
        .byte   $AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF
        .byte   $AF,$AF,$AF,$AF,$AF,$AF,$AF,$AF
        .byte   $B0,$B0,$B0
; Low bytes of 10 populations for ComparePopulation (X): 2000, 10000, 50000, 100000, 500000, 150000, 120000, 250000, 200000, 70000
MilestonePopLo:
        .byte   $D0,$10,$50,$A0,$20,$F0,$C0,$90
        .byte   $40,$70
; Middle bytes of the MilestonePopLo populations
MilestonePopMid:
        .byte   $07,$27,$C3,$86,$A1,$49,$D4,$D0
        .byte   $0D,$11
; High bytes of the MilestonePopLo populations
MilestonePopHi:
        .byte   $00,$00,$00,$01,$07,$02,$01,$03
        .byte   $03,$01
; Drops the caller's return address and asks for message $EA
AdvisorRequest:
        pla
        pla
        lda     sim_tmp+4
        cmp     ticker_message
        beq     AdvisorRequestDone
; A = advisor message: stores it in $053B, clears $053C, sets $0539 to $FF (no repeat check)
QueueAdvisorMessage:
        sta     ticker_message
        ldy     #$00
        sty     ticker_count
        dey
        sty     ticker_active
; shared rts: AdvisorRequest's 'already showing' exit and QueueAdvisorMessage's end
AdvisorRequestDone:
        rts

; In the scenario's last year, sets $059E to 1 (won) or 2 (lost)
CheckScenarioEnd:
        lda     start_type
        cmp     #$02
        bne     @no_end
        lda     scenario_end_year
        cmp     sim_year
        bne     @no_end
        ldx     scenario
        bne     @not_scenario_0
        lda     city_class
        cmp     #$04
        bcc     @lost
        bcs     @won
@not_scenario_0:
        dex
        bne     @not_scenario_1
        lda     traffic_level+1
        bne     @lost
        lda     traffic_level
        cmp     #$50
        bcs     @lost
        bcc     @won
@not_scenario_1:
        dex
        bne     @not_scenario_2
        lda     avg_crime+1
        bne     @lost
        lda     avg_crime
        cmp     #$3C
        bcs     @lost
        bcc     @won
@not_scenario_2:
        dex
        bne     @not_scenario_3
        lda     city_score
        cmp     #$F4
        lda     city_score+1
        sbc     #$01
        bcc     @lost
        bcs     @won
@not_scenario_3:
        dex
        bne     @not_scenario_4
        lda     city_score
        cmp     #$F4
        lda     city_score+1
        sbc     #$01
        bcc     @lost
        bcs     @won
@not_scenario_4:
        dex
        bne     @no_end
        lda     city_score
        cmp     #$F4
        lda     city_score+1
        sbc     #$01
        bcc     @lost
        bcs     @won
@no_end:rts

@won:   lda     #$01
        bne     @store_result
@lost:  lda     #$02
@store_result:
        sta     scenario_result
        lda     #$0B
        sta     front_end_state
        dec     game_phase
        rts

; Start type 3: messages in January 1900 and 1901
CheckPracticeMessages:
        lda     start_type
        cmp     #$03
        bne     PracticeNoMessage
        lda     sim_pass
        and     #$03
        bne     PracticeNoMessage
        lda     sim_year+1
        cmp     #$07
        bne     PracticeNoMessage
        lda     sim_month
        cmp     #$01
        bne     PracticeNoMessage
        lda     sim_year
        cmp     #$6C
        bne     @not_1900
        ldx     #$1B
        bne     PracticeShowBanner
@not_1900:
        cmp     #$6D
        bne     PracticeNoMessage
        ldx     #$1C
        bne     PracticeShowBanner
; Unreachable: would judge the practice city in January 1905
PracticeGoalCheck:
        lda     sim_year
        cmp     #$71
        bne     PracticeNoMessage
        ldx     #$1D
        lda     population+2
        bne     PracticeShowBanner
        lda     population
        cmp     #$30
        lda     population+1
        sbc     #$75
        bcs     PracticeShowBanner
        inx
; X = banner number: stores it in banner_number and sets banner_request
PracticeShowBanner:
        stx     banner_number
        lda     #$01
        sta     banner_request
; rts shared by CheckPracticeMessages and PracticeGoalCheck
PracticeNoMessage:
        rts

; Runs the 16 advisor checks, starting from a random one
CheckAdvisors:
        lda     #$10
        jsr     RandomBelow
        sta     sim_tmp+5
        tay
@check_loop:
        sty     sim_tmp+4
        jsr     RunAdvisorCheck
        ldy     sim_tmp+4
        iny
        cpy     #$10
        bne     @no_wrap
        ldy     #$00
@no_wrap:
        cpy     sim_tmp+5
        bne     @check_loop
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
        lda     rci_zone_total
        sta     sim_tmp
        lda     rci_zone_total+1
        sta     sim_tmp+1
        jmp     (sim_tmp+2)

; 16 addresses: advisor checks 0-15, jumped to by RunAdvisorCheck
AdvisorCheckTable:
        .byte   $52,$B2,$6B,$B2,$87,$B2,$A3,$B2
        .byte   $C1,$B2,$DE,$B2,$F2,$B2,$10,$B3
        .byte   $2E,$B3,$4C,$B3,$60,$B3,$74,$B3
        .byte   $75,$B3,$7F,$B3,$95,$B3,$AB,$B3
; advisor check 0: res_zones <= zone total / 4
AdvisorFewResZones:
        lda     sim_tmp+1
        lsr     a
        ror     sim_tmp
        lsr     a
        ror     sim_tmp
        sta     sim_tmp+1
        lda     sim_tmp
        cmp     res_zones
        lda     sim_tmp+1
        sbc     res_zones+1
        bcc     AdvisorNoRequest
        jmp     AdvisorRequest

; advisor check 1: com_zones <= zone total / 8
AdvisorFewComZones:
        lda     sim_tmp+1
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
        bcc     AdvisorNoRequest
        jmp     AdvisorRequest

; advisor check 2: ind_zones <= zone total / 8
AdvisorFewIndZones:
        lda     sim_tmp+1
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
        bcc     AdvisorNoRequest
        jmp     AdvisorRequest

; advisor check 3: zone total >= 10 and road_count < zone total
AdvisorFewRoads:
        lda     rci_zone_total
        cmp     #$0A
        lda     rci_zone_total+1
        sbc     #$00
        bcc     AdvisorNoRequest
        lda     road_count
        cmp     rci_zone_total
        lda     road_count+1
        sbc     rci_zone_total+1
        bcs     AdvisorNoRequest
        jmp     AdvisorRequest

; shared rts for advisor checks that don't fire
AdvisorNoRequest:
        rts

; advisor check 4: zone total >= 50 and rail_count < zone total
AdvisorFewRails:
        lda     rci_zone_total
        cmp     #$32
        lda     rci_zone_total+1
        sbc     #$00
        bcc     AdvisorNoRequest
        lda     rail_count
        cmp     rci_zone_total
        lda     rail_count+1
        sbc     rci_zone_total+1
        bcs     AdvisorNoRequest
        jmp     AdvisorRequest

; advisor check 5: zone total >= 10 and $06CC (shared_tmp_a) = 0
AdvisorCheck5:
        lda     rci_zone_total+1
        bne     @enough_zones
        lda     rci_zone_total
        cmp     #$0A
        bcc     AdvisorNoRequest
@enough_zones:
        lda     shared_tmp_a
        bne     AdvisorNoRequest
        jmp     AdvisorRequest

; advisor check 6: res_pop >= 500 and no stadium; sets $06AE
AdvisorNeedStadium:
        lda     #$00
        sta     stadium_wanted
        lda     res_pop
        cmp     #$F4
        lda     res_pop+1
        sbc     #$01
        bcc     AdvisorNoRequest
        lda     stadium_count
        bne     AdvisorNoRequest
        inc     stadium_wanted
        lda     sim_tmp+4
        jmp     QueueAdvisorMessage

; advisor check 7: ind_pop >= 100 and no seaport; sets $06B0
AdvisorNeedSeaport:
        lda     #$00
        sta     seaport_wanted
        lda     ind_pop
        cmp     #$64
        lda     ind_pop+1
        sbc     #$00
        bcc     AdvisorNoRequest
        lda     seaport_count
        bne     AdvisorNoRequest
        inc     seaport_wanted
        lda     sim_tmp+4
        jmp     QueueAdvisorMessage

; advisor check 8: com_pop >= 150 and no airport; sets $06AF
AdvisorNeedAirport:
        lda     #$00
        sta     airport_wanted
        lda     com_pop
        cmp     #$96
        lda     com_pop+1
        sbc     #$00
        bcc     AdvisorNoRequest
        lda     airport_count
        bne     AdvisorNoRequest2
        inc     airport_wanted
        lda     sim_tmp+4
        jmp     QueueAdvisorMessage

; advisor check 9: $0672 >= 60 and no fire station
AdvisorNeedFireDept:
        lda     pop_units
        cmp     #$3C
        lda     pop_units+1
        sbc     #$00
        bcc     AdvisorNoRequest2
        lda     fire_station_count
        bne     AdvisorNoRequest2
        jmp     AdvisorRequest

; advisor check 10: $0672 >= 60 and no police station
AdvisorNeedPolice:
        lda     pop_units
        cmp     #$3C
        lda     pop_units+1
        sbc     #$00
        bcc     AdvisorNoRequest2
        lda     police_count
        bne     AdvisorNoRequest2
        jmp     AdvisorRequest

; advisor check 11: does nothing
AdvisorNoCheck11:
        rts

; advisor check 12: tax_rate >= 12
AdvisorHighTax:
        lda     tax_rate
        cmp     #$0C
        bcc     AdvisorNoRequest2
        jmp     AdvisorRequest

; advisor check 13: road_funding < $16 and road_count >= 30
AdvisorLowRoadFunding:
        lda     road_funding
        cmp     #$16
        bcs     AdvisorNoRequest2
        lda     road_count
        cmp     #$1E
        lda     road_count+1
        sbc     #$00
        bcc     AdvisorNoRequest2
        jmp     AdvisorRequest

; advisor check 14: fire_funding < 11 and $0672 >= 20
AdvisorLowFireFunding:
        lda     fire_funding
        cmp     #$0B
        bcs     AdvisorNoRequest2
        lda     pop_units
        cmp     #$14
        lda     pop_units+1
        sbc     #$00
        bcc     AdvisorNoRequest2
        jmp     AdvisorRequest

; advisor check 15: police_funding < 11 and $0672 >= 20
AdvisorLowPoliceFunding:
        lda     police_funding
        cmp     #$0B
        bcs     AdvisorNoRequest2
        lda     pop_units
        cmp     #$14
        lda     pop_units+1
        sbc     #$00
        bcc     AdvisorNoRequest2
        jmp     AdvisorRequest

; shared rts for advisor checks 8-15
AdvisorNoRequest2:
        rts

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

; Sound effect routine, jumped to from bank $00
Sfx08Start:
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
; Each frame of effect $08: triangle note from Sfx08TriNotes and pulse 2 note from Sfx08Sq2Notes, both by sfx_timer (10 down to 1)
Sfx08Step:
        ldy     sfx_timer
        lda     Sfx08TriNotes,y
        jsr     PlayNoteTri
        ldy     sfx_timer
        lda     Sfx08Sq2Notes,y
        jsr     PlayNoteSq2
        dec     sfx_timer
        bne     Sfx08TriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before Sfx08Sq2Notes; read with Y = 1-10, so the triangle notes are that table one byte earlier
Sfx08TriNotes:
        rts

; Pulse 2 notes for effect $08, read with Y = sfx_timer 1-10 (note 2 is a rest)
Sfx08Sq2Notes:
        .byte   $02,$3E,$3A,$36,$46,$3C,$02,$46
        .byte   $46,$3C,$34,$34
; Never reached: its jump pair in bank $00 ($A4A9) is past the last request bit
SfxUnusedStart:
        jsr     SfxDone
        sty     sfx_current
        lda     unused_sfx_timer
        bne     @have_timer
        lda     #$14
        sta     unused_sfx_timer
@have_timer:
        lda     #$C6
        sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
; Never reached (see SfxUnusedStart)
SfxUnusedStep:
        lda     unused_sfx_timer
        asl     a
        asl     a
        asl     a
        asl     a
        bcs     @no_flip
        eor     #$F0
@no_flip:
        sta     SQ2_LO
        lda     #$08
        sta     SQ2_HI
        dec     unused_sfx_timer
        dec     unused_sfx_timer
        bne     @still_playing
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
@still_playing:
        rts

; sfx_request bit 5: 20-frame triangle effect (falls into Sfx20Step)
Sfx20Start:
        jsr     SilenceForSfx
        sty     sfx_current
        lda     #$14
        sta     sfx_timer
; Each frame of effect $20: triangle note from Sfx20TriNotes by sfx_timer (20 down to 1); SfxDone at the end
Sfx20Step:
        lda     #$07
        sta     TRI_LINEAR
        ldy     sfx_timer
        lda     Sfx20TriNotes,y
        jsr     PlayNoteTri
        dec     sfx_timer
        bne     Sfx20TriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before 20 triangle notes; read with Y = 1-20
Sfx20TriNotes:
        rts

        .byte   $02,$68,$68,$68,$02,$18,$18,$18
        .byte   $02,$0E,$0E,$0E,$02,$08,$08,$08
        .byte   $02,$04,$04,$04
; sfx_request bit 6: 20-frame triangle effect (falls into Sfx40Step)
Sfx40Start:
        jsr     SilenceForSfx
        sty     sfx_current
        lda     #$14
        sta     sfx_timer
        lda     #$07
        sta     TRI_LINEAR
; Each frame of effect $40: triangle note from Sfx40TriNotes by sfx_timer (20 down to 1); SfxDone at the end
Sfx40Step:
        ldy     sfx_timer
        lda     Sfx40TriNotes,y
        jsr     PlayNoteTri
        dec     sfx_timer
        bne     Sfx40TriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before 20 triangle notes; read with Y = 1-20
Sfx40TriNotes:
        rts

        .byte   $02,$16,$16,$16,$02,$1A,$1A,$1A
        .byte   $02,$6C,$6C,$6C,$02,$74,$74,$74
        .byte   $02,$76,$76,$76
; Starts or continues the effect whose bit is set in $F2
SfxDispatch:
        ldy     sfx2_request
        tya
        cmp     #$30
        beq     @start_30
        lda     sfx2_current
        cmp     #$30
        beq     @step_30
        lsr     sfx2_request
        bcs     @start_01
        lsr     a
        bcs     @step_01
        lsr     sfx2_request
        bcs     Sfx2_02Start
        lsr     a
        bcs     Sfx2_02Step
        lsr     sfx2_request
        bcs     @start_04
        lsr     a
        bcs     @step_04
        lsr     sfx2_request
        bcs     @start_08
        lsr     a
        bcs     @step_08
        lsr     sfx2_request
        bcs     @start_10
        lsr     a
        bcs     @step_10
        lsr     sfx2_request
        bcs     @start_20
        lsr     a
        bcs     @step_20
        lsr     sfx2_request
        bcs     @start_40
        lsr     a
        bcs     @step_40
        lsr     sfx2_request
        bcs     @start_80
        lsr     a
        bcs     @step_80
        rts

@start_01:
        jmp     Sfx2_01Start

@step_01:
        jmp     Sfx2_01Step

@start_04:
        jmp     Sfx2_04Start

@step_04:
        jmp     Sfx2_04Step

@start_08:
        jmp     Sfx2_08Start

@step_08:
        jmp     Sfx2_08Step

@start_10:
        jmp     Sfx2_10Start

@step_10:
        jmp     Sfx2_10Step

@start_20:
        jmp     Sfx2_20Start

@step_20:
        jmp     Sfx2_20Step

@start_40:
        jmp     Sfx2_40Start

@step_40:
        jmp     Sfx2_40Step

@start_80:
        jmp     Sfx2_80Start

@step_80:
        jmp     Sfx2_80Step

@start_30:
        jmp     Sfx2_30Start

@step_30:
        jmp     Sfx2_30Step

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
        bmi     @samples_off
        ora     #$10
@samples_off:
        sta     APUSTATUS
; Not in the candidate list (branch target)
Sfx2_02Step:
        lda     APUSTATUS
        and     #$10
        bne     @still_playing
        ora     #$0F
        sta     APUSTATUS
        jsr     SilenceForSample
        lda     #$00
        sta     sfx2_current
@still_playing:
        rts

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
        bmi     @samples_off
        ora     #$19
@samples_off:
        sta     APUSTATUS
; Waits for the sample to end, then restores the channels
Sfx2_01Step:
        lda     APUSTATUS
        and     #$10
        bne     @still_playing
        ora     #$0F
        sta     APUSTATUS
        jsr     SilenceForSample
        lda     #$00
        sta     sfx2_current
@still_playing:
        rts

; sfx2 bit 2: falling noise, 122 frames
Sfx2_04Start:
        sty     sfx2_current
        lda     #$7A
        sta     sfx2_timer
        jsr     SilenceForSfx
; Each frame of sfx2 effect $04: noise period from Sfx2_04Periods by sfx2_timer, volume falling with the timer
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
; Each frame of the $30 effect: noise volume and period from Sfx2_30Noise, entry sfx2_timer / 4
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
        bne     @still_playing
        lda     #$00
        sta     sfx2_current
@still_playing:
        rts

; sfx2 bit 3: 10-frame noise burst
Sfx2_08Start:
        sty     sfx2_current
        lda     #$0A
        sta     sfx2_timer
        jsr     SilenceForSfx
; Each frame of sfx2 effect $08: noise volume and period from Sfx2_08Vols and Sfx2_08Periods by sfx2_timer; SfxDone at the end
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
        bne     @paused
        ldy     sfx2_timer
        lda     Sfx2_10TriLinear,y
        sta     TRI_LINEAR
        lda     Sfx2_10Sq2Vol,y
        sta     SQ2_VOL
        lda     #$28
        jsr     PlayNoteTri
        lda     #$38
        jsr     PlayNoteSq2
@paused:dec     sfx2_timer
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
; Counts down the 20 frames of sfx2 effect $20, then SfxDone
Sfx2_20Step:
        dec     sfx2_timer
        bne     @still_playing
        lda     #$00
        sta     sfx2_current
        jsr     SfxDone
@still_playing:
        rts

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
; Counts down the 10 frames of sfx2 effect $40, then SfxDone
Sfx2_40Step:
        dec     sfx2_timer
        bne     @still_playing
        lda     #$00
        sta     sfx2_current
        jsr     SfxDone
@still_playing:
        rts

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
; Counts down the 21 frames of sfx2 effect $80, then SfxDone
Sfx2_80Step:
        dec     sfx2_timer
        bne     @still_playing
        jsr     SfxDone
        lda     #$00
        sta     sfx2_current
@still_playing:
        rts

; Unused: 45 bytes of $FF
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
; Unused: 152 bytes of $FF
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

; Called at the start and end of the sample effects: stops the DMC, enables the four tone channels and silences the triangle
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

; Unused: 4 bytes of $FF at the end of the bank
SoundEndFiller:
        .byte   $FF,$FF,$FF,$FF
