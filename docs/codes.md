# Codes that a player can enter

| Code | Where and when | Effect | Table and reader | Tag |
|---|---|---|---|---|
| Up Up Down Down Left Left Right Right | LEVEL SELECT screen of the home console, either pad | the two heroes spin and the SNK logo appears. `$106005` is only read by that screen: no effect on the game was found | table `$004B32`, reader `$004B00` | C, forced (AES flag written in the MVS run) |

A wrong input starts the code again. The code is genuine: the screen is reached normally in home mode. B skips HOW TO PLAY (`$004C24`) and the scenes of `$00A70A` (I).
