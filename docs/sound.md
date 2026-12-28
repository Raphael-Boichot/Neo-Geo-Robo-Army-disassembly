# Sound: who asks for what

The sound program is "Ver 2.0a by MAKOTO" ([m1.asm](../m1/m1.asm), names in [names.csv](../m1/names.csv)). The 131,072 bytes of the M1 ROM are the same 64 KB twice.
The tunes are measured in [music_table.md](music_table.md), the format is in [music.md](music.md), the samples are cut in [samples.csv](../m1/samples.csv).

## How a code goes out

- The program puts codes in `tSoundQueue`: `Sound_Queue1` one byte, `Sound_Queue2` two bytes. `Sound_PlayAtObject` takes a sound number and picks the left, centre or right version of
  the code from the three tables at `$06F602`, by the side of the screen where the object is.
- `VBlank_SendSound` (`$0015BC`) sends one code of the queue to `REG_SOUND`. The developers' sound test (`$0017E8`) writes to `REG_SOUND` itself, with any code.
- Codes: `$00` to `$1E` commands, `$20` to `$5F` tunes, `$60` to `$7F` SSG effects, `$80` to `$9B` ADPCM-B voices, `$C0` to `$FF` ADPCM-A effects
  (`$F0` to `$FD` are small sequences of several samples). `$18 nn` plays ADPCM-A record nn, `$14 nn` stops it, `$0A nn` fades out at speed nn.
- Commands of the driver used by the game or the system ROM: `$01` silence, `$02` NEO-GEO jingle, `$03` restart, `$04` all off, `$06` effects off, `$07` music and effects allowed.
- Not every number of `$18 nn` is accepted: the bitmap `EffectBank18Allowed` of the sound program decides.

"seen" = sent in one of the 20 MAME runs of step 9 (demo, play, the 14 areas started directly, home mode); "in the code" = found in the 68000 program only.

## Tunes

| Code | Used for | Asked by | Found |
|---|---|---|---|
| `$20` | empty tune | nothing | nobody |
| `$21` | boss half of areas 1 to 5 (started by the spawn scripts) | spawn script operation 9 (`$0085C8`) | seen |
| `$22` | boss fight | `$013EA0` Eagle, `$01CEAE` Robo Dog, `$01F76E` Carroid, `$021428` spider, `$023F32` Commando | seen |
| `$23` | area 1 | table `$007616` by area (`$007604`), and table `$009BDA` (`$009BD2`) | seen |
| `$24` | title and intro | `$002F4A` intro | seen |
| `$25` | area 4 | table `$007616` by area (`$007604`), and table `$009BDA` (`$009BD2`) | seen |
| `$26` | area 2, story scene of the intro | table `$007616` by area (`$007604`), and table `$009BDA` (`$009BD2`), `$003668` intro | seen |
| `$27` | scene between two areas | `$00A5EC` stage_clear | seen |
| `$28` | area 3 | table `$007616` by area (`$007604`), and table `$009BDA` (`$009BD2`) | seen |
| `$2B` | area 6 | table `$007616` by area (`$007604`), and table `$009BDA` (`$009BD2`) | seen |
| `$2C` | ending | `$00BE22` ending | in the code |
| `$2D` | game over | `$0028D4` player_status | seen |
| `$2E` | boss beaten | `$009954` effects, `$028276` boss_master_bot | seen |
| `$2F` | last fight (spawn script of area 6) | spawn script operation 9 (`$0085C8`) | seen |
| `$58` | area 5 | table `$007616` by area (`$007604`), and table `$009BDA` (`$009BD2`) | seen |
| `$5F` | jingle of the NEO-GEO logo | the system ROM, with command `$02` (`Cmd02_LogoTune`) | seen |

## Effects

210 codes, 198 of them seen. The place is that of the call; the file is the one in `src/`.

| Code | Chip part | Asked by | Found |
|---|---|---|---|
| `$60` | SSG | intro script 39DE | seen |
| `$61` | SSG | intro script 39DE | seen |
| `$62` | SSG | `$0024F2` player_status, `$00268E` player_status | seen |
| `$63` | SSG | intro script 39DE | seen |
| `$64` | SSG | `$000942` main | in the code |
| `$65` | SSG | `$005674` how_to_play, `$00586E` how_to_play, `$00EE54` weapons, `$00EFBC` weapons | seen |
| `$66` | SSG | `$01034E` birds | seen |
| `$68` | SSG | `$013DB0` bats_mines | seen |
| `$7F` | SSG | `$0009D0` main, `$002C44` text | seen |
| `$C0` | ADPCM-A | `$004210` intro_stage1, `$00527E` how_to_play, `$00C5EE` player1, `$00DFCC` players_climbing and 6 more | seen |
| `$C1` | ADPCM-A | `$004210` intro_stage1, `$00527E` how_to_play, `$00C5EE` player1, `$00DFCC` players_climbing and 6 more | seen |
| `$C2` | ADPCM-A | `$004210` intro_stage1, `$00527E` how_to_play, `$00C5EE` player1, `$00DFCC` players_climbing and 6 more | seen |
| `$C3` | ADPCM-A | $9E=1, `$0052B8` how_to_play, `$0054B2` how_to_play, `$00C434` player1 and 6 more | seen |
| `$C4` | ADPCM-A | $9E=1, `$0052B8` how_to_play, `$0054B2` how_to_play, `$00C434` player1 and 6 more | seen |
| `$C5` | ADPCM-A | $9E=1, `$0052B8` how_to_play, `$0054B2` how_to_play, `$00C434` player1 and 6 more | seen |
| `$C6` | ADPCM-A | `$008820` collision, attack table 6E482 | seen |
| `$C7` | ADPCM-A | `$008820` collision, attack table 6E482 | seen |
| `$C8` | ADPCM-A | `$008820` collision, attack table 6E482 | seen |
| `$C9` | ADPCM-A | `$005552` how_to_play, `$00CD8A` player1, `$00E420` players_climbing | seen |
| `$CA` | ADPCM-A | `$005552` how_to_play, `$00CD8A` player1, `$00E420` players_climbing | seen |
| `$CB` | ADPCM-A | `$005552` how_to_play, `$00CD8A` player1, `$00E420` players_climbing | seen |
| `$CC` | ADPCM-A | `$00D960` player1 | seen |
| `$CD` | ADPCM-A | `$00D960` player1 | in the code |
| `$CE` | ADPCM-A | `$00D960` player1 | seen |
| `$CF` | ADPCM-A | `$0053AA` how_to_play, `$00C944` player1, `$00C9DE` player1, `$01900A` robots and 4 more | seen |
| `$D0` | ADPCM-A | `$0053AA` how_to_play, `$00C944` player1, `$00C9DE` player1, `$01900A` robots and 4 more | seen |
| `$D1` | ADPCM-A | `$0053AA` how_to_play, `$00C944` player1, `$00C9DE` player1, `$01900A` robots and 4 more | seen |
| `$D2` | ADPCM-A | `$00C4A0` player1, `$00E1D6` players_climbing, `$01B23C` scenery | seen |
| `$D3` | ADPCM-A | `$00C4A0` player1, `$01B23C` scenery | seen |
| `$D4` | ADPCM-A | `$00C4A0` player1, `$01B23C` scenery | seen |
| `$D5` | ADPCM-A | `$005336` how_to_play, `$00C730` player1, `$00D65E` player1, `$024572` boss_commando and 2 more | seen |
| `$D6` | ADPCM-A | `$005336` how_to_play, `$00C730` player1, `$00D65E` player1, `$024572` boss_commando and 2 more | seen |
| `$D7` | ADPCM-A | `$005336` how_to_play, `$00C730` player1, `$00D65E` player1, `$024572` boss_commando and 2 more | seen |
| `$D8` | ADPCM-A | `$00CBC8` player1, `$02494E` boss_commando | seen |
| `$D9` | ADPCM-A | `$00CBC8` player1, `$02494E` boss_commando | seen |
| `$DA` | ADPCM-A | `$00CBC8` player1, `$02494E` boss_commando | seen |
| `$DB` | ADPCM-A | `$005514` how_to_play, `$00C7AC` player1, `$00D690` player1, `$0245AA` boss_commando and 4 more | seen |
| `$DC` | ADPCM-A | `$005514` how_to_play, `$00C7AC` player1, `$00D690` player1, `$0245AA` boss_commando and 4 more | seen |
| `$DD` | ADPCM-A | `$005514` how_to_play, `$00C7AC` player1, `$00D690` player1, `$0245AA` boss_commando and 4 more | seen |
| `$DE` | ADPCM-A | `$00CEA6` player1, `$00CFE0` player1, `$00DC98` player2, `$00DD3C` player2 and 4 more | seen |
| `$DF` | ADPCM-A | `$00CEA6` player1, `$00CFE0` player1, `$00DC98` player2, `$00DD3C` player2 and 4 more | seen |
| `$E0` | ADPCM-A | `$00CEA6` player1, `$00CFE0` player1, `$00DC98` player2, `$00DD3C` player2 and 4 more | seen |
| `$E1` | ADPCM-A | `$00C5AC` player1, `$0272AA` boss_master_bot, `$0273A8` boss_master_bot | seen |
| `$E2` | ADPCM-A | `$00C5AC` player1, `$0272AA` boss_master_bot, `$0273A8` boss_master_bot | seen |
| `$E3` | ADPCM-A | `$00C5AC` player1, `$0272AA` boss_master_bot, `$0273A8` boss_master_bot | seen |
| `$E4` | ADPCM-A | `$01B646` scenery, attack table 6E482 | seen |
| `$E5` | ADPCM-A | `$01B646` scenery, attack table 6E482 | seen |
| `$E6` | ADPCM-A | `$01B646` scenery, attack table 6E482 | seen |
| `$E7` | ADPCM-A | `$009076` effects, `$0090E6` effects, `$00912A` effects, `$00FE88` weapons and 1 more | seen |
| `$E8` | ADPCM-A | `$009076` effects, `$0090E6` effects, `$00912A` effects, `$00FE88` weapons and 1 more | seen |
| `$E9` | ADPCM-A | `$009076` effects, `$0090E6` effects, `$00912A` effects, `$00FE88` weapons and 1 more | seen |
| `$EA` | ADPCM-A | `$00D274` player1, `$00F68A` weapons, `$00FB5A` weapons, `$015032` boss_jeep and 1 more | seen |
| `$EB` | ADPCM-A | `$00D274` player1, `$00F68A` weapons, `$00FB5A` weapons, `$02428E` boss_commando | seen |
| `$EC` | ADPCM-A | `$00D274` player1, `$00F68A` weapons, `$00FB5A` weapons, `$02428E` boss_commando | seen |
| `$ED` | ADPCM-A | `$00567C` how_to_play, `$008ADC` collision, `$00D190` player1 | seen |
| `$EE` | ADPCM-A | `$01859C` robots, `$01895C` robots | seen |
| `$EF` | ADPCM-A | `$01859C` robots, `$01895C` robots | seen |
| `$F0` | ADPCM-A | `$0096B8` effects, `$026BA4` boss_master_bot | seen |
| `$F1` | ADPCM-A | `$0096B8` effects, `$026BA4` boss_master_bot | seen |
| `$F2` | ADPCM-A | `$00CEE8` player1, `$00E58C` players_climbing | seen |
| `$F3` | ADPCM-A | `$00CEE8` player1, `$00E58C` players_climbing | seen |
| `$F4` | ADPCM-A | `$01E05A` boss_master_kong | seen |
| `$F5` | ADPCM-A | `$01B6B8` scenery, `$01E73A` boss_master_kong | seen |
| `$F6` | ADPCM-A | `$027422` boss_master_bot, `$0274C4` boss_master_bot | seen |
| `$F7` | ADPCM-A | `$027422` boss_master_bot, `$0274C4` boss_master_bot | seen |
| `$F8` | ADPCM-A | `$00DCCC` player2, `$00ECDC` players_climbing | seen |
| `$F9` | ADPCM-A | `$00DCCC` player2, `$00ECDC` players_climbing | seen |
| `$FA` | ADPCM-A | `$0096B8` effects | seen |
| `$FB` | ADPCM-A | `$0096B8` effects | seen |
| `$FC` | ADPCM-A | `$028A90` boss_tower | in the code |
| `$FD` | ADPCM-A | `$028A90` boss_tower | in the code |
| `$FE` | ADPCM-A | `$012108` robots_special | seen |
| `$FF` | ADPCM-A | `$00418C` intro_stage1, `$012108` robots_special, `$016AD8` stage_objects | seen |
| `$18 $30` | ADPCM-A | `$008820` collision | seen |
| `$18 $31` | ADPCM-A | `$008820` collision | seen |
| `$18 $32` | ADPCM-A | `$008820` collision | seen |
| `$18 $33` | ADPCM-A | `$008820` collision | seen |
| `$18 $34` | ADPCM-A | `$008820` collision | seen |
| `$18 $35` | ADPCM-A | `$008820` collision | seen |
| `$18 $40` | ADPCM-A | `$003350` intro, `$00A7C6` stage_clear, `$00B098` stage_clear, `$017296` stage_objects and 3 more | seen |
| `$18 $41` | ADPCM-A | `$01F200` boss_carroid, `$025384` boss_frog, `$02A6B6` boss_tower | seen |
| `$18 $42` | ADPCM-A | `$01443E` boss_eagle, `$0253A4` boss_frog | seen |
| `$18 $43` | ADPCM-A | `$012E56` bats_mines, `$01E58C` boss_master_kong | seen |
| `$18 $55` | ADPCM-A | `$00946A` effects, `$00D4AC` player1, `$00E6EA` players_climbing, `$0274D8` boss_master_bot | seen |
| `$18 $56` | ADPCM-A | `$00946A` effects, `$00D4AC` player1, `$00E6EA` players_climbing, `$0274D8` boss_master_bot | seen |
| `$18 $57` | ADPCM-A | `$00946A` effects, `$00D4AC` player1, `$00E6EA` players_climbing, `$0274D8` boss_master_bot | seen |
| `$18 $58` | ADPCM-A | `$0158BE` boss_jeep, `$01590E` boss_jeep, `$017CFA` robots, `$0195B2` robots and 2 more | seen |
| `$18 $59` | ADPCM-A | `$013D66` bats_mines, `$016CE6` stage_objects | seen |
| `$18 $5A` | ADPCM-A | `$01E4B4` boss_master_kong, `$01E618` boss_master_kong | seen |
| `$18 $5B` | ADPCM-A | `$020746` boss_bubble_bot, `$020928` boss_bubble_bot, `$020B38` boss_bubble_bot | seen |
| `$18 $5C` | ADPCM-A | intro script 39DE | seen |
| `$18 $5D` | ADPCM-A | `$0142C2` boss_eagle, `$01559A` boss_jeep, `$01E418` boss_master_kong, `$01F610` boss_carroid and 2 more | seen |
| `$18 $5E` | ADPCM-A | `$0142C2` boss_eagle, `$01559A` boss_jeep, `$01E418` boss_master_kong, `$01F610` boss_carroid and 2 more | seen |
| `$18 $5F` | ADPCM-A | `$0142C2` boss_eagle, `$01559A` boss_jeep, `$01E418` boss_master_kong, `$01F610` boss_carroid and 2 more | seen |
| `$18 $60` | ADPCM-A | `$00CE22` player1, `$00E4C0` players_climbing | seen |
| `$18 $61` | ADPCM-A | `$00CE22` player1, `$00E4C0` players_climbing | seen |
| `$18 $62` | ADPCM-A | `$00CE22` player1, `$00E4C0` players_climbing | seen |
| `$18 $63` | ADPCM-A | `$01338A` bats_mines | seen |
| `$18 $64` | ADPCM-A | `$00D0BC` player1 | seen |
| `$18 $65` | ADPCM-A | `$00D0BC` player1 | in the code |
| `$18 $66` | ADPCM-A | `$00D0BC` player1 | seen |
| `$18 $67` | ADPCM-A | `$0040FE` intro_stage1, `$016A78` stage_objects, `$016E8C` stage_objects | seen |
| `$18 $68` | ADPCM-A | `$004138` intro_stage1, `$016AD8` stage_objects, `$016EAC` stage_objects | seen |
| `$18 $69` | ADPCM-A | `$004196` intro_stage1, `$016B26` stage_objects | seen |
| `$18 $6A` | ADPCM-A | `$0206CE` boss_bubble_bot | seen |
| `$18 $6B` | ADPCM-A | `$02104C` boss_bubble_bot | seen |
| `$18 $6C` | ADPCM-A | `$02104C` boss_bubble_bot | in the code |
| `$18 $6D` | ADPCM-A | `$02104C` boss_bubble_bot | seen |
| `$18 $6E` | ADPCM-A | `$022B86` boss_officer, `$02327A` boss_officer, `$02AE04` boss_tower, `$02B462` boss_tower | seen |
| `$18 $6F` | ADPCM-A | `$0120D6` robots_special, `$01224A` robots_special, `$012432` robots_special | seen |
| `$18 $70` | ADPCM-A | `$014CBE` boss_jeep | seen |
| `$18 $71` | ADPCM-A | `$0116A8` dogs, `$01DB3C` boss_robo_dog | seen |
| `$18 $72` | ADPCM-A | `$0116A8` dogs, `$01DB3C` boss_robo_dog | seen |
| `$18 $73` | ADPCM-A | `$0116A8` dogs, `$01DB3C` boss_robo_dog | seen |
| `$18 $74` | ADPCM-A | `$011468` dogs | seen |
| `$18 $75` | ADPCM-A | `$011468` dogs | seen |
| `$18 $76` | ADPCM-A | `$011468` dogs | seen |
| `$18 $8C` | ADPCM-A | attack table 6E482 | seen |
| `$18 $8D` | ADPCM-A | attack table 6E482 | seen |
| `$18 $8E` | ADPCM-A | attack table 6E482 | seen |
| `$18 $8F` | ADPCM-A | `$00DC12` player2, `$00EC12` players_climbing | seen |
| `$18 $90` | ADPCM-A | `$00DC12` player2, `$00EC12` players_climbing | seen |
| `$18 $91` | ADPCM-A | `$00DC12` player2, `$00EC12` players_climbing | seen |
| `$18 $92` | ADPCM-A | `$00CC92` player1, `$0249F4` boss_commando | seen |
| `$18 $93` | ADPCM-A | `$00CC92` player1, `$0249F4` boss_commando | seen |
| `$18 $94` | ADPCM-A | `$00CC92` player1, `$0249F4` boss_commando | seen |
| `$18 $95` | ADPCM-A | `$01CF62` boss_robo_dog, `$01E08C` boss_master_kong | seen |
| `$18 $96` | ADPCM-A | `$01281E` robots_special, `$01D61E` boss_robo_dog, `$0298DA` boss_tower | seen |
| `$18 $97` | ADPCM-A | `$01281E` robots_special, `$01D61E` boss_robo_dog, `$0298DA` boss_tower | seen |
| `$18 $98` | ADPCM-A | `$01281E` robots_special, `$01D61E` boss_robo_dog, `$0298DA` boss_tower | seen |
| `$18 $99` | ADPCM-A | `$020D88` boss_bubble_bot, `$020DEC` boss_bubble_bot | seen |
| `$18 $9A` | ADPCM-A | `$014236` boss_eagle, `$01DD70` boss_robo_dog, `$0276CC` boss_master_bot, `$029A66` boss_tower | seen |
| `$18 $9B` | ADPCM-A | `$01D428` boss_robo_dog, `$01D5E2` boss_robo_dog, `$021896` spiders, `$021B10` spiders and 2 more | seen |
| `$18 $9C` | ADPCM-A | `$011DAC` dogs | seen |
| `$18 $9D` | ADPCM-A | `$022278` spiders | seen |
| `$18 $9E` | ADPCM-A | `$01F514` boss_carroid | seen |
| `$18 $9F` | ADPCM-A | `$01EBA0` boss_carroid, `$029F90` boss_tower | seen |
| `$18 $A0` | ADPCM-A | `$027848` boss_master_bot, `$027BAE` boss_master_bot, `$027C5E` boss_master_bot | seen |
| `$18 $A1` | ADPCM-A | `$004210` intro_stage1 | seen |
| `$18 $A2` | ADPCM-A | `$01C7C2` scenery | seen |
| `$18 $A3` | ADPCM-A | `$00946A` effects, `$0101A8` weapons, `$01BBEA` scenery, `$01BD10` scenery and 8 more | seen |
| `$18 $A4` | ADPCM-A | `$00946A` effects, `$01BBEA` scenery, `$01BD10` scenery, `$01C000` scenery and 7 more | seen |
| `$18 $A5` | ADPCM-A | `$00946A` effects, `$01BBEA` scenery, `$01BD10` scenery, `$01C000` scenery and 7 more | seen |
| `$18 $A6` | ADPCM-A | `$02AC76` boss_tower | seen |
| `$18 $A7` | ADPCM-A | `$0125B0` robots_special | seen |
| `$18 $A8` | ADPCM-A | via object field | seen |
| `$18 $AA` | ADPCM-A | `$00D2D0` player1 | seen |
| `$18 $AB` | ADPCM-A | via object field | seen |
| `$18 $AC` | ADPCM-A | `$02519E` boss_frog, `$0254A2` boss_frog | seen |
| `$18 $AD` | ADPCM-A | attack table 6E482 | in the code |
| `$18 $AE` | ADPCM-A | attack table 6E482 | in the code |
| `$18 $AF` | ADPCM-A | `$01A32A` robots, `$02BF38` boss_tower, `$02BF82` boss_tower, `$02BFDC` boss_tower | seen |
| `$18 $B1` | ADPCM-A | `$01D3AC` boss_robo_dog, `$02966E` boss_tower | seen |
| `$18 $B2` | ADPCM-A | `$01E026` boss_master_kong | seen |
| `$18 $B3` | ADPCM-A | `$011F40` dogs | seen |
| `$18 $B4` | ADPCM-A | `$013EDC` boss_eagle | seen |
| `$18 $B5` | ADPCM-A | `$01C4C4` scenery, `$01C5A6` scenery | seen |
| `$18 $B6` | ADPCM-A | `$01B650` scenery, `$01BBF4` scenery, `$01BD1A` scenery | seen |
| `$18 $B7` | ADPCM-A | `$00C7AC` player1, `$00D7CA` player1 | seen |
| `$18 $B8` | ADPCM-A | `$00C7AC` player1, `$00D7CA` player1 | seen |
| `$18 $B9` | ADPCM-A | `$00C7AC` player1, `$00D7CA` player1 | seen |
| `$18 $BA` | ADPCM-A | `$02614E` boss_master_bot | seen |
| `$18 $BB` | ADPCM-A | `$024E30` boss_frog, `$028404` boss_tower, `$0286E8` boss_tower, `$028AB4` boss_tower and 2 more | seen |
| `$18 $BC` | ADPCM-A | `$01C0E4` scenery, `$01C264` scenery | seen |
| `$18 $BD` | ADPCM-A | `$01D86C` boss_robo_dog, `$029BD6` boss_tower | seen |
| `$18 $BE` | ADPCM-A | `$00CA4A` player1, `$00E37A` players_climbing | seen |
| `$18 $BF` | ADPCM-A | `$00CA4A` player1, `$00E37A` players_climbing | seen |
| `$18 $C0` | ADPCM-A | `$00CA4A` player1, `$00E37A` players_climbing | seen |
| `$18 $C1` | ADPCM-A | `$00CA4A` player1, `$00E37A` players_climbing | seen |
| `$18 $C2` | ADPCM-A | `$00CA4A` player1, `$00E37A` players_climbing | seen |
| `$18 $C3` | ADPCM-A | `$00CA4A` player1, `$00E37A` players_climbing | seen |
| `$18 $C4` | ADPCM-A | `$00D48C` player1, `$00E6CE` players_climbing, `$01559A` boss_jeep | seen |
| `$18 $C5` | ADPCM-A | `$00D48A` player1, `$00E6C8` player2: `$C4` + 1 when `$FF(a4)` is set | seen |
| `$18 $C6` | ADPCM-A | `$008A56` collision, `$008A76` collision | seen |
| `$18 $C7` | ADPCM-A | `$005866` how_to_play, `$008AF0` collision | seen |
| `$18 $C8` | ADPCM-A | `$00566C` how_to_play, `$008AE4` collision | seen |
| `$18 $C9` | ADPCM-A | `$00F2FA` weapons | seen |
| `$18 $CA` | ADPCM-A | `$026008` boss_master_bot, `$0289C6` boss_tower | seen |
| `$18 $CB` | ADPCM-A | `$028154` boss_master_bot, `$028A7C` boss_tower | in the code |
| `$18 $CC` | ADPCM-A | `$02387E` boss_officer, `$023970` boss_officer, `$02BAE2` boss_tower, `$02BBCE` boss_tower | seen |
| `$18 $CD` | ADPCM-A | `$0238E6` boss_officer, `$0239D8` boss_officer, `$02BB4C` boss_tower, `$02BC38` boss_tower | seen |
| `$18 $CE` | ADPCM-A | `$025670` boss_frog, `$025768` boss_frog | seen |
| `$18 $CF` | ADPCM-A | `$0256CE` boss_frog, `$0257C6` boss_frog | seen |
| `$18 $D0` | ADPCM-A | `$01F304` boss_carroid, `$02A7B0` boss_tower | seen |
| `$18 $D1` | ADPCM-A | `$01F33A` boss_carroid, `$02A7F0` boss_tower | seen |
| `$18 $D2` | ADPCM-A | `$01E654` boss_master_kong | seen |
| `$18 $D3` | ADPCM-A | `$01E688` boss_master_kong | seen |
| `$18 $D4` | ADPCM-A | `$01EDB0` boss_carroid, `$01EFFA` boss_carroid, `$01F4C4` boss_carroid, `$022C04` boss_officer and 15 more | seen |
| `$18 $D8` | ADPCM-A | via object field | seen |
| `$18 $D9` | ADPCM-A | `$0033B4` intro | seen |
| `$18 $DA` | ADPCM-A | `$002FD8` intro, `$01E952` boss_master_kong, `$029F9A` boss_tower, `$02AE90` boss_tower | seen |
| `$18 $DC` | ADPCM-A | `$01D3C0` boss_robo_dog, `$0204C0` boss_carroid, `$029682` boss_tower | seen |
| `$18 $DE` | ADPCM-A | `$01DC36` boss_robo_dog, `$027AEC` boss_master_bot, `$027CCE` boss_master_bot | seen |
| `$18 $DF` | ADPCM-A | `$01859C` robots, `$01895C` robots | seen |
| `$18 $E0` | ADPCM-A | `$00FD02` weapons | seen |
| `$18 $E1` | ADPCM-A | `$01E158` boss_master_kong, `$01E3C0` boss_master_kong, `$01E5EC` boss_master_kong | seen |
| `$18 $E2` | ADPCM-A | `$0136C6` bats_mines, `$01C89C` scenery, `$01C988` scenery | seen |
| `$18 $E3` | ADPCM-A | `$0136C6` bats_mines, `$01C89C` scenery, `$01C8EC` scenery, `$01C988` scenery | seen |
| `$18 $E4` | ADPCM-A | `$0136C6` bats_mines, `$01C89C` scenery, `$01C8F6` scenery, `$01C988` scenery | seen |
| `$18 $E5` | ADPCM-A | `$013724` bats_mines | in the code |
| `$18 $E6` | ADPCM-A | `$013724` bats_mines | in the code |
| `$18 $E7` | ADPCM-A | `$013724` bats_mines | seen |
| `$18 $E8` | ADPCM-A | `$0137D8` bats_mines, `$025C94` boss_frog | in the code |
| `$18 $E9` | ADPCM-A | `$0137D8` bats_mines, `$025C94` boss_frog | seen |
| `$18 $EA` | ADPCM-A | `$0137D8` bats_mines, `$025C94` boss_frog | seen |
| `$18 $EB` | ADPCM-A | `$01E3C0` boss_master_kong, `$01E55C` boss_master_kong | seen |
| `$18 $EC` | ADPCM-A | `$006620` scroll | seen |
| `$18 $ED` | ADPCM-A | `$0292F2` boss_tower, `$0297BA` boss_tower, `$02989C` boss_tower | seen |
| `$18 $EE` | ADPCM-A | `$016530` stage_objects, `$0167C8` stage_objects, `$021CC4` spiders | seen |
| `$18 $EF` | ADPCM-A | `$012108` robots_special | seen |

## What nothing asks for

See [undocumented.md](undocumented.md).
