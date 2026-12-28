---
name: neogeo-game-disassembly-kit
description: Use when starting or continuing the disassembly of a Neo Geo game (cartridge, then CD) with the shared kit - order of work, stop rule, hidden features, levels, traps.
---

# Neo Geo game disassembly with the shared kit

Kit version 9 (2026-12-28, with the corrections made during step 9 and the source of banked program ROMs).

The kit is a starter folder: tools, Makefile, BIOS names, guides. It was merged from King of the Monsters 2 (the model for structure) and Sengoku 2.
Its tools are the same in every repository; what belongs to one game is only in `game.json`, `symbols/`, `tools/hints.txt`, `m1/` and an optional
`tools/layout_game.py`. If the kit is not in the repository or in the project's files, ask the owner for `neogeo-kit.zip`: do not write the tools again.

## Rules of the owner

- **No push without the owner's order**, given directly or relayed by the coordinator. Commit locally; pushes go in batches.
- **All games move together.** Stop at the end of the cartridge part. The Neo Geo CD part waits for the owner's go.
- **Hidden features come first**: debug switches, unused menus, codes.
- **Save tokens, not time.** Prefer a long script in the background that prints ten lines to many short looks. Never print a listing to read it whole.
- Never commit ROMs, CD files, rebuilt images, samples or tile sheets taken whole from the ROMs: they are SNK's.
- Never disassemble the UniBIOS (its author's wish): no code, label or comparison from it. Naming it is fine.

## Stop rule (no endless verification)

1. Work in batches of 50 to 150 names, read from the code and tagged I. Do not start MAME for one name.
2. At the end of a batch: one `make source check`, one coverage run (`make cover`). Names whose first instruction ran and whose code was read become C.
3. **One forced pass per batch at most**, for what matters: a hidden feature, a page of `docs/`. A name still I after it stays I. That is a finished state.
4. The same check is not run again unless a file it depends on changed. After a failure, run again only what failed.
5. When two passes in a row change fewer than 10 names, the subject is closed: write what is left in `ROADMAP.md` and go on.
6. Never open a new pass on finished work without asking the owner.

## Order of work

| Step | Command | Done when |
|---|---|---|
| 1. Identify the dumps | `python3 tools/intake.py <set> <zip> [track01.bin]` | `game.json`, `roms.sha1` and `docs/intake.md` written, its "To check" list settled |
| 2. First source | `make source check` | every P ROM says OK |
| 3. Hidden features, first look | `make hidden` | each candidate of `build/hidden.md` read in the code |
| 4. See them | `python3 tools/mame.py probe 100001` (then the other bytes) | `docs/debug_switches.md`, `docs/menus.md`, `docs/codes.md` filled |
| 5. Trace | `make stats`, `make cover`, `make missed`, hints | no unresolved computed jump, nothing executed outside the trace |
| 6. Compare with the other games | `python3 tools/shared_code.py GAME=FOLDER GAME=FOLDER ...`, run by the coordinator until the first push | common routines take the known names (tag I, source in the note) |
| 7. Names | `python3 tools/common_names.py` once, then batches, `symbols/rom_names.csv`, `symbols/ram.csv` (`make ram-access`) | every routine and RAM address named |
| 8. Data | `symbols/data_layout.csv`, `symbols/pointers.csv`, `symbols/modules.csv` | every byte typed, `make doubtful` read, `make relocate` runs in MAME |
| 9. Sound, graphics, samples | `python3 tools/sound_setup.py`, `make m1-source m1-check music`, `make gfx-source gfx-check`, `make samples-table samples-source samples-check` | every ROM of the cartridge rebuilds; rows "no record" of `m1/samples.csv` listened to |
| 10. Reference | `docs/`, `make consistency` | 0 failed; tell the coordinator and wait |

Never edit `src/` by hand: `make source` overwrites it.

## Where names come from (step 7)

Look in this order and stop at the first source that answers. The code decides: a name from outside is a lead until the routine is read.

1. `tools/common_names.py`: header entries, interrupts, security code, and the routines that several games share. The eight games share very little
   code (developer sound test, a few mathematics and text routines), so do not search for more.
2. The owner's SP-S2 BIOS disassembly (github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly): `docs/game_contract.md` for what the system ROM asks from
   a game, `docs/games.md` for what each game calls, `symbols/ram.csv` and `docs/` for the BIOS RAM, credits, calendar and memory card. Finished: read only.
3. The NeoGeo Development Wiki (wiki.neogeodev.org) for everything general: hardware registers, BIOS calls and RAM, sprites, fix layer, palettes, memory card.
   Use the wiki's own names. Tag W, page in the note.
4. GameFAQs (gamefaqs.gamespot.com), the guides of the game itself, for what is particular to it: enemies, bosses, stages, weapons, moves, items, codes.
   Read the guide once, write its names in `docs/game_terms.md` with the link, and work from that file. Tag I until the routine is seen in MAME with that enemy
   or item on screen, then C. Take names and facts, never the text of a guide. The site refuses automatic
   reading: ask the owner to paste the guide, and go on meanwhile. No invented names.
5. Otherwise a name for what the code does (`Object_MoveLeft`), or the automatic label. Never the UniBIOS.

Style, the one of King of the Monsters 2, so that the repositories read alike:

- Program: `Subject_WhatItDoes`, each part with a capital: `Player_Jump`, `Boss3_Setup`, `Stage_LoadPalette`. British spelling.
- The same subject word in every game: `Game`, `Main`, `VBlank`, `Timer`, `Pad`, `Player`, `Enemy`, `Boss`, `Item`, `Stage`, `Obj`, `Sprite`, `Palette`, `Text`, `Math`,
  `Sound`, `Card`, `Title`, `Intro`, `Demo`, `Ending`, `HowToPlay`, `SoundTest`, `PalEdit`. A character with a name takes it as subject (`Maxima_Punch`).
- RAM: a letter for the size, then the name: `b` byte, `w` word, `l` long, `t` table or block (`bCoinSound`, `wPlayFrames`, `lScoreP1`, `tRanking`).
- A name already given is changed only when it breaks these rules, in one batch, never one by one.

## Levels, one line per ROM in ROADMAP.md

L0 identical rebuild. L1 every byte typed. L2 code traced and run in MAME. L3 names. L4 RAM and fields. L5 the program can be moved. L6 reference written.
Write `done` only when the test holds in full, else `partial: what is left, with a count`. Never one percentage for the game.

Tags: **C** read in the code and seen in MAME, **W** public reference, **I** inferred, **?** doubt. Add "forced" when it was made to happen.

## Hidden features: three separate lists

**What counts as hidden (owner's rule).** A feature that can be reached normally in at least one mode, home (AES) or arcade (MVS), is genuine, not hidden:
the pause with Select, the memory card, the level select of the home mode are genuine, even when the other mode never shows them. Hidden means reachable in
neither mode. Trace and document both branches: one program asks the BIOS which mode it runs in (`BIOS_MVS_FLAG`, `FORCE_AES` in MAME). Magician Lord is
the only game with two program ROMs: each one is judged on its own, so the story scene left in its MVS program is hidden there and genuine in the AES one.

- `docs/debug_switches.md`: a RAM byte or DIP switch that the finished game never sets. Both finished games clear `$100000` and `$100001`
  and only test them after; the bits do not mean the same in the two games, so never copy a meaning.
- `docs/menus.md`: menus and screens that a player or an operator can reach.
- `docs/codes.md`: button sequences that a player can enter.

For each: address of the test, what the code does, what a forced run showed, and how to reach it. A poke before frame 2600 stops the system ROM with
WORK RAM ERROR. In `probe`, a changed picture is a lead: a bot run can differ by timing alone, so read the code before writing an effect.

## Tracer

- `game.json` may stay as the intake tool wrote it. From nothing, the tracer found 99 % of King of the Monsters 2 and 76 % of Sengoku 2: the rest came
  from hints. Look first for a task spawner (a routine that receives the address of another one) and for tables of routine addresses.
- Give each hint a reason. `make missed` after a coverage run says where the next one is.
- `"immediates": "fields"` with `pointer_fields` is for games that keep routine addresses in object fields with `move.l #`, as Sengoku 2 does.
- A P2 above 1 MB is switched at `$200000`: the tracer reads only the linear part. Pulstar needs this work.
- Print the tracer's counts, not the listing.
- A spawner may take its routine in another register: `spawner ADDR a3`. A hint pays: look for `lea routine,aN` before a call whose target is still data.
- A game with two different programs (AES and MVS dumps, revisions): one folder per extra version, with its own `game.json`, `hints.txt`, `src/`... and a
  Makefile of four lines; the tools are shared (`GAME_DIR`, explained in `tools/config.py`). Intake: `GAME_DIR=$PWD/<folder> python3 tools/intake.py <set> <zip>`.
  Name the main program first, then `python3 tools/port.py <name> --names <folder>` carries the names over (entry in `"builds"` of `game.json`, see the top of
  `tools/port.py`). For small revisions that need no folder of their own, `make builds-source builds-check` writes `builds/<name>/` with a list of the changes.
- Compare the call sites of the AES and MVS programs when both exist: Magician Lord MVS holds a whole story scene that only the AES program calls.

## Traps

- A switch can be a byte of the ROM that only the development board could change (`$0000FF` = `$DB` in Magician Lord, Alpha Denshi): part 7 of
  `build/hidden.md` lists such tests, and `ROMPOKES=FF=DB` turns one on in MAME.
- 0 RAM candidates in `build/hidden.md` can mean another base register: Magician Lord holds `$100000` in a6 (`base_register`). Also check `state_field`.
- Many conflicts from the tracer can mean arguments written behind the calls: hints `inline` and `inlinetext`.
- GNU as turns `move.l #n,dN` into `moveq`: the generator keeps such lines as `dc.w`.
- An even long is not always an address: 16.16 speeds, BCD scores and colours look the same.
- An identical rebuild proves nothing about the labels. Only the moved build does.
- Runs of 52 to 64 `$FF` bytes can be table entries.
- MAME numbers the sprite tiles by its region, not by file: check once against a dump of `:cslot1:sprites` before you publish a sheet.
- Never call something unused from runs that were cut short, and look for two-player play too.
- A developers' tool may need a call or RAM that the cartridge does not have: `PATCH` and `ROMRAM` of `mame_run.lua` give them (forced).
- Spawn lists whose records start with a routine address: hint `records`. Part 8 of `build/hidden.md` lists code that the trace never reached.
- An empty log is not a result: look at a snapshot of the run. Check `COIN_AT` and `START_AT` of the bot on a snapshot first.
- Code that nothing calls (part 5 of `build/hidden.md`) is seen with `JUMPS` of `mame_run.lua`. Enter it in place of a subroutine called while
  a screen is being set up, not of a main loop state: the code around it must set bit 7 of `BIOS_SYSTEM_MODE` again.
- `probe` holds the bit until the end: a value that crashes the game shows WORK RAM ERROR after the watchdog reset. Read it as "crash".
- An entry that never ran can be a table of numbers read as code: repeated `ori` or `move.b (a0),d0` give it away. Close it with `data ADDR END`.
- Bots rarely leave the first stage. `cover_runs` in `game.json` adds runs that start at each stage and keep the life full (`POKES` with frames, `PATCH`): in
  Mutation Nation the share of code seen running went from 35 to 63 %.
- Debugger: numbers are hexadecimal, `a0` is the register (write `0A0`), a second breakpoint on the same address is ignored.
- MAME: one configuration folder per run; ROM read taps do not see instruction fetches.
- The identical rebuild never shows a number written as a label: a screen address ($7044), a score in BCD (70000), a speed ($400). Read the list of
  `make doubtful` and give each number the hint `number ADDRESS`. The moved program shows most of them, but not a label of the header, which does not move.
- `make relocate`: a program full to its last byte takes the room from its first free block; `unused_tail` in `game.json` lets leftover bytes at the end go.
- Sound: `sound_setup.py` installs the addresses and names of the driver, for the eight games. "Ver 2.0a by MAKOTO" (Robo Army, Last Resort,
  Mutation Nation) and "Ver 2.0 by Mr.Pac" (Pulstar, Cyber Lip) are earlier versions of the driver of King of the Monsters 2 and Sengoku 2
  ("Ver 3.0 by MAKOTO"). Magician Lord has a different one (Alpha Denshi, "Ver. 1.2"), whose music is stored as text.
- Sound command $02 plays tune $5F, the jingle of the NEO-GEO logo. The system ROM sends it for its logo screen (SP-S2, `$C1802E`) when the byte
  `$114` of the header is 0, as in the eight games: the jingle is genuine, never hidden, even when the game itself does not ask for it.
- Unused graphics (owner's rule): two sheets, drawn outside the game so that no background or sprite hides anything. `make unused` writes both from
  `symbols/unused_graphics.csv`: `docs/pictures/unused_raw.png` (tiles in ROM order, grey) and `docs/pictures/unused_colour.png` (assembled by their tilemap when
  one exists, in the palettes of the game). To find a palette: the one of the used pictures with the same tiles or next to them (tag C or I), else
  `python3 tools/unused_sheets.py palettes NAME LIST` and choose by eye (tag I or ?). Never give a chosen palette the tag C. Look at both sheets before the commit.
- `m1/m1.asm` is published, as in King of the Monsters 2: its tunes are read from `build/`, not written in it. Never commit `build/`, a whole tile sheet of
  `gfx.py`, a sample or a recording. `make consistency` looks for them in the files and in the older commits, because the repositories are public.
- Banked program ROM (Pulstar): `make bank-source bank-check`, with `bank_frames` in `game.json`.
- Samples: `samples-table` writes the cut from the records of the sound program. A row "no record" is sample data that no record holds: decode it
  (`build/samples/*.wav` needs a codec, so set A or B in the row first) and say whether it is a sound, filling or a leftover. Check that
  the 68000 never asks for a sound code before you call a sound unused.

## When something in a tool must change

Change it so that it works for every game (a new key in `game.json`, documented in `tools/config.py`), run it on your game, and tell the coordinator in one
line, so that the other games get the same file. Do not keep a private copy.
