; ram.inc - names for RAM locations that are understood so far.
;
; Anything not listed here still appears as a plain address in the source.

.ifndef RAM_INC
RAM_INC = 1

; ---- Zero page -------------------------------------------------------------
tmp0               = $00        ; 2 bytes, general pointer/scratch
tmp2               = $02        ; 2 bytes
tmp4               = $04        ; 2 bytes
tmp6               = $06        ; 2 bytes
ppuctrl_shadow     = $0A        ; copied to PPUCTRL by the NMI handler
ppumask_shadow     = $0B        ; copied to PPUMASK by the NMI handler
oam_used           = $0C        ; next free byte in oam_buffer this frame
ppu_queue_read     = $0D        ; read index into ppu_queue
ppu_queue_write    = $0E        ; write index into ppu_queue
ram_queue_read     = $0F        ; read index into ram_queue
ram_queue_write    = $10        ; write index into ram_queue
nmi_busy           = $11        ; nonzero while the NMI handler is running
frame_done         = $12        ; set to $FF at the end of every NMI
bankswitch_lock    = $1A        ; nonzero while FarCall is changing banks
frame_counter      = $1B
rng_state          = $1D        ; 3 bytes, see NextRandom
current_thread     = $27        ; 0 = main thread, 1 = second thread
thread_sp          = $28        ; 2 bytes: saved stack pointer per thread
thread_bank_8000   = $2A        ; 2 bytes: saved $8000 bank per thread
thread_bank_A000   = $2C        ; 2 bytes: saved $A000 bank per thread
thread_wram_write  = $2E        ; 2 bytes: saved wram_write_enabled per thread
bank_8000          = $30        ; copy of the bank in MMC5_PRG_BANK_8000
bank_A000          = $31        ; copy of the bank in MMC5_PRG_BANK_A000
wram_write_enabled = $32        ; $FF = PRG RAM writable, $00 = protected
pad1_held          = $42        ; buttons held: A,B,Sel,Start,Up,Down,Left,Right = bits 7..0
pad1_pressed       = $43        ; buttons newly pressed this frame
pad1_repeat        = $44        ; like pad1_pressed, plus auto-repeat while held
pad1_repeat_timer  = $45
pad1_previous      = $47        ; pad1_held from the previous read
pad2_held          = $48
farcall_ptr        = $DC        ; 2 bytes, used by FarCallXY
sim_tmp            = $E6        ; 6 bytes, scratch for the simulation thread
banner_number      = $D8        ; title DrawBanner shows; also the message a check queues
music_request      = $F0        ; one bit per song; bit 7 stops the music
sfx_request        = $F1        ; one bit per effect in bank $00
sfx2_request       = $F2        ; one bit per effect in bank $0A
song_position      = $F3        ; index into SongOrder
sfx_current        = $F4        ; request bit of the bank $00 effect playing, 0 if none
sfx2_current       = $F5        ; request bit of the bank $0A effect playing, 0 if none
sound_tmp          = $F6        ; 2 bytes
sfx_timer          = $F8
sfx2_timer         = $F9
pattern_ptr        = $FA        ; 2 bytes, pointer to the current pattern's data
sound_flags        = $FC        ; bit 7 set: DMC samples off (SoundSuspend)

; ---- Other RAM ---------------------------------------------------------------
oam_buffer         = $0200      ; 256 bytes, sprite buffer sent with OAMDMA
ppu_queue          = $0300      ; 256 bytes, queued VRAM writes (see FlushPpuQueue)
ram_queue          = $0400      ; 256 bytes, queued memory writes (see FlushRamQueue)
boot_tag           = $0740      ; 4 bytes, holds "ISHI" after a boot
palette_buffer     = $07C0      ; 32 bytes, sent to the PPU by UploadPalettes

; ---- Simulation --------------------------------------------------------------
sim_handshake      = $0101      ; second thread sets $FF and waits for the main thread to clear it
scenario           = $059D      ; 0-6, when start_type is 2
start_type         = $05A1      ; 0 load, 1 new city, 2 scenario, 3 practice
city_class         = $05FF      ; 0-5
city_score         = $0600      ; 2 bytes, 0-1000
funds              = $0602      ; 3 bytes
sim_year           = $0605      ; 2 bytes, stops at 9999
sim_month          = $0607      ; 0-11
sim_pass           = $0608      ; counts passes of SimLoop
tax_rate           = $0609      ; percent
game_speed         = $060B      ; 3 = stopped
population         = $065D      ; 3 bytes
map_x              = $06A1      ; map cursor used by GetMapTile/SetMapTile (0-75)
map_y              = $06A2

; ---- PRG RAM (bank 4 at $6000) --------------------------------------------------
city_map           = $6000      ; 5776 bytes: 76 rows of 76 tiles
power_bitmap       = $7690      ; 722 bytes: one bit per tile, set if powered

.endif
