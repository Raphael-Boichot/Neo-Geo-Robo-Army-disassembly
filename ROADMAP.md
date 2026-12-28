# Roadmap

Levels: see [SKILL.md](SKILL.md). `done` only when the test holds in full.

| ROM | L0 | L1 | L2 | L3 | L4 | L5 | L6 |
|---|---|---|---|---|---|---|---|
| P (68000) | done | partial: all data typed (298128 bytes counted as data) except 220 bytes in 10 blocks | done: 34741 instructions traced, no unresolved computed jump, nothing executed outside the trace; 28594 (82.3 %) seen running, 14 of the 20 runs forced | partial: 273 of 6646 labels named, 6373 automatic; 113 RAM addresses named | | partial: all 56 modules after `header.s` moved by 16 bytes or more; demo, two-player play and the 14 areas look the same as the original in MAME (14 pictures a run). Not tried: home mode, How to Play, ending, hidden tools | |
| M1 (Z80) | done | partial: 86 names, tables as bytes; the tunes read 30992 bytes and stop on none | done by the trace: 5225 instructions, 83 of them not referenced | partial: 86 of 527 labels named | | | |
| S1, C (graphics) | done | partial: sprite tiles compared with all the maps, fix layer only looked at | | | | | |
| V (samples) | done | done: 190 samples cut; 2 pieces without a record | | | | | |
| Neo Geo CD | waits for the owner's go | | | | | | |

## Left on purpose

Closed subjects and what remains in each, one line each (stop rule of SKILL.md).

## Next, when the owner says go

- Steps 1 to 6 of SKILL.md are finished, step 7 in part. Hidden features: [debug_switches.md](docs/debug_switches.md), [menus.md](docs/menus.md), [codes.md](docs/codes.md).
- Step 7 is done for the main routines only (owner's choice): hidden features, main loop, game states, interrupts, pads and the most-called
  routines, with their RAM. Enemies, bosses and objects of the stages are named from the GameFAQs guide.
  Left automatic on purpose: small labels and what [game_terms.md](docs/game_terms.md) lists as not matched.
- Step 8 (data) is done for the program. Tables: `symbols/data_layout.csv`, `symbols/pointers.csv`; files: `symbols/modules.csv`;
  record kinds of this game: `tools/layout_game.py`.
- Kit version 8. Step 9 is done: [sound.md](docs/sound.md), [music_table.md](docs/music_table.md), [unused.md](docs/unused.md). `tools/sample_table.py` was changed here:
  the key "voices" of the sound settings gives the number of ADPCM-B records, because the bytes behind them look like a record.
- Left from step 9: names of the other labels of the sound program, unused tiles of the fix layer, listening to the samples of `docs/unused.md`.
- Next is step 10, or the rest of step 7, when the owner says go.
- Uncalled routines still in data (part 9 of `make hidden`): `$002C4C`, `$002C6E`, `$002C90`, `$01750A`.

## Trace (step 5)

- The five computed jumps left by the first trace are two- and three-level tables and an unrolled loop: see the reasons in `tools/hints.txt`.
- Coverage: the 6 runs of `make cover` stay in the first stages (12780 instructions). The 14 files `coverage/stageNN_forced.txt` are bots of 24000 frames
  with `POKES_AT=2600 POKES=10E000=6,10E056=N COIN_AT=2700 START_AT=2900 SEED=N+10 P2=N%2`: invincible, energy full, stage N (0 to 13) held.
- 23 pieces of code (`make hidden`, part 5) are kept as code but nothing calls them and none ran: left as they are. The largest are `$00C3CA`,
  `$000AF2`, `$000BE0` (unrolled video memory writes), `$015A90` and `$0034CC`.
- 6147 traced instructions were not seen running. Not pursued: they are inside the trace, so no hint is missing for them.

## Data left raw (step 8)

- No traced code uses these 220 bytes: `$00220C-$002211`, `$002C4C-$002CA3`, `$00B0CC-$00B0CD`, `$012972-$0129A7`, `$014E2A-$014E31`,
  `$01664E-$01664F`, `$01750A-$01750B`, `$017510-$01753F`, `$02411C-$02411D`, `$02768E-$027695`.
- Not seen read in 17 MAME runs (arcade mode, Europe BIOS only): some texts of the How to Play screens, copyright lines, big texts,
  palette sets 6, 15 and 29, and many appearance scripts. This does not show that they are unused: home mode and the other countries were not run.
