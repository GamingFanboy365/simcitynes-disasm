# SimCity (NES prototype) disassembly - build with cc65 (ca65 + ld65).
#
#   make           build build/simcity.nes and check it matches the original
#   make progress  recount disassembly progress and update README.md
#   make assets    (re)extract graphics, palettes, metasprites, samples and maps
#                  from the base ROM into assets/ (done automatically if missing)
#   make clean     remove build/

BASEROM  := baserom/simcity.nes
ROM      := build/simcity.nes
CFG      := cfg/simcity.cfg

CA65     ?= ca65
LD65     ?= ld65
PYTHON   ?= python3

SRCS     := $(wildcard src/*.s)
OBJS     := $(patsubst src/%.s,build/%.o,$(SRCS))
INCS     := $(wildcard include/*.inc)
ASSETS   := assets
CHR_BIN  := build/chr.bin
CHR_SRC  := $(wildcard $(ASSETS)/chr/*.png) $(wildcard $(ASSETS)/chr/*.bin)

.PHONY: all verify check-baserom progress assets clean

all: verify

check-baserom:
	@test -f $(BASEROM) || { echo "Missing $(BASEROM): put your copy of the ROM there (see README)."; exit 1; }
	@sha1sum -c --quiet baserom.sha1 || { echo "$(BASEROM) is not the expected ROM (see README)."; exit 1; }

build/%.o: src/%.s $(INCS) | build check-baserom
	$(CA65) -g -U -I include --bin-include-dir . -o $@ $<

# CHR ROM is built from the extracted PNG pages, so edited graphics end up in
# the ROM. The pages themselves come from the base ROM and are not committed.
$(ASSETS)/.extracted: | check-baserom
	$(PYTHON) tools/assets/extract.py --out $(ASSETS)
	@touch $@

assets: check-baserom
	$(PYTHON) tools/assets/extract.py --out $(ASSETS)
	@touch $(ASSETS)/.extracted

$(CHR_BIN): $(ASSETS)/.extracted $(CHR_SRC) tools/assets/build_chr.py | build
	$(PYTHON) tools/assets/build_chr.py --assets $(ASSETS) $@

build/chr.o: $(CHR_BIN)

$(ROM): $(OBJS) $(CFG)
	$(LD65) -C $(CFG) -o $@ -m build/simcity.map -Ln build/simcity.lbl --dbgfile build/simcity.dbg $(OBJS)

verify: $(ROM)
	@$(PYTHON) tools/assets/extract.py --check-labels build/simcity.lbl >/dev/null
	@sha1sum -c --quiet simcity.sha1 && echo "OK: $(ROM) matches the original."

progress:
	$(PYTHON) tools/progress.py --update README.md

build:
	mkdir -p build

clean:
	rm -rf build
