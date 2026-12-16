; PRG bank $00 (8 KiB). Sound driver and banner titles.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export SoundInitEntry, SoundFrame, SoundInit, MusicStop, ApuRestart
.export UpdateMusic, StartSong, FindSongStart, NextPattern, MusicStep
.export MusicStepTri, NoteDecay, GetEnvelope, PitchWobble, PitchSlide
.export ApplyFade, UnusedSweepWrite, PlayNoteSq1, PlayNote, PlayNoteSq2
.export PlayNoteTri, PlayRest, UpdateSfx, UnusedSfxJumps, Sfx01Start
.export Sfx01Step, Sfx02Start, Sfx02Step, Sfx02Pitches, Sfx10Start
.export Sfx10Step, Sfx04Start, Sfx04Step, Sfx04TriNotes, Sfx04Notes
.export SoundFiller1, SongStarts, SongOrder, SoundFiller2, PatternHeaders
.export PatternData, SoundFiller3, DrawBanner, BannerPosition
.export QueueBannerRow, BannerColumn, BannerLength, BannerRowLo, BannerRowHi
.export BannerText, Bank00Filler

; Labels other banks may use (they are auto-imported there).

.segment "BANK00"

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
; Far-called by Reset
SoundInitEntry:
        jmp     SoundInit

; Called by Nmi every frame: music, then both sets of effects; clears the request bytes
SoundFrame:
        lda     #$C0
        sta     JOY2_FRAMECTR
        lda     sound_flags
        bpl     @LA014
        lda     APUSTATUS
        and     #$0F
        sta     APUSTATUS
@LA014:  jsr     UpdateMusic
        jsr     UpdateSfx
        jsr     SfxDispatch
        lda     #$00
        sta     music_request
        sta     sfx_request
        sta     sfx2_request
        rts

SoundInit:
        lda     #$40
        sta     JOY2_FRAMECTR
        lda     #$80
        sta     $4083
        asl     a
        sta     DMC_FREQ
        sta     DMC_RAW
        sta     $4083
        sta     $07FB
        lda     #$0F
        sta     APUSTATUS
        rts

MusicStop:
        lda     #$00
        sta     song_position
        sta     $07F6
        sta     $07FB
        sta     TRI_LINEAR
; Writes 0, then $0F, to APUSTATUS
ApuRestart:
        ldx     #$00
        stx     APUSTATUS
        ldx     #$0F
        stx     APUSTATUS
        rts

; Reacts to a request in $F0, or keeps the current song going
UpdateMusic:
        lda     music_request
        bmi     MusicStop
        bne     @LA069
        lda     song_position
        bne     @LA066
        rts

@LA066:  jmp     MusicStep

@LA069:  sta     $07F6
        cmp     #$01
        beq     StartSong
        cmp     #$04
        beq     StartSong
        cmp     #$21
        beq     StartSong
        cmp     #$60
        beq     StartSong
        lda     song_position
        beq     StartSong
        bmi     StartSong
        lda     #$C0
        sta     $07FB
        bne     @LA066
StartSong:
        lda     $07F6
        jsr     ApuRestart
; Turns the request bits into an index into SongStarts
FindSongStart:
        tax
        asl     a
        bmi     @LA09D
        asl     a
        bpl     @LA0A1
        asl     a
        beq     @LA0A1
        ldy     #$0C
        bne     @LA0A3
@LA09D:  ldy     #$05
        bne     @LA0A3
@LA0A1:  ldy     #$FF
@LA0A3:  txa
@LA0A4:  iny
        lsr     a
        bcc     @LA0A4
        lda     SongStarts,y
        sta     song_position
        tay
NextPattern:
        lda     SongStarts,y
        beq     MusicStop
        cmp     #$FF
        bne     @LA0BE
        lda     $07F6
        ldy     #$FF
        bne     FindSongStart
@LA0BE:  cmp     #$FE
        bne     @LA0E1
        lda     $07F6
        asl     a
        bpl     @LA0CC
        ora     #$40
        bne     @LA0D8
@LA0CC:  tax
        asl     a
        bpl     @LA0D7
        txa
        and     #$3F
        ora     #$20
        bne     @LA0D8
@LA0D7:  txa
@LA0D8:  and     #$7F
        sta     $07F6
        ldy     #$FF
        bne     FindSongStart
@LA0E1:  tay
        lda     PatternHeaders,y
        sta     $07EA
        lda     PatternHeaders+1,y
        sta     a:pattern_ptr
        lda     PatternHeaders+2,y
        sta     a:pattern_ptr+1
        lda     PatternHeaders+3,y
        sta     $07E7
        lda     PatternHeaders+4,y
        sta     $07E8
        lda     PatternHeaders+5,y
        sta     $07F5
        lda     PatternHeaders+6,y
        sta     $07ED
        lda     #$01
        sta     $07E3
        sta     $07E4
        sta     $07E5
        sta     $07EE
        lda     #$00
        sta     $07E6
        lda     APUSTATUS
        and     #$1B
        sta     APUSTATUS
        lda     APUSTATUS
        and     #$10
        ora     #$0F
        sta     APUSTATUS
; One frame of the current pattern, all four channels
MusicStep:
        lda     $07FB
        beq     @LA141
        dec     $07FB
        bne     @LA141
        lda     $07F6
        jmp     StartSong

@LA141:  dec     $07E3
        bne     @LA19B
        ldy     $07E6
        inc     $07E6
        lda     (pattern_ptr),y
        bne     @LA157
        inc     song_position
        ldy     song_position
        jmp     NextPattern

@LA157:  bpl     @LA187
        tax
        asl     a
        bmi     @LA165
        lda     #$00
        sta     $07F9
        txa
        bne     @LA172
@LA165:  lda     #$80
        sta     $07F9
        ldy     $07E6
        inc     $07E6
        lda     (pattern_ptr),y
@LA172:  and     #$0F
        clc
        adc     $07EA
        tay
        lda     NoteLengths,y
        sta     $07E0
        ldy     $07E6
        inc     $07E6
        lda     (pattern_ptr),y
@LA187:  jsr     PlayNoteSq1
        lda     $07E0
        sta     $07E3
        jsr     NoteDecay
        sta     $07EF
        lda     #$00
        sta     $07F2
@LA19B:  inc     $07F2
        ldy     $07EF
        beq     @LA1A6
        dec     $07EF
@LA1A6:  lda     $07F5
        and     #$70
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     $07E0
        jsr     GetEnvelope
        jsr     ApplyFade
        sta     SQ1_VOL
        lda     #$7F
        sta     SQ1_SWEEP
        lda     $07F0
        beq     @LA1DF
        lda     $07F2
        ldx     $07F0
        ldy     $07F9
        bne     @LA1D7
        jsr     PitchWobble
        jmp     @LA1DC

@LA1D7:  ldy     #$00
        jsr     PitchSlide
@LA1DC:  stx     SQ1_LO
@LA1DF:  dec     $07E4
        bne     @LA24C
        ldy     $07E7
        bne     @LA1F1
        lda     #$50
        sta     SQ2_VOL
        jmp     MusicStepTri

@LA1F1:  inc     $07E7
        lda     (pattern_ptr),y
        bpl     @LA226
        tax
        asl     a
        bmi     @LA204
        lda     #$00
        sta     $07FA
        txa
        bne     @LA211
@LA204:  lda     #$80
        sta     $07FA
        ldy     $07E7
        inc     $07E7
        lda     (pattern_ptr),y
@LA211:  and     #$0F
        clc
        adc     $07EA
        tay
        lda     NoteLengths,y
        sta     $07E1
        ldy     $07E7
        inc     $07E7
        lda     (pattern_ptr),y
@LA226:  ldx     sfx2_timer
        bne     @LA23B
        ldx     sfx_current
        bne     @LA23B
        ldx     #$97
        stx     SQ2_VOL
        ldx     #$7F
        stx     SQ2_SWEEP
        jsr     PlayNoteSq2
@LA23B:  lda     $07E1
        sta     $07E4
        jsr     NoteDecay
        sta     $07F1
        lda     #$00
        sta     $07F3
@LA24C:  inc     $07F3
        ldy     $07F1
        beq     @LA257
        dec     $07F1
@LA257:  lda     sfx2_timer
        bne     MusicStepTri
        lda     sfx_current
        bne     MusicStepTri
        lda     $07F5
        and     #$07
        tax
        lda     $07E1
        jsr     GetEnvelope
        jsr     ApplyFade
        tax
        lda     $07F5
        and     #$07
        cmp     #$03
        beq     @LA292
        cmp     #$06
        beq     @LA292
        txa
        and     #$0F
        beq     @LA288
        sec
        sbc     #$03
        bpl     @LA288
        lda     #$01
@LA288:  sta     sound_tmp
        txa
        and     #$F0
        ora     sound_tmp
        jmp     @LA293

@LA292:  txa
@LA293:  sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
        lda     $07F4
        beq     MusicStepTri
        lda     $07F3
        ldx     $07F4
        ldy     $07FA
        bne     @LA2B1
        jsr     PitchWobble
        jmp     @LA2B6

@LA2B1:  ldy     #$04
        jsr     PitchSlide
@LA2B6:  stx     SQ2_LO
; Part of MusicStep after the pulse 2 channel: fade check, then the triangle channel
MusicStepTri:
        lda     $07FB
        beq     @LA2D0
        and     #$C0
        bne     @LA2D0
        lda     APUSTATUS
        and     #$03
        sta     APUSTATUS
        ora     #$0F
        sta     APUSTATUS
        rts

@LA2D0:  dec     $07E5
        bne     @LA31E
        ldy     $07E8
        inc     $07E8
        lda     (pattern_ptr),y
        bpl     @LA2F4
        and     #$0F
        clc
        adc     $07EA
        tay
        lda     NoteLengths,y
        sta     $07E2
        ldy     $07E8
        inc     $07E8
        lda     (pattern_ptr),y
@LA2F4:  ldx     sfx_current
        bne     @LA318
        ldx     sfx2_current
        bne     @LA318
        sta     sound_tmp
        ldx     #$2F
        ldy     $07F5
        bpl     @LA310
        tya
        and     #$08
        bne     @LA30E
        ldx     #$FF
        bne     @LA310
@LA30E:  ldx     #$49
@LA310:  stx     TRI_LINEAR
        lda     sound_tmp
        jsr     PlayNoteTri
@LA318:  lda     $07E2
        sta     $07E5
@LA31E:  dec     $07EE
        bne     @LA387
        ldy     $07ED
        beq     @LA387
        inc     $07ED
        lda     (pattern_ptr),y
        sta     sound_tmp
        and     #$0F
        clc
        adc     $07EA
        tay
        lda     NoteLengths,y
        sta     $07F7
        ldx     sfx2_current
        bne     @LA381
        ldx     sfx_current
        bne     @LA381
        lda     APUSTATUS
        and     #$10
        bne     @LA381
        lda     sound_tmp
        and     #$70
        beq     @LA381
        and     #$10
        beq     @LA366
        lda     #$78
        sta     DMC_START
        lda     #$03
        sta     DMC_LEN
        lda     #$06
        sta     DMC_FREQ
        bne     @LA375
@LA366:  lda     #$78
        sta     DMC_START
        lda     #$08
        sta     DMC_LEN
        lda     #$0F
        sta     DMC_FREQ
@LA375:  lda     sound_flags
        bmi     @LA381
        lda     APUSTATUS
        ora     #$10
        sta     APUSTATUS
@LA381:  lda     $07F7
        sta     $07EE
@LA387:  rts

; Short notes ($13 frames or less) fade faster
NoteDecay:
        clc
        cmp     #$13
        bcs     @LA391
        lda     #$17
        bne     @LA393
@LA391:  lda     #$3F
@LA393:  rts

; X = envelope number, Y = step; reads bank $0A's envelope tables
GetEnvelope:
        clc
        cmp     #$13
        bcs     @LA3AE
        inx
        lda     #$E8
        clc
@LA39D:  adc     #$18
        dex
        bne     @LA39D
        sta     sound_tmp
        tya
        clc
        adc     sound_tmp
        tay
        lda     EnvelopesShort,y
        bne     @LA3CE
@LA3AE:  stx     sound_tmp+1
        inx
        lda     #$C0
@LA3B3:  clc
        adc     #$40
        dex
        bne     @LA3B3
        sta     sound_tmp
        tya
        clc
        adc     sound_tmp
        tay
        lda     sound_tmp+1
        and     #$04
        bne     @LA3CB
        lda     EnvelopesLong,y
        bne     @LA3CE
@LA3CB:  lda     EnvelopesLong+256,y
@LA3CE:  rts

PitchWobble:
        sec
        cmp     #$19
        bcc     @LA3DE
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bcs     @LA3DD
        dex
        bne     @LA3DE
@LA3DD:  inx
@LA3DE:  rts

PitchSlide:
        and     #$08
        bne     @LA3ED
        txa
        clc
        adc     #$02
        bcc     @LA3F5
        lda     #$FF
        bne     @LA3F5
@LA3ED:  txa
        sec
        sbc     #$02
        bcs     @LA3F5
        lda     #$00
@LA3F5:  sta     $07F0,y
        rts

; Lowers the volume while $07FB counts down between songs
ApplyFade:
        ldy     $07FB
        beq     @LA41E
        tax
        tya
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        eor     #$FF
        and     #$07
        sta     sound_tmp
        txa
        and     #$0F
        beq     @LA417
        sec
        sbc     sound_tmp
        bpl     @LA417
        lda     #$01
@LA417:  sta     sound_tmp
        txa
        and     #$F0
        ora     sound_tmp
@LA41E:  rts

; ldy #$7F / sty SQ1_SWEEP; nothing reaches it
UnusedSweepWrite:
        .byte   $A0,$7F,$8C,$01,$40
PlayNoteSq1:
        ldx     #$00
; A = note, X = channel register offset
PlayNote:
        tay
        lda     NotePeriods+1,y
        sta     $07F0,x
        beq     PlayRest
        sta     SQ1_LO,x
        lda     NotePeriods,y
LA435:  ora     #$08
        sta     SQ1_HI,x
        rts

PlayNoteSq2:
        ldx     #$04
        bne     PlayNote
PlayNoteTri:
        ldx     #$08
        bne     PlayNote
PlayRest:
        lda     #$50
        sta     SQ1_VOL,x
        lda     #$00
        sta     SQ1_LO,x
        beq     LA435
; Starts the effect whose bit is set in $F1, or continues the one in $F4
UpdateSfx:
        ldy     sfx_request
        lda     sfx_current
        lsr     sfx_request
        bcs     Sfx01Start
        lsr     a
        bcs     Sfx01Step
        lsr     sfx_request
        bcs     @LA4A3
        lsr     a
        bcs     @LA4A6
        lsr     sfx_request
        bcs     @LA497
        lsr     a
        bcs     @LA49A
        lsr     sfx_request
        bcs     @LA49D
        lsr     a
        bcs     @LA4A0
        lsr     sfx_request
        bcs     @LA485
        lsr     a
        bcs     @LA488
        lsr     sfx_request
        bcs     @LA48B
        lsr     a
        bcs     @LA48E
        lsr     sfx_request
        bcs     @LA491
        lsr     a
        bcs     @LA494
        rts

@LA485:  jmp     Sfx10Start

@LA488:  jmp     Sfx10Step

@LA48B:  jmp     Sfx9877

@LA48E:  jmp     Sfx9880

@LA491:  jmp     Sfx98AD

@LA494:  jmp     Sfx98BB

@LA497:  jmp     Sfx04Start

@LA49A:  jmp     Sfx04Step

@LA49D:  jmp     Sfx9800

@LA4A0:  jmp     Sfx9818

@LA4A3:  jmp     Sfx02Start

@LA4A6:  jmp     Sfx02Step

; jmp $9840 / jmp $9857: an eighth effect that no request bit reaches
UnusedSfxJumps:
        .byte   $4C,$40,$98,$4C,$57,$98
Sfx01Start:
        sty     sfx_current
        lda     #$02
        sta     sfx_timer
        jsr     SilenceForSfx
        lda     #$01
        sta     TRI_LINEAR
        lda     #$83
        sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
Sfx01Step:
        lda     #$6E
        jsr     PlayNoteTri
        lda     #$6E
        jsr     PlayNoteSq2
        dec     sfx_timer
        bne     @LA4DC
        jsr     SfxDone
        lda     #$00
        sta     sfx_current
@LA4DC:  rts

Sfx02Start:
        sty     sfx_current
        lda     #$18
        sta     sfx_timer
        jsr     SilenceForSfx
        lda     #$01
        sta     TRI_LINEAR
        lda     #$7F
        sta     SQ2_SWEEP
        lda     #$96
        sta     SQ2_VOL
Sfx02Step:
        ldy     sfx_timer
        lda     Sfx02Pitches,y
        sta     TRI_LO
        beq     @LA505
        lda     #$7C
        ldx     #$09
        bne     @LA507
@LA505:  ldx     #$08
@LA507:  sta     SQ2_LO
        stx     SQ2_HI
        stx     TRI_HI
        dec     sfx_timer
        bne     @LA51B
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
@LA51B:  rts

Sfx02Pitches:
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$00,$00,$00,$00
        .byte   $00,$00,$D4,$D4,$D4,$D4,$D4,$D4
Sfx10Start:
        jsr     SilenceForSfx
        sty     sfx_current
        lda     #$7E
        sta     sfx_timer
        lda     #$82
        sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
Sfx10Step:
        lda     #$01
        sta     TRI_LINEAR
        lda     sfx_timer
        asl     a
        asl     a
        asl     a
        asl     a
        bcs     @LA556
        eor     #$F0
@LA556:  sta     TRI_LO
        sta     SQ2_LO
        lda     #$0A
        sta     TRI_HI
        lda     #$09
        sta     SQ2_HI
        dec     sfx_timer
        dec     sfx_timer
        bne     @LA573
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
@LA573:  rts

Sfx04Start:
        sty     sfx_current
        lda     #$03
        sta     sfx_timer
        jsr     SilenceForSfx
        lda     #$01
        sta     TRI_LINEAR
        lda     #$83
        sta     SQ2_VOL
Sfx04Step:
        ldy     sfx_timer
        lda     Sfx04TriNotes,y
        jsr     PlayNoteTri
        ldy     sfx_timer
        lda     Sfx04Notes,y
        jsr     PlayNoteSq2
        dec     sfx_timer
        bne     Sfx04TriNotes
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
; The RTS before Sfx04Notes; read with Y = 1-3, so the triangle notes are that table one byte earlier
Sfx04TriNotes:
        rts

Sfx04Notes:
        .byte   $30,$32,$30,$2E
SoundFiller1:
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
        .byte   $FF
; Index into SongOrder for each song
SongStarts:
        .byte   $0F,$12,$16,$19,$1C,$24,$1F,$28
        .byte   $2C,$32,$34,$3A,$3C,$3E,$40
; Pattern header offsets; 0 = stop, $FF = repeat, $FE = next variant
SongOrder:
        .byte   $01,$08,$FE,$0F,$16,$1D,$FF,$24
        .byte   $2B,$FF,$32,$32,$FE,$39,$40,$FF
        .byte   $47,$4E,$55,$5C,$FF,$63,$6A,$71
        .byte   $FF,$78,$7F,$86,$FF,$8D,$94,$9B
        .byte   $A2,$A9,$FF,$B0,$FE,$B7,$BE,$C5
        .byte   $CC,$D3,$FF,$DA,$FE,$E1,$FF,$E8
        .byte   $FE,$EF
SoundFiller2:
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF
; 35 headers of 7 bytes from $A651: length offset, data pointer, channel offsets, instrument
PatternHeaders:
        .byte   $01,$1B,$46,$A7,$52,$A5,$D3,$00
        .byte   $1B,$21,$A8,$3A,$75,$D3,$A2,$1B
        .byte   $D4,$A8,$42,$85,$C6,$B1,$1B,$AD
        .byte   $A9,$32,$65,$C6,$86,$1B,$51,$AA
        .byte   $42,$85,$CE,$AD,$24,$92,$AB,$35
        .byte   $6B,$C6,$8F,$24,$43,$AC,$34,$69
        .byte   $C1,$8F,$1B,$0A,$AD,$15,$29,$00
        .byte   $00,$1B,$53,$AD,$3E,$7E,$10,$00
        .byte   $1B,$12,$AE,$35,$78,$10,$00,$24
        .byte   $CC,$AE,$26,$4D,$03,$00,$24,$2A
        .byte   $AF,$1A,$3B,$04,$00,$24,$76,$AF
        .byte   $22,$30,$04,$00,$24,$BD,$AF,$11
        .byte   $42,$00,$00,$24,$15,$B0,$3F,$9D
        .byte   $01,$00,$24,$E7,$B0,$24,$35,$CC
        .byte   $00,$24,$4A,$B1,$32,$50,$DC,$00
        .byte   $36,$EB,$B1,$1D,$3B,$46,$00,$36
        .byte   $57,$B2,$16,$28,$46,$00,$36,$AF
        .byte   $B2,$46,$8A,$DE,$00,$2D,$A6,$B3
        .byte   $2B,$55,$22,$79,$2D,$49,$B4,$2B
        .byte   $55,$22,$76,$2D,$E9,$B4,$2C,$57
        .byte   $22,$78,$2D,$88,$B5,$2B,$55,$22
        .byte   $78,$2D,$27,$B6,$37,$6D,$22,$94
        .byte   $36,$E2,$B6,$1C,$39,$C6,$00,$1B
        .byte   $2B,$B7,$40,$88,$40,$D0,$1B,$43
        .byte   $B8,$49,$79,$40,$A9,$1B,$1C,$B9
        .byte   $25,$3D,$40,$55,$1B,$89,$B9,$27
        .byte   $4F,$83,$72,$1B,$13,$BA,$2D,$5B
        .byte   $83,$75,$12,$A0,$BA,$0A,$13,$00
        .byte   $00,$12,$BC,$BA,$2F,$41,$40,$00
        .byte   $24,$26,$AB,$05,$09,$00,$0D,$24
        .byte   $35,$AB,$1E,$3B,$22,$49
PatternData:
        .byte   $81,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$08,$2E,$06,$24,$08,$2E,$06
        .byte   $24,$08,$2E,$06,$24,$08,$2E,$06
        .byte   $24,$08,$2C,$04,$26,$08,$2C,$04
        .byte   $26,$08,$2C,$04,$26,$08,$2C,$04
        .byte   $26,$08,$2A,$04,$24,$08,$2A,$04
        .byte   $24,$08,$2A,$04,$24,$08,$2A,$04
        .byte   $24,$00,$88,$02,$81,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$0A,$30,$08
        .byte   $2A,$0A,$30,$08,$2A,$08,$2E,$06
        .byte   $24,$08,$2E,$06,$24,$08,$2E,$06
        .byte   $24,$08,$2E,$06,$24,$08,$2C,$04
        .byte   $26,$08,$2C,$04,$26,$08,$2C,$04
        .byte   $26,$08,$2C,$04,$26,$08,$2A,$04
        .byte   $24,$08,$2A,$04,$24,$08,$2A,$04
        .byte   $24,$08,$2A,$04,$24,$84,$02,$02
        .byte   $81,$12,$14,$18,$82,$6A,$18,$81
        .byte   $14,$12,$14,$18,$82,$6A,$18,$81
        .byte   $12,$10,$12,$16,$84,$68,$83,$02
        .byte   $81,$02,$0E,$12,$14,$82,$68,$14
        .byte   $81,$12,$0E,$12,$14,$82,$68,$14
        .byte   $81,$0E,$0C,$0E,$12,$84,$64,$83
        .byte   $02,$81,$02,$81,$08,$28,$04,$22
        .byte   $08,$28,$04,$22,$08,$28,$04,$22
        .byte   $08,$28,$04,$22,$04,$26,$30,$20
        .byte   $04,$26,$30,$20,$04,$26,$30,$20
        .byte   $04,$26,$30,$20,$30,$22,$2E,$1C
        .byte   $30,$22,$2E,$1C,$30,$22,$2E,$22
        .byte   $08,$22,$04,$22,$2E,$20,$2C,$20
        .byte   $06,$20,$32,$20,$00,$88,$02,$81
        .byte   $08,$28,$04,$22,$08,$28,$04,$22
        .byte   $08,$28,$04,$22,$08,$28,$04,$22
        .byte   $04,$26,$30,$20,$04,$26,$30,$20
        .byte   $04,$26,$30,$20,$04,$26,$30,$20
        .byte   $30,$22,$2E,$1C,$30,$22,$2E,$1C
        .byte   $30,$22,$2E,$22,$08,$22,$04,$22
        .byte   $2E,$20,$2C,$20,$06,$20,$32,$20
        .byte   $81,$0A,$0E,$10,$82,$68,$64,$81
        .byte   $10,$0A,$0E,$10,$82,$68,$64,$81
        .byte   $10,$08,$0A,$0E,$82,$64,$85,$18
        .byte   $81,$12,$16,$18,$82,$6A,$85,$68
        .byte   $81,$04,$08,$0A,$82,$18,$85,$16
        .byte   $84,$0E,$83,$32,$0C,$84,$84,$84
        .byte   $84,$84,$82,$82,$82,$82,$81,$A1
        .byte   $A1,$81,$A1,$A1,$81,$A1,$81,$66
        .byte   $68,$6C,$82,$76,$6C,$81,$68,$66
        .byte   $68,$6C,$82,$76,$6C,$81,$68,$66
        .byte   $68,$6C,$82,$76,$6C,$81,$68,$66
        .byte   $68,$6C,$82,$76,$6C,$81,$68,$64
        .byte   $68,$6C,$82,$76,$6C,$81,$68,$64
        .byte   $68,$6C,$82,$76,$6C,$81,$64,$1A
        .byte   $64,$68,$82,$76,$68,$81,$64,$1A
        .byte   $64,$68,$82,$76,$68,$81,$6C,$00
        .byte   $88,$2E,$81,$66,$68,$6C,$82,$76
        .byte   $6C,$81,$68,$66,$68,$6C,$82,$76
        .byte   $6C,$81,$68,$66,$68,$6C,$82,$76
        .byte   $6C,$81,$68,$66,$68,$6C,$82,$76
        .byte   $6C,$81,$68,$64,$68,$6C,$82,$76
        .byte   $6C,$81,$68,$64,$68,$6C,$82,$76
        .byte   $6C,$81,$64,$1A,$64,$68,$82,$76
        .byte   $68,$81,$64,$1A,$64,$68,$82,$76
        .byte   $68,$81,$6C,$85,$16,$6C,$83,$76
        .byte   $81,$02,$85,$6C,$82,$16,$85,$12
        .byte   $6C,$83,$76,$81,$02,$85,$6C,$82
        .byte   $12,$85,$0E,$6C,$83,$76,$81,$02
        .byte   $85,$6C,$82,$0E,$85,$12,$6C,$83
        .byte   $76,$81,$02,$85,$6C,$82,$12,$91
        .byte   $91,$81,$91,$85,$91,$A5,$91,$85
        .byte   $91,$91,$91,$81,$91,$85,$91,$A5
        .byte   $91,$85,$91,$91,$91,$81,$91,$85
        .byte   $91,$A5,$91,$85,$91,$91,$91,$81
        .byte   $91,$85,$91,$A5,$91,$85,$91,$81
        .byte   $66,$68,$6C,$82,$76,$6C,$81,$68
        .byte   $66,$68,$6C,$82,$76,$6C,$81,$68
        .byte   $66,$68,$6C,$82,$76,$6C,$81,$68
        .byte   $66,$68,$6C,$82,$76,$6C,$81,$68
        .byte   $64,$68,$6C,$82,$76,$6C,$81,$68
        .byte   $64,$68,$6C,$82,$76,$6C,$81,$64
        .byte   $00,$88,$02,$81,$66,$68,$6C,$82
        .byte   $76,$6C,$81,$68,$66,$68,$6C,$82
        .byte   $76,$6C,$81,$68,$66,$68,$6C,$82
        .byte   $76,$6C,$81,$68,$66,$68,$6C,$82
        .byte   $76,$6C,$81,$68,$64,$68,$6C,$82
        .byte   $76,$6C,$81,$68,$64,$68,$6C,$82
        .byte   $76,$6C,$81,$64,$85,$16,$6C,$83
        .byte   $76,$81,$02,$85,$6C,$82,$16,$85
        .byte   $12,$6C,$83,$76,$81,$02,$85,$6C
        .byte   $82,$12,$85,$0E,$6C,$83,$76,$81
        .byte   $02,$85,$6C,$82,$0E,$91,$91,$81
        .byte   $91,$85,$91,$A5,$91,$85,$91,$91
        .byte   $91,$81,$91,$85,$91,$A5,$91,$85
        .byte   $91,$91,$91,$81,$91,$85,$91,$A5
        .byte   $91,$85,$91,$81,$76,$1A,$68,$76
        .byte   $1A,$68,$76,$1A,$68,$76,$1A,$68
        .byte   $76,$1A,$68,$76,$74,$16,$1A,$74
        .byte   $16,$1A,$74,$16,$1A,$74,$16,$1A
        .byte   $70,$16,$74,$16,$76,$66,$68,$76
        .byte   $66,$68,$76,$66,$68,$76,$66,$68
        .byte   $76,$66,$68,$76,$74,$16,$1A,$74
        .byte   $16,$1A,$74,$16,$1A,$74,$16,$1A
        .byte   $70,$16,$74,$16,$00,$88,$02,$81
        .byte   $76,$1A,$68,$76,$1A,$68,$76,$1A
        .byte   $68,$76,$1A,$68,$76,$1A,$68,$76
        .byte   $74,$16,$1A,$74,$16,$1A,$74,$16
        .byte   $1A,$74,$16,$1A,$70,$16,$74,$16
        .byte   $76,$66,$68,$76,$66,$68,$76,$66
        .byte   $68,$76,$66,$68,$76,$66,$68,$76
        .byte   $74,$16,$1A,$74,$16,$1A,$74,$16
        .byte   $1A,$74,$16,$1A,$70,$16,$74,$16
        .byte   $85,$0C,$81,$0C,$82,$02,$84,$0C
        .byte   $82,$02,$85,$0C,$81,$0C,$82,$02
        .byte   $84,$0C,$82,$02,$85,$0C,$81,$0C
        .byte   $82,$02,$84,$0C,$82,$02,$85,$0C
        .byte   $81,$0C,$82,$02,$84,$0C,$82,$02
        .byte   $91,$91,$81,$91,$85,$91,$A5,$91
        .byte   $85,$91,$91,$91,$81,$91,$85,$91
        .byte   $A5,$91,$85,$91,$91,$91,$81,$91
        .byte   $85,$91,$A5,$91,$85,$91,$91,$91
        .byte   $81,$91,$85,$91,$A5,$91,$85,$91
        .byte   $80,$02,$83,$02,$00,$80,$02,$83
        .byte   $02,$80,$02,$83,$02,$80,$83,$81
        .byte   $2A,$2A,$87,$2A,$80,$2A,$02,$81
        .byte   $2A,$80,$2A,$81,$2A,$2A,$28,$28
        .byte   $87,$28,$80,$28,$02,$81,$28,$80
        .byte   $28,$81,$28,$28,$00,$81,$22,$22
        .byte   $87,$22,$80,$22,$02,$81,$22,$80
        .byte   $22,$81,$22,$22,$20,$20,$87,$20
        .byte   $80,$20,$02,$81,$20,$80,$20,$81
        .byte   $20,$20,$82,$26,$1C,$26,$81,$1C
        .byte   $26,$82,$24,$4A,$24,$81,$4A,$24
        .byte   $91,$91,$A1,$80,$90,$80,$90,$91
        .byte   $A1,$91,$91,$91,$A1,$80,$90,$80
        .byte   $90,$91,$A1,$91,$82,$02,$81,$24
        .byte   $26,$82,$2A,$81,$2E,$86,$2A,$81
        .byte   $02,$20,$24,$82,$26,$81,$24,$85
        .byte   $26,$81,$2A,$84,$24,$81,$02,$82
        .byte   $02,$1C,$20,$1C,$85,$2A,$81,$2A
        .byte   $24,$85,$1C,$82,$46,$4A,$1C,$20
        .byte   $85,$2A,$82,$2A,$81,$2E,$2A,$26
        .byte   $00,$88,$02,$82,$02,$81,$24,$26
        .byte   $82,$2A,$81,$2E,$86,$2A,$81,$02
        .byte   $20,$24,$82,$26,$81,$24,$85,$26
        .byte   $81,$2A,$84,$24,$81,$02,$82,$02
        .byte   $1C,$20,$1C,$85,$2A,$81,$2A,$24
        .byte   $85,$1C,$82,$46,$4A,$1C,$20,$85
        .byte   $2A,$82,$2A,$81,$2E,$2A,$26,$82
        .byte   $04,$12,$6C,$04,$32,$12,$68,$32
        .byte   $30,$0E,$68,$30,$2E,$0E,$64,$81
        .byte   $26,$2A,$82,$2C,$0E,$64,$2C,$2A
        .byte   $0C,$64,$2A,$28,$08,$64,$28,$2A
        .byte   $08,$16,$1A,$95,$91,$92,$A2,$95
        .byte   $91,$92,$A2,$95,$91,$92,$A2,$95
        .byte   $91,$92,$A2,$95,$91,$92,$A2,$95
        .byte   $91,$92,$A2,$95,$91,$92,$A2,$95
        .byte   $91,$91,$A1,$81,$A1,$82,$02,$81
        .byte   $24,$26,$82,$2A,$81,$2E,$86,$2A
        .byte   $81,$02,$20,$24,$82,$26,$81,$24
        .byte   $85,$26,$81,$2A,$84,$24,$81,$02
        .byte   $82,$02,$1C,$20,$1C,$83,$24,$82
        .byte   $04,$81,$1C,$20,$82,$26,$24,$1C
        .byte   $46,$81,$1C,$3C,$3E,$40,$83,$42
        .byte   $00,$88,$02,$82,$02,$81,$24,$26
        .byte   $82,$2A,$81,$2E,$86,$2A,$81,$02
        .byte   $20,$24,$82,$26,$81,$24,$85,$26
        .byte   $81,$2A,$84,$24,$81,$02,$82,$02
        .byte   $1C,$20,$1C,$83,$24,$82,$04,$81
        .byte   $1C,$20,$82,$26,$24,$1C,$46,$81
        .byte   $1C,$3C,$3E,$40,$83,$42,$82,$04
        .byte   $12,$6C,$04,$32,$12,$68,$32,$30
        .byte   $0E,$68,$30,$2E,$0E,$64,$81,$26
        .byte   $2A,$82,$2C,$0E,$64,$2C,$2A,$0C
        .byte   $28,$64,$84,$2A,$82,$04,$81,$08
        .byte   $0A,$82,$0C,$2A,$91,$91,$A1,$91
        .byte   $92,$A1,$91,$91,$91,$A1,$91,$92
        .byte   $A1,$91,$91,$91,$A1,$91,$92,$A1
        .byte   $91,$91,$91,$A1,$91,$92,$A1,$91
        .byte   $91,$91,$A1,$91,$92,$A1,$91,$91
        .byte   $91,$A1,$91,$92,$A1,$91,$91,$91
        .byte   $A1,$91,$92,$A1,$91,$91,$91,$A1
        .byte   $91,$92,$A1,$91,$82,$24,$24,$24
        .byte   $24,$26,$26,$81,$26,$26,$82,$26
        .byte   $24,$24,$24,$81,$24,$26,$84,$02
        .byte   $00,$82,$4A,$4A,$46,$46,$1C,$1C
        .byte   $81,$4A,$1C,$82,$4A,$4A,$4A,$46
        .byte   $81,$46,$1C,$84,$02,$85,$1C,$81
        .byte   $1C,$42,$82,$42,$81,$42,$85,$20
        .byte   $81,$20,$42,$46,$82,$42,$85,$1C
        .byte   $81,$1C,$42,$82,$42,$81,$20,$02
        .byte   $20,$82,$42,$46,$4A,$82,$02,$83
        .byte   $12,$82,$0C,$0E,$0C,$81,$08,$82
        .byte   $0C,$83,$2A,$80,$2A,$02,$2A,$02
        .byte   $82,$2A,$80,$2A,$02,$81,$02,$80
        .byte   $2A,$02,$82,$2A,$2A,$2A,$02,$83
        .byte   $12,$82,$0C,$0E,$0C,$81,$08,$82
        .byte   $04,$83,$0C,$80,$0C,$02,$0C,$02
        .byte   $82,$0C,$81,$0C,$02,$0C,$82,$0C
        .byte   $0C,$08,$00,$82,$4A,$4A,$46,$81
        .byte   $46,$82,$1C,$1C,$81,$1C,$4A,$1C
        .byte   $82,$20,$85,$20,$80,$20,$02,$1E
        .byte   $02,$82,$1E,$80,$1C,$02,$81,$02
        .byte   $1C,$82,$1C,$4A,$4A,$82,$4A,$4A
        .byte   $46,$81,$46,$82,$1C,$1C,$81,$1C
        .byte   $4A,$82,$46,$83,$46,$80,$46,$02
        .byte   $46,$02,$82,$46,$44,$81,$44,$82
        .byte   $44,$46,$4A,$85,$1C,$81,$1C,$81
        .byte   $42,$82,$42,$81,$42,$85,$20,$81
        .byte   $20,$82,$42,$3E,$85,$3C,$81,$3C
        .byte   $85,$3A,$81,$3A,$85,$38,$81,$38
        .byte   $42,$46,$82,$42,$85,$1C,$81,$1C
        .byte   $42,$82,$42,$81,$42,$85,$20,$81
        .byte   $20,$85,$1C,$81,$1C,$85,$4A,$81
        .byte   $4A,$85,$4A,$81,$4A,$85,$3C,$81
        .byte   $3C,$82,$40,$44,$84,$04,$83,$0C
        .byte   $85,$12,$86,$64,$81,$02,$1A,$64
        .byte   $82,$68,$64,$81,$1A,$82,$16,$83
        .byte   $12,$81,$0C,$85,$64,$81,$04,$82
        .byte   $0E,$0C,$81,$04,$82,$08,$83,$04
        .byte   $80,$04,$02,$04,$02,$82,$04,$81
        .byte   $04,$81,$02,$04,$82,$04,$04,$08
        .byte   $00,$82,$4A,$4A,$81,$46,$82,$46
        .byte   $81,$48,$02,$48,$82,$48,$48,$48
        .byte   $85,$24,$81,$24,$24,$82,$24,$81
        .byte   $24,$85,$22,$81,$22,$22,$82,$22
        .byte   $83,$20,$81,$02,$83,$2A,$82,$46
        .byte   $42,$81,$3E,$82,$3E,$81,$3E,$85
        .byte   $42,$80,$42,$02,$40,$02,$82,$40
        .byte   $80,$3E,$02,$81,$02,$80,$3E,$02
        .byte   $82,$3E,$3E,$3E,$85,$46,$81,$46
        .byte   $46,$82,$46,$81,$46,$85,$42,$81
        .byte   $42,$85,$42,$81,$42,$85,$40,$81
        .byte   $40,$40,$82,$40,$81,$40,$85,$3E
        .byte   $81,$3E,$85,$3E,$81,$3E,$85,$3C
        .byte   $81,$3C,$85,$46,$81,$46,$85,$38
        .byte   $81,$38,$85,$42,$81,$44,$85,$46
        .byte   $81,$46,$85,$38,$81,$38,$85,$42
        .byte   $81,$42,$42,$46,$82,$4A,$82,$22
        .byte   $81,$20,$22,$82,$26,$81,$30,$2C
        .byte   $81,$2A,$2C,$2A,$26,$82,$22,$48
        .byte   $81,$1C,$20,$82,$22,$85,$48,$81
        .byte   $42,$82,$44,$81,$48,$82,$1C,$81
        .byte   $48,$82,$44,$00,$88,$02,$82,$22
        .byte   $81,$20,$22,$82,$26,$81,$30,$2C
        .byte   $81,$2A,$2C,$2A,$26,$82,$22,$48
        .byte   $81,$1C,$20,$82,$22,$85,$48,$81
        .byte   $42,$82,$44,$81,$48,$82,$1C,$81
        .byte   $48,$82,$44,$82,$0A,$02,$08,$02
        .byte   $04,$02,$2A,$02,$2C,$02,$2A,$02
        .byte   $26,$02,$22,$02,$86,$26,$81,$22
        .byte   $20,$86,$22,$81,$20,$1C,$86,$20
        .byte   $81,$1C,$48,$82,$1C,$81,$20,$22
        .byte   $82,$26,$81,$2A,$22,$00,$82,$1C
        .byte   $81,$48,$44,$80,$48,$44,$83,$48
        .byte   $81,$02,$44,$42,$80,$44,$42,$83
        .byte   $44,$81,$02,$42,$3E,$80,$42,$3E
        .byte   $85,$42,$82,$42,$02,$1C,$02,$82
        .byte   $20,$02,$2A,$02,$1C,$02,$26,$02
        .byte   $48,$02,$22,$02,$44,$02,$46,$02
        .byte   $80,$20,$22,$85,$20,$81,$22,$20
        .byte   $1C,$20,$02,$2C,$2A,$26,$22,$20
        .byte   $1C,$20,$80,$22,$20,$86,$22,$81
        .byte   $02,$02,$2A,$26,$22,$20,$22,$1C
        .byte   $20,$00,$83,$1C,$48,$4A,$82,$1C
        .byte   $20,$84,$42,$83,$3E,$82,$42,$46
        .byte   $82,$48,$30,$2C,$44,$42,$46,$4A
        .byte   $42,$1C,$81,$04,$30,$82,$04,$81
        .byte   $1C,$48,$82,$46,$42,$46,$3E,$81
        .byte   $22,$20,$1C,$20,$82,$48,$81,$1C
        .byte   $20,$84,$22,$26,$2A,$26,$48,$00
        .byte   $83,$48,$3E,$81,$02,$1E,$1C,$48
        .byte   $82,$1C,$81,$48,$44,$81,$02,$22
        .byte   $20,$1C,$82,$20,$81,$1C,$48,$02
        .byte   $26,$22,$20,$82,$22,$81,$20,$1C
        .byte   $02,$20,$1C,$48,$3E,$48,$3A,$46
        .byte   $02,$3A,$3E,$34,$80,$38,$34,$85
        .byte   $38,$82,$48,$30,$2C,$44,$42,$2A
        .byte   $44,$2C,$46,$2E,$48,$30,$4A,$32
        .byte   $1C,$22,$83,$26,$3E,$48,$30,$86
        .byte   $04,$85,$32,$81,$2E,$81,$2A,$26
        .byte   $83,$2A,$82,$08,$86,$04,$83,$0C
        .byte   $82,$2C,$83,$08,$82,$2A,$82,$04
        .byte   $2E,$26,$24,$81,$20,$2A,$2E,$32
        .byte   $86,$04,$85,$32,$81,$2E,$2A,$26
        .byte   $83,$2A,$82,$08,$04,$1C,$20,$26
        .byte   $24,$1C,$83,$1C,$82,$4A,$84,$1C
        .byte   $81,$02,$20,$22,$26,$00,$82,$02
        .byte   $81,$1C,$02,$1C,$02,$82,$02,$81
        .byte   $1C,$02,$4A,$02,$82,$02,$81,$20
        .byte   $02,$4A,$02,$82,$02,$81,$1C,$02
        .byte   $82,$02,$02,$81,$1C,$02,$24,$02
        .byte   $82,$02,$81,$20,$02,$1E,$02,$46
        .byte   $02,$1C,$02,$26,$02,$26,$02,$83
        .byte   $26,$82,$02,$81,$1C,$02,$1C,$02
        .byte   $82,$02,$81,$1C,$02,$4A,$02,$82
        .byte   $02,$81,$20,$02,$4A,$02,$24,$02
        .byte   $3C,$02,$40,$02,$1C,$02,$42,$02
        .byte   $3C,$02,$83,$3E,$82,$3E,$86,$3E
        .byte   $83,$3C,$82,$02,$82,$1C,$0C,$0C
        .byte   $26,$12,$12,$24,$12,$12,$2E,$0C
        .byte   $2A,$28,$0C,$26,$24,$0C,$22,$20
        .byte   $0E,$16,$04,$83,$32,$82,$1C,$0C
        .byte   $0C,$26,$12,$12,$24,$12,$12,$83
        .byte   $2E,$82,$2C,$86,$2A,$82,$2A,$08
        .byte   $12,$83,$1C,$82,$2A,$83,$1C,$82
        .byte   $48,$83,$2A,$81,$26,$1C,$85,$22
        .byte   $81,$20,$22,$26,$20,$48,$84,$48
        .byte   $82,$02,$83,$2A,$81,$26,$1C,$85
        .byte   $22,$81,$20,$22,$04,$84,$30,$81
        .byte   $02,$22,$26,$2A,$00,$86,$1C,$44
        .byte   $81,$3E,$42,$84,$42,$82,$02,$86
        .byte   $1C,$44,$84,$26,$83,$02,$81,$44
        .byte   $22,$83,$04,$81,$48,$26,$83,$08
        .byte   $81,$3A,$48,$26,$22,$2A,$30,$0E
        .byte   $0A,$30,$2A,$26,$22,$81,$44,$22
        .byte   $83,$04,$81,$48,$26,$83,$08,$81
        .byte   $3A,$48,$26,$22,$2A,$30,$0E,$0A
        .byte   $30,$2A,$26,$22,$82,$2E,$2E,$2E
        .byte   $2E,$2A,$26,$2A,$2A,$2A,$2A,$26
        .byte   $24,$26,$26,$26,$26,$24,$20,$84
        .byte   $24,$83,$02,$82,$24,$24,$24,$20
        .byte   $1C,$4A,$86,$1C,$83,$20,$81,$24
        .byte   $26,$85,$2A,$2A,$2A,$2A,$2A,$2A
        .byte   $2A,$81,$2A,$2E,$32,$00,$86,$1C
        .byte   $4A,$20,$1E,$1C,$4A,$85,$4A,$46
        .byte   $4A,$46,$86,$46,$44,$42,$83,$46
        .byte   $81,$44,$4A,$85,$20,$1E,$1C,$4A
        .byte   $20,$1E,$1C,$26,$85,$20,$82,$24
        .byte   $81,$26,$85,$2A,$81,$42,$2A,$26
        .byte   $85,$24,$82,$26,$81,$2A,$85,$2E
        .byte   $81,$46,$4A,$1E,$85,$20,$82,$24
        .byte   $81,$26,$85,$2A,$82,$42,$81,$2A
        .byte   $85,$1C,$82,$42,$81,$42,$85,$1C
        .byte   $82,$42,$81,$42,$85,$4A,$82,$1C
        .byte   $81,$20,$85,$24,$82,$28,$81,$2C
        .byte   $83,$2E,$82,$2A,$83,$28,$82,$26
        .byte   $85,$24,$22,$20,$82,$2A,$81,$26
        .byte   $85,$24,$22,$20,$2A,$84,$24,$82
        .byte   $1C,$2A,$87,$28,$80,$20,$84,$46
        .byte   $82,$28,$84,$26,$82,$2A,$26,$80
        .byte   $26,$24,$20,$84,$24,$82,$02,$80
        .byte   $02,$00,$88,$02,$84,$24,$82,$1C
        .byte   $2A,$87,$28,$80,$20,$84,$46,$82
        .byte   $28,$84,$26,$82,$2A,$26,$80,$26
        .byte   $24,$20,$84,$24,$82,$02,$80,$02
        .byte   $81,$04,$04,$02,$04,$04,$04,$04
        .byte   $04,$02,$04,$04,$04,$04,$04,$02
        .byte   $04,$04,$04,$04,$04,$02,$04,$04
        .byte   $04,$04,$04,$02,$04,$04,$04,$04
        .byte   $04,$02,$04,$04,$04,$04,$04,$02
        .byte   $04,$04,$04,$04,$04,$02,$04,$04
        .byte   $04,$84,$24,$82,$1C,$2A,$87,$28
        .byte   $80,$20,$84,$46,$82,$28,$84,$26
        .byte   $82,$2A,$2C,$86,$04,$08,$00,$84
        .byte   $42,$82,$3C,$4A,$84,$46,$82,$40
        .byte   $20,$84,$44,$82,$48,$1C,$86,$26
        .byte   $2C,$04,$04,$02,$04,$04,$04,$04
        .byte   $04,$02,$04,$04,$04,$04,$04,$02
        .byte   $04,$04,$04,$04,$04,$02,$04,$04
        .byte   $04,$04,$04,$02,$04,$04,$04,$04
        .byte   $04,$02,$04,$04,$04,$04,$04,$02
        .byte   $04,$04,$04,$30,$30,$02,$30,$30
        .byte   $30,$84,$0C,$82,$04,$12,$87,$10
        .byte   $80,$08,$86,$2E,$82,$30,$16,$84
        .byte   $12,$82,$04,$12,$87,$10,$80,$08
        .byte   $86,$2E,$82,$30,$16,$84,$12,$82
        .byte   $04,$1A,$87,$18,$80,$0E,$86,$08
        .byte   $82,$0C,$68,$84,$64,$82,$14,$6E
        .byte   $87,$64,$80,$16,$83,$0E,$87,$16
        .byte   $80,$0E,$83,$04,$87,$0E,$80,$04
        .byte   $83,$2E,$2C,$81,$2A,$26,$00,$84
        .byte   $2A,$82,$2A,$04,$87,$2E,$80,$32
        .byte   $86,$28,$82,$26,$04,$84,$32,$82
        .byte   $2A,$04,$87,$2E,$80,$32,$86,$28
        .byte   $82,$26,$04,$84,$32,$82,$2A,$08
        .byte   $87,$08,$80,$30,$86,$26,$82,$2A
        .byte   $0C,$84,$0A,$82,$04,$14,$87,$0E
        .byte   $80,$04,$83,$2E,$87,$04,$80,$2E
        .byte   $83,$26,$87,$2E,$80,$26,$83,$1C
        .byte   $1C,$82,$20,$81,$2E,$0C,$1A,$64
        .byte   $6C,$72,$08,$16,$64,$68,$6C,$72
        .byte   $2A,$08,$10,$12,$1A,$68,$04,$12
        .byte   $18,$68,$6E,$30,$2E,$0C,$1A,$64
        .byte   $6C,$72,$08,$16,$64,$68,$6C,$72
        .byte   $2A,$08,$10,$12,$1A,$68,$04,$12
        .byte   $18,$68,$6E,$30,$2E,$0C,$1A,$64
        .byte   $6C,$72,$08,$16,$64,$68,$70,$76
        .byte   $2A,$08,$12,$18,$68,$6E,$04,$12
        .byte   $64,$68,$30,$6C,$2C,$0A,$18,$64
        .byte   $6A,$74,$1E,$2C,$0A,$0E,$14,$66
        .byte   $12,$12,$02,$12,$12,$12,$12,$12
        .byte   $02,$12,$12,$12,$12,$12,$02,$12
        .byte   $12,$12,$12,$12,$02,$12,$12,$12
        .byte   $80,$48,$48,$81,$48,$46,$80,$02
        .byte   $42,$81,$02,$46,$02,$48,$02,$1C
        .byte   $02,$83,$42,$81,$02,$80,$48,$48
        .byte   $81,$48,$46,$80,$02,$42,$81,$02
        .byte   $46,$02,$48,$02,$1C,$02,$83,$42
        .byte   $81,$02,$00,$80,$42,$42,$81,$42
        .byte   $3E,$80,$02,$3A,$81,$02,$3E,$02
        .byte   $42,$02,$46,$02,$83,$3A,$81,$02
        .byte   $80,$42,$42,$81,$42,$3E,$80,$02
        .byte   $3A,$81,$02,$3E,$02,$42,$02,$46
        .byte   $02,$83,$3A,$81,$02,$81,$34,$34
        .byte   $3A,$34,$48,$46,$26,$22,$81,$34
        .byte   $34,$3A,$34,$48,$46,$26,$22,$81
        .byte   $34,$34,$3A,$34,$48,$46,$26,$22
        .byte   $81,$34,$34,$3A,$34,$48,$46,$26
        .byte   $22,$90,$90,$91,$A7,$90,$97,$A0
        .byte   $81,$91,$90,$90,$91,$A7,$90,$97
        .byte   $A0,$A0,$A0,$80,$A0,$90,$90,$91
        .byte   $A7,$90,$97,$A0,$81,$91,$90,$90
        .byte   $91,$A7,$90,$80,$A0,$A0,$A0,$A0
        .byte   $A0,$A0,$A0,$80,$44,$44,$81,$44
        .byte   $42,$80,$02,$3E,$81,$02,$42,$02
        .byte   $44,$02,$48,$02,$83,$3E,$81,$02
        .byte   $80,$44,$44,$81,$44,$42,$80,$02
        .byte   $3E,$81,$02,$42,$02,$44,$02,$48
        .byte   $02,$83,$3E,$81,$02,$00,$80,$3E
        .byte   $3E,$81,$3E,$3A,$80,$02,$36,$81
        .byte   $02,$3A,$02,$3E,$02,$42,$02,$83
        .byte   $36,$81,$02,$80,$3E,$3E,$81,$3E
        .byte   $3A,$80,$02,$36,$81,$02,$3A,$02
        .byte   $3E,$02,$42,$02,$83,$36,$81,$02
        .byte   $81,$60,$60,$36,$60,$44,$42,$22
        .byte   $1E,$60,$60,$36,$60,$44,$42,$22
        .byte   $1E,$60,$60,$36,$60,$44,$42,$22
        .byte   $1E,$60,$60,$36,$60,$44,$42,$22
        .byte   $1E,$90,$90,$91,$A7,$90,$97,$A0
        .byte   $81,$91,$90,$90,$91,$A7,$90,$97
        .byte   $A0,$A0,$A0,$80,$A0,$90,$90,$91
        .byte   $A7,$90,$97,$A0,$81,$91,$90,$90
        .byte   $91,$A7,$90,$A0,$A0,$80,$A0,$A0
        .byte   $80,$A0,$A0,$80,$48,$48,$81,$48
        .byte   $46,$80,$02,$42,$81,$02,$46,$02
        .byte   $48,$02,$1C,$02,$83,$42,$81,$02
        .byte   $80,$48,$48,$81,$48,$46,$80,$02
        .byte   $42,$81,$02,$46,$02,$48,$02,$1C
        .byte   $02,$20,$02,$22,$02,$24,$00,$80
        .byte   $42,$42,$81,$42,$3E,$80,$02,$3A
        .byte   $81,$02,$3E,$02,$42,$02,$46,$02
        .byte   $83,$3A,$81,$02,$80,$42,$42,$81
        .byte   $42,$3E,$80,$02,$3A,$81,$02,$3E
        .byte   $02,$42,$02,$44,$02,$48,$02,$4A
        .byte   $02,$1E,$81,$34,$34,$3A,$34,$48
        .byte   $46,$26,$22,$34,$34,$3A,$34,$48
        .byte   $46,$26,$22,$34,$34,$3A,$34,$48
        .byte   $46,$60,$62,$34,$34,$34,$34,$34
        .byte   $34,$1C,$1C,$90,$90,$91,$A7,$90
        .byte   $97,$A0,$81,$91,$90,$90,$91,$A7
        .byte   $90,$97,$A0,$A0,$A0,$80,$A0,$90
        .byte   $90,$91,$A7,$90,$97,$A0,$81,$91
        .byte   $91,$A1,$A1,$A1,$A0,$A0,$A0,$A0
        .byte   $80,$A7,$80,$02,$24,$81,$24,$22
        .byte   $80,$02,$1E,$81,$02,$22,$02,$22
        .byte   $02,$1E,$02,$83,$4A,$81,$02,$80
        .byte   $20,$20,$81,$20,$1E,$80,$02,$4A
        .byte   $81,$02,$1E,$02,$1E,$02,$4A,$02
        .byte   $83,$46,$81,$02,$00,$80,$02,$1E
        .byte   $81,$1E,$4A,$80,$02,$46,$81,$02
        .byte   $4A,$02,$4A,$02,$46,$02,$83,$44
        .byte   $81,$02,$80,$4A,$4A,$81,$4A,$46
        .byte   $80,$02,$42,$81,$02,$46,$02,$46
        .byte   $02,$42,$02,$83,$40,$81,$02,$80
        .byte   $4A,$4A,$81,$4A,$32,$28,$2E,$32
        .byte   $06,$0A,$3C,$3C,$24,$4A,$20,$24
        .byte   $2E,$2C,$46,$46,$2E,$24,$2A,$2E
        .byte   $32,$06,$38,$38,$20,$46,$20,$1E
        .byte   $1C,$4A,$90,$90,$91,$A7,$90,$97
        .byte   $A0,$81,$91,$90,$90,$91,$A7,$90
        .byte   $97,$A0,$A0,$A0,$80,$A0,$90,$90
        .byte   $91,$A7,$90,$97,$A0,$81,$91,$91
        .byte   $A1,$A1,$A1,$A0,$A0,$A0,$A0,$80
        .byte   $A7,$80,$02,$24,$81,$24,$22,$80
        .byte   $02,$1E,$81,$02,$22,$02,$22,$02
        .byte   $1E,$02,$83,$4A,$81,$02,$80,$20
        .byte   $20,$81,$20,$1E,$80,$02,$4A,$81
        .byte   $02,$1E,$02,$1E,$02,$24,$24,$24
        .byte   $80,$24,$24,$24,$24,$02,$80,$24
        .byte   $88,$20,$1E,$1C,$4A,$48,$46,$00
        .byte   $80,$02,$1E,$81,$1E,$4A,$80,$02
        .byte   $46,$81,$02,$4A,$02,$4A,$02,$46
        .byte   $02,$83,$44,$81,$02,$80,$4A,$4A
        .byte   $81,$4A,$46,$80,$02,$42,$81,$02
        .byte   $46,$02,$46,$02,$46,$46,$46,$80
        .byte   $46,$46,$46,$46,$02,$80,$3E,$88
        .byte   $3C,$3A,$38,$36,$34,$62,$80,$4A
        .byte   $4A,$81,$4A,$32,$28,$2E,$32,$06
        .byte   $0A,$3C,$3C,$24,$4A,$20,$24,$2E
        .byte   $2C,$46,$46,$2E,$3C,$42,$46,$46
        .byte   $42,$40,$40,$40,$40,$80,$4A,$4A
        .byte   $4A,$4A,$02,$87,$42,$90,$90,$91
        .byte   $A7,$90,$97,$A0,$81,$91,$90,$90
        .byte   $91,$A7,$90,$97,$A0,$A0,$A0,$80
        .byte   $A0,$90,$90,$91,$A7,$90,$97,$A0
        .byte   $81,$91,$91,$A1,$A1,$A1,$A0,$A0
        .byte   $A0,$A0,$80,$A7,$86,$2A,$82,$20
        .byte   $83,$2A,$81,$02,$1C,$20,$26,$83
        .byte   $2A,$81,$02,$04,$2E,$26,$83,$2A
        .byte   $81,$02,$26,$2A,$04,$84,$08,$00
        .byte   $88,$02,$86,$2A,$82,$20,$83,$2A
        .byte   $81,$02,$1C,$20,$26,$83,$2A,$81
        .byte   $02,$04,$2E,$26,$83,$2A,$81,$02
        .byte   $26,$2A,$04,$84,$32,$84,$02,$02
        .byte   $86,$02,$82,$20,$2A,$81,$20,$2A
        .byte   $82,$04,$2C,$84,$2A,$85,$24,$24
        .byte   $82,$20,$28,$85,$24,$24,$82,$2A
        .byte   $28,$85,$24,$24,$82,$20,$28,$85
        .byte   $24,$24,$82,$2A,$28,$84,$16,$81
        .byte   $02,$80,$12,$10,$81,$12,$80,$10
        .byte   $08,$86,$2E,$81,$02,$80,$32,$04
        .byte   $81,$08,$80,$0C,$10,$81,$12,$83
        .byte   $10,$81,$02,$12,$08,$80,$04,$08
        .byte   $84,$04,$81,$2E,$00,$85,$42,$42
        .byte   $82,$40,$46,$85,$42,$42,$82,$4A
        .byte   $46,$85,$42,$42,$82,$40,$46,$85
        .byte   $42,$42,$82,$4A,$46,$85,$42,$42
        .byte   $82,$40,$46,$85,$42,$42,$82,$4A
        .byte   $46,$85,$42,$42,$82,$40,$46,$85
        .byte   $42,$42,$82,$4A,$46,$85,$24,$24
        .byte   $82,$20,$28,$85,$24,$24,$82,$20
        .byte   $28,$85,$24,$24,$82,$2A,$28,$85
        .byte   $24,$24,$82,$20,$28,$85,$1C,$1C
        .byte   $82,$1C,$1C,$85,$1C,$1C,$82,$1C
        .byte   $1C,$85,$1C,$1C,$82,$1C,$1C,$85
        .byte   $1C,$1C,$82,$1C,$1C,$85,$1C,$1C
        .byte   $82,$1C,$1C,$85,$1C,$1C,$82,$1C
        .byte   $1C,$85,$1C,$1C,$82,$1C,$1C,$85
        .byte   $1C,$1C,$82,$1C,$1C,$85,$1C,$1C
        .byte   $82,$1C,$1C,$85,$1C,$1C,$82,$1C
        .byte   $1C,$85,$1C,$1C,$82,$1C,$1C,$85
        .byte   $1C,$1C,$82,$1C,$1C,$95,$95,$91
        .byte   $A1,$91,$91,$95,$95,$91,$A1,$91
        .byte   $A1,$95,$95,$91,$A1,$91,$91,$95
        .byte   $95,$91,$A1,$A1,$A1,$95,$95,$91
        .byte   $A1,$91,$91,$95,$95,$91,$A1,$91
        .byte   $91,$95,$95,$91,$A1,$91,$91,$95
        .byte   $95,$91,$A1,$91,$A1,$95,$95,$91
        .byte   $A1,$91,$A1,$95,$95,$91,$A1,$91
        .byte   $A1,$95,$95,$91,$A1,$91,$A1,$95
        .byte   $95,$91,$A1,$91,$A1,$84,$16,$81
        .byte   $02,$80,$1A,$0C,$81,$12,$80,$10
        .byte   $08,$86,$2E,$81,$02,$80,$32,$04
        .byte   $81,$08,$80,$0C,$10,$81,$12,$83
        .byte   $10,$81,$02,$12,$08,$84,$68,$82
        .byte   $02,$84,$16,$81,$02,$80,$18,$08
        .byte   $81,$0E,$80,$0C,$08,$86,$30,$81
        .byte   $02,$80,$30,$04,$81,$08,$80,$0C
        .byte   $0E,$81,$12,$83,$08,$81,$02,$0C
        .byte   $04,$84,$64,$82,$02,$00,$85,$42
        .byte   $42,$82,$40,$46,$85,$42,$42,$82
        .byte   $4A,$46,$85,$42,$42,$82,$40,$46
        .byte   $85,$42,$42,$82,$4A,$46,$85,$3E
        .byte   $3E,$82,$3C,$42,$85,$3E,$3E,$82
        .byte   $3C,$42,$85,$3E,$3E,$82,$3C,$42
        .byte   $85,$3E,$3E,$82,$3C,$42,$85,$1C
        .byte   $1C,$82,$1C,$1C,$85,$1C,$1C,$82
        .byte   $1C,$1C,$85,$1C,$1C,$82,$1C,$1C
        .byte   $85,$1C,$1C,$82,$1C,$1C,$85,$48
        .byte   $48,$82,$48,$48,$85,$48,$48,$82
        .byte   $48,$48,$85,$48,$48,$82,$48,$48
        .byte   $85,$48,$48,$82,$48,$48,$95,$95
        .byte   $91,$A1,$91,$91,$95,$95,$91,$A1
        .byte   $91,$91,$95,$95,$91,$A1,$91,$91
        .byte   $95,$95,$91,$A1,$A1,$A1,$95,$95
        .byte   $91,$A1,$91,$91,$95,$95,$91,$A1
        .byte   $91,$91,$95,$95,$91,$A1,$91,$91
        .byte   $95,$95,$91,$A1,$91,$91,$84,$12
        .byte   $81,$02,$80,$14,$04,$81,$0A,$80
        .byte   $08,$04,$86,$2C,$81,$02,$80,$2C
        .byte   $30,$81,$04,$80,$08,$0A,$81,$0E
        .byte   $83,$04,$81,$02,$08,$30,$84,$12
        .byte   $82,$02,$00,$85,$3A,$3A,$82,$38
        .byte   $3E,$85,$3A,$3A,$82,$38,$3E,$85
        .byte   $3A,$3A,$82,$38,$3E,$85,$1C,$1C
        .byte   $82,$1E,$1E,$85,$2C,$2C,$82,$2C
        .byte   $2C,$85,$2C,$2C,$82,$2C,$2C,$85
        .byte   $2C,$2C,$82,$2C,$2C,$85,$2A,$2A
        .byte   $82,$0A,$0A,$95,$95,$91,$A1,$91
        .byte   $91,$95,$95,$91,$A1,$91,$91,$95
        .byte   $95,$91,$A1,$91,$91,$95,$95,$91
        .byte   $A1,$A1,$A1,$81,$0A,$08,$0A,$83
        .byte   $18,$81,$02,$0A,$82,$08,$0A,$81
        .byte   $08,$0A,$84,$30,$81,$02,$81,$0A
        .byte   $08,$0A,$83,$18,$81,$02,$0A,$82
        .byte   $08,$0A,$81,$08,$0A,$84,$30,$81
        .byte   $02,$00,$88,$02,$81,$0A,$08,$0A
        .byte   $83,$18,$81,$02,$0A,$82,$08,$0A
        .byte   $81,$08,$0A,$84,$30,$81,$02,$81
        .byte   $0A,$08,$0A,$83,$18,$81,$02,$0A
        .byte   $82,$08,$0A,$81,$08,$0A,$84,$30
        .byte   $81,$02,$85,$14,$12,$83,$0E,$81
        .byte   $02,$12,$85,$14,$12,$83,$0E,$81
        .byte   $02,$12,$85,$14,$12,$83,$0E,$81
        .byte   $02,$12,$85,$14,$12,$82,$0E,$81
        .byte   $12,$82,$14,$81,$18,$95,$95,$95
        .byte   $81,$A1,$81,$95,$95,$95,$81,$A1
        .byte   $81,$95,$95,$95,$81,$A1,$81,$95
        .byte   $95,$95,$81,$A1,$81,$81,$10,$0E
        .byte   $10,$83,$66,$81,$02,$10,$82,$0E
        .byte   $10,$81,$0E,$10,$84,$06,$81,$02
        .byte   $81,$10,$0E,$10,$83,$66,$81,$02
        .byte   $10,$82,$0E,$81,$10,$81,$16,$14
        .byte   $16,$85,$6C,$81,$64,$1A,$64,$85
        .byte   $72,$00,$88,$02,$81,$10,$0E,$10
        .byte   $83,$66,$81,$02,$10,$82,$0E,$10
        .byte   $81,$0E,$10,$84,$06,$81,$02,$81
        .byte   $10,$0E,$10,$83,$66,$81,$02,$10
        .byte   $82,$0E,$81,$10,$81,$16,$14,$16
        .byte   $85,$6C,$81,$64,$1A,$64,$85,$72
        .byte   $85,$1A,$18,$83,$14,$81,$02,$18
        .byte   $85,$1A,$18,$83,$14,$81,$02,$18
        .byte   $85,$1A,$18,$14,$10,$85,$0C,$08
        .byte   $04,$32,$95,$95,$95,$81,$A1,$81
        .byte   $95,$95,$95,$81,$A1,$81,$95,$95
        .byte   $95,$81,$A1,$81,$95,$95,$95,$81
        .byte   $A1,$81,$82,$04,$04,$81,$08,$82
        .byte   $0A,$84,$0C,$00,$82,$24,$24,$81
        .byte   $26,$82,$28,$84,$2A,$82,$1C,$1C
        .byte   $81,$1C,$82,$1C,$84,$1C,$82,$02
        .byte   $81,$2A,$04,$0C,$12,$0E,$02,$0C
        .byte   $0E,$02,$16,$12,$82,$02,$02,$81
        .byte   $64,$85,$02,$02,$82,$02,$81,$2E
        .byte   $04,$0E,$16,$12,$82,$02,$02,$81
        .byte   $04,$82,$0E,$81,$0C,$82,$0E,$81
        .byte   $12,$85,$02,$02,$00,$86,$24,$26
        .byte   $83,$28,$81,$02,$86,$2A,$81,$02
        .byte   $86,$26,$2A,$2E,$85,$04,$32,$81
        .byte   $34,$02,$02,$1C,$02,$34,$38,$02
        .byte   $02,$20,$02,$38,$3A,$02,$02,$22
        .byte   $02,$3A,$3C,$02,$02,$24,$02,$3C
        .byte   $3E,$02,$02,$26,$02,$3E,$3C,$02
        .byte   $02,$24,$02,$3C,$38,$02,$3C,$3E
        .byte   $02,$42,$02,$02,$38,$42,$02,$02
SoundFiller3:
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
        .byte   $FF,$FF
; Draws the 3-row title for message $D8 next to the scroll position
DrawBanner:
        lda     #$02
        sta     tmp0+1
@LBB84:  ldx     banner_number
        lda     BannerColumn,x
        sta     tmp2
        lda     BannerLength,x
        sta     tmp2+1
        jsr     BannerPosition
        lda     banner_number
        asl     a
        clc
        adc     tmp0+1
        adc     banner_number
        tax
        lda     BannerRowLo,x
        sta     tmp2
        lda     BannerRowHi,x
        sta     tmp2+1
        jsr     QueueBannerRow
        dec     tmp0+1
        bpl     @LBB84
        rts

BannerPosition:
        lda     scroll_y
        lsr     a
        clc
        adc     #$01
        adc     tmp0+1
        cmp     #$1E
        bcc     @LBBBC
        sbc     #$1E
@LBBBC:  sta     tmp4
        lda     scroll_x
        lsr     a
        clc
        adc     tmp2
        cmp     #$20
        bcc     @LBBCA
        sbc     #$20
@LBBCA:  sta     tmp4+1
        lda     #$20
        sec
        sbc     tmp4+1
        cmp     tmp2+1
        bcs     @LBBE0
        sta     tmp6
        lda     tmp2+1
        sec
        sbc     tmp6
        sta     tmp6+1
        bne     @LBBE8
@LBBE0:  lda     tmp2+1
        sta     tmp6
        lda     #$00
        sta     tmp6+1
@LBBE8:  lda     tmp4
        ldx     #$20
        stx     MMC5_MUL_B
        sta     MMC5_MUL_A
        lda     MMC5_MUL_A
        ldx     MMC5_MUL_B
        clc
        adc     tmp4+1
        sta     tmp4
        txa
        adc     #$00
        sta     tmp4+1
        rts

; Adds one row to the PPU queue, split in two if it wraps
QueueBannerRow:
        ldx     ppu_queue_write
        ldy     #$00
        lda     tmp4
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp6
        sta     ppu_queue,x
        inx
@LBC1B:  lda     (tmp2),y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp6
        bne     @LBC1B
        lda     tmp6+1
        beq     @LBC49
        sta     tmp6
        lda     #$00
        sta     tmp6+1
        lda     tmp4
        and     #$E0
        sta     ppu_queue,x
        inx
        lda     tmp4+1
        ora     #$20
        sta     ppu_queue,x
        inx
        lda     tmp6
        sta     ppu_queue,x
        inx
        jmp     @LBC1B

@LBC49:  stx     ppu_queue_write
        rts

BannerColumn:
        .byte   $10,$11,$11,$10,$0E,$0E,$0E,$0E
        .byte   $11,$0C,$0E,$10,$0E,$10,$10,$10
        .byte   $10,$10,$10,$10,$10,$10,$10,$10
        .byte   $10,$10,$10,$0F,$0F,$0F,$0F,$0E
        .byte   $11,$11,$0F,$10
BannerLength:
        .byte   $08,$04,$04,$07,$0A,$0B,$0B,$0B
        .byte   $05,$0E,$0A,$07,$0B,$07,$07,$07
        .byte   $07,$07,$07,$07,$07,$07,$07,$07
        .byte   $07,$07,$07,$08,$08,$08,$08,$0B
        .byte   $04,$05,$09,$07
BannerRowLo:
        .byte   $6C,$FE,$90,$74,$06,$98,$78,$0A
        .byte   $9C,$7C,$0E,$A0,$83,$15,$A7,$8D
        .byte   $1F,$B1,$98,$2A,$BC,$98,$2A,$BC
        .byte   $A3,$35,$C7,$A8,$3A,$CC,$B6,$48
        .byte   $DA,$C0,$52,$E4,$C7,$59,$EB,$C0
        .byte   $52,$E4,$C0,$52,$E4,$C0,$52,$E4
        .byte   $C0,$52,$E4,$C0,$52,$E4,$C0,$52
        .byte   $E4,$C0,$52,$E4,$C0,$52,$E4,$C0
        .byte   $52,$E4,$C0,$52,$E4,$C0,$52,$E4
        .byte   $C0,$52,$E4,$C0,$52,$E4,$C0,$52
        .byte   $E4,$D2,$64,$F6,$D2,$64,$F6,$D2
        .byte   $64,$F6,$D2,$64,$F6,$DA,$6C,$FE
        .byte   $E5,$77,$09,$E9,$7B,$0D,$EE,$80
        .byte   $12,$F7,$89,$1B
BannerRowHi:
        .byte   $BD,$BD,$BE,$BD,$BE,$BE,$BD,$BE
        .byte   $BE,$BD,$BE,$BE,$BD,$BE,$BE,$BD
        .byte   $BE,$BE,$BD,$BE,$BE,$BD,$BE,$BE
        .byte   $BD,$BE,$BE,$BD,$BE,$BE,$BD,$BE
        .byte   $BE,$BD,$BE,$BE,$BD,$BE,$BE,$BD
        .byte   $BE,$BE,$BD,$BE,$BE,$BD,$BE,$BE
        .byte   $BD,$BE,$BE,$BD,$BE,$BE,$BD,$BE
        .byte   $BE,$BD,$BE,$BE,$BD,$BE,$BE,$BD
        .byte   $BE,$BE,$BD,$BE,$BE,$BD,$BE,$BE
        .byte   $BD,$BE,$BE,$BD,$BE,$BE,$BD,$BE
        .byte   $BE,$BD,$BE,$BE,$BD,$BE,$BE,$BD
        .byte   $BE,$BE,$BD,$BE,$BE,$BD,$BE,$BE
        .byte   $BD,$BE,$BF,$BD,$BE,$BF,$BD,$BE
        .byte   $BF,$BD,$BE,$BF
; Three rows per title; the middle row is ASCII
BannerText:
        .byte   $07,$2F,$2F,$24,$00,$2A,$2F,$22
        .byte   $14,$2F,$37,$2E,$03,$29,$34,$39
        .byte   $03,$21,$30,$29,$34,$21,$2C,$0D
        .byte   $25,$34,$32,$2F,$30,$2F,$2C,$29
        .byte   $33,$0D,$25,$27,$21,$32,$2F,$30
        .byte   $2F,$2C,$29,$33,$14,$32,$21,$26
        .byte   $26,$29,$23,$00,$2A,$21,$2D,$03
        .byte   $32,$29,$2D,$25,$0D,$2F,$2E,$33
        .byte   $34,$25,$32,$00,$21,$34,$34,$21
        .byte   $23,$2B,$05,$21,$32,$34,$28,$31
        .byte   $35,$21,$2B,$25,$10,$32,$25,$33
        .byte   $25,$2E,$34,$13,$29,$33,$34,$25
        .byte   $32,$00,$03,$29,$34,$39,$10,$32
        .byte   $21,$23,$34,$29,$23,$25,$08,$2F
        .byte   $37,$00,$14,$2F,$00,$0C,$2F,$21
        .byte   $2E,$06,$29,$32,$25,$06,$2C,$2F
        .byte   $2F,$24,$01,$29,$32,$00,$23,$32
        .byte   $21,$33,$28,$14,$2F,$32,$2E,$21
        .byte   $24,$25,$47,$6F,$6F,$64,$00,$6A
        .byte   $6F,$62,$54,$6F,$77,$6E,$43,$69
        .byte   $74,$79,$43,$61,$70,$69,$74,$61
        .byte   $6C,$4D,$65,$74,$72,$6F,$70,$6F
        .byte   $6C,$69,$73,$4D,$65,$67,$61,$72
        .byte   $6F,$70,$6F,$6C,$69,$73,$54,$72
        .byte   $61,$66,$66,$69,$63,$00,$6A,$61
        .byte   $6D,$43,$72,$69,$6D,$65,$4D,$6F
        .byte   $6E,$73,$74,$65,$72,$00,$61,$74
        .byte   $74,$61,$63,$6B,$45,$61,$72,$74
        .byte   $68,$71,$75,$61,$6B,$65,$50,$72
        .byte   $65,$73,$65,$6E,$74,$53,$69,$73
        .byte   $74,$65,$72,$00,$43,$69,$74,$79
        .byte   $50,$72,$61,$63,$74,$69,$63,$65
        .byte   $48,$6F,$77,$00,$54,$6F,$00,$4C
        .byte   $6F,$61,$6E,$46,$69,$72,$65,$46
        .byte   $6C,$6F,$6F,$64,$41,$69,$72,$00
        .byte   $63,$72,$61,$73,$68,$54,$6F,$72
        .byte   $6E,$61,$64,$65,$87,$AF,$AF,$A4
        .byte   $81,$AA,$AF,$A2,$94,$AF,$B7,$AE
        .byte   $83,$A9,$B4,$B9,$83,$A1,$B0,$A9
        .byte   $B4,$A1,$AC,$8D,$A5,$B4,$B2,$AF
        .byte   $B0,$AF,$AC,$A9,$B3,$8D,$A5,$A7
        .byte   $A1,$B2,$AF,$B0,$AF,$AC,$A9,$B3
        .byte   $94,$B2,$A1,$A6,$A6,$A9,$A3,$81
        .byte   $AA,$A1,$AD,$83,$B2,$A9,$AD,$A5
        .byte   $8D,$AF,$AE,$B3,$B4,$A5,$B2,$81
        .byte   $A1,$B4,$B4,$A1,$A3,$AB,$85,$A1
        .byte   $B2,$B4,$A8,$B1,$B5,$A1,$AB,$A5
        .byte   $90,$B2,$A5,$B3,$A5,$AE,$B4,$93
        .byte   $A9,$B3,$B4,$A5,$B2,$81,$83,$A9
        .byte   $B4,$B9,$90,$B2,$A1,$A3,$B4,$A9
        .byte   $A3,$A5,$88,$AF,$B7,$81,$94,$AF
        .byte   $81,$8C,$AF,$A1,$AE,$86,$A9,$B2
        .byte   $A5,$86,$AC,$AF,$AF,$A4,$81,$A9
        .byte   $B2,$81,$A3,$B2,$A1,$B3,$A8,$94
        .byte   $AF,$B2,$AE,$A1,$A4,$A5
Bank00Filler:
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
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte   $FF,$FF,$FF,$FF,$FF,$FF
