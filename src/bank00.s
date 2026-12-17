; PRG bank $00 (8 KiB). Sound driver and banner titles.
; See docs/rom-layout.md for how this bank is mapped.

.include "hardware.inc"
.include "ram.inc"
.include "macros.inc"
.export SoundInitEntry, SoundFrame, SoundInit, MusicStop, ApuRestart
.export UpdateMusic, StartSong, FindSongStart, NextPattern, MusicStep
.export MusicStepTri, NoteDecay, GetEnvelope, PitchWobble, PitchSlide
.export ApplyFade, UnusedSweepWrite, PlayNoteSq1, PlayNote, WriteNoteHi
.export PlayNoteSq2, PlayNoteTri, PlayRest, UpdateSfx, UnusedSfxJumps
.export Sfx01Start, Sfx01Step, Sfx02Start, Sfx02Step, Sfx02Pitches
.export Sfx10Start, Sfx10Step, Sfx04Start, Sfx04Step, Sfx04TriNotes
.export Sfx04Notes, SoundFiller1, SongStarts, SongOrder, SoundFiller2
.export PatternHeaders, PatternData, SoundFiller3, DrawBanner
.export BannerPosition, QueueBannerRow, BannerColumn, BannerLength
.export BannerRowLo, BannerRowHi, BannerText, Bank00Filler

; Labels other banks may use (they are auto-imported there).

.segment "BANK00"

; Far-called by Reset
SoundInitEntry:
        jmp     SoundInit

; Called by Nmi every frame: music, then both sets of effects; clears the request bytes
SoundFrame:
        lda     #$C0
        sta     JOY2_FRAMECTR
        lda     sound_flags
        bpl     @dmc_allowed
        lda     APUSTATUS
        and     #$0F
        sta     APUSTATUS
@dmc_allowed:
        jsr     UpdateMusic
        jsr     UpdateSfx
        jsr     SfxDispatch
        lda     #$00
        sta     music_request
        sta     sfx_request
        sta     sfx2_request
        rts

; Called through SoundInitEntry: frame counter mode $40, DMC rate and level 0, music_fade_timer 0, enables the four tone channels in APUSTATUS
SoundInit:
        lda     #$40
        sta     JOY2_FRAMECTR
        lda     #$80
        sta     $4083
        asl     a
        sta     DMC_FREQ
        sta     DMC_RAW
        sta     $4083
        sta     music_fade_timer
        lda     #$0F
        sta     APUSTATUS
        rts

; Request bit 7, or a 0 in SongOrder: clears song_position, current_song and the fade timer, silences the triangle, then ApuRestart
MusicStop:
        lda     #$00
        sta     song_position
        sta     current_song
        sta     music_fade_timer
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
        bne     @new_request
        lda     song_position
        bne     @continue_song
        rts

@continue_song:
        jmp     MusicStep

@new_request:
        sta     current_song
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
        sta     music_fade_timer
        bne     @continue_song
; Restarts the APU channels and starts current_song from the beginning (falls into FindSongStart)
StartSong:
        lda     current_song
        jsr     ApuRestart
; Turns the request bits into an index into SongStarts
FindSongStart:
        tax
        asl     a
        bmi     @group_40
        asl     a
        bpl     @no_group
        asl     a
        beq     @no_group
        ldy     #$0C
        bne     @scan_bits
@group_40:
        ldy     #$05
        bne     @scan_bits
@no_group:
        ldy     #$FF
@scan_bits:
        txa
@scan_loop:
        iny
        lsr     a
        bcc     @scan_loop
        lda     SongStarts,y
        sta     song_position
        tay
; Y = song position: reads SongOrder; 0 stops the music, $FF repeats the song, $FE changes the request bits and restarts, else loads that pattern header
NextPattern:
        lda     SongStarts,y
        beq     MusicStop
        cmp     #$FF
        bne     @not_repeat
        lda     current_song
        ldy     #$FF
        bne     FindSongStart
@not_repeat:
        cmp     #$FE
        bne     @load_header
        lda     current_song
        asl     a
        bpl     @not_bit6
        ora     #$40
        bne     @store_bits
@not_bit6:
        tax
        asl     a
        bpl     @keep_bits
        txa
        and     #$3F
        ora     #$20
        bne     @store_bits
@keep_bits:
        txa
@store_bits:
        and     #$7F
        sta     current_song
        ldy     #$FF
        bne     FindSongStart
@load_header:
        tay
        lda     PatternHeaders,y
        sta     pattern_tempo
        lda     PatternHeaders+1,y
        sta     a:pattern_ptr
        lda     PatternHeaders+2,y
        sta     a:pattern_ptr+1
        lda     PatternHeaders+3,y
        sta     sq2_stream_pos
        lda     PatternHeaders+4,y
        sta     tri_stream_pos
        lda     PatternHeaders+5,y
        sta     pattern_envelopes
        lda     PatternHeaders+6,y
        sta     drum_stream_pos
        lda     #$01
        sta     sq1_note_timer
        sta     sq2_note_timer
        sta     tri_note_timer
        sta     drum_note_timer
        lda     #$00
        sta     sq1_stream_pos
        lda     APUSTATUS
        and     #$1B
        sta     APUSTATUS
        lda     APUSTATUS
        and     #$10
        ora     #$0F
        sta     APUSTATUS
; One frame of the current pattern, all four channels
MusicStep:
        lda     music_fade_timer
        beq     @no_restart
        dec     music_fade_timer
        bne     @no_restart
        lda     current_song
        jmp     StartSong

@no_restart:
        dec     sq1_note_timer
        bne     @sq1_update
        ldy     sq1_stream_pos
        inc     sq1_stream_pos
        lda     (pattern_ptr),y
        bne     @not_end
        inc     song_position
        ldy     song_position
        jmp     NextPattern

@not_end:
        bpl     @play_sq1
        tax
        asl     a
        bmi     @slide_note
        lda     #$00
        sta     sq1_slide_flag
        txa
        bne     @set_length
@slide_note:
        lda     #$80
        sta     sq1_slide_flag
        ldy     sq1_stream_pos
        inc     sq1_stream_pos
        lda     (pattern_ptr),y
@set_length:
        and     #$0F
        clc
        adc     pattern_tempo
        tay
        lda     NoteLengths,y
        sta     sq1_length
        ldy     sq1_stream_pos
        inc     sq1_stream_pos
        lda     (pattern_ptr),y
@play_sq1:
        jsr     PlayNoteSq1
        lda     sq1_length
        sta     sq1_note_timer
        jsr     NoteDecay
        sta     sq1_env_step
        lda     #$00
        sta     sq1_note_age
@sq1_update:
        inc     sq1_note_age
        ldy     sq1_env_step
        beq     @sq1_set_volume
        dec     sq1_env_step
@sq1_set_volume:
        lda     pattern_envelopes
        and     #$70
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     sq1_length
        jsr     GetEnvelope
        jsr     ApplyFade
        sta     SQ1_VOL
        lda     #$7F
        sta     SQ1_SWEEP
        lda     sq1_period_lo
        beq     @sq2_channel
        lda     sq1_note_age
        ldx     sq1_period_lo
        ldy     sq1_slide_flag
        bne     @sq1_slide
        jsr     PitchWobble
        jmp     @sq1_write_lo

@sq1_slide:
        ldy     #$00
        jsr     PitchSlide
@sq1_write_lo:
        stx     SQ1_LO
@sq2_channel:
        dec     sq2_note_timer
        bne     @sq2_update
        ldy     sq2_stream_pos
        bne     @sq2_active
        lda     #$50
        sta     SQ2_VOL
        jmp     MusicStepTri

@sq2_active:
        inc     sq2_stream_pos
        lda     (pattern_ptr),y
        bpl     @sq2_play
        tax
        asl     a
        bmi     @sq2_slide_note
        lda     #$00
        sta     sq2_slide_flag
        txa
        bne     @sq2_set_length
@sq2_slide_note:
        lda     #$80
        sta     sq2_slide_flag
        ldy     sq2_stream_pos
        inc     sq2_stream_pos
        lda     (pattern_ptr),y
@sq2_set_length:
        and     #$0F
        clc
        adc     pattern_tempo
        tay
        lda     NoteLengths,y
        sta     sq2_length
        ldy     sq2_stream_pos
        inc     sq2_stream_pos
        lda     (pattern_ptr),y
@sq2_play:
        ldx     sfx2_timer
        bne     @sq2_start_timer
        ldx     sfx_current
        bne     @sq2_start_timer
        ldx     #$97
        stx     SQ2_VOL
        ldx     #$7F
        stx     SQ2_SWEEP
        jsr     PlayNoteSq2
@sq2_start_timer:
        lda     sq2_length
        sta     sq2_note_timer
        jsr     NoteDecay
        sta     sq2_env_step
        lda     #$00
        sta     sq2_note_age
@sq2_update:
        inc     sq2_note_age
        ldy     sq2_env_step
        beq     @sq2_set_volume
        dec     sq2_env_step
@sq2_set_volume:
        lda     sfx2_timer
        bne     MusicStepTri
        lda     sfx_current
        bne     MusicStepTri
        lda     pattern_envelopes
        and     #$07
        tax
        lda     sq2_length
        jsr     GetEnvelope
        jsr     ApplyFade
        tax
        lda     pattern_envelopes
        and     #$07
        cmp     #$03
        beq     @full_vol
        cmp     #$06
        beq     @full_vol
        txa
        and     #$0F
        beq     @have_low_vol
        sec
        sbc     #$03
        bpl     @have_low_vol
        lda     #$01
@have_low_vol:
        sta     sound_tmp
        txa
        and     #$F0
        ora     sound_tmp
        jmp     @write_sq2_vol

@full_vol:
        txa
@write_sq2_vol:
        sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
        lda     sq2_period_lo
        beq     MusicStepTri
        lda     sq2_note_age
        ldx     sq2_period_lo
        ldy     sq2_slide_flag
        bne     @sq2_slide
        jsr     PitchWobble
        jmp     @sq2_write_lo

@sq2_slide:
        ldy     #$04
        jsr     PitchSlide
@sq2_write_lo:
        stx     SQ2_LO
; Part of MusicStep after the pulse 2 channel: fade check, then the triangle channel
MusicStepTri:
        lda     music_fade_timer
        beq     @tri_channel
        and     #$C0
        bne     @tri_channel
        lda     APUSTATUS
        and     #$03
        sta     APUSTATUS
        ora     #$0F
        sta     APUSTATUS
        rts

@tri_channel:
        dec     tri_note_timer
        bne     @drums
        ldy     tri_stream_pos
        inc     tri_stream_pos
        lda     (pattern_ptr),y
        bpl     @tri_note
        and     #$0F
        clc
        adc     pattern_tempo
        tay
        lda     NoteLengths,y
        sta     tri_length
        ldy     tri_stream_pos
        inc     tri_stream_pos
        lda     (pattern_ptr),y
@tri_note:
        ldx     sfx_current
        bne     @tri_start_timer
        ldx     sfx2_current
        bne     @tri_start_timer
        sta     sound_tmp
        ldx     #$2F
        ldy     pattern_envelopes
        bpl     @set_linear
        tya
        and     #$08
        bne     @tri_bit3_set
        ldx     #$FF
        bne     @set_linear
@tri_bit3_set:
        ldx     #$49
@set_linear:
        stx     TRI_LINEAR
        lda     sound_tmp
        jsr     PlayNoteTri
@tri_start_timer:
        lda     tri_length
        sta     tri_note_timer
@drums: dec     drum_note_timer
        bne     @done
        ldy     drum_stream_pos
        beq     @done
        inc     drum_stream_pos
        lda     (pattern_ptr),y
        sta     sound_tmp
        and     #$0F
        clc
        adc     pattern_tempo
        tay
        lda     NoteLengths,y
        sta     drum_length
        ldx     sfx2_current
        bne     @drum_timer
        ldx     sfx_current
        bne     @drum_timer
        lda     APUSTATUS
        and     #$10
        bne     @drum_timer
        lda     sound_tmp
        and     #$70
        beq     @drum_timer
        and     #$10
        beq     @long_sample
        lda     #$78
        sta     DMC_START
        lda     #$03
        sta     DMC_LEN
        lda     #$06
        sta     DMC_FREQ
        bne     @start_dmc
@long_sample:
        lda     #$78
        sta     DMC_START
        lda     #$08
        sta     DMC_LEN
        lda     #$0F
        sta     DMC_FREQ
@start_dmc:
        lda     sound_flags
        bmi     @drum_timer
        lda     APUSTATUS
        ora     #$10
        sta     APUSTATUS
@drum_timer:
        lda     drum_length
        sta     drum_note_timer
@done:  rts

; Short notes ($13 frames or less) fade faster
NoteDecay:
        clc
        cmp     #$13
        bcs     @long_note
        lda     #$17
        bne     @done
@long_note:
        lda     #$3F
@done:  rts

; X = envelope number, Y = step; reads bank $0A's envelope tables
GetEnvelope:
        clc
        cmp     #$13
        bcs     @long_note
        inx
        lda     #$E8
        clc
@short_base_loop:
        adc     #$18
        dex
        bne     @short_base_loop
        sta     sound_tmp
        tya
        clc
        adc     sound_tmp
        tay
        lda     EnvelopesShort,y
        bne     @done
@long_note:
        stx     sound_tmp+1
        inx
        lda     #$C0
@long_base_loop:
        clc
        adc     #$40
        dex
        bne     @long_base_loop
        sta     sound_tmp
        tya
        clc
        adc     sound_tmp
        tay
        lda     sound_tmp+1
        and     #$04
        bne     @upper_half
        lda     EnvelopesLong,y
        bne     @done
@upper_half:
        lda     EnvelopesLong+256,y
@done:  rts

; Called by MusicStep: A = note age, X = low period byte; from age $19 on returns X+1 or X-1, switching every 8 frames (bit 3 of the age)
PitchWobble:
        sec
        cmp     #$19
        bcc     @done
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bcs     @raise
        dex
        bne     @done
@raise: inx
@done:  rts

; MusicStep, slide notes: A = note age, X = low period byte, Y = channel offset; adds 2 (age bit 3 clear) or subtracts 2, into sq1_period_lo,y
PitchSlide:
        and     #$08
        bne     @slide_down
        txa
        clc
        adc     #$02
        bcc     @store
        lda     #$FF
        bne     @store
@slide_down:
        txa
        sec
        sbc     #$02
        bcs     @store
        lda     #$00
@store: sta     sq1_period_lo,y
        rts

; Lowers the volume while $07FB counts down between songs
ApplyFade:
        ldy     music_fade_timer
        beq     @done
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
        beq     @store_vol
        sec
        sbc     sound_tmp
        bpl     @store_vol
        lda     #$01
@store_vol:
        sta     sound_tmp
        txa
        and     #$F0
        ora     sound_tmp
@done:  rts

; ldy #$7F / sty SQ1_SWEEP; nothing reaches it
UnusedSweepWrite:
        .byte   $A0,$7F,$8C,$01,$40
; A = note: plays it on pulse 1 (X = 0, falls into PlayNote)
PlayNoteSq1:
        ldx     #$00
; A = note, X = channel register offset
PlayNote:
        tay
        lda     NotePeriods+1,y
        sta     sq1_period_lo,x
        beq     PlayRest
        sta     SQ1_LO,x
        lda     NotePeriods,y
; tail of PlayNote: ORs $08 into A and writes the channel's HI register (X = offset); PlayRest jumps here with A = 0
WriteNoteHi:
        ora     #$08
        sta     SQ1_HI,x
        rts

; A = note: plays it on pulse 2 through PlayNote (X = 4)
PlayNoteSq2:
        ldx     #$04
        bne     PlayNote
; A = note: plays it on the triangle through PlayNote (X = 8)
PlayNoteTri:
        ldx     #$08
        bne     PlayNote
; X = channel offset: writes $50 to its VOL register and a zero period; PlayNote goes here when the note's low period byte is 0
PlayRest:
        lda     #$50
        sta     SQ1_VOL,x
        lda     #$00
        sta     SQ1_LO,x
        beq     WriteNoteHi
; Starts the effect whose bit is set in $F1, or continues the one in $F4
UpdateSfx:
        ldy     sfx_request
        lda     sfx_current
        lsr     sfx_request
        bcs     Sfx01Start
        lsr     a
        bcs     Sfx01Step
        lsr     sfx_request
        bcs     @start_02
        lsr     a
        bcs     @step_02
        lsr     sfx_request
        bcs     @start_04
        lsr     a
        bcs     @step_04
        lsr     sfx_request
        bcs     @start_08
        lsr     a
        bcs     @step_08
        lsr     sfx_request
        bcs     @start_10
        lsr     a
        bcs     @step_10
        lsr     sfx_request
        bcs     @start_20
        lsr     a
        bcs     @step_20
        lsr     sfx_request
        bcs     @start_40
        lsr     a
        bcs     @step_40
        rts

@start_10:
        jmp     Sfx10Start

@step_10:
        jmp     Sfx10Step

@start_20:
        jmp     Sfx20Start

@step_20:
        jmp     Sfx20Step

@start_40:
        jmp     Sfx40Start

@step_40:
        jmp     Sfx40Step

@start_04:
        jmp     Sfx04Start

@step_04:
        jmp     Sfx04Step

@start_08:
        jmp     Sfx08Start

@step_08:
        jmp     Sfx08Step

@start_02:
        jmp     Sfx02Start

@step_02:
        jmp     Sfx02Step

; jmp $9840 / jmp $9857: an eighth effect that no request bit reaches
UnusedSfxJumps:
        .byte   $4C,$40,$98,$4C,$57,$98
; sfx_request bit 0: 2-frame effect on pulse 2 and the triangle (falls into Sfx01Step)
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
; Each frame of effect $01: plays note $6E on the triangle and pulse 2; SfxDone when sfx_timer runs out
Sfx01Step:
        lda     #$6E
        jsr     PlayNoteTri
        lda     #$6E
        jsr     PlayNoteSq2
        dec     sfx_timer
        bne     @done
        jsr     SfxDone
        lda     #$00
        sta     sfx_current
@done:  rts

; sfx_request bit 1: 24-frame effect on pulse 2 and the triangle (falls into Sfx02Step)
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
; Each frame of effect $02: triangle low period from Sfx02Pitches by sfx_timer; a 0 entry also zeroes pulse 2's low period; SfxDone at the end
Sfx02Step:
        ldy     sfx_timer
        lda     Sfx02Pitches,y
        sta     TRI_LO
        beq     @gap
        lda     #$7C
        ldx     #$09
        bne     @write_regs
@gap:   ldx     #$08
@write_regs:
        sta     SQ2_LO
        stx     SQ2_HI
        stx     TRI_HI
        dec     sfx_timer
        bne     @done
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
@done:  rts

; Triangle low periods for effect $02 ($D4 = tone, 0 = gap), read with Y = sfx_timer, 24 down to 1
Sfx02Pitches:
        .byte   $D4,$D4,$D4,$D4,$D4,$D4,$D4,$D4
        .byte   $D4,$D4,$D4,$D4,$00,$00,$00,$00
        .byte   $00,$00,$D4,$D4,$D4,$D4,$D4,$D4
; sfx_request bit 4: 63-frame effect on pulse 2 and the triangle (falls into Sfx10Step)
Sfx10Start:
        jsr     SilenceForSfx
        sty     sfx_current
        lda     #$7E
        sta     sfx_timer
        lda     #$82
        sta     SQ2_VOL
        lda     #$7F
        sta     SQ2_SWEEP
; Each frame of effect $10: pulse 2 and triangle low periods = low nibble of sfx_timer x 16 (inverted when timer bit 4 is clear); timer drops by 2
Sfx10Step:
        lda     #$01
        sta     TRI_LINEAR
        lda     sfx_timer
        asl     a
        asl     a
        asl     a
        asl     a
        bcs     @no_invert
        eor     #$F0
@no_invert:
        sta     TRI_LO
        sta     SQ2_LO
        lda     #$0A
        sta     TRI_HI
        lda     #$09
        sta     SQ2_HI
        dec     sfx_timer
        dec     sfx_timer
        bne     @done
        lda     #$00
        sta     sfx_current
        jsr     SfxDone
@done:  rts

; sfx_request bit 2: 3-frame effect on pulse 2 and the triangle (falls into Sfx04Step)
Sfx04Start:
        sty     sfx_current
        lda     #$03
        sta     sfx_timer
        jsr     SilenceForSfx
        lda     #$01
        sta     TRI_LINEAR
        lda     #$83
        sta     SQ2_VOL
; Each frame of effect $04: triangle note from Sfx04TriNotes and pulse 2 note from Sfx04Notes, both by sfx_timer (3 down to 1)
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

; Pulse 2 notes for effect $04, read with Y = sfx_timer 1-3
Sfx04Notes:
        .byte   $30,$32,$30,$2E
; Unused: 89 bytes of $FF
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
; Unused: 15 bytes of $FF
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
; The note streams of every pattern, one per channel; PatternHeaders point into it (format in docs/bank00.md)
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
; Unused: 82 bytes of $FF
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
@row_loop:
        ldx     banner_number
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
        bpl     @row_loop
        rts

; Called by DrawBanner: nametable offset of row tmp0+1 in tmp4 (from the scroll, wrapping), and the row length split at the right edge in tmp6/tmp6+1
BannerPosition:
        lda     scroll_y
        lsr     a
        clc
        adc     #$01
        adc     tmp0+1
        cmp     #$1E
        bcc     @row_ok
        sbc     #$1E
@row_ok:sta     tmp4
        lda     scroll_x
        lsr     a
        clc
        adc     tmp2
        cmp     #$20
        bcc     @col_ok
        sbc     #$20
@col_ok:sta     tmp4+1
        lda     #$20
        sec
        sbc     tmp4+1
        cmp     tmp2+1
        bcs     @fits
        sta     tmp6
        lda     tmp2+1
        sec
        sbc     tmp6
        sta     tmp6+1
        bne     @calc_addr
@fits:  lda     tmp2+1
        sta     tmp6
        lda     #$00
        sta     tmp6+1
@calc_addr:
        lda     tmp4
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
@copy_loop:
        lda     (tmp2),y
        iny
        sta     ppu_queue,x
        inx
        dec     tmp6
        bne     @copy_loop
        lda     tmp6+1
        beq     @done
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
        jmp     @copy_loop

@done:  stx     ppu_queue_write
        rts

; Starting column of each title (added to scroll_x / 2), indexed by banner_number
BannerColumn:
        .byte   $10,$11,$11,$10,$0E,$0E,$0E,$0E
        .byte   $11,$0C,$0E,$10,$0E,$10,$10,$10
        .byte   $10,$10,$10,$10,$10,$10,$10,$10
        .byte   $10,$10,$10,$0F,$0F,$0F,$0F,$0E
        .byte   $11,$11,$0F,$10
; Width in tiles of each title, indexed by banner_number
BannerLength:
        .byte   $08,$04,$04,$07,$0A,$0B,$0B,$0B
        .byte   $05,$0E,$0A,$07,$0B,$07,$07,$07
        .byte   $07,$07,$07,$07,$07,$07,$07,$07
        .byte   $07,$07,$07,$08,$08,$08,$08,$0B
        .byte   $04,$05,$09,$07
; Low bytes of the pointers into BannerText, indexed by banner_number x 3 + row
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
; High bytes of the pointers into BannerText, indexed by banner_number x 3 + row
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
; Unused: 222 bytes of $FF to the end of the bank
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
