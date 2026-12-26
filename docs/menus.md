# Menus and screens that can be reached

| Screen | How to reach it | Code | Tag |
|---|---|---|---|
| LEVEL SELECT: EASY, NORMAL, HARD, MVS | home console only (`$10FD82` = 0), after Start; writes the difficulty in `$10FD8C` | `$004942` | C, forced (AES flag written in the MVS run) |
| PAUSE! | P1 or P2 Select during play, when `$10E000` bit 4 is 0 | `$000916` | I (three tries to force Select in MAME did not pause; the paused state itself was seen by holding `$104011`) |

The service menu of the system ROM is not listed: it is not the game's.
