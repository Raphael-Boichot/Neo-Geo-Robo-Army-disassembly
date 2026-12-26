# Neo Geo disassembly, shared kit. The game is described in game.json (written by tools/intake.py).
# Put your own dumps in roms/ (git-ignored); see HOW_TO_DISASSEMBLE.md.
PY ?= python3

.PHONY: all roms-check source check hidden stats missed ram-access relocate cover m1-source m1-check music \
	gfx-source gfx-check samples-source samples-check ngcd-files consistency

all: check

# SHA-1 of every input file
roms-check:
	sha1sum -c roms.sha1

build/prom.mame: game.json $(wildcard roms/mvs/*)
	$(PY) tools/build.py prom

# regenerate src/ from the dump and symbols/ (OVERWRITES src/)
source: build/prom.mame
	$(PY) tools/gen_source.py $< src tools/hints.txt

# rebuild the P ROMs and compare them with the dumps
check:
	$(PY) tools/build.py program

# candidates for debug switches, hidden menus and button codes
hidden: build/prom.mame
	$(PY) tools/hidden.py $< build/hidden.md

stats: build/prom.mame
	$(PY) tools/stats.py $< src coverage

# code that ran in MAME and that the tracer missed
missed: build/prom.mame
	$(PY) tools/missed.py $< coverage

ram-access:
	$(PY) tools/ram_access.py src build/ram_access.csv build/ram_map.csv

# test build with every module moved
relocate:
	$(PY) tools/relocate.py src build/reloc

# long MAME job, no attention needed
cover: build/prom.mame
	$(PY) tools/mame.py cover

m1-source:
	$(PY) tools/gen_m1.py $$($(PY) tools/config.py sound.rom roms/mvs/) m1/names.csv m1/m1.asm
m1-check:
	$(PY) tools/build.py sound
music:
	$(PY) tools/music.py $$($(PY) tools/config.py sound.rom roms/mvs/) docs/music_table.md

gfx-source:
	$(PY) tools/gfx.py extract roms/mvs build/gfx
gfx-check:
	$(PY) tools/gfx.py build build/gfx build/gfx_rom
	$(PY) tools/build.py compare build/gfx_rom $$(ls build/gfx_rom)

samples-source:
	$(PY) tools/samples.py extract roms/mvs m1/samples.csv build/samples
samples-check:
	$(PY) tools/samples.py build m1/samples.csv build/samples build/samples_rom
	$(PY) tools/build.py compare build/samples_rom $$(ls build/samples_rom)

# Neo Geo CD part: wait for the owner's go (all games start it together)
ngcd-files: roms/ngcd/track01.bin
	$(PY) tools/ngcd_extract.py $< build/ngcd/files build/ngcd/files.csv

consistency: build/prom.mame
	$(PY) tools/check_repo_consistency.py --roundtrip
