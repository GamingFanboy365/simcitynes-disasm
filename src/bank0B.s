; PRG bank $0B (8 KiB).
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export SimThreadStart, SimLoop, SpeedSkipMask, SpeedPhaseMask, SpeedPhaseA
.export SpeedPhaseB, SpeedPhaseC, YieldToMainThread, ScanWholeMap
.export SimulateTile, CountFlag4Tile, UpdateFireTile, CodeReadAsBitMasks
.export UpdateFloodTile, UpdateRadiationTile, UpdateRoadTile
.export DecayTransportTile, UpdateRailTile, UpdateZone, UpdateTile19
.export UpdateTile1A, UpdateResZone, PlaceTile19Or1A, UpdateComZone
.export CheckComPair, CheckResPair, ZonePairDX, ZonePairDY, ComPairTile
.export ResPairTile, UpdateIndZone, UpdateSpecialZone, AddPoliceCover
.export AddFireCover, IncZoneCount, IncZoneStateCount, AddZonePop
.export GetPowerBit, TryTrip, RandomDrive, DriveOneStep, PeekNeighbour
.export PushTripStep, PopTripStep, CheckTripDestination, AddTrafficOnRoute
.export CursorOffMap, ZoneTouchesTransport, ZoneEdgeDX, ZoneEdgeDY
.export UpdateLandValue, ScanBlockPollution, UpdateDensityMap
.export ZoneDensityValue, BlurCoverageMaps, UpdateCrimeMap
.export BlurScratchToMap19, SumScratchNeighbours, AddScratchToE7
.export BlurIntoScratch19, SumScratchNeighbours2, AddScratchToE7b
.export BlurScratchToMap10, SumScratch10Neighbours, AddScratch10ToE7
.export SpreadMap10ToScratch, SumMap10Neighbours, AddMap10ToE7
.export ClearScratchMap, TilePollution, BlockDistToCentre
.export SnapToBuildingCorner, BuildingCornerDX, BuildingCornerDY, GetMapTile
.export SetMapTile, StepCursor, StepCursorOpposite, CursorUp, CursorRight
.export CursorDown, CursorLeft, CursorBlocked, SaveCursor, RestoreCursor
.export ClearScanTotals, DecayGrowthMap, DecayTrafficMap, EndMapUpdate
.export BeginMapUpdate, AdvanceTileAnimation, TileAnimationNext
.export LandMinusPollution, UnusedBlockDistance, ReturnZero, GrowResZone
.export GrowComZone, GrowIndZone, ShrinkResZone, ShrinkComZone
.export ShrinkIndZone, SetResTile, SetComTile, SetIndTile, AddToGrowthMap
.export GetLandClass, ReadMap19Selected, ReadMap19_816A, ReadMap19_82D4
.export ReadMap19_821F, ReadMap19_80B5, ReadMap19_8000, ReadMap19_83ED
.export ReadMap19, ReadMap38_7962, ReadMap10, ReadMap10_83ED, ReadMap10_8389
.export ReadMap10_83BB, ReadMapNibble, CountFlag4AroundBlock
.export CountFlag4InBlock, WriteMap19Selected, WriteMap19_816A
.export WriteMap19_82D4, WriteMap19_821F, WriteMap19_80B5, WriteMap19_8000
.export WriteMap19_83ED, WriteMap38_7962, WriteMap10, WriteMap10_83ED
.export WriteMap10_8389, WriteMap10_83BB, WriteMapNibble, BlockDistance
.export BlockToCursor, CheckTrafficAt, CanPowerNeighbour, TileTakesPower
.export BitMasksMsbFirst, TileFlags, ResZonePop, ComZonePop, IndZonePop
.export HandleDisasters, DisasterFire, DisasterFlood, Dir4DX, Dir4DY
.export DisasterEarthquake, DisasterAirCrash, DisasterTornado
.export DisasterMonster, LaunchMonster, ExplodeTileAt, IrradiateTile
.export IgniteTile, FloodTile, DamageTile, DisasterMeltdown
.export SetEventPosition, RunScenarioDisaster, MeasureTraffic

.segment "BANK0B"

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
        bcc     @LA047
        farcall_xy UpdateDemand, $00, $FA
@LA047:  jsr     AdvanceTileAnimation
        lda     frame_counter
        sta     rng_state
        lda     tax_rate_total
        clc
        adc     tax_rate
        sta     tax_rate_total
        bcc     @LA05D
        inc     tax_rate_total+1
@LA05D:  lda     #$00
        sta     $06C5
        sta     $06C6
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
        bne     @LA0E1
        lda     #$03
        sta     sim_updated+1
        inc     sim_month
        lda     sim_month
        cmp     #$0C
        bne     @LA0DB
        lda     #$00
        sta     sim_month
        lda     sim_year+1
        cmp     #$27
        bne     @LA0A9
        lda     sim_year
        cmp     #$0F
        beq     @LA0B1
@LA0A9:  inc     sim_year
        bne     @LA0B1
        inc     sim_year+1
@LA0B1:  farcall_xy ShiftHistory10, $00, $FA
        farcall_xy YearlyBudget, $00, $FA
        farcall_xy EvaluateCity, $00, $FA
        jsr     AdvanceTileAnimation
        farcall_xy YearLastDigit, $00, $FA
        lda     sim_tmp
        bne     @LA0DB
        farcall_xy ShiftHistory100, $00, $FA
@LA0DB:  jsr     DecayGrowthMap
        jsr     AdvanceTileAnimation
@LA0E1:  jsr     DecayTrafficMap
        jsr     AdvanceTileAnimation
        farcall_xy CheckMessages, $00, $FA
@LA0EE:  ldy     game_speed
        cpy     #$03
        bne     @LA0FB
        jsr     YieldToMainThread
        jmp     @LA0EE

@LA0FB:  lda     SpeedSkipMask,y
        and     sim_pass
        bne     @LA117
        lda     #$02
        jsr     BeginMapUpdate
        farcall_xy SpreadPower, $00, $FA
        lda     #$02
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@LA117:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseA,y
        bne     @LA135
        lda     #$A0
        jsr     BeginMapUpdate
        jsr     UpdateLandValue
        lda     #$A0
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@LA135:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseB,y
        bne     @LA153
        lda     #$40
        jsr     BeginMapUpdate
        jsr     UpdateCrimeMap
        lda     #$40
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@LA153:  ldy     game_speed
        lda     SpeedPhaseMask,y
        and     sim_pass
        cmp     SpeedPhaseC,y
        bne     @LA171
        lda     #$04
        jsr     BeginMapUpdate
        jsr     UpdateDensityMap
        lda     #$04
        jsr     EndMapUpdate
        jsr     AdvanceTileAnimation
@LA171:  jsr     HandleDisasters
        jsr     AdvanceTileAnimation
        jmp     SimLoop

; Indexed by game speed ($060B)
SpeedSkipMask:
        .byte   $03,$00,$00,$00
SpeedPhaseMask:
        .byte   $0F,$07,$03,$00
SpeedPhaseA:
        .byte   $00,$00,$00,$00
SpeedPhaseB:
        .byte   $04,$02,$01,$00
SpeedPhaseC:
        .byte   $08,$04,$02,$00
; Sets $0101/$0106, then waits until the main thread clears $0101
YieldToMainThread:
        lda     #$FF
        sta     sim_handshake
        lda     #$01
        sta     main_thread_busy
@LA198:  lda     sim_handshake
        bne     @LA198
        rts

; Visits all 76x76 map tiles
ScanWholeMap:
        ldy     #$00
@LA1A0:  ldx     #$00
@LA1A2:  txa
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
        bne     @LA1A2
        iny
        cpy     #$4C
        bne     @LA1A0
        ldy     airport_count
        beq     @LA228
        lda     movers_active
        sta     sim_tmp
        lsr     sim_tmp
        bcs     @LA1F2
        ora     #$01
        sta     movers_active
        ldy     tile64_pos
        iny
        iny
        sty     mover_pos
        iny
        sty     mover_target
        ldy     tile64_pos+1
        iny
        iny
        sty     mover_pos+1
        iny
        sty     mover_target+1
        lda     #$03
        sta     $0564
        bne     @LA230
@LA1F2:  lsr     sim_tmp
        bcs     @LA230
        ldy     airport_count
        beq     @LA228
        ora     #$02
        sta     movers_active
        lda     #$84
        sta     $0146
        lda     #$20
        sta     $0147
        lda     tile64_pos
        sta     mover_target+2
        clc
        adc     #$03
        sta     mover_pos+2
        ldy     tile64_pos+1
        sty     mover_pos+3
        iny
        iny
        sty     mover_target+3
        lda     #$06
        sta     $0565
        bne     @LA230
@LA228:  lda     movers_active
        and     #$FC
        sta     movers_active
@LA230:  lda     loan_flags
        bpl     @LA23D
        and     #$01
        bne     @LA24F
        lda     #$00
        beq     @LA24C
@LA23D:  and     #$01
        beq     @LA24F
        lda     #$1F
        sta     banner_number
        lda     #$01
        sta     banner_request
        lda     #$80
@LA24C:  sta     loan_flags
@LA24F:  lda     res_zones
        clc
        adc     com_zones
        sta     sim_tmp
        lda     res_zones+1
        adc     com_zones+1
        sta     sim_tmp+1
        lda     sim_tmp
        clc
        adc     ind_zones
        sta     $0675
        lda     sim_tmp+1
        clc
        adc     ind_zones+1
        sta     $0676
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
        lda     $0690
        clc
        adc     $0692
        sta     $0696
        lda     $0691
        adc     $0693
        sta     $0697
        lda     $0696
        clc
        adc     $0694
        sta     $0696
        lda     $0697
        adc     $0695
        sta     $0697
        rts

; Handles the tile in $06A3 (set by SnapToBuildingCorner): counts it and runs its update (fire, flood, radiation, road, rail, zone)
SimulateTile:  ldy     sim_cursor_tile
        cpy     #$EB
        bne     @LA2EA
        nop
@LA2EA:  cpy     #$90
        bcc     @LA2FB
        lda     TileFlags,y
        bpl     @LA2FB
        inc     power_line_count
        bne     @LA2FB
        inc     power_line_count+1
@LA2FB:  cpy     #$90
        bne     @LA308
        inc     $069C
        bne     @LA307
        inc     $069D
@LA307:  rts

@LA308:  lda     sim_cursor_tile
        cmp     #$E6
        bne     @LA312
        jmp     UpdateFireTile

@LA312:  cmp     #$B5
        bne     @LA319
        jmp     UpdateFloodTile

@LA319:  cmp     #$B6
        bne     @LA320
        jmp     UpdateRadiationTile

@LA320:  tay
        lda     TileFlags,y
        and     #$20
        beq     @LA32B
        jmp     UpdateRoadTile

@LA32B:  lda     TileFlags,y
        and     #$08
        beq     @LA33A
        lda     cursor_snapped
        bne     @LA33A
        jmp     UpdateZone

@LA33A:  lda     TileFlags,y
        and     #$10
        beq     @LA344
        jmp     UpdateRailTile

@LA344:  lda     TileFlags,y
        and     #$04
        beq     @LA34E
        jmp     CountFlag4Tile

@LA34E:  cpy     #$E7
        bne     @LA355
        sty     tile_anim_pending
@LA355:  rts

; TileFlags bit 2 tiles: counts $B2-$B3 in $0698, $BD-$CD in $069E, $CE-$DF in $069A. Tentative: parks, water and trees
CountFlag4Tile:  lda     sim_cursor_tile
        cmp     #$B2
        bcc     @LA387
        cmp     #$B4
        bcs     @LA36A
        inc     $0698
        bne     @LA369
        inc     $0699
@LA369:  rts

@LA36A:  cmp     #$BD
        bcc     @LA387
        cmp     #$CE
        bcs     @LA37B
        inc     $069E
        bne     @LA37A
        inc     $069F
@LA37A:  rts

@LA37B:  cmp     #$E0
        bcs     @LA387
        inc     $069A
        bne     @LA387
        inc     $069B
@LA387:  rts

; Tile $E6: 1 in 16 burns out to $B4, else may set burnable neighbours (TileFlags bit 6) on fire
UpdateFireTile:  jsr     NextRandom
        cmp     #$F0
        bcc     @LA394
        lda     #$B4
        jmp     SetMapTile

@LA394:  ldx     #$03
LA396:  jsr     StepCursorOpposite
        bcs     @LA3B5
        jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$40
        beq     @LA3B2
        jsr     NextRandom
        cmp     #$F4
        bcc     @LA3B2
        jsr     IgniteTile
@LA3B2:  jsr     StepCursor
@LA3B5:  dex
; Not a table: GetPowerBit reads the 8 code bytes here as bit masks (bank $0A has BitMaskTable at this address)
CodeReadAsBitMasks:  bpl     LA396
        rts

; Tile $B5: while $06C9 counts down, may spread to floodable neighbours (TileFlags bit 1); after that 1 in 8 turns to $90
UpdateFloodTile:  lda     flood_timer
        beq     @LA405
        dec     flood_timer
        ldy     #$03
@LA3C3:  tya
        pha
        jsr     NextRandom
        and     #$07
        bne     @LA3FF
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
        bcs     @LA3F7
        jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$02
        beq     @LA3F7
        jsr     FloodTile
@LA3F7:  pla
        sta     map_y
        pla
        sta     map_x
@LA3FF:  pla
        tay
        dey
        bpl     @LA3C3
        rts

@LA405:  jsr     NextRandom
        and     #$07
        bne     @LA411
        lda     #$90
        jsr     SetMapTile
@LA411:  rts

; Tile $B6: very rarely (1 in 4096) turns back into $90
UpdateRadiationTile:  jsr     NextRandom
        bne     @LA423
        jsr     NextRandom
        cmp     #$10
        bcs     @LA423
        lda     #$90
        jsr     SetMapTile
@LA423:  rts

; TileFlags bit 5 tiles: counts them in $068A, then falls into DecayTransportTile
UpdateRoadTile:  inc     road_count
        bne     DecayTransportTile
        inc     road_count+1
; If $0658 (road funding) is under 30, a tile that carries no power may rarely turn into $B4 (or $BD if TileFlags bit 0)
DecayTransportTile:  lda     TileFlags,y
        bmi     @LA456
        lda     road_funding
        cmp     #$1E
        bcs     @LA456
        jsr     NextRandom
        bne     @LA456
        jsr     NextRandom
        and     #$3F
        cmp     road_funding
        bcc     @LA456
        ldx     #$BD
        lda     TileFlags,y
        and     #$01
        bne     @LA452
        ldx     #$B4
@LA452:  txa
        jsr     SetMapTile
@LA456:  rts

        .byte   $60
; TileFlags bit 4 tiles: counts them in $068C, may start the train mover ($013E bit 3) here, then DecayTransportTile
UpdateRailTile:  inc     rail_count
        bne     @LA460
        inc     rail_count+1
@LA460:  lda     movers_active
        and     #$08
        bne     @LA4DE
        lda     sim_cursor_tile
        cmp     #$B7
        beq     @LA4DE
        cmp     #$B8
        beq     @LA4DE
        cmp     #$BB
        beq     @LA4DE
        cmp     #$BC
        beq     @LA4DE
        lda     map_x
        sta     mover_pos+6
        sta     mover_target+6
        lda     map_y
        sta     mover_pos+7
        sta     mover_target+7
        lda     map_x
        cmp     #$4B
        bcs     @LA4DE
        lda     map_y
        cmp     #$4B
        bcs     @LA4DE
        ldx     #$02
        inc     map_x
@LA49F:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$10
        beq     @LA4BA
        cpy     #$B7
        beq     @LA4BA
        cpy     #$B8
        beq     @LA4BA
        cpy     #$BB
        beq     @LA4BA
        cpy     #$BC
        bne     @LA4C8
@LA4BA:  cpx     #$04
        beq     @LA4DE
        ldx     #$04
        dec     map_x
        inc     map_y
        bpl     @LA49F
@LA4C8:  stx     $0567
        stx     $056B
        lda     #$00
        sta     mover_fine+6
        sta     mover_fine+7
        lda     movers_active
        ora     #$08
        sta     movers_active
@LA4DE:  jmp     DecayTransportTile

; Zone or building anchor tile: reads its power bit, then runs the residential, commercial, industrial or special-building update
UpdateZone:  jsr     GetPowerBit
        sta     zone_powered
        beq     @LA4F1
        inc     powered_zones
        bne     @LA4F1
        inc     powered_zones+1
@LA4F1:  lda     sim_cursor_tile
        cmp     #$50
        bcc     @LA500
        ldx     #$04
        jsr     IncZoneStateCount
        jmp     UpdateSpecialZone

@LA500:  cmp     #$20
        bcs     @LA51F
        cmp     #$19
        bne     @LA510
        ldx     #$04
        jsr     IncZoneStateCount
        jmp     UpdateTile19

@LA510:  cmp     #$1A
        bne     @LA51C
        ldx     #$04
        jsr     IncZoneStateCount
        jmp     UpdateTile1A

@LA51C:  jmp     UpdateResZone

@LA51F:  cmp     #$40
        bcs     @LA526
        jmp     UpdateComZone

@LA526:  jmp     UpdateIndZone

; Counts tile $19 in $067F; while $06A8 is negative, 1 in 21 turns it back into an empty zone ($00)
UpdateTile19:  inc     $067F
        bne     @LA531
        inc     $0680
@LA531:  lda     $06A8
        bpl     LA558
        lda     #$15
        jsr     RandomBelow
        bne     LA558
        beq     LA553
; Same as UpdateTile19 for tile $1A, using $0681 and $06A9
UpdateTile1A:  inc     $0681
        bne     @LA547
        inc     $0682
@LA547:  lda     $06A9
        bpl     LA558
        lda     #$15
        jsr     RandomBelow
        bne     LA558
LA553:  lda     #$00
        jmp     SetMapTile

LA558:  rts

; Zone tiles $00-$18: adds its population, checks a trip, then grows or shrinks it from demand ($05F3) and land value
UpdateResZone:  ldx     #$00
        jsr     IncZoneCount
        ldy     sim_cursor_tile
        lda     ResZonePop,y
        sta     zone_level
        jsr     AddZonePop
        ldx     #$00
        lda     sim_cursor_tile
        bne     @LA573
        inx
        inx
@LA573:  jsr     IncZoneStateCount
        jsr     CheckResPair
        lda     #$24
        jsr     RandomBelow
        cmp     zone_level
        bcs     @LA590
        lda     #$00
        jsr     TryTrip
        bcs     @LA590
        jsr     GetLandClass
        jmp     ShrinkResZone

@LA590:  jsr     SnapToBuildingCorner
        lda     sim_cursor_tile
        beq     @LA59F
        jsr     NextRandom
        and     #$03
        bne     @LA5FA
@LA59F:  jsr     NextRandom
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
        bne     @LA5C8
        lda     #$48
@LA5C8:  sta     sim_tmp+2
        cmp     #$7F
        bcc     @LA5E8
        sbc     #$67
        cmp     sim_tmp+3
        bcc     @LA5E8
        lda     zone_level
        bne     @LA5E2
        lda     sim_tmp+3
        and     #$03
        bne     @LA5E2
        jmp     PlaceTile19Or1A

@LA5E2:  jsr     GetLandClass
        jmp     GrowResZone

@LA5E8:  lda     sim_tmp+2
        cmp     #$82
        bcs     @LA5FA
        adc     #$67
        cmp     sim_tmp+3
        bcs     @LA5FA
        jsr     GetLandClass
        jmp     ShrinkResZone

@LA5FA:  rts

; Turns the zone into tile $19 or $1A when $06A8 or $06A9 is positive, then clears that value
PlaceTile19Or1A:  jsr     NextRandom
        bpl     @LA612
        lda     $06A8
        bmi     @LA623
        beq     @LA623
        lda     #$19
        jsr     SetMapTile
        lda     #$00
        sta     $06A8
        rts

@LA612:  lda     $06A9
        bmi     @LA623
        beq     @LA623
        lda     #$1A
        jsr     SetMapTile
        lda     #$00
        sta     $06A9
@LA623:  rts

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
        bne     @LA644
        inx
        inx
@LA644:  jsr     IncZoneStateCount
        jsr     CheckComPair
        lda     #$06
        jsr     RandomBelow
        cmp     zone_level
        bcs     @LA661
        lda     #$01
        jsr     TryTrip
        bcs     @LA661
        jsr     GetLandClass
        jmp     ShrinkComZone

@LA661:  jsr     NextRandom
        and     #$03
        bne     @LA6A1
        jsr     NextRandom
        sta     sim_tmp+3
        lda     #$00
        clc
        adc     com_demand
        clc
        adc     #$80
        ldy     zone_powered
        bne     @LA67D
        lda     #$48
@LA67D:  sta     sim_tmp+2
        cmp     #$7F
        bcc     @LA68F
        sbc     #$67
        cmp     sim_tmp+3
        bcc     @LA68F
        jsr     GetLandClass
        jmp     GrowComZone

@LA68F:  lda     sim_tmp+2
        cmp     #$82
        bcs     @LA6A1
        adc     #$67
        cmp     sim_tmp+3
        bcs     @LA6A1
        jsr     GetLandClass
        jmp     ShrinkComZone

@LA6A1:  rts

; Tiles $35-$38 (one building on two zones): if the partner zone no longer matches, turns back into $34
CheckComPair:  lda     sim_cursor_tile
        cmp     #$35
        bcc     @LA6E6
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
        beq     @LA6E1
        ldx     #$01
        jsr     RestoreCursor
        lda     #$34
        jmp     SetMapTile

@LA6E1:  ldx     #$01
        jmp     RestoreCursor

@LA6E6:  rts

; Tiles $15-$18: if the partner zone no longer matches, turns back into $14
CheckResPair:  lda     sim_cursor_tile
        cmp     #$15
        bcc     @LA72B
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
        beq     @LA726
        ldx     #$01
        jsr     RestoreCursor
        lda     #$14
        jmp     SetMapTile

@LA726:  ldx     #$01
        jmp     RestoreCursor

@LA72B:  rts

; X offset of the partner zone, by tile - $15 or - $35
ZonePairDX:  .byte   $00,$00,$02,$FE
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
        bne     @LA75C
        inx
        inx
@LA75C:  jsr     IncZoneStateCount
        lda     #$06
        jsr     RandomBelow
        cmp     zone_level
        bcs     @LA776
        lda     #$02
        jsr     TryTrip
        bcs     @LA776
        jsr     GetLandClass
        jmp     ShrinkIndZone

@LA776:  jsr     NextRandom
        and     #$03
        bne     @LA7B7
        jsr     NextRandom
        sta     sim_tmp+3
        jsr     ReturnZero
        clc
        adc     ind_demand
        clc
        adc     #$80
        ldy     zone_powered
        bne     @LA793
        lda     #$48
@LA793:  sta     sim_tmp+2
        cmp     #$7F
        bcc     @LA7A5
        sbc     #$67
        cmp     sim_tmp+3
        bcc     @LA7A5
        jsr     GetLandClass
        jmp     GrowIndZone

@LA7A5:  lda     sim_tmp+2
        cmp     #$81
        bcs     @LA7B7
        adc     #$67
        cmp     sim_tmp+3
        bcs     @LA7B7
        jsr     GetLandClass
        jmp     ShrinkIndZone

@LA7B7:  rts

; Tiles $50 and up: counts power plants ($60, $61), police ($50), fire ($51), stadium ($63), airport ($64), seaport ($62); Tentative identities
UpdateSpecialZone:  cmp     #$60
        bne     @LA7CC
        lda     coal_plant_count
        bmi     @LA7C4
        inc     coal_plant_count
@LA7C4:  farcall_xy PushPowerTile, $00, $FA
        rts

@LA7CC:  cmp     #$61
        bne     @LA7E0
        lda     nuclear_plant_count
        bmi     @LA7D8
        inc     nuclear_plant_count
@LA7D8:  farcall_xy PushPowerTile, $00, $FA
        rts

@LA7E0:  cmp     #$50
        bne     LA803
        lda     police_count
        cmp     #$63
        bcs     @LA7EE
        inc     police_count
@LA7EE:  lda     police_funding
        sta     sim_tmp+1
        jsr     ZoneTouchesTransport
        bcs     AddPoliceCover
        lsr     sim_tmp+1
; Adds $E7 to the 10x10 map at $8389 for the cursor. Tentative: police coverage
AddPoliceCover:  jsr     ReadMap10_8389
        clc
        adc     sim_tmp+1
        jmp     WriteMap10_8389

LA803:  cmp     #$75
        bne     @LA80E
        lda     #$0F
        sta     sim_tmp+1
        jmp     AddPoliceCover

@LA80E:  cmp     #$51
        bne     LA831
        lda     fire_station_count
        cmp     #$63
        bcs     @LA81C
        inc     fire_station_count
@LA81C:  lda     fire_funding
        sta     sim_tmp+1
        jsr     ZoneTouchesTransport
        bcs     AddFireCover
        lsr     sim_tmp+1
; Adds $E7 to the 10x10 map at $83BB for the cursor. Tentative: fire coverage
AddFireCover:  jsr     ReadMap10_83BB
        clc
        adc     sim_tmp+1
        jmp     WriteMap10_83BB

LA831:  cmp     #$76
        bne     @LA83C
        lda     #$0F
        sta     sim_tmp+1
        jmp     AddFireCover

@LA83C:  cmp     #$63
        bne     @LA854
        lda     stadium_count
        bmi     @LA848
        inc     stadium_count
@LA848:  ldy     #$00
        lda     res_demand
        bmi     @LA850
        iny
@LA850:  sty     $0538
        rts

@LA854:  cmp     #$64
        bne     @LA86D
        lda     airport_count
        bmi     @LA860
        inc     airport_count
@LA860:  lda     map_x
        sta     tile64_pos
        lda     map_y
        sta     tile64_pos+1
        rts

@LA86D:  cmp     #$62
        bne     @LA8AD
        lda     seaport_count
        bmi     @LA879
        inc     seaport_count
@LA879:  lda     movers_active
        and     #$04
        bne     @LA8AC
        ldy     #$60
        sty     sim_tmp+1
        ldy     #$00
        sty     sim_tmp
@LA888:  lda     (sim_tmp),y
        cmp     #$FE
        beq     @LA8A0
        inc     sim_tmp
        bne     @LA894
        inc     sim_tmp+1
@LA894:  lda     sim_tmp
        cmp     #$90
        lda     sim_tmp+1
        sbc     #$16
        bne     @LA888
        beq     @LA8AC
@LA8A0:  lda     map_x
        sta     mover_pos+4
        lda     map_y
        sta     mover_pos+5
@LA8AC:  rts

@LA8AD:  cmp     #$70
        bne     @LA8B9
        lda     loan_flags
        ora     #$01
        sta     loan_flags
@LA8B9:  rts

; Increments the 16-bit count at $0677+X (X = 0 residential, 2 commercial, 4 industrial)
IncZoneCount:  inc     res_zones,x
        bne     @LA8C2
        inc     res_zones+1,x
@LA8C2:  rts

; Increments the 16-bit count at $0690+X (X = 0 built zone, 2 empty zone, 4 other); ScanWholeMap sums them in $0696
IncZoneStateCount:  inc     $0690,x
        bne     @LA8CB
        inc     $0691,x
@LA8CB:  rts

; Adds A to the 16-bit population at $05ED+X (X = 0 residential, 2 commercial, 4 industrial)
AddZonePop:  clc
        adc     res_pop,x
        sta     res_pop,x
        bcc     @LA8D8
        inc     res_pop+1,x
@LA8D8:  rts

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
        bcc     @LA933
        jsr     RandomDrive
        bcs     @LA933
        jsr     AddTrafficOnRoute
        ldx     #$01
        jsr     RestoreCursor
        sec
        rts

@LA933:  ldx     #$01
        jsr     RestoreCursor
        clc
        rts

; Walks along roads/rails for up to 28 steps; carry clear when CheckTripDestination finds a destination
RandomDrive:  lda     #$05
        sta     $06CD
        ldy     #$00
@LA941:  sty     menu_cursor_shown
        jsr     DriveOneStep
        bcs     @LA94F
        jsr     CheckTripDestination
        bcs     @LA965
        rts

@LA94F:  lda     menu_col
        beq     @LA96D
        dec     menu_col
        lda     menu_cursor_shown
        clc
        adc     #$03
        sta     menu_cursor_shown
        lda     #$05
        sta     $06CD
@LA965:  ldy     menu_cursor_shown
        iny
        cpy     #$1C
        bcc     @LA941
@LA96D:  sec
        rts

; Moves the cursor onto a random road/rail neighbour, never straight back ($06CD); records every other step; carry set if stuck
DriveOneStep:  lda     #$04
        jsr     RandomBelow
        sta     $06CF
        cmp     #$04
        bcc     @LA97E
@LA97B:  jmp     @LA97B

@LA97E:  sta     shared_tmp_b
        cmp     $06CD
        beq     @LA9B4
        lda     shared_tmp_b
        jsr     PeekNeighbour
        bcs     @LA9B4
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$30
        beq     @LA9B4
        ldx     shared_tmp_b
        jsr     StepCursorOpposite
        lda     shared_tmp_b
        clc
        adc     #$02
        and     #$03
        sta     $06CD
        lda     menu_cursor_shown
        lsr     a
        bcc     @LA9B2
        jsr     PushTripStep
@LA9B2:  clc
        rts

@LA9B4:  lda     $06CF
        cmp     #$04
        bcc     @LA9BE
@LA9BB:  jmp     @LA9BB

@LA9BE:  inc     shared_tmp_b
        lda     shared_tmp_b
        and     #$03
        cmp     $06CF
        bne     @LA97E
        sec
        rts

; A = direction 0-3: sets $06A3 to the neighbour's (snapped) tile, keeps the cursor; carry set at the map edge
PeekNeighbour:  pha
        ldx     #$02
        jsr     SaveCursor
        pla
        tax
        cpx     #$04
        bcs     @LA9E8
        jsr     StepCursorOpposite
        bcs     @LA9E8
        jsr     SnapToBuildingCorner
        ldx     #$02
        jsr     RestoreCursor
        clc
        rts

@LA9E8:  ldx     #$02
        jsr     RestoreCursor
        sec
        rts

; Appends the cursor to the route list at $83ED/$8409 (count in $06D2)
PushTripStep:  jsr     WramWriteEnable
        ldy     menu_col
        iny
        lda     map_x
        sta     $83EC,y
        lda     map_y
        sta     $8408,y
        sty     menu_col
        jmp     WramWriteDisable

; Takes the last cursor position off the route list
PopTripStep:  ldy     menu_col
        lda     $83EC,y
        sta     map_x
        lda     $8408,y
        sta     map_y
        dey
        sty     menu_col
        rts

; Carry clear if a neighbour is a destination for trip type $06CC (0: tiles $20-$63, 1: below $50, 2: below $20)
CheckTripDestination:  ldx     #$00
@LAA1E:  stx     menu_cursor_timer
        txa
        jsr     PeekNeighbour
        lda     sim_cursor_tile
        ldx     shared_tmp_a
        bne     @LAA37
        cmp     #$20
        bcc     @LAA46
        cmp     #$64
        bcc     @LAA44
        bcs     @LAA46
@LAA37:  dex
        bne     @LAA40
        cmp     #$50
        bcs     @LAA46
        bcc     @LAA44
@LAA40:  cmp     #$20
        bcs     @LAA46
@LAA44:  clc
        rts

@LAA46:  ldx     menu_cursor_timer
        inx
        cpx     #$04
        bne     @LAA1E
        sec
        rts

; Adds 2 to the 38x38 map at $7962 for every recorded route step that is not rail
AddTrafficOnRoute:  ldx     menu_col
        beq     @LAA7C
@LAA55:  stx     menu_cursor_timer
        jsr     PopTripStep
        jsr     CursorOffMap
        bcs     @LAA7C
        jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$10
        bne     @LAA76
        jsr     ReadMap38_7962
        clc
        adc     #$02
        jsr     WriteMap38_7962
@LAA76:  ldx     menu_cursor_timer
        dex
        bne     @LAA55
@LAA7C:  rts

; Carry set if map_x or map_y is 76 or more
CursorOffMap:  lda     map_x
        cmp     #$4C
        bcs     @LAA89
        lda     map_y
        cmp     #$4C
@LAA89:  rts

; Carry set if one of the 8 tiles around the 2x2 zone at the cursor is road or rail (TileFlags $30)
ZoneTouchesTransport:  ldx     #$02
        jsr     SaveCursor
        ldy     #$07
@LAA91:  sty     sim_tmp
        lda     map_x
        clc
        adc     ZoneEdgeDX,y
        sta     map_x
        cmp     #$4C
        bcs     @LAABA
        lda     map_y
        clc
        adc     ZoneEdgeDY,y
        sta     map_y
        cmp     #$4C
        bcs     @LAABA
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$30
        bne     @LAAC6
@LAABA:  ldx     #$02
        jsr     RestoreCursor
        ldy     sim_tmp
        dey
        bpl     @LAA91
        clc
        rts

@LAAC6:  sec
        rts

; Offsets of the 8 tiles around a 2x2 zone
ZoneEdgeDX:  .byte   $FF,$FF,$00,$00,$01,$01,$02,$02
ZoneEdgeDY:  .byte   $00,$01,$FF,$02,$FF,$02,$00,$01
; Builds the 19x19 maps $8000 (land value) and $816A (pollution, smoothed); averages in $05F8 and $05FC. Tentative stat names
UpdateLandValue:  jsr     ClearScratchMap
        lda     #$00
        sta     shared_tmp_a
        sta     $06CD
        sta     shared_tmp_b
        sta     $06CF
        sta     block_y
@LAAEC:  lda     #$00
        sta     block_x
@LAAF1:  jsr     ScanBlockPollution
        lda     sim_tmp
        beq     @LAB70
        jsr     BlockToCursor
        lda     sim_tmp+1
        jsr     WriteMap19_83ED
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
        jsr     ReadMap19_816A
        asl     a
        asl     a
        asl     a
        asl     a
        sta     sim_tmp
        lda     sim_tmp+2
        sec
        sbc     sim_tmp
        bcs     @LAB28
        lda     #$00
@LAB28:  sta     sim_tmp+2
        jsr     BlockToCursor
        jsr     ReadMap19_80B5
        cmp     #$0B
        bcc     @LAB3E
        lda     sim_tmp+2
        sbc     #$14
        bcs     @LAB3C
        lda     #$00
@LAB3C:  sta     sim_tmp+2
@LAB3E:  lda     sim_tmp+2
        clc
        adc     menu_row
        bcc     @LAB48
        lda     #$FF
@LAB48:  lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     sim_tmp+2
        lsr     a
        clc
        adc     sim_tmp+2
        bne     @LAB57
        lda     #$01
@LAB57:  pha
        clc
        adc     shared_tmp_a
        sta     shared_tmp_a
        bcc     @LAB64
        inc     $06CD
@LAB64:  inc     shared_tmp_b
        bne     @LAB6C
        inc     $06CF
@LAB6C:  pla
        jsr     WriteMap19_8000
@LAB70:  inc     block_x
        lda     block_x
        cmp     #$13
        beq     @LAB7D
        jmp     @LAAF1

@LAB7D:  inc     block_y
        lda     block_y
        cmp     #$13
        beq     @LAB8A
        jmp     @LAAEC

@LAB8A:  lda     shared_tmp_b
        ora     $06CF
        bne     @LAB9A
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
        beq     @LABB7
@LAB9A:  lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     $06CD
        sta     sim_tmp+2
        lda     shared_tmp_b
        sta     sim_tmp+4
        lda     $06CF
        sta     sim_tmp+5
        jsr     Divide16
@LABB7:  lda     sim_tmp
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
@LABDA:  sta     map_y
        lda     #$00
@LABDF:  sta     map_x
        jsr     ReadMap19_83ED
        pha
        cmp     #$00
        beq     @LABFE
        inc     menu_cursor_timer
        bne     @LABF2
        inc     menu_cursor_shown
@LABF2:  clc
        adc     menu_col
        sta     menu_col
        bcc     @LABFE
        inc     menu_row
@LABFE:  pla
        jsr     WriteMap19_816A
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LABDF
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LABDA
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
        bcc     @LAC3B
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
@LAC3B:  lda     sim_tmp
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
@LAC58:  lda     block_x
        asl     a
        asl     a
        sta     map_x
@LAC60:  jsr     SnapToBuildingCorner
        ldy     sim_cursor_tile
        lda     TileFlags,y
        and     #$38
        beq     @LAC71
        lda     #$01
        sta     sim_tmp
@LAC71:  jsr     TilePollution
        tya
        clc
        adc     sim_tmp+1
        bcc     @LAC7C
        lda     #$FF
@LAC7C:  sta     sim_tmp+1
        inc     map_x
        lda     map_x
        and     #$03
        bne     @LAC60
        inc     map_y
        lda     map_y
        and     #$03
        bne     @LAC58
        rts

; Builds the 19x19 map $821F from zone sizes, and the zones' mean position in $06BF/$06C0 (38,38 if none)
UpdateDensityMap:  jsr     ClearScratchMap
        ldy     #$00
        sty     shared_tmp_a
        sty     $06CD
        sty     shared_tmp_b
        sty     $06CF
        sty     menu_cursor_timer
        sty     menu_cursor_shown
@LACAA:  sty     map_y
        ldy     #$00
@LACAF:  sty     map_x
        jsr     GetMapTile
        sta     sim_cursor_tile
        tay
        lda     TileFlags,y
        and     #$08
        beq     @LACF4
        jsr     ZoneDensityValue
        sta     sim_tmp+1
        jsr     ReadMap19_83ED
        clc
        adc     sim_tmp+1
        jsr     WriteMap19_83ED
        lda     shared_tmp_a
        clc
        adc     map_x
        sta     shared_tmp_a
        bcc     @LACDD
        inc     $06CD
@LACDD:  lda     shared_tmp_b
        clc
        adc     map_y
        sta     shared_tmp_b
        bcc     @LACEC
        inc     $06CF
@LACEC:  inc     menu_cursor_timer
        bne     @LACF4
        inc     menu_cursor_shown
@LACF4:  ldy     map_x
        iny
        cpy     #$4C
        bne     @LACAF
        ldy     map_y
        iny
        cpy     #$4C
        bne     @LACAA
        ldy     #$02
        sty     map_select
        jsr     BlurScratchToMap19
        jsr     BlurIntoScratch19
        jsr     BlurScratchToMap19
        lda     #$04
        jsr     EndMapUpdate
        lda     menu_cursor_timer
        ora     menu_cursor_shown
        beq     @LAD64
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     $06CD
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
        lda     $06CF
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

@LAD64:  lda     #$26
        sta     city_centre_x
        sta     city_centre_y
        rts

; A = size value of zone tile $06A3: ResZonePop/8, ComZonePop or IndZonePop; 0 for others
ZoneDensityValue:  lda     sim_cursor_tile
        cmp     #$20
        bcs     @LAD7C
        tay
        lda     ResZonePop,y
        lsr     a
        lsr     a
        lsr     a
        rts

@LAD7C:  cmp     #$40
        bcs     @LAD88
        sec
        sbc     #$20
        tay
        lda     ComZonePop,y
        rts

@LAD88:  cmp     #$50
        bcs     @LAD94
        sec
        sbc     #$40
        tay
        lda     IndZonePop,y
        rts

@LAD94:  lda     #$00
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

; Builds the 19x19 map $80B5: 15 - $8000 + $821F - 4 x $8389, where $8000 is nonzero; average in $05FA. Tentative: crime
UpdateCrimeMap:  lda     #$00
        sta     shared_tmp_a
        sta     $06CD
        sta     menu_cursor_timer
        sta     menu_cursor_shown
@LADBB:  sta     map_y
        lda     #$00
@LADC0:  sta     map_x
        jsr     ReadMap19_8000
        beq     @LADF1
        sta     sim_tmp+1
        inc     menu_cursor_timer
        bne     @LADD2
        inc     menu_cursor_shown
@LADD2:  lda     #$0F
        sec
        sbc     sim_tmp+1
        sta     sim_tmp+1
        jsr     ReadMap19_821F
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        jsr     ReadMap10_8389
        asl     a
        asl     a
        sta     sim_tmp
        lda     sim_tmp+1
        sec
        sbc     sim_tmp
        bcs     @LADF1
        lda     #$00
@LADF1:  pha
        jsr     WriteMap19_80B5
        pla
        clc
        adc     shared_tmp_a
        sta     shared_tmp_a
        bcc     @LAE02
        inc     $06CD
@LAE02:  lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LADC0
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LADBB
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     $06CD
        sta     sim_tmp+2
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     menu_cursor_timer
        sta     sim_tmp+4
        lda     menu_cursor_shown
        sta     sim_tmp+5
        jsr     Divide16
        bcc     @LAE3B
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+1
@LAE3B:  lda     sim_tmp
        sta     avg_crime
        lda     sim_tmp+1
        sta     avg_crime+1
        lda     #$40
        jmp     EndMapUpdate

; Selected 19x19 map ($06C4) = (centre + 4 neighbours of $83ED) / 4, max 15
BlurScratchToMap19:  lda     #$00
@LAE4C:  sta     map_y
        lda     #$00
@LAE51:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumScratchNeighbours
        jsr     ReadMap19_83ED
        clc
        adc     sim_tmp+1
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     @LAE69
        lda     #$0F
@LAE69:  jsr     WriteMap19Selected
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LAE51
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LAE4C
        rts

; Adds the 4 neighbouring 19x19 values of $83ED to $E7
SumScratchNeighbours:  lda     map_x
        cmp     #$04
        bcc     @LAE99
        sbc     #$04
        sta     map_x
        jsr     AddScratchToE7
        lda     map_x
        clc
        adc     #$04
        sta     map_x
@LAE99:  lda     map_x
        cmp     #$48
        bcs     @LAEB1
        adc     #$04
        sta     map_x
        jsr     AddScratchToE7
        lda     map_x
        sec
        sbc     #$04
        sta     map_x
@LAEB1:  lda     map_y
        cmp     #$04
        bcc     @LAEC9
        sbc     #$04
        sta     map_y
        jsr     AddScratchToE7
        lda     map_y
        clc
        adc     #$04
        sta     map_y
@LAEC9:  lda     map_y
        cmp     #$48
        bcs     @LAEE1
        adc     #$04
        sta     map_y
        jsr     AddScratchToE7
        lda     map_y
        sec
        sbc     #$04
        sta     map_y
@LAEE1:  rts

; $E7 += 19x19 value of $83ED at the cursor
AddScratchToE7:  jsr     ReadMap19_83ED
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; $83ED = (4 neighbours of $83ED + selected map's centre) / 4, max 15
BlurIntoScratch19:  lda     #$00
@LAEED:  sta     map_y
        lda     #$00
@LAEF2:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumScratchNeighbours2
        jsr     ReadMap19Selected
        clc
        adc     sim_tmp+1
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     @LAF0A
        lda     #$0F
@LAF0A:  jsr     WriteMap19_83ED
        lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LAEF2
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LAEED
        rts

; Copy of SumScratchNeighbours
SumScratchNeighbours2:  lda     map_x
        cmp     #$04
        bcc     @LAF3A
        sbc     #$04
        sta     map_x
        jsr     AddScratchToE7b
        lda     map_x
        clc
        adc     #$04
        sta     map_x
@LAF3A:  lda     map_x
        cmp     #$48
        bcs     @LAF52
        adc     #$04
        sta     map_x
        jsr     AddScratchToE7b
        lda     map_x
        sec
        sbc     #$04
        sta     map_x
@LAF52:  lda     map_y
        cmp     #$04
        bcc     @LAF6A
        sbc     #$04
        sta     map_y
        jsr     AddScratchToE7b
        lda     map_y
        clc
        adc     #$04
        sta     map_y
@LAF6A:  lda     map_y
        cmp     #$48
        bcs     @LAF82
        adc     #$04
        sta     map_y
        jsr     AddScratchToE7b
        lda     map_y
        sec
        sbc     #$04
        sta     map_y
@LAF82:  rts

; Copy of AddScratchToE7
AddScratchToE7b:  jsr     ReadMap19_83ED
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; Selected 10x10 map ($06C4) = (centre + 4 neighbours of 10x10 $83ED) / 4, max 15
BlurScratchToMap10:  lda     #$00
@LAF8E:  sta     map_y
        lda     #$00
@LAF93:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumScratch10Neighbours
        jsr     ReadMap10_83ED
        clc
        adc     sim_tmp+1
        lsr     a
        lsr     a
        cmp     #$0F
        bcc     @LAFAB
        lda     #$0F
@LAFAB:  jsr     WriteMap10
        lda     map_x
        clc
        adc     #$08
        cmp     #$4C
        bcc     @LAF93
        lda     map_y
        clc
        adc     #$08
        cmp     #$4C
        bcc     @LAF8E
        rts

; Adds the 4 neighbouring 10x10 values of $83ED to $E7
SumScratch10Neighbours:  lda     map_x
        cmp     #$08
        bcc     @LAFDB
        sbc     #$08
        sta     map_x
        jsr     AddScratch10ToE7
        lda     map_x
        clc
        adc     #$08
        sta     map_x
@LAFDB:  lda     map_x
        cmp     #$44
        bcs     @LAFF3
        adc     #$08
        sta     map_x
        jsr     AddScratch10ToE7
        lda     map_x
        sec
        sbc     #$08
        sta     map_x
@LAFF3:  lda     map_y
        cmp     #$08
        bcc     @LB00B
        sbc     #$08
        sta     map_y
        jsr     AddScratch10ToE7
        lda     map_y
        clc
        adc     #$08
        sta     map_y
@LB00B:  lda     map_y
        cmp     #$48
        bcs     @LB023
        adc     #$08
        sta     map_y
        jsr     AddScratch10ToE7
        lda     map_y
        sec
        sbc     #$08
        sta     map_y
@LB023:  rts

; $E7 += 10x10 value of $83ED at the cursor
AddScratch10ToE7:  jsr     ReadMap10_83ED
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; 10x10 $83ED = (centre + 4 neighbours of the selected 10x10 map) / 2, max 15
SpreadMap10ToScratch:  lda     #$00
@LB02F:  sta     map_y
        lda     #$00
@LB034:  sta     map_x
        lda     #$00
        sta     sim_tmp+1
        jsr     SumMap10Neighbours
        jsr     ReadMap10
        clc
        adc     sim_tmp+1
        lsr     a
        cmp     #$0F
        bcc     @LB04B
        lda     #$0F
@LB04B:  jsr     WriteMap10_83ED
        lda     map_x
        clc
        adc     #$08
        cmp     #$4C
        bcc     @LB034
        lda     map_y
        clc
        adc     #$08
        cmp     #$4C
        bcc     @LB02F
        rts

; Adds the 4 neighbouring values of the selected 10x10 map to $E7
SumMap10Neighbours:  lda     map_x
        cmp     #$08
        bcc     @LB07B
        sbc     #$08
        sta     map_x
        jsr     AddMap10ToE7
        lda     map_x
        clc
        adc     #$08
        sta     map_x
@LB07B:  lda     map_x
        cmp     #$44
        bcs     @LB093
        adc     #$08
        sta     map_x
        jsr     AddMap10ToE7
        lda     map_x
        sec
        sbc     #$08
        sta     map_x
@LB093:  lda     map_y
        cmp     #$08
        bcc     @LB0AB
        sbc     #$08
        sta     map_y
        jsr     AddMap10ToE7
        lda     map_y
        clc
        adc     #$08
        sta     map_y
@LB0AB:  lda     map_y
        cmp     #$44
        bcs     @LB0C3
        adc     #$08
        sta     map_y
        jsr     AddMap10ToE7
        lda     map_y
        sec
        sbc     #$08
        sta     map_y
@LB0C3:  rts

; $E7 += selected 10x10 value at the cursor
AddMap10ToE7:  jsr     ReadMap10
        clc
        adc     sim_tmp+1
        sta     sim_tmp+1
        rts

; Zeroes the 181 bytes at $83ED
ClearScratchMap:  jsr     WramWriteEnable
        ldy     #$00
        tya
@LB0D3:  sta     $83ED,y
        iny
        cpy     #$B5
        bne     @LB0D3
        jmp     WramWriteDisable

; Y = weight of tile $06A3: 2 for $41-$4F, 3 for $60, $62, $64, $E6, 15 for $B5, else 0
TilePollution:  ldy     #$02
        lda     sim_cursor_tile
        cmp     #$50
        bcs     @LB0F0
        cmp     #$40
        bcc     @LB0F0
        bne     @LB10A
        ldy     #$00
        rts

@LB0F0:  ldy     #$03
        cmp     #$E6
        beq     @LB10A
        cmp     #$62
        beq     @LB10A
        cmp     #$64
        beq     @LB10A
        cmp     #$60
        beq     @LB10A
        ldy     #$0F
        cmp     #$B5
        beq     @LB10A
        ldy     #$00
@LB10A:  rts

; A = |$06BF/4 - $06C1| + |$06C0/4 - $06C2|, at most 14
BlockDistToCentre:  lda     city_centre_x
        lsr     a
        lsr     a
        sec
        sbc     block_x
        bcs     @LB11B
        eor     #$FF
        clc
        adc     #$01
@LB11B:  sta     sim_tmp
        lda     city_centre_y
        lsr     a
        lsr     a
        sec
        sbc     block_y
        bcs     @LB12D
        eor     #$FF
        clc
        adc     #$01
@LB12D:  clc
        adc     sim_tmp
        cmp     #$0E
        bcc     @LB136
        lda     #$0E
@LB136:  rts

; If the tile is part of a building, moves the cursor to the building's corner
SnapToBuildingCorner:
        jsr     GetMapTile
        sta     sim_cursor_tile
        ldy     #$00
        sty     cursor_snapped
        and     #$F0
        cmp     #$80
        bne     @LB177
        ldx     #$00
        jsr     SaveCursor
        lda     sim_cursor_tile
        and     #$0F
        tay
        ldx     BuildingCornerDX,y
        beq     @LB15E
@LB158:  dec     map_x
        dex
        bne     @LB158
@LB15E:  ldx     BuildingCornerDY,y
        beq     @LB169
@LB163:  dec     map_y
        dex
        bne     @LB163
@LB169:  jsr     GetMapTile
        sta     sim_cursor_tile
        inc     cursor_snapped
        ldx     #$00
        jsr     RestoreCursor
@LB177:  rts

BuildingCornerDX:
        .byte   $00,$01,$01,$00,$01,$02,$02,$02
        .byte   $00,$01,$02,$03,$03,$03,$03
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
        sta     $EC
        pla
        adc     #$60
        sta     $ED
        ldy     map_x
        lda     ($EC),y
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
        sta     $EC
        pla
        adc     #$60
        sta     $ED
        ldy     map_x
        jsr     WramWriteEnable
        pla
        sta     ($EC),y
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

CursorUp:
        lda     map_y
        beq     CursorBlocked
        dec     map_y
        clc
        rts

CursorRight:
        lda     map_x
        cmp     #$4B
        beq     CursorBlocked
        inc     map_x
        clc
        rts

CursorDown:
        lda     map_y
        cmp     #$4B
        beq     CursorBlocked
        inc     map_y
        clc
        rts

CursorLeft:
        lda     map_x
        beq     CursorBlocked
        dec     map_x
        clc
        rts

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
@LB242:  sta     $0675,x
        inx
        cpx     #$2C
        bne     @LB242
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
@LB26A:  sta     $83BB,y
        sta     $8389,y
        iny
        cpy     #$32
        bne     @LB26A
        jmp     WramWriteDisable

; Moves every value of the 19x19 map $82D4 one step towards 8. Tentative: rate of growth
DecayGrowthMap:  lda     #$00
@LB27A:  sta     map_y
        lda     #$00
@LB27F:  sta     map_x
        jsr     ReadMap19_82D4
        cmp     #$08
        beq     @LB296
        bcs     @LB290
        clc
        adc     #$01
        bne     @LB293
@LB290:  sec
        sbc     #$01
@LB293:  jsr     WriteMap19_82D4
@LB296:  lda     map_x
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LB27F
        lda     map_y
        clc
        adc     #$04
        cmp     #$4C
        bcc     @LB27A
        rts

; 38x38 map $7962: values under 3 become 0, under 10 lose 3, others lose 4
DecayTrafficMap:  lda     #$00
@LB2AD:  sta     map_y
        lda     #$00
@LB2B2:  sta     map_x
        jsr     ReadMap38_7962
        cmp     #$03
        bcs     @LB2C0
        lda     #$00
        beq     @LB2CD
@LB2C0:  cmp     #$0A
        bcs     @LB2CA
        sec
        sbc     #$03
        jmp     @LB2CD

@LB2CA:  sec
        sbc     #$04
@LB2CD:  jsr     WriteMap38_7962
        lda     map_x
        clc
        adc     #$02
        cmp     #$4C
        bcc     @LB2B2
        lda     map_y
        clc
        adc     #$02
        cmp     #$4C
        bcc     @LB2AD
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
        beq     @LB33A
        jsr     WramWriteEnable
        ldy     #$60
        sty     sim_tmp+1
        ldy     #$00
        sty     sim_tmp
        sty     tile_anim_pending
@LB310:  lda     (sim_tmp),y
        sec
        sbc     #$E7
        bcc     @LB324
        cmp     #$04
        bcs     @LB324
        tax
        lda     TileAnimationNext,x
        sta     (sim_tmp),y
        sta     tile_anim_pending
@LB324:  inc     sim_tmp
        bne     @LB32A
        inc     sim_tmp+1
@LB32A:  lda     sim_tmp
        cmp     #$90
        lda     sim_tmp+1
        sbc     #$76
        bne     @LB310
        jsr     YieldToMainThread
        jmp     AdvanceTileAnimation

@LB33A:  jmp     WramWriteDisable

TileAnimationNext:
        .byte   $E8,$E9,$EA,$B4
; A = (map $8000 - map $816A, at least 0) x 7 - 52 at the cursor; added to residential demand
LandMinusPollution:  jsr     ReadMap19_816A
        sta     sim_tmp+1
        jsr     ReadMap19_8000
        sec
        sbc     sim_tmp+1
        bcs     @LB350
        lda     #$00
@LB350:  pha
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
GrowResZone:  jsr     ReadMap19_816A
        cmp     #$08
        bcs     @LB3BE
        jsr     GetMapTile
        cmp     #$05
        bcs     @LB393
        lda     zone_level
        cmp     #$09
        bcs     @LB382
        ldy     sim_cursor_tile
        iny
        tya
        jmp     SetMapTile

@LB382:  jsr     ReadMap19_821F
        cmp     #$04
        bcc     @LB3BE
        lda     #$00
        jsr     SetResTile
        lda     #$01
        jmp     AddToGrowthMap

@LB393:  cmp     #$15
        bcs     @LB40D
        cmp     #$14
        bne     @LB3F5
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        jsr     GetMapTile
        cmp     #$14
        bne     @LB3BF
        lda     #$16
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$15
        jsr     SetMapTile
@LB3BE:  rts

@LB3BF:  lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        jsr     GetMapTile
        cmp     #$14
        bne     @LB3EB
        lda     #$18
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$17
        jmp     SetMapTile

@LB3EB:  lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

@LB3F5:  lda     zone_level
        cmp     #$28
        bcs     @LB40D
        lda     zone_level
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$01
        jsr     SetResTile
        lda     #$01
        jmp     AddToGrowthMap

@LB40D:  rts

; Same for commercial tiles ($34 pairs become $35/$36 or $37/$38)
GrowComZone:  jsr     GetMapTile
        cmp     #$35
        bcs     @LB48C
        cmp     #$34
        bne     @LB474
        lda     map_y
        clc
        adc     #$02
        sta     map_y
        jsr     GetMapTile
        cmp     #$34
        bne     @LB43D
        lda     #$36
        jsr     SetMapTile
        lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     #$35
        jsr     SetMapTile
        rts

@LB43D:  lda     map_y
        sec
        sbc     #$02
        sta     map_y
        lda     map_x
        clc
        adc     #$02
        sta     map_x
        jsr     GetMapTile
        cmp     #$34
        bne     @LB46A
        lda     #$38
        jsr     SetMapTile
        lda     map_x
        sec
        sbc     #$02
        sta     map_x
        lda     #$37
        jsr     SetMapTile
        rts

@LB46A:  lda     map_x
        sec
        sbc     #$02
        sta     map_x
        rts

@LB474:  jsr     ReadMap19_8000
        lsr     a
        cmp     zone_level
        bcc     @LB48C
        lda     zone_level
        cmp     #$05
        bcs     @LB48C
        jsr     SetComTile
        lda     #$01
        jsr     AddToGrowthMap
@LB48C:  rts

; Picks a random class 0-1 and upgrades the industrial tile, adding 1 to the growth map
GrowIndZone:  lda     #$02
        jsr     RandomBelow
        sta     land_class
        lda     zone_level
        cmp     #$04
        bcs     @LB4A4
        jsr     SetIndTile
        lda     #$01
        jsr     AddToGrowthMap
@LB4A4:  rts

; Splits a joined pair back into $14, or lowers the residential tile and subtracts 1 from the growth map
ShrinkResZone:  jsr     GetMapTile
        cmp     #$15
        bne     @LB4C9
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

@LB4C9:  cmp     #$16
        bne     @LB4EA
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

@LB4EA:  cmp     #$17
        bne     @LB50B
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

@LB50B:  cmp     #$18
        bne     @LB52C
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

@LB52C:  ldx     land_class
        beq     @LB550
        lda     zone_level
        beq     @LB550
        cmp     #$18
        bcc     @LB548
        sec
        sbc     #$18
        lsr     a
        lsr     a
        lsr     a
        jsr     SetResTile
        lda     #$FF
        jmp     AddToGrowthMap

@LB548:  lsr     a
        lsr     a
        sec
        sbc     #$01
        jmp     SetMapTile

@LB550:  rts

; Same for commercial tiles; level 1 becomes the empty zone $20
ShrinkComZone:  jsr     GetMapTile
        cmp     #$35
        bne     @LB575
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

@LB575:  cmp     #$36
        bne     @LB596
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

@LB596:  cmp     #$37
        bne     @LB5B7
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

@LB5B7:  cmp     #$38
        bne     @LB5D8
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

@LB5D8:  lda     zone_level
        sec
        sbc     #$02
        bcc     @LB5E8
        jsr     SetComTile
        lda     #$FF
        jmp     AddToGrowthMap

@LB5E8:  lda     zone_level
        cmp     #$01
        bne     @LB5F4
        lda     #$20
        jsr     SetMapTile
@LB5F4:  rts

; Same for industrial tiles; level 1 becomes the empty zone $40
ShrinkIndZone:  lda     #$02
        jsr     RandomBelow
        sta     land_class
        lda     zone_level
        sec
        sbc     #$02
        bcc     @LB60D
        jsr     SetIndTile
        lda     #$FF
        jmp     AddToGrowthMap

@LB60D:  lda     zone_level
        cmp     #$01
        bne     @LB619
        lda     #$40
        jsr     SetMapTile
@LB619:  rts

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
        jsr     ReadMap19_82D4
        clc
        adc     sim_tmp+1
        jmp     WriteMap19_82D4

; $06C3 = 0-3 from (map $8000 - map $816A) at the cursor (limits 2, 5, 9)
GetLandClass:  jsr     ReadMap19_816A
        sta     sim_tmp+1
        jsr     ReadMap19_8000
        sec
        sbc     sim_tmp+1
        ldx     #$00
        cmp     #$02
        bcc     @LB66E
        inx
        cmp     #$05
        bcc     @LB66E
        inx
        cmp     #$09
        bcc     @LB66E
        inx
@LB66E:  stx     land_class
        rts

; Reads the 19x19 map picked by $06C4 (0 $816A, 1 $82D4, 2 $821F, 3 $80B5, 4 $8000, 5 $83ED)
ReadMap19Selected:  ldy     map_select
        beq     ReadMap19_816A
        dey
        beq     ReadMap19_82D4
        dey
        beq     ReadMap19_821F
        dey
        beq     ReadMap19_80B5
        dey
        beq     ReadMap19_8000
        bne     ReadMap19_83ED
ReadMap19_816A:
        ldx     #$6A
        ldy     #$81
        bne     ReadMap19
ReadMap19_82D4:
        ldx     #$D4
        ldy     #$82
        bne     ReadMap19
ReadMap19_821F:
        ldx     #$1F
        ldy     #$82
        bne     ReadMap19
ReadMap19_80B5:
        ldx     #$B5
        ldy     #$80
        bne     ReadMap19
ReadMap19_8000:
        ldx     #$00
        ldy     #$80
        bne     ReadMap19
ReadMap19_83ED:
        ldx     #$ED
        ldy     #$83
; X/Y = base of a 19x19 nibble map; reads the value for the cursor
ReadMap19:
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$13
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        jmp     ReadMapNibble

; 38x38 nibble map
ReadMap38_7962:
        ldx     #$62
        ldy     #$79
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$26
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        jmp     ReadMapNibble

; 10x10 nibble map chosen by $06C4
ReadMap10:
        ldy     map_select
        beq     ReadMap10_8389
        dey
        beq     ReadMap10_83BB
ReadMap10_83ED:  ldx     #$ED
        ldy     #$83
        bne     LB6FF
ReadMap10_8389:  ldx     #$89
        ldy     #$83
        bne     LB6FF
ReadMap10_83BB:  ldx     #$BB
        ldy     #$83
LB6FF:  tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$0A
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        lsr     a
ReadMapNibble:
        clc
        adc     MMC5_MUL_A
        sta     $EE
        lda     MMC5_MUL_B
        adc     #$00
        sta     $EF
        lsr     $EF
        ror     $EE
        ror     sim_tmp
        pla
        clc
        adc     $EE
        sta     $EE
        pla
        adc     $EF
        sta     $EF
        ldy     #$00
        lda     ($EE),y
        bit     sim_tmp
        bmi     @LB748
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        rts

@LB748:  and     #$0F
        rts

; $06D3 = 8 x (TileFlags bit 2 tiles in block $06C1,$06C2) + 2 x (those in the 4 neighbouring blocks)
CountFlag4AroundBlock:  lda     #$00
        sta     menu_row
        jsr     CountFlag4InBlock
        asl     menu_row
        asl     menu_row
        dec     block_y
        bmi     @LB761
        jsr     CountFlag4InBlock
@LB761:  inc     block_y
        inc     block_y
        lda     block_y
        cmp     #$13
        bcs     @LB771
        jsr     CountFlag4InBlock
@LB771:  dec     block_y
        dec     block_x
        bmi     @LB77C
        jsr     CountFlag4InBlock
@LB77C:  inc     block_x
        inc     block_x
        lda     block_x
        cmp     #$13
        bcs     @LB78C
        jsr     CountFlag4InBlock
@LB78C:  dec     block_x
        asl     menu_row
        rts

; Adds the block's TileFlags bit 2 tiles to $06D3
CountFlag4InBlock:  lda     block_y
        asl     a
        asl     a
        sta     map_y
@LB79B:  lda     block_x
        asl     a
        asl     a
        sta     map_x
@LB7A3:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$04
        beq     @LB7B1
        inc     menu_row
@LB7B1:  inc     map_x
        lda     map_x
        and     #$03
        bne     @LB7A3
        inc     map_y
        lda     map_y
        and     #$03
        bne     @LB79B
        rts

; Writes A (max 15) to the 19x19 map picked by $06C4, like ReadMap19Selected
WriteMap19Selected:  ldy     map_select
        beq     WriteMap19_816A
        dey
        beq     WriteMap19_82D4
        dey
        beq     WriteMap19_821F
        dey
        beq     WriteMap19_80B5
        dey
        beq     WriteMap19_8000
        bne     WriteMap19_83ED
WriteMap19_816A:  ldx     #$6A
        ldy     #$81
        bne     LB7FB
WriteMap19_82D4:  ldx     #$D4
        ldy     #$82
        bne     LB7FB
; Not in the candidate list (reached only by a branch), named to match the others
WriteMap19_821F:  ldx     #$1F
        ldy     #$82
        bne     LB7FB
WriteMap19_80B5:  ldx     #$B5
        ldy     #$80
        bne     LB7FB
WriteMap19_8000:  ldx     #$00
        ldy     #$80
        bne     LB7FB
WriteMap19_83ED:  ldx     #$ED
        ldy     #$83
LB7FB:  cmp     #$10
        bcc     @LB801
        lda     #$0F
@LB801:  sta     $E5
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$13
        sta     $05A2
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        jmp     WriteMapNibble

; Writes A (max 15) to the 38x38 map at the cursor
WriteMap38_7962:  ldx     #$62
        ldy     #$79
        cmp     #$10
        bcc     @LB82C
        lda     #$0F
@LB82C:  sta     $E5
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$26
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        jmp     WriteMapNibble

; Writes A (max 15) to the 10x10 map picked by $06C4, like ReadMap10
WriteMap10:  ldy     map_select
        beq     WriteMap10_8389
        dey
        beq     WriteMap10_83BB
WriteMap10_83ED:  ldx     #$ED
        ldy     #$83
        bne     LB863
WriteMap10_8389:  ldx     #$89
        ldy     #$83
        bne     LB863
WriteMap10_83BB:  ldx     #$BB
        ldy     #$83
LB863:  cmp     #$10
        bcc     @LB869
        lda     #$0F
@LB869:  sta     $E5
        tya
        pha
        txa
        pha
        lda     map_y
        lsr     a
        lsr     a
        lsr     a
        sta     $05A2
        sta     MMC5_MUL_B
        lda     #$0A
        sta     $05A3
        sta     MMC5_MUL_A
        lda     map_x
        lsr     a
        lsr     a
        lsr     a
; Shared tail: stores $E5 in the high or low half of the map byte for the cursor
WriteMapNibble:  clc
        adc     MMC5_MUL_A
        sta     $EE
        lda     MMC5_MUL_B
        adc     #$00
        sta     $EF
        lsr     $EF
        ror     $EE
        ror     sim_tmp
        pla
        clc
        adc     $EE
        sta     $EE
        pla
        adc     $EF
        sta     $EF
        ldy     #$00
        lda     #$F0
        bit     sim_tmp
        bmi     @LB8BB
        asl     $E5
        asl     $E5
        asl     $E5
        asl     $E5
        lsr     a
        lsr     a
        lsr     a
        lsr     a
@LB8BB:  and     ($EE),y
        ora     $E5
        jsr     WramWriteEnable
        sta     ($EE),y
        jmp     WramWriteDisable

; |dx|/8 + |dy|/8 between ($06BF,$06C0) and the cursor, at most 15; only reached from UnusedBlockDistance
BlockDistance:
        lda     city_centre_x
        sec
        sbc     map_x
        bcs     @LB8D5
        eor     #$FF
        clc
        adc     #$01
@LB8D5:  lsr     a
        lsr     a
        lsr     a
        sta     sim_tmp
        lda     city_centre_y
        sec
        sbc     map_y
        bcs     @LB8E8
        eor     #$FF
        clc
        adc     #$01
@LB8E8:  lsr     a
        lsr     a
        lsr     a
        clc
        adc     sim_tmp
        cmp     #$0F
        bcc     @LB8F4
        lda     #$0F
@LB8F4:  rts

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

; X/Y = map position: if the 38x38 map there is 10 or more, asks for advisor message $18 and sfx2 $02. Tentative: helicopter report
CheckTrafficAt:  lda     map_x
        pha
        lda     map_y
        pha
        lda     $EE
        pha
        lda     $EF
        pha
        lda     sim_tmp
        pha
        lda     $05A2
        pha
        lda     $05A3
        pha
        stx     map_x
        sty     map_y
        jsr     ReadMap38_7962
        cmp     #$0A
        bcc     @LB93E
        lda     #$18
        sta     ticker_message
        ldy     #$00
        sty     ticker_count
        dey
        sty     ticker_active
        lda     #$02
        sta     sfx2_request
@LB93E:  pla
        sta     $05A3
        pla
        sta     $05A2
        pla
        sta     sim_tmp
        pla
        sta     $EF
        pla
        sta     $EE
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
        bcs     @LB977
        jsr     TileTakesPower
        bcs     @LB977
        pla
        sta     map_y
        pla
        sta     map_x
        clc
        rts

@LB977:  pla
        sta     map_y
        pla
        sta     map_x
        sec
        rts

; Carry clear if the cursor tile conducts (TileFlags bit 7), isn't $60/$61 and isn't powered yet
TileTakesPower:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        bpl     @LB9DA
        tya
        cmp     #$60
        beq     @LB9DA
        cmp     #$61
        beq     @LB9DA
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
        lda     BitMasksMsbFirst,x
        and     (sim_tmp),y
        bne     @LB9DA
        clc
        rts

@LB9DA:  sec
        rts

BitMasksMsbFirst:
        .byte   $80,$40,$20,$10,$08,$04,$02,$01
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
        beq     @LBB47
        lsr     a
        bcc     @LBB2C
        jmp     DisasterFire

@LBB2C:  lsr     a
        bcc     @LBB32
        jmp     DisasterFlood

@LBB32:  lsr     a
        bcc     @LBB38
        jmp     DisasterAirCrash

@LBB38:  lsr     a
        bcc     @LBB3E
        jmp     DisasterTornado

@LBB3E:  lsr     a
        bcc     @LBB44
        jmp     DisasterEarthquake

@LBB44:  jmp     DisasterMonster

@LBB47:  rts

        .byte   $A0,$14,$D0,$02
; 40 random tiles: sets fire to those with TileFlags $48; event 6, banner $20 (Fire)
DisasterFire:  ldy     #$28
@LBB4E:  tya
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
        bne     @LBB73
        jsr     IgniteTile
        jsr     SetEventPosition
@LBB73:  pla
        tay
        dey
        bne     @LBB4E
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
@LBB9A:  tya
        pha
        lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     GetMapTile
        cmp     #$BE
        bcc     @LBC04
        cmp     #$CE
        bcs     @LBC04
        ldy     #$03
@LBBB9:  tya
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
        bcs     @LBBF2
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$02
        beq     @LBBF2
        jsr     FloodTile
        lda     disaster_request
        and     #$FD
        sta     disaster_request
        inc     shared_tmp_a
        lda     #$1E
        sta     flood_timer
@LBBF2:  pla
        sta     map_y
        pla
        sta     map_x
        pla
        tay
        lda     shared_tmp_a
        bne     @LBC04
        dey
        bpl     @LBBB9
@LBC04:  pla
        tay
        lda     shared_tmp_a
        bne     @LBC0E
        dey
        bne     @LBB9A
@LBC0E:  ldy     #$07
        farcall_xy LogEvent, $00, $FA
        lda     #$21
        sta     banner_number
        lda     #$01
        sta     banner_request
        jsr     YieldToMainThread
        jmp     SetEventPosition

; Up, right, down, left
Dir4DX:  .byte   $00,$01,$00,$FF
Dir4DY:  .byte   $FF,$00,$01,$00
; Tries 100-255 random tiles: buildings explode ($E7) or, 1 in 4, burn; sets $0674 and waits for it to reach 0; event $0A, banner $0A
DisasterEarthquake:  jsr     NextRandom
        clc
        adc     #$64
        bcc     @LBC38
        lda     #$FF
@LBC38:  sta     shared_tmp_b
        sta     quake_timer
@LBC3E:  lda     #$4C
        jsr     RandomBelow
        sta     map_x
        lda     #$4C
        jsr     RandomBelow
        sta     map_y
        jsr     SnapToBuildingCorner
        tay
        lda     TileFlags,y
        and     #$08
        beq     @LBC69
        lda     shared_tmp_b
        and     #$03
        beq     @LBC64
        lda     #$E7
        bne     @LBC66
@LBC64:  lda     #$E6
@LBC66:  jsr     DamageTile
@LBC69:  dec     shared_tmp_b
        bne     @LBC3E
@LBC6E:  jsr     YieldToMainThread
        lda     quake_timer
        bne     @LBC6E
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
        bne     @LBCFC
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

@LBCFC:  rts

; Picks a random start and edge target for mover $013E bit 4; then LaunchMonster
DisasterMonster:  lda     movers_active
        and     #$30
        bne     LBD73
        ldy     #$00
        lda     #$4C
        jsr     RandomBelow
        sta     mover_pos+8
        sta     map_x
        cmp     #$26
        bcs     @LBD17
        ldy     #$4B
@LBD17:  sty     mover_target+8
        ldy     #$00
        lda     #$4C
        jsr     RandomBelow
        sta     mover_pos+9
        sta     map_y
        cmp     #$26
        bcs     @LBD2D
        ldy     #$4B
@LBD2D:  sty     mover_target+8
        lda     #$97
        jsr     RandomBelow
        lsr     a
        bcs     @LBD3D
        sta     mover_target+8
        bcc     LaunchMonster
@LBD3D:  sta     mover_target+9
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
        sta     $06CA
        ldy     #$0B
        farcall_xy LogEvent, $00, $FA
        lda     #$09
        sta     banner_number
        lda     #$01
        sta     banner_request
        jsr     YieldToMainThread
        jmp     SetEventPosition

LBD73:  rts

; X/Y = map position: 1 in 4 sets fire ($E6), else explosion ($E7); $06CA = 1 if DamageTile set carry. Keeps cursor and scratch
ExplodeTileAt:  lda     map_x
        pha
        lda     map_y
        pha
        lda     $EC
        pha
        lda     $ED
        pha
        lda     $05A4
        pha
        lda     $05A2
        pha
        lda     $05A3
        pha
        lda     $06CD
        pha
        stx     map_x
        sty     map_y
        ldy     #$E7
        jsr     NextRandom
        cmp     #$40
        bcs     @LBDA3
        ldy     #$E6
@LBDA3:  tya
        jsr     DamageTile
        ldy     #$00
        bcc     @LBDAC
        iny
@LBDAC:  sty     $06CA
        pla
        sta     $06CD
        pla
        sta     $05A3
        pla
        sta     $05A2
        pla
        sta     $05A4
        pla
        sta     $ED
        pla
        sta     $EC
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
DamageTile:  sta     $06CD
        jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$01
        bne     @LBDFA
        lda     TileFlags,y
        and     #$40
        beq     @LBDF8
        lda     $06CD
        cmp     #$B5
        beq     @LBDFC
        cpy     #$90
        bne     @LBDFC
@LBDF8:  clc
        rts

@LBDFA:  sec
        rts

@LBDFC:  tya
        and     #$F0
        cmp     #$80
        bne     @LBE1B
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
@LBE1B:  jsr     GetMapTile
        tay
        lda     TileFlags,y
        and     #$08
        beq     @LBE76
        cpy     #$64
        bne     @LBE2E
        ldx     #$0E
        bne     @LBE3C
@LBE2E:  cpy     #$60
        bcc     @LBE3A
        cpy     #$80
        bcs     @LBE3A
        ldx     #$07
        bne     @LBE3C
@LBE3A:  ldx     #$02
@LBE3C:  txa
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
        lda     $06CD
        jsr     SetMapTile
        pla
        sta     map_y
        pla
        sta     map_x
        pla
        tax
        dex
        bpl     @LBE3C
        lda     #$04
        sta     sfx2_request
        jsr     SetEventPosition
        lda     $06CD
        jsr     SetMapTile
        clc
        rts

@LBE76:  lda     $06CD
        cpy     #$E0
        bcc     @LBE83
        cpy     #$E6
        bcs     @LBE83
        lda     #$BD
@LBE83:  jsr     SetMapTile
        sec
        rts

; Finds the first $61 tile, sets it on fire and puts $B6 on 80 random tiles within 15; event $0C
DisasterMeltdown:  lda     #$00
@LBE8A:  sta     map_y
        lda     #$00
@LBE8F:  sta     map_x
        jsr     SnapToBuildingCorner
        lda     sim_cursor_tile
        cmp     #$61
        bne     @LBE9F
        jmp     @LBEB4

@LBE9F:  inc     map_x
        lda     map_x
        cmp     #$4C
        bne     @LBE8F
        inc     map_y
        lda     map_y
        cmp     #$4C
        bne     @LBE8A
        rts

@LBEB4:  jsr     IgniteTile
        ldx     #$00
@LBEB9:  txa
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
        bcs     @LBEEA
        sta     map_x
        lda     #$1F
        jsr     RandomBelow
        clc
        adc     map_y
        sbc     #$0F
        cmp     #$4B
        bcs     @LBEEA
        sta     map_y
        jsr     IrradiateTile
@LBEEA:  pla
        sta     map_y
        pla
        sta     map_x
        pla
        tax
        inx
        cpx     #$50
        bne     @LBEB9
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
        bne     @LBF87
        lda     scenario_timer
        beq     @LBF87
        dec     scenario_timer
        ldx     scenario
        cpx     #$05
        bne     @LBF34
        lda     scenario_timer
        and     #$0F
        bne     @LBF87
        jmp     DisasterFlood

@LBF34:  lda     scenario_timer
        bne     @LBF87
        cpx     #$00
        bne     @LBF40
        jmp     DisasterEarthquake

@LBF40:  dex
        dex
        dex
        bne     @LBF81
@LBF45:  lda     movers_active
        and     #$30
        bne     @LBF45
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
        bcs     @LBF7B
        sta     mover_target+8
        bcc     @LBF7E
@LBF7B:  sta     mover_target+9
@LBF7E:  jmp     LaunchMonster

@LBF81:  dex
        bne     @LBF87
        jmp     DisasterMeltdown

@LBF87:  rts

; Far-called by SurveyProblems: averages the 38x38 map where $8000 is nonzero, x 614, into $0656/$0657
MeasureTraffic:  ldy     #$00
        sty     shared_tmp_a
        sty     $06CD
        sty     sim_tmp+4
        iny
        sty     sim_tmp+5
        lda     #$00
@LBF97:  sta     map_y
        lda     #$00
@LBF9C:  sta     map_x
        jsr     ReadMap19_8000
        cmp     #$00
        beq     @LBFBB
        jsr     ReadMap38_7962
        clc
        adc     shared_tmp_a
        sta     shared_tmp_a
        bcc     @LBFB5
        inc     $06CD
@LBFB5:  inc     sim_tmp+4
        bne     @LBFBB
        inc     sim_tmp+5
@LBFBB:  lda     map_x
        clc
        adc     #$02
        cmp     #$4C
        bcc     @LBF9C
        lda     map_y
        clc
        adc     #$02
        cmp     #$4C
        bcc     @LBF97
        lda     #$00
        sta     sim_tmp
        sta     sim_tmp+3
        lda     shared_tmp_a
        sta     sim_tmp+1
        lda     $06CD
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
