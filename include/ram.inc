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
frame_mod8         = $1C        ; Counts 0-7, one step per frame (bank $0F); mover N moves only on frames where it equals N
rng_state          = $1D        ; 3 bytes, see NextRandom
current_thread     = $27        ; 0 = main thread, 1 = second thread
thread_sp          = $28        ; 2 bytes: saved stack pointer per thread
thread_bank_8000   = $2A        ; 2 bytes: saved $8000 bank per thread
thread_bank_A000   = $2C        ; 2 bytes: saved $A000 bank per thread
thread_wram_write  = $2E        ; 2 bytes: saved wram_write_enabled per thread
bank_8000          = $30        ; copy of the bank in MMC5_PRG_BANK_8000
bank_A000          = $31        ; copy of the bank in MMC5_PRG_BANK_A000
wram_write_enabled = $32        ; $FF = PRG RAM writable, $00 = protected
disaster_request   = $33        ; One bit per disaster: 0 fire, 1 flood, 2 air crash, 3 tornado, 4 earthquake, 5 monster (toggled by a menu in bank $0C)
tool_cost          = $34        ; 2 bytes, Amount bank $07 takes from funds: the tool's cost, or size squared when bulldozing
funds_redraw       = $36        ; Nonzero: mode $0F redraws the funds readout
main_mode          = $38        ; Main-thread mode 0-23 on the city screen, set by ChooseMode, used to index ModeHandlers
top_panel_request  = $39        ; Nonzero: mode $00 draws the top panel
left_panel_request = $3A        ; Nonzero: mode $01 draws the left panel
panels_shown       = $3C        ; Bit 0: top panel drawn; bit 1: left panel drawn (both cleared while scrolling with B)
scroll_x           = $3D        ; Horizontal scroll in 4-pixel units (UpdateScroll writes it times 4 to PPUSCROLL); /2 gives the tile column
scroll_y           = $3E        ; Vertical scroll in 4-pixel units (times 4, minus $38, in UpdateScroll); /2 gives the tile row
display_mode       = $40        ; 0 normal city screen, 1 scrolling with B (panels hidden), 2 during a full-screen bank $09 screen. Bank $0F skips color cycling and changes the IRQ split when nonzero
pad1_held          = $42        ; buttons held: A,B,Sel,Start,Up,Down,Left,Right = bits 7..0
pad1_pressed       = $43        ; buttons newly pressed this frame
pad1_repeat        = $44        ; like pad1_pressed, plus auto-repeat while held
pad1_repeat_timer  = $45
pad1_previous      = $47        ; pad1_held from the previous read
pad2_held          = $48
sprite_attr        = $49        ; Attribute bits ORed into each piece by DrawMetaspriteFlip; bit 7 flips Y, bit 6 flips X
sprite_id          = $4A        ; Metasprite number for DrawMetaspriteFlip/DrawMetaspriteClip
sprite_x           = $4B        ; Metasprite X position
sprite_y           = $4C        ; Metasprite Y position (the draw routines decrement it)
view_x             = $51        ; Leftmost map tile column shown (bank $0C clamps it to 0-$35)
view_y             = $52        ; Top map tile row shown (clamped to 0-$37)
redraw_rect        = $53        ; 5 bytes, Nonzero flag (RedrawMapRectRow runs while set), then the map rectangle to redraw: left, right, top, bottom (inclusive)
tile_x             = $5A        ; Map column for GetCellGfx
tile_y             = $5B        ; Map row for GetCellGfx
redraw_rect_next   = $5D        ; 5 bytes, Same layout; swapped into redraw_rect by SwapRedrawRect
tile_chr           = $6C        ; Tile number GetCellGfx returns
tile_exram         = $6D        ; ExRAM byte GetCellGfx returns
tile_ptr           = $6E        ; 2 bytes, Pointer into city_map for the cell GetCellGfx last read
saved_bank_A000    = $84        ; bank_A000 kept by MapBank02 for RestoreBankA000
window_opening     = $85        ; Nonzero while OpenWindow is drawing
window_closing     = $86        ; Nonzero while CloseWindow is drawing
window_save_request = $87        ; Nonzero: the NMI/IRQ save the nametable/ExRAM line about to be covered and advance window_line
menu_number        = $88        ; Top-panel icon picked with A (0-6), set by bank $0D $A3FB
window_slot        = $89        ; Which of two window slots (0/1) OpenWindow/CloseWindow use; indexes the per-slot bytes below
window_type        = $8A        ; 2 bytes, Window shape number, per slot
window_line        = $8C        ; Line being drawn or restored
window_by_columns  = $8D        ; 2 bytes, Per slot: 0 = drawn row by row, nonzero = column by column
window_width       = $8F        ; 2 bytes, Per slot, in tiles
window_height      = $91        ; 2 bytes, Per slot, in tiles
window_x           = $93        ; 2 bytes, Per slot, left column in tiles
window_y           = $95        ; 2 bytes, Per slot, top row in tiles
window_line_length = $97        ; 2 bytes, Per slot, bytes in each line
window_line_addr   = $99        ; 2 bytes, Nametable address of the current window line
menu_cursor_x      = $A1        ; Menu hand cursor X in pixels
menu_cursor_y      = $A2        ; Menu hand cursor Y in pixels
window_dragging    = $A9        ; $FF while a menu window is being moved
toolbar_recolor    = $AC        ; Nonzero: RecolorToolbar recolors the tool icons
tool_states        = $AD        ; 4 bytes, Two bits per tool from UpdateToolStates; $AC is set to $FF when they change
tool               = $B7        ; Tool 0-13 in use (also picks the cursor sprite in bank $05)
tool_under_cursor  = $B8        ; Toolbar icon under the cursor (0-13), set by bank $0D $A3FB
cursor_on_map      = $B9        ; Nonzero while the cursor is on the map rather than on the panels; mode $15 toggles it
cursor_x           = $BA        ; Cursor sprite position (also $BB = cursor_y)
cursor_y           = $BB
cursor_tile_x      = $BC        ; Cursor tile column within the view
cursor_tile_y      = $BD        ; Cursor tile row within the view
tool_size          = $C0        ; Footprint of the selected tool in tiles, from bank $0D's $A351 table (3 or 4 for tool 12)
cursor_map_ptr     = $C1        ; 2 bytes, city_map address under the cursor
tool_tiles_ptr     = $C3        ; 2 bytes, Tile list for the current tool
footprint_ptr      = $C5        ; 2 bytes, Map offset list for the current footprint, ending $80
cursor_tile        = $C7        ; Map tile under the cursor
tool0B_variant     = $C8        ; 0/1, chosen in ChooseTool0BVariant
tool0C_variant     = $C9        ; 0/1, chosen in ChooseTool0CVariant
place_tile         = $CA        ; Single tile to place at the cursor; $FF = use the tool's tile list
structure_size     = $CC        ; Size 1-4 of the structure under the cursor
neighbour_mask     = $D5        ; 4 bits: up, down, left, right neighbours that join the tile
tool_label_request = $D6        ; Nonzero: mode $09 redraws the tool label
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
menu_request       = $0102        ; Nonzero: mode $0B runs menu menu_number
sim_busy           = $0103        ; 2 bytes, One bit per map or total the second thread is rebuilding (BeginMapUpdate/EndMapUpdate)
main_thread_busy   = $0106        ; OR of every main-thread request, computed by FinishModeStep; nonzero makes the NMI run the main thread
sim_updated        = $0108        ; 2 bytes, Bits of maps that EndMapUpdate finished; the main thread clears them
map_draw_row       = $010D        ; Map cell row being drawn on the menu map (0-18)
map_draw_col       = $010E        ; Map cell column being drawn (0-18)
menu_item          = $0113        ; Item picked on menu screen 0; $0114 holds the previous one
menu_item_prev     = $0114        ; menu_item before the last change; HighlightMenuItem puts it back to normal, cancelling an option window restores it
menu_flags         = $0116        ; Menu screens: $40 leave, $10 redraw the screen, $20 freeze the cursor, $08 hide it
menu_screen        = $0117        ; Menu screen 0-7 when set; InitMenuScreen doubles it into the Bank09StateTable index
map_number         = $012B        ; 2 bytes, Terrain number chosen in the bank $09 menu (0-999); GenerateMap seeds rng_state from it
hold_count         = $0132        ; Frames of A repeat while held (0-$3F); picks the budget step size
map_frame_y        = $0138        ; Y in pixels of the frame sprites on the screen-0 map ($3C-$AA); view_y = ($0138 - $3C) / 2
map_frame_x        = $0139        ; X in pixels of the frame sprites ($45-$AB); view_x = ($0139 - $45) / 2
movers_active      = $013E        ; One bit per mover 0-5; UpdateMovers runs the handler for each bit set
frame_mod16        = $013F        ; Counts 0-15, one step per frame (bank $0F)
map_select_item    = $0140        ; Map-number screen cursor: 0 NEXT, 1 accept, 2 up arrows, 3 down arrows
map_select_digit   = $0141        ; Digit under the map-number cursor: 0 ones, 1 tens, 2 hundreds
menu_state         = $0142        ; Title-screen state (0-3, $80 done); bank $09 and $01 also use it
mover_index        = $0143        ; Mover being updated (0-5)
mover5_step        = $0145        ; Step 0-26 of mover 5's frame cycle (Mover5Frames)
tile64_pos         = $0148        ; 2 bytes, Map X,Y of the last tile $64 (a 4x4 block) the map scan found (bank $0B); movers 0 and 1 start near it. Tentative: the airport
mover_fine         = $014F        ; 12 bytes, Pixel offset 0-7 within the tile, X and Y, of each mover
digit_roll_flags   = $015E        ; Bits 0-2: map-number digits to roll (and SetDigitArrowTile's sprite); bit 7: direction
oam_buffer         = $0200      ; 256 bytes, sprite buffer sent with OAMDMA
ppu_queue          = $0300      ; 256 bytes, queued VRAM writes (see FlushPpuQueue)
ram_queue          = $0400      ; 256 bytes, queued memory writes (see FlushRamQueue)
demand_meter_request = $0501        ; Nonzero: mode $0C redraws the demand meter
yes_no_choice      = $0505        ; Cursor in RunYesNoPrompt: 0 = first choice (Yes), 1 = second
mover_x            = $0506        ; Working copy of the current mover's tile X (LoadMoverPos/SaveMoverPos)
mover_y            = $0507        ; Working copy of the current mover's tile Y
mover_target_x     = $0508        ; Working copy of the current mover's target tile X
mover_target_y     = $0509        ; Working copy of the current mover's target tile Y
palette_upload_request = $050A        ; Nonzero: Nmi uploads palette_buffer and clears it
sprite_palette     = $050B        ; Sprite palette number FadeIn loads
bg_palette         = $050C        ; Background palette number FadeIn loads
cursor_map_x       = $050F        ; Map tile under the cursor
cursor_map_y       = $0510
date_redraw        = $0513        ; Nonzero: mode $0D redraws the date readout
menu_cursor_blink  = $0514        ; Counts 0-31 for the menu cursor blink; $FF while a direction is held
banner_request     = $0515        ; Nonzero: mode $13 shows banner banner_number
banner_sprite_count = $0522        ; Sprite count for RunBannerSpriteScripts, counted down as each is run
banner_side_mode   = $0523        ; DrawBannerSideSprites mode: $FA none, $FC no left column, $FD no right column; set from bank $04 per banner and by sprite scripts
second_counter     = $0524        ; Counted up once per second by Nmi; ShowBannerScreen ends a page after 30
frames_in_second   = $0525        ; Nmi counts it 0-59 and then bumps second_counter
chosen_slot        = $0527        ; Slot 0-3 picked in ChoosePresentLoop
picture_anim_state = $0528        ; AnimatePictureSprites: 0 start, 1 running, 2 picture to clear, 3 cleared, $FF done
anim_group         = $0533        ; 0 none, 1 building (bank $0C), 2 road, 4 tiles $BE-$CD, 8 tiles $B3/$E6 (set by ClassifyAnimatedTile)
anim_index         = $0534        ; Index within anim_group
anim_frame         = $0535        ; Counts up each step of bank $0C mode $0E; low bits pick animation frames
banner_pad_combo   = $0537        ; Bits set by CheckBannerPadCombo; 3 also makes the ticker show the "I AM GOD" message
ticker_active      = $0539        ; Nonzero: Nmi runs the message ticker ($ACD6 in bank $03)
ticker_scroll_x    = $053A        ; Fine scroll of the ticker line, +2 per frame; written to PPUSCROLL by the IRQ
ticker_message     = $053B        ; Number of the ticker message (AdvisorRequest in bank $0A stores it)
ticker_count       = $053C        ; Characters of the ticker message drawn so far; 0 = start
population_redraw  = $0540        ; Nonzero: mode $11 redraws the population readout
bottom_text_redraw = $0541        ; Nonzero: mode $16 far-calls Bank07Start
mover_pos          = $054C        ; 12 bytes, Tile X,Y of each mover 0-5
mover_target       = $0558        ; 12 bytes, Target tile X,Y of each mover 0-5
gen_x              = $0573        ; GenerateMap: X of the start point / loop cell
gen_y              = $0574        ; GenerateMap: Y of the start point / loop cell
gen_walk_x         = $0575        ; GenerateMap: X of the walking point (brush top-left)
gen_walk_y         = $0576        ; GenerateMap: Y of the walking point
gen_plot_x         = $0577        ; GenerateMap: X of the cell PlotGenTile writes
gen_plot_y         = $0578        ; GenerateMap: Y of the cell PlotGenTile writes
gen_dir            = $057E        ; GenerateMap: current walk direction (0-7)
gen_base_dir       = $057F        ; GenerateMap: direction a walk sometimes snaps back to
budget_cursor      = $0584        ; Budget row*2 + side (even = less, odd = more); $0A/$0B is the loan entry
budget_values      = $0585        ; 10 bytes, Five 16-bit values edited on the budget screen; the first is the tax rate
budget_percent     = $0591        ; 5 bytes, Funding percentage of budget rows 1-4 (bank $0F sets all five to 100)
budget_idle        = $0596        ; 2 bytes, Frames (mod 128) and 128-frame periods with no button held on the budget screen
graph_series       = $0598        ; 2 bytes, Graph series selected now and before; $FF = none
graph_range        = $059A        ; 0 = 10-year graphs, 1 = 100-year graphs
graph_column       = $059B        ; Bar being drawn (0-19)
front_end_state    = $059C        ; State 0-16 of the bank $01 front end (FrontEndStateLo/Hi)
scenario_result    = $059E        ; 1 won, 2 lost (set by bank $0A at the scenario's end)
scenario_timer     = $059F        ; Counts down to the scenario's disaster; set from ScenarioValue
save_exists        = $05A8        ; 1 once a city has been saved (copied from save RAM $9FEF by CheckSaveRam); the title screen and LoadCityWithPrompt check it
chr_bank_copy      = $05B0        ; 4 bytes, Copies of MMC5 CHR banks 0-3; Nmi rewrites the banks from these while $0583 is 0
name_strings       = $05B4        ; 55 bytes, Five 11-byte strings: length+1, then up to 10 characters. Tentative: the first is the city name (a scenario's name is copied there)
scenarios_won      = $05EB        ; One bit per scenario 0-7 (ScenarioWonBits); saved at $9FA6
bonus_unlocked     = $05EC        ; Set once all six first scenarios are won; shows scenarios 6 and 7. Saved at $9FA7
res_pop            = $05ED        ; 2 bytes, Residential population units from the last scan (population = (com + ind) x 8 + res, x 20)
com_pop            = $05EF        ; 2 bytes
ind_pop            = $05F1        ; 2 bytes
res_demand         = $05F3        ; Signed; Tentative names as in bank0A.md
com_demand         = $05F4
ind_demand         = $05F5
avg_land_value     = $05F8        ; 2 bytes, 8.8 average of the $8000 map. Tentative stat name
avg_crime          = $05FA        ; 2 bytes, 8.8 average of the $80B5 map. Tentative stat name
avg_pollution      = $05FC        ; 2 bytes, 8.8 average of the $816A map. Tentative stat name
difficulty         = $05FE        ; 0-2, chosen on the front end's difficulty screen
option_flags       = $060A        ; Bits toggled by a menu (bank $0C $9304): bit 3 music on, bit 4 free building (bank $07 $8461), bit 0 read by bank $07
slot_due_year      = $0610        ; 2 bytes, sim_year + 5 when a type $0F slot building is placed; bank $0A $AF30 acts once sim_year reaches it
building_slots     = $0616        ; 4 bytes, Types (1-15, 0 = empty) of buildings waiting to be placed with tool $0D; bank $03 fills the first free one
event_log          = $061A        ; 21 bytes, 7 entries of (event, year word), added by LogEvent (bank $0A), listed on screen 5
loan_flags         = $062F        ; Bit 6: loan being repaid; bit 7: loan offered on the budget screen (Tentative)
tax_rate_total     = $0630        ; 2 bytes, tax_rate added every pass; YearlyBudget reads and clears it
loan_payments_left = $0632        ; Set to 21 by a loan; bank $0A takes 500 from funds and counts it down
event_pending      = $0634        ; Set with event_x/event_y when a disaster hits; bank $0C reads it
event_x            = $0636        ; Map X of the latest event; bank $0C centres the view on it
event_y            = $0637        ; Map Y of the latest event
air_crash_request  = $0638        ; Nonzero: bank $05 queues an air crash
budget_due         = $0639        ; Bank $0A sets it when the year's budget is due and waits until it is clear; the screen-0 map then switches to screen 2 (budget)
budget_income      = $063A        ; 3 bytes, Income for the year; bank $0A adds it to funds once budget_due is clear
budget_total       = $0647        ; 3 bytes, Sum of the values of budget rows 1-4
budget_outgoings   = $064A        ; 3 bytes, budget_total, plus 500 while a loan is repaid (loan_flags bit 6)
budget_available   = $064D        ; 3 bytes, budget_income + funds
traffic_level      = $0656        ; 2 bytes, From MeasureTraffic
road_funding       = $0658        ; Under 30, roads and rails decay
police_funding     = $0659        ; Strength a police station adds to its coverage map. Tentative
fire_funding       = $065A        ; Strength a fire station adds to its coverage map. Tentative
quake_timer        = $0674        ; Set by DisasterEarthquake; bank $0F counts it down
res_zones          = $0677        ; 2 bytes, Zone counts from the scan; $0675 holds their sum
com_zones          = $0679        ; 2 bytes
ind_zones          = $067B        ; 2 bytes
police_count       = $0683        ; Tiles $50. Tentative
fire_station_count = $0684        ; Tiles $51. Tentative
stadium_count      = $0685        ; Tiles $63. Tentative
coal_plant_count   = $0686        ; Tiles $60
nuclear_plant_count = $0687        ; Tiles $61 (the meltdown looks for this tile)
seaport_count      = $0688        ; Tiles $62. Tentative
airport_count      = $0689        ; Tiles $64
road_count         = $068A        ; 2 bytes
rail_count         = $068C        ; 2 bytes
power_line_count   = $068E        ; 2 bytes, Tiles $90 and up that conduct power
tile_anim_pending  = $06A0        ; Nonzero while explosion tiles $E7-$EA remain (AdvanceTileAnimation loops on it)
sim_cursor_tile    = $06A3        ; Tile at the cursor, after SnapToBuildingCorner
cursor_snapped     = $06A4        ; 1 if SnapToBuildingCorner moved the cursor to a building corner
zone_powered       = $06A5
powered_zones      = $06A6        ; 2 bytes
zone_level         = $06B1        ; Value from ResZonePop/ComZonePop/IndZonePop for the zone being updated
saved_cursor_y     = $06B9        ; 3 bytes, SaveCursor slots
saved_cursor_x     = $06BC        ; 3 bytes
city_centre_x      = $06BF        ; Mean position of the zones, from UpdateDensityMap
city_centre_y      = $06C0
block_x            = $06C1        ; 4x4 block being processed (0-18)
block_y            = $06C2
land_class         = $06C3        ; 0-3, from GetLandClass; picks the building style
map_select         = $06C4        ; Which map ReadMap19Selected, ReadMap10 and their writers use
flood_timer        = $06C9        ; Passes left for flood water to spread
shared_tmp_a       = $06CC        ; Scratch shared by unrelated code: the front end's blinking-cursor X; the simulation's zone type and trip state
shared_tmp_b       = $06CE        ; Scratch shared by unrelated code: the front end's blinking-cursor Y; simulation scratch
menu_cursor_timer  = $06D0        ; Frames left until the cursor blinks again
menu_cursor_shown  = $06D1        ; Nonzero: cursor drawn; $FF after a button press (stops blinking)
menu_col           = $06D2        ; Cursor column on the scenario and keyboard screens
menu_row           = $06D3        ; Cursor row on the scenario and keyboard screens
text_ptr           = $06D6        ; 2 bytes, Next byte of the text TypeOneChar is typing; high byte $FF when done
text_word_pos      = $06D8        ; Offset in TextWords while a word is being typed; $FF when none
text_col           = $06D9        ; Column of the next typed character
text_row           = $06DA        ; Row of the next typed character
tile_buffer        = $0700        ; 32 bytes, Screen tiles waiting to be queued: a status field (funds, date, population) or one map row or column
row_exram          = $0720        ; 32 bytes, Scratch line of ExRAM bytes matching tile_buffer
boot_tag           = $0740      ; 4 bytes, holds "ISHI" after a boot
window_positions   = $0744        ; 12 bytes, Saved tile position (x, y) of menu windows 0-5; dragging a window updates it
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
window_save_tiles  = $7C40        ; Work RAM: background under window slot 0 (slot 1 at $7D40), 16 bytes a line
window_save_exram  = $7E20        ; Work RAM: ExRAM under window slot 0 (slot 1 at $7F20), 16 bytes a line

.endif
