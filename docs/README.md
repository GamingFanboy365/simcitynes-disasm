# Technical notes

Notes on how the disassembly is built and what we know about the ROM's
structure. Articles about the game itself are in [../wiki/](../wiki/README.md).

## How we work

- [process.md](process.md): who does the work, inputs and hashes, method,
  how progress is measured, confidence labels, tool versions
- [sources.md](sources.md): everything we cite
- [building.md](building.md): requirements, base ROM, build targets,
  repository layout
- [assets.md](assets.md): extracting graphics, palettes, metasprites, DMC
  samples, scenario maps and tile animations; building CHR ROM from the
  extracted graphics

## ROM and hardware

- [leads.md](leads.md): things noticed in the code that still need checking
- [dead-code-check.md](dead-code-check.md): never-run code watched in the
  emulator over about 5.9 million frames of play
- [rom-layout.md](rom-layout.md): iNES header, MMC5 setup, vectors, RAM
  signature, far calls, PRG bank windows

## Banks

- [bank00.md](bank00.md): the sound driver (music, sound effects,
  requests) and the banner titles
- [bank01.md](bank01.md): the front end (menu state machine, keyboard text)
- [bank02.md](bank02.md): banner CHR banks, disaster icons
- [bank03.md](bank03.md): banner screen, save RAM checksum, loading a
  saved city
- [bank04.md](bank04.md): banner screen helpers
- [bank05.md](bank05.md): moving sprites, the cursor sprite, graphics by era
- [bank06.md](bank06.md): helpers for bank `$09`
- [bank07.md](bank07.md): title screen, save-erase combination, helpers for
  bank `$09`
- [bank08.md](bank08.md): metasprite data and its format
- [bank09.md](bank09.md): menu screens, big-endian jump tables, PRG RAM bank
  switch
- [bank0A.md](bank0A.md): city evaluation, budget, power, new-game
  setup, messages, and sound effects in its last 2 KiB
- [bank0B.md](bank0B.md): the simulation thread: main loop, city map,
  map cursor, low-resolution maps
- [bank0C.md](bank0C.md): main-thread mode dispatch
- [bank0D.md](bank0D.md): main-thread helpers, sound request stubs
- [bank0E.md](bank0E.md): DMC samples
- [bank0F.md](bank0F.md): the fixed bank: boot, NMI/IRQ, the two threads,
  update queues, graphics helpers, controllers, math
