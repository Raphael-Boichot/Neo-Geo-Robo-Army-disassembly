# Roadmap

Levels: see [SKILL.md](SKILL.md). `done` only when the test holds in full.

| ROM | L0 | L1 | L2 | L3 | L4 | L5 | L6 |
|---|---|---|---|---|---|---|---|
| P (68000) | done | not started | partial: 33657 instructions traced, 5 computed jumps open (`$1454`, `$1462`, `$2298`, `$3254`, `$5030`), 28 orphan entries, no coverage run | not started | | | |
| M1 (Z80) | not started | | | | | | |
| S1, C (graphics) | not started | | | | | | |
| V (samples) | not started | | | | | | |
| Neo Geo CD | waits for the owner's go | | | | | | |

## Left on purpose

Closed subjects and what remains in each, one line each (stop rule of SKILL.md).

## Next, when the owner says go

- Steps 1 to 4 of SKILL.md are finished. Hidden features: [debug_switches.md](docs/debug_switches.md), [menus.md](docs/menus.md), [codes.md](docs/codes.md).
- Step 5: the tracer reads `$7010-$70DC` (palette editor) as data: it needs an `entry` hint.
- Step 9: the sound driver is "Ver 2.0a by MAKOTO", which `gen_m1.py` and `music.py` do not read yet.
