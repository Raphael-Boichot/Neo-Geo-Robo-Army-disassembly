# How to disassemble this game

The method is in [SKILL.md](SKILL.md), the status in [ROADMAP.md](ROADMAP.md).

## 1. Install

```sh
sudo apt-get install -y binutils-m68k-linux-gnu mame python3-pil python3-numpy z80asm
pip install capstone
```

## 2. Dumps (never in git)

`python3 tools/intake.py <MAME set> <zip or folder> [track01.bin]` compares your dumps with MAME's list, unpacks them in `roms/` and writes `game.json`.
For the MAME runs, put the set and `neogeo.zip` in `mame/roms/`. `roms/`, `build/` and `mame/` are git-ignored.

## 3. Commands

| Command | What it does |
|---|---|
| `make source` | traces the program and writes `src/` (overwrites it) until the rebuild is identical |
| `make check` | assembles `src/` and compares the P ROMs with the dumps |
| `make hidden` | candidates for debug switches, menus and codes, in `build/hidden.md` |
| `python3 tools/mame.py probe 100001` | one MAME run per bit of a switch byte, pictures side by side |
| `make cover`, `make missed`, `make stats` | what ran in MAME, what the tracer missed, counts |
| `make ram-access`, `make relocate` | who uses each RAM address, test build with every module moved |
| `python3 tools/sound_setup.py`, then `make m1-source m1-check music` | sound program and list of tunes |
| `make gfx-source gfx-check`, `make samples-table samples-source samples-check` | graphics and samples, and back |
| `python3 tools/shared_code.py GAME=FOLDER GAME=FOLDER ...` | routines that the games share |
| `make consistency` | figures, names, links, no SNK file tracked, fresh source |

Names go in `symbols/*.csv`, corrections of the tracer in `tools/hints.txt`, settings in `game.json` (keys in `tools/config.py`).
