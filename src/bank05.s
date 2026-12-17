; PRG bank $05 (8 KiB). Moving sprites and the cursor, run from the NMI.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export UpdateMovers, QueueAirCrash, MoverBit1, DrawCurrentMover
.export Mover1RunSequence, Mover1SeqFrames, StepMover, CheckMover1AtBase
.export MoverBit0, TurnMoverTowardGoal, MoverBit2, Mover2AtTarget
.export Mover2FollowPath, FindPathDir, DirMapOffsets, MoverBit3
.export Mover3AtTarget, Mover3ChooseDir, Mover3JunctionPicks
.export Mover3TrackTiles, Mover3StraightTrack, RemoveMover3, Mover3TurnBack
.export Mover3JmpAdvanceTarget, EdgeInwardDirs, Mover3TakeCurve
.export Mover3AdvanceTarget, Mover3CurveDir, Mover3OnCrossingTile
.export Mover3CrossingPicks, Mover3CanEnter, BlockCornerOffsets, MoverBit4
.export SetMover4Chr, SetMover4TurnChr, NextMover4Frame, StepMover4
.export Mover4AxisMasks, StartMover4, MoverBit5, StepMover5, LoadMoverPos
.export SaveMoverPos, StepFineAxis, PickRandomTarget, MapPtrAtMover
.export MapRowLo, MapRowHi, DirStaysOnMap, DirDeltaX, DrawMoverTwoFrames
.export DrawMoverIfVisible, UnusedMoverCode, DrawMoverMetasprite
.export PutBottomMaskSprite, PutTopMaskSprite, PutMaskSpriteAtY
.export PutLeftMaskSprite, DirToTarget, RandomBelow72, DrawMoverMapDot
.export MapDotTiles, MapDotAttrs, MapDotOffsetY, MapDotOffsetX
.export StartBlastAtXY, DrawCursorMetasprite, UpdateCursorSprite, UnusedRts
.export SetEraChrBanks, EraChrBanks, MoverFrameTablePtrs, StepDirDelta
.export Mover5Frames, Mover4ChrBanks, Mover4ChrBanksAlt, Mover4TurnChrBanks
.export Mover4DurationPtrs, Mover4FramePtrs, CursorMetasprites
.export TurnStepTable

; Labels other banks may use (they are auto-imported there).

.segment "BANK05"

; Called by Nmi: runs the handler for each object whose bit is set in $013E
UpdateMovers:
        lda     menu_request
        beq     @not_in_menu
        rts

@not_in_menu:
        lda     fixed_screen
        beq     @check_crash_request
        lda     #$50
        sta     oam_used
@check_crash_request:
        lda     air_crash_request
        beq     @run_movers
        jsr     QueueAirCrash
        lda     #$00
        sta     air_crash_request
@run_movers:
        jsr     SetEraChrBanks
        lda     movers_active
        and     #$02
        beq     @check_mover0
        jsr     MoverBit1
@check_mover0:
        lda     movers_active
        lsr     a
        bcc     @check_mover5
        jsr     MoverBit0
@check_mover5:
        lda     movers_active
        and     #$20
        beq     @check_mover4
        jsr     MoverBit5
@check_mover4:
        lda     movers_active
        and     #$10
        beq     @check_mover3
        jsr     MoverBit4
@check_mover3:
        lda     movers_active
        and     #$08
        beq     @check_mover2
        jsr     MoverBit3
@check_mover2:
        lda     movers_active
        and     #$04
        beq     @check_collision
        jsr     MoverBit2
@check_collision:
        lda     movers_active
        and     #$03
        cmp     #$03
        bne     @done
        lda     mover_pos
        cmp     mover_pos+2
        bne     @done
        lda     mover_pos+1
        cmp     mover_pos+3
        bne     @done
        jsr     QueueAirCrash
@done:  rts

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

; Called by UpdateMovers for bit 1 (the plane): runs its timed sequence if on, else on frame_mod8 = 1 turns or heads for its target; then draws
MoverBit1:
        lda     #$01
        sta     mover_index
        jsr     LoadMoverPos
        bit     mover1_sequence
        bpl     @not_in_sequence
        jmp     Mover1RunSequence

@not_in_sequence:
        ldx     frame_mod8
        cpx     mover_index
        bne     @draw
        lda     mover_turn_step+1
        beq     @head_to_target
        jmp     TurnMoverTowardGoal

@head_to_target:
        jsr     DirToTarget
        cmp     #$FF
        bne     @step
        jsr     PickRandomTarget
        jmp     @done

@step:  sta     mover_dir+1
        jsr     StepMover
        jsr     CheckMover1AtBase
@draw:  jmp     DrawCurrentMover

@done:  rts

; Shared tail of all six MoverBitN handlers: picks the frame for mover $0143 and draws it (a dot when $012D is set), then saves its position (mover 4: calls StartBlastAtXY instead)
DrawCurrentMover:
        ldx     fixed_screen
        beq     @draw_sprite
        jsr     DrawMoverMapDot
        jmp     SaveMoverPos

@draw_sprite:
        ldy     mover_index
        beq     @mover0
        cpy     #$02
        beq     @mover2
        cpy     #$04
        beq     @mover4
        cpy     #$05
        beq     @mover5
@frame_by_dir:
        lda     mover_dir,y
@draw_frame:
        sta     sprite_id
        jsr     DrawMoverIfVisible
        jmp     SaveMoverPos

@mover0:lda     mover_dir
        ldx     frame_mod16
        jsr     DrawMoverTwoFrames
        jmp     SaveMoverPos

@mover4:lda     mover4_frame
        sta     sprite_id
        jsr     DrawMoverIfVisible
        ldx     mover_x
        ldy     mover_y
        jmp     StartBlastAtXY

@mover2:lda     sim_year
        sec
        sbc     #$9E
        lda     sim_year+1
        sbc     #$07
        bcs     @frame_by_dir
        lda     mover_dir,y
        clc
        adc     #$08
        bne     @draw_frame
@mover5:ldx     mover5_step
        lda     Mover5Frames,x
        jmp     @draw_frame

; MoverBit1 while $0146 bit 7 is set: steps on its frame, every $20 frames moves to the next Mover1SeqFrames entry (turns to direction 6 at entry 4), ends the sequence at 0, then draws
Mover1RunSequence:
        ldx     frame_mod8
        cpx     mover_index
        bne     @no_step
        jsr     StepMover
@no_step:
        dec     mover1_seq_timer
        bne     @pick_frame
        lda     #$20
        sta     mover1_seq_timer
        lda     mover1_sequence
        and     #$7F
        sec
        sbc     #$01
        beq     @sequence_over
        ora     #$80
        sta     mover1_sequence
        cmp     #$84
        bne     @step
        lda     #$06
        sta     mover_dir+1
@step:  jsr     StepMover
@pick_frame:
        lda     mover1_sequence
        and     #$7F
        tax
        lda     Mover1SeqFrames,x
        bne     @set_frame
@sequence_over:
        sta     mover1_sequence
        lda     #$08
@set_frame:
        sta     sprite_id
        ldx     fixed_screen
        beq     @draw_sprite
        jsr     DrawMoverMapDot
        jmp     SaveMoverPos

@draw_sprite:
        jsr     DrawMoverIfVisible
        jmp     SaveMoverPos

; Frame numbers for mover 1's timed sequence, indexed by the low bits of $0146 (0 = sequence over)
Mover1SeqFrames:
        .byte   $00,$08,$09,$0A,$0B,$0F,$0E,$0D
        .byte   $0C
; Moves mover $0143 one pixel in its direction ($0564+index), both axes, through StepFineAxis
StepMover:
        ldy     mover_index
        lda     mover_dir,y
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

; If mover 1 heads in direction 1-3 and stands on airport_pos, starts its sequence ($0146=$88, $0147=$20) and turns it east
CheckMover1AtBase:
        lda     mover_dir+1
        beq     @done
        cmp     #$04
        bcs     @done
        lda     mover_pos+2
        cmp     airport_pos
        bne     @done
        lda     mover_pos+3
        cmp     airport_pos+1
        bne     @done
        lda     #$88
        sta     mover1_sequence
        lda     #$20
        sta     mover1_seq_timer
        lda     #$02
        sta     mover_dir+1
@done:  rts

; Called by UpdateMovers for bit 0 (the helicopter): on frame_mod8 = 0 turns or steps toward its target, picking a random new one on arrival; then draws
MoverBit0:
        lda     #$00
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @draw
        lda     mover_turn_step
        beq     @head_to_target
        jmp     TurnMoverTowardGoal

@head_to_target:
        jsr     DirToTarget
        cmp     #$FF
        bne     @step
        jmp     PickRandomTarget

@step:  sta     mover_dir
        jsr     StepMover
@draw:  jmp     DrawCurrentMover

; Shared tail: turns mover $0143 one step ($056C+index) toward its goal direction ($0568+index), clears the step when there, then draws it
TurnMoverTowardGoal:
        ldy     mover_index
        lda     mover_turn_step,y
        clc
        adc     mover_dir,y
        and     #$07
        sta     mover_dir,y
        cmp     mover_goal_dir,y
        bne     @draw
        lda     #$00
        sta     mover_turn_step,y
@draw:  jmp     DrawCurrentMover

; Called by UpdateMovers for bit 2 (the boat, never started): turns it, or loops on Mover2AtTarget then Mover2FollowPath; then draws
MoverBit2:
        lda     #$02
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @draw
        lda     mover_turn_step+2
        beq     @wait_at_target
        jmp     TurnMoverTowardGoal

@wait_at_target:
        jsr     Mover2AtTarget
        cmp     #$FF
        bne     @wait_at_target
        jsr     Mover2FollowPath
@draw:  jmp     DrawCurrentMover

; Returns A=$FF when mover 2 is centred (fine offsets 4,4) on its target tile, else its direction $0566
Mover2AtTarget:
        lda     mover_fine+4
        cmp     #$04
        bne     @not_there
        lda     mover_fine+5
        cmp     #$04
        bne     @not_there
        lda     mover_x
        cmp     mover_target+4
        bne     @not_there
        lda     mover_y
        cmp     mover_target+5
        bne     @not_there
        lda     #$FF
        rts

@not_there:
        lda     mover_dir+2
        rts

; Picks mover 2's next direction along neighbour tiles of value $FE (FindPathDir), sets its turn, and moves its target one tile that way
Mover2FollowPath:
        jsr     MapPtrAtMover
        lda     #$00
        sta     nmi_tmp
        lda     mover_dir+2
        tax
        clc
        adc     #$04
        and     #$07
        sta     nmi_tmp+1
        jsr     FindPathDir
        txa
        cmp     mover_dir+2
        beq     @move_target
        ldy     mover_index
        pha
        ldx     mover_dir,y
        stx     nmi_tmp+1
        sta     mover_goal_dir,y
        asl     a
        asl     a
        asl     a
        adc     nmi_tmp+1
        tax
        lda     TurnStepTable,x
        sta     mover_turn_step,y
        lda     nmi_tmp+1
        clc
        adc     mover_turn_step,y
        and     #$07
        sta     mover_dir+2
        pla
@move_target:
        asl     a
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
        bpl     @same_page
        dec     nmi_ptr+1
        lda     (nmi_ptr),y
        inc     nmi_ptr+1
        bne     @check_tile
@same_page:
        lda     (nmi_ptr),y
@check_tile:
        cmp     #$FE
        bne     @next_dir
        jsr     DirStaysOnMap
        bcc     @next_dir
        cpx     nmi_tmp+1
        beq     @next_dir
        rts

@next_dir:
        inx
        txa
        and     #$07
        tax
        cmp     mover_dir+2
        bne     FindPathDir
        ldx     nmi_tmp+1
        rts

; city_map offsets to the neighbour tile for directions 0-7 (N clockwise); values $80 and up are negative (high byte decremented)
DirMapOffsets:
        .byte   $B4,$B5,$01,$4D,$4C,$4B,$FF,$B3
; Called by UpdateMovers for bit 3 (the train): on frame_mod8 = 3 turns, steps, or at its target picks a new way (Mover3ChooseDir); then draws
MoverBit3:
        lda     #$03
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @draw
        lda     mover_turn_step+3
        beq     @check_target
        jmp     TurnMoverTowardGoal

@check_target:
        jsr     Mover3AtTarget
        cmp     #$FF
        bne     @step
        jsr     Mover3ChooseDir
        jmp     DrawCurrentMover

@step:  jsr     StepMover
@draw:  jmp     DrawCurrentMover

; Returns A=$FF when mover 3 is at the tile centre on its moving axis and on its target tile ($055E/$055F)
Mover3AtTarget:
        ldx     mover_fine+6
        lda     mover_dir+3
        and     #$02
        bne     @check_centre
        ldx     mover_fine+7
@check_centre:
        cpx     #$04
        bne     @done
        lda     mover_x
        cmp     mover_target+6
        bne     @done
        lda     mover_y
        cmp     mover_target+7
        bne     @done
        lda     #$FF
@done:  rts

; Reads the tile under mover 3 and chooses its next direction and target tile from the tile type; removes it (clears bit 3 of $013E) when it cannot go on
Mover3ChooseDir:
        jsr     MapPtrAtMover
        lda     #$00
        sta     nmi_tmp
        lda     mover_dir+3
        tax
        clc
        adc     #$04
        and     #$07
        sta     nmi_tmp+1
        ldx     #$00
        ldy     #$00
        lda     (nmi_ptr),y
@find_tile:
        cmp     Mover3TrackTiles,x
        beq     @found_tile
        inx
        cpx     #$11
        bcc     @find_tile
        lda     mover3_hidden
        bne     @hidden_keep_axis
        jmp     RemoveMover3

@hidden_keep_axis:
        lda     mover_dir+3
        and     #$02
        beq     @vertical
        bne     @horizontal
@found_tile:
        cpx     #$04
        bcs     @not_horizontal
@horizontal:
        ldy     #$00
        jmp     Mover3StraightTrack

@not_horizontal:
        cpx     #$08
        bcs     @not_vertical
@vertical:
        ldy     #$01
        jmp     Mover3StraightTrack

@not_vertical:
        cpx     #$0C
        bcs     @not_curve
        jmp     Mover3TakeCurve

@not_curve:
        cpx     #$10
        bcs     @last_group
        jmp     Mover3OnCrossingTile

@last_group:
        inc     mover3_pick_count
        lda     mover_dir+3
        asl     a
        sta     menu_tmp
        lda     mover3_pick_count
        and     #$03
        clc
        adc     menu_tmp
        tax
        lda     Mover3JunctionPicks,x
        beq     @go_straight
        tax
        jmp     Mover3TakeCurve

@go_straight:
        jmp     Mover3AdvanceTarget

; For the last group of Mover3TrackTiles: entry picked by direction*2 + ($0572 and 3); nonzero values go to the curve table, 0 means go straight
Mover3JunctionPicks:
        .byte   $00,$08,$00,$09,$00,$09,$00,$0B
        .byte   $00,$0A,$00,$0B,$00,$08,$00,$0A
; Map tiles mover 3 can stand on; the index groups them (0-3, 4-7, 8-11, 12-15, 16) and the group decides how it turns
Mover3TrackTiles:
        .byte   $9C,$E2,$BB,$B7,$9D,$E3,$BC,$B8
        .byte   $9E,$9F,$A0,$A1,$A2,$A3,$A4,$A5
        .byte   $A6
; Y = axis (0 x, 1 y): at a map edge turns to face inward, else keeps its direction or turns back, whichever Mover3CanEnter allows; removes mover 3 if neither
Mover3StraightTrack:
        lda     mover_x,y
        beq     @at_edge
        cmp     #$4B
        bne     @not_at_edge
        iny
        iny
@at_edge:
        ldx     mover_dir+3
        txa
        cmp     EdgeInwardDirs,y
        beq     @check_enter
        ldx     nmi_tmp+1
        stx     mover_dir+3
        stx     mover_goal_dir+3
@check_enter:
        jsr     Mover3CanEnter
        bcc     RemoveMover3
        bcs     Mover3JmpAdvanceTarget
@not_at_edge:
        ldx     mover_dir+3
        jsr     Mover3CanEnter
        bcs     Mover3JmpAdvanceTarget
        ldx     nmi_tmp+1
        jsr     Mover3CanEnter
        bcs     Mover3TurnBack
; clears bit 3 of movers_active and $0571
RemoveMover3:
        lda     movers_active
        and     #$F7
        sta     movers_active
        lda     #$00
        sta     mover3_hidden
        rts

; sets mover 3's direction ($0567/$056B) to the reverse ($18), then Mover3AdvanceTarget
Mover3TurnBack:
        lda     nmi_tmp+1
        sta     mover_dir+3
        sta     mover_goal_dir+3
; jmp Mover3AdvanceTarget (branch trampoline)
Mover3JmpAdvanceTarget:
        jmp     Mover3AdvanceTarget

; Direction pointing into the map at the left, top, right and bottom edges
EdgeInwardDirs:
        .byte   $02,$04,$06,$00
; X = Mover3TrackTiles index 8-11: new direction and turn step from Mover3CurveDir, swaps the fine X/Y offsets, then Mover3AdvanceTarget
Mover3TakeCurve:
        txa
        sec
        sbc     #$08
        asl     a
        asl     a
        tax
        lda     mover_dir+3
        lsr     a
        lsr     a
        bcs     @read_curve
        inx
        inx
@read_curve:
        lda     Mover3CurveDir,x
        sta     mover_goal_dir+3
        lda     Mover3CurveDir+1,x
        sta     mover_turn_step+3
        ldx     mover_fine+6
        lda     mover_fine+7
        sta     mover_fine+6
        stx     mover_fine+7
; moves mover 3's target tile ($055E/$055F) one step in direction $056B
Mover3AdvanceTarget:
        lda     mover_goal_dir+3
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
; Mover3TrackTiles group 12-15: Mover3CrossingPicks picks a curve entry (Mover3TakeCurve) or straight on
Mover3OnCrossingTile:
        inc     mover3_pick_count
        txa
        sec
        sbc     #$0C
        asl     a
        asl     a
        asl     a
        clc
        adc     mover_dir+3
        tax
        lda     mover3_pick_count
        and     #$01
        beq     @read_pick
        inx
@read_pick:
        lda     Mover3CrossingPicks,x
        beq     @go_straight
        tax
        jmp     Mover3TakeCurve

@go_straight:
        jmp     Mover3AdvanceTarget

; For tile group 12-15: indexed by group*8 + direction (+1 on odd $0572); nonzero = curve entry to use, 0 = go straight
Mover3CrossingPicks:
        .byte   $00,$08,$00,$00,$00,$0A,$08,$0A
        .byte   $00,$09,$09,$0B,$00,$0B,$00,$00
        .byte   $08,$09,$00,$09,$00,$00,$00,$08
        .byte   $00,$00,$00,$0B,$0A,$0B,$00,$0A
; X = direction: carry set if mover 3 can enter the neighbour tile that way; sets $0571 (0 shown, 1-3 hidden or special)
Mover3CanEnter:
        ldy     DirMapOffsets,x
        bpl     @same_page
        dec     nmi_ptr+1
        lda     (nmi_ptr),y
        inc     nmi_ptr+1
        bne     @check_tile
@same_page:
        lda     (nmi_ptr),y
@check_tile:
        cmp     #$7D
        bne     @not_7d
        jmp     @hidden_entry

@not_7d:cmp     #$80
        bcc     @blocked
        cmp     #$88
        bcc     @block_tile
        cmp     #$9C
        bcc     @blocked
        cmp     #$A7
        bcc     @track_tile
        cmp     #$B7
        bcc     @blocked
        cmp     #$B9
        bcc     @track_tile
        cmp     #$BB
        bcc     @blocked
        cmp     #$BD
        bcc     @track_tile
        cmp     #$E2
        bcc     @blocked
        cmp     #$E4
        bcs     @blocked
        lda     #$03
        bne     @set_hidden
@track_tile:
        lda     #$00
@set_hidden:
        sta     mover3_hidden
        sec
        rts

@blocked:
        clc
        rts

@block_tile:
        lda     mover3_hidden
        bne     @can_enter
        lda     nmi_tmp+1
        pha
        txa
        pha
        cpy     #$80
        bcc     @block_same_page
        dec     nmi_ptr+1
        lda     (nmi_ptr),y
        and     #$0F
        tax
        lda     nmi_ptr
        sec
        sbc     BlockCornerOffsets,x
        sta     nmi_tmp+1
        lda     nmi_ptr+1
        sbc     #$00
        sta     nmi_tmp+2
        inc     nmi_ptr+1
        lda     (nmi_tmp+1),y
        jmp     @check_corner

@block_same_page:
        lda     (nmi_ptr),y
        and     #$0F
        tax
        lda     nmi_ptr
        sec
        sbc     BlockCornerOffsets,x
        sta     nmi_tmp+1
        lda     nmi_ptr+1
        sbc     #$00
        sta     nmi_tmp+2
        lda     (nmi_tmp+1),y
@check_corner:
        sta     nmi_tmp+2
        pla
        tax
        pla
        sta     nmi_tmp+1
        lda     nmi_tmp+2
        cmp     #$7D
        beq     @hidden_entry
        clc
        rts

@hidden_entry:
        lda     mover_dir+3
        and     #$02
        lsr     a
        adc     #$01
        sta     mover3_hidden
@can_enter:
        sec
        rts

; city_map offsets subtracted from a $80-$87 tile's address (by its low nibble) to reach the corner tile of its block
BlockCornerOffsets:
        .byte   $4C,$4D,$01,$98,$99,$9A,$4E,$02
; Called by UpdateMovers for bit 4 (the monster): after a delay loop, starts it on the first call, else on frame_mod8 = 4 animates and steps it
MoverBit4:
        ldx     #$00
@spin:  dex
        bne     @spin
        lda     #$04
        sta     mover_index
        bit     mover4_axis
        bmi     @running
        jsr     StartMover4
        jmp     @done

@running:
        jsr     LoadMoverPos
        lda     frame_mod8
        cmp     mover_index
        bne     @draw
        dec     mover4_frame_timer
        beq     @next_frame
        cmp     #$07
        bcc     @step
        lda     #$02
        sta     mover4_frame_timer
        bne     @step
@next_frame:
        jsr     NextMover4Frame
@step:  lda     mover4_script_pos
        cmp     #$20
        beq     @draw
        jsr     StepMover4
        bcs     @done
        jsr     LoadMoverPos
@draw:  jmp     DrawCurrentMover

@done:  rts

; Sets MMC5 CHR bank 1 for mover 4 from its axis and direction (Mover4ChrBanks, or Mover4ChrBanksAlt when $06CA=0 and $014B=$20)
SetMover4Chr:
        lda     mover4_axis
        and     #$7F
        beq     @use_low_nibble
        lda     mover4_dir_bits
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bne     @pick_bank
@use_low_nibble:
        lda     mover4_dir_bits
        and     #$0F
@pick_bank:
        tax
        lda     blast_tile_immune
        bne     @normal_bank
        lda     mover4_script_pos
        cmp     #$20
        beq     @alt_bank
@normal_bank:
        lda     Mover4ChrBanks,x
        sta     MMC5_CHR_BANK1
        rts

@alt_bank:
        lda     Mover4ChrBanksAlt,x
        sta     MMC5_CHR_BANK1
        rts

; Sets MMC5 CHR bank 1 from Mover4TurnChrBanks by mover 4's direction bits and axis; returns the index in A
SetMover4TurnChr:
        ldx     #$00
        lda     mover4_dir_bits
        and     #$01
        beq     @check_y_bit
        inx
@check_y_bit:
        lda     mover4_dir_bits
        and     #$10
        beq     @check_axis
        inx
        inx
@check_axis:
        lda     mover4_axis
        and     #$7F
        bne     @set_bank
        txa
        clc
        adc     #$04
        tax
@set_bank:
        lda     Mover4TurnChrBanks,x
        sta     MMC5_CHR_BANK1
        txa
        rts

; Advances mover 4's animation script ($014B): next duration to $014A and frame to $014E; switches axis at the end of a script; frames $10-$13 play sfx2 bit 0
NextMover4Frame:
        inc     mover4_script_pos
@reload:jsr     SetMover4Chr
        lda     mover4_axis
        and     #$7F
        beq     @use_low_nibble
        lda     mover4_dir_bits
        lsr     a
        lsr     a
        lsr     a
        bne     @set_table
@use_low_nibble:
        lda     mover4_dir_bits
        and     #$0F
        asl     a
@set_table:
        sta     nmi_tmp
        ldy     blast_tile_immune
        beq     @read_ptr
        clc
        adc     #$08
        sta     nmi_tmp
@read_ptr:
        tax
        lda     Mover4DurationPtrs,x
        sta     nmi_ptr+1
        lda     Mover4DurationPtrs+1,x
        sta     nmi_ptr
        ldy     mover4_script_pos
@check_duration:
        lda     (nmi_ptr),y
        bne     @set_frame
        ldy     #$00
        sty     mover4_script_pos
        lda     mover4_axis
        and     #$7F
        eor     #$01
        tay
        lda     mover_pos+8,y
        cmp     mover_target+8,y
        beq     @check_duration
        lda     mover4_axis
        and     #$7F
        sta     nmi_tmp
        lda     mover4_axis
        eor     #$01
        sta     mover4_axis
        lda     blast_tile_immune
        bne     @reload
        jsr     SetMover4TurnChr
        clc
        adc     #$14
        sta     mover4_frame
        lda     #$02
        sta     mover4_frame_timer
        bne     @done
@set_frame:
        sta     mover4_frame_timer
        ldx     nmi_tmp
        lda     Mover4FramePtrs,x
        sta     nmi_ptr+1
        lda     Mover4FramePtrs+1,x
        sta     nmi_ptr
        ldy     mover4_script_pos
        lda     (nmi_ptr),y
        sta     mover4_frame
        cmp     #$10
        bcc     @done
        cmp     #$14
        bcs     @done
        lda     #$01
        sta     sfx2_request
@done:  rts

; Moves mover 4 one pixel along its axis ($014C bit 0); at the target switches axis, and when both match clears bit 4 of $013E and returns carry set
StepMover4:
        lda     mover4_axis
        and     #$01
        tay
        lda     mover4_dir_bits
        and     Mover4AxisMasks,y
        bne     @move_back
        lda     mover_fine+8,y
        clc
        adc     #$01
        and     #$07
        sta     mover_fine+8,y
        bne     @not_done
        lda     mover_pos+8,y
        clc
        adc     #$01
        sta     mover_pos+8,y
        jmp     @check_target

@move_back:
        lda     mover_fine+8,y
        sec
        sbc     #$01
        and     #$07
        sta     mover_fine+8,y
        cmp     #$07
        bne     @not_done
        lda     mover_pos+8,y
        sec
        sbc     #$01
        sta     mover_pos+8,y
@check_target:
        lda     mover_pos+8,y
        cmp     mover_target+8,y
        bne     @not_done
        tya
        eor     #$01
        tay
        lda     mover_pos+8,y
        cmp     mover_target+8,y
        beq     @arrived
        lda     #$00
        sta     mover4_frame_timer
        lda     #$1F
        sta     mover4_script_pos
        lda     mover4_axis
        eor     #$01
        sta     mover4_axis
        jsr     NextMover4Frame
@not_done:
        clc
        rts

@arrived:
        lda     movers_active
        and     #$EF
        sta     movers_active
        lda     #$00
        sta     mover4_axis
        sec
        rts

; $014D bit that means 'negative direction' for the X axis ($01) and the Y axis ($10)
Mover4AxisMasks:
        .byte   $01,$10
; First frame of mover 4: random axis, sets direction bits in $014D from target ($0560/$0561) against position ($0554/$0555)
StartMover4:
        lda     #$20
        sta     mover4_dir_bits
        lda     #$01
        sta     mover4_frame_timer
        ldx     #$00
        lda     frame_counter
        lsr     a
        bcc     @set_axis
        ldx     #$01
@set_axis:
        txa
        ora     #$80
        sta     mover4_axis
        lda     mover_target+8
        cmp     mover_pos+8
        bcs     @check_y
        lda     mover4_dir_bits
        ora     #$01
        sta     mover4_dir_bits
@check_y:
        lda     mover_target+9
        cmp     mover_pos+9
        bcs     @done
        lda     mover4_dir_bits
        ora     #$30
        sta     mover4_dir_bits
@done:  rts

        .byte   $02,$04,$02,$00,$06,$04,$06,$00
; Called by UpdateMovers for bit 5 (the tornado): CHR bank 1 = $4C; on frame_mod8 = 5 moves it (StepMover5) and starts a blast on its tile
MoverBit5:
        lda     #$4C
        sta     MMC5_CHR_BANK1
        lda     #$05
        sta     mover_index
        jsr     LoadMoverPos
        ldx     frame_mod8
        cpx     mover_index
        bne     @draw
        lda     mover5_step
        clc
        adc     #$01
        cmp     #$1B
        bcc     @store_step
        lda     #$00
@store_step:
        sta     mover5_step
        jsr     StepMover5
        cmp     #$FF
        beq     @done
        ldx     mover_x
        ldy     mover_y
        jsr     StartBlastAtXY
@draw:  jmp     DrawCurrentMover

@done:  rts

; Moves mover 5 one pixel along the axis with the larger distance to its target; at the target clears bit 5 of $013E and returns A=$FF
StepMover5:
        ldx     #$00
        stx     nmi_ptr
        lda     mover_x
        cmp     mover_target_x
        beq     @store_dx
        bcc     @target_right
        ldx     #$FF
        sbc     mover_target_x
        bcs     @store_dx
@target_right:
        ldx     #$01
        lda     mover_target_x
        sec
        sbc     mover_x
@store_dx:
        sta     nmi_ptr
        ldy     #$00
        lda     mover_y
        cmp     mover_target_y
        beq     @arrived
        bcc     @target_below
        sbc     mover_target_y
        cmp     nmi_ptr
        bcc     @move_x
        ldy     #$FF
        bmi     @move_y
@target_below:
        lda     mover_target_y
        sec
        sbc     mover_y
        cmp     nmi_ptr
        bcc     @move_x
        ldy     #$01
@move_y:sty     nmi_ptr
        ldx     #$0B
        ldy     #$01
        bne     @step_fine
@move_x:stx     nmi_ptr
        ldx     #$0A
        ldy     #$00
@step_fine:
        lda     mover_fine+10,y
        clc
        adc     nmi_ptr
        and     #$07
        sta     mover_fine+10,y
        bne     @check_wrap_back
        lda     nmi_ptr
        bmi     @done
        bpl     @move_tile
@check_wrap_back:
        cmp     #$07
        bne     @done
        lda     nmi_ptr
        bpl     @done
@move_tile:
        lda     mover_pos,x
        clc
        adc     nmi_ptr
        sta     mover_pos,x
        sta     mover_x,y
@done:  rts

@arrived:
        lda     movers_active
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
        beq     @done
        bpl     @positive
        clc
        adc     mover_fine,y
        and     #$07
        sta     mover_fine,y
        cmp     #$07
        bne     @done
        txa
        and     #$01
        tay
        lda     mover_x,y
        sec
        sbc     #$01
        sta     mover_x,y
        rts

@positive:
        clc
        adc     mover_fine,y
        and     #$07
        sta     mover_fine,y
        bne     @done
        txa
        and     #$01
        tay
        lda     mover_x,y
        clc
        adc     #$01
        sta     mover_x,y
@done:  rts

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
        sta     mover_goal_dir,y
        asl     a
        asl     a
        asl     a
        adc     mover_dir,y
        tax
        lda     TurnStepTable,x
        sta     mover_turn_step,y
        rts

; Sets $15/$16 to the city_map address of tile $0506,$0507
MapPtrAtMover:
        ldy     mover_y
        lda     MapRowLo,y
        clc
        adc     mover_x
        sta     nmi_ptr
        lda     MapRowHi,y
        adc     #$00
        sta     nmi_ptr+1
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
        beq     @left_edge
        cmp     #$4B
        beq     @right_edge
        lda     mover_y
        beq     @top_edge
        cmp     #$4B
        beq     @bottom_edge
@stays: sec
        rts

@next_dir:
        inx
        txa
        and     #$07
        tax
        clc
        rts

@left_edge:
        cpx     #$05
        bcc     @stays
        bcs     @next_dir
@right_edge:
        cpx     #$01
        bcc     @stays
        cpx     #$04
        bcc     @next_dir
        bcs     @stays
@top_edge:
        cpx     #$02
        bcc     @next_dir
        cpx     #$07
        beq     @next_dir
        bne     @stays
@bottom_edge:
        cpx     #$03
        bcc     @stays
        cpx     #$06
        bcc     @next_dir
        bcs     @stays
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
        bcs     @check_x_max
        cmp     #$FD
        bcs     @check_y
        bcc     @done
@check_x_max:
        cmp     #$1B
        bcs     @done
@check_y:
        lda     mover_y
        sec
        sbc     view_y
        bcs     @check_y_max
        cmp     #$FD
        bcs     @visible
        bcc     @done
@check_y_max:
        cmp     #$18
        bcs     @done
@visible:
        lda     mover_index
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
        bne     @draw
        lda     mover3_hidden
        bne     @done
@draw:  jsr     DrawMoverMetasprite
@done:  rts

; 56 bytes; nothing refers to it
UnusedMoverCode:
        tax
        lda     #$00
        sta     sprite_edge_flags
        lda     sprite_x
        clc
        adc     Mover5Frames,x
        cmp     #$38
        bcs     @check_top
        lda     sprite_edge_flags
        ora     #$01
        sta     sprite_edge_flags
@check_top:
        lda     sprite_y
        clc
        adc     Mover5Frames,x
        cmp     #$38
        bcs     @check_bottom
        lda     sprite_edge_flags
        ora     #$02
        sta     sprite_edge_flags
        bne     @done
@check_bottom:
        lda     sprite_y
        clc
        adc     Mover5Frames,x
        cmp     #$D9
        bcc     @done
        lda     sprite_edge_flags
        ora     #$04
        sta     sprite_edge_flags
@done:  rts

; Draws frame $4A of mover $0143 at $4B/$4C into oam_buffer, adding edge mask sprites; hangs if $0143 is 8 or more
DrawMoverMetasprite:
        lda     #$00
        sta     sprite_edge_flags
        lda     mover_index
        cmp     #$08
        bcc     @index_ok
@hang:  jmp     @hang

@index_ok:
        asl     a
        tax
        lda     MoverFrameTablePtrs,x
        sta     nmi_ptr
        lda     MoverFrameTablePtrs+1,x
        sta     nmi_ptr+1
        lda     sprite_id
        asl     a
        tay
        lda     (nmi_ptr),y
        tax
        iny
        lda     (nmi_ptr),y
        sta     nmi_ptr+1
        stx     nmi_ptr
        dec     sprite_y
        ldx     oam_used
        ldy     #$00
@piece_loop:
        stx     nmi_tmp
        lda     (nmi_ptr),y
        cmp     #$80
        beq     @done
        iny
        clc
        adc     sprite_y
        cmp     #$30
        bcs     @below_top
@skip_piece:
        iny
        iny
        iny
@drop_piece:
        ldx     nmi_tmp
        jmp     @piece_loop

@below_top:
        cmp     #$38
        bcs     @check_bottom
        pha
        jsr     PutTopMaskSprite
        pla
        bne     @store_y
@check_bottom:
        cmp     #$DE
        bcs     @skip_piece
        cmp     #$D6
        bcc     @store_y
        pha
        jsr     PutBottomMaskSprite
        pla
@store_y:
        sta     oam_buffer,x
        inx
        lda     (nmi_ptr),y
        iny
        sta     oam_buffer,x
        inx
        lda     (nmi_ptr),y
        iny
        sta     oam_buffer,x
        inx
        lda     (nmi_ptr),y
        iny
        clc
        adc     sprite_x
        cmp     #$31
        bcc     @drop_piece
        cmp     #$39
        bcs     @store_x
        jsr     PutLeftMaskSprite
        jmp     @piece_loop

@store_x:
        sta     oam_buffer,x
        inx
        jmp     @piece_loop

@done:  stx     oam_used
        rts

; Writes a tile-$AE behind-background sprite at Y=$DF before a sprite near the bottom edge. Hides sprite lines below the screen bottom (line $E0); see PutTopMaskSprite
PutBottomMaskSprite:
        lda     #$DF
        bne     PutMaskSpriteAtY
; Same as PutBottomMaskSprite but at Y=$2F for a sprite near the top edge: hides its lines over the top panel (above line $38)
PutTopMaskSprite:
        lda     #$2F
; A = Y: writes a tile-$AE behind-background sprite at that Y, X from the current piece; shared body of PutBottomMaskSprite/PutTopMaskSprite
PutMaskSpriteAtY:
        pha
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
        lda     (nmi_ptr),y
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
        lda     (nmi_ptr),y
        clc
        adc     sprite_y
        sta     oam_buffer,x
        inx
        iny
        lda     (nmi_ptr),y
        sta     oam_buffer,x
        inx
        iny
        lda     (nmi_ptr),y
        sta     oam_buffer,x
        inx
        iny
        lda     (nmi_ptr),y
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
        beq     @same_x
        bcs     @target_west
        lda     mover_y
        cmp     mover_target_y
        beq     @east
        bcc     @southeast
        lda     #$01
        rts

@east:  lda     #$02
        rts

@southeast:
        lda     #$03
        rts

@same_x:lda     mover_y
        cmp     mover_target_y
        beq     @same_tile
        bcc     @south
        lda     #$00
        rts

@south: lda     #$04
        rts

@target_west:
        lda     mover_y
        cmp     mover_target_y
        beq     @west
        bcs     @northwest
        lda     #$05
        rts

@west:  lda     #$06
        rts

@northwest:
        lda     #$07
        rts

@same_tile:
        cpy     #$03
        bne     @arrived
        lda     mover_dir+3
        and     #$02
        beq     @check_y_centre
        lda     mover_fine+6
        cmp     #$04
        beq     @arrived
        beq     @keep_dir
@check_y_centre:
        lda     mover_fine+7
        cmp     #$04
        beq     @arrived
@keep_dir:
        lda     mover_dir+3
        rts

@arrived:
        lda     #$FF
        rts

; Returns a pseudo-random number 0-71 in A from frame_counter, $1C and rng_state (updates rng_state)
RandomBelow72:
        lda     frame_counter
        and     #$0F
        tax
        lda     rng_state
        lsr     a
        lsr     a
        bne     @set_step
        lda     #$24
@set_step:
        sta     nmi_ptr
@mix_loop:
        adc     frame_counter
        adc     frame_mod8
        sta     rng_state
        dex
        bne     @mix_loop
@reduce:cmp     #$48
        bcc     @done
        sec
        sbc     nmi_ptr
        jmp     @reduce

@done:  rts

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
; Saves tmp0-tmp5 and far-calls bank $0B $BD74 with map X,Y: puts tile $E7 (1 in 4: $E6) there. Used by the air crash, the monster and the tornado; AdvanceTileAnimation (bank $0B) steps $E7-$EA to rubble ($B4)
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
        ldx     cursor_sprite_id
        lda     MetaspritePtrLo,x
        sta     nmi_ptr
        lda     MetaspritePtrHi,x
        sta     nmi_ptr+1
        dec     cursor_sprite_y
        ldx     oam_used
        ldy     #$00
@piece_loop:
        lda     (nmi_ptr),y
        cmp     #$80
        beq     @done
        iny
        clc
        adc     cursor_sprite_y
        sta     oam_buffer,x
        inx
        lda     (nmi_ptr),y
        iny
        sta     oam_buffer,x
        inx
        lda     (nmi_ptr),y
        iny
        sta     oam_buffer,x
        inx
        lda     (nmi_ptr),y
        iny
        clc
        adc     cursor_sprite_x
        sta     oam_buffer,x
        inx
        jmp     @piece_loop

@done:  stx     oam_used
        rts

; Called by Nmi: sets the sprite position $4E-$50 from $BA/$BB and the tile from $B7
UpdateCursorSprite:
        lda     menu_request
        bne     @plain_cursor
        lda     cursor_on_map
        bne     @tool_cursor
@plain_cursor:
        lda     #$00
        sta     cursor_sprite_id
        lda     cursor_x
        sta     cursor_sprite_x
        lda     cursor_y
        sta     cursor_sprite_y
        jmp     DrawCursorMetasprite

@tool_cursor:
        ldx     tool
        lda     CursorMetasprites,x
        cpx     #$0C
        bne     @set_metasprite
        clc
        adc     tool0C_variant
@set_metasprite:
        sta     cursor_sprite_id
        lda     cursor_x
        and     #$F8
        sta     cursor_sprite_x
        lda     cursor_y
        and     #$F8
        sta     cursor_sprite_y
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
        sta     nmi_ptr
        lda     sim_year+1
        sbc     #$07
        sta     nmi_ptr+1
        bcc     @set_banks
@next_era:
        inx
        cpx     #$03
        bcs     @set_banks
        lda     nmi_ptr
        sec
        sbc     #$32
        sta     nmi_ptr
        lda     nmi_ptr+1
        sbc     #$00
        sta     nmi_ptr+1
        bcs     @next_era
@set_banks:
        lda     EraChrBanks,x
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
