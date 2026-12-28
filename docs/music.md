# Format of the music

Read in the sound program (`Music..` routines of [names.csv](../m1/names.csv)); `tools/music.py` walks it. No note is copied here.

- `MusicTable` (`$32D0`) holds the address of each tune from code `$20`.
- A tune starts with 49 bytes: one byte, the addresses of 11 tracks (4 FM, 6 ADPCM-A, 1 ADPCM-B), tempo (timer B), three volumes, then two bytes for each track, bit 0 of the first = track in use.
- A note is a length in ticks (`$00` then a byte for a long one), a volume and the note. Bit 6 of the volume: rest. Bit 7: new note; clear: the note before goes on.
  On an ADPCM-A track the note is the number of a sample of `EffectBank18`.
- A byte `$80` or above chooses an instrument, with up to three more bytes.
- Bytes `$30` to `$5F` are commands, through `MusicOpcodeTable` (`$23ED`): repeat, call, jump, tempo, transpose, side, fade, volume, samples, end.
  `$46 $40+n` makes the ADPCM-B track play record n of `VoiceBank19` as an instrument.
