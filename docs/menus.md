# Menus and screens that can be reached

What a player or an operator reaches in at least one mode, home (AES) or arcade (MVS).

| Screen | Mode | How to reach it | Code | Tag |
|---|---|---|---|---|
| LEVEL SELECT: EASY, NORMAL, HARD, MVS | AES (`$10FD82` = 0) | after Start; writes the difficulty in `$10FD8C` | `$004942` | C, forced (AES flag written in the MVS run) |
| PAUSE! | not limited to one mode by the game's own test | P1 or P2 Select during play, when `$10E000` bit 4 is 0 | `$000916` | I (three tries to force Select in MAME did not pause; the paused state itself was seen by holding `$104011`) |
| Memory card, load (DATA LOAD OK) | AES and MVS | at the start of a game, with a card that holds data of this game | `$0044A2`, `$0045F8` | I |
| Memory card, save (DATA SAVE OK) | AES and MVS | after the continue countdown, with a card inserted | `$00467A`, `$004748` | I |
| HOW TO PLAY | AES and MVS | before the first stage; B skips it, and so does the operator's setting `$10FD8B` | `$004BFC` | I |

The service menu of the system ROM is not listed: it is not the game's.
