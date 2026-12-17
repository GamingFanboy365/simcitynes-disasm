# Bank $03: banners, save RAM and city loading

Bank `$03` runs at `$A000`. The source is [`src/bank03.s`](../src/bank03.s).

Everything here is **Verified** by reading the code, unless it says
otherwise.

## Banner screen

`ShowBannerScreen` (`$A140`) is far-called by main-thread mode `$13` (bank
`$0C`, `$8519`), with bank `$04` at `$8000`. That call is the only time bank
`$04` is ever mapped. It clears a block of work variables (`$70`–`$83`, `$0523`, `$0528`, `$0529`), then shows the large title for
`banner_number` using bank `$04`'s helpers and bank `$02`'s
`SetBannerChrBanks`, and draws the title with `DrawBanner` (bank `$00`).
`BannerMusic` (`$A232`) picks the music or effect for each banner from the
table at `$A265`.

## Save RAM

The save is kept in PRG RAM bank 0, which these routines see at `$8000`:

| Address | What it does |
|---------|--------------|
| `SaveChecksum` (`$BC2B`) | Works out a 16-bit CRC-style value (shift right, XOR `$C005` when a 1 falls out) over `$8867`–`$9FFF` and two zero bytes |
| `StoreSaveChecksum` (`$BBDC`) | Stores that value in `save_checksum` (`$8865`/`$8866`). Far-called from the front end (bank `$01`, `$AB62`, `$AC17`). |
| `CheckSaveRam` (`$BBEA`) | Far-called by `Reset`. If the stored value doesn't match, `ClearSaveRam` (`$BC0E`) zeroes `$8000`–`$9FFF`. If it matches, it copies three settings from the save into `$05EB`, `$05EC` and `$05A8`. |
| `EraseSaveAndReset` (`$BBD0`) | Adds 1 to the stored checksum and jumps to `Reset`, so the next check fails and the save is cleared. Called only from the title screen (bank `$07`), when A+B+Up+Left are held on controller 2. |

### Layout

Everything from `$8865` to the end of the bank, as `SaveCity` (`$AFBC`)
writes it. The names are in `include/ram.inc`.

| Address | Name | Size | What it holds |
|---------|------|------|---------------|
| `$8865` | `save_checksum` | 2 | `SaveChecksum` of `$8867`–`$9FFF` |
| `$8867` | `save_history` | 120 | Copy of `graph_history` (`$87ED`, the twelve graph series) |
| `$88DF` | `save_city_map` | 5776 | Copy of `city_map` (`$6000`–`$768F`). `power_bitmap` is not saved; the simulation rebuilds it. |
| `$9F6F` | `save_frontend` | 128 | Copy of `$05B4`–`$0633`: the name strings and the front-end state after them |
| `$9FA6` | `save_scenarios_won` | 1 | Inside `save_frontend` (offset `$37`), but also written alone by bank `$01` when a scenario is won |
| `$9FA7` | `save_bonus_unlocked` | 1 | The same for `bonus_unlocked`, when the bonus scenarios open |
| `$9FEF` | `save_valid` | 1 | 1 once a city has been saved; `CheckSaveRam` copies it to `save_exists` |

`$8000`–`$8864` is the simulation's own working memory in the same bank
(the 4-bit maps, the plant list and `graph_history`). It is not saved
separately and is not covered by the checksum, but `ClearSaveRam` zeroes it
with the rest.

## Message ticker (`RunTicker`, `$ACD6`)

`Nmi` calls `RunTicker` every frame with this bank at `$A000`. While
`ticker_active` is set it scrolls `ticker_message` along row 27 of the
screen (counted from the scroll): every 8 pixels of `ticker_scroll_x` it
queues the next character. It stops when `ticker_count` reaches the
message's `TickerLengths` entry. In debug mode it shows `TickerGodOn` or
`TickerGodOff` instead.

The texts are at `TickerTexts`, through `TickerTextLo/Hi`. Each ends with
`$FF`; `$00`–`$09` are digits, `$0A`–`$23` are A–Z and `$DF` is a blank.
Messages `$00`–`$0F` come from the advisor checks in bank `$0A` (check
number = message number); the rest come from events.

| Number | Text |
|--------|------|
| `$00` | MORE RESIDENTIAL ZONES NEEDED |
| `$01` | MORE COMMERCIAL ZONES NEEDED |
| `$02` | MORE INDUSTRIAL ZONES NEEDED |
| `$03` | MORE ROADS REQUIRED |
| `$04` | INADEQUATE RAIL SYSTEM |
| `$05` | BUILD A POWER PLANT |
| `$06` | RESIDENTS DEMAND A STADIUM |
| `$07` | INDUSTRY REQUIRES A SEA PORT |
| `$08` | COMMERCE REQUIRES AN AIRPORT |
| `$09` | CITIZENS DEMAND A FIRE DEPARTMENT |
| `$0A` | CITIZENS DEMAND A POLICE DEPARTMENT |
| `$0B` | BLACKOUTS REPORTED  CHECK POWER MAP |
| `$0C` | CITIZENS UPSET  THE TAX RATE IS TOO HIGH |
| `$0D` | ROADS DETERIORATING  DUE TO LACK OF FUNDS |
| `$0E` | FIRE DEPARTMENTS NEED FUNDING |
| `$0F` | POLICE DEPARTMENTS NEED FUNDING |
| `$10` | A PLANE HAS CRASHED |
| `$11` | SHIPWRECK REPORTED |
| `$12` | A TRAIN CRASHED |
| `$13` | A HELICOPTER CRASHED |
| `$14` | UNEMPLOYMENT RATE IS HIGH |
| `$15` | YOUR CITY HAS GONE BROKE |
| `$16` | EXPLOSION DETECTED |
| `$17` | BROWNOUTS  BUILD ANOTHER POWER PLANT |
| `$18` | HEAVY TRAFFIC REPORTED |

`RunTicker` was missed by the first trace: only bank `$0F` called it, through
a raw address, so it sat in the source as plain bytes until it was added
to `tools/trace/bank03.entries`.

## Map generator (`GenerateMap`)

A new city's map comes from `map_number`, which seeds the random numbers.
The passes write values 2–5 into `city_map`, and two last passes turn them
into tiles: 2 becomes open water (`$BD`), 3 coast, 4 the boat channel
(`$FE`), and the scatter patches forest (`$CE`–`$DF`); 0 becomes empty land
(`$90`).

- About 1 map in 6 runs `GenBorderedMap`: water all round a land interior,
  so an island.
- The others run `GenWalksFromStart` (a river: the wide brush has the boat
  channel in its centre), then `GenBlobs` (lakes), then `GenScatterPatches`
  (forests).

## Loading a city

`LoadCity` (`$B143`) is far-called by `InitNewGame` (bank `$0A`) when
`start_type` is 0. It copies `save_city_map` back into `city_map`
(`$6000`–`$768F`), then `save_history` into `graph_history` and
`save_frontend` into `$05B4`–`$0633`.

## Other entry points

`$A000` (modes `$0F` and bank `$0D`), `$ADBE`, `$AF52`, `$B31D` and `$BA63`
are far-called from banks `$0C`, `$0D` and `$09`; `$AFA0`, `$B0F8`, `$B196`
and `$B1BA` are far-called from inside this bank (`$AF68`–`$AF94`) with save
RAM mapped at `$8000`. Not described yet.

## Rebuilding

`tools/reimport_bank.sh 03`.
