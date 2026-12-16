#!/bin/sh
# Regenerates src/bank0A.s and src/bank00.s from the base ROM with da65.
# The two banks refer to each other's labels, so run this twice after
# renaming anything, with a `make` in between, so each import sees the
# other bank's exported names in build/simcity.lbl.
# This overwrites both source files.
set -e
cd "$(dirname "$0")/.."
mkdir -p build
T="python3 tools/trace6502.py --quiet"

# Bank $0A, first 6 KiB at $A000
$T --bank 0A --base A000 --farcall E797 --farcall E801 \
   --entries tools/trace/bank0A.entries --split B0BB:B0D6:27 --words B232:16 \
   --data B800-BFFF --known --names tools/trace/bank0A.names \
   --part 0:1800 --info build/b0a.info >/dev/null
da65 -i build/b0a.info -o build/b0a.s
# Bank $0A, last 2 KiB at $8000 (offset $1800 = $9800)
$T --bank 0A --base 8000 --entries tools/trace/bank0A_sound.entries \
   --data 8000-97FF --known --names tools/trace/bank0A_sound.names \
   --names tools/trace/bank00.names --part 1800:800 --info build/b0a_snd.info >/dev/null
da65 -i build/b0a_snd.info -o build/b0a_snd.s
python3 tools/import_bank.py --bank 0A --base A000 --size 1800 --listing build/b0a.s \
   --out src/bank0A.s --title "Simulation: evaluation, budget, power, messages."
python3 tools/import_bank.py --bank 0A --base 9800 --size 800 --listing build/b0a_snd.s \
   --out src/bank0A.s --segment BANK0A_SOUND --append --export

# Bank $00 at $A000
$T --bank 00 --base A000 --farcall E797 --farcall E801 \
   --entries tools/trace/bank00.entries --data A41F-A423 --data A4A9-A4AE \
   --known --names tools/trace/bank00.names --names tools/trace/bank0A_sound.names \
   --info build/b00.info >/dev/null
da65 -i build/b00.info -o build/b00.s
python3 tools/import_bank.py --bank 00 --base A000 --listing build/b00.s \
   --out src/bank00.s --title "Sound driver and banner titles." --export
python3 tools/localize_labels.py src/bank0A.s src/bank00.s
python3 tools/link_names.py src/bank0A.s src/bank00.s
python3 tools/apply_fixups.py src/bank0A.s src/bank00.s
