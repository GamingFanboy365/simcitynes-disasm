; PRG bank $05 (8 KiB). Moving sprites and the cursor, run from the NMI.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export UpdateMovers, QueueAirCrash, MoverBit1, DrawCurrentMover
.export Mover1SeqFrames, StepMover, CheckMover1AtBase, MoverBit0
.export TurnMoverTowardGoal, MoverBit2, Mover2AtTarget, Mover2FollowPath
.export FindPathDir, DirMapOffsets, MoverBit3, Mover3AtTarget
.export Mover3ChooseDir, Mover3JunctionPicks, Mover3TrackTiles
.export EdgeInwardDirs, Mover3CurveDir, Mover3CrossingPicks, Mover3CanEnter
.export BlockCornerOffsets, MoverBit4, SetMover4Chr, SetMover4TurnChr
.export NextMover4Frame, StepMover4, Mover4AxisMasks, StartMover4, MoverBit5
.export StepMover5, LoadMoverPos, SaveMoverPos, StepFineAxis
.export PickRandomTarget, MapPtrAtMover, MapRowLo, MapRowHi, DirStaysOnMap
.export DirDeltaX, DrawMoverTwoFrames, DrawMoverIfVisible, UnusedMoverCode
.export DrawMoverMetasprite, PutBottomMaskSprite, PutTopMaskSprite
.export PutLeftMaskSprite, DirToTarget, RandomBelow72, DrawMoverMapDot
.export MapDotTiles, MapDotAttrs, MapDotOffsetY, MapDotOffsetX
.export StartBlastAtXY, DrawCursorMetasprite, UpdateCursorSprite, UnusedRts
.export SetEraChrBanks, EraChrBanks, MoverFrameTablePtrs, StepDirDelta
.export Mover5Frames, Mover4ChrBanks, Mover4ChrBanksAlt, Mover4TurnChrBanks
.export Mover4DurationPtrs, Mover4FramePtrs, CursorMetasprites
.export TurnStepTable

; Labels other banks may use (they are auto-imported there).

.segment "BANK05"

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
; Called by Nmi: runs the handler for each object whose bit is set in $013E
UpdateMovers:
        lda     menu_request
        beq     @L8006
        rts

@L8006:  lda     $012D
        beq     @L800F
        lda     #$50
        sta     oam_used
@L800F:  lda     air_crash_request
        beq     @L801C
        jsr     QueueAirCrash
        lda     #$00
        sta     air_crash_request
@L801C:  jsr     SetEraChrBanks
        lda     movers_active
        and     #$02
        beq     @L8029
        jsr     MoverBit1
@L8029:  lda     movers_active
        lsr     a
        bcc     @L8032
        jsr     MoverBit0
@L8032:  lda     movers_active
        and     #$20
        beq     @L803C
        jsr     MoverBit5
@L803C:  lda     movers_active
        and     #$10
        beq     @L8046
        jsr     MoverBit4
@L8046:  lda     movers_active
        and     #$08
        beq     @L8050
        jsr     MoverBit3
@L8050:  lda     movers_active
        and     #$04
        beq     @L805A
        jsr     MoverBit2
@L805A:  lda     movers_active
        and     #$03
        cmp     #$03
        bne     @L8076
        lda     mover_pos
        cmp     mover_pos+2
        bne     @L8076
        lda     mover_pos+1
        cmp     mover_pos+3
        bne     @L8076
        jsr     QueueAirCrash
@L8076:  rts

; Shows banner $22 ('Air crash') at the position in $054E/$054F
QueueAirCrash:
        lda     #$22
        sta     banner_number
        ldx     mover_pos+2
        stx     event_x
        ldy     mover_pos+3
        stx     event_y
        lda     #$01
        sta     event_pending
        sta     banner_request
        jsr     StartBlastAtXY
        lda     movers_active
        and     #$FD
        sta     movers_active
        lda     #$04
        sta     sfx2_request
        lda     tmp0
        pha
        lda     tmp0+1
        pha
        lda     tmp2
        pha
        lda     tmp2+1
        pha
        lda     tmp4
        pha
        lda     tmp4+1
        pha
        ldy     #$08
        farcall LogEvent, $00, $FA
        pla
        sta     tmp4+1
        pla
        sta     tmp4
        pla
        sta     tmp2+1
        pla
        sta     tmp2
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        rts

MoverBit1:
        lda     #$01
        sta     mover_index
        jsr     LoadMoverPos
        bit     $0146
        bpl     @L80DC
        jmp     L8167

@L80DC:  ldx     frame_mod8
        cpx     mover_index
        bne     @L8101
        lda     $056D
        beq     @L80EB
        jmp     TurnMoverTowardGoal

@L80EB:  jsr     DirToTarget
        cmp     #$FF
        bne     @L80F8
        jsr     PickRandomTarget
        jmp     @L8104

@L80F8:  sta     $0565
        jsr     StepMover
        jsr     CheckMover1AtBase
@L8101:  jmp     DrawCurrentMover

@L8104:  rts

; Shared tail of all six MoverBitN handlers: picks the frame for mover $0143 and draws it (a dot when $012D is set), then saves its position (mover 4: calls StartBlastAtXY instead)
DrawCurrentMover:
        ldx     $012D
        beq     @L8110
        jsr     DrawMoverMapDot
        jmp     SaveMoverPos

@L8110:  ldy     mover_index
        beq     @L812C
        cpy     #$02
        beq     @L8149
        cpy     #$04
        beq     @L8138
        cpy     #$05
        beq     @L815E
@L8121:  lda     $0564,y
@L8124:  sta     sprite_id
        jsr     DrawMoverIfVisible
        jmp     SaveMoverPos

@L812C:  lda     $0564
        ldx     frame_mod16
        jsr     DrawMoverTwoFrames
        jmp     SaveMoverPos

@L8138:  lda     $014E
        sta     sprite_id
        jsr     DrawMoverIfVisible
        ldx     mover_x
        ldy     mover_y
        jmp     StartBlastAtXY

@L8149:  lda     sim_year
        sec
        sbc     #$9E
        lda     sim_year+1
        sbc     #$07
        bcs     @L8121
        lda     $0564,y
        clc
        adc     #$08
        bne     @L8124
@L815E:  ldx     mover5_step
        lda     Mover5Frames,x
        jmp     @L8124

L8167:  ldx     frame_mod8
        cpx     mover_index
        bne     @L8171
        jsr     StepMover
@L8171:  dec     $0147
        bne     @L8196
        lda     #$20
        sta     $0147
        lda     $0146
        and     #$7F
        sec
        sbc     #$01
        beq     @L81A1
        ora     #$80
        sta     $0146
        cmp     #$84
        bne     @L8193
        lda     #$06
        sta     $0565
@L8193:  jsr     StepMover
@L8196:  lda     $0146
        and     #$7F
        tax
        lda     Mover1SeqFrames,x
        bne     @L81A6
@L81A1:  sta     $0146
        lda     #$08
@L81A6:  sta     sprite_id
        ldx     $012D
        beq     @L81B3
        jsr     DrawMoverMapDot
        jmp     SaveMoverPos

@L81B3:  jsr     DrawMoverIfVisible
        jmp     SaveMoverPos

; Frame numbers for mover 1's timed sequence, indexed by the low bits of $0146 (0 = sequence over)
Mover1SeqFrames:
        .byte   $00,$08,$09,$0A,$0B,$0F,$0E,$0D
        .byte   $0C
; Moves mover $0143 one pixel in its direction ($0564+index), both axes, through StepFineAxis
StepMover:
        ldy     mover_index
        lda     $0564,y
        asl     a
        tax
        lda     mover_index
        asl     a
        tay
        pha
        jsr     StepFineAxis
        inx
        pla
        tay
        iny
        jmp     StepFineAxis

; If mover 1 heads in direction 1-3 and stands on tile64_pos, starts its sequence ($0146=$88, $0147=$20) and turns it east
CheckMover1AtBase:
        lda     $0565
        beq     @L8202
        cmp     #$04
        bcs     @L8202
        lda     mover_pos+2
        cmp     tile64_pos
        bne     @L8202
        lda     mover_pos+3
        cmp     tile64_pos+1
        bne     @L8202
        lda     #$88
        sta     $0146
        lda     #$20
        sta     $0147
        lda     #$02
        sta     $0565
@L8202:  rts

MoverBit0:
        lda     #$00
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @L822A
        lda     $056C
        beq     @L821A
        jmp     TurnMoverTowardGoal

@L821A:  jsr     DirToTarget
        cmp     #$FF
        bne     @L8224
        jmp     PickRandomTarget

@L8224:  sta     $0564
        jsr     StepMover
@L822A:  jmp     DrawCurrentMover

; Shared tail: turns mover $0143 one step ($056C+index) toward its goal direction ($0568+index), clears the step when there, then draws it
TurnMoverTowardGoal:
        ldy     mover_index
        lda     $056C,y
        clc
        adc     $0564,y
        and     #$07
        sta     $0564,y
        cmp     $0568,y
        bne     @L8246
        lda     #$00
        sta     $056C,y
@L8246:  jmp     DrawCurrentMover

MoverBit2:
        lda     #$02
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @L826A
        lda     $056E
        beq     @L8260
        jmp     TurnMoverTowardGoal

@L8260:  jsr     Mover2AtTarget
        cmp     #$FF
        bne     @L8260
        jsr     Mover2FollowPath
@L826A:  jmp     DrawCurrentMover

; Returns A=$FF when mover 2 is centred (fine offsets 4,4) on its target tile, else its direction $0566
Mover2AtTarget:
        lda     mover_fine+4
        cmp     #$04
        bne     @L828E
        lda     mover_fine+5
        cmp     #$04
        bne     @L828E
        lda     mover_x
        cmp     mover_target+4
        bne     @L828E
        lda     mover_y
        cmp     mover_target+5
        bne     @L828E
        lda     #$FF
        rts

@L828E:  lda     $0566
        rts

; Picks mover 2's next direction along neighbour tiles of value $FE (FindPathDir), sets its turn, and moves its target one tile that way
Mover2FollowPath:
        jsr     MapPtrAtMover
        lda     #$00
        sta     $17
        lda     $0566
        tax
        clc
        adc     #$04
        and     #$07
        sta     $18
        jsr     FindPathDir
        txa
        cmp     $0566
        beq     @L82D1
        ldy     mover_index
        pha
        ldx     $0564,y
        stx     $18
        sta     $0568,y
        asl     a
        asl     a
        asl     a
        adc     $18
        tax
        lda     TurnStepTable,x
        sta     $056C,y
        lda     $18
        clc
        adc     $056C,y
        and     #$07
        sta     $0566
        pla
@L82D1:  asl     a
        tax
        lda     mover_index
        asl     a
        tay
        lda     mover_target,y
        clc
        adc     DirDeltaX,x
        sta     mover_target,y
        lda     mover_target+1,y
        clc
        adc     DirDeltaX+1,x
        sta     mover_target+1,y
        rts

; From direction X, clockwise, returns in X the first direction whose neighbour tile is $FE and stays on the map, not straight back ($18); else X=$18
FindPathDir:
        lda     DirMapOffsets,x
        tay
        bpl     @L82FB
        dec     $16
        lda     ($15),y
        inc     $16
        bne     @L82FD
@L82FB:  lda     ($15),y
@L82FD:  cmp     #$FE
        bne     @L830B
        jsr     DirStaysOnMap
        bcc     @L830B
        cpx     $18
        beq     @L830B
        rts

@L830B:  inx
        txa
        and     #$07
        tax
        cmp     $0566
        bne     FindPathDir
        ldx     $18
        rts

; city_map offsets to the neighbour tile for directions 0-7 (N clockwise); values $80 and up are negative (high byte decremented)
DirMapOffsets:
        .byte   $B4,$B5,$01,$4D,$4C,$4B,$FF,$B3
MoverBit3:
        lda     #$03
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @L8347
        lda     $056F
        beq     @L8337
        jmp     TurnMoverTowardGoal

@L8337:  jsr     Mover3AtTarget
        cmp     #$FF
        bne     @L8344
        jsr     Mover3ChooseDir
        jmp     DrawCurrentMover

@L8344:  jsr     StepMover
@L8347:  jmp     DrawCurrentMover

; Returns A=$FF when mover 3 is at the tile centre on its moving axis and on its target tile ($055E/$055F)
Mover3AtTarget:
        ldx     mover_fine+6
        lda     $0567
        and     #$02
        bne     @L8357
        ldx     mover_fine+7
@L8357:  cpx     #$04
        bne     @L836D
        lda     mover_x
        cmp     mover_target+6
        bne     @L836D
        lda     mover_y
        cmp     mover_target+7
        bne     @L836D
        lda     #$FF
@L836D:  rts

; Reads the tile under mover 3 and chooses its next direction and target tile from the tile type; removes it (clears bit 3 of $013E) when it cannot go on
Mover3ChooseDir:
        jsr     MapPtrAtMover
        lda     #$00
        sta     $17
        lda     $0567
        tax
        clc
        adc     #$04
        and     #$07
        sta     $18
        ldx     #$00
        ldy     #$00
        lda     ($15),y
@L8386:  cmp     Mover3TrackTiles,x
        beq     @L83A1
        inx
        cpx     #$11
        bcc     @L8386
        lda     $0571
        bne     @L8398
        jmp     L8434

@L8398:  lda     $0567
        and     #$02
        beq     @L83AE
        bne     @L83A5
@L83A1:  cpx     #$04
        bcs     @L83AA
@L83A5:  ldy     #$00
        jmp     L8402

@L83AA:  cpx     #$08
        bcs     @L83B3
@L83AE:  ldy     #$01
        jmp     L8402

@L83B3:  cpx     #$0C
        bcs     @L83BA
        jmp     L8451

@L83BA:  cpx     #$10
        bcs     @L83C1
        jmp     L84A3

@L83C1:  inc     $0572
        lda     $0567
        asl     a
        sta     $0118
        lda     $0572
        and     #$03
        clc
        adc     $0118
        tax
        lda     Mover3JunctionPicks,x
        beq     @L83DE
        tax
        jmp     L8451

@L83DE:  jmp     L8479

; For the last group of Mover3TrackTiles: entry picked by direction*2 + ($0572 and 3); nonzero values go to the curve table, 0 means go straight
Mover3JunctionPicks:
        .byte   $00,$08,$00,$09,$00,$09,$00,$0B
        .byte   $00,$0A,$00,$0B,$00,$08,$00,$0A
; Map tiles mover 3 can stand on; the index groups them (0-3, 4-7, 8-11, 12-15, 16) and the group decides how it turns
Mover3TrackTiles:
        .byte   $9C,$E2,$BB,$B7,$9D,$E3,$BC,$B8
        .byte   $9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5
        .byte   $A6
L8402:  lda     mover_x,y
        beq     @L840D
        cmp     #$4B
        bne     @L8425
        iny
        iny
@L840D:  ldx     $0567
        txa
        cmp     EdgeInwardDirs,y
        beq     @L841E
        ldx     $18
        stx     $0567
        stx     $056B
@L841E:  jsr     Mover3CanEnter
        bcc     L8434
        bcs     L844A
@L8425:  ldx     $0567
        jsr     Mover3CanEnter
        bcs     L844A
        ldx     $18
        jsr     Mover3CanEnter
        bcs     L8442
L8434:  lda     movers_active
        and     #$F7
        sta     movers_active
        lda     #$00
        sta     $0571
        rts

L8442:  lda     $18
        sta     $0567
        sta     $056B
L844A:  jmp     L8479

; Direction pointing into the map at the left, top, right and bottom edges
EdgeInwardDirs:
        .byte   $02,$04,$06,$00
L8451:  txa
        sec
        sbc     #$08
        asl     a
        asl     a
        tax
        lda     $0567
        lsr     a
        lsr     a
        bcs     @L8461
        inx
        inx
@L8461:  lda     Mover3CurveDir,x
        sta     $056B
        lda     Mover3CurveDir+1,x
        sta     $056F
        ldx     mover_fine+6
        lda     mover_fine+7
        sta     mover_fine+6
        stx     mover_fine+7
L8479:  lda     $056B
        asl     a
        tax
        lda     mover_target+6
        clc
        adc     DirDeltaX,x
        sta     mover_target+6
        lda     mover_target+7
        clc
        adc     DirDeltaX+1,x
        sta     mover_target+7
        rts

; Interleaved pairs (read as +0 and +1). Pairs (new direction, turn step) for mover 3 on curve tiles, indexed by (group-8)*4 plus 0 or 2
Mover3CurveDir:
        .byte   $04,$FF,$02,$01,$04,$01,$06,$FF
        .byte   $00,$01,$02,$FF,$00,$FF,$06,$01
L84A3:  inc     $0572
        txa
        sec
        sbc     #$0C
        asl     a
        asl     a
        asl     a
        clc
        adc     $0567
        tax
        lda     $0572
        and     #$01
        beq     @L84BA
        inx
@L84BA:  lda     Mover3CrossingPicks,x
        beq     @L84C3
        tax
        jmp     L8451

@L84C3:  jmp     L8479

; For tile group 12-15: indexed by group*8 + direction (+1 on odd $0572); nonzero = curve entry to use, 0 = go straight
Mover3CrossingPicks:
        .byte   $00,$08,$00,$00,$00,$0A,$08,$0A
        .byte   $00,$09,$09,$0B,$00,$0B,$00,$00
        .byte   $08,$09,$00,$09,$00,$00,$00,$08
        .byte   $00,$00,$00,$0B,$0A,$0B,$00,$0A
; X = direction: carry set if mover 3 can enter the neighbour tile that way; sets $0571 (0 shown, 1-3 hidden or special)
Mover3CanEnter:
        ldy     DirMapOffsets,x
        bpl     @L84F3
        dec     $16
        lda     ($15),y
        inc     $16
        bne     @L84F5
@L84F3:  lda     ($15),y
@L84F5:  cmp     #$7D
        bne     @L84FC
        jmp     @L857F

@L84FC:  cmp     #$80
        bcc     @L852F
        cmp     #$88
        bcc     @L8531
        cmp     #$9C
        bcc     @L852F
        cmp     #$A7
        bcc     @L8528
        cmp     #$B7
        bcc     @L852F
        cmp     #$B9
        bcc     @L8528
        cmp     #$BB
        bcc     @L852F
        cmp     #$BD
        bcc     @L8528
        cmp     #$E2
        bcc     @L852F
        cmp     #$E4
        bcs     @L852F
        lda     #$03
        bne     @L852A
@L8528:  lda     #$00
@L852A:  sta     $0571
        sec
        rts

@L852F:  clc
        rts

@L8531:  lda     $0571
        bne     @L858A
        lda     $18
        pha
        txa
        pha
        cpy     #$80
        bcc     @L855B
        dec     $16
        lda     ($15),y
        and     #$0F
        tax
        lda     $15
        sec
        sbc     BlockCornerOffsets,x
        sta     $18
        lda     $16
        sbc     #$00
        sta     $19
        inc     $16
        lda     ($18),y
        jmp     @L8570

@L855B:  lda     ($15),y
        and     #$0F
        tax
        lda     $15
        sec
        sbc     BlockCornerOffsets,x
        sta     $18
        lda     $16
        sbc     #$00
        sta     $19
        lda     ($18),y
@L8570:  sta     $19
        pla
        tax
        pla
        sta     $18
        lda     $19
        cmp     #$7D
        beq     @L857F
        clc
        rts

@L857F:  lda     $0567
        and     #$02
        lsr     a
        adc     #$01
        sta     $0571
@L858A:  sec
        rts

; city_map offsets subtracted from a $80-$87 tile's address (by its low nibble) to reach the corner tile of its block
BlockCornerOffsets:
        .byte   $4C,$4D,$01,$98,$99,$9A,$4E,$02
MoverBit4:
        ldx     #$00
@L8596:  dex
        bne     @L8596
        lda     #$04
        sta     mover_index
        bit     $014C
        bmi     @L85A9
        jsr     StartMover4
        jmp     @L85D8

@L85A9:  jsr     LoadMoverPos
        lda     frame_mod8
        cmp     mover_index
        bne     @L85D5
        dec     $014A
        beq     @L85C3
        cmp     #$07
        bcc     @L85C6
        lda     #$02
        sta     $014A
        bne     @L85C6
@L85C3:  jsr     NextMover4Frame
@L85C6:  lda     $014B
        cmp     #$20
        beq     @L85D5
        jsr     StepMover4
        bcs     @L85D8
        jsr     LoadMoverPos
@L85D5:  jmp     DrawCurrentMover

@L85D8:  rts

; Sets MMC5 CHR bank 1 for mover 4 from its axis and direction (Mover4ChrBanks, or Mover4ChrBanksAlt when $06CA=0 and $014B=$20)
SetMover4Chr:
        lda     $014C
        and     #$7F
        beq     @L85E9
        lda     $014D
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bne     @L85EE
@L85E9:  lda     $014D
        and     #$0F
@L85EE:  tax
        lda     $06CA
        bne     @L85FB
        lda     $014B
        cmp     #$20
        beq     @L8602
@L85FB:  lda     Mover4ChrBanks,x
        sta     MMC5_CHR_BANK1
        rts

@L8602:  lda     Mover4ChrBanksAlt,x
        sta     MMC5_CHR_BANK1
        rts

; Sets MMC5 CHR bank 1 from Mover4TurnChrBanks by mover 4's direction bits and axis; returns the index in A
SetMover4TurnChr:
        ldx     #$00
        lda     $014D
        and     #$01
        beq     @L8613
        inx
@L8613:  lda     $014D
        and     #$10
        beq     @L861C
        inx
        inx
@L861C:  lda     $014C
        and     #$7F
        bne     @L8628
        txa
        clc
        adc     #$04
        tax
@L8628:  lda     Mover4TurnChrBanks,x
        sta     MMC5_CHR_BANK1
        txa
        rts

; Advances mover 4's animation script ($014B): next duration to $014A and frame to $014E; switches axis at the end of a script; frames $10-$13 play sfx2 bit 0
NextMover4Frame:
        inc     $014B
@L8633:  jsr     SetMover4Chr
        lda     $014C
        and     #$7F
        beq     @L8645
        lda     $014D
        lsr     a
        lsr     a
        lsr     a
        bne     @L864B
@L8645:  lda     $014D
        and     #$0F
        asl     a
@L864B:  sta     $17
        ldy     $06CA
        beq     @L8657
        clc
        adc     #$08
        sta     $17
@L8657:  tax
        lda     Mover4DurationPtrs,x
        sta     $16
        lda     Mover4DurationPtrs+1,x
        sta     $15
        ldy     $014B
@L8665:  lda     ($15),y
        bne     @L86A2
        ldy     #$00
        sty     $014B
        lda     $014C
        and     #$7F
        eor     #$01
        tay
        lda     mover_pos+8,y
        cmp     mover_target+8,y
        beq     @L8665
        lda     $014C
        and     #$7F
        sta     $17
        lda     $014C
        eor     #$01
        sta     $014C
        lda     $06CA
        bne     @L8633
        jsr     SetMover4TurnChr
        clc
        adc     #$14
        sta     $014E
        lda     #$02
        sta     $014A
        bne     @L86C5
@L86A2:  sta     $014A
        ldx     $17
        lda     Mover4FramePtrs,x
        sta     $16
        lda     Mover4FramePtrs+1,x
        sta     $15
        ldy     $014B
        lda     ($15),y
        sta     $014E
        cmp     #$10
        bcc     @L86C5
        cmp     #$14
        bcs     @L86C5
        lda     #$01
        sta     sfx2_request
@L86C5:  rts

; Moves mover 4 one pixel along its axis ($014C bit 0); at the target switches axis, and when both match clears bit 4 of $013E and returns carry set
StepMover4:
        lda     $014C
        and     #$01
        tay
        lda     $014D
        and     Mover4AxisMasks,y
        bne     @L86ED
        lda     mover_fine+8,y
        clc
        adc     #$01
        and     #$07
        sta     mover_fine+8,y
        bne     @L872E
        lda     mover_pos+8,y
        clc
        adc     #$01
        sta     mover_pos+8,y
        jmp     @L8705

@L86ED:  lda     mover_fine+8,y
        sec
        sbc     #$01
        and     #$07
        sta     mover_fine+8,y
        cmp     #$07
        bne     @L872E
        lda     mover_pos+8,y
        sec
        sbc     #$01
        sta     mover_pos+8,y
@L8705:  lda     mover_pos+8,y
        cmp     mover_target+8,y
        bne     @L872E
        tya
        eor     #$01
        tay
        lda     mover_pos+8,y
        cmp     mover_target+8,y
        beq     @L8730
        lda     #$00
        sta     $014A
        lda     #$1F
        sta     $014B
        lda     $014C
        eor     #$01
        sta     $014C
        jsr     NextMover4Frame
@L872E:  clc
        rts

@L8730:  lda     movers_active
        and     #$EF
        sta     movers_active
        lda     #$00
        sta     $014C
        sec
        rts

; $014D bit that means 'negative direction' for the X axis ($01) and the Y axis ($10)
Mover4AxisMasks:
        .byte   $01,$10
; First frame of mover 4: random axis, sets direction bits in $014D from target ($0560/$0561) against position ($0554/$0555)
StartMover4:
        lda     #$20
        sta     $014D
        lda     #$01
        sta     $014A
        ldx     #$00
        lda     frame_counter
        lsr     a
        bcc     @L8754
        ldx     #$01
@L8754:  txa
        ora     #$80
        sta     $014C
        lda     mover_target+8
        cmp     mover_pos+8
        bcs     @L876A
        lda     $014D
        ora     #$01
        sta     $014D
@L876A:  lda     mover_target+9
        cmp     mover_pos+9
        bcs     @L877A
        lda     $014D
        ora     #$30
        sta     $014D
@L877A:  rts

        .byte   $02,$04,$02,$00,$06,$04,$06,$00
MoverBit5:
        lda     #$4C
        sta     MMC5_CHR_BANK1
        lda     #$05
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @L87B6
        lda     mover5_step
        clc
        adc     #$01
        cmp     #$1B
        bcc     @L87A3
        lda     #$00
@L87A3:  sta     mover5_step
        jsr     StepMover5
        cmp     #$FF
        beq     @L87B9
        ldx     mover_x
        ldy     mover_y
        jsr     StartBlastAtXY
@L87B6:  jmp     DrawCurrentMover

@L87B9:  rts

; Moves mover 5 one pixel along the axis with the larger distance to its target; at the target clears bit 5 of $013E and returns A=$FF
StepMover5:
        ldx     #$00
        stx     $15
        lda     mover_x
        cmp     mover_target_x
        beq     @L87D8
        bcc     @L87CF
        ldx     #$FF
        sbc     mover_target_x
        bcs     @L87D8
@L87CF:  ldx     #$01
        lda     mover_target_x
        sec
        sbc     mover_x
@L87D8:  sta     $15
        ldy     #$00
        lda     mover_y
        cmp     mover_target_y
        beq     @L8834
        bcc     @L87F1
        sbc     mover_target_y
        cmp     $15
        bcc     @L8806
        ldy     #$FF
        bmi     @L87FE
@L87F1:  lda     mover_target_y
        sec
        sbc     mover_y
        cmp     $15
        bcc     @L8806
        ldy     #$01
@L87FE:  sty     $15
        ldx     #$0B
        ldy     #$01
        bne     @L880C
@L8806:  stx     $15
        ldx     #$0A
        ldy     #$00
@L880C:  lda     mover_fine+10,y
        clc
        adc     $15
        and     #$07
        sta     mover_fine+10,y
        bne     @L881F
        lda     $15
        bmi     @L8833
        bpl     @L8827
@L881F:  cmp     #$07
        bne     @L8833
        lda     $15
        bpl     @L8833
@L8827:  lda     mover_pos,x
        clc
        adc     $15
        sta     mover_pos,x
        sta     mover_x,y
@L8833:  rts

@L8834:  lda     movers_active
        and     #$DF
        sta     movers_active
        lda     #$FF
        rts

; Copies mover $0143's tile position and target ($054C/$0558 + index*2) to $0506-$0509
LoadMoverPos:
        lda     mover_index
        asl     a
        tax
        lda     mover_pos,x
        sta     mover_x
        lda     mover_pos+1,x
        sta     mover_y
        lda     mover_target,x
        sta     mover_target_x
        lda     mover_target+1,x
        sta     mover_target_y
        rts

; Copies $0506/$0507 back to mover $0143's tile position
SaveMoverPos:
        lda     mover_index
        asl     a
        tax
        lda     mover_x
        sta     mover_pos,x
        lda     mover_y
        sta     mover_pos+1,x
        rts

; X = direction*2 (+1 for Y), Y = fine-offset index: adds StepDirDelta to $014F,y and moves $0506/$0507 a tile when it wraps
StepFineAxis:
        lda     StepDirDelta,x
        beq     @L88A9
        bpl     @L8891
        clc
        adc     mover_fine,y
        and     #$07
        sta     mover_fine,y
        cmp     #$07
        bne     @L88A9
        txa
        and     #$01
        tay
        lda     mover_x,y
        sec
        sbc     #$01
        sta     mover_x,y
        rts

@L8891:  clc
        adc     mover_fine,y
        and     #$07
        sta     mover_fine,y
        bne     @L88A9
        txa
        and     #$01
        tay
        lda     mover_x,y
        clc
        adc     #$01
        sta     mover_x,y
@L88A9:  rts

        .byte   $FF,$FD,$FB,$F7,$EF,$DF,$BF,$7F
; Gives mover $0143 a random target tile (0-71 each axis) that differs from its position, and sets its goal direction and turn step
PickRandomTarget:
        lda     mover_index
        asl     a
        tay
        jsr     RandomBelow72
        sta     mover_target,y
        jsr     RandomBelow72
        sta     mover_target+1,y
        jsr     LoadMoverPos
        jsr     DirToTarget
        cmp     #$FF
        beq     PickRandomTarget
        ldy     mover_index
        sta     $0568,y
        asl     a
        asl     a
        asl     a
        adc     $0564,y
        tax
        lda     TurnStepTable,x
        sta     $056C,y
        rts

; Sets $15/$16 to the city_map address of tile $0506,$0507
MapPtrAtMover:
        ldy     mover_y
        lda     MapRowLo,y
        clc
        adc     mover_x
        sta     $15
        lda     MapRowHi,y
        adc     #$00
        sta     $16
        rts

; Low bytes of $6000 + row*76 for rows 0-75
MapRowLo:
        .byte   $00,$4C,$98,$E4,$30,$7C,$C8,$14
        .byte   $60,$AC,$F8,$44,$90,$DC,$28,$74
        .byte   $C0,$0C,$58,$A4,$F0,$3C,$88,$D4
        .byte   $20,$6C,$B8,$04,$50,$9C,$E8,$34
        .byte   $80,$CC,$18,$64,$B0,$FC,$48,$94
        .byte   $E0,$2C,$78,$C4,$10,$5C,$A8,$F4
        .byte   $40,$8C,$D8,$24,$70,$BC,$08,$54
        .byte   $A0,$EC,$38,$84,$D0,$1C,$68,$B4
        .byte   $00,$4C,$98,$E4,$30,$7C,$C8,$14
        .byte   $60,$AC,$F8,$44
; High bytes of $6000 + row*76 for rows 0-75
MapRowHi:
        .byte   $60,$60,$60,$60,$61,$61,$61,$62
        .byte   $62,$62,$62,$63,$63,$63,$64,$64
        .byte   $64,$65,$65,$65,$65,$66,$66,$66
        .byte   $67,$67,$67,$68,$68,$68,$68,$69
        .byte   $69,$69,$6A,$6A,$6A,$6A,$6B,$6B
        .byte   $6B,$6C,$6C,$6C,$6D,$6D,$6D,$6D
        .byte   $6E,$6E,$6E,$6F,$6F,$6F,$70,$70
        .byte   $70,$70,$71,$71,$71,$72,$72,$72
        .byte   $73,$73,$73,$73,$74,$74,$74,$75
        .byte   $75,$75,$75,$76
; X = direction: carry set if it does not lead off the map from $0506/$0507; otherwise X+1 (wrapped) and carry clear
DirStaysOnMap:
        lda     mover_x
        beq     @L89A8
        cmp     #$4B
        beq     @L89AE
        lda     mover_y
        beq     @L89B8
        cmp     #$4B
        beq     @L89C2
@L899F:  sec
        rts

@L89A1:  inx
        txa
        and     #$07
        tax
        clc
        rts

@L89A8:  cpx     #$05
        bcc     @L899F
        bcs     @L89A1
@L89AE:  cpx     #$01
        bcc     @L899F
        cpx     #$04
        bcc     @L89A1
        bcs     @L899F
@L89B8:  cpx     #$02
        bcc     @L89A1
        cpx     #$07
        beq     @L89A1
        bne     @L899F
@L89C2:  cpx     #$03
        bcc     @L899F
        cpx     #$06
        bcc     @L89A1
        bcs     @L899F
; Interleaved pairs (read as +0 and +1). (dx, dy) pairs for directions 0-7, N clockwise
DirDeltaX:
        brk
        .byte   $FF,$01,$FF,$01,$00,$01,$01,$00
        .byte   $01,$FF,$01,$FF,$00,$FF,$FF
; A = direction, X = frame counter: frame $4A = A*4 + bit 1 of X, then draws as DrawMoverIfVisible
DrawMoverTwoFrames:
        asl     a
        asl     a
        sta     sprite_id
        txa
        lsr     a
        and     #$01
        clc
        adc     sprite_id
        sta     sprite_id
; If mover $0143 is inside the view ($51/$52), sets pixel position $4B/$4C from tile and fine offset and draws frame $4A (not mover 3 while $0571 is set)
DrawMoverIfVisible:
        lda     mover_x
        sec
        sbc     view_x
        bcs     @L89F7
        cmp     #$FD
        bcs     @L89FB
        bcc     @L8A45
@L89F7:  cmp     #$1B
        bcs     @L8A45
@L89FB:  lda     mover_y
        sec
        sbc     view_y
        bcs     @L8A09
        cmp     #$FD
        bcs     @L8A0D
        bcc     @L8A45
@L8A09:  cmp     #$18
        bcs     @L8A45
@L8A0D:  lda     mover_index
        asl     a
        tax
        lda     mover_x
        sec
        sbc     view_x
        clc
        adc     #$07
        asl     a
        asl     a
        asl     a
        clc
        adc     mover_fine,x
        sta     sprite_x
        lda     mover_y
        sec
        sbc     view_y
        clc
        adc     #$07
        asl     a
        asl     a
        asl     a
        clc
        adc     mover_fine+1,x
        sta     sprite_y
        lda     mover_index
        cmp     #$03
        bne     @L8A42
        lda     $0571
        bne     @L8A45
@L8A42:  jsr     DrawMoverMetasprite
@L8A45:  rts

; 56 bytes; nothing refers to it
UnusedMoverCode:
        tax
        lda     #$00
        sta     $4D
        lda     sprite_x
        clc
        adc     Mover5Frames,x
        cmp     #$38
        bcs     @L8A5B
        lda     $4D
        ora     #$01
        sta     $4D
@L8A5B:  lda     sprite_y
        clc
        adc     Mover5Frames,x
        cmp     #$38
        bcs     @L8A6D
        lda     $4D
        ora     #$02
        sta     $4D
        bne     @L8A7D
@L8A6D:  lda     sprite_y
        clc
        adc     Mover5Frames,x
        cmp     #$D9
        bcc     @L8A7D
        lda     $4D
        ora     #$04
        sta     $4D
@L8A7D:  rts

; Draws frame $4A of mover $0143 at $4B/$4C into oam_buffer, adding edge mask sprites; hangs if $0143 is 8 or more
DrawMoverMetasprite:
        lda     #$00
        sta     $4D
        lda     mover_index
        cmp     #$08
        bcc     @L8A8C
@L8A89:  jmp     @L8A89

@L8A8C:  asl     a
        tax
        lda     MoverFrameTablePtrs,x
        sta     $15
        lda     MoverFrameTablePtrs+1,x
        sta     $16
        lda     sprite_id
        asl     a
        tay
        lda     ($15),y
        tax
        iny
        lda     ($15),y
        sta     $16
        stx     $15
        dec     sprite_y
        ldx     oam_used
        ldy     #$00
@L8AAC:  stx     $17
        lda     ($15),y
        cmp     #$80
        beq     @L8B09
        iny
        clc
        adc     sprite_y
        cmp     #$30
        bcs     @L8AC4
@L8ABC:  iny
        iny
        iny
@L8ABF:  ldx     $17
        jmp     @L8AAC

@L8AC4:  cmp     #$38
        bcs     @L8ACF
        pha
        jsr     PutTopMaskSprite
        pla
        bne     @L8ADC
@L8ACF:  cmp     #$DE
        bcs     @L8ABC
        cmp     #$D6
        bcc     @L8ADC
        pha
        jsr     PutBottomMaskSprite
        pla
@L8ADC:  sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        clc
        adc     sprite_x
        cmp     #$31
        bcc     @L8ABF
        cmp     #$39
        bcs     @L8B02
        jsr     PutLeftMaskSprite
        jmp     @L8AAC

@L8B02:  sta     oam_buffer,x
        inx
        jmp     @L8AAC

@L8B09:  stx     oam_used
        rts

; Writes a tile-$AE behind-background sprite at Y=$DF before a sprite near the bottom edge. Tentative: hides the part outside the play area
PutBottomMaskSprite:
        lda     #$DF
        bne     L8B12
; Same as PutBottomMaskSprite but at Y=$2F for a sprite near the top edge
PutTopMaskSprite:
        lda     #$2F
L8B12:  pha
        tya
        and     #$FC
        ora     #$03
        tay
        pla
        sta     oam_buffer,x
        inx
        lda     #$AE
        sta     oam_buffer,x
        inx
        lda     #$20
        sta     oam_buffer,x
        inx
        lda     ($15),y
        clc
        adc     sprite_x
        sta     oam_buffer,x
        inx
        tya
        and     #$FC
        tay
        iny
        rts

; Turns the current OAM slot into a tile-$AE behind-background sprite at X=$2F and writes the real sprite in the next slot
PutLeftMaskSprite:
        dey
        lda     #$2F
        pha
        tya
        and     #$FC
        tay
        txa
        and     #$FC
        tax
        inx
        lda     #$AE
        sta     oam_buffer,x
        inx
        lda     #$20
        sta     oam_buffer,x
        inx
        pla
        sta     oam_buffer,x
        inx
        lda     ($15),y
        clc
        adc     sprite_y
        sta     oam_buffer,x
        inx
        iny
        lda     ($15),y
        sta     oam_buffer,x
        inx
        iny
        lda     ($15),y
        sta     oam_buffer,x
        inx
        iny
        lda     ($15),y
        clc
        adc     sprite_x
        sta     oam_buffer,x
        inx
        iny
        rts

; Direction 0-7 from $0506/$0507 to $0508/$0509; when equal returns $FF (mover 3 with Y=3: its own direction unless at the tile centre)
DirToTarget:
        lda     mover_x
        cmp     mover_target_x
        beq     @L8B97
        bcs     @L8BA7
        lda     mover_y
        cmp     mover_target_y
        beq     @L8B91
        bcc     @L8B94
        lda     #$01
        rts

@L8B91:  lda     #$02
        rts

@L8B94:  lda     #$03
        rts

@L8B97:  lda     mover_y
        cmp     mover_target_y
        beq     @L8BBA
        bcc     @L8BA4
        lda     #$00
        rts

@L8BA4:  lda     #$04
        rts

@L8BA7:  lda     mover_y
        cmp     mover_target_y
        beq     @L8BB4
        bcs     @L8BB7
        lda     #$05
        rts

@L8BB4:  lda     #$06
        rts

@L8BB7:  lda     #$07
        rts

@L8BBA:  cpy     #$03
        bne     @L8BD9
        lda     $0567
        and     #$02
        beq     @L8BCE
        lda     mover_fine+6
        cmp     #$04
        beq     @L8BD9
        beq     @L8BD5
@L8BCE:  lda     mover_fine+7
        cmp     #$04
        beq     @L8BD9
@L8BD5:  lda     $0567
        rts

@L8BD9:  lda     #$FF
        rts

; Returns a pseudo-random number 0-71 in A from frame_counter, $1C and rng_state (updates rng_state)
RandomBelow72:
        lda     frame_counter
        and     #$0F
        tax
        lda     rng_state
        lsr     a
        lsr     a
        bne     @L8BE9
        lda     #$24
@L8BE9:  sta     $15
@L8BEB:  adc     frame_counter
        adc     frame_mod8
        sta     rng_state
        dex
        bne     @L8BEB
@L8BF4:  cmp     #$48
        bcc     @L8BFE
        sec
        sbc     $15
        jmp     @L8BF4

@L8BFE:  rts

; Draws mover $0143 as one sprite at 2 pixels per map tile (origin $45,$3C); sets CHR bank 2 to $36
DrawMoverMapDot:
        lda     #$36
        sta     MMC5_CHR_BANK2
        lda     mover_index
        asl     a
        tax
        ldy     oam_used
        lda     mover_pos+1,x
        ldx     mover_index
        asl     a
        clc
        adc     #$3C
        adc     MapDotOffsetY,x
        sta     oam_buffer,y
        iny
        ldx     mover_index
        lda     MapDotTiles,x
        sta     oam_buffer,y
        iny
        lda     MapDotAttrs,x
        sta     oam_buffer,y
        iny
        lda     mover_index
        asl     a
        tax
        lda     mover_pos,x
        ldx     mover_index
        asl     a
        clc
        adc     #$45
        adc     MapDotOffsetX,x
        sta     oam_buffer,y
        iny
        sty     oam_used
        rts

; Tile for each mover's map dot
MapDotTiles:
        .byte   $A9,$AA,$AB,$AC,$BD,$AD
; Attribute byte for each mover's map dot
MapDotAttrs:
        .byte   $01,$02,$03,$00,$03,$02
; Y adjustment for each mover's map dot
MapDotOffsetY:
        .byte   $04,$04,$04,$04,$04,$FC
; X adjustment for each mover's map dot
MapDotOffsetX:
        .byte   $04,$04,$04,$04,$04,$FC
; Saves tmp0-tmp5 and far-calls bank $0B $BD74 with map X,Y: puts tile $E7 (1 in 4: $E6) there. Tentative: the explosion that turns to rubble
StartBlastAtXY:
        lda     tmp0
        pha
        lda     tmp0+1
        pha
        lda     tmp2
        pha
        lda     tmp2+1
        pha
        lda     tmp4
        pha
        lda     tmp4+1
        pha
        farcall ExplodeTileAt, $00, $FB
        pla
        sta     tmp4+1
        pla
        sta     tmp4
        pla
        sta     tmp2+1
        pla
        sta     tmp2
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        rts

; Draws bank $0F metasprite $4E at X=$4F, Y=$50 into oam_buffer (tail of UpdateCursorSprite)
DrawCursorMetasprite:
        ldx     $4E
        lda     MetaspritePtrLo,x
        sta     $15
        lda     MetaspritePtrHi,x
        sta     $16
        dec     $50
        ldx     oam_used
        ldy     #$00
@L8C9C:  lda     ($15),y
        cmp     #$80
        beq     @L8CC5
        iny
        clc
        adc     $50
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        sta     oam_buffer,x
        inx
        lda     ($15),y
        iny
        clc
        adc     $4F
        sta     oam_buffer,x
        inx
        jmp     @L8C9C

@L8CC5:  stx     oam_used
        rts

; Called by Nmi: sets the sprite position $4E-$50 from $BA/$BB and the tile from $B7
UpdateCursorSprite:
        lda     menu_request
        bne     @L8CD1
        lda     cursor_on_map
        bne     @L8CE0
@L8CD1:  lda     #$00
        sta     $4E
        lda     cursor_x
        sta     $4F
        lda     cursor_y
        sta     $50
        jmp     DrawCursorMetasprite

@L8CE0:  ldx     tool
        lda     CursorMetasprites,x
        cpx     #$0C
        bne     @L8CEC
        clc
        adc     tool0C_variant
@L8CEC:  sta     $4E
        lda     cursor_x
        and     #$F8
        sta     $4F
        lda     cursor_y
        and     #$F8
        sta     $50
        jmp     DrawCursorMetasprite

; A lone rts between two routines
UnusedRts:
        rts

; Every frame: CHR banks 2-3 by era (before 1950, 1950-1999, 2000-2049, 2050 on)
SetEraChrBanks:
        ldx     #$00
        lda     sim_year
        sec
        sbc     #$9E
        sta     $15
        lda     sim_year+1
        sbc     #$07
        sta     $16
        bcc     @L8D25
@L8D11:  inx
        cpx     #$03
        bcs     @L8D25
        lda     $15
        sec
        sbc     #$32
        sta     $15
        lda     $16
        sbc     #$00
        sta     $16
        bcs     @L8D11
@L8D25:  lda     EraChrBanks,x
        sta     MMC5_CHR_BANK2
        tax
        inx
        stx     MMC5_CHR_BANK3
        rts

; $38, $3A, $3C, $3E; the next bank up goes in CHR bank 3
EraChrBanks:
        .byte   $38,$3A,$3C,$3E
; Interleaved pairs (read as +0 and +1). Pointer per mover (0-5) to its list of frame metasprite pointers
MoverFrameTablePtrs:
        .byte   $41,$8D,$B1,$8D,$91,$8D,$81,$8D
        .byte   $E3,$8D,$D1,$8D,$67,$96,$7C,$96
        .byte   $91,$96,$A6,$96,$B7,$97,$C8,$97
        .byte   $D9,$97,$EA,$97,$BB,$96,$D0,$96
        .byte   $E5,$96,$FA,$96,$FB,$97,$0C,$98
        .byte   $1D,$98,$2E,$98,$0F,$97,$24,$97
        .byte   $39,$97,$4E,$97,$3F,$98,$50,$98
        .byte   $61,$98,$72,$98,$63,$97,$78,$97
        .byte   $8D,$97,$A2,$97,$83,$98,$94,$98
        .byte   $A5,$98,$B6,$98,$D7,$98,$E0,$98
        .byte   $F1,$98,$FA,$98,$D7,$98,$E0,$98
        .byte   $F1,$98,$FA,$98,$0B,$99,$1C,$99
        .byte   $39,$99,$56,$99,$77,$99,$88,$99
        .byte   $A9,$99,$C6,$99,$E3,$99,$F8,$99
        .byte   $11,$9A,$26,$9A,$43,$9A,$58,$9A
        .byte   $75,$9A,$8A,$9A,$A3,$9A,$C4,$9A
        .byte   $E9,$9A,$0A,$9B,$2F,$9B,$50,$9B
        .byte   $75,$9B,$96,$9B,$75,$9B,$BB,$9B
        .byte   $D8,$9B,$E9,$9B,$E9,$9A,$F6,$9B
        .byte   $13,$9C,$24,$9C,$31,$9C,$4E,$9C
        .byte   $6B,$9C,$88,$9C,$A5,$9C,$C2,$9C
        .byte   $DF,$9C,$FC,$9C,$19,$9D,$C3,$8F
        .byte   $10,$90,$59,$90,$A2,$90,$59,$93
        .byte   $A2,$93,$E7,$93,$30,$94,$59,$92
        .byte   $96,$92,$D7,$92,$18,$93,$EB,$90
        .byte   $28,$91,$65,$91,$A6,$91,$2E,$96
        .byte   $E7,$91,$FD,$95,$18,$92,$A2,$94
        .byte   $79,$94,$70,$8E,$3B,$8E,$14,$95
        .byte   $E2,$8E,$D7,$94,$A5,$8E,$5D,$8F
        .byte   $92,$8F,$5D,$8F,$92,$8F,$49,$95
        .byte   $7E,$95,$49,$95,$7E,$95,$A7,$95
        .byte   $D4,$95,$A7,$95,$D4,$95,$0B,$8F
        .byte   $38,$8F,$0B,$8F,$38,$8F,$FA,$79
        .byte   $01,$F8,$F2,$78,$01,$F8,$01,$7A
        .byte   $01,$01,$F9,$6B,$01,$09,$F9,$6A
        .byte   $01,$01,$10,$68,$02,$F8,$08,$67
        .byte   $02,$FB,$00,$66,$02,$00,$00,$65
        .byte   $02,$F8,$F8,$56,$02,$00,$F8,$55
        .byte   $02,$F8,$F0,$46,$02,$00,$F0,$45
        .byte   $02,$F8,$80,$FF,$5A,$01,$FF,$F7
        .byte   $4A,$01,$01,$FF,$79,$41,$0A,$F7
        .byte   $78,$41,$0A,$FA,$69,$02,$10,$12
        .byte   $68,$02,$F8,$0A,$67,$02,$FA,$02
        .byte   $59,$02,$08,$02,$58,$02,$00,$02
        .byte   $57,$02,$F8,$FA,$49,$02,$08,$FA
        .byte   $48,$02,$00,$FA,$47,$02,$F8,$80
        .byte   $FE,$73,$01,$03,$F6,$72,$01,$03
        .byte   $E6,$62,$01,$04,$E6,$62,$01,$FC
        .byte   $EE,$71,$01,$04,$EE,$70,$01,$FC
        .byte   $E8,$52,$02,$02,$FE,$43,$02,$12
        .byte   $FE,$42,$02,$0A,$00,$61,$02,$02
        .byte   $00,$60,$02,$FA,$F8,$51,$02,$02
        .byte   $F8,$50,$02,$FA,$F0,$41,$02,$02
        .byte   $F0,$40,$02,$FA,$80,$00,$75,$01
        .byte   $07,$00,$74,$01,$FF,$F0,$76,$01
        .byte   $02,$F8,$77,$01,$02,$FC,$43,$02
        .byte   $13,$FC,$42,$02,$0B,$00,$64,$02
        .byte   $03,$00,$63,$02,$FB,$F8,$54,$02
        .byte   $03,$F8,$53,$02,$FB,$80,$EF,$76
        .byte   $01,$00,$F0,$5B,$02,$00,$ED,$7E
        .byte   $01,$0B,$F8,$7E,$81,$08,$E9,$7E
        .byte   $01,$02,$F7,$78,$01,$F8,$F8,$4D
        .byte   $02,$00,$F8,$4C,$02,$F8,$EF,$77
        .byte   $01,$08,$EF,$75,$01,$F8,$F0,$44
        .byte   $02,$F8,$80,$EB,$7E,$01,$04,$F9
        .byte   $7F,$01,$09,$F0,$4F,$01,$08,$F8
        .byte   $78,$01,$F8,$F9,$4E,$02,$00,$F0
        .byte   $76,$01,$00,$F0,$75,$01,$F8,$F1
        .byte   $45,$02,$00,$F1,$44,$02,$F8,$80
        .byte   $F5,$4E,$81,$05,$02,$4E,$41,$F9
        .byte   $00,$7D,$01,$00,$F8,$6D,$01,$00
        .byte   $F8,$6C,$01,$F8,$F0,$5D,$01,$00
        .byte   $F0,$5C,$01,$F8,$00,$72,$02,$FB
        .byte   $F8,$55,$02,$00,$F8,$54,$02,$F8
        .byte   $F0,$45,$02,$00,$F0,$44,$02,$F8
        .byte   $F8,$40,$02,$F0,$80,$FE,$4E,$41
        .byte   $EF,$F0,$5C,$01,$F7,$F8,$4F,$C1
        .byte   $05,$00,$4F,$01,$F8,$00,$7D,$01
        .byte   $FF,$F8,$6D,$01,$FF,$F8,$6C,$01
        .byte   $F7,$F0,$5D,$01,$FF,$F8,$4D,$02
        .byte   $FF,$F8,$4C,$02,$F7,$F0,$4A,$02
        .byte   $F7,$F0,$45,$02,$FF,$80,$11,$43
        .byte   $42,$06,$FE,$7B,$01,$08,$FE,$7A
        .byte   $01,$00,$F6,$6B,$01,$08,$F6,$6A
        .byte   $01,$00,$EE,$5B,$01,$08,$EE,$5A
        .byte   $01,$00,$0F,$76,$02,$00,$0F,$75
        .byte   $02,$F8,$07,$71,$02,$00,$07,$70
        .byte   $02,$F8,$FF,$62,$02,$08,$FF,$61
        .byte   $02,$00,$FF,$60,$02,$F9,$F7,$52
        .byte   $02,$08,$F7,$51,$02,$00,$F7,$50
        .byte   $02,$F9,$EF,$42,$02,$08,$EF,$41
        .byte   $02,$00,$80,$12,$43,$42,$FE,$00
        .byte   $7D,$01,$08,$00,$7C,$01,$00,$F8
        .byte   $6D,$01,$08,$F8,$6C,$01,$00,$F0
        .byte   $5D,$01,$08,$F0,$5C,$01,$00,$08
        .byte   $74,$02,$00,$10,$56,$02,$F8,$08
        .byte   $73,$02,$F8,$00,$63,$02,$F8,$F8
        .byte   $53,$02,$F8,$00,$65,$02,$08,$00
        .byte   $64,$02,$00,$F8,$55,$02,$08,$F8
        .byte   $54,$02,$00,$F0,$45,$02,$08,$F0
        .byte   $44,$02,$00,$80,$11,$43,$02,$F2
        .byte   $FE,$7F,$01,$08,$FE,$7E,$01,$00
        .byte   $F6,$6F,$01,$08,$F6,$6E,$01,$00
        .byte   $EE,$5F,$01,$08,$EE,$5E,$01,$00
        .byte   $0F,$79,$02,$F7,$07,$78,$02,$00
        .byte   $07,$77,$02,$F8,$FF,$67,$02,$F8
        .byte   $F7,$57,$02,$F8,$FF,$69,$02,$08
        .byte   $FF,$68,$02,$00,$F7,$59,$02,$08
        .byte   $F7,$58,$02,$00,$EF,$49,$02,$08
        .byte   $EF,$48,$02,$00,$80,$11,$43,$02
        .byte   $F8,$00,$7D,$01,$08,$00,$7C,$01
        .byte   $00,$F8,$6D,$01,$08,$F8,$6C,$01
        .byte   $00,$F0,$5D,$01,$08,$F0,$5C,$01
        .byte   $00,$10,$79,$02,$FC,$08,$47,$02
        .byte   $00,$08,$56,$02,$F8,$00,$63,$02
        .byte   $F8,$F8,$53,$02,$F8,$00,$65,$02
        .byte   $08,$00,$64,$02,$00,$F8,$55,$02
        .byte   $08,$F8,$54,$02,$00,$F0,$45,$02
        .byte   $08,$F0,$44,$02,$00,$80,$F7,$74
        .byte   $01,$FF,$F7,$73,$01,$F7,$EF,$72
        .byte   $01,$07,$EF,$71,$01,$FF,$EF,$70
        .byte   $01,$F7,$F8,$53,$02,$10,$F0,$43
        .byte   $02,$10,$00,$61,$02,$00,$00,$60
        .byte   $02,$F8,$FC,$52,$02,$08,$F8,$51
        .byte   $02,$00,$F8,$50,$02,$F8,$F4,$42
        .byte   $02,$08,$F0,$41,$02,$00,$F0,$40
        .byte   $02,$F8,$80,$F7,$7A,$01,$07,$F7
        .byte   $79,$01,$00,$F7,$78,$01,$F8,$EF
        .byte   $77,$01,$08,$EF,$76,$01,$00,$EF
        .byte   $75,$01,$F8,$FB,$62,$02,$10,$00
        .byte   $66,$02,$08,$00,$65,$02,$00,$00
        .byte   $64,$02,$F8,$F8,$56,$02,$08,$F8
        .byte   $55,$02,$00,$F8,$54,$02,$F8,$F0
        .byte   $45,$02,$00,$F0,$44,$02,$F8,$80
        .byte   $F7,$7D,$01,$07,$F7,$7C,$01,$FF
        .byte   $F7,$7B,$01,$F7,$EF,$6C,$01,$07
        .byte   $EF,$6B,$01,$FF,$EF,$6A,$01,$F7
        .byte   $FA,$46,$02,$10,$02,$49,$02,$10
        .byte   $00,$69,$02,$08,$00,$68,$02,$00
        .byte   $00,$67,$02,$F8,$F8,$59,$02,$08
        .byte   $F8,$58,$02,$00,$F8,$57,$02,$F8
        .byte   $F0,$48,$02,$00,$F0,$47,$02,$F8
        .byte   $80,$FA,$46,$02,$18,$F7,$7A,$01
        .byte   $07,$F7,$79,$01,$00,$F7,$78,$01
        .byte   $F8,$EF,$77,$01,$08,$EF,$76,$01
        .byte   $00,$EF,$75,$01,$F8,$F8,$4B,$02
        .byte   $10,$00,$5A,$02,$08,$F8,$4A,$02
        .byte   $08,$00,$65,$02,$00,$00,$64,$02
        .byte   $F8,$F8,$55,$02,$00,$F8,$54,$02
        .byte   $F8,$F0,$45,$02,$00,$F0,$44,$02
        .byte   $F8,$80,$EB,$5D,$01,$FE,$F4,$4F
        .byte   $01,$06,$F3,$4E,$01,$FE,$E8,$4D
        .byte   $02,$F8,$F8,$5C,$02,$00,$F8,$5B
        .byte   $02,$F8,$F0,$4C,$02,$00,$F0,$4B
        .byte   $02,$F8,$FB,$43,$02,$10,$FB,$42
        .byte   $02,$08,$00,$61,$02,$02,$00,$60
        .byte   $02,$FA,$80,$05,$7C,$01,$00,$FD
        .byte   $6C,$01,$03,$00,$7F,$02,$08,$F3
        .byte   $7D,$01,$09,$F3,$7B,$01,$01,$12
        .byte   $6D,$02,$00,$F0,$6D,$02,$10,$01
        .byte   $57,$02,$F8,$FA,$47,$02,$F8,$00
        .byte   $7E,$02,$00,$F8,$6F,$02,$08,$F8
        .byte   $6E,$02,$00,$F0,$5F,$02,$08,$F0
        .byte   $5E,$02,$00,$10,$68,$02,$F9,$08
        .byte   $67,$02,$FB,$80,$03,$59,$01,$00
        .byte   $FB,$49,$01,$00,$03,$7B,$01,$08
        .byte   $FB,$6B,$01,$08,$F3,$5B,$01,$08
        .byte   $EA,$42,$02,$09,$EA,$41,$02,$01
        .byte   $02,$72,$02,$06,$02,$71,$02,$FE
        .byte   $FA,$62,$02,$06,$FA,$61,$02,$FE
        .byte   $F2,$52,$02,$06,$F2,$51,$02,$FE
        .byte   $02,$70,$02,$F6,$FA,$60,$02,$F6
        .byte   $80,$F1,$5C,$01,$01,$00,$7D,$01
        .byte   $09,$00,$7C,$01,$01,$F8,$6D,$01
        .byte   $09,$F8,$6C,$01,$01,$F0,$5D,$01
        .byte   $09,$E0,$40,$02,$00,$E8,$50,$02
        .byte   $FD,$F0,$54,$02,$00,$F0,$53,$02
        .byte   $F8,$00,$75,$02,$08,$00,$74,$02
        .byte   $00,$00,$73,$02,$F8,$F8,$65,$02
        .byte   $08,$F8,$64,$02,$00,$F8,$63,$02
        .byte   $F8,$80,$03,$7F,$01,$09,$03,$7E
        .byte   $01,$01,$FB,$6F,$01,$09,$FB,$6E
        .byte   $01,$01,$F3,$5F,$01,$09,$F3,$5E
        .byte   $01,$01,$E9,$58,$02,$F6,$E9,$55
        .byte   $02,$FE,$F1,$57,$02,$00,$F1,$56
        .byte   $02,$F8,$01,$78,$02,$08,$01,$77
        .byte   $02,$00,$01,$76,$02,$F8,$F9,$68
        .byte   $02,$08,$F9,$67,$02,$00,$F9,$66
        .byte   $02,$F8,$80,$F1,$5C,$01,$01,$00
        .byte   $7D,$01,$09,$00,$7C,$01,$01,$F8
        .byte   $6D,$01,$09,$F8,$6C,$01,$01,$F0
        .byte   $5D,$01,$09,$E0,$69,$02,$FE,$E8
        .byte   $6A,$02,$00,$F0,$7A,$02,$00,$F0
        .byte   $79,$02,$F8,$00,$75,$02,$08,$00
        .byte   $74,$02,$00,$00,$73,$02,$F8,$F8
        .byte   $65,$02,$08,$F8,$64,$02,$00,$F8
        .byte   $63,$02,$F8,$80,$F8,$75,$01,$09
        .byte   $F8,$74,$01,$01,$F8,$73,$01,$F8
        .byte   $F0,$72,$01,$09,$F0,$71,$01,$01
        .byte   $F0,$70,$01,$F9,$00,$54,$02,$E8
        .byte   $F8,$44,$02,$E8,$00,$60,$02,$F0
        .byte   $F8,$50,$02,$F0,$00,$62,$02,$00
        .byte   $00,$61,$02,$F8,$F8,$53,$02,$08
        .byte   $F8,$52,$02,$00,$F8,$51,$02,$F8
        .byte   $F0,$43,$02,$08,$F0,$42,$02,$00
        .byte   $F0,$41,$02,$F8,$80,$F8,$7B,$01
        .byte   $08,$F8,$7A,$01,$00,$F8,$79,$01
        .byte   $F8,$F0,$78,$01,$08,$F0,$77,$01
        .byte   $00,$F0,$76,$01,$F8,$00,$64,$02
        .byte   $E8,$00,$65,$02,$F0,$F8,$55,$02
        .byte   $F0,$00,$67,$02,$00,$00,$66,$02
        .byte   $F8,$F8,$58,$02,$08,$F8,$57,$02
        .byte   $00,$F8,$56,$02,$F8,$F0,$48,$02
        .byte   $08,$F0,$47,$02,$00,$F0,$46,$02
        .byte   $F8,$80,$F8,$6F,$01,$09,$F8,$6E
        .byte   $01,$01,$F8,$6D,$01,$F9,$F0,$7E
        .byte   $01,$09,$F0,$7D,$01,$01,$F0,$7C
        .byte   $01,$F9,$08,$68,$02,$E8,$00,$69
        .byte   $02,$E8,$00,$6A,$02,$F0,$F8,$5A
        .byte   $02,$F0,$00,$6C,$02,$00,$00,$6B
        .byte   $02,$F8,$F8,$5D,$02,$08,$F8,$5C
        .byte   $02,$00,$F8,$5B,$02,$F8,$F0,$4D
        .byte   $02,$08,$F0,$4C,$02,$00,$F0,$4B
        .byte   $02,$F8,$80,$F8,$7B,$01,$08,$F8
        .byte   $7A,$01,$00,$F8,$79,$01,$F8,$F0
        .byte   $78,$01,$08,$F0,$77,$01,$00,$F0
        .byte   $76,$01,$F8,$00,$68,$02,$E7,$FC
        .byte   $4A,$02,$E8,$00,$59,$02,$F0,$F8
        .byte   $49,$02,$F0,$00,$67,$02,$00,$00
        .byte   $66,$02,$F8,$F8,$58,$02,$08,$F8
        .byte   $57,$02,$00,$F8,$56,$02,$F8,$F0
        .byte   $48,$02,$08,$F0,$47,$02,$00,$F0
        .byte   $46,$02,$F8,$80,$F9,$4A,$01,$09
        .byte   $F9,$49,$01,$01,$FD,$6A,$41,$F9
        .byte   $F5,$5A,$41,$F9,$FF,$47,$02,$01
        .byte   $FF,$46,$02,$F9,$EF,$69,$02,$FC
        .byte   $E7,$59,$02,$FC,$F7,$45,$02,$01
        .byte   $F7,$44,$02,$F9,$80,$F6,$6C,$01
        .byte   $02,$F6,$6B,$01,$FA,$FD,$6A,$01
        .byte   $0A,$F5,$5A,$01,$0A,$F7,$48,$02
        .byte   $10,$EF,$69,$02,$F8,$E7,$59,$02
        .byte   $F8,$FF,$68,$02,$08,$FF,$67,$02
        .byte   $00,$FF,$66,$02,$F8,$F7,$58,$02
        .byte   $08,$F7,$57,$02,$00,$F7,$56,$02
        .byte   $F8,$80,$F5,$79,$01,$00,$F7,$78
        .byte   $01,$F8,$E5,$77,$01,$00,$E5,$77
        .byte   $01,$F8,$ED,$76,$01,$00,$ED,$75
        .byte   $01,$F8,$00,$50,$02,$E6,$FE,$60
        .byte   $02,$EE,$E8,$40,$01,$FE,$F0,$42
        .byte   $02,$FE,$F0,$41,$02,$F6,$00,$62
        .byte   $02,$FE,$00,$61,$02,$F6,$F8,$52
        .byte   $02,$FE,$F8,$51,$02,$F6,$80,$00
        .byte   $74,$01,$06,$00,$73,$01,$FE,$F8
        .byte   $72,$01,$FE,$F8,$71,$01,$F6,$F0
        .byte   $70,$01,$FE,$00,$50,$02,$E8,$FE
        .byte   $60,$02,$F0,$00,$65,$02,$08,$00
        .byte   $64,$02,$00,$00,$63,$02,$F8,$F8
        .byte   $55,$02,$08,$F8,$54,$02,$00,$F8
        .byte   $53,$02,$F8,$80,$EB,$7F,$01,$FA
        .byte   $FF,$7F,$81,$F9,$F0,$76,$01,$F8
        .byte   $00,$45,$02,$00,$F5,$40,$02,$F8
        .byte   $F8,$7B,$01,$08,$F8,$7A,$01,$00
        .byte   $F0,$78,$01,$08,$F0,$77,$01,$00
        .byte   $F8,$58,$02,$08,$F8,$57,$02,$00
        .byte   $F0,$48,$02,$08,$F0,$47,$02,$00
        .byte   $80,$EC,$4F,$81,$F9,$FF,$4F,$01
        .byte   $F9,$F1,$76,$01,$F8,$F1,$77,$01
        .byte   $00,$F9,$7B,$01,$08,$F9,$5E,$02
        .byte   $00,$F1,$4E,$02,$00,$F9,$5F,$02
        .byte   $08,$F1,$78,$01,$08,$F1,$48,$02
        .byte   $08,$80,$F3,$4F,$01,$0F,$F2,$4F
        .byte   $41,$FD,$00,$7D,$01,$09,$00,$7C
        .byte   $01,$01,$F8,$6D,$01,$09,$F8,$6C
        .byte   $01,$01,$F0,$5D,$01,$09,$00,$46
        .byte   $02,$00,$F8,$45,$02,$00,$F8,$43
        .byte   $02,$08,$00,$75,$02,$08,$80,$F1
        .byte   $4E,$41,$0E,$F1,$4E,$01,$FD,$F0
        .byte   $47,$01,$08,$00,$7D,$01,$08,$00
        .byte   $7C,$01,$00,$F8,$6D,$01,$08,$F8
        .byte   $6C,$01,$00,$F8,$44,$02,$FF,$00
        .byte   $75,$02,$07,$F8,$65,$02,$07,$80
        .byte   $F9,$4E,$01,$0C,$F9,$5F,$01,$04
        .byte   $F1,$4F,$01,$03,$FD,$6F,$02,$10
        .byte   $FE,$6E,$02,$08,$FE,$6D,$02,$00
        .byte   $F6,$5E,$02,$08,$F6,$5D,$02,$00
        .byte   $EE,$69,$02,$FC,$E6,$59,$02,$FC
        .byte   $FE,$66,$02,$F8,$F6,$56,$02,$F8
        .byte   $80,$EE,$4D,$01,$03,$F8,$4B,$01
        .byte   $F2,$F5,$4C,$01,$F9,$F7,$5C,$01
        .byte   $03,$F0,$7C,$02,$06,$F0,$7B,$02
        .byte   $FE,$F0,$7A,$02,$F6,$F8,$7F,$02
        .byte   $06,$F8,$7E,$02,$FE,$F8,$7D,$02
        .byte   $F6,$FF,$50,$02,$E6,$00,$62,$02
        .byte   $FE,$00,$61,$02,$F6,$FE,$60,$02
        .byte   $EE,$80,$FA,$18,$01,$F9,$FA,$19
        .byte   $01,$01,$02,$28,$01,$F9,$02,$29
        .byte   $01,$01,$0A,$2E,$01,$FD,$80,$FA
        .byte   $30,$01,$F9,$FA,$31,$01,$01,$02
        .byte   $08,$01,$F9,$02,$09,$01,$01,$0A
        .byte   $1E,$01,$FD,$80,$FA,$1C,$01,$F9
        .byte   $FA,$1D,$01,$01,$02,$2C,$01,$F9
        .byte   $02,$2D,$01,$01,$0A,$2E,$01,$FD
        .byte   $80,$FA,$1A,$01,$F9,$FA,$1B,$01
        .byte   $01,$02,$2A,$01,$F9,$02,$2B,$01
        .byte   $01,$0A,$1E,$01,$FD,$80,$FC,$3D
        .byte   $41,$EF,$F8,$33,$41,$F7,$F8,$32
        .byte   $41,$FF,$00,$0B,$41,$F7,$00,$0A
        .byte   $41,$FF,$80,$FC,$3A,$41,$EF,$F8
        .byte   $39,$41,$F7,$F8,$38,$41,$FF,$00
        .byte   $3C,$41,$F7,$00,$3B,$41,$FF,$80
        .byte   $FC,$3D,$41,$EF,$F8,$37,$41,$F7
        .byte   $F8,$36,$41,$FF,$00,$0F,$41,$F7
        .byte   $00,$0E,$41,$FF,$80,$FC,$3A,$41
        .byte   $EF,$F8,$35,$41,$F7,$F8,$34,$41
        .byte   $FF,$00,$0D,$41,$F7,$00,$0C,$41
        .byte   $FF,$80,$EF,$2E,$81,$FD,$F7,$28
        .byte   $81,$F9,$F7,$29,$81,$01,$FF,$18
        .byte   $81,$F9,$FF,$19,$81,$01,$80,$EF
        .byte   $1E,$81,$FD,$F7,$08,$81,$F9,$F7
        .byte   $09,$81,$01,$FF,$30,$81,$F9,$FF
        .byte   $31,$81,$01,$80,$EF,$2E,$81,$FD
        .byte   $F7,$2C,$81,$F9,$F7,$2D,$81,$01
        .byte   $FF,$1C,$81,$F9,$FF,$1D,$81,$01
        .byte   $80,$EF,$1E,$81,$FD,$F7,$2A,$81
        .byte   $F9,$F7,$2B,$81,$01,$FF,$1A,$81
        .byte   $F9,$FF,$1B,$81,$01,$80,$F8,$32
        .byte   $01,$FA,$F8,$33,$01,$02,$00,$0A
        .byte   $01,$FA,$00,$0B,$01,$02,$FC,$3D
        .byte   $01,$0A,$80,$F8,$38,$01,$FA,$F8
        .byte   $39,$01,$02,$00,$3B,$01,$FA,$00
        .byte   $3C,$01,$02,$FC,$3A,$01,$0A,$80
        .byte   $F8,$36,$01,$FA,$F8,$37,$01,$02
        .byte   $00,$0E,$01,$FA,$00,$0F,$01,$02
        .byte   $FC,$3D,$01,$0A,$80,$F8,$34,$01
        .byte   $FA,$F8,$35,$01,$02,$00,$0C,$01
        .byte   $FA,$00,$0D,$01,$02,$FC,$3A,$01
        .byte   $0A,$80,$FA,$11,$41,$F7,$FA,$10
        .byte   $41,$FF,$02,$21,$41,$F7,$02,$20
        .byte   $41,$FF,$80,$FA,$13,$41,$F7,$FA
        .byte   $12,$41,$FF,$02,$23,$41,$F7,$02
        .byte   $22,$41,$FF,$80,$FA,$15,$41,$F7
        .byte   $FA,$14,$41,$FF,$02,$25,$41,$F7
        .byte   $02,$24,$41,$FF,$80,$FA,$17,$41
        .byte   $F7,$FA,$16,$41,$FF,$02,$27,$41
        .byte   $F7,$02,$26,$41,$FF,$80,$F7,$21
        .byte   $C1,$F7,$F7,$20,$C1,$FF,$FF,$11
        .byte   $C1,$F7,$FF,$10,$C1,$FF,$80,$F7
        .byte   $23,$C1,$F7,$F7,$22,$C1,$FF,$FF
        .byte   $13,$C1,$F7,$FF,$12,$C1,$FF,$80
        .byte   $F7,$25,$C1,$F7,$F7,$24,$C1,$FF
        .byte   $FF,$15,$C1,$F7,$FF,$14,$C1,$FF
        .byte   $80,$F7,$27,$C1,$F7,$F7,$26,$C1
        .byte   $FF,$FF,$17,$C1,$F7,$FF,$16,$C1
        .byte   $FF,$80,$F7,$20,$81,$FA,$F7,$21
        .byte   $81,$02,$FF,$10,$81,$FA,$FF,$11
        .byte   $81,$02,$80,$F7,$22,$81,$FA,$F7
        .byte   $23,$81,$02,$FF,$12,$81,$FA,$FF
        .byte   $13,$81,$02,$80,$F7,$24,$81,$FA
        .byte   $F7,$25,$81,$02,$FF,$14,$81,$FA
        .byte   $FF,$15,$81,$02,$80,$F7,$26,$81
        .byte   $FA,$F7,$27,$81,$02,$FF,$16,$81
        .byte   $FA,$FF,$17,$81,$02,$80,$FA,$10
        .byte   $01,$FA,$FA,$11,$01,$02,$02,$20
        .byte   $01,$FA,$02,$21,$01,$02,$80,$FA
        .byte   $12,$01,$FA,$FA,$13,$01,$02,$02
        .byte   $22,$01,$FA,$02,$23,$01,$02,$80
        .byte   $FA,$14,$01,$FA,$FA,$15,$01,$02
        .byte   $02,$24,$01,$FA,$02,$25,$01,$02
        .byte   $80,$FA,$16,$01,$FA,$FA,$17,$01
        .byte   $02,$02,$26,$01,$FA,$02,$27,$01
        .byte   $02,$80
; (dx, dy) pairs for directions 0-7, N clockwise; used by StepFineAxis (same values as DirDeltaX)
StepDirDelta:
        .byte   $00,$FF,$01,$FF,$01,$00,$01,$01
        .byte   $00,$01,$FF,$01,$FF,$00,$FF,$FF
        .byte   $F7,$82,$01,$02,$FF,$83,$01,$02
        .byte   $80,$F8,$85,$41,$FB,$F8,$84,$41
        .byte   $03,$00,$87,$41,$FB,$00,$86,$41
        .byte   $03,$80,$FD,$80,$01,$FA,$FD,$81
        .byte   $01,$02,$80,$F8,$84,$01,$F8,$F8
        .byte   $85,$01,$00,$00,$86,$01,$F8,$00
        .byte   $87,$01,$00,$80,$F0,$B4,$01,$FC
        .byte   $F8,$B5,$01,$FC,$00,$B6,$01,$FC
        .byte   $08,$B7,$01,$FC,$80,$F4,$C8,$41
        .byte   $FC,$F4,$C7,$41,$04,$FC,$CB,$41
        .byte   $F4,$FC,$CA,$41,$FC,$FC,$C9,$41
        .byte   $04,$04,$CD,$41,$F4,$04,$CC,$41
        .byte   $FC,$80,$F8,$BA,$41,$F2,$F8,$B9
        .byte   $41,$FA,$F8,$B8,$41,$02,$00,$BE
        .byte   $41,$F2,$00,$BD,$41,$FA,$00,$BC
        .byte   $41,$02,$00,$BB,$41,$0A,$80,$F6
        .byte   $C1,$41,$EF,$F6,$C0,$41,$F7,$F6
        .byte   $CF,$41,$FF,$FE,$C4,$41,$EF,$FE
        .byte   $C3,$41,$F7,$FE,$C2,$41,$FF,$06
        .byte   $C6,$41,$F7,$06,$C5,$41,$FF,$80
        .byte   $F2,$B0,$01,$FC,$FA,$B1,$01,$FC
        .byte   $02,$B2,$01,$FC,$0A,$B3,$01,$FC
        .byte   $80,$F6,$BF,$01,$F4,$F6,$C0,$01
        .byte   $FC,$F6,$C1,$01,$04,$FE,$C2,$01
        .byte   $F4,$FE,$C3,$01,$FC,$FE,$C4,$01
        .byte   $04,$06,$C5,$01,$F4,$06,$C6,$01
        .byte   $FC,$80,$F8,$B8,$01,$F0,$F8,$B9
        .byte   $01,$F8,$F8,$BA,$01,$00,$00,$BB
        .byte   $01,$E8,$00,$BC,$01,$F0,$00,$BD
        .byte   $01,$F8,$00,$BE,$01,$00,$80,$F7
        .byte   $C7,$01,$F4,$F7,$C8,$01,$FC,$FF
        .byte   $C9,$01,$F4,$FF,$CA,$01,$FC,$FF
        .byte   $CB,$01,$04,$07,$CC,$01,$FC,$07
        .byte   $CD,$01,$04,$80,$F0,$AF,$01,$FF
        .byte   $F8,$B4,$01,$F8,$F8,$B5,$01,$00
        .byte   $00,$B6,$01,$F8,$00,$B7,$01,$00
        .byte   $80,$F1,$C5,$41,$F7,$F1,$C4,$41
        .byte   $FF,$F9,$C7,$41,$F7,$F9,$C6,$41
        .byte   $FF,$01,$C9,$41,$F7,$01,$C8,$41
        .byte   $FF,$80,$F0,$B8,$41,$FA,$F8,$BA
        .byte   $41,$FA,$F8,$B9,$41,$02,$00,$BC
        .byte   $41,$FA,$00,$BB,$41,$02,$80,$F3
        .byte   $BE,$41,$F7,$F3,$BD,$41,$FF,$FB
        .byte   $C0,$41,$F7,$FB,$BF,$41,$FF,$03
        .byte   $C3,$41,$F7,$03,$C2,$41,$FF,$03
        .byte   $C1,$41,$07,$80,$F2,$AF,$01,$FF
        .byte   $FA,$B0,$01,$F8,$FA,$B1,$01,$00
        .byte   $02,$B2,$01,$F8,$02,$B3,$01,$00
        .byte   $80,$F3,$BF,$01,$FA,$F3,$BE,$01
        .byte   $02,$FB,$BF,$01,$FA,$FB,$C0,$01
        .byte   $02,$03,$C1,$01,$F2,$03,$C2,$01
        .byte   $FA,$03,$C3,$01,$02,$80,$F0,$B8
        .byte   $01,$FD,$F8,$B9,$01,$F5,$F8,$BA
        .byte   $01,$FD,$00,$BB,$01,$F5,$00,$BB
        .byte   $01,$FD,$80,$F1,$C4,$01,$F8,$F1
        .byte   $C5,$01,$00,$F9,$C6,$01,$F8,$F9
        .byte   $C7,$01,$00,$01,$C8,$01,$F8,$01
        .byte   $C9,$01,$00,$80,$F4,$A6,$03,$FC
        .byte   $FC,$A7,$03,$F4,$FC,$A8,$03,$FC
        .byte   $FC,$A9,$03,$04,$04,$AA,$03,$F4
        .byte   $04,$AB,$03,$FC,$04,$AC,$03,$04
        .byte   $0C,$AD,$00,$FC,$80,$F8,$9D,$03
        .byte   $F8,$F8,$9E,$03,$00,$F8,$9F,$03
        .byte   $08,$00,$A0,$03,$F8,$00,$A1,$03
        .byte   $00,$00,$A2,$03,$08,$08,$A3,$03
        .byte   $F8,$08,$A4,$03,$00,$08,$A5,$03
        .byte   $08,$80,$F4,$96,$43,$F4,$F4,$95
        .byte   $43,$FC,$FC,$9A,$43,$EC,$FC,$99
        .byte   $43,$F4,$FC,$98,$43,$FC,$FC,$97
        .byte   $43,$04,$04,$9C,$43,$F4,$04,$9B
        .byte   $43,$FC,$80,$F0,$A3,$83,$F0,$F0
        .byte   $A4,$83,$F8,$F0,$A5,$83,$00,$F8
        .byte   $A0,$83,$F0,$F8,$A1,$83,$F8,$F8
        .byte   $A2,$83,$00,$00,$9D,$83,$F0,$00
        .byte   $9E,$83,$F8,$00,$9F,$83,$00,$80
        .byte   $EC,$AD,$83,$FC,$F4,$AA,$83,$F4
        .byte   $F4,$AB,$83,$FC,$F4,$AC,$83,$04
        .byte   $FC,$A7,$83,$F4,$FC,$A8,$83,$FC
        .byte   $FC,$A9,$83,$04,$04,$A6,$83,$FC
        .byte   $80,$F0,$A5,$C3,$F8,$F0,$A4,$C3
        .byte   $00,$F0,$A3,$C3,$08,$F8,$A2,$C3
        .byte   $F8,$F8,$A1,$C3,$00,$F8,$A0,$C3
        .byte   $08,$00,$9F,$C3,$F8,$00,$9E,$C3
        .byte   $00,$00,$9D,$C3,$08,$80,$F4,$95
        .byte   $03,$FC,$F4,$96,$03,$04,$FC,$97
        .byte   $03,$F4,$FC,$98,$03,$FC,$FC,$99
        .byte   $03,$04,$FC,$9A,$03,$0C,$04,$9B
        .byte   $03,$FC,$04,$9C,$03,$04,$80,$F8
        .byte   $9F,$43,$F8,$F8,$9E,$43,$00,$F8
        .byte   $9D,$43,$08,$00,$A2,$43,$F8,$00
        .byte   $A1,$43,$00,$00,$A0,$43,$08,$08
        .byte   $A5,$43,$F8,$08,$A4,$43,$00,$08
        .byte   $A3,$43,$08,$80,$F4,$8E,$03,$FC
        .byte   $F4,$8F,$03,$04,$FC,$90,$03,$F4
        .byte   $FC,$91,$03,$FC,$FC,$92,$03,$04
        .byte   $04,$93,$03,$FC,$04,$94,$03,$04
        .byte   $80,$F8,$8A,$03,$F8,$F8,$8B,$03
        .byte   $00,$00,$8C,$03,$F8,$00,$8D,$03
        .byte   $00,$80,$F8,$88,$03,$FC,$FF,$88
        .byte   $83,$FC,$FC,$89,$03,$04,$80,$F4
        .byte   $8E,$43,$FC,$F4,$8F,$43,$F4,$FC
        .byte   $90,$43,$04,$FC,$91,$43,$FC,$FC
        .byte   $92,$43,$F4,$04,$93,$43,$FC,$04
        .byte   $94,$43,$F4,$80,$F8,$8A,$43,$00
        .byte   $F8,$8B,$43,$F8,$00,$8C,$43,$00
        .byte   $00,$8D,$43,$F8,$80,$F8,$88,$43
        .byte   $FC,$FF,$88,$C3,$FC,$FC,$89,$43
        .byte   $F4,$80,$E8,$4B,$01,$F5,$E8,$4C
        .byte   $01,$FD,$E8,$4D,$01,$05,$F0,$4E
        .byte   $01,$F5,$F0,$4F,$01,$FD,$F0,$50
        .byte   $01,$05,$F8,$51,$01,$FD,$80,$E8
        .byte   $52,$01,$F5,$E8,$53,$01,$FD,$E8
        .byte   $54,$01,$05,$F0,$55,$01,$F5,$F0
        .byte   $56,$01,$FD,$F0,$57,$01,$05,$F8
        .byte   $58,$01,$FD,$80,$E8,$59,$01,$F5
        .byte   $E8,$5A,$01,$FD,$E8,$5B,$01,$05
        .byte   $F0,$5C,$01,$F5,$F0,$5D,$01,$FD
        .byte   $F0,$5E,$01,$05,$F8,$5F,$01,$FD
        .byte   $80,$E8,$4B,$01,$F5,$E8,$4C,$01
        .byte   $FD,$E8,$4D,$01,$05,$F0,$60,$01
        .byte   $F5,$F0,$61,$01,$FD,$F0,$62,$01
        .byte   $05,$F8,$63,$01,$FD,$80,$E8,$52
        .byte   $01,$F5,$E8,$53,$01,$FD,$E8,$54
        .byte   $01,$05,$F0,$64,$01,$F5,$F0,$65
        .byte   $01,$FD,$F0,$66,$01,$05,$F8,$67
        .byte   $01,$FD,$80,$E8,$59,$01,$F5,$E8
        .byte   $5A,$01,$FD,$E8,$5B,$01,$05,$F0
        .byte   $68,$01,$F5,$F0,$69,$01,$FD,$F0
        .byte   $6A,$01,$05,$F8,$6B,$01,$FD,$80
        .byte   $E8,$4B,$01,$F5,$E8,$4C,$01,$FD
        .byte   $E8,$4D,$01,$05,$F0,$6C,$01,$F5
        .byte   $F0,$6D,$01,$FD,$F0,$6E,$01,$05
        .byte   $F8,$6F,$01,$FD,$80,$E8,$52,$01
        .byte   $F5,$E8,$53,$01,$FD,$E8,$54,$01
        .byte   $05,$F0,$70,$01,$F5,$F0,$71,$01
        .byte   $FD,$F0,$72,$01,$05,$F8,$73,$01
        .byte   $FD,$80,$E8,$59,$01,$F5,$E8,$5A
        .byte   $01,$FD,$E8,$5B,$01,$05,$F0,$74
        .byte   $01,$F5,$F0,$75,$01,$FD,$F0,$76
        .byte   $01,$05,$F8,$77,$01,$FD,$80
; Frame for each step of mover 5's 27-step cycle ($0145)
Mover5Frames:
        .byte   $00,$01,$02,$00,$01,$02,$00,$01
        .byte   $02,$03,$04,$05,$03,$04,$05,$03
        .byte   $04,$05,$06,$07,$08,$06,$07,$08
        .byte   $06,$07,$08
; CHR bank 1 for mover 4 by direction
Mover4ChrBanks:
        .byte   $44,$45,$46,$47
; CHR bank 1 for mover 4 by direction, when $06CA=0 and $014B=$20
Mover4ChrBanksAlt:
        .byte   $4D,$43,$4D,$43
; CHR bank 1 for SetMover4TurnChr
Mover4TurnChrBanks:
        .byte   $4D,$4D,$43,$43,$4D,$43,$4D,$43
; Interleaved pairs (read as +0 and +1). 8 big-endian pointers (high byte first) to mover 4's duration scripts, by direction (+8 when $06CA is set)
Mover4DurationPtrs:
        .byte   $9D,$71,$9D,$71,$9D,$71,$9D,$71
        .byte   $9D,$93,$9D,$93,$9D,$93,$9D,$93
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$04
        .byte   $06,$00,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$02,$02,$02,$02,$02,$02,$02
        .byte   $02,$04,$00
; Interleaved pairs (read as +0 and +1). 8 big-endian pointers to mover 4's frame scripts, same index as Mover4DurationPtrs
Mover4FramePtrs:
        .byte   $9D,$C4,$9D,$E5,$9E,$06,$9E,$27
        .byte   $9E,$48,$9E,$68,$9E,$88,$9E,$A8
        .byte   $04,$05,$06,$07,$04,$05,$06,$07
        .byte   $04,$05,$06,$07,$04,$05,$06,$07
        .byte   $04,$05,$06,$07,$04,$05,$06,$07
        .byte   $04,$05,$06,$07,$04,$05,$06,$07
        .byte   $10,$0C,$0D,$0E,$0F,$0C,$0D,$0E
        .byte   $0F,$0C,$0D,$0E,$0F,$0C,$0D,$0E
        .byte   $0F,$0C,$0D,$0E,$0F,$0C,$0D,$0E
        .byte   $0F,$0C,$0D,$0E,$0F,$0C,$0D,$0E
        .byte   $0F,$11,$08,$09,$0A,$0B,$08,$09
        .byte   $0A,$0B,$08,$09,$0A,$0B,$08,$09
        .byte   $0A,$0B,$08,$09,$0A,$0B,$08,$09
        .byte   $0A,$0B,$08,$09,$0A,$0B,$08,$09
        .byte   $0A,$0B,$12,$00,$01,$02,$03,$00
        .byte   $01,$02,$03,$00,$01,$02,$03,$00
        .byte   $01,$02,$03,$00,$01,$02,$03,$00
        .byte   $01,$02,$03,$00,$01,$02,$03,$00
        .byte   $01,$02,$03,$13,$20,$21,$20,$21
        .byte   $20,$21,$20,$21,$20,$21,$20,$21
        .byte   $20,$21,$20,$21,$20,$21,$20,$21
        .byte   $20,$21,$20,$21,$20,$21,$20,$21
        .byte   $20,$21,$20,$21,$28,$29,$28,$29
        .byte   $28,$29,$28,$29,$28,$29,$28,$29
        .byte   $28,$29,$28,$29,$28,$29,$28,$29
        .byte   $28,$29,$28,$29,$28,$29,$28,$29
        .byte   $28,$29,$28,$29,$24,$25,$24,$25
        .byte   $24,$25,$24,$25,$24,$25,$24,$25
        .byte   $24,$25,$24,$25,$24,$25,$24,$25
        .byte   $24,$25,$24,$25,$24,$25,$24,$25
        .byte   $24,$25,$24,$25,$1C,$1D,$1C,$1D
        .byte   $1C,$1D,$1C,$1D,$1C,$1D,$1C,$1D
        .byte   $1C,$1D,$1C,$1D,$1C,$1D,$1C,$1D
        .byte   $1C,$1D,$1C,$1D,$1C,$1D,$1C,$1D
        .byte   $1C,$1D,$1C,$1D
; Cursor metasprite (1-3) for each value of $B7; for $0C, $C9 is added
CursorMetasprites:
        .byte   $01,$01,$01,$01,$01,$02,$02,$02
        .byte   $02,$02,$03,$03,$03,$03
; Turn step (-1, 0, +1) indexed by goal direction*8 + current direction
TurnStepTable:
        .byte   $00,$FF,$FF,$FF,$FF,$01,$01,$01
        .byte   $01,$00,$FF,$FF,$FF,$FF,$01,$01
        .byte   $01,$01,$00,$FF,$FF,$FF,$FF,$01
        .byte   $01,$01,$01,$00,$FF,$FF,$FF,$FF
        .byte   $FF,$01,$01,$01,$00,$FF,$FF,$FF
        .byte   $FF,$FF,$01,$01,$01,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$01,$01,$01,$00,$FF
        .byte   $FF,$FF,$FF,$FF,$01,$01,$01,$00
        .byte   $00,$FF,$FF,$01,$01,$00,$FF,$FF
        .byte   $01,$01,$00,$FF,$FF,$01,$01,$00
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FE,$FD,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$00,$00,$02,$00,$10,$80
        .byte   $00,$00,$00,$00,$40,$00,$00,$00
        .byte   $00,$00,$00,$01,$00,$00,$00,$01
        .byte   $80,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$00,$01,$40,$00,$00,$00
        .byte   $00,$00,$00,$00,$10,$00,$00,$00
        .byte   $08,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FE,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$00,$00,$00,$94,$00,$40
        .byte   $00,$00,$00,$00,$40,$00,$00,$00
        .byte   $80,$00,$00,$00,$00,$00,$01,$00
        .byte   $20,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FD,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FE,$FF,$FF,$FF,$7F,$FF
        .byte   $FF,$FF
