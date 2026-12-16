; PRG bank $09 (8 KiB). Menus and city screens; calls banks $06 and $07.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export Bank09StateTable, Bank09Table2, WithRamBank0, JumpTableBigEndian

; Labels other banks may use (they are auto-imported there).

.segment "BANK09"

LA000:  jsr     LB440
        jsr     RenderingOff
        dec     bankswitch_lock
        jsr     HideAllSprites
        farcall InitMenuScreen, $F6, $F9
        jsr     WaitForNmi
        farcall LoadMenuBgPalette, $F6, $F9
        jsr     WaitForNmi
        farcall DrawMenuScreen, $F6, $F9
        jsr     LAEE4
        jsr     LB053
        jsr     LB292
        jsr     LB2BF
        lda     menu_screen
        lsr     a
        tay
        lda     LA08C,y
        sta     menu_flags
        jsr     ResetScroll
        jsr     WaitForNmi
        jsr     RenderingOn
        inc     bankswitch_lock
        lda     #$01
        sta     $0115
        jsr     FadeIn
LA050:  jsr     WaitForNmi
        farcall HideFirstFourSprites, $F7, $F9
        jsr     HideUnusedSprites
        farcall MoveCursorInMenu, $F6, $F9
        farcall DrawMenuCursor, $F6, $F9
        jsr     LA094
        bit     menu_flags
        bvc     LA07F
        lda     #$01
        sta     sfx_request
        farcall LeaveMenuScreen, $F6, $F9
        rts

LA07F:  lda     menu_flags
        cmp     #$10
        bne     LA089
        jmp     LA000

LA089:  jmp     LA050

LA08C:  .byte   $00,$00,$20,$08,$08,$08,$08,$A8
LA094:  lda     menu_screen
        jsr     JumpTableBigEndian
; 16 big-endian handler addresses, indexed by $0117
Bank09StateTable:
        .byte   $A5,$10,$A5,$40,$AE,$B6,$AE,$D2
        .byte   $B0,$38,$B0,$38,$B1,$16,$B1,$16
        .byte   $B1,$20,$B1,$3C,$B2,$B5,$B2,$B5
        .byte   $B2,$BF,$B2,$D1,$A0,$BA,$A0,$DC
LA0BA:  lda     #$00
        sta     $010E
        sta     $010D
        sta     $0140
        sta     $0141
        sta     menu_item
        sta     $012E
        sta     menu_cursor_shown
        inc     menu_screen
        lda     #$10
        sta     menu_cursor_timer
        jmp     LA29D

LA0DC:  lda     #$80
        sta     main_thread_busy
        jsr     LA18F
        bit     menu_flags
        bpl     LA0FD
        jsr     LA405
LA0EC:  jsr     WaitForNmi
        jsr     LAB7A
        bit     menu_flags
        bmi     LA0EC
        lda     #$20
        sta     menu_flags
        rts

LA0FD:  bit     pad1_pressed
        bvc     LA10C
        lda     #$40
        sta     menu_flags
        lda     #$02
        sta     menu_state
        rts

LA10C:  bmi     LA124
        bit     pad1_repeat
        bmi     LA124
        jsr     LA13E
        bcs     LA13B
        lda     $015B
        beq     LA13B
        dec     $015C
        bne     LA13B
        jmp     LA29D

LA124:  lda     $0140
        bne     LA12C
        jmp     LA2E5

LA12C:  cmp     #$01
        bne     LA138
        lda     #$00
        sta     menu_state
        jmp     LA1C5

LA138:  jmp     LA1F4

LA13B:  jmp     LA405

LA13E:  lda     pad1_pressed
        and     #$0F
        beq     LA189
        ldx     #$40
        stx     sfx2_request
        and     #$03
        bne     LA165
        lda     pad1_repeat
        cmp     #$08
        bne     LA158
        dec     $0140
        dec     $0140
LA158:  inc     $0140
        lda     $0140
        and     #$03
        sta     $0140
        bpl     LA187
LA165:  lda     $0140
        cmp     #$02
        bcc     LA189
        lda     pad1_repeat
        lsr     a
        bcc     LA177
        dec     $0141
        dec     $0141
LA177:  inc     $0141
        ldy     $0141
        bpl     LA181
        ldy     #$02
LA181:  lda     LA18B,y
        sta     $0141
LA187:  sec
        rts

LA189:  clc
        rts

LA18B:  .byte   $00,$01,$02,$00
LA18F:  lda     $0140
        cmp     #$02
        bcc     LA19F
        beq     LA19B
        clc
        adc     #$02
LA19B:  clc
        adc     $0141
LA19F:  asl     a
        tay
        lda     LA1B5,y
        sta     frontend_cursor_y
        lda     LA1B6,y
        sta     frontend_cursor_x
        farcall DrawBlinkingCursor, $00, $F1
        rts

LA1B5:  .byte   $48
LA1B6:  .byte   $E0,$68,$E0,$D2,$E2,$D2,$DA,$D2
        .byte   $D2,$DA,$E2,$DA,$DA,$DA,$D2
LA1C5:  lda     #$40
        sta     sfx2_request
        lda     $015B
        bne     LA1F3
        lda     #$D8
        sta     tmp0
        lda     #$A3
        sta     tmp0+1
        lda     #$EE
        sta     tmp2
        lda     #$A3
        sta     tmp2+1
        lda     #$00
        jsr     LA366
        jsr     LA405
        ldx     #$08
LA1E8:  jsr     WaitForNmi
        dex
        bne     LA1E8
        lda     #$40
        sta     menu_flags
LA1F3:  rts

LA1F4:  lda     #$04
        sta     sfx_request
        ldx     #$00
        lda     $0140
        cmp     #$02
        beq     LA203
        ldx     #$80
LA203:  stx     $015E
        ldy     $0141
        lda     LA2E2,y
        ora     $015E
        sta     $015E
        lda     #$80
        sta     $015C
        sta     $015B
        farcall SetDigitArrowTile, $F7, $F9
        lda     map_number
        sta     tmp0
        lda     map_number+1
        sta     tmp0+1
        jsr     LBA0F
        ldy     $0141
        bit     $015E
        bpl     LA242
        lda     tmp0,y
        bne     LA23D
        lda     #$0A
LA23D:  sec
        sbc     #$01
        bpl     LA24E
LA242:  lda     tmp0,y
        cmp     #$09
        bne     LA24B
        lda     #$FF
LA24B:  clc
        adc     #$01
LA24E:  sta     tmp0,y
        lda     tmp2
        asl     a
        tay
        lda     LA2C4,y
        clc
        adc     tmp0
        sta     tmp0
        lda     LA2C5,y
        adc     #$00
        sta     tmp2+1
        ldy     tmp0+1
        lda     LA2D8,y
        clc
        adc     tmp0
        sta     tmp0
        sta     map_number
        lda     tmp2+1
        adc     #$00
        sta     tmp0+1
        sta     map_number+1
        jsr     LBA0F
        jsr     LA422
        lda     #$F2
        bit     $015E
        bpl     LA289
        lda     #$F7
LA289:  jsr     LA433
        lda     #$F1
        bit     $015E
        bpl     LA295
        lda     #$F6
LA295:  farcall SetDigitArrowTile, $F7, $F9
        rts

LA29D:  jsr     LA405
        jsr     LACE4
        farcall DrawFixedSprites, $F7, $F9
        jsr     WaitForNmi
        jsr     WramWriteEnable
        farcall GenerateMap, $00, $F3
        lda     #$80
        sta     menu_flags
        lda     #$00
        sta     $015B
        jmp     LA405

LA2C4:  .byte   $00
LA2C5:  .byte   $00,$64,$00,$C8,$00,$2C,$01,$90
        .byte   $01,$F4,$01,$58,$02,$BC,$02,$20
        .byte   $03,$84,$03
LA2D8:  .byte   $00,$0A,$14,$1E,$28,$32,$3C,$46
        .byte   $50,$5A
LA2E2:  .byte   $01,$02,$04
LA2E5:  lda     #$40
        sta     sfx2_request
        lda     $015B
        bne     LA363
        lda     #$92
        sta     tmp0
        lda     #$A3
        sta     tmp0+1
        lda     #$A7
        sta     tmp2
        lda     #$A3
        sta     tmp2+1
        lda     #$00
        jsr     LA366
        jsr     WaitForNmi
        lda     map_number
        clc
        adc     #$01
        sta     tmp0
        lda     map_number+1
        adc     #$00
        sta     tmp0+1
        cmp     #$03
        bcc     LA327
        bne     LA321
        lda     tmp0
        cmp     #$E8
        bcc     LA327
LA321:  lda     #$00
        sta     tmp0+1
        sta     tmp0
LA327:  lda     tmp0
        sta     map_number
        lda     tmp0+1
        sta     map_number+1
        jsr     LBA0F
        lda     #$01
        ldx     tmp0
        bne     LA342
        lda     #$03
        ldx     tmp0+1
        bne     LA342
        lda     #$07
LA342:  sta     $015E
        jsr     LA422
        jsr     LA433
        jsr     LA29D
        lda     #$B5
        sta     tmp0
        lda     #$A3
        sta     tmp0+1
        lda     #$CA
        sta     tmp2
        lda     #$A3
        sta     tmp2+1
        lda     #$00
        jmp     LA366

LA363:  jmp     LA405

LA366:  sta     $0160
        ldx     ppu_queue_write
        ldy     #$00
LA36D:  lda     (tmp0),y
        cmp     $0160
        beq     LA37B
        sta     ppu_queue,x
        inx
        iny
        bne     LA36D
LA37B:  stx     ppu_queue_write
        ldx     ram_queue_write
        ldy     #$00
LA381:  lda     (tmp2),y
        cmp     $0160
        beq     LA38F
        sta     ram_queue,x
        inx
        iny
        bne     LA381
LA38F:  stx     ram_queue_write
        rts

        .byte   $F9,$24,$04,$AF,$AF,$AF,$AF,$19
        .byte   $25,$04,$ED,$DE,$EE,$FD,$39,$25
        .byte   $03,$FE,$AD,$B9,$00,$19,$5D,$04
        .byte   $0A,$0A,$0A,$0A,$39,$5D,$03,$0A
        .byte   $0A,$0A,$00,$F9,$24,$04,$A9,$A9
        .byte   $A9,$A9,$19,$25,$04,$4E,$45,$58
        .byte   $54,$39,$25,$03,$4D,$41,$50,$00
        .byte   $19,$5D,$04,$8B,$8B,$8B,$8B,$39
        .byte   $5D,$03,$8B,$8B,$8B,$00,$79,$25
        .byte   $04,$AF,$AF,$AF,$AF,$99,$25,$04
        .byte   $AB,$AC,$AD,$AE,$B9,$25,$04,$9E
        .byte   $AD,$9F,$DE,$00,$99,$5D,$04,$0A
        .byte   $0A,$0A,$0A,$B9,$5D,$04,$0A,$0A
        .byte   $0A,$0A,$00,$01,$00,$0A,$00,$64
        .byte   $00,$64,$00
LA405:  jsr     LA422
        lda     map_number
        sta     tmp0
        lda     map_number+1
        sta     tmp0+1
        jsr     LBA0F
        ldx     #$50
        ldy     #$02
LA419:  lda     #$BE
        jsr     LA4CE
        dey
        bpl     LA419
        rts

LA422:  ldx     #$10
        ldy     #$3B
LA426:  lda     LB787,y
        sta     oam_buffer,x
        inx
        dey
        bpl     LA426
        stx     oam_used
        rts

LA433:  lda     #$BE
        sta     $015D
        ldy     #$02
        ldx     #$50
LA43C:  lda     $015E
        and     LA4CB,y
        bne     LA44F
        lda     $015D
        jsr     LA4CE
        lda     $015D
        bne     LA46D
LA44F:  lda     tmp0,y
        pha
        jsr     LA4EA
        pla
        sta     tmp0,y
        bit     $015E
        bpl     LA467
        lda     $015D
        sec
        sbc     #$0C
        bne     LA46D
LA467:  lda     $015D
        clc
        adc     #$0C
LA46D:  jsr     LA4CE
        dey
        bpl     LA43C
        stx     oam_used
        bit     $015E
        bpl     LA489
LA47A:  jsr     WaitForNmi
        inc     $015D
        lda     $015D
        cmp     #$CB
        beq     LA4C3
        bne     LA496
LA489:  jsr     WaitForNmi
        dec     $015D
        lda     $015D
        cmp     #$B1
        beq     LA4C3
LA496:  lda     $015E
        ldy     #$02
        ldx     #$10
LA49D:  lsr     a
        bcc     LA4B3
        bit     $015E
        bmi     LA4AD
        dec     oam_buffer+80,x
        dec     oam_buffer+84,x
        bne     LA4B3
LA4AD:  inc     oam_buffer+80,x
        inc     oam_buffer+84,x
LA4B3:  pha
        lda     LA4C8,y
        tax
        pla
        dey
        bpl     LA49D
        bit     $015E
        bpl     LA489
        bmi     LA47A
LA4C3:  ldx     #$68
        sta     oam_used
        rts

LA4C8:  .byte   $00,$00,$08
LA4CB:  .byte   $01,$02,$04
LA4CE:  sta     oam_buffer,x
        inx
        lda     tmp0,y
        clc
        adc     #$E0
        sta     oam_buffer,x
        inx
        lda     #$00
        sta     oam_buffer,x
        inx
        lda     LB784,y
        sta     oam_buffer,x
        inx
        rts

LA4EA:  bit     $015E
        bpl     LA4FD
        lda     tmp0,y
        cmp     #$09
        bne     LA4F8
        lda     #$FF
LA4F8:  clc
        adc     #$01
        bpl     LA507
LA4FD:  lda     tmp0,y
        sec
        sbc     #$01
        bpl     LA507
        lda     #$09
LA507:  sta     tmp0,y
        lda     $015D
        jmp     LA4CE

LA510:  lda     view_y
        asl     a
        clc
        adc     #$3C
        sta     $0138
        lda     view_x
        asl     a
        clc
        adc     #$45
        sta     $0139
        jsr     LAE37
        jsr     LAD75
        jsr     LADB2
        lda     #$00
        sta     $013C
        inc     menu_screen
        lda     #$80
        sta     menu_flags
        lda     #$0B
        sta     $0114
        jmp     LA5BF

LA540:  jsr     LAD6B
        jsr     LADB2
        jsr     LADC9
        jsr     LADD5
        bit     menu_flags
        bpl     LA554
        jmp     LA617

LA554:  bit     $013C
        bpl     LA580
        bvc     LA563
        lda     #$40
        sta     menu_flags
        jmp     LA5F2

LA563:  lda     $013C
        and     #$0F
        tax
        lda     LB743,x
        sta     menu_flags
        lda     #$00
        sta     $013C
        lda     menu_item
        sta     $0114
        stx     menu_item
        jmp     LA5C6

LA580:  lda     $0639
        beq     LA588
        jmp     LA605

LA588:  lda     $0107
        bne     LA5BA
        bit     pad1_held
        bvc     LA594
        jmp     LADE0

LA594:  lda     #$00
        sta     menu_flags
        sta     main_thread_busy
        bit     pad1_pressed
        bpl     LA5E8
        lda     #$20
        sta     sfx2_request
        lda     #$80
        sta     main_thread_busy
        jsr     LA662
        bcc     LA5F2
        lda     menu_item
        sta     $0114
        stx     menu_item
        jmp     LA5BF

LA5BA:  lda     #$A0
        sta     menu_flags
LA5BF:  farcall HighlightMenuItem, $F6, $F9
LA5C6:  jsr     LB440
        jsr     LABC3
        lda     menu_flags
        beq     LA5E8
        jsr     LACD9
        jsr     WaitForNmi
        farcall LoadMenuBgPalette, $F6, $F9
        farcall QueueMapTitle, $F6, $F9
        jmp     LAB7A

LA5E8:  lda     pad1_held
        beq     LA5F1
        lda     #$80
        sta     main_thread_busy
LA5F1:  rts

LA5F2:  lda     $0138
        sec
        sbc     #$3C
        lsr     a
        sta     view_y
        lda     $0139
        sec
        sbc     #$45
        lsr     a
        sta     view_x
        rts

LA605:  lda     #$80
        sta     $013B
        lda     #$02
        sta     menu_screen
        lda     #$10
        sta     menu_flags
        jmp     FadeOut

LA617:  bit     pad1_pressed
        bpl     LA65F
        lda     $013C
        bne     LA65F
        lda     #$20
        sta     sfx2_request
        lda     menu_flags
        pha
        jsr     LA662
        pla
        bcc     LA65F
        sta     menu_flags
        stx     tmp0
        bcs     LA637
        ldx     #$C0
LA637:  txa
        ora     #$80
        sta     $013C
        lda     menu_item
        pha
        lda     $0114
        pha
        lda     menu_item
        sta     $0114
        lda     tmp0
        sta     menu_item
        farcall HighlightMenuItem, $F6, $F9
        pla
        sta     $0114
        pla
        sta     menu_item
LA65F:  jmp     LAB7A

LA662:  ldy     cursor_y
        cpy     #$40
        bcc     LA6A2
        cpy     #$C0
        bcs     LA6A2
        ldx     cursor_x
        cpx     #$30
        bcs     LA6A2
        cpx     #$10
        bcc     LA6A2
        tya
        sec
        sbc     #$40
        cpx     #$20
        ldx     #$FF
        bcs     LA687
        cmp     #$20
        bcs     LA6A2
        ldx     #$07
        sec
LA687:  inx
        sbc     #$10
        bcs     LA687
        cpx     #$03
        bcc     LA696
        inx
        cpx     #$09
        bcc     LA696
        inx
LA696:  lda     LB743,x
        sta     menu_flags
        cmp     #$40
        beq     LA6A2
        sec
        rts

LA6A2:  clc
        rts

LA6A4:  inc     $010D
        lda     $010D
        cmp     #$13
        bne     LA6EE
        lda     #$00
        sta     menu_flags
        sta     $010D
        sta     $010E
        ldx     menu_screen
        cpx     #$0A
        bcs     LA6C3
        sta     main_thread_busy
LA6C3:  lda     $0105
        and     #$FF
        sta     $0105
        lda     $0107
        bne     LA6EE
        lda     $013C
        beq     LA6EE
        lda     #$00
        sta     menu_flags
        lda     #$80
        sta     main_thread_busy
        bne     LA6EE
        lda     #$00
        sta     $0107
        lda     #$80
        sta     menu_flags
        sta     main_thread_busy
LA6EE:  rts

LA6EF:  pha
        lda     $010D
        asl     a
        tay
        lda     LB649,y
        ldx     menu_screen
        cpx     #$0A
        bcc     LA702
        sbc     #$06
        clc
LA702:  adc     $010E
        sta     tmp2
        lda     LB64A,y
        sta     tmp2+1
        ldx     ppu_queue_write
        ldy     ram_queue_write
        lda     tmp2
        sta     ppu_queue,x
        sta     ram_queue,y
        inx
        iny
        lda     tmp2+1
        sta     ppu_queue,x
        clc
        adc     #$38
        sta     ram_queue,y
        inx
        iny
        pla
        sta     ppu_queue,x
        sta     ram_queue,y
        sta     tmp4
        inx
        iny
        stx     tmp2
        sty     tmp2+1
        rts

LA737:  lda     menu_item
        jsr     JumpTableBigEndian
; 10 big-endian handler addresses, indexed by $0113
Bank09Table2:
        .byte   $A7,$51,$A7,$6D,$A7,$CD,$A7,$CD
        .byte   $A8,$5D,$A7,$CD,$A7,$CD,$A7,$CD
        .byte   $A8,$94,$A8,$94
LA751:  lda     $010D
        asl     a
        tay
        lda     $010E
        asl     a
        asl     a
        adc     LB623,y
        sta     tmp0
        lda     LB624,y
        adc     #$00
        sta     tmp0+1
        jsr     LAA8B
        jmp     LA94A

LA76D:  jsr     LA751
        lda     tmp4
        cmp     #$5C
        bcc     LA7B6
        cmp     #$5F
        bcs     LA7B6
        ldx     $0129
        cpx     $012A
        bne     LA786
        lda     #$58
        bne     LA789
LA786:  sec
        sbc     #$03
LA789:  sta     tmp4
        lda     $010D
        asl     a
        tay
        clc
        lda     #$90
        adc     LB57A,y
        sta     tmp0
        lda     #$76
        adc     LB57B,y
        sta     tmp0+1
        lda     $010E
        lsr     a
        jsr     LB521
        jsr     LA8DF
        ldy     #$90
        lda     $0131
        cmp     tmp4+1
        beq     LA7B4
        ldy     #$10
LA7B4:  sty     tmp4+1
LA7B6:  rts

        .byte   $66,$67,$68,$70,$71,$72,$76,$77
        .byte   $78,$AC,$DC,$D9,$DA,$DB,$D9,$DA
        .byte   $DB,$D9,$DA,$DB,$D8,$D8
LA7CD:  ldy     #$00
        lda     menu_item
        asl     a
        tay
        ldx     $010D
        clc
        lda     LB5A0,y
        adc     LB66F,x
        sta     tmp0
        lda     LB5A1,y
        adc     #$00
        sta     tmp0+1
        ldx     $010E
        lda     $010D
        and     #$01
        sta     tmp6
        beq     LA7F4
        inx
LA7F4:  txa
        lsr     a
        jsr     LB521
        ldy     #$00
        lda     $010E
        and     #$01
        cmp     tmp6
        bne     LA80D
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jmp     LA811

LA80D:  lda     (tmp0),y
        and     #$0F
LA811:  sta     tmp6
        ldx     menu_item
        cpx     #$03
        bne     LA82B
        lsr     a
        cmp     #$04
        beq     LA82E
        tax
        lda     LA84D,x
        sta     tmp4
        lda     LA855,x
        sta     tmp4+1
        rts

LA82B:  lsr     a
        bne     LA831
LA82E:  jmp     LA751

LA831:  tax
        lda     LA83D,x
        sta     tmp4
        lda     LA845,x
        sta     tmp4+1
        rts

LA83D:  .byte   $5F,$28,$00,$50,$28,$50,$00,$50
LA845:  .byte   $10,$10,$10,$D0,$D0,$50,$D0,$90
LA84D:  .byte   $50,$50,$28,$28,$00,$00,$50,$50
LA855:  .byte   $D0,$D0,$D0,$D0,$D0,$D0,$90,$90
LA85D:  lda     $010D
        asl     a
        tay
        clc
        lda     #$62
        adc     LB57A,y
        sta     tmp0
        lda     #$79
        adc     LB57B,y
        sta     tmp0+1
        lda     $010E
        jsr     LB521
        jsr     LA92A
        lsr     tmp4+1
        lsr     tmp4+1
        lda     tmp4+1
        sta     tmp6
        lsr     a
        bne     LA888
        jmp     LA751

LA888:  tay
        lda     LA83D,y
        sta     tmp4
        lda     LA845,y
        sta     tmp4+1
        rts

LA894:  ldy     #$00
        lda     menu_item
        asl     a
        tay
        ldx     $010D
        clc
        lda     LB5A0,y
        adc     LB682,x
        sta     tmp0
        lda     LB5A1,y
        adc     #$00
        sta     tmp0+1
        lda     $010E
        lsr     a
        lsr     a
        jsr     LB521
        ldy     #$00
        lda     $010E
        and     #$02
        bne     LA8C8
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jmp     LA8CC

LA8C8:  lda     (tmp0),y
        and     #$0F
LA8CC:  sta     tmp6
        tax
        bne     LA8D4
        jmp     LA751

LA8D4:  lda     LB55A,x
        sta     tmp4
        lda     LB56A,x
        sta     tmp4+1
        rts

LA8DF:  lda     #$00
        sta     tmp4+1
        lda     $010E
        and     #$01
        bne     LA909
        ldy     #$00
        jsr     LA91A
        ldy     #$09
        jsr     LA8FB
        ldy     #$13
        jsr     LA91A
        ldy     #$1C
LA8FB:  lda     (tmp0),y
        and     #$0F
        tax
        lda     LB733,x
        clc
        adc     tmp4+1
        sta     tmp4+1
        rts

LA909:  ldy     #$00
        jsr     LA8FB
        ldy     #$0A
        jsr     LA91A
        ldy     #$13
        jsr     LA8FB
        ldy     #$1D
LA91A:  lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     LB733,x
        clc
        adc     tmp4+1
        sta     tmp4+1
        rts

LA92A:  lda     #$00
        sta     tmp4+1
        ldy     #$00
        jsr     LA935
        ldy     #$13
LA935:  lda     (tmp0),y
        and     #$0F
        clc
        adc     tmp4+1
        sta     tmp4+1
        lda     (tmp0),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     tmp4+1
        sta     tmp4+1
        rts

LA94A:  ldy     #$00
        jsr     LAA5E
        iny
        jsr     LAA5E
        lda     $0118
        beq     LA964
        cmp     #$02
        bcc     LA964
        lda     #$00
        sta     $012A
        jmp     LA992

LA964:  lda     $0128
        cmp     #$02
        bcc     LA9A1
        lda     $0127
        cmp     $0128
        beq     LA98A
        lsr     a
        sta     tmp0
        lda     $0127
        sec
        sbc     $0128
        cmp     tmp0
        bcc     LA9A7
        lsr     tmp0
        lda     $0128
        cmp     tmp0
        bcc     LA992
LA98A:  lda     #$E3
        sta     tmp0
        lda     #$B5
        bne     LA9AD
LA992:  lda     $0129
        ldx     $012A
        stx     $0129
        sta     $012A
        jmp     LA9A7

LA9A1:  ldx     $0129
        stx     $012A
LA9A7:  lda     #$C3
        sta     tmp0
        lda     #$B5
LA9AD:  jsr     LAA49
        cmp     #$FF
        bne     LA9CA
        jsr     LA9D9
        ldx     #$D0
        lda     tmp0
        ldy     menu_item
        beq     LA9C5
        ldx     #$50
        clc
        adc     #$60
LA9C5:  sta     tmp4
        stx     tmp4+1
        rts

LA9CA:  sta     tmp4
        lda     #$03
        sta     tmp0
        lda     #$B6
        sta     tmp0+1
        lda     (tmp0),y
        sta     tmp4+1
        rts

LA9D9:  lda     #$02
        sta     $0118
        lda     #$00
        sta     tmp0
        sta     tmp0+1
LA9E4:  ldx     tmp0+1
        cpx     #$08
        bcs     LAA40
        ldy     #$00
        lda     $0120,x
        and     #$0F
        cmp     $0118
        bcs     LAA28
        ldy     #$02
        lda     $0120,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     $0118
        bcs     LAA28
LAA04:  ldy     #$01
        lda     $011F,x
        and     #$0F
        cmp     $0118
        bcs     LAA28
        dec     $0118
        bne     LAA04
LAA15:  lda     $011F,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        beq     LAA15
        sta     $011F,x
        lda     #$02
        sta     $0118
        bne     LAA04
LAA28:  cpy     #$00
        beq     LAA3A
        dey
        tya
        clc
        adc     tmp0+1
        tay
        lda     LAA41,y
        clc
        adc     tmp0
        sta     tmp0
LAA3A:  inc     tmp0+1
        inc     tmp0+1
        bne     LA9E4
LAA40:  rts

LAA41:  .byte   $1B,$36,$09,$12,$03,$06,$01,$02
LAA49:  sta     tmp0+1
        lda     $0129
        asl     a
        asl     a
        adc     $012A
        ldy     menu_item
        beq     LAA5A
        adc     #$10
LAA5A:  tay
        lda     (tmp0),y
        rts

LAA5E:  lda     $011B
        sta     $0127,y
        ldx     #$03
        txa
        sta     $0129,y
        dex
LAA6B:  lda     $0127,y
        beq     LAA75
        cmp     $0118,x
        bcs     LAA7F
LAA75:  lda     $0118,x
        sta     $0127,y
        txa
        sta     $0129,y
LAA7F:  dex
        bpl     LAA6B
        lda     #$00
        ldx     $0129,y
        sta     $0118,x
        rts

LAA8B:  lda     #$00
        ldy     #$0E
LAA8F:  sta     $0118,y
        dey
        bpl     LAA8F
        sta     $0131
        tay
LAA99:  lda     (tmp0),y
LAA9B:  ldx     #$00
LAA9D:  cmp     LAE92,x
        bcc     LAAA9
        inx
        cpx     #$12
        bcc     LAA9D
LAAA7:  bcs     LAAA7
LAAA9:  lda     LAEA4,x
        cmp     #$0E
        bne     LAAB6
        jsr     LAB64
        jmp     LAA9B

LAAB6:  cmp     #$80
        bcc     LAABF
        inc     $0131
        and     #$0F
LAABF:  tax
        lda     $0118,x
        clc
        adc     #$01
        sta     $0118,x
        txa
        and     #$03
        tax
        lda     LAE86,x
        pha
        txa
        pha
        tya
        and     #$0F
        lsr     a
        tax
        lda     LAE8A,x
        tax
        pla
        lsr     a
        beq     LAAE1
        inx
LAAE1:  pla
        clc
        adc     $011F,x
        sta     $011F,x
        iny
        cpy     #$E8
        beq     LAB04
        lda     #$E4
        cpy     #$9C
        beq     LAB00
        lda     #$98
        cpy     #$50
        beq     LAB00
        lda     #$4C
        cpy     #$04
        bne     LAA99
LAB00:  tay
        jmp     LAA99

LAB04:  lda     menu_item
        bne     LAB53
        ldx     $012E
        beq     LAB53
        dex
        beq     LAB3E
        dex
        beq     LAB29
        clc
        lda     $011C
        adc     $0118
        adc     $011E
        adc     $0119
        sta     $0119
        lda     $011D
        bpl     LAB60
LAB29:  clc
        lda     $011D
        adc     $0118
        adc     $011C
        adc     $0119
        sta     $0119
        lda     $011E
        bpl     LAB60
LAB3E:  clc
        lda     $011D
        adc     $0118
        adc     $011E
        adc     $0119
        sta     $0119
        lda     $011C
        bpl     LAB60
LAB53:  lda     $0118
        clc
        adc     $011C
        adc     $011D
        adc     $011E
LAB60:  sta     $0118
        rts

LAB64:  lda     (tmp0),y
        and     #$0F
        tax
        lda     tmp0
        sec
        sbc     LB5B4,x
        sta     tmp4
        lda     tmp0+1
        sbc     #$00
        sta     tmp4+1
        lda     (tmp4),y
        rts

LAB7A:  jsr     LB433
        dec     bankswitch_lock
        lda     $010E
        lsr     a
        lsr     a
        tay
        lda     LB753,y
        jsr     LA6EF
LAB8B:  jsr     LA737
        ldx     tmp2
        lda     tmp4
        sta     ppu_queue,x
        inc     tmp2
        ldx     tmp2+1
        lda     tmp4+1
        sta     ram_queue,x
        inc     tmp2+1
        inc     $010E
        ldy     $010E
        tya
        cmp     LB758,y
        bcc     LAB8B
        cmp     #$13
        bne     LABB8
        lda     #$00
        sta     $010E
        jsr     LA6A4
LABB8:  ldx     tmp2
        stx     ppu_queue_write
        ldx     tmp2+1
        stx     ram_queue_write
        inc     bankswitch_lock
        rts

LABC3:  lda     menu_flags
        beq     LABC9
        rts

LABC9:  jsr     LAC82
        jmp     LABF6

LABCF:  jsr     WaitForNmi
        bit     pad1_pressed
        bmi     LAC3C
        bvs     LAC0A
        lda     pad1_pressed
        and     #$0F
        beq     LABCF
        tax
        lda     #$01
        sta     sfx_request
        ldy     menu_item
        lda     LB6A9,y
        tay
        lda     $012E,y
        clc
        adc     LAC79,x
        and     #$03
        sta     $012E,y
LABF6:  farcall SetOptionCursor, $F7, $F9
        farcall DrawMenuCursor, $F6, $F9
        jsr     HideUnusedSprites
        jmp     LABCF

LAC0A:  ldy     menu_item
        lda     LB6A9,y
        tay
        lda     $013A
        sta     $012E,y
        jsr     LAC56
        ldy     $0114
        lda     menu_item
        sta     $0114
        sty     menu_item
        farcall HighlightMenuItem, $F6, $F9
        farcall LoadMenuBgPalette, $F6, $F9
        farcall QueueMapTitle, $F6, $F9
        rts

LAC3C:  ldy     menu_item
        beq     LAC51
        lda     LB6A9,y
        tay
        lda     $012E,y
        and     #$01
        clc
        adc     menu_item
        sta     menu_item
LAC51:  lda     #$80
        sta     menu_flags
LAC56:  lda     #$20
        sta     sfx_request
        farcall CloseWindow, $FC, $F9
        lda     menu_item
        and     #$FE
        tay
        lda     LB69F,y
        sta     cursor_x
        lda     LB6A0,y
        sta     cursor_y
        lda     #$00
        sta     menu_request
        jmp     WaitForNmi

LAC79:  .byte   $00,$01,$FF,$00,$02,$00,$00,$00
        .byte   $FE
LAC82:  lda     #$40
        sta     sfx_request
        sta     menu_request
        lda     #$10
        sta     oam_used
        jsr     HideUnusedSprites
        farcall LoadMenuBgPalette, $F6, $F9
        lda     menu_item
        pha
        lda     #$0D
        sta     menu_item
        farcall QueueMapTitle, $F6, $F9
        pla
        sta     menu_item
        ldy     menu_item
        lda     LB6A9,y
        tay
        lda     $012E,y
        sta     $013A
        lda     #$00
        sta     window_slot
        ldy     menu_item
        lda     LB695,y
        sta     window_type
        ldx     LB696,y
        lda     LB6B2,x
        sta     window_x
        lda     LB6B3,x
        sta     window_y
        farcall OpenWindow, $FC, $F9
        rts

LACD9:  lda     $0107
        beq     LACE4
        lda     #$00
        sta     $0107
        rts

LACE4:  lda     #$00
        sta     $010D
LACE9:  ldx     ppu_queue_write
        lda     $010D
        asl     a
        pha
        tay
        lda     LB649,y
        ldy     menu_screen
        cpy     #$0A
        bcc     LACFD
        sbc     #$06
LACFD:  sta     ppu_queue,x
        sta     tmp0
        pla
        tay
        inx
        lda     LB64A,y
        sta     ppu_queue,x
        sta     tmp0+1
        inx
        lda     #$13
        sta     ppu_queue,x
        inx
        tay
        lda     #$DF
LAD17:  sta     ppu_queue,x
        inx
        dey
        bne     LAD17
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     tmp0
        sta     ram_queue,x
        inx
        lda     tmp0+1
        clc
        adc     #$38
        sta     ram_queue,x
        inx
        lda     #$13
        sta     ram_queue,x
        inx
        tay
        lda     #$01
LAD3A:  sta     ram_queue,x
        inx
        dey
        bne     LAD3A
        stx     ram_queue_write
        lda     menu_screen
        cmp     #$0D
        bcc     LAD58
        lda     $010D
        cmp     #$08
        bcc     LAD58
        farcall DrawFixedSprites, $F7, $F9
LAD58:  jsr     WaitForNmi
        inc     $010D
        lda     $010D
        cmp     #$13
        bcc     LACE9
        lda     #$00
        sta     $010D
        rts

LAD6B:  lda     sim_handshake
        beq     LADB1
        lda     #$00
        sta     sim_handshake
LAD75:  lda     sim_year
        sta     tmp0
        lda     sim_year+1
        sta     tmp0+1
        jsr     LBA0F
        lda     #$15
        jsr     LB8F4
        ldx     ppu_queue_write
        lda     #$7B
        sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     #$03
        sta     ppu_queue,x
        inx
        lda     sim_month
        asl     a
        asl     a
        tay
LADA1:  lda     LB6B8,y
        cmp     #$80
        beq     LADAF
        sta     ppu_queue,x
        inx
        iny
        bne     LADA1
LADAF:  stx     ppu_queue_write
LADB1:  rts

LADB2:  lda     population
        sta     tmp0
        lda     population+1
        sta     tmp0+1
        lda     population+2
        sta     tmp2
        jsr     LBA1B
        lda     #$16
        jmp     LB8F4

LADC9:  ldx     #$10
        stx     oam_used
        farcall DrawCornerSprites, $F7, $F9
        rts

LADD5:  ldx     #$2F
LADD7:  lda     #$00
        sta     oam_buffer+32,x
        dex
        bpl     LADD7
        rts

LADE0:  lda     #$28
        sta     menu_flags
        sta     main_thread_busy
        lda     pad1_pressed
        and     #$0F
        beq     LADF4
        ldx     #$04
        stx     $46
        bne     LAE02
LADF4:  lda     pad1_held
        and     #$0F
        beq     LAE05
        ldx     $46
        beq     LAE02
        dec     $46
        bne     LAE05
LAE02:  jsr     LAE0D
LAE05:  farcall DrawMarkerSprites, $F7, $F9
        rts

LAE0D:  ldx     #$01
        lsr     a
        bcs     LAE19
        lsr     a
        bcs     LAE28
        dex
        lsr     a
        bcc     LAE28
LAE19:  lda     $0138,x
        cmp     LB751,x
        bcs     LAE36
        clc
        adc     #$02
        sta     $0138,x
        rts

LAE28:  lda     $0138,x
        cmp     LB74F,x
        beq     LAE36
        sec
        sbc     #$02
        sta     $0138,x
LAE36:  rts

LAE37:  ldy     name_strings
        dey
        beq     LAE85
        sty     tmp0
        sty     tmp0+1
        ldy     #$01
        ldx     ppu_queue_write
        lda     #$62
        sta     ppu_queue,x
        inx
        lda     #$24
        sta     ppu_queue,x
        inx
        lda     tmp0
        sta     ppu_queue,x
        inx
LAE57:  lda     name_strings,y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp0
        bne     LAE57
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     #$62
        sta     ram_queue,x
        inx
        lda     #$5C
        sta     ram_queue,x
        inx
        lda     tmp0+1
        sta     ram_queue,x
        inx
        lda     #$59
LAE7B:  sta     ram_queue,x
        inx
        dec     tmp0+1
        bne     LAE7B
        stx     ram_queue_write
LAE85:  rts

LAE86:  .byte   $10,$01,$10,$01
LAE8A:  .byte   $00,$02,$04,$06,$04,$06,$00,$02
LAE92:  .byte   $20,$40,$50,$80,$90,$91,$A7,$B2
        .byte   $B4,$B5,$B6,$B9,$BD,$CE,$E0,$E2
        .byte   $E6,$FF
LAEA4:  .byte   $84,$86,$85,$80,$0E,$01,$00,$80
        .byte   $02,$01,$03,$00,$80,$03,$02,$00
        .byte   $03,$01
; Maps PRG RAM bank 0 at $6000 while calling banks $06 and $07, then bank 4 again
WithRamBank0:
        lda     #$00
        sta     MMC5_PRG_RAM_BANK
        inc     menu_screen
        farcall ClearGraphSeries, $F6, $F9
        farcall GraphScreenInit, $F7, $F9
        lda     #$04
        sta     MMC5_PRG_RAM_BANK
        rts

LAED2:  lda     #$00
        sta     MMC5_PRG_RAM_BANK
        farcall GraphScreenStep, $F7, $F9
        lda     #$04
        sta     MMC5_PRG_RAM_BANK
        rts

LAEE4:  lda     menu_screen
        cmp     #$04
        beq     LAEEC
        rts

LAEEC:  lda     #$02
        sta     MMC5_EXRAM_MODE
        lda     #$80
        sta     $0639
        sta     main_thread_busy
        lda     #$AC
        sta     cursor_x
        lda     #$34
        sta     cursor_y
        lda     #$00
        sta     budget_cursor
        sta     pad1_pressed
        sta     $011A
        lda     #$A0
        sta     menu_flags
        lda     $063A
        sta     tmp0
        lda     $063B
        sta     tmp0+1
        lda     $063C
        sta     tmp2
        jsr     LBA17
        lda     #$01
        jsr     LB8F4
        lda     funds
        sta     tmp0
        lda     funds+1
        sta     tmp0+1
        lda     funds+2
        sta     tmp2
        jsr     LBA1B
        lda     #$12
        jsr     LB8F4
        lda     $0652
        sta     tmp0
        lda     $0653
        sta     tmp0+1
        jsr     LBA0F
        lda     #$02
        jsr     LB8F4
        lda     $0650
        sta     tmp0
        lda     $0651
        sta     tmp0+1
        jsr     LBA0F
        lda     #$03
        jsr     LB8F4
        lda     $063D
        sta     tmp0
        lda     $063E
        sta     tmp0+1
        jsr     LBA0F
        lda     #$04
        jsr     LB8F4
        lda     $0654
        sta     tmp0
        lda     $0655
        sta     tmp0+1
        jsr     LBA0F
        lda     #$05
        jsr     LB8F4
        bit     loan_flags
        bpl     LAFD0
        lda     #$C3
        sta     tmp0
        lda     #$B7
        sta     tmp0+1
        lda     #$0C
        sta     tmp2
        lda     #$B8
        sta     tmp2+1
        lda     #$FF
        jsr     LA366
        jsr     LB040
        bit     loan_flags
        bvc     LAFBB
        lda     #$01
        sta     tmp0
        lda     #$B8
        sta     tmp0+1
        lda     #$4A
        sta     tmp2
        lda     #$B8
        sta     tmp2+1
        jmp     LAFCB

LAFBB:  lda     #$FC
        sta     tmp0
        lda     #$B7
        sta     tmp0+1
        lda     #$45
        sta     tmp2
        lda     #$B8
        sta     tmp2+1
LAFCB:  lda     #$FF
        jsr     LA366
LAFD0:  ldy     #$00
        ldx     #$03
        clc
LAFD5:  lda     $063A,y
        adc     funds,y
        sta     $064D,y
        iny
        dex
        bne     LAFD5
        jsr     LB44B
        jsr     LB39D
        jsr     LB330
        bcs     LAFF8
        lda     #$08
        jsr     LB340
        jsr     LB39D
        jsr     LB3EB
LAFF8:  ldy     #$00
        sty     budget_cursor
LAFFD:  jsr     LB2F4
        ldy     budget_cursor
        iny
        iny
        sty     budget_cursor
        cpy     #$0A
        bcc     LAFFD
        jsr     LB040
        lda     #$01
        sta     MMC5_EXRAM_MODE
        farcall DrawYear, $F7, $F9
        inc     menu_screen
        lda     #$00
        sta     budget_idle
        sta     budget_idle+1
        sta     budget_cursor
        farcall SetBudgetCursor, $F7, $F9
        farcall DrawIdleTimerSprites, $F7, $F9
        rts

LB038:  farcall BudgetScreenStep, $F7, $F9
        rts

LB040:  jsr     FlushPpuQueue
LB043:  jsr     FlushRamQueue
        lda     ppu_queue_read
        cmp     ppu_queue_write
        bne     LB040
        lda     ram_queue_read
        cmp     ram_queue_write
        bne     LB043
        rts

LB053:  lda     menu_screen
        cmp     #$06
        beq     LB05B
        rts

LB05B:  lda     #$02
        sta     MMC5_EXRAM_MODE
        farcall DrawYear, $F7, $F9
        lda     #$00
        sta     $013D
        lda     #$80
        sta     menu_flags
        inc     menu_screen
        ldx     city_class
        lda     #$04
        jsr     LB855
        ldx     difficulty
        lda     #$05
        jsr     LB855
LB084:  lda     #$00
        sta     tmp0+1
        sta     tmp2
        lda     $013D
        asl     a
        tax
        lda     LBED3,x
        sta     tmp4
        lda     LBED4,x
        sta     tmp4+1
        ldy     $013D
        ldx     LBEC7,y
        ldy     #$00
        cpx     #$01
        bne     LB0A9
        lda     (tmp4),y
        bmi     LB0EA
LB0A9:  lda     (tmp4),y
        sta     tmp0,y
        iny
        dex
        bne     LB0A9
        dey
        lda     (tmp4),y
        bpl     LB0D4
        ldy     $013D
        cpy     #$03
        beq     LB0C2
        cpy     #$06
        bne     LB0D4
LB0C2:  ldx     LBEC7,y
        ldy     #$00
        sec
LB0C8:  lda     #$00
        sbc     tmp0,y
        sta     tmp0,y
        iny
        dex
        bne     LB0C8
LB0D4:  jsr     LBA1F
        lda     $013D
        clc
        adc     #$17
        jsr     LB8F4
        inc     $013D
        lda     $013D
        cmp     #$0B
        bcc     LB084
LB0EA:  lda     #$0B
        sta     $013D
LB0EF:  lda     $013D
        sec
        sbc     #$0B
        sta     tmp6+1
        tax
        lda     $066A,x
        bmi     LB10D
        tax
        lda     tmp6+1
        jsr     LB855
        inc     $013D
        lda     $013D
        cmp     #$0F
        bcc     LB0EF
LB10D:  jsr     LB040
        lda     #$01
        sta     MMC5_EXRAM_MODE
        rts

LB116:  bit     pad1_pressed
        bvc     LB11F
        lda     #$40
        sta     menu_flags
LB11F:  rts

LB120:  lda     menu_item
        pha
        lda     #$0B
        sta     menu_item
        jsr     LB440
        pla
        sta     menu_item
        inc     main_thread_busy
        lda     #$00
        sta     $011C
        inc     menu_screen
        rts

LB13C:  lda     $011C
        cmp     #$21
        bcs     LB153
        jsr     LB162
        lda     $011C
        clc
        adc     #$01
        sta     $011C
        cmp     #$21
        bcc     LB161
LB153:  bit     pad1_pressed
        bvc     LB161
        lda     #$40
        sta     menu_flags
        lda     #$00
        sta     main_thread_busy
LB161:  rts

LB162:  cmp     #$0E
        bcc     LB1A7
        beq     LB1C5
        cmp     #$0F
        beq     LB177
        cmp     #$13
        bcc     LB1DC
        cmp     #$1B
        bcc     LB178
        jmp     LB214

LB177:  rts

LB178:  lda     $011C
        sec
        sbc     #$13
        and     #$FE
        tax
        lda     $0698,x
        sta     tmp0
        lda     $0699,x
        sta     tmp0+1
        lda     $011C
        lsr     a
        bcc     LB198
        lda     #$90
        ldy     #$16
        jmp     LB226

LB198:  lsr     tmp0+1
        ror     tmp0
        lsr     tmp0+1
        ror     tmp0
        lsr     tmp0+1
        ror     tmp0
        jmp     LB1B9

LB1A7:  lda     $011C
        jsr     LB253
        ldx     $011C
        lda     LB52B,x
        bne     LB1B9
LB1B5:  lda     #$00
        sta     tmp0+1
LB1B9:  jsr     LBA0F
        ldx     $011C
        lda     LB539,x
        jmp     LB8F4

LB1C5:  lda     coal_plant_count
        clc
        adc     nuclear_plant_count
        sta     tmp0
        lda     #$00
        adc     #$00
        sta     tmp0+1
        jsr     LBA0F
        lda     #$36
        jmp     LB8F4

LB1DC:  lda     $011C
        jsr     LB253
        jsr     LBA0F
        lda     tmp0
        pha
        ldy     #$03
        ldx     #$00
LB1EC:  lda     tmp0+1,x
        sta     tmp0,x
        inx
        dey
        bne     LB1EC
        ldx     $011C
        lda     LB539,x
        jsr     LB8F4
        pla
        sta     tmp0
        lda     #$00
        sta     tmp0+1
        sta     tmp2
        sta     tmp2+1
        ldx     $011C
        lda     LB539,x
        clc
        adc     #$03
        jmp     LB8F4

LB214:  lda     $011C
        sec
        sbc     #$1B
        jsr     LB253
        lda     $0696
        ldy     $0697
        jmp     LB226

LB226:  pha
        tya
        pha
        ldx     #$64
        jsr     LBA7E
        ldx     #$02
LB230:  lda     tmp0,x
        sta     tmp2+1,x
        dex
        bpl     LB230
        pla
        sta     tmp0+1
        pla
        sta     tmp0
        bne     LB247
        lda     tmp0
        bne     LB247
        ldx     #$00
        beq     LB24E
LB247:  lda     #$00
        sta     tmp2
        jsr     LBAF6
LB24E:  stx     tmp0
        jmp     LB1B5

LB253:  asl     a
        tax
        lda     LB26C,x
        sta     tmp0
        lda     LB26D,x
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0+1
        stx     tmp0
        rts

LB26C:  .byte   $77
LB26D:  .byte   $06,$7B,$06,$79,$06,$90,$06,$92
        .byte   $06,$94,$06,$96,$06,$81,$06,$7F
        .byte   $06,$85,$06,$84,$06,$83,$06,$89
        .byte   $06,$88,$06,$8A,$06,$8A,$06,$8A
        .byte   $06,$8C,$06,$8E,$06
LB292:  farcall DrawValueList, $F7, $F9
        rts

LB29A:  ldx     $0120
        lda     $061A,x
        inx
        sta     tmp0
        lda     $061A,x
        inx
        stx     $0120
        sta     tmp0+1
        jsr     LBA0F
        lda     $011F
        jmp     LB8F4

LB2B5:  bit     pad1_pressed
        bvc     LB2BE
        lda     #$40
        sta     menu_flags
LB2BE:  rts

LB2BF:  lda     menu_screen
        cmp     #$0C
        bne     LB2D0
        farcall LoanScreenInit, $F7, $F9
        inc     menu_screen
LB2D0:  rts

LB2D1:  farcall LoanScreenStep, $F7, $F9
        rts

LB2D9:  farcall AdjustBudgetValue, $F6, $F9
        jsr     LB39D
        jsr     LB330
        bcs     LB2F4
        lda     budget_cursor
        jsr     LB340
        jsr     LB39D
        jsr     LB4AE
LB2F4:  jsr     LB9FF
        ldy     budget_cursor
        lda     LB76C,y
        jsr     LB8F4
        lda     budget_cursor
        and     #$FE
        beq     LB328
        jsr     LB4AE
        lda     #$00
        sta     tmp0+1
        lda     budget_cursor
        lsr     a
        tay
        dey
        lda     $0591,y
        sta     tmp0
        jsr     LBA0F
        ldy     budget_cursor
        lda     LB778,y
        jsr     LB8F4
        jsr     LB404
LB328:  farcall StoreBudgetValues, $F7, $F9
        rts

LB330:  ldy     #$00
        ldx     #$03
        sec
LB335:  lda     $064D,y
        sbc     $0647,y
        iny
        dex
        bne     LB335
        rts

LB340:  and     #$FE
        pha
        ldx     #$03
        ldy     #$00
        sec
LB348:  lda     $0647,y
        sbc     $064D,y
        sta     tmp0,y
        iny
        dex
        bne     LB348
        pla
        tay
LB357:  lda     budget_values,y
        sec
        sbc     tmp0
        lda     budget_values+1,y
        sbc     tmp0+1
        lda     #$00
        sbc     tmp2
        bcs     LB38B
        lda     tmp0
        sec
        sbc     budget_values,y
        sta     tmp0
        lda     tmp0+1
        sbc     budget_values+1,y
        sta     tmp0+1
        lda     tmp2
        sbc     #$00
        sta     tmp2
        lda     #$00
        sta     budget_values,y
        sta     budget_values+1,y
        dey
        dey
        bne     LB357
LB389:  beq     LB389
LB38B:  lda     budget_values,y
        sec
        sbc     tmp0
        sta     budget_values,y
        lda     budget_values+1,y
        sbc     tmp0+1
        sta     budget_values+1,y
        rts

LB39D:  lda     #$00
        sta     tmp0
        sta     tmp0+1
        sta     tmp2
        ldy     #$02
LB3A7:  lda     budget_values,y
        clc
        adc     tmp0
        sta     tmp0
        lda     budget_values+1,y
        adc     tmp0+1
        sta     tmp0+1
        lda     #$00
        adc     tmp2
        sta     tmp2
        iny
        iny
        cpy     #$0A
        bcc     LB3A7
        ldy     #$02
LB3C4:  lda     tmp0,y
        sta     $0647,y
        sta     $064A,y
        dey
        bpl     LB3C4
        bit     loan_flags
        bvc     LB3E7
        ldx     #$03
        ldy     #$00
        clc
LB3DA:  lda     tmp0,y
        adc     LB3E8,y
        sta     $064A,y
        iny
        dex
        bne     LB3DA
LB3E7:  rts

LB3E8:  .byte   $F4,$01,$00
LB3EB:  lda     #$02
        sta     budget_cursor
LB3F0:  jsr     LB4AE
        jsr     WaitForNmi
        inc     budget_cursor
        inc     budget_cursor
        lda     budget_cursor
        cmp     #$0A
        bcc     LB3F0
        rts

LB404:  jsr     LBAAB
        jsr     LBA1B
        lda     #$11
        jsr     LB8F4
        ldx     #$03
        ldy     #$00
        sec
LB414:  lda     $064D,y
        sbc     $064A,y
        sta     tmp0,y
        iny
        dex
        bne     LB414
        lda     tmp2
        bpl     LB428
        inc     $06CB
LB428:  jsr     LBA1B
        lda     #$13
        jmp     LB8F4

LB430:  jsr     WaitForNmi
LB433:  lda     ram_queue_write
        cmp     ram_queue_read
        bne     LB430
        lda     ppu_queue_write
        cmp     ppu_queue_read
        bne     LB430
        rts

LB440:  lda     menu_item
        ora     #$80
        sta     $0105
        jmp     WaitForNmi

LB44B:  lda     #$02
        sta     budget_cursor
LB450:  and     #$FE
        tay
        lda     LBEE9,y
        sta     tmp0
        lda     LBEEA,y
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0+1
        stx     tmp0
        lda     budget_cursor
        lsr     a
        tay
        dey
        lda     $0591,y
        tax
        jsr     LBA7E
        ldy     #$02
LB478:  lda     tmp0,y
        sta     tmp2+1,y
        dey
        bpl     LB478
        lda     #$00
        sta     tmp2
        sta     tmp0+1
        lda     #$64
        sta     tmp0
        jsr     LBAF6
        lda     budget_cursor
        and     #$FE
        tay
        txa
        sta     budget_values,y
        lda     tmp6
        sta     budget_values+1,y
        jsr     WaitForNmi
        inc     budget_cursor
        inc     budget_cursor
        lda     budget_cursor
        cmp     #$0A
        bcc     LB450
        rts

LB4AE:  lda     budget_cursor
        and     #$FE
        tay
        pha
        lda     budget_values,y
        sta     tmp0
        lda     budget_values+1,y
        sta     tmp0+1
        ldx     #$64
        jsr     LBA7E
        ldy     #$02
LB4C6:  lda     tmp0,y
        sta     tmp2+1,y
        dey
        bpl     LB4C6
        pla
        tay
        lda     LBEE9,y
        sta     tmp0
        lda     LBEEA,y
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        tax
        iny
        lda     (tmp0),y
        sta     tmp0+1
        bne     LB4EF
        cpx     #$00
        bne     LB4EF
        ldx     #$64
        bne     LB4F8
LB4EF:  stx     tmp0
        lda     #$00
        sta     tmp2
        jsr     LBAF6
LB4F8:  lda     budget_cursor
        lsr     a
        tay
        dey
        txa
        sta     $0591,y
        rts

; A = index; jumps through the big-endian words after the JSR (never returns)
JumpTableBigEndian:
        asl     a
        sta     tmp0
        sec
        pla
        adc     tmp0
        sta     tmp0
        pla
        adc     #$00
        sta     tmp0+1
        ldy     #$00
        lda     (tmp0),y
        pha
        iny
        lda     (tmp0),y
        sta     tmp0
        pla
        sta     tmp0+1
        jmp     (tmp0)

LB521:  clc
        adc     tmp0
        sta     tmp0
        bcc     LB52A
        inc     tmp0+1
LB52A:  rts

LB52B:  .byte   $01,$01,$01,$01,$01,$01,$01,$01
        .byte   $01,$00,$00,$00,$00,$00
LB539:  .byte   $22,$24,$26,$28,$2A,$2C,$2E,$2F
        .byte   $30,$31,$32,$33,$34,$35,$36,$3F
        .byte   $40,$41,$42,$37,$38,$39,$3A,$3B
        .byte   $3C,$3D,$3E,$23,$25,$27,$29,$2B
        .byte   $2D
LB55A:  .byte   $5F,$5F,$28,$28,$00,$00,$50,$50
        .byte   $28,$28,$50,$50,$00,$00,$50,$50
LB56A:  .byte   $10,$10,$10,$10,$10,$10,$D0,$D0
        .byte   $D0,$D0,$50,$50,$D0,$D0,$90,$90
LB57A:  .byte   $00
LB57B:  .byte   $00,$26,$00,$4C,$00,$72,$00,$98
        .byte   $00,$BE,$00,$E4,$00,$0A,$01,$30
        .byte   $01,$56,$01,$7C,$01,$A2,$01,$C8
        .byte   $01,$EE,$01,$14,$02,$3A,$02,$60
        .byte   $02,$86,$02,$AC,$02
LB5A0:  .byte   $ED
LB5A1:  .byte   $83,$90,$76,$1F,$82,$D4,$82,$62
        .byte   $79,$6A,$81,$B5,$80,$00,$80,$BB
        .byte   $83,$89,$83
LB5B4:  .byte   $4C,$4D,$01,$98,$99,$9A,$4E,$02
        .byte   $E4,$E5,$E6,$E7,$9B,$4F,$03,$51
        .byte   $52,$55,$B1,$54,$FF,$FF,$FF,$57
        .byte   $FF,$FF,$FF,$B3,$FF,$FF,$FF,$5C
        .byte   $5C,$5C,$5C,$5E,$FF,$FF,$FF,$5E
        .byte   $FF,$FF,$FF,$5E,$FF,$FF,$FF,$00
        .byte   $53,$56,$B2,$53,$FF,$FF,$FF,$56
        .byte   $FF,$FF,$FF,$B2,$FF,$FF,$FF,$00
        .byte   $5D,$5D,$5D,$5D,$FF,$FF,$FF,$5D
        .byte   $FF,$FF,$FF,$5D,$FF,$FF,$FF,$50
        .byte   $50,$D0,$10,$50,$FF,$FF,$FF,$D0
        .byte   $FF,$FF,$FF,$10,$FF,$FF,$FF,$50
        .byte   $50,$50,$50,$50,$FF,$FF,$FF,$50
        .byte   $FF,$FF,$FF,$50,$FF,$FF,$FF
LB623:  .byte   $00
LB624:  .byte   $60,$30,$61,$60,$62,$90,$63,$C0
        .byte   $64,$F0,$65,$20,$67,$50,$68,$80
        .byte   $69,$B0,$6A,$E0,$6B,$10,$6D,$40
        .byte   $6E,$70,$6F,$A0,$70,$D0,$71,$00
        .byte   $73,$30,$74,$60,$75
LB649:  .byte   $09
LB64A:  .byte   $25,$29,$25,$49,$25,$69,$25,$89
        .byte   $25,$A9,$25,$C9,$25,$E9,$25,$09
        .byte   $26,$29,$26,$49,$26,$69,$26,$89
        .byte   $26,$A9,$26,$C9,$26,$E9,$26,$09
        .byte   $27,$29,$27,$49,$27
LB66F:  .byte   $00,$09,$13,$1C,$26,$2F,$39,$42
        .byte   $4C,$55,$5F,$68,$72,$7B,$85,$8E
        .byte   $98,$A1,$AB
LB682:  .byte   $00,$00,$05,$05,$0A,$0A,$0F,$0F
        .byte   $14,$14,$19,$19,$1E,$1E,$23,$23
        .byte   $28,$28,$2D
LB695:  .byte   $09
LB696:  .byte   $00,$07,$02,$00,$00,$00,$00,$08
        .byte   $04
LB69F:  .byte   $24
LB6A0:  .byte   $48,$24,$68,$00,$00,$00,$00,$24
        .byte   $B8
LB6A9:  .byte   $00,$FF,$01,$FF,$FF,$FF,$FF,$FF
        .byte   $02
LB6B2:  .byte   $07
LB6B3:  .byte   $04,$07,$0A,$07,$11
LB6B8:  .byte   $13,$0A,$17,$80,$0F,$0E,$0B,$80
        .byte   $16,$0A,$1B,$80,$0A,$19,$1B,$80
        .byte   $16,$0A,$22,$80,$13,$1E,$17,$80
        .byte   $13,$1E,$15,$80,$0A,$1E,$10,$80
        .byte   $1C,$0E,$19,$80,$18,$0C,$1D,$80
        .byte   $17,$18,$1F,$80,$0D,$0E,$0C,$80
        .byte   $00,$07,$0E,$26,$25,$06,$35,$DF
        .byte   $58,$AC,$AD,$3A,$46,$25,$06,$DF
        .byte   $A8,$A9,$AA,$AB,$DF,$66,$25,$06
        .byte   $DF,$B8,$B9,$BA,$BB,$DF,$86,$25
        .byte   $06,$DF,$C8,$C9,$CA,$CB,$32,$26
        .byte   $5D,$06,$08,$01,$08,$C8,$C8,$08
        .byte   $46,$5D,$06,$01,$C8,$C8,$C8,$C8
        .byte   $01,$66,$5D,$06,$01,$C8,$C8,$C8
        .byte   $C8,$01,$86,$5D,$06,$01,$C8,$C8
        .byte   $C8,$C8,$08
LB733:  .byte   $00,$01,$01,$02,$01,$02,$02,$03
        .byte   $01,$02,$02,$03,$02,$03,$03,$04
LB743:  .byte   $00,$80,$00,$00,$80,$80,$80,$80
        .byte   $00,$00,$40,$40
LB74F:  .byte   $3C,$45
LB751:  .byte   $AA,$AB
LB753:  .byte   $04,$04,$04,$04,$03
LB758:  .byte   $04,$04,$04,$04,$04,$08,$08,$08
        .byte   $08,$0C,$0C,$0C,$0C,$10,$10,$10
        .byte   $10,$13,$13,$13
LB76C:  .byte   $00,$00,$07,$07,$08,$08,$09,$09
        .byte   $0A,$0A,$0B,$0B
LB778:  .byte   $00,$00,$0C,$0C,$0D,$0D,$0E,$0E
        .byte   $0F,$0F,$10,$10
LB784:  .byte   $E0,$D8,$D0
LB787:  .byte   $D0,$02,$EA,$AE,$D8,$02,$EB,$AE
        .byte   $E0,$02,$EC,$AE,$D0,$01,$ED,$B6
        .byte   $D8,$01,$ED,$B6,$E0,$01,$EE,$B6
        .byte   $D0,$01,$EF,$C6,$D8,$01,$EF,$C6
        .byte   $E0,$01,$F0,$C6,$D0,$03,$F1,$CE
        .byte   $D8,$03,$F1,$CE,$E0,$03,$F1,$CE
        .byte   $D0,$03,$F6,$D6,$D8,$03,$F6,$D6
        .byte   $E0,$03,$F6,$D6,$84,$26,$04,$7B
        .byte   $7C,$7D,$7E,$90,$26,$01,$24,$79
        .byte   $26,$03,$10,$11,$12,$99,$26,$03
        .byte   $20,$21,$22,$B9,$26,$03,$30,$31
        .byte   $32,$D8,$26,$06,$13,$14,$15,$16
        .byte   $17,$18,$F8,$26,$06,$23,$24,$25
        .byte   $26,$27,$28,$18,$27,$06,$33,$34
        .byte   $35,$36,$37,$38,$FF,$96,$26,$01
        .byte   $00,$FF,$8F,$26,$01,$7F,$94,$26
        .byte   $03,$05,$00,$00,$FF,$84,$5E,$04
        .byte   $45,$45,$45,$45,$90,$5E,$01,$0B
        .byte   $79,$5E,$03,$D7,$D7,$D7,$99,$5E
        .byte   $03,$D7,$D7,$D7,$B9,$5E,$03,$D7
        .byte   $D7,$D7,$D8,$5E,$06,$17,$17,$17
        .byte   $17,$17,$17,$F8,$5E,$06,$17,$17
        .byte   $17,$17,$17,$17,$18,$5F,$06,$17
        .byte   $17,$17,$17,$17,$17,$FF,$96,$5E
        .byte   $01,$05,$FF,$8F,$5E,$01,$05,$94
        .byte   $5E,$03,$05,$05,$05,$FF
LB855:  sta     tmp6+1
        stx     tmp6
        ldx     ppu_queue_write
        asl     a
        tay
        lda     LBB2F,y
        sta     ppu_queue,x
        inx
        lda     LBB30,y
        sta     ppu_queue,x
        inx
        ldy     tmp6+1
        lda     LBB49,y
        sta     ppu_queue,x
        sta     tmp4+1
        inx
        lda     tmp6+1
        asl     a
        tay
        lda     LBB63,y
        sta     tmp0
        lda     LBB64,y
        sta     tmp0+1
        ldy     tmp6+1
        lda     tmp6
        beq     LB896
        sta     tmp4
        lda     #$00
        clc
LB88F:  adc     LBB56,y
        dec     tmp4
        bne     LB88F
LB896:  tay
LB897:  lda     (tmp0),y
        sta     ppu_queue,x
        inx
        iny
        dec     tmp4+1
        bne     LB897
        stx     ppu_queue_write
        ldx     ram_queue_write
        lda     tmp6+1
        cmp     #$06
        bcs     LB8F3
        asl     a
        tay
        lda     LBB2F,y
        sta     ram_queue,x
        inx
        lda     LBB30,y
        clc
        adc     #$38
        sta     ram_queue,x
        inx
        ldy     tmp6+1
        lda     LBB49,y
        sta     ram_queue,x
        sta     tmp4+1
        inx
        lda     tmp6+1
        asl     a
        tay
        lda     LBB7D,y
        sta     tmp0
        lda     LBB7E,y
        sta     tmp0+1
        ldy     tmp6
        lda     $013D
        cmp     #$0B
        bne     LB8E7
        lda     (tmp0),y
        ora     #$80
        bne     LB8E9
LB8E7:  lda     (tmp0),y
LB8E9:  sta     ram_queue,x
        inx
        dec     tmp4+1
        bne     LB8E9
        stx     ram_queue_write
LB8F3:  rts

LB8F4:  sta     $0118
        cmp     #$06
        beq     LB903
        cmp     #$0B
        beq     LB903
        cmp     #$10
        bne     LB904
LB903:  rts

LB904:  tay
        ldx     LBCEC,y
        jsr     LB9BF
        ldx     $0118
LB90E:  lda     tmp0,y
        clc
        adc     LBD3B,x
        sta     tmp0,y
        dey
        bpl     LB90E
        ldx     ppu_queue_write
        lda     $0118
        asl     a
        tay
        lda     LBD8A,y
        sta     ppu_queue,x
        inx
        lda     LBD8B,y
        sta     ppu_queue,x
        inx
        ldy     $0118
        lda     LBE28,y
        sta     ppu_queue,x
        inx
        tay
        dey
LB93C:  lda     tmp0,y
        sta     ppu_queue,x
        inx
        dey
        bpl     LB93C
        stx     ppu_queue_write
        jsr     LB980
        ldx     ram_queue_write
        lda     $0118
        cmp     #$22
        bcs     LB97F
        asl     a
        tay
        lda     LBD8A,y
        sta     ram_queue,x
        inx
        lda     LBD8B,y
        clc
        adc     #$38
        sta     ram_queue,x
        inx
        ldy     $0118
        lda     LBE28,y
        sta     ram_queue,x
        inx
        tay
        dey
LB973:  lda     tmp0,y
        sta     ram_queue,x
        inx
        dey
        bpl     LB973
        stx     ram_queue_write
LB97F:  rts

LB980:  lda     #$00
        sta     $011B
        ldx     $0118
        lda     LBE28,x
        tay
        dey
LB98D:  lda     tmp0,y
        bmi     LB9B2
        ldx     $011B
        bne     LB9A9
        cpy     #$00
        beq     LB9A9
        inc     $011B
        tax
        lda     #$0B
        cpx     #$24
        beq     LB9B8
        cpx     #$2D
        beq     LB9B8
LB9A9:  ldx     $0118
        lda     LBE77,x
        jmp     LB9B8

LB9B2:  ldx     $0118
        lda     LBE9F,x
LB9B8:  sta     tmp0,y
        dey
        bpl     LB98D
        rts

LB9BF:  lda     #$00
        sta     tmp6+1
        ldy     $0118
        lda     LBE28,y
        tay
        dey
LB9CB:  lda     tmp0,y
        bne     LB9DA
        stx     tmp0,y
        dey
        bpl     LB9CB
        iny
        ldx     #$00
        stx     tmp0,y
LB9DA:  ldx     $0118
        lda     #$24
        cpx     #$1B
        beq     LB9F9
        lda     #$2D
        cpx     #$1A
        beq     LB9F4
        cpx     #$1D
        bne     LB9FE
        ldx     $0667
        bpl     LB9FE
        bmi     LB9F9
LB9F4:  ldx     $0662
        bpl     LB9FE
LB9F9:  iny
        sta     tmp0,y
        dey
LB9FE:  rts

LB9FF:  lda     budget_cursor
        and     #$FE
        tay
        lda     budget_values,y
        sta     tmp0
        lda     budget_values+1,y
        sta     tmp0+1
LBA0F:  ldy     #$00
        sty     tmp2
        ldx     #$03
        bne     LBA21
LBA17:  ldx     #$04
        bne     LBA21
LBA1B:  ldx     #$06
        bne     LBA21
LBA1F:  ldx     #$05
LBA21:  ldy     #$00
        sty     tmp2+1
        sty     tmp4
        sty     tmp4+1
        sty     tmp6
        sty     tmp6+1
LBA2D:  ldy     #$00
LBA2F:  lda     tmp0
        cmp     LBA77,x
        lda     tmp0+1
        sbc     LBA70,x
        lda     tmp2
        sbc     LBA69,x
        bcc     LBA58
        lda     tmp0
        sbc     LBA77,x
        sta     tmp0
        lda     tmp0+1
        sbc     LBA70,x
        sta     tmp0+1
        lda     tmp2
        sbc     LBA69,x
        sta     tmp2
        iny
        bne     LBA2F
LBA58:  sty     tmp2,x
        dex
        bpl     LBA2D
        ldx     #$00
LBA5F:  lda     tmp2,x
        sta     tmp0+1,x
        inx
        cpx     #$06
        bne     LBA5F
        rts

LBA69:  .byte   $00,$00,$00,$00,$01,$0F,$98
LBA70:  .byte   $00,$00,$03,$27,$86,$42,$96
LBA77:  .byte   $0A,$64,$E8,$10,$A0,$40,$80
LBA7E:  lda     tmp0+1
        sta     MMC5_MUL_A
        stx     MMC5_MUL_B
        lda     MMC5_MUL_A
        sta     tmp2
        lda     MMC5_MUL_B
        sta     tmp2+1
        lda     tmp0
        sta     MMC5_MUL_A
        lda     #$64
        lda     MMC5_MUL_A
        sta     tmp0
        lda     MMC5_MUL_B
        clc
        adc     tmp2
        sta     tmp0+1
        lda     tmp2+1
        adc     #$00
        sta     tmp2
        rts

LBAAB:  lda     #$DC
        sta     tmp6
        ldy     #$00
        ldx     #$03
        sec
LBAB4:  lda     $063A,y
        sbc     $0647,y
        sta     tmp0,y
        iny
        dex
        bne     LBAB4
        bcs     LBAD9
        lda     #$7F
        sta     tmp6
        ldy     #$00
        ldx     #$03
        sec
LBACC:  lda     $0647,y
        sbc     $063A,y
        sta     tmp0,y
        iny
        dex
        bne     LBACC
LBAD9:  ldx     ppu_queue_write
        lda     #$AF
        sta     ppu_queue,x
        inx
        lda     #$26
        sta     ppu_queue,x
        inx
        lda     #$01
        sta     ppu_queue,x
        inx
        lda     tmp6
        sta     ppu_queue,x
        inx
        stx     ppu_queue_write
        rts

LBAF6:  jsr     LBB02
        asl     tmp2+1
        rol     tmp4
        rol     tmp4+1
        jmp     LBB06

LBB02:  ldx     #$00
        stx     tmp6
LBB06:  lda     tmp2+1
        cmp     tmp0
        lda     tmp4
        sbc     tmp0+1
        lda     tmp4+1
        sbc     tmp2
        bcc     LBB2E
        inx
        bne     LBB19
        inc     tmp6
LBB19:  sec
        lda     tmp2+1
        sbc     tmp0
        sta     tmp2+1
        lda     tmp4
        sbc     tmp0+1
        sta     tmp4
        lda     tmp4+1
        sbc     tmp2
        sta     tmp4+1
        bcs     LBB06
LBB2E:  rts

LBB2F:  .byte   $87
LBB30:  .byte   $26,$C7,$26,$07,$27,$47,$27,$36
        .byte   $26,$78,$26,$CA,$24,$2A,$25,$8A
        .byte   $25,$EA,$25,$4A,$26,$AA,$26,$0A
        .byte   $27
LBB49:  .byte   $09,$09,$09,$09,$08,$04,$12,$12
        .byte   $12,$12,$12,$12,$12
LBB56:  .byte   $09,$09,$09,$09,$08,$04,$12,$12
        .byte   $12,$12,$12,$12,$12
LBB63:  .byte   $CE
LBB64:  .byte   $BB,$CE,$BB,$CE,$BB,$CE,$BB,$89
        .byte   $BB,$BF,$BB,$14,$BC,$14,$BC,$14
        .byte   $BC,$14,$BC,$14,$BC,$14,$BC,$14
        .byte   $BC
LBB7D:  .byte   $0D
LBB7E:  .byte   $BC,$0D,$BC,$0D,$BC,$0D,$BC,$B9
        .byte   $BB,$CB,$BB,$1F,$12,$15,$15,$0A
        .byte   $10,$0E,$DC,$1D,$18,$20,$17,$DC
        .byte   $DC,$DC,$DC,$0C,$12,$1D,$22,$DC
        .byte   $DC,$DC,$DC,$0C,$0A,$19,$12,$1D
        .byte   $0A,$15,$DC,$09,$0A,$0B,$0C,$0D
        .byte   $0E,$10,$11,$09,$12,$13,$14,$15
        .byte   $16,$17,$18,$05,$05,$05,$05,$06
        .byte   $06,$AD,$AE,$AF,$DC,$27,$28,$29
        .byte   $2A,$24,$25,$26,$DC,$04,$05,$05
        .byte   $0C,$1B,$12,$16,$0E,$DC,$DC,$DC
        .byte   $DC,$19,$18,$15,$15,$1E,$1D,$12
        .byte   $18,$17,$D0,$D1,$D2,$D3,$D4,$D5
        .byte   $D6,$D7,$D8,$1D,$0A,$21,$0E,$1C
        .byte   $DC,$DC,$DC,$DC,$1D,$1B,$0A,$0F
        .byte   $0F,$12,$0C,$DC,$DC,$00,$01,$02
        .byte   $03,$04,$05,$06,$07,$08,$0F,$12
        .byte   $1B,$0E,$1C,$DC,$DC,$DC,$DC,$05
        .byte   $05,$04,$05,$05,$06,$05,$42,$65
        .byte   $63,$6F,$6D,$65,$20,$54,$6F,$77
        .byte   $6E,$20,$20,$20,$20,$20,$20,$20
        .byte   $42,$65,$63,$6F,$6D,$65,$20,$43
        .byte   $69,$74,$79,$20,$20,$20,$20,$20
        .byte   $20,$20,$42,$65,$63,$6F,$6D,$65
        .byte   $20,$43,$61,$70,$69,$74,$61,$6C
        .byte   $20,$20,$20,$20,$42,$65,$63,$6F
        .byte   $6D,$65,$20,$4D,$65,$74,$72,$6F
        .byte   $70,$6F,$6C,$69,$73,$20,$42,$65
        .byte   $63,$6F,$6D,$65,$20,$4D,$65,$67
        .byte   $61,$72,$6F,$70,$6F,$6C,$69,$73
        .byte   $46,$69,$72,$65,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$46,$6C,$6F,$6F,$64,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$20,$20,$41,$69,$72,$20
        .byte   $43,$72,$61,$73,$68,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$54,$6F
        .byte   $72,$6E,$61,$64,$6F,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20,$20,$20
        .byte   $45,$61,$72,$74,$68,$71,$75,$61
        .byte   $6B,$65,$20,$20,$20,$20,$20,$20
        .byte   $20,$20,$4D,$6F,$6E,$73,$74,$65
        .byte   $72,$20,$41,$74,$74,$61,$63,$6B
        .byte   $20,$20,$20,$20,$4D,$65,$6C,$74
        .byte   $20,$44,$6F,$77,$6E,$20,$20,$20
        .byte   $20,$20,$20,$20,$20,$20
LBCEC:  .byte   $DF,$DC,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DF,$DF,$DF,$DF,$DF,$DF,$DF
        .byte   $DF,$DC,$DC,$DC,$20,$DF,$DF,$DC
        .byte   $DC,$DC,$DC,$DC,$DC,$DC,$DC,$DC
        .byte   $DC,$DC,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $7C,$7C,$7C,$7C,$7C,$7C,$7C,$7C
        .byte   $20,$20,$20,$20,$20,$20,$20
LBD3B:  .byte   $30,$00,$30,$30,$30,$30,$30,$30
        .byte   $30,$30,$30,$30,$30,$30,$30,$30
        .byte   $30,$00,$00,$00,$30,$00,$00,$00
        .byte   $00,$30,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $50,$50,$50,$50,$50,$50,$50,$50
        .byte   $30,$30,$30,$30,$30,$30,$30
LBD8A:  .byte   $F1
LBD8B:  .byte   $24,$35,$25,$AA,$25,$CA,$25,$EA
        .byte   $25,$0A,$26,$00,$00,$B0,$25,$D0
        .byte   $25,$F0,$25,$10,$26,$00,$00,$B8
        .byte   $25,$D8,$25,$F8,$25,$18,$26,$00
        .byte   $00,$B1,$26,$D1,$26,$11,$27,$98
        .byte   $24,$76,$24,$6E,$24,$64,$25,$A4
        .byte   $25,$38,$25,$78,$25,$F6,$25,$1A
        .byte   $27,$5A,$27,$82,$26,$C2,$26,$02
        .byte   $27,$42,$27,$09,$25,$0D,$25,$29
        .byte   $25,$2D,$25,$49,$25,$4D,$25,$A9
        .byte   $25,$AD,$25,$C9,$25,$CD,$25,$09
        .byte   $26,$0D,$26,$49,$26,$FA,$24,$1A
        .byte   $25,$3A,$25,$5A,$25,$7A,$25,$9A
        .byte   $25,$BA,$25,$DA,$25,$5A,$26,$38
        .byte   $26,$9A,$26,$78,$26,$DA,$26,$B8
        .byte   $26,$1A,$27,$F8,$26,$38,$27,$A9
        .byte   $26,$C9,$26,$E9,$26,$AD,$26,$CD
        .byte   $26,$ED,$26,$CA,$26,$AD,$26,$C4
        .byte   $24,$24,$25,$84,$25,$E4,$25,$44
        .byte   $26,$A4,$26,$04,$27
LBE28:  .byte   $02,$05,$04,$04,$04,$04,$04,$04
        .byte   $04,$04,$04,$04,$03,$03,$03,$03
        .byte   $03,$06,$06,$06,$03,$04,$06,$03
        .byte   $03,$06,$06,$08,$04,$04,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$03,$03,$03,$03,$03
        .byte   $03,$03,$03,$01,$01,$01,$01,$01
        .byte   $04,$04,$04,$04,$04,$04,$04
LBE77:  .byte   $59,$05,$19,$19,$19,$19,$00,$59
        .byte   $59,$59,$59,$00,$19,$19,$19,$19
        .byte   $00,$05,$05,$05,$8B,$42,$42,$85
        .byte   $05,$8B,$05,$05,$05,$05,$85,$05
        .byte   $05,$05,$15,$15,$15,$15,$15,$15
LBE9F:  .byte   $05,$05,$05,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$05,$05,$05,$05
        .byte   $05,$05,$05,$05,$8B,$01,$01,$05
        .byte   $05,$05,$05,$05,$05,$05,$02,$02
        .byte   $02,$02,$14,$14,$14,$14,$14,$14
LBEC7:  .byte   $01,$01,$03,$03,$03,$02,$02,$01
        .byte   $01,$01,$01,$01
LBED3:  .byte   $5B
LBED4:  .byte   $06,$5C,$06,$5D,$06,$60,$06,$63
        .byte   $06,$00,$06,$66,$06,$6E,$06,$6F
        .byte   $06,$70,$06,$71,$06
LBEE9:  .byte   $00
LBEEA:  .byte   $00,$52,$06,$50,$06,$3D,$06,$54
        .byte   $06,$FF,$DB,$FF,$FF,$F7,$FF,$DF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$00
        .byte   $40,$02,$00,$04,$00,$00,$10,$00
        .byte   $00,$80,$00,$80,$11,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$02
        .byte   $00,$00,$10,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FE,$FF,$FF,$FB,$57,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$00,$04
        .byte   $08,$00,$00,$00,$08,$10,$00,$00
        .byte   $00,$41,$00,$00,$20,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$10,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$EF
        .byte   $FD,$FF,$FF,$FF,$FF,$FF,$BF,$FB
        .byte   $FF,$DF,$FF,$FF,$FF,$FF,$00,$00
        .byte   $00,$09,$00,$08,$00,$00,$00,$00
        .byte   $40,$00,$00,$04,$00,$04,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$20,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$7B,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$F7,$FF,$FF,$14,$00
        .byte   $00,$02,$10,$00,$00,$00,$00,$00
        .byte   $08,$00,$40,$00,$00,$02,$00,$00
        .byte   $00,$00,$02,$00,$00,$00,$00,$00
        .byte   $00,$00,$00,$00,$00,$00,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FB,$FF,$FF,$FF,$FF,$7B
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FD
        .byte   $FF,$F7,$FF,$FF,$FF,$FE
