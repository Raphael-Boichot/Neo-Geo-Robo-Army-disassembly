# Graphics

## ROMs

- Sprites: 24,576 tiles of 16 by 16 pixels, `$0000-$3FFF` in C1 and C2, `$4000-$5FFF` in C3 and C4. Text layer: 4,096 tiles of 8 by 8 pixels in S1.
- `make gfx-source gfx-check` writes them as PNG sheets in `build/gfx` and rebuilds the ROMs from these. The whole sheets are SNK's and stay out of the repository.

## Pictures of the objects

| Data | Address | Content |
|---|---|---|
| Sets | `$0621F2` | 31 picture sets: address of the animations, width and height of the pictures in tiles |
| Animations | `$0622EA` | four words each: picture number in the low byte, flags in the high bits (bit 15 end, bit 14 loop, bit 13 attack, bit 11 event) |
| Place of a picture | `$0674CE` | 256 words for each set, added to the address of the set in the table `$0333D6` |
| Tiles | `$033452` | one word for each tile, column by column: bits 0 to 14 tile, bit 15 horizontal flip |
| Set by object type | `$064002` | from type `$20` |

The routine at `$005CBC` follows these tables and leaves the address of the tiles in `$30` of the object; `VBlank_WriteObjectTiles` writes them in the video RAM.

## Backgrounds

- `$0531F2`: maps, 16 words a line: bits 0 to 12 tile, bit 13 horizontal flip, bits 14 and 15 automatic animation of 4 or 8 tiles.
- `$05C1F2`: palette of each tile, by tile number.

## Palettes

- `$0313F4`: first contents of the 256 palettes, copied at the start: 16 words each, the first is the palette number.
- `$030078`: palette sets loaded by `Palette_LoadSet`: palette number, then 15 colours.
- The palettes of the unused pictures were found by reading the palette RAM in 16 MAME runs (demo, home mode, the 14 areas started directly) for each tile drawn, and looking for the same colours in the
  program: 96 % of the tiles drawn had a palette that is in the program as it is.

## What nothing uses

1,042 sprite tiles are in no map: see [undocumented.md](undocumented.md). The text layer was only looked at.
