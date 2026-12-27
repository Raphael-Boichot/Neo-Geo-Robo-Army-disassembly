# Roadmap

Levels: see [SKILL.md](SKILL.md). `done` only when the test holds in full.

| ROM | L0 | L1 | L2 | L3 | L4 | L5 | L6 |
|---|---|---|---|---|---|---|---|
| P (68000) | done | not started | done: 34741 instructions traced, no unresolved computed jump, nothing executed outside the trace; 28594 (82.3 %) seen running, 14 of the 20 runs forced | partial: 273 of 5922 labels named, 5649 automatic; 113 RAM addresses named | | | |
| M1 (Z80) | not started | | | | | | |
| S1, C (graphics) | not started | | | | | | |
| V (samples) | not started | | | | | | |
| Neo Geo CD | waits for the owner's go | | | | | | |

## Left on purpose

Closed subjects and what remains in each, one line each (stop rule of SKILL.md).

## Next, when the owner says go

- Steps 1 to 6 of SKILL.md are finished, step 7 in part. Hidden features: [debug_switches.md](docs/debug_switches.md), [menus.md](docs/menus.md), [codes.md](docs/codes.md).
- Kit version 5. Step 7 is done for the main routines only (owner's choice): hidden features, main loop, game states, interrupts, pads and the most-called
  routines, with their RAM. Enemies, bosses and objects of the stages are named from the GameFAQs guide.
  Left automatic on purpose: small labels and what [game_terms.md](docs/game_terms.md) lists as not matched.
- Next is the rest of step 7 or step 8, when the owner says go.
- Uncalled routines still in data (part 9 of `make hidden`): `$002C4C`, `$002C6E`, `$002C90`, `$01750A`.
- Step 9: the sound driver is "Ver 2.0a by MAKOTO", which `gen_m1.py` and `music.py` do not read yet.

## Trace (step 5)

- The five computed jumps left by the first trace are two- and three-level tables and an unrolled loop: see the reasons in `tools/hints.txt`.
- Coverage: the 6 runs of `make cover` stay in the first stages (12780 instructions). The 14 files `coverage/stageNN_forced.txt` are bots of 24000 frames
  with `POKES_AT=2600 POKES=10E000=6,10E056=N COIN_AT=2700 START_AT=2900 SEED=N+10 P2=N%2`: invincible, energy full, stage N (0 to 13) held.
- 23 pieces of code (`make hidden`, part 5) are kept as code but nothing calls them and none ran: left as they are. The largest are `$00C3CA`,
  `$000AF2`, `$000BE0` (unrolled video memory writes), `$015A90` and `$0034CC`.
- 6147 traced instructions were not seen running. Not pursued: they are inside the trace, so no hint is missing for them.
