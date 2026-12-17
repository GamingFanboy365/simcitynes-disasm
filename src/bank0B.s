; PRG bank $0B (8 KiB).
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export SimThreadStart, SimLoop, SpeedSkipMask, SpeedPhaseMask, SpeedPhaseA
.export SpeedPhaseB, SpeedPhaseC, YieldToMainThread, ScanWholeMap
.export SimulateTile, CountFlag4Tile, UpdateFireTile, FireSpreadLoop
.export CodeReadAsBitMasks, UpdateFloodTile, UpdateRadiationTile
.export UpdateRoadTile, DecayTransportTile, UpdateRailTile, UpdateZone
.export UpdateHospital, UpdateSchool, RevertToEmptyResZone, UpdateTile19Done
.export UpdateResZone, PlaceHospitalOrSchool, UpdateComZone, CheckComPair
.export CheckResPair, ZonePairDX, ZonePairDY, ComPairTile, ResPairTile
.export UpdateIndZone, UpdateSpecialZone, AddPoliceCover
.export SpecialZoneNotPolice, AddFireCover, SpecialZoneNotFire, IncZoneCount
.export IncZoneStateCount, AddZonePop, GetPowerBit, TryTrip, RandomDrive
.export DriveOneStep, PeekNeighbour, PushTripStep, PopTripStep
.export CheckTripDestination, AddTrafficOnRoute, CursorOffMap
.export ZoneTouchesTransport, ZoneEdgeDX, ZoneEdgeDY, UpdateLandValue
.export ScanBlockPollution, UpdateDensityMap, ZoneDensityValue
.export BlurCoverageMaps, UpdateCrimeMap, BlurScratchToMap19
.export SumScratchNeighbours, AddScratchToE7, BlurIntoScratch19
.export SumScratchNeighbours2, AddScratchToE7b, BlurScratchToMap10
.export SumScratch10Neighbours, AddScratch10ToE7, SpreadMap10ToScratch
.export SumMap10Neighbours, AddMap10ToE7, ClearScratchMap, TilePollution
.export BlockDistToCentre, SnapToBuildingCorner, BuildingCornerDX
.export BuildingCornerDY, GetMapTile, SetMapTile, StepCursor
.export StepCursorOpposite, CursorUp, CursorRight, CursorDown, CursorLeft
.export CursorBlocked, SaveCursor, RestoreCursor, ClearScanTotals
.export DecayGrowthMap, DecayTrafficMap, EndMapUpdate, BeginMapUpdate
.export AdvanceTileAnimation, TileAnimationNext, LandMinusPollution
.export UnusedBlockDistance, ReturnZero, GrowResZone, GrowComZone
.export GrowIndZone, ShrinkResZone, ShrinkComZone, ShrinkIndZone, SetResTile
.export SetComTile, SetIndTile, AddToGrowthMap, GetLandClass
.export ReadMap19Selected, ReadPollutionMap, ReadGrowthMap, ReadPopDensityMap
.export ReadCrimeMap, ReadLandValueMap, ReadScratch19, ReadMap19
.export ReadTrafficMap, ReadMap10, ReadScratch10, ReadPoliceMap
.export ReadFireMap, ReadMap10XY, ReadMapNibble, CountFlag4AroundBlock
.export CountFlag4InBlock, WriteMap19Selected, WritePollutionMap
.export WriteGrowthMap, WritePopDensityMap, WriteCrimeMap, WriteLandValueMap
.export WriteScratch19, WriteMap19, WriteTrafficMap, WriteMap10
.export WriteScratch10, WritePoliceMap, WriteFireMap, WriteMap10XY
.export WriteMapNibble, BlockDistance, BlockToCursor, CheckTrafficAt
.export CanPowerNeighbour, TileTakesPower, BitMasksMsbFirst, TileFlags
.export ResZonePop, ComZonePop, IndZonePop, HandleDisasters, DisasterFire
.export DisasterFlood, Dir4DX, Dir4DY, DisasterEarthquake, DisasterAirCrash
.export DisasterTornado, DisasterMonster, LaunchMonster, DisasterMonsterDone
.export ExplodeTileAt, IrradiateTile, IgniteTile, FloodTile, DamageTile
.export DisasterMeltdown, SetEventPosition, RunScenarioDisaster
.export MeasureTraffic

.segment "BANK0B"

; Second thread starts here (see InitThreads): runs every map update once and EvaluateCity, then falls into SimLoop
SimThreadStart:
        farcall_xy UpdateDemand, $00, $FA
        jsr     ClearScanTotals
        jsr     ScanWholeMap
        jsr     BlurCoverageMaps
        farcall_xy SpreadPower, $00, $FA
        jsr     UpdateLandValue
        jsr     UpdateCrimeMap
        jsr     UpdateDensityMap
        lda     #$FF
        sta     sim_updated
        sta     sim_updated+1
        farcall_xy EvaluateCity, $00, $FA
        lda     #$00
        sta     sim_pass
; One pass of the simulation; loops forever
SimLoop:
        jsr     YieldToMainThread
        inc     sim_pass
        lda     sim_pass
        lsr     a
        bcc     @skip_demand
        farcall_xy UpdateDemand, $00, $FA
@skip_demand:  jsr     AdvanceTileAnimation
        lda     frame_counter
        sta     rng_state
        lda     tax_rate_total
        clc
        adc     tax_rate
        sta     tax_rate_total
        bcc     @no_tax_carry
        inc     tax_rate_total+1
@no_tax_carry:  lda     #$00
        sta     power_stack_count
        sta     power_stack_count+1
        lda     #$07
        sta     sim_busy+1
        jsr     ClearScanTotals
        jsr     ScanWholeMap
        lda     #$03
        sta     sim_busy+1
        jsr     BlurCoverageMaps
        lda     #$00
        sta     sim_busy+1
        jsr     AdvanceTileAnimation
        lda     sim_pass
        and     #$03
        bne     @decay_traffic
        lda     #$03
        sta     sim_updated+1
        inc     sim_month
        lda     sim_month
        cmp     #$0C
        bne     @month_done
        lda     #$00
        sta     sim_month
        lda     sim_year+1
        cmp     #$27
        bne     @inc_year
        lda     sim_year
        cmp     #$0F
        beq     @new_year
@inc_year:  inc     sim_year
        bne     @new_year
        inc     sim_year+1
@new_year:  farcall_xy ShiftHistory10, $00, $FA
        farcall_xy YearlyBudget, $00, $FA
        farcall_xy EvaluateCity, $00, $FA
        jsr     AdvanceTileAnimation
        farcall_xy YearLastDigit, $00, $FA
        lda     sim_tmp
        bne     @month_done
        farcall_xy ShiftHistory100, $00, $FA
@month_done:  jsr     DecayGrowthMap
        jsr     AdvanceTileAnimation
@decay_traffic:  jsr     DecayTrafficMap
        jsr     AdvanceTileAnimation
        farcall_xy CheckMessages, $00, $FA
@wait_while_stopped:  ldy     game_speed
        cpy     #$03
        bne     @running
        jsr     YieldToMainThread
        jmp     @wait_while_stopped

@running:  lda     SpeedSkipMask,y
        and     sim_pass
        bne     @skip_power
        lda     #$02
        jsr     BeginMapUpdate
        farcall_xy SpreadPower, $00, $FA
        lda     #$02
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@skip_power:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseA,y
        bne     @skip_land_value
        lda     #$A0
        jsr     BeginMapUpdate
        jsr     UpdateLandValue
        lda     #$A0
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@skip_land_value:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseB,y
        bne     @skip_crime
        lda     #$40
        jsr     BeginMapUpdate
        jsr     UpdateCrimeMap
        lda     #$40
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@skip_crime:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseC,y
        bne     @skip_density
        lda     #$04
        jsr     BeginMapUpdate
        jsr     UpdateDensityMap
        lda     #$04
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@skip_density:  jsr     HandleDisasters
        jsr     AdvanceTileAnimation
        jmp     SimLoop

; Indexed by game speed ($060B)
SpeedSkipMask:
        .byte   $03,$00,$00,$00
; By game_speed: SimLoop ANDs sim_pass with it and compares with SpeedPhaseA/B/C to choose the passes for each map update
SpeedPhaseMask:
        .byte   $0F,$07,$03,$00
; By game_speed: masked sim_pass on which SimLoop runs UpdateLandValue
SpeedPhaseA:
        .byte   $00,$00,$00,$00
; By game_speed: masked sim_pass on which SimLoop runs UpdateCrimeMap
SpeedPhaseB:
        .byte   $04,$02,$01,$00
; By game_speed: masked sim_pass on which SimLoop runs UpdateDensityMap
SpeedPhaseC:
        .byte   $08,$04,$02,$00
; Sets $0101/$0106, then waits until the main thread clears $0101
YieldToMainThread:
        lda     #$FF
        sta     sim_handshake
        lda     #$01
        sta     main_thread_busy
@wait:  lda     sim_handshake
        bne     @wait
        rts

; Visits all 76x76 map tiles
ScanWholeMap:
        ldy     #$00
@row_loop:  ldx     #$00
@col_loop:  txa
        pha
        tya
        pha
        stx     map_x
        sty     map_y
        jsr     SnapToBuildingCorner
        jsr     SimulateTile
        pla
        tay
        pla
        tax
        inx
        cpx     #$4C
        bne     @col_loop
        iny
        cpy     #$4C
        bne     @row_loop
        ldy     airport_count
        beq     @no_airport
        lda     movers_active
        sta     sim_tmp
        lsr     sim_tmp
        bcs     @mover0_busy
        ora     #$01
        sta     movers_active
        ldy     airport_pos
        iny
        iny
        sty     mover_pos
        iny
        sty     mover_target
        ldy     airport_pos+1
        iny
        iny
        sty     mover_pos+1
        iny
        sty     mover_target+1
        lda     #$03
        sta     mover_dir
        bne     @check_loan_flags
@mover0_busy:  lsr     sim_tmp
        bcs     @check_loan_flags
        ldy     airport_count
        beq     @no_airport
        ora     #$02
        sta     movers_active
        lda     #$84
        sta     mover1_sequence
        lda     #$20
        sta     mover1_seq_timer
        lda     airport_pos
        sta     mover_target+2
        clc
        adc     #$03
        sta     mover_pos+2
        ldy     airport_pos+1
        sty     mover_pos+3
        iny
        iny
        sty     mover_target+3
        lda     #$06
        sta     mover_dir+1
        bne     @check_loan_flags
@no_airport:  lda     movers_active
        and     #$FC
        sta     movers_active
@check_loan_flags:  lda     loan_flags
        bpl     @flag_not_shown
        and     #$01
        bne     @sum_totals
        lda     #$00
        beq     @store_loan_flags
@flag_not_shown:  and     #$01
        beq     @sum_totals
        lda     #$1F
        sta     banner_number
        lda     #$01
        sta     banner_request
        lda     #$80
@store_loan_flags:  sta     loan_flags
@sum_totals:  lda     res_zones
        clc
        adc     com_zones
        sta     sim_tmp
        lda     res_zones+1
        adc     com_zones+1
        sta     sim_tmp+1
        lda     sim_tmp
        clc
        adc     ind_zones
        sta     rci_zone_total
        lda     sim_tmp+1
        clc
        adc     ind_zones+1
        sta     rci_zone_total+1
        lda     nuclear_plant_count
        clc
        adc     coal_plant_count
        sta     shared_tmp_a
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
        lda     sim_tmp
        clc
        adc     res_pop
        sta     sim_tmp
        lda     sim_tmp+1
        adc     res_pop+1
        sta     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        lda     #$14
        pha
        jsr     Multiply16x8
        pla
        sta     population
        pla
        sta     population+1
        pla
        sta     population+2
        lda     built_zones
        clc
        adc     empty_zones
        sta     zone_total
        lda     built_zones+1
        adc     empty_zones+1
        sta     zone_total+1
        lda     zone_total
        clc
        adc     other_zones
        sta     zone_total
        lda     zone_total+1
        adc     other_zones+1
        sta     zone_total+1
        rts

; Handles the tile in $06A3 (set by SnapToBuildingCorner): counts it and runs its update (fire, flood, radiation, road, rail, zone)
SimulateTile:  ldy     sim_cursor_tile
        cpy     #$EB
        bne     @not_tile_eb
        nop
@not_tile_eb:  cpy     #$90
        bcc     @check_tile_90
        lda     TileFlags,y
        bpl     @check_tile_90
        inc     power_line_count
        bne     @check_tile_90
        inc     power_line_count+1
@check_tile_90:  cpy     #$90
        bne     @not_tile_90
        inc     bare_land_count
        bne     @done
        inc     bare_land_count+1
@done:  rts

@not_tile_90:  lda     sim_cursor_tile
        cmp     #$E6
        bne     @not_fire
        jmp     UpdateFireTile

@not_fire:  cmp     #$B5
        bne     @not_flood
        jmp     UpdateFloodTile

@not_flood:  cmp     #$B6
        bne     @not_radiation
        jmp     UpdateRadiationTile

@not_radiation:  tay
        lda     TileFlags,y
        and     #$20
        beq     @not_road
        jmp     UpdateRoadTile

@not_road:  lda     TileFlags,y
        and     #$08
        beq     @not_zone
        lda     cursor_snapped
        bne     @not_zone
        jmp     UpdateZone

@not_zone:  lda     TileFlags,y
        and     #$10
        beq     @not_rail
        jmp     UpdateRailTile

@not_rail:  lda     TileFlags,y
        and     #$04
        beq     @not_flag4
        jmp     CountFlag4Tile

@not_flag4:  cpy     #$E7
        bne     @exit
        sty     tile_anim_pending
@exit:  rts

; TileFlags bit 2 tiles: counts park ($B2-$B3) in park_count, water and coast ($BD-$CD) in water_count, forest ($CE-$DF) in forest_count
CountFlag4Tile:  lda     sim_cursor_tile
        cmp     #$B2
        bcc     @done
        cmp     #$B4
        bcs     @not_b2_b3
        inc     park_count
        bne     @counted_b2
        inc     park_count+1
@counted_b2:  rts

@not_b2_b3:  cmp     #$BD
        bcc     @done
        cmp     #$CE
        bcs     @not_bd_cd
        inc     water_count
        bne     @counted_bd
        inc     water_count+1
@counted_bd:  rts

@not_bd_cd:  cmp     #$E0
        bcs     @done
        inc     forest_count
        bne     @done
        inc     forest_count+1
@done:  rts

; Tile $E6: 1 in 16 burns out to $B4, else may set burnable neighbours (TileFlags bit 6) on fire
UpdateFireTile:  jsr     NextRandom
        cmp     #$F0
        bcc     @spread
        lda     #$B4
        jmp     SetMapTile

@spread:  ldx     #$03
; UpdateFireTile's loop over the 4 neighbours (X = 3 down to 0); a normal label only because CodeReadAsBitMasks sits inside the loop
FireSpreadLoop:  jsr     StepCursorOpposite
        bcs     @next_dir
        jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$40
        beq     @step_back
        jsr     NextRandom
        cmp     #$F4
        bcc     @step_back
        jsr     IgniteTile
@step_back:  jsr     StepCursor
@next_dir:  dex
; Not a table: GetPowerBit reads the 8 code bytes here as bit masks (bank $0A has BitMaskTable at this address)
CodeReadAsBitMasks:  bpl     FireSpreadLoop
        rts

; Tile $B5: while $06C9 counts down, may spread to floodable neighbours (TileFlags bit 1); after that 1 in 8 turns to $90
UpdateFloodTile:  lda     flood_timer
        beq     @receding
        dec     flood_timer
        ldy     #$03
@dir_loop:  tya
        pha
        jsr     NextRandom
        and     #$07
        bne     @next_dir
        lda     map_x
        pha
        clc
        adc     Dir4DX,y
        sta     map_x
        lda     map_y
        pha
        clc
        adc     Dir4DY,y
        sta     map_y
        jsr     CursorOffMap
        bcs     @restore_cursor
        jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$02
        beq     @restore_cursor
        jsr     FloodTile
@restore_cursor:  pla
        sta     map_y
        pla
        sta     map_x
@next_dir:  pla
        tay
        dey
        bpl     @dir_loop
        rts

@receding:  jsr     NextRandom
        and     #$07
        bne     @done
        lda     #$90
        jsr     SetMapTile
@done:  rts

; Tile $B6: very rarely (1 in 4096) turns back into $90
UpdateRadiationTile:  jsr     NextRandom
        bne     @done
        jsr     NextRandom
        cmp     #$10
        bcs     @done
        lda     #$90
        jsr     SetMapTile
@done:  rts

; TileFlags bit 5 tiles: counts them in $068A, then falls into DecayTransportTile
UpdateRoadTile:  inc     road_count
        bne     DecayTransportTile
        inc     road_count+1
; If $0658 (road funding) is under 30, a tile that carries no power may rarely turn into $B4 (or $BD if TileFlags bit 0)
DecayTransportTile:  lda     TileFlags,y
        bmi     @done
        lda     road_funding
        cmp     #$1E
        bcs     @done
        jsr     NextRandom
        bne     @done
        jsr     NextRandom
        and     #$3F
        cmp     road_funding
        bcc     @done
        ldx     #$BD
        lda     TileFlags,y
        and     #$01
        bne     @set_tile
        ldx     #$B4
@set_tile:  txa
        jsr     SetMapTile
@done:  rts

        .byte   $60
; TileFlags bit 4 tiles: counts them in $068C, may start the train mover ($013E bit 3) here, then DecayTransportTile
UpdateRailTile:  inc     rail_count
        bne     @check_train
        inc     rail_count+1
@check_train:  lda     movers_active
        and     #$08
        bne     @decay
        lda     sim_cursor_tile
        cmp     #$B7
        beq     @decay
        cmp     #$B8
        beq     @decay
        cmp     #$BB
        beq     @decay
        cmp     #$BC
        beq     @decay
        lda     map_x
        sta     mover_pos+6
        sta     mover_target+6
        lda     map_y
        sta     mover_pos+7
        sta     mover_target+7
        lda     map_x
        cmp     #$4B
        bcs     @decay
        lda     map_y
        cmp     #$4B
        bcs     @decay
        ldx     #$02
        inc     map_x
@probe_next:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$10
        beq     @not_plain_rail
        cpy     #$B7
        beq     @not_plain_rail
        cpy     #$B8
        beq     @not_plain_rail
        cpy     #$BB
        beq     @not_plain_rail
        cpy     #$BC
        bne     @start_train
@not_plain_rail:  cpx     #$04
        beq     @decay
        ldx     #$04
        dec     map_x
        inc     map_y
        bpl     @probe_next
@start_train:  stx     mover_dir+3
        stx     mover_goal_dir+3
        lda     #$00
        sta     mover_fine+6
        sta     mover_fine+7
        lda     movers_active
        ora     #$08
        sta     movers_active
@decay:  jmp     DecayTransportTile

; Zone or building anchor tile: reads its power bit, then runs the residential, commercial, industrial or special-building update
UpdateZone:  jsr     GetPowerBit
        sta     zone_powered
        beq     @pick_update
        inc     powered_zones
        bne     @pick_update
        inc     powered_zones+1
@pick_update:  lda     sim_cursor_tile
        cmp     #$50
        bcc     @below_50
        ldx     #$04
        jsr     IncZoneStateCount
        jmp     UpdateSpecialZone

@below_50:  cmp     #$20
        bcs     @not_residential
        cmp     #$19
        bne     @not_tile_19
        ldx     #$04
        jsr     IncZoneStateCount
        jmp     UpdateHospital

@not_tile_19:  cmp     #$1A
        bne     @residential
        ldx     #$04
        jsr     IncZoneStateCount
        jmp     UpdateSchool

@residential:  jmp     UpdateResZone

@not_residential:  cmp     #$40
        bcs     @industrial
        jmp     UpdateComZone

@industrial:  jmp     UpdateIndZone

; Hospital (tile $19): counts it in hospital_count; while hospital_need is negative, 1 in 21 turns it back into an empty zone ($00)
UpdateHospital:  inc     hospital_count
        bne     @counted
        inc     hospital_count+1
@counted:  lda     hospital_need
        bpl     UpdateTile19Done
        lda     #$15
        jsr     RandomBelow
        bne     UpdateTile19Done
        beq     RevertToEmptyResZone
; School (tile $1A): same as UpdateHospital, with school_count and school_need
UpdateSchool:  inc     school_count
        bne     @counted
        inc     school_count+1
@counted:  lda     school_need
        bpl     UpdateTile19Done
        lda     #$15
        jsr     RandomBelow
        bne     UpdateTile19Done
; Shared tail of UpdateHospital/UpdateSchool: sets the tile to $00 (empty residential zone)
RevertToEmptyResZone:  lda     #$00
        jmp     SetMapTile

; Shared RTS of UpdateHospital and UpdateSchool
UpdateTile19Done:  rts

; Zone tiles $00-$18: adds its population, checks a trip, then grows or shrinks it from demand ($05F3) and land value
UpdateResZone:  ldx     #$00
        jsr     IncZoneCount
        ldy     sim_cursor_tile
        lda     ResZonePop,y
        sta     zone_level
        jsr     AddZonePop
        ldx     #$00
        lda     sim_cursor_tile
        bne     @count_state
        inx
        inx
@count_state:  jsr     IncZoneStateCount
        jsr     CheckResPair
        lda     #$24
        jsr     RandomBelow
        cmp     zone_level
        bcs     @trip_ok
        lda     #$00
        jsr     TryTrip
        bcs     @trip_ok
        jsr     GetLandClass
        jmp     ShrinkResZone

@trip_ok:  jsr     SnapToBuildingCorner
        lda     sim_cursor_tile
        beq     @check_growth
        jsr     NextRandom
        and     #$03
        bne     @done
@check_growth:  jsr     NextRandom
        sta     sim_tmp+3
        lda     res_demand
        clc
        adc     #$80
        pha
        lda     #$96
        pha
        jsr     Multiply8x8
        pla
        pla
        sec
        sbc     #$4B
        sta     sim_tmp+2
        jsr     LandMinusPollution
        clc
        adc     sim_tmp+2
        clc
        adc     #$80
        ldy     zone_powered
        bne     @powered
        lda     #$48
@powered:  sta     sim_tmp+2
        cmp     #$7F
        bcc     @try_shrink
        sbc     #$67
        cmp     sim_tmp+3
        bcc     @try_shrink
        lda     zone_level
        bne     @grow
        lda     sim_tmp+3
        and     #$03
        bne     @grow
        jmp     PlaceHospitalOrSchool

@grow:  jsr     GetLandClass
        jmp     GrowResZone

@try_shrink:  lda     sim_tmp+2
        cmp     #$82
        bcs     @done
        adc     #$67
        cmp     sim_tmp+3
        bcs     @done
        jsr     GetLandClass
        jmp     ShrinkResZone

@done:  rts

; Turns the zone into a hospital ($19) or school ($1A) when hospital_need or school_need is positive, then clears that value
PlaceHospitalOrSchool:  jsr     NextRandom
        bpl     @try_1a
        lda     hospital_need
        bmi     @done
        beq     @done
        lda     #$19
        jsr     SetMapTile
        lda     #$00
        sta     hospital_need
        rts

@try_1a:  lda     school_need
        bmi     @done
        beq     @done
        lda     #$1A
        jsr     SetMapTile
        lda     #$00
        sta     school_need
@done:  rts

; Zone tiles $20-$38: like UpdateResZone, using demand $05F4
UpdateComZone:  ldx     #$02
        jsr     IncZoneCount
        lda     sim_cursor_tile
        sec
        sbc     #$20
        tay
        lda     ComZonePop,y
        sta     zone_level
        jsr     AddZonePop
        ldx     #$00
        lda     sim_cursor_tile
        cmp     #$20
        bne     @count_state
        inx
        inx
@count_state:  jsr     IncZoneStateCount
        jsr     CheckComPair
        lda     #$06
        jsr     RandomBelow
        cmp     zone_level
        bcs     @trip_ok
        lda     #$01
        jsr     TryTrip
        bcs     @trip_ok
        jsr     GetLandClass
        jmp     ShrinkComZone

@trip_ok:  jsr     NextRandom
        and     #$03
        bne     @done
        jsr     NextRandom
        sta     sim_tmp+3
        lda     #$00
        clc
        adc     com_demand
        clc
        adc     #$80
        ldy     zone_powered
        bne     @powered
        lda     #$48
@powered:  sta     sim_tmp+2
        cmp     #$7F
        bcc     @try_shrink
        sbc     #$67
        cmp     sim_tmp+3
        bcc     @try_shrink
        jsr     GetLandClass
        jmp     GrowComZone

@try_shrink:  lda     sim_tmp+2
        cmp     #$82
        bcs     @done
        adc     #$67
        cmp     sim_tmp+3
        bcs     @done
        jsr     GetLandClass
        jmp     ShrinkComZone

@done:  rts

; Tiles $35-$38 (one building on two zones): if the partner zone no longer matches, turns back into $34
CheckComPair:  lda     sim_cursor_tile
        cmp     #$35
        bcc     @not_pair
        ldx     #$01
        jsr     SaveCursor
        lda     sim_cursor_tile
        sec
        sbc     #$35
        tay
        lda     map_x
        clc
        adc     ZonePairDX,y
        sta     map_x
        lda     map_y
        clc
        adc     ZonePairDY,y
        sta     map_y
        tya
        pha
        jsr     GetMapTile
        tax
        pla
        tay
        txa
        cmp     ComPairTile,y
        beq     @partner_ok
        ldx     #$01
        jsr     RestoreCursor
        lda     #$34
        jmp     SetMapTile

@partner_ok:  ldx     #$01
        jmp     RestoreCursor

@not_pair:  rts

; Tiles $15-$18: if the partner zone no longer matches, turns back into $14
CheckResPair:  lda     sim_cursor_tile
        cmp     #$15
        bcc     @not_pair
        ldx     #$01
        jsr     SaveCursor
        lda     sim_cursor_tile
        sec
        sbc     #$15
        tay
        lda     map_x
        clc
        adc     ZonePairDX,y
        sta     map_x
        lda     map_y
        clc
        adc     ZonePairDY,y
        sta     map_y
        tya
        pha
        jsr     GetMapTile
        tax
        pla
        tay
        txa
        cmp     ResPairTile,y
        beq     @partner_ok
        ldx     #$01
        jsr     RestoreCursor
        lda     #$14
        jmp     SetMapTile

@partner_ok:  ldx     #$01
        jmp     RestoreCursor

@not_pair:  rts

; X offset of the partner zone, by tile - $15 or - $35
ZonePairDX:  .byte   $00,$00,$02,$FE
; Y offset of the partner zone, same index as ZonePairDX
ZonePairDY:  .byte   $02,$FE,$00,$00
; Tile the partner of $35-$38 must hold
ComPairTile:  .byte   $36,$35,$38,$37
; Tile the partner of $15-$18 must hold
ResPairTile:  .byte   $16,$15,$18,$17
; Zone tiles $40-$48: like UpdateResZone, using demand $05F5
UpdateIndZone:  ldx     #$04
        jsr     IncZoneCount
        lda     sim_cursor_tile
        sec
        sbc     #$40
        tay
        lda     IndZonePop,y
        sta     zone_level
        jsr     AddZonePop
        ldx     #$00
        lda     sim_cursor_tile
        cmp     #$40
        bne     @count_state
        inx
        inx
@count_state:  jsr     IncZoneStateCount
        lda     #$06
        jsr     RandomBelow
        cmp     zone_level
        bcs     @trip_ok
        lda     #$02
        jsr     TryTrip
        bcs     @trip_ok
        jsr     GetLandClass
        jmp     ShrinkIndZone

@trip_ok:  jsr     NextRandom
        and     #$03
        bne     @done
        jsr     NextRandom
        sta     sim_tmp+3
        jsr     ReturnZero
        clc
        adc     ind_demand
        clc
        adc     #$80
        ldy     zone_powered
        bne     @powered
        lda     #$48
@powered:  sta     sim_tmp+2
        cmp     #$7F
        bcc     @try_shrink
        sbc     #$67
        cmp     sim_tmp+3
        bcc     @try_shrink
        jsr     GetLandClass
        jmp     GrowIndZone

@try_shrink:  lda     sim_tmp+2
        cmp     #$81
        bcs     @done
        adc     #$67
        cmp     sim_tmp+3
        bcs     @done
        jsr     GetLandClass
        jmp     ShrinkIndZone

@done:  rts

; Tiles $50 and up: counts power plants ($60, $61), police ($50), fire ($51), stadium ($63), airport ($64), seaport ($62); identities checked against their drawn tiles
UpdateSpecialZone:  cmp     #$60
        bne     @not_coal
        lda     coal_plant_count
        bmi     @coal_counted
        inc     coal_plant_count
@coal_counted:  farcall_xy PushPowerTile, $00, $FA
        rts

@not_coal:  cmp     #$61
        bne     @not_nuclear
        lda     nuclear_plant_count
        bmi     @nuclear_counted
        inc     nuclear_plant_count
@nuclear_counted:  farcall_xy PushPowerTile, $00, $FA
        rts

@not_nuclear:  cmp     #$50
        bne     SpecialZoneNotPolice
        lda     police_count
        cmp     #$63
        bcs     @police_counted
        inc     police_count
@police_counted:  lda     police_funding
        sta     sim_tmp+1
        jsr     ZoneTouchesTransport
        bcs     AddPoliceCover
        lsr     sim_tmp+1
; Adds $E7 to the 10x10 police map ($8389, "Police Radius") for the cursor
AddPoliceCover:  jsr     ReadPoliceMap
        clc
        adc     sim_tmp+1
        jmp     WritePoliceMap

; UpdateSpecialZone continued for tiles other than $50: tile $75 adds 15 to the police map, then fire stations ($51)
SpecialZoneNotPolice:  cmp     #$75
        bne     @not_tile_75
        lda     #$0F
        sta     sim_tmp+1
        jmp     AddPoliceCover

@not_tile_75:  cmp     #$51
        bne     SpecialZoneNotFire
        lda     fire_station_count
        cmp     #$63
        bcs     @fire_counted
        inc     fire_station_count
@fire_counted:  lda     fire_funding
        sta     sim_tmp+1
        jsr     ZoneTouchesTransport
        bcs     AddFireCover
        lsr     sim_tmp+1
; Adds $E7 to the 10x10 fire map ($83BB, "Fire Radius") for the cursor
AddFireCover:  jsr     ReadFireMap
        clc
        adc     sim_tmp+1
        jmp     WriteFireMap

; UpdateSpecialZone continued: tile $76 adds 15 to the fire map, then stadium $63, airport $64, seaport $62, tile $70
SpecialZoneNotFire:  cmp     #$76
        bne     @not_tile_76
        lda     #$0F
        sta     sim_tmp+1
        jmp     AddFireCover

@not_tile_76:  cmp     #$63
        bne     @not_stadium
        lda     stadium_count
        bmi     @stadium_counted
        inc     stadium_count
@stadium_counted:  ldy     #$00
        lda     res_demand
        bmi     @store_demand_sign
        iny
@store_demand_sign:  sty     stadium_animating
        rts

@not_stadium:  cmp     #$64
        bne     @not_airport
        lda     airport_count
        bmi     @airport_counted
        inc     airport_count
@airport_counted:  lda     map_x
        sta     airport_pos
        lda     map_y
        sta     airport_pos+1
        rts

@not_airport:  cmp     #$62
        bne     @not_seaport
        lda     seaport_count
        bmi     @seaport_counted
        inc     seaport_count
@seaport_counted:  lda     movers_active
        and     #$04
        bne     @seaport_done
        ldy     #$60
        sty     sim_tmp+1
        ldy     #$00
        sty     sim_tmp
@scan_loop:  lda     (sim_tmp),y
        cmp     #$FE
        beq     @found_tile_fe
        inc     sim_tmp
        bne     @check_end
        inc     sim_tmp+1
@check_end:  lda     sim_tmp
        cmp     #$90
        lda     sim_tmp+1
        sbc     #$16
        bne     @scan_loop
        beq     @seaport_done
@found_tile_fe:  lda     map_x
        sta     mover_pos+4
        lda     map_y
        sta     mover_pos+5
@seaport_done:  rts

@not_seaport:  cmp     #$70
        bne     @done
        lda     loan_flags
        ora     #$01
        sta     loan_flags
@done:  rts

; Increments the 16-bit count at $0677+X (X = 0 residential, 2 commercial, 4 industrial)
IncZoneCount:  inc     res_zones,x
        bne     @done
        inc     res_zones+1,x
@done:  rts

; Increments the 16-bit count at $0690+X (X = 0 built zone, 2 empty zone, 4 other); ScanWholeMap sums them in $0696
IncZoneStateCount:  inc     built_zones,x
        bne     @done
        inc     built_zones+1,x
@done:  rts

; Adds A to the 16-bit population at $05ED+X (X = 0 residential, 2 commercial, 4 industrial)
AddZonePop:  clc
        adc     res_pop,x
        sta     res_pop,x
        bcc     @done
        inc     res_pop+1,x
@done:  rts

; A = cursor's bit in power_bitmap (nonzero = powered). Bug: masks come from CodeReadAsBitMasks, not BitMasksMsbFirst
GetPowerBit:  lda     map_y
        pha
        lda     #$4C
        pha
        jsr     Multiply8x8
        pla
        clc
        adc     map_x
        sta     sim_tmp
        tay
        pla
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
        tya
        and     #$07
        tax
        ldy     #$00
        lda     (sim_tmp),y
        and     CodeReadAsBitMasks,x
        rts

; A = 0/1/2 (res/com/ind): carry set if a road touches the zone and a random drive reaches a destination; then adds traffic on the route
TryTrip:  sta     shared_tmp_a
        ldx     #$01
        jsr     SaveCursor
        lda     #$00
        sta     menu_col
        jsr     ZoneTouchesTransport
        bcc     @no_trip
        jsr     RandomDrive
        bcs     @no_trip
        jsr     AddTrafficOnRoute
        ldx     #$01
        jsr     RestoreCursor
        sec
        rts

@no_trip:  ldx     #$01
        jsr     RestoreCursor
        clc
        rts

; Walks along roads/rails for up to 28 steps; carry clear when CheckTripDestination finds a destination
RandomDrive:  lda     #$05
        sta     shared_tmp_a+1
        ldy     #$00
@step_loop:  sty     menu_cursor_shown
        jsr     DriveOneStep
        bcs     @stuck
        jsr     CheckTripDestination
        bcs     @next_step
        rts

@stuck:  lda     menu_col
        beq     @give_up
        dec     menu_col
        lda     menu_cursor_shown
        clc
        adc     #$03
        sta     menu_cursor_shown
        lda     #$05
        sta     shared_tmp_a+1
@next_step:  ldy     menu_cursor_shown
        iny
        cpy     #$1C
        bcc     @step_loop
@give_up:  sec
        rts

; Moves the cursor onto a random road/rail neighbour, never straight back ($06CD); records every other step; carry set if stuck
DriveOneStep:  lda     #$04
        jsr     RandomBelow
        sta     shared_tmp_b+1
        cmp     #$04
        bcc     @try_dir
@hang:  jmp     @hang

@try_dir:  sta     shared_tmp_b
        cmp     shared_tmp_a+1
        beq     @dir_blocked
        lda     shared_tmp_b
        jsr     PeekNeighbour
        bcs     @dir_blocked
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$30
        beq     @dir_blocked
        ldx     shared_tmp_b
        jsr     StepCursorOpposite
        lda     shared_tmp_b
        clc
        adc     #$02
        and     #$03
        sta     shared_tmp_a+1
        lda     menu_cursor_shown
        lsr     a
        bcc     @skip_record
        jsr     PushTripStep
@skip_record:  clc
        rts

@dir_blocked:  lda     shared_tmp_b+1
        cmp     #$04
        bcc     @next_dir
@hang2:  jmp     @hang2

@next_dir:  inc     shared_tmp_b
        lda     shared_tmp_b
        and     #$03
        cmp     shared_tmp_b+1
        bne     @try_dir
        sec
        rts

; A = direction 0-3: sets $06A3 to the neighbour's (snapped) tile, keeps the cursor; carry set at the map edge
PeekNeighbour:  pha
        ldx     #$02
        jsr     SaveCursor
        pla
        tax
        cpx     #$04
        bcs     @off_map
        jsr     StepCursorOpposite
        bcs     @off_map
        jsr     SnapToBuildingCorner
        ldx     #$02
        jsr     RestoreCursor
        clc
        rts

@off_map:  ldx     #$02
        jsr     RestoreCursor
        sec
        rts

; Appends the cursor to route_x_list/route_y_list (count in menu_col)
PushTripStep:  jsr     WramWriteEnable
        ldy     menu_col
        iny
        lda     map_x
        sta     route_x_list-1,y
        lda     map_y
        sta     route_y_list-1,y
        sty     menu_col
        jmp     WramWriteDisable

; Takes the last cursor position off the route list
PopTripStep:  ldy     menu_col
        lda     route_x_list-1,y
        sta     map_x
        lda     route_y_list-1,y
        sta     map_y
        dey
        sty     menu_col
        rts

; Carry clear if a neighbour is a destination for trip type $06CC (0: tiles $20-$63, 1: below $50, 2: below $20)
CheckTripDestination:  ldx     #$00
@dir_loop:  stx     menu_cursor_timer
        txa
        jsr     PeekNeighbour
        lda     sim_cursor_tile
        ldx     shared_tmp_a
        bne     @not_type0
        cmp     #$20
        bcc     @next_dir
        cmp     #$64
        bcc     @found
        bcs     @next_dir
@not_type0:  dex
        bne     @type2
        cmp     #$50
        bcs     @next_dir
        bcc     @found
@type2:  cmp     #$20
        bcs     @next_dir
@found:  clc
        rts

@next_dir:  ldx     menu_cursor_timer
        inx
        cpx     #$04
        bne     @dir_loop
        sec
        rts

; Adds 2 to the 38x38 map at $7962 for every recorded route step that is not rail
AddTrafficOnRoute:  ldx     menu_col
        beq     @done
@step_loop:  stx     menu_cursor_timer
        jsr     PopTripStep
        jsr     CursorOffMap
        bcs     @done
        jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$10
        bne     @next_step
        jsr     ReadTrafficMap
        clc
        adc     #$02
        jsr     WriteTrafficMap
@next_step:  ldx     menu_cursor_timer
        dex
        bne     @step_loop
@done:  rts

; Carry set if map_x or map_y is 76 or more
CursorOffMap:  lda     map_x
        cmp     #$4C
        bcs     @done
        lda     map_y
        cmp     #$4C
@done:  rts

; Carry set if one of the 8 tiles around the 2x2 zone at the cursor is road or rail (TileFlags $30)
ZoneTouchesTransport:  ldx     #$02
        jsr     SaveCursor
        ldy     #$07
@edge_loop:  sty     sim_tmp
        lda     map_x
        clc
        adc     ZoneEdgeDX,y
        sta     map_x
        cmp     #$4C
        bcs     @next_edge
        lda     map_y
        clc
        adc     ZoneEdgeDY,y
        sta     map_y
        cmp     #$4C
        bcs     @next_edge
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$30
        bne     @found
@next_edge:  ldx     #$02
        jsr     RestoreCursor
        ldy     sim_tmp
        dey
        bpl     @edge_loop
        clc
        rts

@found:  sec
        rts

; Offsets of the 8 tiles around a 2x2 zone
ZoneEdgeDX:  .byte   $FF,$FF,$00,$00,$01,$01,$02,$02
; Y offsets of the 8 tiles around a 2x2 zone, paired with ZoneEdgeDX
ZoneEdgeDY:  .byte   $00,$01,$FF,$02,$FF,$02,$00,$01
; Builds the 19x19 maps $8000 (land value) and $816A (pollution, smoothed); averages in $05F8 and $05FC
UpdateLandValue:  jsr     ClearScratchMap
        lda     #$00
        sta     shared_tmp_a
        sta     shared_tmp_a+1
        sta     shared_tmp_b
        sta     shared_tmp_b+1
        sta     block_y
@row_loop:  lda     #$00
        sta     block_x
@block_loop:  jsr     ScanBlockPollution
        lda     sim_tmp
        beq     @next_block
        jsr     BlockToCursor
        lda     sim_tmp+1
        jsr     WriteScratch19
        jsr     BlockDistToCentre
        sta     sim_tmp
        lda     #$0F
        sec
        sbc     sim_tmp
        asl     a
        asl     a
        asl     a
        asl     a
        sta     sim_tmp+2
        jsr     CountFlag4AroundBlock
        jsr     BlockToCursor
        jsr     ReadPollutionMap
        asl     a
        asl     a
        asl     a
        asl     a
        sta     sim_tmp
        lda     sim_tmp+2
        sec
        sbc     sim_tmp
        bcs     @store_after_pollution
        lda     #$00
@store_after_pollution:  sta     sim_tmp+2
        jsr     BlockToCursor
        jsr     ReadCrimeMap
        cmp     #$0B
        bcc     @add_flag4_bonus
        lda     sim_tmp+2
        sbc     #$14
        bcs     @store_reduced
        lda     #$00
@store_reduced:  sta     sim_tmp+2
@add_flag4_bonus:  lda     sim_tmp+2
        clc
        adc     menu_row
        bcc     @scale_down
        lda     #$FF
@scale_down:  lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     sim_tmp+2
        lsr     a
        clc
        adc     sim_tmp+2
        bne     @not_zero
        lda     #$01
@not_zero:  pha
        clc
        adc     shared_tmp_a
        sta     shared_tmp_a
        bcc     @no_sum_carry
        inc     shared_tmp_a+1
@no_sum_carry:  inc     shared_tmp_b
        bne     @no_count_carry
        inc     shared_tmp_b+1
@no_count_carry:  pla
        jsr     WriteLandValueMap
@next_block:  inc     block_x
        lda     block_x
        cmp     #$13
        beq     @next_row
        jmp     @block_loop

@next_row:  inc     block_y
        lda     block_y
        cmp     #$13
        beq     @all_blocks_done
        jmp     @row_loop

@all_blocks_done:  lda     shared_tmp_b
        ora     shared_tmp_b+1
        bne     @divide
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
        beq     @store_average
@divide:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     shared_tmp_a+1
        sta     sim_tmp+2
        lda     shared_tmp_b
        sta     sim_tmp+4
        lda     shared_tmp_b+1
        sta     sim_tmp+5
        jsr     Divide16
@store_average:  lda     sim_tmp
        sta     avg_land_value
        lda     sim_tmp+1
        sta     avg_land_value+1
        lda     #$00
        sta     map_select
        sta     menu_cursor_timer
        sta     menu_cursor_shown
        sta     menu_col
        sta     menu_row
        jsr     BlurScratchToMap19
        jsr     BlurIntoScratch19
        lda     #$00
@copy_row:  sta     map_y
        lda     #$00
@copy_col:  sta     map_x
        jsr     ReadScratch19
        pha
        cmp     #$00
        beq     @write_copy
        inc     menu_cursor_timer
        bne     @add_to_sum
        inc     menu_cursor_shown
@add_to_sum:  clc
        adc     menu_col
        sta     menu_col
        bcc     @write_copy
        inc     menu_row
@write_copy:  pla
        jsr     WritePollutionMap
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @copy_col
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @copy_row
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     menu_col
        sta     sim_tmp+1
        lda     menu_row
        sta     sim_tmp+2
        lda     menu_cursor_timer
        sta     sim_tmp+4
        lda     menu_cursor_shown
        sta     sim_tmp+5
        jsr     Divide16
        bcc     @store_avg_pollution
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
@store_avg_pollution:  lda     sim_tmp
        sta     avg_pollution
        lda     sim_tmp+1
        sta     avg_pollution+1
        lda     #$A0
        jmp     EndMapUpdate

; For block ($06C1,$06C2): $E6 = 1 if a tile has TileFlags $38, $E7 = sum of TilePollution (max 255)
ScanBlockPollution:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
        lda     block_y
        asl     a
        asl     a
        sta     map_y
@row_loop:  lda     block_x
        asl     a
        asl     a
        sta     map_x
@tile_loop:  jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$38
        beq     @add_pollution
        lda     #$01
        sta     sim_tmp
@add_pollution:  jsr     TilePollution
        tya
        clc
        adc     sim_tmp+1
        bcc     @store_sum
        lda     #$FF
@store_sum:  sta     sim_tmp+1
        inc     map_x
        lda     map_x
        and     #$03
        bne     @tile_loop
        inc     map_y
        lda     map_y
        and     #$03
        bne     @row_loop
        rts

; Builds the 19x19 map $821F from zone sizes, and the zones' mean position in $06BF/$06C0 (38,38 if none)
UpdateDensityMap:  jsr     ClearScratchMap
        ldy     #$00
        sty     shared_tmp_a
        sty     shared_tmp_a+1
        sty     shared_tmp_b
        sty     shared_tmp_b+1
        sty     menu_cursor_timer
        sty     menu_cursor_shown
@row_loop:  sty     map_y
        ldy     #$00
@col_loop:  sty     map_x
        jsr     GetMapTile
        sta     sim_cursor_tile
        tay
        lda     TileFlags,y
        and     #$08
        beq     @next_tile
        jsr     ZoneDensityValue
        sta     sim_tmp+1
        jsr     ReadScratch19
        clc
        adc     sim_tmp+1
        jsr     WriteScratch19
        lda     shared_tmp_a
        clc
        adc     map_x
        sta     shared_tmp_a
        bcc     @no_x_carry
        inc     shared_tmp_a+1
@no_x_carry:  lda     shared_tmp_b
        clc
        adc     map_y
        sta     shared_tmp_b
        bcc     @no_y_carry
        inc     shared_tmp_b+1
@no_y_carry:  inc     menu_cursor_timer
        bne     @next_tile
        inc     menu_cursor_shown
@next_tile:  ldy     map_x
        iny
        cpy     #$4C
        bne     @col_loop
        ldy     map_y
        iny
        cpy     #$4C
        bne     @row_loop
        ldy     #$02
        sty     map_select
        jsr     BlurScratchToMap19
        jsr     BlurIntoScratch19
        jsr     BlurScratchToMap19
        lda     #$04
        jsr     EndMapUpdate
        lda     menu_cursor_timer
        ora     menu_cursor_shown
        beq     @no_zones
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     shared_tmp_a+1
        sta     sim_tmp+2
        lda     menu_cursor_timer
        sta     sim_tmp+4
        lda     menu_cursor_shown
        sta     sim_tmp+5
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        jsr     Divide16
        lda     sim_tmp+1
        sta     city_centre_x
        lda     shared_tmp_b
        sta     sim_tmp+1
        lda     shared_tmp_b+1
        sta     sim_tmp+2
        lda     menu_cursor_timer
        sta     sim_tmp+4
        lda     menu_cursor_shown
        sta     sim_tmp+5
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        jsr     Divide16
        lda     sim_tmp+1
        sta     city_centre_y
        rts

@no_zones:  lda     #$26
        sta     city_centre_x
        sta     city_centre_y
        rts

; A = size value of zone tile $06A3: ResZonePop/8, ComZonePop or IndZonePop; 0 for others
ZoneDensityValue:  lda     sim_cursor_tile
        cmp     #$20
        bcs     @not_res
        tay
        lda     ResZonePop,y
        lsr     a
        lsr     a
        lsr     a
        rts

@not_res:  cmp     #$40
        bcs     @not_com
        sec
        sbc     #$20
        tay
        lda     ComZonePop,y
        rts

@not_com:  cmp     #$50
        bcs     @not_zone
        sec
        sbc     #$40
        tay
        lda     IndZonePop,y
        rts

@not_zone:  lda     #$00
        rts

; Spreads and smooths the 10x10 maps $8389 and $83BB
BlurCoverageMaps:  lda     #$00
        sta     map_select
        jsr     SpreadMap10ToScratch
        jsr     BlurScratchToMap10
        lda     #$01
        sta     map_select
        jsr     SpreadMap10ToScratch
        jmp     BlurScratchToMap10

; Builds the 19x19 map $80B5: 15 - $8000 + $821F - 4 x $8389, where $8000 is nonzero; average in $05FA. The crime map
UpdateCrimeMap:  lda     #$00
        sta     shared_tmp_a
        sta     shared_tmp_a+1
        sta     menu_cursor_timer
        sta     menu_cursor_shown
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        jsr     ReadLandValueMap
        beq     @store_value
        sta     sim_tmp+1
        inc     menu_cursor_timer
        bne     @no_count_carry
        inc     menu_cursor_shown
@no_count_carry:  lda     #$0F
        sec
        sbc     sim_tmp+1
        sta     sim_tmp+1
        jsr     ReadPopDensityMap
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        jsr     ReadPoliceMap
        asl     a
        asl     a
        sta     sim_tmp
        lda     sim_tmp+1
        sec
        sbc     sim_tmp
        bcs     @store_value
        lda     #$00
@store_value:  pha
        jsr     WriteCrimeMap
        pla
        clc
        adc     shared_tmp_a
        sta     shared_tmp_a
        bcc     @no_sum_carry
        inc     shared_tmp_a+1
@no_sum_carry:  lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @row_loop
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     shared_tmp_a+1
        sta     sim_tmp+2
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     menu_cursor_timer
        sta     sim_tmp+4
        lda     menu_cursor_shown
        sta     sim_tmp+5
        jsr     Divide16
        bcc     @store_average
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
@store_average:  lda     sim_tmp
        sta     avg_crime
        lda     sim_tmp+1
        sta     avg_crime+1
        lda     #$40
        jmp     EndMapUpdate

; Selected 19x19 map ($06C4) = (centre + 4 neighbours of scratch_map) / 4, max 15
BlurScratchToMap19:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumScratchNeighbours
        jsr     ReadScratch19
        clc
        adc     sim_tmp+1
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     @store
        lda     #$0F
@store:  jsr     WriteMap19Selected
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @row_loop
        rts

; Adds the 4 neighbouring 19x19 values of scratch_map to $E7
SumScratchNeighbours:  lda     map_x
        cmp     #$04
        bcc     @no_left
        sbc     #$04
        sta     map_x
        jsr     AddScratchToE7
        lda     map_x
        clc
        adc     #$04
        sta     map_x
@no_left:  lda     map_x
        cmp     #$48
        bcs     @no_right
        adc     #$04
        sta     map_x
        jsr     AddScratchToE7
        lda     map_x
        sec
        sbc     #$04
        sta     map_x
@no_right:  lda     map_y
        cmp     #$04
        bcc     @no_up
        sbc     #$04
        sta     map_y
        jsr     AddScratchToE7
        lda     map_y
        clc
        adc     #$04
        sta     map_y
@no_up:  lda     map_y
        cmp     #$48
        bcs     @no_down
        adc     #$04
        sta     map_y
        jsr     AddScratchToE7
        lda     map_y
        sec
        sbc     #$04
        sta     map_y
@no_down:  rts

; $E7 += 19x19 value of scratch_map at the cursor
AddScratchToE7:  jsr     ReadScratch19
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; scratch_map = (4 neighbours of scratch_map + selected map's centre) / 4, max 15
BlurIntoScratch19:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumScratchNeighbours2
        jsr     ReadMap19Selected
        clc
        adc     sim_tmp+1
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     @store
        lda     #$0F
@store:  jsr     WriteScratch19
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @row_loop
        rts

; Copy of SumScratchNeighbours
SumScratchNeighbours2:  lda     map_x
        cmp     #$04
        bcc     @no_left
        sbc     #$04
        sta     map_x
        jsr     AddScratchToE7b
        lda     map_x
        clc
        adc     #$04
        sta     map_x
@no_left:  lda     map_x
        cmp     #$48
        bcs     @no_right
        adc     #$04
        sta     map_x
        jsr     AddScratchToE7b
        lda     map_x
        sec
        sbc     #$04
        sta     map_x
@no_right:  lda     map_y
        cmp     #$04
        bcc     @no_up
        sbc     #$04
        sta     map_y
        jsr     AddScratchToE7b
        lda     map_y
        clc
        adc     #$04
        sta     map_y
@no_up:  lda     map_y
        cmp     #$48
        bcs     @no_down
        adc     #$04
        sta     map_y
        jsr     AddScratchToE7b
        lda     map_y
        sec
        sbc     #$04
        sta     map_y
@no_down:  rts

; Copy of AddScratchToE7
AddScratchToE7b:  jsr     ReadScratch19
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; Selected 10x10 map ($06C4) = (centre + 4 neighbours of 10x10 scratch_map) / 4, max 15
BlurScratchToMap10:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumScratch10Neighbours
        jsr     ReadScratch10
        clc
        adc     sim_tmp+1
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     @store
        lda     #$0F
@store:  jsr     WriteMap10
        lda     map_x
        clc
        adc     #$08
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$08
        cmp     #$4C
        bcc     @row_loop
        rts

; Adds the 4 neighbouring 10x10 values of scratch_map to $E7
SumScratch10Neighbours:  lda     map_x
        cmp     #$08
        bcc     @no_left
        sbc     #$08
        sta     map_x
        jsr     AddScratch10ToE7
        lda     map_x
        clc
        adc     #$08
        sta     map_x
@no_left:  lda     map_x
        cmp     #$44
        bcs     @no_right
        adc     #$08
        sta     map_x
        jsr     AddScratch10ToE7
        lda     map_x
        sec
        sbc     #$08
        sta     map_x
@no_right:  lda     map_y
        cmp     #$08
        bcc     @no_up
        sbc     #$08
        sta     map_y
        jsr     AddScratch10ToE7
        lda     map_y
        clc
        adc     #$08
        sta     map_y
@no_up:  lda     map_y
        cmp     #$48
        bcs     @no_down
        adc     #$08
        sta     map_y
        jsr     AddScratch10ToE7
        lda     map_y
        sec
        sbc     #$08
        sta     map_y
@no_down:  rts

; $E7 += 10x10 value of scratch_map at the cursor
AddScratch10ToE7:  jsr     ReadScratch10
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; 10x10 scratch_map = (centre + 4 neighbours of the selected 10x10 map) / 2, max 15
SpreadMap10ToScratch:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumMap10Neighbours
        jsr     ReadMap10
        clc
        adc     sim_tmp+1
        lsr     a
        cmp     #$0F
        bcc     @store
        lda     #$0F
@store:  jsr     WriteScratch10
        lda     map_x
        clc
        adc     #$08
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$08
        cmp     #$4C
        bcc     @row_loop
        rts

; Adds the 4 neighbouring values of the selected 10x10 map to $E7
SumMap10Neighbours:  lda     map_x
        cmp     #$08
        bcc     @no_left
        sbc     #$08
        sta     map_x
        jsr     AddMap10ToE7
        lda     map_x
        clc
        adc     #$08
        sta     map_x
@no_left:  lda     map_x
        cmp     #$44
        bcs     @no_right
        adc     #$08
        sta     map_x
        jsr     AddMap10ToE7
        lda     map_x
        sec
        sbc     #$08
        sta     map_x
@no_right:  lda     map_y
        cmp     #$08
        bcc     @no_up
        sbc     #$08
        sta     map_y
        jsr     AddMap10ToE7
        lda     map_y
        clc
        adc     #$08
        sta     map_y
@no_up:  lda     map_y
        cmp     #$44
        bcs     @no_down
        adc     #$08
        sta     map_y
        jsr     AddMap10ToE7
        lda     map_y
        sec
        sbc     #$08
        sta     map_y
@no_down:  rts

; $E7 += selected 10x10 value at the cursor
AddMap10ToE7:  jsr     ReadMap10
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; Zeroes the 181 bytes of scratch_map
ClearScratchMap:  jsr     WramWriteEnable
        ldy     #$00
        tya
@loop:  sta     scratch_map,y
        iny
        cpy     #$B5
        bne     @loop
        jmp     WramWriteDisable

; Y = weight of tile $06A3: 2 for $41-$4F, 3 for $60, $62, $64, $E6, 15 for $B5, else 0
TilePollution:  ldy     #$02
        lda     sim_cursor_tile
        cmp     #$50
        bcs     @not_ind_building
        cmp     #$40
        bcc     @not_ind_building
        bne     @done
        ldy     #$00
        rts

@not_ind_building:  ldy     #$03
        cmp     #$E6
        beq     @done
        cmp     #$62
        beq     @done
        cmp     #$64
        beq     @done
        cmp     #$60
        beq     @done
        ldy     #$0F
        cmp     #$B5
        beq     @done
        ldy     #$00
@done:  rts

; A = |$06BF/4 - $06C1| + |$06C0/4 - $06C2|, at most 14
BlockDistToCentre:  lda     city_centre_x
        lsr     a
        lsr     a
        sec
        sbc     block_x
        bcs     @have_dx
        eor     #$FF
        clc
        adc     #$01
@have_dx:  sta     sim_tmp
        lda     city_centre_y
        lsr     a
        lsr     a
        sec
        sbc     block_y
        bcs     @have_dy
        eor     #$FF
        clc
        adc     #$01
@have_dy:  clc
        adc     sim_tmp
        cmp     #$0E
        bcc     @done
        lda     #$0E
@done:  rts

; If the tile is part of a building, moves the cursor to the building's corner
SnapToBuildingCorner:
        jsr     GetMapTile
        sta     sim_cursor_tile
        ldy     #$00
        sty     cursor_snapped
        and     #$F0
        cmp     #$80
        bne     @done
        ldx     #$00
        jsr     SaveCursor
        lda     sim_cursor_tile
        and     #$0F
        tay
        ldx     BuildingCornerDX,y
        beq     @dx_done
@left_loop:  dec     map_x
        dex
        bne     @left_loop
@dx_done:  ldx     BuildingCornerDY,y
        beq     @dy_done
@up_loop:  dec     map_y
        dex
        bne     @up_loop
@dy_done:  jsr     GetMapTile
        sta     sim_cursor_tile
        inc     cursor_snapped
        ldx     #$00
        jsr     RestoreCursor
@done:  rts

; By the low nibble of a $80-$8F building tile: tiles SnapToBuildingCorner moves left to reach the building's corner
BuildingCornerDX:
        .byte   $00,$01,$01,$00,$01,$02,$02,$02
        .byte   $00,$01,$02,$03,$03,$03,$03
; By the low nibble of a $80-$8F building tile: tiles SnapToBuildingCorner moves up to reach the building's corner
BuildingCornerDY:
        .byte   $01,$01,$00,$02,$02,$02,$01,$00
        .byte   $03,$03,$03,$03,$02,$01,$00
; A = tile at ($06A1, $06A2)
GetMapTile:
        lda     map_y
        pha
        lda     #$4C
        pha
        jsr     Multiply8x8
        pla
        clc
        adc     #$00
        sta     map_row_ptr
        pla
        adc     #$60
        sta     map_row_ptr+1
        ldy     map_x
        lda     (map_row_ptr),y
        rts

; Writes A to the tile at ($06A1, $06A2)
SetMapTile:
        pha
        lda     map_y
        pha
        lda     #$4C
        pha
        jsr     Multiply8x8
        pla
        clc
        adc     #$00
        sta     map_row_ptr
        pla
        adc     #$60
        sta     map_row_ptr+1
        ldy     map_x
        jsr     WramWriteEnable
        pla
        sta     (map_row_ptr),y
        jmp     WramWriteDisable

; X = direction; carry set if the edge of the map stops it
StepCursor:
        cpx     #$00
        beq     CursorDown
        cpx     #$01
        beq     CursorLeft
        cpx     #$02
        beq     CursorUp
        cpx     #$03
        beq     CursorRight
        clc
        rts

; Same, with directions reversed
StepCursorOpposite:
        cpx     #$00
        beq     CursorUp
        cpx     #$01
        beq     CursorRight
        cpx     #$02
        beq     CursorDown
        cpx     #$03
        beq     CursorLeft
        clc
        rts

; StepCursor direction 2: map_y - 1, carry clear; carry set at the top edge
CursorUp:
        lda     map_y
        beq     CursorBlocked
        dec     map_y
        clc
        rts

; StepCursor direction 3: map_x + 1, carry clear; carry set at the right edge (75)
CursorRight:
        lda     map_x
        cmp     #$4B
        beq     CursorBlocked
        inc     map_x
        clc
        rts

; StepCursor direction 0: map_y + 1, carry clear; carry set at the bottom edge (75)
CursorDown:
        lda     map_y
        cmp     #$4B
        beq     CursorBlocked
        inc     map_y
        clc
        rts

; StepCursor direction 1: map_x - 1, carry clear; carry set at the left edge
CursorLeft:
        lda     map_x
        beq     CursorBlocked
        dec     map_x
        clc
        rts

; Shared exit of CursorUp/Right/Down/Left: carry set, the map edge stopped the move
CursorBlocked:
        sec
        rts

; X = slot
SaveCursor:
        lda     map_y
        sta     saved_cursor_y,x
        lda     map_x
        sta     saved_cursor_x,x
        rts

; X = slot
RestoreCursor:
        lda     saved_cursor_y,x
        sta     map_y
        lda     saved_cursor_x,x
        sta     map_x
        rts

; Zeroes the counters filled in by a map scan
ClearScanTotals:
        ldx     #$00
        txa
@clear_counts:  sta     rci_zone_total,x
        inx
        cpx     #$2C
        bne     @clear_counts
        sta     res_pop
        sta     res_pop+1
        sta     com_pop
        sta     com_pop+1
        sta     ind_pop
        sta     ind_pop+1
        lda     loan_flags
        and     #$C0
        sta     loan_flags
        jsr     WramWriteEnable
        ldy     #$00
        tya
@clear_maps:  sta     fire_map,y
        sta     police_map,y
        iny
        cpy     #$32
        bne     @clear_maps
        jmp     WramWriteDisable

; Moves every value of the 19x19 map $82D4 one step towards 8. The rate-of-growth map
DecayGrowthMap:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        jsr     ReadGrowthMap
        cmp     #$08
        beq     @next
        bcs     @above_8
        clc
        adc     #$01
        bne     @store
@above_8:  sec
        sbc     #$01
@store:  jsr     WriteGrowthMap
@next:  lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @row_loop
        rts

; 38x38 map $7962: values under 3 become 0, under 10 lose 3, others lose 4
DecayTrafficMap:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        jsr     ReadTrafficMap
        cmp     #$03
        bcs     @at_least_3
        lda     #$00
        beq     @store
@at_least_3:  cmp     #$0A
        bcs     @at_least_10
        sec
        sbc     #$03
        jmp     @store

@at_least_10:  sec
        sbc     #$04
@store:  jsr     WriteTrafficMap
        lda     map_x
        clc
        adc     #$02
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$02
        cmp     #$4C
        bcc     @row_loop
        rts

; Clears the bits in A from $0103 and sets them in $0108
EndMapUpdate:  pha
        eor     #$FF
        and     sim_busy
        sta     sim_busy
        pla
        ora     sim_updated
        sta     sim_updated
        rts

; Sets the bits in A in $0103 (main thread waits while a bit it needs is set)
BeginMapUpdate:  ora     sim_busy
        sta     sim_busy
        rts

; Steps tiles $E7-$EA towards $B4 until none are left
AdvanceTileAnimation:
        lda     tile_anim_pending
        beq     @none_left
        jsr     WramWriteEnable
        ldy     #$60
        sty     sim_tmp+1
        ldy     #$00
        sty     sim_tmp
        sty     tile_anim_pending
@tile_loop:  lda     (sim_tmp),y
        sec
        sbc     #$E7
        bcc     @next_tile
        cmp     #$04
        bcs     @next_tile
        tax
        lda     TileAnimationNext,x
        sta     (sim_tmp),y
        sta     tile_anim_pending
@next_tile:  inc     sim_tmp
        bne     @check_end
        inc     sim_tmp+1
@check_end:  lda     sim_tmp
        cmp     #$90
        lda     sim_tmp+1
        sbc     #$76
        bne     @tile_loop
        jsr     YieldToMainThread
        jmp     AdvanceTileAnimation

@none_left:  jmp     WramWriteDisable

; Next tile for $E7, $E8, $E9, $EA in AdvanceTileAnimation; $EA becomes $B4
TileAnimationNext:
        .byte   $E8,$E9,$EA,$B4
; A = (map $8000 - map $816A, at least 0) x 7 - 52 at the cursor; added to residential demand
LandMinusPollution:  jsr     ReadPollutionMap
        sta     sim_tmp+1
        jsr     ReadLandValueMap
        sec
        sbc     sim_tmp+1
        bcs     @no_underflow
        lda     #$00
@no_underflow:  pha
        lda     #$07
        pha
        jsr     Multiply8x8
        pla
        tax
        pla
        txa
        sec
        sbc     #$34
        rts

; Not referenced anywhere in the ROM
UnusedBlockDistance:
        jmp     BlockDistance

; A = 0; stands in for LandMinusPollution in the industrial update
ReturnZero:  lda     #$00
        rts

; Upgrades the residential tile (or joins two $14 zones into $15/$16 or $17/$18) and adds 1 to the growth map
GrowResZone:  jsr     ReadPollutionMap
        cmp     #$08
        bcs     @done
        jsr     GetMapTile
        cmp     #$05
        bcs     @tile_5_up
        lda     zone_level
        cmp     #$09
        bcs     @houses_full
        ldy     sim_cursor_tile
        iny
        tya
        jmp     SetMapTile

@houses_full:  jsr     ReadPopDensityMap
        cmp     #$04
        bcc     @done
        lda     #$00
        jsr     SetResTile
        lda     #$01
        jmp     AddToGrowthMap

@tile_5_up:  cmp     #$15
        bcs     @cannot_grow
        cmp     #$14
        bne     @upgrade_level
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        jsr     GetMapTile
        cmp     #$14
        bne     @try_join_right
        lda     #$16
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$15
        jsr     SetMapTile
@done:  rts

@try_join_right:  lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        jsr     GetMapTile
        cmp     #$14
        bne     @no_join
        lda     #$18
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$17
        jmp     SetMapTile

@no_join:  lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

@upgrade_level:  lda     zone_level
        cmp     #$28
        bcs     @cannot_grow
        lda     zone_level
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$01
        jsr     SetResTile
        lda     #$01
        jmp     AddToGrowthMap

@cannot_grow:  rts

; Same for commercial tiles ($34 pairs become $35/$36 or $37/$38)
GrowComZone:  jsr     GetMapTile
        cmp     #$35
        bcs     @done
        cmp     #$34
        bne     @upgrade_level
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        jsr     GetMapTile
        cmp     #$34
        bne     @try_join_right
        lda     #$36
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$35
        jsr     SetMapTile
        rts

@try_join_right:  lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        jsr     GetMapTile
        cmp     #$34
        bne     @no_join
        lda     #$38
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$37
        jsr     SetMapTile
        rts

@no_join:  lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

@upgrade_level:  jsr     ReadLandValueMap
        lsr     a
        cmp     zone_level
        bcc     @done
        lda     zone_level
        cmp     #$05
        bcs     @done
        jsr     SetComTile
        lda     #$01
        jsr     AddToGrowthMap
@done:  rts

; Picks a random class 0-1 and upgrades the industrial tile, adding 1 to the growth map
GrowIndZone:  lda     #$02
        jsr     RandomBelow
        sta     land_class
        lda     zone_level
        cmp     #$04
        bcs     @done
        jsr     SetIndTile
        lda     #$01
        jsr     AddToGrowthMap
@done:  rts

; Splits a joined pair back into $14, or lowers the residential tile and subtracts 1 from the growth map
ShrinkResZone:  jsr     GetMapTile
        cmp     #$15
        bne     @not_15
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        rts

@not_15:  cmp     #$16
        bne     @not_16
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$14
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        rts

@not_16:  cmp     #$17
        bne     @not_17
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

@not_17:  cmp     #$18
        bne     @not_pair
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$14
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        rts

@not_pair:  ldx     land_class
        beq     @done
        lda     zone_level
        beq     @done
        cmp     #$18
        bcc     @to_houses
        sec
        sbc     #$18
        lsr     a
        lsr     a
        lsr     a
        jsr     SetResTile
        lda     #$FF
        jmp     AddToGrowthMap

@to_houses:  lsr     a
        lsr     a
        sec
        sbc     #$01
        jmp     SetMapTile

@done:  rts

; Same for commercial tiles; level 1 becomes the empty zone $20
ShrinkComZone:  jsr     GetMapTile
        cmp     #$35
        bne     @not_35
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        rts

@not_35:  cmp     #$36
        bne     @not_36
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$34
        jsr     SetMapTile
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        rts

@not_36:  cmp     #$37
        bne     @not_37
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

@not_37:  cmp     #$38
        bne     @not_pair
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$34
        jsr     SetMapTile
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        rts

@not_pair:  lda     zone_level
        sec
        sbc     #$02
        bcc     @lowest_level
        jsr     SetComTile
        lda     #$FF
        jmp     AddToGrowthMap

@lowest_level:  lda     zone_level
        cmp     #$01
        bne     @done
        lda     #$20
        jsr     SetMapTile
@done:  rts

; Same for industrial tiles; level 1 becomes the empty zone $40
ShrinkIndZone:  lda     #$02
        jsr     RandomBelow
        sta     land_class
        lda     zone_level
        sec
        sbc     #$02
        bcc     @lowest_level
        jsr     SetIndTile
        lda     #$FF
        jmp     AddToGrowthMap

@lowest_level:  lda     zone_level
        cmp     #$01
        bne     @done
        lda     #$40
        jsr     SetMapTile
@done:  rts

; Sets tile 5 + A + 4 x $06C3
SetResTile:  sta     sim_tmp
        lda     land_class
        asl     a
        asl     a
        adc     sim_tmp
        adc     #$05
        jmp     SetMapTile

; Sets tile $21 + A + 5 x $06C3
SetComTile:  sta     sim_tmp
        lda     land_class
        asl     a
        asl     a
        adc     land_class
        adc     sim_tmp
        adc     #$21
        jmp     SetMapTile

; Sets tile $41 + A + 4 x $06C3
SetIndTile:  sta     sim_tmp
        lda     land_class
        asl     a
        asl     a
        adc     sim_tmp
        adc     #$41
        jmp     SetMapTile

; Adds A (+1 or -1) to the 19x19 map $82D4 at the cursor
AddToGrowthMap:  sta     sim_tmp+1
        jsr     ReadGrowthMap
        clc
        adc     sim_tmp+1
        jmp     WriteGrowthMap

; $06C3 = 0-3 from (map $8000 - map $816A) at the cursor (limits 2, 5, 9)
GetLandClass:  jsr     ReadPollutionMap
        sta     sim_tmp+1
        jsr     ReadLandValueMap
        sec
        sbc     sim_tmp+1
        ldx     #$00
        cmp     #$02
        bcc     @store
        inx
        cmp     #$05
        bcc     @store
        inx
        cmp     #$09
        bcc     @store
        inx
@store:  stx     land_class
        rts

; Reads the 19x19 map picked by $06C4 (0 pollution, 1 growth, 2 population density, 3 crime, 4 land value, 5 scratch)
ReadMap19Selected:  ldy     map_select
        beq     ReadPollutionMap
        dey
        beq     ReadGrowthMap
        dey
        beq     ReadPopDensityMap
        dey
        beq     ReadCrimeMap
        dey
        beq     ReadLandValueMap
        bne     ReadScratch19
; A = the cursor's value in pollution_map ($816A, 19x19 nibbles), via ReadMap19
ReadPollutionMap:
        ldx     #<pollution_map
        ldy     #>pollution_map
        bne     ReadMap19
; A = the cursor's value in growth_map ($82D4, 19x19 nibbles), via ReadMap19
ReadGrowthMap:
        ldx     #<growth_map
        ldy     #>growth_map
        bne     ReadMap19
; A = the cursor's value in pop_density_map ($821F, 19x19 nibbles), via ReadMap19
ReadPopDensityMap:
        ldx     #<pop_density_map
        ldy     #>pop_density_map
        bne     ReadMap19
; A = the cursor's value in crime_map ($80B5, 19x19 nibbles), via ReadMap19
ReadCrimeMap:
        ldx     #<crime_map
        ldy     #>crime_map
        bne     ReadMap19
; A = the cursor's value in land_value_map ($8000, 19x19 nibbles), via ReadMap19
ReadLandValueMap:
        ldx     #<land_value_map
        ldy     #>land_value_map
        bne     ReadMap19
; A = the cursor's value in scratch_map read as a 19x19 nibble map (falls into ReadMap19)
ReadScratch19:
        ldx     #<scratch_map
        ldy     #>scratch_map
; X/Y = base of a 19x19 nibble map; reads the value for the cursor
ReadMap19:
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$13
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        jmp     ReadMapNibble

; 38x38 nibble map
ReadTrafficMap:
        ldx     #<traffic_map
        ldy     #>traffic_map
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$26
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        jmp     ReadMapNibble

; 10x10 nibble map chosen by $06C4
ReadMap10:
        ldy     map_select
        beq     ReadPoliceMap
        dey
        beq     ReadFireMap
; A = the cursor's value in scratch_map read as a 10x10 nibble map, via ReadMap10XY
ReadScratch10:  ldx     #<scratch_map
        ldy     #>scratch_map
        bne     ReadMap10XY
; A = the cursor's value in police_map ($8389, 10x10 nibbles), via ReadMap10XY
ReadPoliceMap:  ldx     #<police_map
        ldy     #>police_map
        bne     ReadMap10XY
; A = the cursor's value in fire_map ($83BB, 10x10 nibbles; falls into ReadMap10XY)
ReadFireMap:  ldx     #<fire_map
        ldy     #>fire_map
; X/Y = base of a 10x10 nibble map; reads the value for the cursor (the 10x10 twin of ReadMap19)
ReadMap10XY:  tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        lsr     a
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$0A
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        lsr     a
; Shared tail of the map reads: A = column, MMC5 product = row x width, map base on the stack; even index = high nibble, odd = low
ReadMapNibble:
        clc
        adc     MMC5_MUL_A
        sta     nibble_ptr
        lda     MMC5_MUL_B
        adc     #$00
        sta     nibble_ptr+1
        lsr     nibble_ptr+1
        ror     nibble_ptr
        ror     sim_tmp
        pla
        clc
        adc     nibble_ptr
        sta     nibble_ptr
        pla
        adc     nibble_ptr+1
        sta     nibble_ptr+1
        ldy     #$00
        lda     (nibble_ptr),y
        bit     sim_tmp
        bmi     @low_nibble
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        rts

@low_nibble:  and     #$0F
        rts

; $06D3 = 8 x (TileFlags bit 2 tiles in block $06C1,$06C2) + 2 x (those in the 4 neighbouring blocks)
CountFlag4AroundBlock:  lda     #$00
        sta     menu_row
        jsr     CountFlag4InBlock
        asl     menu_row
        asl     menu_row
        dec     block_y
        bmi     @no_up
        jsr     CountFlag4InBlock
@no_up:  inc     block_y
        inc     block_y
        lda     block_y
        cmp     #$13
        bcs     @no_down
        jsr     CountFlag4InBlock
@no_down:  dec     block_y
        dec     block_x
        bmi     @no_left
        jsr     CountFlag4InBlock
@no_left:  inc     block_x
        inc     block_x
        lda     block_x
        cmp     #$13
        bcs     @no_right
        jsr     CountFlag4InBlock
@no_right:  dec     block_x
        asl     menu_row
        rts

; Adds the block's TileFlags bit 2 tiles to $06D3
CountFlag4InBlock:  lda     block_y
        asl     a
        asl     a
        sta     map_y
@row_loop:  lda     block_x
        asl     a
        asl     a
        sta     map_x
@tile_loop:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$04
        beq     @next_tile
        inc     menu_row
@next_tile:  inc     map_x
        lda     map_x
        and     #$03
        bne     @tile_loop
        inc     map_y
        lda     map_y
        and     #$03
        bne     @row_loop
        rts

; Writes A (max 15) to the 19x19 map picked by $06C4, like ReadMap19Selected
WriteMap19Selected:  ldy     map_select
        beq     WritePollutionMap
        dey
        beq     WriteGrowthMap
        dey
        beq     WritePopDensityMap
        dey
        beq     WriteCrimeMap
        dey
        beq     WriteLandValueMap
        bne     WriteScratch19
; Writes A (max 15) for the cursor to pollution_map ($816A, 19x19), via WriteMap19
WritePollutionMap:  ldx     #<pollution_map
        ldy     #>pollution_map
        bne     WriteMap19
; Writes A (max 15) for the cursor to growth_map ($82D4, 19x19), via WriteMap19
WriteGrowthMap:  ldx     #<growth_map
        ldy     #>growth_map
        bne     WriteMap19
; Not in the candidate list (reached only by a branch), named to match the others
WritePopDensityMap:  ldx     #<pop_density_map
        ldy     #>pop_density_map
        bne     WriteMap19
; Writes A (max 15) for the cursor to crime_map ($80B5, 19x19), via WriteMap19
WriteCrimeMap:  ldx     #<crime_map
        ldy     #>crime_map
        bne     WriteMap19
; Writes A (max 15) for the cursor to land_value_map ($8000, 19x19), via WriteMap19
WriteLandValueMap:  ldx     #<land_value_map
        ldy     #>land_value_map
        bne     WriteMap19
; Writes A (max 15) for the cursor to scratch_map as a 19x19 map (falls into WriteMap19)
WriteScratch19:  ldx     #<scratch_map
        ldy     #>scratch_map
; X/Y = base of a 19x19 nibble map; writes A (max 15) for the cursor
WriteMap19:  cmp     #$10
        bcc     @clamped
        lda     #$0F
@clamped:  sta     nibble_value
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$13
        sta     mul_b_shadow
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        jmp     WriteMapNibble

; Writes A (max 15) to the 38x38 map at the cursor
WriteTrafficMap:  ldx     #<traffic_map
        ldy     #>traffic_map
        cmp     #$10
        bcc     @clamped
        lda     #$0F
@clamped:  sta     nibble_value
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$26
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        jmp     WriteMapNibble

; Writes A (max 15) to the 10x10 map picked by $06C4, like ReadMap10
WriteMap10:  ldy     map_select
        beq     WritePoliceMap
        dey
        beq     WriteFireMap
; Writes A (max 15) for the cursor to scratch_map as a 10x10 map, via WriteMap10XY
WriteScratch10:  ldx     #<scratch_map
        ldy     #>scratch_map
        bne     WriteMap10XY
; Writes A (max 15) for the cursor to police_map ($8389, 10x10), via WriteMap10XY
WritePoliceMap:  ldx     #<police_map
        ldy     #>police_map
        bne     WriteMap10XY
; Writes A (max 15) for the cursor to fire_map ($83BB, 10x10; falls into WriteMap10XY)
WriteFireMap:  ldx     #<fire_map
        ldy     #>fire_map
; X/Y = base of a 10x10 nibble map; writes A (max 15) for the cursor
WriteMap10XY:  cmp     #$10
        bcc     @clamped
        lda     #$0F
@clamped:  sta     nibble_value
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        lsr     a
        sta     mul_b_shadow
        sta     MMC5_MUL_B
        lda     #$0A
        sta     mul_a_shadow
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        lsr     a
; Shared tail: stores $E5 in the high or low half of the map byte for the cursor
WriteMapNibble:  clc
        adc     MMC5_MUL_A
        sta     nibble_ptr
        lda     MMC5_MUL_B
        adc     #$00
        sta     nibble_ptr+1
        lsr     nibble_ptr+1
        ror     nibble_ptr
        ror     sim_tmp
        pla
        clc
        adc     nibble_ptr
        sta     nibble_ptr
        pla
        adc     nibble_ptr+1
        sta     nibble_ptr+1
        ldy     #$00
        lda     #$F0
        bit     sim_tmp
        bmi     @low_nibble
        asl     nibble_value
        asl     nibble_value
        asl     nibble_value
        asl     nibble_value
        lsr     a
        lsr     a
        lsr     a
        lsr     a
@low_nibble:  and     (nibble_ptr),y
        ora     nibble_value
        jsr     WramWriteEnable
        sta     (nibble_ptr),y
        jmp     WramWriteDisable

; |dx|/8 + |dy|/8 between ($06BF,$06C0) and the cursor, at most 15; only reached from UnusedBlockDistance
BlockDistance:
        lda     city_centre_x
        sec
        sbc     map_x
        bcs     @have_dx
        eor     #$FF
        clc
        adc     #$01
@have_dx:  lsr     a
        lsr     a
        lsr     a
        sta     sim_tmp
        lda     city_centre_y
        sec
        sbc     map_y
        bcs     @have_dy
        eor     #$FF
        clc
        adc     #$01
@have_dy:  lsr     a
        lsr     a
        lsr     a
        clc
        adc     sim_tmp
        cmp     #$0F
        bcc     @done
        lda     #$0F
@done:  rts

; Cursor = 4 x ($06C1, $06C2)
BlockToCursor:  lda     block_x
        asl     a
        asl     a
        sta     map_x
        lda     block_y
        asl     a
        asl     a
        sta     map_y
        rts

; X/Y = map position: if the 38x38 map there is 10 or more, asks for advisor message $18 and sfx2 $02. Called every 256 frames with mover 0's (the helicopter's) position; message $18 is "HEAVY TRAFFIC REPORTED"
CheckTrafficAt:  lda     map_x
        pha
        lda     map_y
        pha
        lda     nibble_ptr
        pha
        lda     nibble_ptr+1
        pha
        lda     sim_tmp
        pha
        lda     mul_b_shadow
        pha
        lda     mul_a_shadow
        pha
        stx     map_x
        sty     map_y
        jsr     ReadTrafficMap
        cmp     #$0A
        bcc     @restore
        lda     #$18
        sta     ticker_message
        ldy     #$00
        sty     ticker_count
        dey
        sty     ticker_active
        lda     #$02
        sta     sfx2_request
@restore:  pla
        sta     mul_a_shadow
        pla
        sta     mul_b_shadow
        pla
        sta     sim_tmp
        pla
        sta     nibble_ptr+1
        pla
        sta     nibble_ptr
        pla
        sta     map_y
        pla
        sta     map_x
        rts

; Far-called by SpreadPower: carry clear if the neighbour in direction $06D1 can take power; cursor kept
CanPowerNeighbour:  lda     map_x
        pha
        lda     map_y
        pha
        ldx     menu_cursor_shown
        jsr     StepCursorOpposite
        bcs     @cannot
        jsr     TileTakesPower
        bcs     @cannot
        pla
        sta     map_y
        pla
        sta     map_x
        clc
        rts

@cannot:  pla
        sta     map_y
        pla
        sta     map_x
        sec
        rts

; Carry clear if the cursor tile conducts (TileFlags bit 7), isn't $60/$61 and isn't powered yet
TileTakesPower:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        bpl     @no
        tya
        cmp     #$60
        beq     @no
        cmp     #$61
        beq     @no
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
        lda     BitMasksMsbFirst,x
        and     (sim_tmp),y
        bne     @no
        clc
        rts

@no:  sec
        rts

; $80 down to $01: TileTakesPower's bit for map_x and 7 in power_bitmap
BitMasksMsbFirst:
        .byte   $80,$40,$20,$10,$08,$04,$02,$01
; One byte per tile value: bit 7 conducts power; bits 5, 4, 3 send the tile to UpdateRoadTile, UpdateRailTile, UpdateZone; bit 2 to CountFlag4Tile
TileFlags:
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$00,$00,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$CA,$CA,$CA,$CA,$CA,$CA
        .byte   $CA,$00,$00,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $CA,$CA,$CA,$CA,$CA,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $CE,$CE,$CE,$CE,$CE,$CE,$CE,$CE
        .byte   $CE,$CE,$CE,$CE,$CE,$CE,$CE,$00
        .byte   $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0
        .byte   $C0,$C0,$C0,$C0,$C0,$C0,$C0,$00
        .byte   $02,$62,$62,$62,$62,$62,$62,$62
        .byte   $62,$62,$62,$62,$52,$52,$52,$52
        .byte   $52,$52,$52,$52,$52,$52,$52,$C2
        .byte   $C2,$C2,$C2,$C2,$C2,$C2,$C2,$C2
        .byte   $C2,$C2,$46,$06,$02,$00,$00,$52
        .byte   $52,$E2,$E2,$D2,$D2,$05,$06,$06
        .byte   $06,$06,$06,$06,$06,$06,$06,$06
        .byte   $06,$06,$06,$06,$06,$06,$46,$46
        .byte   $46,$46,$46,$46,$46,$46,$46,$46
        .byte   $46,$46,$46,$46,$46,$46,$46,$46
        .byte   $05,$05,$15,$15,$85,$85,$00,$00
        .byte   $00,$00,$00,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$05,$00,$05,$00
; Population value of residential tiles $00-$18
ResZonePop:  .byte   $00,$04,$06,$08,$0C,$10,$18,$20
        .byte   $28,$10,$18,$20,$28,$10,$18,$20
        .byte   $28,$10,$18,$20,$28,$28,$28,$28
        .byte   $28
; Value of commercial tiles $20-$38
ComZonePop:  .byte   $00,$01,$02,$03,$04,$05,$01,$02
        .byte   $03,$04,$05,$01,$02,$03,$04,$05
        .byte   $01,$02,$03,$04,$05,$05,$05,$05
        .byte   $05
; Value of industrial tiles $40-$48
IndZonePop:  .byte   $00,$01,$02,$03,$04,$01,$02,$03
        .byte   $04
; Runs RunScenarioDisaster, then the disaster for the lowest bit set in $33
HandleDisasters:  jsr     RunScenarioDisaster
        lda     disaster_request
        beq     @none
        lsr     a
        bcc     @not_fire
        jmp     DisasterFire

@not_fire:  lsr     a
        bcc     @not_flood
        jmp     DisasterFlood

@not_flood:  lsr     a
        bcc     @not_air_crash
        jmp     DisasterAirCrash

@not_air_crash:  lsr     a
        bcc     @not_tornado
        jmp     DisasterTornado

@not_tornado:  lsr     a
        bcc     @not_quake
        jmp     DisasterEarthquake

@not_quake:  jmp     DisasterMonster

@none:  rts

        .byte   $A0,$14,$D0,$02
; 40 random tiles: sets fire to those with TileFlags $48; event 6, banner $20 (Fire)
DisasterFire:  ldy     #$28
@try_loop:  tya
        pha
        lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$48
        cmp     #$48
        bne     @next_try
        jsr     IgniteTile
        jsr     SetEventPosition
@next_try:  pla
        tay
        dey
        bne     @try_loop
        lda     disaster_request
        and     #$FE
        sta     disaster_request
        ldy     #$06
        farcall_xy LogEvent, $00, $FA
        lda     #$20
        sta     banner_number
        lda     #$01
        sta     banner_request
        jmp     YieldToMainThread

; Finds a tile $BE-$CD next to a floodable tile and floods it; $06C9 = 30; event 7, banner $21 (Flood)
DisasterFlood:  lda     #$00
        sta     shared_tmp_a
        ldy     #$FA
@try_loop:  tya
        pha
        lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     GetMapTile
        cmp     #$BE
        bcc     @next_try
        cmp     #$CE
        bcs     @next_try
        ldy     #$03
@dir_loop:  tya
        pha
        lda     map_x
        pha
        clc
        adc     Dir4DX,y
        sta     map_x
        lda     map_y
        pha
        clc
        adc     Dir4DY,y
        sta     map_y
        jsr     CursorOffMap
        bcs     @next_dir
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$02
        beq     @next_dir
        jsr     FloodTile
        lda     disaster_request
        and     #$FD
        sta     disaster_request
        inc     shared_tmp_a
        lda     #$1E
        sta     flood_timer
@next_dir:  pla
        sta     map_y
        pla
        sta     map_x
        pla
        tay
        lda     shared_tmp_a
        bne     @next_try
        dey
        bpl     @dir_loop
@next_try:  pla
        tay
        lda     shared_tmp_a
        bne     @announce
        dey
        bne     @try_loop
@announce:  ldy     #$07
        farcall_xy LogEvent, $00, $FA
        lda     #$21
        sta     banner_number
        lda     #$01
        sta     banner_request
        jsr     YieldToMainThread
        jmp     SetEventPosition

; Up, right, down, left
Dir4DX:  .byte   $00,$01,$00,$FF
; Y steps for up, right, down, left (with Dir4DX)
Dir4DY:  .byte   $FF,$00,$01,$00
; Tries 100-255 random tiles: buildings explode ($E7) or, 1 in 4, burn; sets $0674 and waits for it to reach 0; event $0A, banner $0A
DisasterEarthquake:  jsr     NextRandom
        clc
        adc     #$64
        bcc     @store_count
        lda     #$FF
@store_count:  sta     shared_tmp_b
        sta     quake_timer
@try_loop:  lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     SnapToBuildingCorner
        tay
        lda     TileFlags,y
        and     #$08
        beq     @next_try
        lda     shared_tmp_b
        and     #$03
        beq     @burn
        lda     #$E7
        bne     @damage
@burn:  lda     #$E6
@damage:  jsr     DamageTile
@next_try:  dec     shared_tmp_b
        bne     @try_loop
@wait_quake:  jsr     YieldToMainThread
        lda     quake_timer
        bne     @wait_quake
        ldy     #$0A
        farcall_xy LogEvent, $00, $FA
        lda     #$0A
        sta     banner_number
        lda     #$01
        sta     banner_request
        lda     disaster_request
        and     #$EF
        sta     disaster_request
        jmp     SetEventPosition

; Sets $0638, which bank $05 turns into an air crash
DisasterAirCrash:  lda     #$01
        sta     air_crash_request
        lda     disaster_request
        and     #$FB
        sta     disaster_request
        rts

; Starts mover $013E bit 5 at a random spot; event 9, banner $23, sfx2 $30
DisasterTornado:  lda     movers_active
        and     #$30
        bne     @busy
        lda     movers_active
        ora     #$20
        sta     movers_active
        lda     #$4C
        sta     MMC5_CHR_BANK1
        sta     chr_bank_copy+1
        lda     #$4C
        jsr     RandomBelow
        sta     mover_pos+10
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     mover_pos+11
        sta     map_y
        lda     #$4C
        jsr     RandomBelow
        sta     mover_target+10
        lda     #$4C
        jsr     RandomBelow
        sta     mover_target+11
        lda     disaster_request
        and     #$F7
        sta     disaster_request
        ldy     #$09
        farcall_xy LogEvent, $00, $FA
        lda     #$23
        sta     banner_number
        lda     #$01
        sta     banner_request
        jsr     YieldToMainThread
        lda     #$30
        sta     sfx2_request
        jmp     SetEventPosition

@busy:  rts

; Picks a random start and edge target for mover $013E bit 4; then LaunchMonster
DisasterMonster:  lda     movers_active
        and     #$30
        bne     DisasterMonsterDone
        ldy     #$00
        lda     #$4C
        jsr     RandomBelow
        sta     mover_pos+8
        sta     map_x
        cmp     #$26
        bcs     @store_target_x
        ldy     #$4B
@store_target_x:  sty     mover_target+8
        ldy     #$00
        lda     #$4C
        jsr     RandomBelow
        sta     mover_pos+9
        sta     map_y
        cmp     #$26
        bcs     @store_target_y
        ldy     #$4B
@store_target_y:  sty     mover_target+8
        lda     #$97
        jsr     RandomBelow
        lsr     a
        bcs     @random_y
        sta     mover_target+8
        bcc     LaunchMonster
@random_y:  sta     mover_target+9
; Shared tail: sets $013E bit 4, CHR bank $35, event $0B, banner $09 (Monster attack)
LaunchMonster:  lda     movers_active
        ora     #$10
        sta     movers_active
        lda     #$35
        sta     MMC5_CHR_BANK1
        sta     chr_bank_copy+1
        lda     disaster_request
        and     #$DF
        sta     disaster_request
        lda     #$01
        sta     blast_tile_immune
        ldy     #$0B
        farcall_xy LogEvent, $00, $FA
        lda     #$09
        sta     banner_number
        lda     #$01
        sta     banner_request
        jsr     YieldToMainThread
        jmp     SetEventPosition

; RTS: DisasterMonster exits here when mover bit 4 or 5 is already running
DisasterMonsterDone:  rts

; X/Y = map position: 1 in 4 sets fire ($E6), else explosion ($E7); $06CA = 1 if DamageTile set carry. Keeps cursor and scratch
ExplodeTileAt:  lda     map_x
        pha
        lda     map_y
        pha
        lda     map_row_ptr
        pha
        lda     map_row_ptr+1
        pha
        lda     mul_saved_x
        pha
        lda     mul_b_shadow
        pha
        lda     mul_a_shadow
        pha
        lda     shared_tmp_a+1
        pha
        stx     map_x
        sty     map_y
        ldy     #$E7
        jsr     NextRandom
        cmp     #$40
        bcs     @damage
        ldy     #$E6
@damage:  tya
        jsr     DamageTile
        ldy     #$00
        bcc     @store_result
        iny
@store_result:  sty     blast_tile_immune
        pla
        sta     shared_tmp_a+1
        pla
        sta     mul_a_shadow
        pla
        sta     mul_b_shadow
        pla
        sta     mul_saved_x
        pla
        sta     map_row_ptr+1
        pla
        sta     map_row_ptr
        pla
        sta     map_y
        pla
        sta     map_x
        rts

; DamageTile with $B6
IrradiateTile:  lda     #$B6
        bne     DamageTile
; DamageTile with $E6
IgniteTile:  lda     #$E6
        bne     DamageTile
; DamageTile with $B5
FloodTile:  lda     #$B5
; A = new tile: puts it on the cursor tile, or on a whole building (sfx2 $04, SetEventPosition); skips tiles with TileFlags bit 0
DamageTile:  sta     shared_tmp_a+1
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$01
        bne     @immune
        lda     TileFlags,y
        and     #$40
        beq     @no_change
        lda     shared_tmp_a+1
        cmp     #$B5
        beq     @damage
        cpy     #$90
        bne     @damage
@no_change:  clc
        rts

@immune:  sec
        rts

@damage:  tya
        and     #$F0
        cmp     #$80
        bne     @at_corner
        tya
        and     #$0F
        tay
        lda     map_x
        sec
        sbc     BuildingCornerDX,y
        sta     map_x
        lda     map_y
        sec
        sbc     BuildingCornerDY,y
        sta     map_y
@at_corner:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$08
        beq     @single_tile
        cpy     #$64
        bne     @not_4x4
        ldx     #$0E
        bne     @fill_loop
@not_4x4:  cpy     #$60
        bcc     @size_2x2
        cpy     #$80
        bcs     @size_2x2
        ldx     #$07
        bne     @fill_loop
@size_2x2:  ldx     #$02
@fill_loop:  txa
        pha
        lda     map_x
        pha
        clc
        adc     BuildingCornerDX,x
        sta     map_x
        lda     map_y
        pha
        clc
        adc     BuildingCornerDY,x
        sta     map_y
        lda     shared_tmp_a+1
        jsr     SetMapTile
        pla
        sta     map_y
        pla
        sta     map_x
        pla
        tax
        dex
        bpl     @fill_loop
        lda     #$04
        sta     sfx2_request
        jsr     SetEventPosition
        lda     shared_tmp_a+1
        jsr     SetMapTile
        clc
        rts

@single_tile:  lda     shared_tmp_a+1
        cpy     #$E0
        bcc     @set_tile
        cpy     #$E6
        bcs     @set_tile
        lda     #$BD
@set_tile:  jsr     SetMapTile
        sec
        rts

; Finds the first $61 tile, sets it on fire and puts $B6 on 80 random tiles within 15; event $0C
DisasterMeltdown:  lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        jsr     SnapToBuildingCorner
        lda     sim_cursor_tile
        cmp     #$61
        bne     @next_tile
        jmp     @found_plant

@next_tile:  inc     map_x
        lda     map_x
        cmp     #$4C
        bne     @col_loop
        inc     map_y
        lda     map_y
        cmp     #$4C
        bne     @row_loop
        rts

@found_plant:  jsr     IgniteTile
        ldx     #$00
@fallout_loop:  txa
        pha
        lda     map_x
        pha
        lda     map_y
        pha
        lda     #$1F
        jsr     RandomBelow
        clc
        adc     map_x
        sbc     #$0F
        cmp     #$4B
        bcs     @next_fallout
        sta     map_x
        lda     #$1F
        jsr     RandomBelow
        clc
        adc     map_y
        sbc     #$0F
        cmp     #$4B
        bcs     @next_fallout
        sta     map_y
        jsr     IrradiateTile
@next_fallout:  pla
        sta     map_y
        pla
        sta     map_x
        pla
        tax
        inx
        cpx     #$50
        bne     @fallout_loop
        ldy     #$0C
        farcall_xy LogEvent, $00, $FA
; Stores the cursor in $0636/$0637 and sets $0634
SetEventPosition:  lda     map_x
        sta     event_x
        lda     map_y
        sta     event_y
        lda     #$01
        sta     event_pending
        rts

; Scenario games: counts $059F down, then starts the scenario's disaster (0 quake, 3 monster, 4 meltdown; 5 floods every 16)
RunScenarioDisaster:  lda     start_type
        cmp     #$02
        bne     @done
        lda     scenario_timer
        beq     @done
        dec     scenario_timer
        ldx     scenario
        cpx     #$05
        bne     @not_flood_scenario
        lda     scenario_timer
        and     #$0F
        bne     @done
        jmp     DisasterFlood

@not_flood_scenario:  lda     scenario_timer
        bne     @done
        cpx     #$00
        bne     @not_quake
        jmp     DisasterEarthquake

@not_quake:  dex
        dex
        dex
        bne     @not_monster
@wait_mover_free:  lda     movers_active
        and     #$30
        bne     @wait_mover_free
        lda     #$1A
        jsr     RandomBelow
        adc     #$2D
        sta     mover_pos+8
        sta     map_x
        lda     #$1A
        jsr     RandomBelow
        sta     mover_pos+9
        sta     map_y
        lda     #$00
        sta     mover_target+8
        lda     #$4B
        sta     mover_target+9
        lda     #$97
        jsr     RandomBelow
        lsr     a
        bcs     @random_y
        sta     mover_target+8
        bcc     @launch
@random_y:  sta     mover_target+9
@launch:  jmp     LaunchMonster

@not_monster:  dex
        bne     @done
        jmp     DisasterMeltdown

@done:  rts

; Far-called by SurveyProblems: averages the 38x38 map where $8000 is nonzero, x 614, into $0656/$0657
MeasureTraffic:  ldy     #$00
        sty     shared_tmp_a
        sty     shared_tmp_a+1
        sty     sim_tmp+4
        iny
        sty     sim_tmp+5
        lda     #$00
@row_loop:  sta     map_y
        lda     #$00
@col_loop:  sta     map_x
        jsr     ReadLandValueMap
        cmp     #$00
        beq     @next
        jsr     ReadTrafficMap
        clc
        adc     shared_tmp_a
        sta     shared_tmp_a
        bcc     @no_sum_carry
        inc     shared_tmp_a+1
@no_sum_carry:  inc     sim_tmp+4
        bne     @next
        inc     sim_tmp+5
@next:  lda     map_x
        clc
        adc     #$02
        cmp     #$4C
        bcc     @col_loop
        lda     map_y
        clc
        adc     #$02
        cmp     #$4C
        bcc     @row_loop
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     shared_tmp_a+1
        sta     sim_tmp+2
        jsr     Divide16
        lda     #$02
        pha
        lda     #$66
        pha
        lda     sim_tmp+1
        pha
        lda     sim_tmp
        pha
        jsr     Multiply16x16
        pla
        pla
        sta     traffic_level
        pla
        sta     traffic_level+1
        pla
        rts

        .byte   $00,$00,$A0,$28
