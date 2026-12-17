"""Reading the base ROM, and where its asset tables are.

Addresses are CPU addresses in the bank where the code reads them. `make`
checks every one against the linker's label file (extract.py --check-labels),
so they can't drift from the source.
"""

import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
BASEROM = ROOT / "baserom" / "simcity.nes"

HEADER = 0x10
PRG_SIZE = 0x20000
CHR_SIZE = 0x20000

# Where each PRG bank is mapped when the tables below are read.
BANK_BASE = {0x01: 0xA000, 0x02: 0xA000, 0x05: 0x8000, 0x06: 0x8000, 0x08: 0x8000, 0x0C: 0x8000, 0x0D: 0xA000,
             0x0E: 0xC000, 0x0F: 0xE000}

# name: (bank, address, size in bytes)
TABLES = {
    "BgPalettes":      (0x0F, 0xFBF8, 20 * 16),
    "SpritePalettes":  (0x0F, 0xFD38, 12 * 16),
    "MetaspritePtrLo": (0x0F, 0xEEC7, 169),
    "MetaspritePtrHi": (0x0F, 0xEF70, 169),
    "MapChrBank":      (0x01, 0xB188, 9),
    "MapChrAddrLo":    (0x01, 0xB191, 9),
    "MapChrAddrHi":    (0x01, 0xB19A, 9),
    "MapPairsLo":      (0x01, 0xB1A3, 9),
    "MapPairsHi":      (0x01, 0xB1AC, 9),
    "CityNameOffsets": (0x01, 0xAEFE, 9),
    "CityNames":       (0x01, 0xAF07, 0x40),
    "EraChrBanks":         (0x05, 0x8D31, 4),
    "MoverFrameTablePtrs": (0x05, 0x8D35, 6 * 2),
    "Mover4ChrBanks":      (0x05, 0x9D51, 4),
    "Mover4ChrBanksAlt":   (0x05, 0x9D55, 4),
    "Mover4TurnChrBanks":  (0x05, 0x9D59, 8),
    "Mover4FramePtrs":     (0x05, 0x9DB4, 8 * 2),
    "MonthPalettes":       (0x0C, 0x9FE2, 12),
    "MenuBgPalettes":      (0x06, 0x8390, 8),
    "MapBgPalettes":       (0x06, 0x8398, 13),
    "MenuSpritePalettes":  (0x06, 0x80B0, 8),
    "PartAnchorOffsets":   (0x0C, 0x9EEC, 15),
    "TileGfxPtrLo":        (0x0D, 0xB884, 255),
    "TileGfxPtrHi":        (0x0D, 0xB983, 255),
    "AnimTiles60":         (0x0D, 0xACBF, 9 * 8),
    "AnimTiles61":         (0x0D, 0xAD07, 9 * 8),
    "AnimTiles71":         (0x0D, 0xAD4F, 9 * 4),
    "AnimTiles72":         (0x0D, 0xAD73, 9 * 4),
    "AnimTiles63":         (0x0D, 0xAD97, 9 * 8),
    "AnimTiles41":         (0x0D, 0xAE0B, 4 * 8),
    "AnimTiles42":         (0x0D, 0xAE47, 4 * 8),
    "AnimTiles43":         (0x0D, 0xAE83, 4 * 8),
    "AnimTiles44":         (0x0D, 0xAEBF, 4 * 8),
    "AnimTiles45":         (0x0D, 0xAEFB, 4 * 8),
    "AnimTiles46":         (0x0D, 0xAF37, 4 * 8),
    "AnimTiles47":         (0x0D, 0xAF73, 4 * 8),
    "AnimTiles48":         (0x0D, 0xAFAF, 4 * 8),
    "RoadAnimTiles":       (0x0D, 0xB15F, 15 * 2 * 4 * 2),
    "AnimTilesBE":         (0x0D, 0xB24F, 16 * 2 * 2),
    "AnimTilesB3":         (0x0D, 0xB28F, 2 * 4 * 2),
}

# CHR ROM: 4 KiB pages $00-$19 are tile graphics; $1A000 to the end holds the
# packed scenario maps (read through PPUDATA by LoadScenarioCity), then $FF.
CHR_GFX_END = 0x1A000


class Rom:
    def __init__(self, path=BASEROM):
        data = pathlib.Path(path).read_bytes()
        if len(data) != HEADER + PRG_SIZE + CHR_SIZE:
            raise SystemExit(f"{path}: unexpected size {len(data)}")
        self.header = data[:HEADER]
        self.prg = data[HEADER:HEADER + PRG_SIZE]
        self.chr = data[HEADER + PRG_SIZE:]

    def offset(self, bank, addr):
        base = BANK_BASE[bank]
        if not base <= addr < base + 0x2000:
            raise ValueError(f"${addr:04X} is outside bank ${bank:02X}'s window")
        return bank * 0x2000 + addr - base

    def read(self, bank, addr, size):
        o = self.offset(bank, addr)
        return self.prg[o:o + size]

    def table(self, name):
        bank, addr, size = TABLES[name]
        return self.read(bank, addr, size)
