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
reset_cleared_09   = $09        ; Cleared by Reset and never read
ppuctrl_shadow     = $0A        ; copied to PPUCTRL by the NMI handler
ppumask_shadow     = $0B        ; copied to PPUMASK by the NMI handler
oam_used           = $0C        ; next free byte in oam_buffer this frame
ppu_queue_read     = $0D        ; read index into ppu_queue
ppu_queue_write    = $0E        ; write index into ppu_queue
ram_queue_read     = $0F        ; read index into ram_queue
ram_queue_write    = $10        ; write index into ram_queue
nmi_busy           = $11        ; nonzero while the NMI handler is running
frame_done         = $12        ; set to $FF at the end of every NMI
wait_flag          = $13        ; Only WaitForFlag13 (spins until nonzero, then clears it via StoreFlag13) touches it, and nothing calls either routine
irq_state          = $14        ; Which split the next MMC5 scanline IRQ does: 0 ticker scroll (line 30), 1 restore map scroll (line 38), 2 bottom split (line 222); set by SetupScanlineIrq and by each IRQ
nmi_ptr            = $15        ; 2 bytes, NMI-time pointer: city_map cell under a mover (MapPtrAtMover), mover/cursor metasprite data, FlushRamQueue destination; $15 alone is scratch in UpdateScroll, ReadControllers, FlushPpuQueue, StepMover5, RandomBelow72
nmi_tmp            = $17        ; 3 bytes, NMI-time scratch: FlushRamQueue entry count/byte count/step flag; DrawMoverMetasprite OAM index; NextMover4Frame table offset; $18 = reverse direction for movers 2/3, $18/$19 a block-corner pointer in Mover3CanEnter
bankswitch_lock    = $1A        ; nonzero while FarCall is changing banks
frame_counter      = $1B
frame_mod8         = $1C        ; Counts 0-7, one step per frame (bank $0F); mover N moves only on frames where it equals N
rng_state          = $1D        ; 3 bytes, see NextRandom
split_mode_copy    = $20        ; Reset writes it with MMC5_SPLIT_MODE (0); nothing reads it
split_scroll_copy  = $21        ; Reset writes it with MMC5_SPLIT_SCROLL/MMC5_SPLIT_BANK (0); nothing reads it
exram_mode_copy    = $22        ; Reset writes it with MMC5_EXRAM_MODE (2, then 1); nothing reads it, and later ExRAM mode writes do not update it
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
display_busy       = $37        ; FinishModeStep stores the OR of the queue state and the redraw requests (before $5C and the handshake are added); the variant/present choosers set $FF. Nothing reads it
main_mode          = $38        ; Main-thread mode 0-23 on the city screen, set by ChooseMode, used to index ModeHandlers
top_panel_request  = $39        ; Nonzero: mode $00 draws the top panel
left_panel_request = $3A        ; Nonzero: mode $01 draws the left panel
spare_request      = $3B        ; ORed into main_thread_busy by FinishModeStep, but nothing writes it, so it is always 0 (an unused request flag)
panels_shown       = $3C        ; Bit 0: top panel drawn; bit 1: left panel drawn (both cleared while scrolling with B)
scroll_x           = $3D        ; Horizontal scroll in 4-pixel units (UpdateScroll writes it times 4 to PPUSCROLL); /2 gives the tile column
scroll_y           = $3E        ; Vertical scroll in 4-pixel units (times 4, minus $38, in UpdateScroll); /2 gives the tile row
display_mode       = $40        ; 0 normal city screen, 1 scrolling with B (panels hidden), 2 during a full-screen bank $09 screen. Bank $0F skips color cycling and changes the IRQ split when nonzero
joypad_bit         = $41        ; ReadJoypad: the last JOY1/JOY2 read, ORed with itself shifted right so bit 0 or bit 1 counts as pressed
pad1_held          = $42        ; buttons held: A,B,Sel,Start,Up,Down,Left,Right = bits 7..0
pad1_pressed       = $43        ; buttons newly pressed this frame
pad1_repeat        = $44        ; like pad1_pressed, plus auto-repeat while held
pad1_repeat_timer  = $45
frame_move_delay   = $46        ; MoveMapFrame: frames until the next auto-repeat step of the map frame (4 on a new D-pad press, counted down while held)
pad1_previous      = $47        ; pad1_held from the previous read
pad2_held          = $48
sprite_attr        = $49        ; Attribute bits ORed into each piece by DrawMetaspriteFlip; bit 7 flips Y, bit 6 flips X
sprite_id          = $4A        ; Metasprite number for DrawMetaspriteFlip/DrawMetaspriteClip
sprite_x           = $4B        ; Metasprite X position
sprite_y           = $4C        ; Metasprite Y position (the draw routines decrement it)
sprite_edge_flags  = $4D        ; Bits set only by UnusedMoverCode (1 left, 2 top, 4 bottom edge); DrawMoverMetasprite only clears it
cursor_sprite_id   = $4E        ; Metasprite number (bank $0F set) UpdateCursorSprite picks: 0 plain hand, else CursorMetasprites by tool
cursor_sprite_x    = $4F        ; X of the cursor metasprite (cursor_x, snapped to 8 pixels on the map)
cursor_sprite_y    = $50        ; Y of the cursor metasprite (cursor_y, snapped to 8 pixels on the map); DrawCursorMetasprite decrements it
view_x             = $51        ; Leftmost map tile column shown (bank $0C clamps it to 0-$35)
view_y             = $52        ; Top map tile row shown (clamped to 0-$37)
redraw_rect        = $53        ; 5 bytes, Nonzero flag (RedrawMapRectRow runs while set), then the map rectangle to redraw: left, right, top, bottom (inclusive)
rect_screen_x      = $58        ; ClipMapRect: nametable column of redraw_rect's left edge, relative to the scroll (view column + 7 for the left panel)
rect_screen_y      = $59        ; ClipMapRect: row of the rectangle's current row within the view; NextMapRectRow steps it
tile_x             = $5A        ; Map column for GetCellGfx
tile_y             = $5B        ; Map row for GetCellGfx
tool_redraw_pending = $5C        ; $FF while the tool's area (QueueRedrawAroundSize) has been swapped in front of the waiting redraw_rect; ChooseMode then picks mode $04 first and ModeUseTool waits. Cleared by SwapRedrawRectAndClear
redraw_rect_next   = $5D        ; 5 bytes, Same layout; swapped into redraw_rect by SwapRedrawRect
rect_ppu_write     = $62        ; RedrawMapRectRow's working copy of ppu_queue_write, stored back when the row is queued
rect_ram_write     = $63        ; RedrawMapRectRow's working copy of ram_queue_write
rect_rows          = $64        ; Rows of redraw_rect to queue this call (ClipMapRect caps it at 1); NextMapRectRow counts it down
rect_more_rows     = $65        ; $FF if redraw_rect has rows left after this call; when 0 FinishMapRect swaps in the waiting rectangle
rect_nt_addr       = $66        ; 2 bytes, Nametable address of the rectangle's current row (MapRectRowAddress)
rect_exram_addr    = $68        ; 2 bytes, ExRAM address ($5Cxx-$5Fxx) of the same row
rect_run           = $6A        ; Cells left in the current queue run before the nametable's right edge
rect_run_rest      = $6B        ; Cells continued from the left edge after the wrap (0 if none)
tile_chr           = $6C        ; Tile number GetCellGfx returns
tile_exram         = $6D        ; ExRAM byte GetCellGfx returns
tile_ptr           = $6E        ; 2 bytes, Pointer into city_map for the cell GetCellGfx last read
scroll_step_dir    = $70        ; ModeScrollMap: D-pad bits (pad1_held & $0F) of the half-tile scroll step in progress, 0 once it finishes. Bank $03's banner scripts reuse $70/$71 as per-sprite state (0 start, 1 running, $FF done)
stripe_is_column   = $71        ; QueueMapStripe: 0 = queue a map row, nonzero = a column (QueueMapColumn)
stripe_view_offset = $72        ; QueueMapStripe: offset from view_y (row) or view_x (column) of the map line to queue ($F8 = 8 before, $15/$19 past the far edge). Bank $03 reuses $72/$73 as per-sprite banner X
stripe_screen_offset = $73        ; QueueMapStripe: nametable row (or column) offset from the scroll position where the stripe goes
stripe_nt_col      = $74        ; Nametable column for CalcNametableAddr ($75 is the row), set by QueueMapStripe/QueueMapColumn. Bank $03 reuses $74/$75 as per-sprite banner Y
stripe_row         = $75        ; QueueMapStripe/QueueMapColumn: nametable row (0-29) for CalcNametableAddr; $74 is the column
stripe_start       = $76        ; QueueMapStripe/QueueMapColumn: tile_buffer/row_exram index the copy starts at (wraps at 32 or 30). Bank $03 RunBannerSpriteScripts also uses $76/$77 as per-sprite frame timers
stripe_vram_addr   = $77        ; 2 bytes, Nametable address from CalcNametableAddr ($2000 + row*32 + column), low byte first; QueueMapStripe/QueueMapColumn queue it (+$3C00 for ExRAM). Bank $03 uses $78/$79 as per-sprite frame script offsets
stripe_fill_count  = $79        ; FillRowTileBuffer/FillColumnTileBuffer: tiles left to convert (32 or 30)
panel_addr         = $7A        ; 2 bytes, Nametable address of the panel, tool label or window being queued (TopPanelAddress, LeftPanelAddress, ToolLabelAddress). Bank $03's banner scripts reuse $7A/$7B as per-sprite move timers
panel_rows         = $7C        ; Rows of the panel before the nametable's bottom edge. Bank $03 reuses $7C/$7D as per-sprite move script positions
panel_rows_rest    = $7D        ; Rows continued from the nametable top after the wrap (0 if none)
panel_cols         = $7E        ; Columns (or label tiles) before the nametable's right edge; also counted down while queuing. Bank $03 reuses $7E/$7F as per-sprite frame-loop counts
panel_cols_rest    = $7F        ; Columns continued from the left edge after the wrap (0 if none)
left_ppu_write     = $80        ; QueueMapOverLeftPanel's working copy of ppu_queue_write. Bank $03 reuses $80/$81 as per-sprite move-loop counts
left_ram_write     = $81        ; QueueMapOverLeftPanel's working copy of ram_queue_write
left_col_run       = $82        ; QueueMapColumnOverLeftPanel: cells left before the nametable's bottom edge (copied from $7C). Bank $03 reuses it for the back-jump distance of a banner script $FE/$FF code
left_col_rest      = $83        ; QueueMapColumnOverLeftPanel: cells continued from the nametable top after the wrap (from $7D, 0 if none). Bank $03 reuses it to save the script position at a $FF loop code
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
window_exram_ptr   = $9B        ; 2 bytes, CopyExramToWram: ExRAM address ($5C00 + line offset) being saved under a window
window_line_run    = $9D        ; Tiles of the window line (window_line_addr) before the nametable edge; also read by CopyNametableToWram/CopyExramToWram in bank $0F
window_line_rest   = $9E        ; Tiles of the window line after the wrap (0 if none)
window_save_count  = $9F        ; CopyNametableToWram/CopyExramToWram: bytes left to save before the line wraps (copied from $9D)
window_save_wrap_count = $A0        ; Bytes still to save after the wrap (copied from $9E); 0 once taken
menu_cursor_x      = $A1        ; Menu hand cursor X in pixels
menu_cursor_y      = $A2        ; Menu hand cursor Y in pixels
menu3_cursor_x     = $A3        ; Menu cursor X kept for menu 3, so it reopens where it was left (0 = not yet used: start at the corner)
menu3_cursor_y     = $A4        ; Menu cursor Y kept for menu 3
menu_cursor_min_x  = $A5        ; Window left edge in pixels (SetMenuCursorBounds): cursor minimum X; DropWindow compares the drop point with it
menu_cursor_min_y  = $A6        ; Window top edge in pixels: cursor minimum Y
menu_cursor_max_x  = $A7        ; Window right edge in pixels ($FF if it overflows): cursor stays below it
menu_cursor_max_y  = $A8        ; Window bottom edge in pixels
window_dragging    = $A9        ; $FF while a menu window is being moved
mark_base_x        = $AA        ; DrawMenuMarks: window X in pixels, added to the mark tables' offsets
mark_base_y        = $AB        ; DrawMenuMarks: window Y in pixels
toolbar_recolor    = $AC        ; Nonzero: RecolorToolbar recolors the tool icons
tool_states        = $AD        ; 4 bytes, Two bits per tool from UpdateToolStates; $AC is set to $FF when they change
toolbar_selected   = $B1        ; Copy of tool, stored with it by ModeSelectIcon (its only writer); UpdateToolStates marks this tool's icon as the selected one
icon_exram_ptr     = $B2        ; 2 bytes, Pointer to the ExRAM colour set (bank $0D $B698/$B6D0/$B708) a tool icon is recoloured from
icon_exram_addr    = $B4        ; 2 bytes, ExRAM address of the tool icon's top-left tile (ToolIconExramAddress)
icon_wrap_flags    = $B6        ; Bit 0: the icon's second row wraps to the nametable top; bit 1: the icon is split at the right edge
tool               = $B7        ; Tool 0-13 in use (also picks the cursor sprite in bank $05)
tool_under_cursor  = $B8        ; Toolbar icon under the cursor (0-13), set by bank $0D $A3FB
cursor_on_map      = $B9        ; Nonzero while the cursor is on the map rather than on the panels; mode $15 toggles it
cursor_x           = $BA        ; Cursor sprite position (also $BB = cursor_y)
cursor_y           = $BB
cursor_tile_x      = $BC        ; Cursor tile column within the view
cursor_tile_y      = $BD        ; Cursor tile row within the view
color_cycle_index  = $BE        ; 0-39 index into ColorCycleTable; Nmi writes that color to palette entry $3F11 when display_mode is 0, NmiTail steps it every frame
tool_size          = $C0        ; Footprint of the selected tool in tiles, from bank $0D's $A351 table (3 or 4 for tool 12)
cursor_map_ptr     = $C1        ; 2 bytes, city_map address under the cursor
tool_tiles_ptr     = $C3        ; 2 bytes, Tile list for the current tool
footprint_ptr      = $C5        ; 2 bytes, Map offset list for the current footprint, ending $80
cursor_tile        = $C7        ; Map tile under the cursor
tool0B_variant     = $C8        ; 0/1, chosen in ChooseTool0BVariant
tool0C_variant     = $C9        ; 0/1, chosen in ChooseTool0CVariant
place_tile         = $CA        ; Single tile to place at the cursor; $FF = use the tool's tile list
structure_tile     = $CB        ; FindStructureAtCursor: origin tile of the structure under the cursor; ChooseClearTile replaces it with the tile to clear with ($90, $BD or $E7), which BulldozeAtCursor fills in
structure_size     = $CC        ; Size 1-4 of the structure under the cursor
bulldoze_refusal   = $CD        ; Set when ChooseClearTile refuses: 0 = not allowed (UseToolZero in bank $0C plays sfx bit 1), $FF = already clear (no sound)
structure_part_x   = $CE        ; Column of the cursor's tile within its structure (PartOffsetX); 0 for a tool footprint. QueueRedrawAroundSize subtracts it
structure_part_y   = $CF        ; Row of the cursor's tile within its structure (PartOffsetY); 0 for a tool footprint
border_list_ptr    = $D0        ; 2 bytes, ReconnectBorder: pointer to the (dx,dy) border offset list for the size (BorderListLo/Hi), ending $80
reconnect_tile_ptr = $D2        ; 2 bytes, city_map address of the border tile being reconnected (GetBorderTilePtr); ReconnectLineTile and ReadTileAbove/Left/Right/Below read through it
border_list_index  = $D4        ; ReconnectBorder: offset in the border list, kept across ReconnectLineTile
neighbour_mask     = $D5        ; 4 bits: up, down, left, right neighbours that join the tile
tool_label_request = $D6        ; Nonzero: mode $09 redraws the tool label
tool_label_offset  = $D7        ; Label number x 12: offset of the tool label's tiles in bank $02's $A6CF/$A79B tables
prev_banner_number = $D9        ; banner_number copied at the start of CheckMessages (when no banner is pending); RequestBannerIfNew does not request the same banner again
name_text_ptr      = $DA        ; 2 bytes, Points at the characters of a name_strings entry (SelectNameString, SetNameTextPtr); read by InsertNameString and QueueNameRow
farcall_ptr        = $DC        ; 2 bytes, used by FarCallXY
nibble_value       = $E5        ; Value (clamped to 15) that WriteMap19/WriteMap38_7962/WriteMap10XY store; WriteMapNibble shifts it to the high half when needed and ORs it into the map byte
sim_tmp            = $E6        ; 6 bytes, scratch for the simulation thread
banner_number      = $D8        ; title DrawBanner shows; also the message a check queues
map_row_ptr        = $EC        ; 2 bytes, Address of row map_y in city_map ($6000 + map_y x 76), set by GetMapTile/SetMapTile, which then index it by map_x; ExplodeTileAt saves and restores it
nibble_ptr         = $EE        ; 2 bytes, Second thread: address of the nibble-map byte for the cursor (ReadMapNibble/WriteMapNibble; CheckTrafficAt saves it); FarCallXY also parks X/Y here across the bank switch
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
unused_sfx_timer   = $FD        ; Countdown of the unreachable effect Sfx9840/Sfx9857: starts at $14, -2 per frame, sets pulse 2's period from it

; ---- Other RAM ---------------------------------------------------------------
nt_mapping_copy    = $0100        ; Last value the screen setups (title, front end, InitMenuScreen) wrote to MMC5_NT_MAPPING; the bank $06 screen drawers restore it after unpacking at $2400
menu_request       = $0102        ; Nonzero: mode $0B runs menu menu_number
sim_busy           = $0103        ; 2 bytes, One bit per map or total the second thread is rebuilding (BeginMapUpdate/EndMapUpdate)
layer_wait_request = $0105        ; Bit 7 set: Nmi keeps the second thread running until sim_busy bit (low 7 bits) clears, then clears bit 7 and runs the main thread; PostLayerRequest sets menu_item | $80
main_thread_busy   = $0106        ; OR of every main-thread request, computed by FinishModeStep; nonzero makes the NMI run the main thread
layer_updated      = $0107        ; Set to 1 by NmiScrollAndThreads when sim_updated has the bit of the shown layer (menu_item); MapScreenFrame then redraws the map and ClearMapAreaUnlessKept clears this instead of the map area
sim_updated        = $0108        ; 2 bytes, Bits of maps that EndMapUpdate finished; the main thread clears them
map_draw_row       = $010D        ; Map cell row being drawn on the menu map (0-18)
map_draw_col       = $010E        ; Map cell column being drawn (0-18)
menu_item          = $0113        ; Item picked on menu screen 0; $0114 holds the previous one
menu_item_prev     = $0114        ; menu_item before the last change; HighlightMenuItem puts it back to normal, cancelling an option window restores it
menu_screen_on     = $0115        ; 1 once RunMenuScreen has faded a bank $09 screen in, 0 after LeaveMenuScreen; while set, the NMI leaves HideUnusedSprites to the menu loop
menu_flags         = $0116        ; Menu screens: $40 leave, $10 redraw the screen, $20 freeze the cursor, $08 hide it
menu_screen        = $0117        ; Menu screen 0-7 when set; InitMenuScreen doubles it into the Bank09StateTable index
menu_tmp           = $0118        ; 2 bytes, Menu scratch; CountBlockTileKinds uses $0118-$011E as seven kind counts indexed from here. Menu scratch. CountBlockTileKinds: tile counts of kinds 0-6, then merged per layer option; DrawNumberField: field number (+3 = MakeFieldAttrs's digit-seen flag); QuadrantCountsToIndex: threshold; bank $07: loan animation frame; bank $05 Mover3ChooseDir: temp
menu_substate      = $011A        ; Loan screen (6): handler 0-8 for RunLoanState, $80 = leave. Budget screen (2): BlinkBudgetSprite's blink phase 0-47 (SetupBudgetScreen clears it)
menu_flag          = $011B        ; DrawNumberField/MakeFieldAttrs: digit-seen flag; kind 3 count for CountBlockTileKinds
screen_item        = $011C        ; Item a menu screen is on: statistic 0-$20 being drawn (StatsScreenFrame, DrawStatLine), loan choice 0 yes / 1 no (bank $07); kind 4 count inside menu_tmp for the map code
block_kind5_count  = $011D        ; CountBlockTileKinds: count of tile kind 5 (the kind counts run $0118-$011E, indexed from menu_tmp)
block_kind6_count  = $011E        ; CountBlockTileKinds: count of tile kind 6
menu_counters      = $011F        ; 2 bytes, CountBlockTileKinds indexes 8 bytes from here. CountBlockTileKinds/QuadrantCountsToIndex: 4 quadrants x 2 bytes of nibble counts (kind & 3); event log: +0 = number field of the next row, +1 = offset in event_log (DrawValueList, DrawNextLogYear); loan: +0 = 64-frame wait (LoanDeclined/LoanWait)
log_row_addr_index = $0121        ; DrawValueList (event log, screen 5): offset into ValueListRows of the next row's address, 2 per row
log_row            = $0122        ; DrawValueList: row 0-6 being drawn; DrawTextItem gets it plus 6
top_kind_counts    = $0127        ; 2 bytes, Largest and second-largest kind counts of the map cell (TakeLargestKindCount)
top_kinds          = $0129        ; 2 bytes, Kinds (0-3) of top_kind_counts; PickCellTileFromKinds may swap them, ReadKindPairTable reads kind0*4 + kind1, MapCellPower compares them
map_number         = $012B        ; 2 bytes, Terrain number chosen in the bank $09 menu (0-999); GenerateMap seeds rng_state from it
fixed_screen       = $012D        ; $80 while a screen that does not scroll with the map is up (front end, menu screens, power off), 0 on the city map: scroll 0,0, windows on nametable $2400, movers drawn as map dots
layer_options      = $012E        ; 3 bytes, Option 0-3 picked in the option window for layers 0, 2 and 8 (LayerOptionSlot); layer 0's option picks which kinds CountBlockTileKinds merges and the map title (QueueMapTitle)
block_flagged_count = $0131        ; Tiles of the 4x4 block whose TileKindCodes entry has bit 7 (CountBlockTileKinds); MapCellPower shows the cell powered (ExRAM $90) when the power_bitmap count equals it
hold_count         = $0132        ; Frames of A repeat while held (0-$3F); picks the budget step size
tax_limit          = $0133        ; 2 bytes, Highest tax rate on the budget screen (first BudgetLimitPtrs entry); InitMenuScreen sets it to 20
cash_flow          = $0135        ; 3 bytes, YearlyBudget: budget_income minus road_request, fire_request and police_request (16 bits; $0137 is never written); ShiftHistory10 graphs it /32 + $80
map_frame_y        = $0138        ; Y in pixels of the frame sprites on the screen-0 map ($3C-$AA); view_y = ($0138 - $3C) / 2
map_frame_x        = $0139        ; X in pixels of the frame sprites ($45-$AB); view_x = ($0139 - $45) / 2
layer_option_saved = $013A        ; Option of the current layer when its window opened (OpenLayerOptionWindow); cancelling with B puts it back
budget_from_map    = $013B        ; $80 when the screen-0 map switched to the budget screen because budget_due was set (SwitchToBudgetScreen); leaving the budget then returns to screen 0 and clears it
map_layer_pending  = $013C        ; Layer icon picked while the map is still drawing: bit 7 set = pending, low nibble = layer (bit 6 would mean leave); MapScreenFrame acts on it once drawing ends
eval_item          = $013D        ; DrawEvaluationScreen: value 0-$0A being drawn (field = item + $17), then $0B-$0E for the problem list; DrawTextItem sets ExRAM bit 7 when it is $0B
movers_active      = $013E        ; One bit per mover 0-5; UpdateMovers runs the handler for each bit set
frame_mod16        = $013F        ; Counts 0-15, one step per frame (bank $0F)
map_select_item    = $0140        ; Map-number screen cursor: 0 NEXT, 1 accept, 2 up arrows, 3 down arrows
map_select_digit   = $0141        ; Digit under the map-number cursor: 0 ones, 1 tens, 2 hundreds
menu_state         = $0142        ; Title-screen state (0-3, $80 done); bank $09 and $01 also use it
mover_index        = $0143        ; Mover being updated (0-5)
mover5_step        = $0145        ; Step 0-26 of mover 5's frame cycle (Mover5Frames)
mover1_sequence    = $0146        ; Bit 7: mover 1 is in its timed sequence (Mover1RunSequence); low bits count the steps down (4 from ScanWholeMap, 8 from CheckMover1AtBase). The plane landing (steps 8-5, shrinking frames heading east) and taking off (4-1, turned west, growing frames); a plane that appears at the airport only takes off
mover1_seq_timer   = $0147        ; Frames until mover 1's sequence moves to its next step (reloaded with $20)
airport_pos        = $0148        ; 2 bytes, Map X,Y of the last airport (tile $64, a 4x4 runway with planes) the map scan found (bank $0B); movers 0 and 1, the helicopter and plane, start near it
mover4_frame_timer = $014A        ; Mover-4 steps left on the current animation frame (from the duration script)
mover4_script_pos  = $014B        ; Index into mover 4's duration/frame scripts; $20 = the turning pose, while it stands still
mover4_axis        = $014C        ; Bit 7: mover 4 started (StartMover4 ran); bit 0: axis it walks on, 0 X, 1 Y
mover4_dir_bits    = $014D        ; Low nibble 0/1 = moving +X/-X, high nibble 2/3 = +Y/-Y; picks mover 4's CHR bank and scripts for the current axis
mover4_frame       = $014E        ; Metasprite number DrawCurrentMover draws for mover 4
mover_fine         = $014F        ; 12 bytes, Pixel offset 0-7 within the tile, X and Y, of each mover
map_preview_pending = $015B        ; Map-number screen: $80 after a digit step until MapSelectNewPreview regenerates the map; NEXT and accept are ignored while set
map_preview_delay  = $015C        ; Map-number screen: frames (from $80) without D-pad input before the pending preview is generated
digit_roll_y       = $015D        ; RollMapNumberDigits: sprite Y of the rolling digits, stepped from $BE to $B1 or $CB one pixel a frame
digit_roll_flags   = $015E        ; Bits 0-2: map-number digits to roll (and SetDigitArrowTile's sprite); bit 7: direction
queue_string_end   = $0160        ; QueueStringPair: terminator byte both strings end with
thread2_start_frame = $01AD        ; 3 bytes, Stack bytes InitThreads writes under thread_sp+1 ($A9): status 0, then $A000 (low, high), so the NMI's pulls and RTI start the second thread at $A000
oam_buffer         = $0200      ; 256 bytes, sprite buffer sent with OAMDMA
ppu_queue          = $0300      ; 256 bytes, queued VRAM writes (see FlushPpuQueue)
ram_queue          = $0400      ; 256 bytes, queued memory writes (see FlushRamQueue)
pad1_repeat_rate   = $0500        ; Frames between auto-repeats of pad1_repeat: 8 while A is held, else 4 (ReadControllers)
demand_meter_request = $0501        ; Nonzero: mode $0C redraws the demand meter
demand_meter_values = $0502        ; 3 bytes, Signed res, com, ind demand scaled by 27/256 (AdjustDemand); bank $0C draws the demand meter bars from them
yes_no_choice      = $0505        ; Cursor in RunYesNoPrompt: 0 = first choice (Yes), 1 = second
mover_x            = $0506        ; Working copy of the current mover's tile X (LoadMoverPos/SaveMoverPos)
mover_y            = $0507        ; Working copy of the current mover's tile Y
mover_target_x     = $0508        ; Working copy of the current mover's target tile X
mover_target_y     = $0509        ; Working copy of the current mover's target tile Y
palette_upload_request = $050A        ; Nonzero: Nmi uploads palette_buffer and clears it
sprite_palette     = $050B        ; Sprite palette number FadeIn loads
bg_palette         = $050C        ; Background palette number FadeIn loads
last_tool_tile_x   = $050D        ; cursor_tile_x where the tool was last used (RememberCursorTile); holding A does not reapply a line tool on the same tile
last_tool_tile_y   = $050E        ; cursor_tile_y of the same
cursor_map_x       = $050F        ; Map tile under the cursor
cursor_map_y       = $0510
border_tile_x      = $0511        ; GetBorderTilePtr: map X of the neighbouring tile it looked up (cursor_map_x + offset); ClipNeighbourMask tests it against the map edges
border_tile_y      = $0512        ; Map Y of the same
date_redraw        = $0513        ; Nonzero: mode $0D redraws the date readout
menu_cursor_blink  = $0514        ; Counts 0-31 for the menu cursor blink; $FF while a direction is held
banner_request     = $0515        ; Nonzero: mode $13 shows banner banner_number
banner_num_value   = $0517        ; 3 bytes, FormatBannerNumber: 24-bit value being turned into digits (population, or 10000), reduced as each digit is taken off
name_chars_left    = $051A        ; Characters of the name at name_text_ptr still to copy (SelectNameString/SetNameTextPtr set it to the length); InsertNameString and QueueNameRow count it down
banner_num_leading = $051B        ; InsertNumber: 1 while only leading zeros have been seen (they are skipped), 0 after the first digit is queued
banner_num_digits  = $051C        ; 6 bytes, FormatBannerNumber: six ASCII digits, ones first; InsertNumber queues them from the top down
banner_sprite_count = $0522        ; Sprite count for RunBannerSpriteScripts, counted down as each is run
banner_side_mode   = $0523        ; DrawBannerSideSprites mode: $FA none, $FC no left column, $FD no right column; set from bank $04 per banner and by sprite scripts
second_counter     = $0524        ; Counted up once per second by Nmi; ShowBannerScreen ends a page after 30
frames_in_second   = $0525        ; Nmi counts it 0-59 and then bumps second_counter
present_window_request = $0526        ; Nonzero: mode $14 opens the present chooser for tool $0D (set when the tool is picked); cleared after
chosen_slot        = $0527        ; Slot 0-3 picked in ChoosePresentLoop
picture_anim_state = $0528        ; AnimatePictureSprites: 0 start, 1 running, 2 picture to clear, 3 cleared, $FF done
picture_sprite_x   = $0529        ; AnimatePictureSprites: X of the moving sprite (starts at $98, PictureAnimDx added each move step)
picture_sprite_y   = $052A        ; Y of the moving sprite (starts at $A8, PictureAnimDy added each move step)
picture_frame_timer = $052B        ; Frames left on the moving sprite's current PictureAnimFrames entry
picture_frame_index = $052C        ; Index into PictureAnimFrames/PictureAnimFrameTimes
picture_move_timer = $052D        ; Frames left on the current move step (PictureAnimMoveTimes)
picture_move_index = $052E        ; Index into PictureAnimDx/PictureAnimDy/PictureAnimMoveTimes
picture2_timer     = $052F        ; Frames left on the fixed sprite's (x $28, y $A8) current PictureAnim2Frames entry
picture2_index     = $0530        ; Index into PictureAnim2Frames/PictureAnim2Times
input_lock_timer   = $0531        ; Frames left with pad 1 ignored (ReadControllers counts it down, clearing the pads); ShowBannerScreen sets $20 on leaving a banner; NmiTail skips the ticker while nonzero
anim_request       = $0532        ; Nonzero: mode $0E steps anim_frame and redraws the view. Nmi sets it every 128 (speed 0) or 32 frames unless the game is stopped
anim_group         = $0533        ; 0 none, 1 building (bank $0C), 2 road, 4 tiles $BE-$CD, 8 tiles $B3/$E6 (set by ClassifyAnimatedTile)
anim_index         = $0534        ; Index within anim_group
anim_frame         = $0535        ; Counts up each step of bank $0C mode $0E; low bits pick animation frames
sim_tick_counter   = $0536        ; Nmi counts it up while $0532 is 0; each time it reaches a multiple of 128 (speed 0) or 32 (faster speeds) sets $0532 and main_thread_busy
banner_pad_combo   = $0537        ; Bits set by CheckBannerPadCombo; 3 also makes the ticker show the "I AM GOD" message
stadium_animating  = $0538        ; Set when the scan reaches a stadium ($63): 1 if res_demand is not negative, else 0; GetAnimatedBuildingTile (bank $0D) animates tile $63 only while nonzero
ticker_active      = $0539        ; Nonzero: Nmi runs the message ticker ($ACD6 in bank $03)
ticker_scroll_x    = $053A        ; Fine scroll of the ticker line, +2 per frame; written to PPUSCROLL by the IRQ
ticker_message     = $053B        ; Number of the ticker message (AdvisorRequest in bank $0A stores it)
ticker_count       = $053C        ; Characters of the ticker message drawn so far; 0 = start
ticker_text_index  = $053D        ; RunTicker: index of the next character in the message text (stops at its $FF)
tool0b_window_request = $053E        ; Nonzero: mode $0A runs ChooseTool0BVariant (set when tool $0B is picked); cleared after
tool0c_window_request = $053F        ; Nonzero: mode $12 runs ChooseTool0CVariant (set when tool $0C is picked); cleared after
population_redraw  = $0540        ; Nonzero: mode $11 redraws the population readout
bottom_text_redraw = $0541        ; Nonzero: mode $16 far-calls Bank07Start
top_map_x          = $0542        ; QueueMapOverTopPanel: map column of the first cell of each row (view_x - 7)
top_map_y          = $0543        ; QueueMapOverTopPanel: map row being queued (from view_y - 7)
top_ppu_write      = $0544        ; QueueMapOverTopPanel's working copy of ppu_queue_write
top_ram_write      = $0545        ; QueueMapOverTopPanel's working copy of ram_queue_write
top_cells_left     = $0546        ; Cells left in the 32-cell row being queued
top_cells_to_edge  = $0547        ; Cells left before the row wraps to the nametable's left edge
panel_cursor_x     = $0548        ; Cursor X on the left panel where the last tool was picked; mode $15 (Select/Start) puts the cursor back there
panel_cursor_y     = $0549        ; Cursor Y of the same
saved_map_cursor_x = $054A        ; Mode $15: cursor X on the map, saved when it jumps to the left panel and restored on the way back; 0 = nothing saved
saved_map_cursor_y = $054B        ; Cursor Y of the same
mover_pos          = $054C        ; 12 bytes, Tile X,Y of each mover 0-5
mover_target       = $0558        ; 12 bytes, Target tile X,Y of each mover 0-5
mover_dir          = $0564        ; 4 bytes, Direction 0-7 (N clockwise) of movers 0-3; StepMover moves that way, it picks the frame. Movers 4/5 use their own state
mover_goal_dir     = $0568        ; 4 bytes, Direction TurnMoverTowardGoal turns mover_dir toward, per mover 0-3
mover_turn_step    = $056C        ; 4 bytes, +1/-1 added to mover_dir each step until it equals mover_goal_dir, then 0 (not turning); from TurnStepTable or Mover3CurveDir
mover3_hidden      = $0571        ; Nonzero: mover 3 (the train) is not drawn and keeps its axis off track: 1/2 after tile $7D (or a block whose corner is $7D), 3 on rail over water ($E2/$E3, drawn as a dashed line). $7D is the Train Station present: milestone check 26 (150 rail tiles) gives banner $1A, slot 14, tile $6F+14
mover3_pick_count  = $0572        ; Bumped at each junction/crossing tile; its low bits pick between turning and going straight
gen_x              = $0573        ; GenerateMap: X of the start point / loop cell
gen_y              = $0574        ; GenerateMap: Y of the start point / loop cell
gen_walk_x         = $0575        ; GenerateMap: X of the walking point (brush top-left)
gen_walk_y         = $0576        ; GenerateMap: Y of the walking point
gen_plot_x         = $0577        ; GenerateMap: X of the cell PlotGenTile writes
gen_plot_y         = $0578        ; GenerateMap: Y of the cell PlotGenTile writes
wide_brush_cell    = $0579        ; StampWideBrush: entry 0-48 of the 7x7 WideBrush tables being plotted
small_brush_cell   = $057A        ; StampSmallBrush: entry 0-15 of the 4x4 SmallBrush tables being plotted
gen_edge_mask      = $057B        ; ShapeScatterEdges/ShapeValue3Edges: one bit per neighbour (NeighbourDx/Dy order) that is filled; indexes the edge-shape table for the cell
gen_patches_left   = $057C        ; GenScatterPatches: ScatterWalk runs still to do (23-72)
gen_steps_left     = $057D        ; ScatterWalk: steps left in the walk (23-82)
gen_dir            = $057E        ; GenerateMap: current walk direction (0-7)
gen_base_dir       = $057F        ; GenerateMap: direction a walk sometimes snaps back to
gen_blobs_left     = $0580        ; GenBlobs: centres still to do (1-5)
gen_stamps_left    = $0581        ; GenBlobs: stamps left around the current centre (1-7)
power_off_anim     = $0582        ; DrawPowerOffSprites: frame counter 0-$51, repeating; picks the frame from PowerOffAnimSteps. PowerOffScreen clears it
game_phase         = $0583        ; What RunModeStep (bank $0F) runs: 0 title screen, 1 front end (FrontEndLoop), 2 city (MainModeStep); the NMI copies chr_bank_copy to the CHR banks while it is 0
budget_cursor      = $0584        ; Budget row*2 + side (even = less, odd = more); $0A/$0B is the loan entry
budget_values      = $0585        ; 10 bytes, Five 16-bit values edited on the budget screen; the first is the tax rate
loan_budget_value  = $058F        ; 2 bytes, Sixth 16-bit budget value, right after budget_values (cursor $0A/$0B, the loan row; no limit, so not editable): LoanAskYesNo sets it to 500
budget_percent     = $0591        ; 5 bytes, Funding percentage of budget rows 1-4 (bank $0F sets all five to 100)
budget_idle        = $0596        ; 2 bytes, Frames (mod 128) and 128-frame periods with no button held on the budget screen
graph_series       = $0598        ; 2 bytes, Graph series selected now and before; $FF = none
graph_range        = $059A        ; 0 = 10-year graphs, 1 = 100-year graphs
graph_column       = $059B        ; Bar being drawn (0-19)
front_end_state    = $059C        ; State 0-16 of the bank $01 front end (FrontEndStateLo/Hi)
scenario_result    = $059E        ; 1 won, 2 lost (set by bank $0A at the scenario's end)
scenario_timer     = $059F        ; Counts down to the scenario's disaster; set from ScenarioValue
scenario_end_year  = $05A0        ; Low byte of the scenario's start year + ScenarioLength; CheckScenarioEnd judges the scenario when sim_year's low byte equals it
mul_b_shadow       = $05A2        ; Copy of the value the second thread last wrote to MMC5_MUL_B (map row, multiply operand); NmiTail writes it back when resuming the second thread. $05A3 is the MMC5_MUL_A twin
mul_a_shadow       = $05A3        ; Last value written to MMC5_MUL_A by the multiply/map-read code; NmiTail rewrites MMC5_MUL_B/A from $05A2/$05A3 before resuming the second thread
mul_saved_x        = $05A4        ; Multiply8x8/16x8/32x8/16x16 keep X here while X indexes the stack; ExplodeTileAt saves and restores it
mul_carry          = $05A5        ; 3 bytes, Multiply16x8/32x8/16x16: high bytes of partial products carried into the next column (16x16 uses all 3)
save_exists        = $05A8        ; 1 once a city has been saved (copied from save_valid by CheckSaveRam); the title screen and LoadCityWithPrompt check it
unpack_count       = $05A9        ; 2 bytes, UnpackToVram: byte count of the current command (+1), low then high; doubled for $40 commands; high byte counts 256-byte chunks of copy commands
unpack_src         = $05AB        ; 2 bytes, VRAM source address of a copy command (tmp4 + offset), low then high
unpack_tmp         = $05AD        ; Outer 256-byte loop counter of write commands; also bit-reverse scratch (ReverseChunkBits) and back offset (ReadVramChunkBackward)
unpack_streams_left = $05AE        ; Streams left in the packed-data header UnpackToVram is reading
unpack_chunk_size  = $05AF        ; Bytes in the current copy chunk (0 = 256), from VramCopyChunkSize
chr_bank_copy      = $05B0        ; 4 bytes, Copies of MMC5 CHR banks 0-3; Nmi rewrites the banks from these while $0583 is 0
name_strings       = $05B4        ; 55 bytes, Five 11-byte strings: length+1, then up to 10 characters. The first is the city name (a scenario's name is copied there)
scenarios_won      = $05EB        ; One bit per scenario 0-7 (ScenarioWonBits); saved at save_scenarios_won
bonus_unlocked     = $05EC        ; Set once all six first scenarios are won; shows scenarios 6 and 7. Saved at save_bonus_unlocked
res_pop            = $05ED        ; 2 bytes, Residential population units from the last scan (population = (com + ind) x 8 + res, x 20)
com_pop            = $05EF        ; 2 bytes
ind_pop            = $05F1        ; 2 bytes
res_demand         = $05F3        ; Signed residential demand (com_demand, ind_demand follow); scaled copies at demand_meter_values feed the R C I meter
com_demand         = $05F4
ind_demand         = $05F5
avg_land_value     = $05F8        ; 2 bytes, 8.8 average of the $8000 map
avg_crime          = $05FA        ; 2 bytes, 8.8 average of the $80B5 map
avg_pollution      = $05FC        ; 2 bytes, 8.8 average of the $816A map
difficulty         = $05FE        ; 0-2, chosen on the front end's difficulty screen
option_flags       = $060A        ; Bits toggled by a menu (bank $0C $9304): bit 3 music on, bit 4 free building (bank $07 $8461), bit 0 read by bank $07
milestones_done    = $060C        ; 4 bytes, One bit per milestone check 0-26 (check Y = byte Y/8, bit Y&7); set when a check fires so it never runs again. A scenario starts from ScenarioNoticeMask
slot_due_year      = $0610        ; 2 bytes, sim_year + 5 when a type $0F slot building is placed; bank $0A $AF30 acts once sim_year reaches it
followup15_year    = $0612        ; 2 bytes, sim_year + 1 when banner $15 is shown (bank $03 SetBannerFollowUpYear); milestone check 22 waits for it. $FFFF until then
followup0c_year    = $0614        ; 2 bytes, sim_year + 10 when banner $0C (Sister City) is shown; milestone check 23 waits for it. $FFFF until then
building_slots     = $0616        ; 4 bytes, Types (1-15, 0 = empty) of buildings waiting to be placed with tool $0D; bank $03 fills the first free one
event_log          = $061A        ; 21 bytes, 7 entries of (event, year word), added by LogEvent (bank $0A), listed on screen 5
loan_flags         = $062F        ; Bit 0: a Bank ($70) is on the map; bit 7: loan offered (banner $1F "How To Loan" shown, budget screen shows the loan option); bit 6: loan taken (LoanGrant) and being repaid
tax_rate_total     = $0630        ; 2 bytes, tax_rate added every pass; YearlyBudget reads and clears it
loan_payments_left = $0632        ; Set to 21 by a loan; bank $0A takes 500 from funds and counts it down
event_pending      = $0634        ; Set with event_x/event_y when a disaster hits; bank $0C reads it
event_flash_timer  = $0635        ; Set to 30 when CenterViewOnEvent moves the view; DrawIndicator0634 (bank $0F) flashes the indicator while it counts down, then clears event_pending
event_x            = $0636        ; Map X of the latest event; bank $0C centres the view on it
event_y            = $0637        ; Map Y of the latest event
air_crash_request  = $0638        ; Nonzero: bank $05 queues an air crash
budget_due         = $0639        ; Bank $0A sets it when the year's budget is due and waits until it is clear; the screen-0 map then switches to screen 2 (budget)
budget_income      = $063A        ; 3 bytes, Income for the year; bank $0A adds it to funds once budget_due is clear
road_request       = $063D        ; 2 bytes, Yearly road and rail cost asked for: (road_count + 2 x rail_count) x a difficulty factor; budget row 3's amount and limit
road_payment       = $063F        ; 2 bytes, Amount set on budget row 3 (StoreBudgetValues); YearlyBudget takes it from funds, road_funding = $21 x payment / request
police_payment     = $0641        ; 2 bytes, Amount set on budget row 2; taken from funds, police_funding = 16 x payment / request
fire_payment       = $0643        ; 2 bytes, Amount set on budget row 1; taken from funds, fire_funding = 16 x payment / request
budget_row4_paid   = $0645        ; 2 bytes, Amount granted to budget row 4 (requested amount at $0654 = tile-$1A count x 50); StoreBudgetValues copies it from budget_values+8, YearlyBudget takes it from funds
budget_total       = $0647        ; 3 bytes, Sum of the values of budget rows 1-4
budget_outgoings   = $064A        ; 3 bytes, budget_total, plus 500 while a loan is repaid (loan_flags bit 6)
budget_available   = $064D        ; 3 bytes, budget_income + funds
police_request     = $0650        ; 2 bytes, police_count x 100: budget row 2's amount and limit
fire_request       = $0652        ; 2 bytes, fire_station_count x 100: budget row 1's amount and limit
budget_row4_request = $0654        ; 2 bytes, Full amount for budget row 4 = $0681 x 50 (YearlyBudget, bank $0A); drawn in field 5 and the limit for that row (BudgetLimitPtrs in bank $06). Row 4 is "Education Fund" on the budget screen
traffic_level      = $0656        ; 2 bytes, From MeasureTraffic
road_funding       = $0658        ; Under 30, roads and rails decay
police_funding     = $0659        ; 16 x police_payment / police_request (15 if nothing requested); each police station adds it to the police map (half if not by a road); below 11 the advisor asks for funding
fire_funding       = $065A        ; 16 x fire_payment / fire_request (15 if nothing requested); each fire station adds it to the fire map (half if not by a road); below 11 the advisor asks for funding
poll_yes           = $065B        ; Yes votes of PollApproval's 100 (random 0-999 below city_score); evaluation screen value 0
poll_no            = $065C        ; No votes of PollApproval's 100; evaluation screen value 1
population_change  = $0660        ; 3 bytes, Signed population minus last year's (UpdatePopulationClass); scales the city score; evaluation screen value 3
assessed_value     = $0663        ; 3 bytes, Weighted sum of counts from AssessCityValue (weights 5 to 10000); evaluation screen value 4. The evaluation screen labels it "Assessed Value"
score_change       = $0666        ; 2 bytes, Signed city_score minus last year's (UpdateCityScore); evaluation screen value 6
prev_city_score    = $0668        ; 2 bytes, city_score before UpdateCityScore averages in this year's value
top_problems       = $066A        ; 4 bytes, Problem numbers 0-6 with the most survey votes, best first; $FF = none. DrawEvaluationScreen lists them
top_problem_votes  = $066E        ; 4 bytes, Votes for each of top_problems ($FF = none); evaluation screen values 7-10
pop_units          = $0672        ; 2 bytes, res_pop/8 + com_pop + ind_pop, from UpdateDemand; 0 means no city (EvaluateCity, YearlyBudget); advisor checks 9, 10, 14, 15 test it
quake_timer        = $0674        ; Set by DisasterEarthquake; bank $0F counts it down
rci_zone_total     = $0675        ; 2 bytes, res_zones + com_zones + ind_zones (ScanWholeMap); advisor checks 0-5 compare with it. ClearScanTotals clears 44 bytes from here
res_zones          = $0677        ; 2 bytes, Zone counts from the scan; $0675 holds their sum
com_zones          = $0679        ; 2 bytes
ind_zones          = $067B        ; 2 bytes
problem6_count     = $067D        ; Cleared by ClearScanTotals but never incremented, so always 0; AssessCityValue adds it to police_count, Problem6Value returns 5 x it
hospital_count     = $067F        ; 2 bytes, Hospitals (tile $19, drawn with a red cross) found by the scan (UpdateHospital); ShiftHistory10 compares it with res_pop's high byte; AssessCityValue weight 400; the stats screen's Hospitals line
school_count       = $0681        ; 2 bytes, Schools (tile $1A) found by the scan (UpdateSchool); compared with res_pop's high byte; YearlyBudget makes budget row 4's request $0654 = 50 x it; the stats screen's School line, just above Hospitals
police_count       = $0683        ; Police stations (tile $50, a "P" building); the stats screen's Police Station line
fire_station_count = $0684        ; Fire stations (tile $51, an "F" building); the stats screen's Fire Station line
stadium_count      = $0685        ; Stadiums (tile $63, an oval field); the stats screen's Stadium line
coal_plant_count   = $0686        ; Tiles $60
nuclear_plant_count = $0687        ; Tiles $61 (the meltdown looks for this tile)
seaport_count      = $0688        ; Seaports (tile $62, an anchor sign); the stats screen's Sea Port line
airport_count      = $0689        ; Tiles $64
road_count         = $068A        ; 2 bytes
rail_count         = $068C        ; 2 bytes
power_line_count   = $068E        ; 2 bytes, Tiles $90 and up that conduct power
built_zones        = $0690        ; 2 bytes, Zone tiles counted with a building on them (IncZoneStateCount X=0); IncZoneStateCount indexes from here; cleared by ClearScanTotals; stat entry 3
empty_zones        = $0692        ; 2 bytes, Empty zone tiles ($00, $20, $40) counted by IncZoneStateCount X=2; stat entry 4
other_zones        = $0694        ; 2 bytes, Tiles $50 and up, $19 and $1A counted by IncZoneStateCount X=4 (special buildings); stat entry 5
zone_total         = $0696        ; 2 bytes, built_zones + empty_zones + other_zones, summed by ScanWholeMap; bank $09 shows stat entries 0-5 as percentages of it
park_count         = $0698        ; 2 bytes, Park tiles $B2-$B3 counted by CountFlag4Tile (bank $0B); milestone check 25 wants 200 (the Large Park present); first of the four count words $0698-$069F that DrawStatLine reads by index (stats $13-$1A: park, forest, open land, water)
forest_count       = $069A        ; 2 bytes, Forest tiles $CE-$DF counted by CountFlag4Tile; the stats screen shows it /8 and as a percentage of the map
bare_land_count    = $069C        ; 2 bytes, Bare land (tile $90, which ClearWram fills the map with) counted by SimulateTile; the stats screen's open land, /8 and as a percentage
water_count        = $069E        ; 2 bytes, Water and coast tiles $BD-$CD counted by CountFlag4Tile; the stats screen's water area, /8 and as a percentage
tile_anim_pending  = $06A0        ; Nonzero while explosion tiles $E7-$EA remain (AdvanceTileAnimation loops on it)
sim_cursor_tile    = $06A3        ; Tile at the cursor, after SnapToBuildingCorner
cursor_snapped     = $06A4        ; 1 if SnapToBuildingCorner moved the cursor to a building corner
zone_powered       = $06A5
powered_zones      = $06A6        ; 2 bytes
hospital_need      = $06A8        ; ShiftHistory10: res_pop high byte vs hospital_count: 1 = one more wanted, 0 = even, $FF = too many. PlaceHospitalOrSchool adds one and clears it; UpdateHospital removes them 1 in 21 while negative
school_need        = $06A9        ; Same as hospital_need for schools (tile $1A, school_count; UpdateSchool, PlaceHospitalOrSchool)
res_pop_div8       = $06AA        ; 2 bytes, res_pop / 8 (UpdateDemand)
com_ind_pop        = $06AC        ; 2 bytes, com_pop + ind_pop (UpdateDemand)
stadium_wanted     = $06AE        ; 1 when advisor check 6 finds res_pop >= 500 and no stadium; stops residential demand rising (AdjustDemand reads $06AE,x, X = 0-2); x85% score
airport_wanted     = $06AF        ; 1 when advisor check 8 finds com_pop >= 150 and no airport; stops commercial demand rising (X = 1 in AdjustDemand); x85% score
seaport_wanted     = $06B0        ; 1 when advisor check 7 finds ind_pop >= 100 and no seaport; stops industrial demand rising (X = 2 in AdjustDemand); x85% score
zone_level         = $06B1        ; Value from ResZonePop/ComZonePop/IndZonePop for the zone being updated
prev_pop_units     = $06B2        ; 2 bytes, pop_units before UpdateDemand recomputes it; nothing reads it
prev_population    = $06B6        ; 3 bytes, population at the last UpdatePopulationClass, for population_change
saved_cursor_y     = $06B9        ; 3 bytes, SaveCursor slots
saved_cursor_x     = $06BC        ; 3 bytes
city_centre_x      = $06BF        ; Mean position of the zones, from UpdateDensityMap
city_centre_y      = $06C0
block_x            = $06C1        ; 4x4 block being processed (0-18)
block_y            = $06C2
land_class         = $06C3        ; 0-3, from GetLandClass; picks the building style
map_select         = $06C4        ; Which map ReadMap19Selected, ReadMap10 and their writers use
power_stack_count  = $06C5        ; 2 bytes, Entries in SpreadPower's list of tiles to visit (PRG RAM $83ED-$87EC, X and Y split by the high byte); PushPowerTile adds up to 511, SimLoop clears it
graph10_peak       = $06C7        ; Largest of the res/com/ind 10-year graph entries kept by ShiftHistory10 (before this year's are added); nothing reads it
graph100_peak      = $06C8        ; Same for the 100-year series in ShiftHistory100; nothing reads it
flood_timer        = $06C9        ; Passes left for flood water to spread
blast_tile_immune  = $06CA        ; ExplodeTileAt: 1 if DamageTile found the tile immune (TileFlags bit 0), else 0; LaunchMonster sets 1. Mover 4 picks its scripts (+8) and CHR bank by it
budget_negative_count = $06CB        ; Incremented by DrawBudgetTotals when budget_available - budget_outgoings is negative; nothing reads it (bank $0A's clear of $05ED-$06CB zeroes it)
shared_tmp_a       = $06CC        ; 2 bytes, Scratch shared by unrelated code: the front end's blinking-cursor X; the simulation's zone type and trip state
shared_tmp_b       = $06CE        ; 2 bytes, Scratch shared by unrelated code: the front end's blinking-cursor Y; simulation scratch
menu_cursor_timer  = $06D0        ; Frames left until the cursor blinks again
menu_cursor_shown  = $06D1        ; Nonzero: cursor drawn; $FF after a button press (stops blinking)
menu_col           = $06D2        ; Cursor column on the scenario and keyboard screens
menu_row           = $06D3        ; Cursor row on the scenario and keyboard screens
scenario_columns   = $06D4        ; Scenario select: columns of scenarios (3, or 4 with bonus_unlocked) that MoveScenarioCursor wraps at. SurveyProblems reuses $06D4/$06D5 as problem 3's (tax) 16-bit score
practice_page      = $06D5        ; Practice text page 0/1 (StatePracticeInit picks the text by it; A on page 0 moves to page 1); FrontEndLoop clears it. SurveyProblems reuses it (see scenario_columns)
text_ptr           = $06D6        ; 2 bytes, Next byte of the text TypeOneChar is typing; high byte $FF when done
text_word_pos      = $06D8        ; Offset in TextWords while a word is being typed; $FF when none
text_col           = $06D9        ; Column of the next typed character
text_row           = $06DA        ; Row of the next typed character
problem6_hi        = $06DB        ; High byte of problem 6's value in SurveyProblems' 7-word table at shared_tmp_b ($06CE-$06DB); always 0
problem_picked     = $06DC        ; SurveyProblems: seven "already ranked" flags from here ($06DC-$06E2, indexed by Y), over the name-entry bytes that follow
key_entered        = $06DD        ; Name entry: character of the key pressed this frame (PressKeyboardKey), 0 when none; ApplyKeyToName applies it ($08 delete, $0C clear)
name_entry_index   = $06DE        ; Which name (0 or 1, name_strings entry) the keyboard edits; END moves to 1, B back to 0; ClearNameBuffers zeroes it
key_press_timer    = $06DF        ; Frames left to show the pressed-key sprite (16, or 8 for END); DrawKeyPress counts it down
key_press_x        = $06E0        ; X of the pressed-key sprite (cursor X - 4)
key_press_y        = $06E1        ; Y of the pressed-key sprite (cursor Y - 4)
key_press_char     = $06E2        ; Key shown pressed (KeyboardText value; 1 for END); DrawKeyPress picks the wide-key images and the sprite tile by it
problem_votes      = $06E3        ; 7 bytes, Survey votes per problem from CastProblemVotes (random value below the problem's value)
tile_buffer        = $0700        ; 32 bytes, Screen tiles waiting to be queued: a status field (funds, date, population) or one map row or column
row_exram          = $0720        ; 32 bytes, Scratch line of ExRAM bytes matching tile_buffer
boot_tag           = $0740      ; 4 bytes, holds "ISHI" after a boot
window_positions   = $0744        ; 12 bytes, Saved tile position (x, y) of menu windows 0-5; dragging a window updates it
palette_buffer     = $07C0      ; 32 bytes, sent to the PPU by UploadPalettes
sq1_length         = $07E0        ; Frames of pulse 1's current note, from NoteLengths; reloads sq1_note_timer and picks short or long envelopes (GetEnvelope)
sq2_length         = $07E1        ; Same as sq1_length for pulse 2
tri_length         = $07E2        ; Same as sq1_length for the triangle
sq1_note_timer     = $07E3        ; Frames left of pulse 1's note; NextPattern sets it to 1, MusicStep reads the next note when it reaches 0
sq2_note_timer     = $07E4        ; Same as sq1_note_timer for pulse 2
tri_note_timer     = $07E5        ; Same as sq1_note_timer for the triangle
sq1_stream_pos     = $07E6        ; Offset from pattern_ptr of pulse 1's next byte; NextPattern sets 0; a $00 byte there ends the pattern
sq2_stream_pos     = $07E7        ; Offset from pattern_ptr of pulse 2's next byte, from header byte +3; 0 = channel silent
tri_stream_pos     = $07E8        ; Offset from pattern_ptr of the triangle's next byte, from header byte +4
pattern_tempo      = $07EA        ; Pattern header byte +0: added to each length code to index NoteLengths
drum_stream_pos    = $07ED        ; Offset from pattern_ptr of the drum (DMC) part's next byte, from header byte +6; 0 = no drums
drum_note_timer    = $07EE        ; Frames left until the next drum byte; NextPattern sets it to 1
sq1_env_step       = $07EF        ; Envelope step for pulse 1: NoteDecay sets $17 or $3F at each note, counted down to 0 each frame; GetEnvelope's Y
sq1_period_lo      = $07F0        ; Pulse 1 timer low byte; PlayNote writes $07F0,x (X = 0/4/8: pulse 1, pulse 2, triangle) and PitchSlide $07F0,y; 0 = rest, no pitch effects
sq2_env_step       = $07F1        ; Same as sq1_env_step for pulse 2
sq1_note_age       = $07F2        ; Frames since pulse 1's note started; PitchWobble starts after $19, bit 3 picks PitchSlide's direction
sq2_note_age       = $07F3        ; Same as sq1_note_age for pulse 2
sq2_period_lo      = $07F4        ; Pulse 2 timer low byte (sq1_period_lo+4, the X = 4 entry of PlayNote's per-channel table)
pattern_envelopes  = $07F5        ; Pattern header byte +5: bits 4-6 pulse 1 envelope, bits 0-2 pulse 2 envelope (3 and 6 play at full volume), bits 7 and 3 the triangle's linear-counter value
current_song       = $07F6        ; Request bits of the song playing (copied from music_request; 0 after MusicStop); used to restart it, and banks $07 and $0C compare with it
drum_length        = $07F7        ; Frames until the next drum byte, from NoteLengths; copied to drum_note_timer
sq1_slide_flag     = $07F9        ; $80: pulse 1's note slides in pitch (PitchSlide); 0: it wobbles (PitchWobble). Set by bit 6 of the length byte
sq2_slide_flag     = $07FA        ; Same as sq1_slide_flag for pulse 2
music_fade_timer   = $07FB        ; Set to $C0 when a new song is requested over a playing one; counts down each frame, ApplyFade lowers volumes, below $40 triangle and drums stop; at 0 StartSong plays current_song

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
; The simulation's maps of 4-bit values. Their meanings are the titles the map
; screen shows for each layer (QueueMapTitle shows title menu_item + 3, and
; the layer handlers read LayerMapPtr[menu_item]).
traffic_map        = $7962      ; 38x38: layer 4, "Traffic Density"
; PRG RAM bank 0, which the simulation thread sees at $8000:
land_value_map     = $8000      ; 19x19: layer 7, "Land Value"
crime_map          = $80B5      ; 19x19: layer 6, "Crime Rate"
pollution_map      = $816A      ; 19x19: layer 5, "Pollution Density"
pop_density_map    = $821F      ; 19x19: layer 2, "Population Density"
growth_map         = $82D4      ; 19x19: layer 3, "Population Rate of Growth"
police_map         = $8389      ; 10x10: layer 9, "City Service Police Radius"
fire_map           = $83BB      ; 10x10: layer 8, "City Service Fire Radius"
; Scratch space after fire_map, used three ways (never at the same time):
scratch_map        = $83ED      ; 181 bytes: 19x19 (or 10x10) nibble map the blur passes work in; ClearScratchMap zeroes it
route_x_list       = $83ED      ; 28 bytes: x of each step of the traffic route being traced (count in menu_col)
route_y_list       = $8409      ; 28 bytes: y of each step
power_stack_x2     = $83ED      ; 256 bytes: SpreadPower's list of tiles to visit, x of entries 256-511
power_stack_x      = $84ED      ; 256 bytes: x of entries 0-255
power_stack_y      = $85ED      ; 256 bytes: y of entries 0-255
power_stack_y2     = $86ED      ; 256 bytes: y of entries 256-511 (ends just before graph_history)
; Graph history (also PRG RAM bank 0). Six series of 10 one-byte values,
; oldest first: ShiftHistory10 (bank $0A) scrolls the 10-year series yearly
; and adds the new year's value as entry 9; ShiftHistory100 scrolls the
; 100-year series once a decade and copies entry 9 of each 10-year series.
graph_history      = $87ED      ; 120 bytes: the twelve series below
hist10_res         = $87ED      ; 10 bytes: residential population / 128
hist10_com         = $87F7      ; 10 bytes: commercial population / 16
hist10_ind         = $8801      ; 10 bytes: industrial population / 16
hist10_crime       = $880B      ; 10 bytes: avg_crime high byte, eased in a quarter of the way each year
hist10_funds       = $8815      ; 10 bytes: funds high byte, eased the same way
hist10_cashflow    = $881F      ; 10 bytes: cash_flow / 32 + $80, $FF if larger
hist100_res        = $8829      ; 10 bytes: one entry per decade, same scales as above
hist100_com        = $8833      ; 10 bytes
hist100_ind        = $883D      ; 10 bytes
hist100_crime      = $8847      ; 10 bytes
hist100_funds      = $8851      ; 10 bytes
hist100_cashflow   = $885B      ; 10 bytes
; The graph screen (bank $07) maps PRG RAM bank 0 at $6000 instead:
graph_history_6000 = city_map + (graph_history - $8000)
; The battery-backed save, also PRG RAM bank 0. SaveChecksum covers
; save_history to the end of the bank ($8867-$9FFF).
save_checksum      = $8865      ; 2 bytes: SaveChecksum's value; a mismatch at Reset clears the bank
save_history       = $8867      ; 120 bytes: copy of graph_history
save_city_map      = $88DF      ; 5776 bytes: copy of city_map (power_bitmap is not saved)
save_frontend      = $9F6F      ; 128 bytes: copy of $05B4-$0633 (name_strings onwards)
save_scenarios_won = $9FA6      ; its copy of scenarios_won
save_bonus_unlocked = $9FA7     ; its copy of bonus_unlocked
save_valid         = $9FEF      ; 1 once a city has been saved; copied to save_exists at Reset
window_save_tiles  = $7C40        ; Work RAM: background under window slot 0 (slot 1 at $7D40), 16 bytes a line
window_save_exram  = $7E20        ; Work RAM: ExRAM under window slot 0 (slot 1 at $7F20), 16 bytes a line

.endif
