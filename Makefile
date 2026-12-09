# SimCity (NES prototype) disassembly - build with cc65 (ca65 + ld65).
#
#   make           build build/simcity.nes and check it matches the original
#   make progress  recount disassembly progress and update README.md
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

.PHONY: all verify check-baserom progress clean

all: verify

check-baserom:
	@test -f $(BASEROM) || { echo "Missing $(BASEROM): put your copy of the ROM there (see README)."; exit 1; }
	@sha1sum -c --quiet baserom.sha1 || { echo "$(BASEROM) is not the expected ROM (see README)."; exit 1; }

build/%.o: src/%.s $(INCS) | build check-baserom
	$(CA65) -g -U -I include --bin-include-dir . -o $@ $<

$(ROM): $(OBJS) $(CFG)
	$(LD65) -C $(CFG) -o $@ -m build/simcity.map -Ln build/simcity.lbl --dbgfile build/simcity.dbg $(OBJS)

verify: $(ROM)
	@sha1sum -c --quiet simcity.sha1 && echo "OK: $(ROM) matches the original."

progress:
	$(PYTHON) tools/progress.py --update README.md

build:
	mkdir -p build

clean:
	rm -rf build
