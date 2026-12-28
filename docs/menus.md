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

## What the Japanese manual adds

Facts from the manual of the home cartridge (SNK, 1991), compared with the code.

| Subject | Manual | Code |
|---|---|---|
| Level MVS | the setting of the arcade, between NORMAL and HARD | **differs**: the table `$004AFC` gives EASY 1, NORMAL 4, HARD 7, MVS 4, so MVS and NORMAL write the same value in `$10FD8C`. The number of the choice (`$1062D2`) is only read by the menu itself (C) |
| Continue | 3 for each player, after that a player cannot join either | home mode starts with 4 credits, the first game and 3 continues (`$002138`) (I) |
| Save | YES and A when the continue countdown has ended | agrees with the table above |
| Load | after the choice of the level, YES and A | agrees with the table above |
| Place of the restart | at the boss when saved at the boss, else at the start of the area | the card screen writes AREA or AREA BOSS from the stage number (`$004624`) (C) |
| Pause | Select | agrees with the table above; the manual describes the home console |
