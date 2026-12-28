# Left in the ROMs, never reached

Sounds, pictures and tiles that the finished game does not use in home (AES) or arcade (MVS) mode. Debug tools have their own page: [debug_switches.md](debug_switches.md).

How it was checked: all the calls and tables of the 68000 program ([sound.md](sound.md)), all the maps of the pictures and backgrounds, and 20 MAME runs. Nothing that
MAME played or drew contradicts this list. Tags: C read in the program and never seen in MAME, I inferred.

## Sounds

| What | Where | Remark | Tag |
|---|---|---|---|
| Tune `$5F` | `$0CB8D` of the M1 ROM | 7.1 s, 4 FM channels, no drum; plays once. No request in the program. The hidden sound test can play it | C |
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

## Pictures

These pictures have their map in the program, but no animation shows them (picture set, number in the set).

| Pictures | What is seen | Tag |
|---|---|---|
| set 5: 12, 15, 42, 43, 46, 47 | six poses of a large robot: guard, crouched guard, two with a barrel-shaped weapon, two with round fists like boxing gloves | C |
| set 5: 44 | front view of the car, a sports car with a number plate | C |
| set 9: 37, 39, 41, 44, 46, 50, 52, 54, 57 | flames or smoke, in two series | C |
| set 9: 17 | a shutter | C |
| set 1: 87, 89, 90 | a round shape in flames | C |
| set 1: 62; set 6: 43; set 15: 4; set 16: 5; set 17: 9; set 26: 10, 11; about 15 small ones of set 0 | shadow, beam, debris, other small parts | C |
| set 3: 34, 35; set 12: 22; set 17: 21; set 22: 19, 85, 220 | almost the same as a picture that is used | C |

The ends of several maps are filled with one stone or metal tile: these are empty places, not pictures.

## Tiles

1,042 of the 24,576 sprite tiles are in no map of a picture or background and are not of one colour. The `NEO-GEO` letters `$3F00-$3F39` are not in the maps either, but they are drawn at
start-up, so they are not counted.

| Tiles | What is seen | Tag |
|---|---|---|
| `$3D00-$3EC9` (287 of them) | several large drawings of an outlined shape with drips, that grows and breaks up. No map is left, so the drawings can't be put together with certainty. Their use is not known | I |
| 165 tiles in five drawings, in groups between `$21BF` and `$4F2F` | filler tiles marked アキ ("Aki"). The credits name an Akira Goto, planner; no proof that it is the same person | I |
| `$5D61-$5D78` | 24 filler tiles marked 9 | C |
| `$3DFD-$3DFF` | 3 filler tiles marked HE | C |
| `$1EF2-$1EFF`; `$26D7`, `$26FA-$26FF`, `$27FD-$27FF` | 14 empty frames, 10 crossed boxes | C |
| about 170 tiles in `$07F4-$17FF`, such as `$1785-$17CF` | filler tiles that carry the last two digits of their own number, in hexadecimal | C |
| the rest | single tiles, mostly parts of backgrounds and pictures | I |

The fix layer (S1 ROM) was only looked at, not compared with the program: it has no list of unused tiles yet.
