# Neo Geo Robo Army disassembly, MVS and NGCD versions
## Work in progress

_Disclaimer: No original SNK copyrighted material is included in this repository. The GNU General Public License v3.0 applies exclusively to the disassembly methods, tools, and original interpretations or reconstructions of the code logic provided for explanatory and educational purposes. It does not grant any rights over the original SNK intellectual property._

This is part of a disassembly series of games I've been grinding for years on AES, MVS or NGCD. I know them sufficiently to guide the disassembly. The entry point was the [disassembly of the Neo Geo sp-s2 MVS bios](https://github.com/Raphael-Boichot/Neo-Geo-sp-s2-bios-disassembly), which is generic enough to understand low level interactions of game with the various bioses of the system. All the games disassembled here have a special significance for me, the list is closed, there won't be any other game I will put effort on. The series comprises:
- [disassembly of NGH-005 Magician Lord](https://github.com/Raphael-Boichot/Neo-Geo-Magician-Lord-disassembly) (my beloved first AES game, punish me more!)
- [disassembly of NGH-010 Cyber Lip](https://github.com/Raphael-Boichot/Neo-Geo-Cyber-Lip-disassembly) (the first Neo Geo AES game I ever played)
- [disassembly of NGH-014 Mutation Nation](https://github.com/Raphael-Boichot/Neo-Geo-Mutation-Nation-disassembly) (my first NGCD game)
- [disassembly of NGH-024 Last Resort](https://github.com/Raphael-Boichot/Neo-Geo-Last-Resort-disassembly) (game that I consider as one on the best shmup of all times, grinded on MVS and NGCD)
- [disassembly of NGH-032 Robo Army](https://github.com/Raphael-Boichot/Neo-Geo-Robo-Army-disassembly) (my second AES game, grinded on AES and arcade)
- [disassembly of NGH-037 Crossed Swords](https://github.com/Raphael-Boichot/Neo-Geo-Crossed-Swords-disassembly) (grinded on NGCD and MVS late after SNK's fall)
- [disassembly of NGH-039 King of the Monsters 2](https://github.com/Raphael-Boichot/Neo-Geo-King-of-the-Monsters-2-disassembly) (my guilty pleasure grinded in arcade with sister)
- [disassembly of NGH-040 Sengoku 2](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-disassembly) (my prefered game of the series, grinded on all existing supports)
- [disassembly of NGH-089 Pulstar](https://github.com/Raphael-Boichot/Neo-Geo-Pulstar-disassembly) (my second NGCG game, finished in hard mode)

That's it. As you can see, most are early releases prior to the VS fighting mania and some may have not aged very well from a 2026 gameplay point of view. But I still consider these games as very representative of the golden era of video games / 2D pixel art.
## Concerning Robo Army specifically
This was my second Neo Geo AES game. It cost me a kidney, yet in 1995. It deserved it. Retrospectively by 2026 standard, this game is very blend passing the third level and the gameplay is basically inexistant with very cheap death coming from ennemies having the capacity to attack at longer range than you, instantly. But after a day of work, this is a quite relaxing game. Short, not too though (one credit is doable), visually attracting at least at the begining. This game would probably be worth a remake with less ugly end levels and more attracting musics.

## What is in this repository
The commented source of the cartridge, which rebuilds every ROM byte for byte. No ROM is included: you need your own dumps.
- `src/`: the 68000 program, 57 modules, written by the tools from the ROM and the names in `symbols/`
- `m1/`: the Z80 sound program (its music is read from your dump, not written there) and the table of the samples
- `docs/`: [menus](docs/menus.md) and [codes](docs/codes.md) of the game, [debug switches](docs/debug_switches.md), [undocumented features and leftovers](docs/undocumented.md), [sound](docs/sound.md), [tunes](docs/music_table.md), [graphics](docs/graphics.md), [names of the enemies and stages](docs/game_terms.md), [elements of gameplay and trivia](docs/gameplay_and_trivia.md), [list of the dumps](docs/intake.md)

## How to rebuild
Install the tools and give your dumps as explained in [HOW_TO_DISASSEMBLE.md](HOW_TO_DISASSEMBLE.md), then:
```sh
make source check m1-source m1-check gfx-source gfx-check samples-source samples-check
```
Each ROM must say `OK`.

## What is hidden in the game
- Debug switches: invincible players, energy always full, stage select, sound test, views of the objects in memory
- Tools of the developers that nothing calls: a palette editor and the recorder of the demos
- Leftovers: a large blast in eleven pictures without any trace in the program, robot poses, a car seen from the front, and a few sounds, with the pictures in colour in [undocumented.md](docs/undocumented.md)

## What is not done
- Most small labels still have an automatic name; about 20 object types and some boss attacks are not identified ([ROADMAP.md](ROADMAP.md))
- The text layer was not searched for unused tiles, and the unused samples were measured but not listened to
- The Neo Geo CD version is not started
