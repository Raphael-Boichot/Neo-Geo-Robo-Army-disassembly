# Tunes of the sound ROM

Written by `tools/music.py` (`make music`) from the M1 ROM; the format is explained in [music.md](music.md). No note is copied here.

"Asked by" says who requests the tune: `seen` = seen in a MAME run, `in the code` = found in the 68000 program.
The length is that of one pass, and "loops to" is the time where the tune starts again. Notes count one pass, tied notes left out.

| Code | Address | Asked by | Length | Ends with | Channels | FM notes | Drum hits | ADPCM-B notes | Instruments | Samples |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|
| `$20` | `$05514` | nobody | 0 s | silence | none | 0 | 0 | 0 | 0 | 0 |
| `$21` | `$0557D` | seen | 57.5 s | loops to 8.8 s | FM 3, A 3, B | 422 | 586 | 95 | 3 | 15 |
| `$22` | `$05ED2` | seen | 86.7 s | loops to 44.2 s | FM 3, A 3, B | 330 | 468 | 257 | 2 | 17 |
| `$23` | `$066DA` | seen | 105.3 s | loops to 15.0 s | FM 4, A 3, B | 1578 | 873 | 166 | 10 | 19 |
| `$24` | `$07720` | seen | 31.1 s | end of tune | FM 4, A 5, B | 460 | 128 | 18 | 3 | 9 |
| `$25` | `$07DCB` | seen | 78.5 s | loops to 9.0 s | FM 4, A 3, B | 704 | 532 | 97 | 6 | 11 |
| `$26` | `$08A2E` | seen | 60.8 s | loops to 9.7 s | FM 4, A 3, B | 1014 | 751 | 104 | 4 | 16 |
| `$27` | `$09468` | seen | 8.4 s | loops to 0.0 s | FM 1, A 4, B | 32 | 53 | 18 | 1 | 5 |
| `$28` | `$09611` | seen | 66.4 s | loops to 8.9 s | FM 4, A 3, B | 676 | 447 | 80 | 4 | 14 |
| `$2B` | `$09E19` | seen | 90.2 s | loops to 5.3 s | FM 4, A 3, B | 1020 | 519 | 112 | 6 | 19 |
| `$2C` | `$0A602` | in the code | 78.2 s | end of tune | FM 4, A 3, B | 234 | 426 | 92 | 3 | 6 |
| `$2D` | `$0AF9D` | seen | 4.0 s | end of tune | FM 4, A 3, B | 24 | 41 | 6 | 2 | 10 |
| `$2E` | `$0B0FA` | seen | 4.1 s | end of tune | FM 4, A 3, B | 36 | 35 | 10 | 3 | 11 |
| `$2F` | `$0B2C8` | seen | 61.9 s | loops to 15.5 s | FM 4, A 3, B | 902 | 717 | 119 | 7 | 20 |
| `$58` | `$0BC82` | seen | 72.6 s | loops to 2.1 s | FM 4, A 3, B | 621 | 502 | 136 | 6 | 18 |
| `$5F` | `$0CB8D` | by the system ROM (command $02) | 7.1 s | end of tune | FM 4 | 144 | 0 | 0 | 2 | 0 |

## Bytes that no tune reads

The tunes read 30,992 different bytes from `$3390`. The rest of the ROM is:

- 0 endings of 4 bytes (a rest and "end of tune") behind a jump, that the player never reaches
- `$03390-$042FA`: 01 94 33 01 80 9f 44 03 20 85 55 44 02 24 80 a3
- `$0557B-$0557C`: 00 40
- `$0CE26-$0FED9`: empty ($00)
- `$0FEDA-$0FEEE`: the text `ABCDEFGHOJKLMNOPQRSTU`
- `$0FEEF-$0FFFF`: empty ($FF)
- `$10000-$12ADE`: f3 c3 d0 00 00 00 00 00 c3 8f 16 00 00 00 00 00
- `$12ADF-$12B80`: empty ($00)
- `$12B81-$132EF`: 01 00 00 00 00 06 00 01 01 1e 08 23 00 00 01 03
- `$132F0-$1333F`: empty ($00)
- `$13340-$1CE25`: 82 bc 00 00 00 00 00 00 00 00 00 00 00 00 8d cb
- `$1CE26-$1FED9`: empty ($00)
- `$1FEDA-$1FEEE`: the text `ABCDEFGHOJKLMNOPQRSTU`
- `$1FEEF-$1FFFF`: empty ($FF)
