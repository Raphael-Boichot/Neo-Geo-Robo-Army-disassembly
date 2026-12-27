# Debug switches

RAM bytes and DIP switches that the finished game tests and never sets, in home (AES) and in arcade (MVS) mode. What one of the two modes shows normally is not hidden. Menus are in [menus.md](menus.md), button codes in [codes.md](codes.md).

`$10E000` and `$10E001` are the start of the backup RAM block named in the header (`$10E`). The game clears both at start (`$0008B2`), after that it only
tests them; the one exception is bit 6 of `$10E001`, which clears itself. Forced runs: MAME `roboarmy`, Europe system ROM, byte held from frame 2600.

| Address | Bit | Tested at | Effect (read in the code) | Forced run | Tag |
|---|---|---|---|---|---|
| `$10E000` | 0 | `$0008F4` | writes `$3A0011` (darken) when the frame's work begins, `$0009D6` writes `$3A0001` when it ends: the dark part of the picture is the CPU load | top part of the picture darker | C, forced |
| `$10E000` | 1 | `$00892E` | enemy attacks skip the hit on both players: invincible | the run diverges, the player goes further | C, forced |
| `$10E000` | 2 | `$007832` | writes 10 in the energy of both players (`$1000D3`, `$1001D3`) every frame: energy always full | life bar stays full | C, forced |
| `$10E000` | 3 | `$00784A` | prints the scroll position X and Y (`$104044`, `$104048`) in hexadecimal | numbers at the bottom left | C, forced |
| `$10E000` | 4 | `$00090A`, `$001778` | Select no longer pauses: it opens the sound test (below) | SOUND MODE / SOUND CODE shown | C, forced |
| `$10E000` | 5 | nowhere | none found | no change | I |
| `$10E000` | 6 | `$01747C` | stops the two timers that send three objects of type `$B5` at slow players (1200 frames without scrolling, 7200 frames in half of the stages) | no change in 1800 frames, too short to show it | I |
| `$10E000` | 7 | nowhere | none found | no change | I |
| `$10E001` | 4 | `$002D5C` | hexadecimal view of the object of player 2 (`$100100`, 64 bytes; holding D of player 1 adds `$40`, D of player 2 adds `$80`) | grid of numbers | C, forced |
| `$10E001` | 5 | `$002D48` | the same for player 1 (`$100000`) | grid of numbers | C, forced |
| `$10E001` | 6 | `$002D2E` | clears the text layer once, then clears itself | texts disappear | C, forced |
| `$10E001` | 7 | `$002CB2` | type of the 64 objects and three counters. Needs also the text `1str` at `$10FE80`, where the system ROM keeps its development mode mark | grid of numbers with both set, nothing with the bit alone | C, forced |
| `$104098` | any | `$000950` | stage select while the game is paused: `$000EE6` prints STAGE n, Up and Down change `$10E056` (0 to 12) and the stage is loaded again. Only ever cleared (`$00096A`) | STAGE 1, later STAGE 7 with its scenery (pause flag `$104011` also held) | C, forced |

## Sound test (`$0017E8`)

Opened by P1 Select with bit 4 of `$10E000`. Up, Down, Left and Right change the code, C goes through NORMAL, PCM A, PCM B, CLEAR and FADE, A plays,
Select leaves. The game is stopped meanwhile. The buttons are read in the code; the forced run shows the screen, the mode and the code changing.

The other program dump of the set (`roboarmya/032-epr.p1`) differs only by this: the call `jsr $001A38` at `$000F3A`, which reads the buttons and the timer
interrupt for the sound test, is replaced by three `nop`. The sound test cannot open in that version (read by comparing the files, not run).

## Development tools that nothing calls

| Code | What it is | Forced run | Tag |
|---|---|---|---|
| `$007010` | palette editor for the pause: PAL, CODE, R, G, B, RGB, written straight in the palette RAM. No call and no pointer to it was found | drawn over the paused game when entered by a jump | C, forced |
| `$003D72` | main state `$11`: plays a stage with real pads and records them in `$10E0D4` and `$10E4D4` for the demo. No code sets that state | the stage starts and is playable | C, forced |

Main states `$C` and `$D` (`$003F0A`) play the demos back from `$06E602`. The text ENDING DA! at `$006D6E` is entry 3 of the table at `$006D48`; no code asking for it was found (I).
On a home console (`$10FD82` = 0) with `1str` at `$10FE80`, `$000800` fills the work RAM with `$12345678` at start, to find variables used before they are set (I, not run).
