# Undocumented: hidden features and leftovers

What the cartridge holds and never shows in home (AES) or arcade (MVS) mode. What one of the two modes shows normally is genuine and has its own page:
[menus.md](menus.md), [codes.md](codes.md).

## Hidden features

All of them need a change of the RAM. Addresses, tests and forced runs are in [debug_switches.md](debug_switches.md).

- `$10E000`: CPU load shown by the brightness, invincible players, energy always full, scroll position, sound test instead of the pause, one bit for each.
- `$10E001`: views of the object of each player and of the 64 objects, clearing of the text layer.
- `$104098`: stage select during the pause.
- Palette editor (`$007010`), recorder of the demos (`$003D72`) and the text ENDING DA!, which nothing calls.

## Leftovers: how they were checked

All the calls and tables of the 68000 program ([sound.md](sound.md)), all the maps of the pictures and backgrounds ([graphics.md](graphics.md)), and 36 MAME runs. Nothing that
MAME played or drew contradicts this list. Tags: C read in the program and never seen in MAME, I inferred, ? doubt.

## Sounds

| What | Where | Remark | Tag |
|---|---|---|---|
| Tune `$20` | `$05514` | empty tune | C |
| SSG effect `$67` | `SsgEffectTable` | the sound test can play it | C |
| `$18 $DD` | samples `$0D9D-$0DB4` | 0.7 s. It is in the tables of `$06F602`, but no call uses its place (`$10` and `$72`) | C |
| `$18 $DB` | same sample as an effect that is used | never asked for | C |
| ADPCM-A record `$4C` | samples `$03EE-$03FF` | 0.5 s. The sound program itself refuses this number: not even the sound test plays it | C |
| ADPCM-B records 13 and 14 | samples `$1CD1-$1CDA`, `$1CDB-$1CE3` | 0.4 s each. The other 26 are the instruments of the tunes; codes `$8D` and `$8E` play these two in the sound test | C |
| Sample data without a record | `$0FF4-$0FFE` | about 0.3 s when read as ADPCM-A; no table points to it | I |
| Sample data without a record | `$1600-$1619` | about 0.7 s when read as ADPCM-A; it starts loud and dies away | I |

Sample places are in blocks of 256 bytes. The samples were measured, not listened to: `make samples-source` writes them in `build/samples`. For the last two, write codec A
in their row of `m1/samples.csv` first. Codes `$80` to `$9B` are never asked for directly.

Tune `$5F` is not in this list: it is the jingle of the NEO-GEO logo, which the system ROM asks for with command `$02`.

## Pictures

Two sheets, written by `make unused` from [unused_graphics.csv](../symbols/unused_graphics.csv), which gives the source of each palette. In the colour sheet the pictures are assembled and
drawn outside the game, so that no background or sprite hides anything. "inferred" = palette of the neighbours, "guessed" = chosen by eye.

![Unused pictures, assembled in colour](pictures/unused_colour.png)

![The same tiles in the order of the ROM](pictures/unused_raw.png)

### Without a map

`$3D01-$3EC9`: eleven pictures of a blast: a star, a flat disc, a vertical beam that swells into a ball, then a ring that breaks up. No map and no animation of it is left. The tiles
follow each other row by row, so the pictures were put together from the edges of the tiles, which all fit (I). The largest have the size of the explosions of set 29, 6 by 12 tiles; it may be an
earlier form of such an effect (?). The palette is a guess.

### With a map, but in no animation

| Pictures (set: number) | What is seen | Tag |
|---|---|---|
| 5: 12, 15, 42, 43, 46, 47 | large robot: guard, crouched guard, with a barrel weapon, with round fists (perhaps Armoured Soldier 2 of the manual, which has iron balls on both arms: ?) | C |
| 5: 44 | the car seen from the front, with a number plate | C |
| 9: 37, 39, 41, 44, 46 and 50, 52, 54, 57 | frames between those of two explosions that the game shows: the final animations skip them | C |
| 9: 17 | a shutter | C |
| 1: 87, 89, 90 | the same burning ball three times | C |
| 0: 98 to 106 (even), 192 to 199, 211, 215; 1: 62; 6: 43; 15: 4; 16: 5; 17: 9; 26: 10, 11 | debris, shadow, beams, small parts | C |
| 3: 34, 35; 12: 22; 17: 21; 22: 19, 85, 220 | almost the same as a picture that is used: not on the sheets | C |

The ends of several maps are filled with one stone or metal tile: these are empty places, not pictures.

## Tiles

1,042 of the 24,576 sprite tiles are in no map of a picture or background and are not of one colour. The `NEO-GEO` letters `$3F00-$3F39` are not in the maps either, but they are drawn at
start-up, so they are not counted.

| Tiles | What is seen | Tag |
|---|---|---|
| `$3D01-$3EC9` (287 of them) | the blast above | I |
| 165 tiles in five drawings, in groups between `$21BF` and `$4F2F` | filler tiles marked アキ ("Aki"). The credits name an Akira Goto, planner; no proof that it is the same person | I |
| `$5D61-$5D78` | 24 filler tiles marked 9 | C |
| `$3DFD-$3DFF` | 3 filler tiles marked HE | C |
| `$1EF2-$1EFF`; `$26D7`, `$26FA-$26FF`, `$27FD-$27FF` | 14 empty frames, 10 crossed boxes | C |
| about 170 tiles in `$07F4-$17FF`, such as `$1785-$17CF` | filler tiles that carry the last two digits of their own number, in hexadecimal | C |
| `$1A6C-$1AFF`, `$0A35-$0A58`, `$0B08-$0B1F`, `$0192-$019A`, `$1D63-$1D6B`, `$1F89-$1FA8` | flames, dark steps, water, buildings, red wheels, rubble: groups of tiles next to used ones, on the sheets | ? |
| the rest | single tiles, mostly parts of backgrounds and pictures; not on the sheets | I |

The fix layer (S1 ROM) was only looked at, not compared with the program: it has no list of unused tiles yet.
