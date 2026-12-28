# Words of the game

Facts used as leads for the names. The code decides. Where the Japanese manual and another source differ, the program uses the manual's name and both are given here.

## The Japanese manual

Source: manual of the Japanese home cartridge, SNK 1991, 20 pages, given by the owner of the project. Names and facts only, none of its text or pictures.
The names in Latin letters are our transcription of the Japanese, except those that the ROM also writes.

| Subject | Manual | Other sources, code |
|---|---|---|
| Player 1 | Maxima; a human made into a robot, Leon Cruise | |
| Player 2 | Rocky; a machine, Tom Jeed, son of the doctor | |
| Doctor | Dr. Fron Jeed built the robots; he was kidnapped with his daughter Frontier | |
| Enemy group, city | Hell Jeed, Neo Detroit | the same |
| Last enemy | Dr. Hell Jeed | "the Professor" in the guide and on public pages; `HellJeed_Run` |
| Vehicle | Superconducting Buggy: cannot be hurt, for a limited time | comes with POWER METAL |

### Controls

| Control | Manual | Code |
|---|---|---|
| A | punch, use of the object held | bit 4 of the pad |
| B | jump, also from rope to rope | bit 5 |
| C | kick; power attack when the gauge holds a Cyber Ball | bit 6 (`$00C5F8`), the choice is at `$00C61C` |
| A and B | back kick | both bits tested together at `$00C3F8` (C). The How to Play screen shows C and B, a jump kick: another move |
| D | not used | no test found in the code of the players |
| Buggy | lever and A: dash, B: jump | |

### Power attacks

The gauge is byte `$D4` of the player, 6 at most (`$008AF6`). The attack is chosen from what it holds and takes one ball each time; the code agrees with the manual (C).

| Balls | Maxima | Rocky |
|---|---|---|
| 1, 2 | Gun Pulsar (`Players_GunPulsar`) | Gun Pulsar, the same routine |
| 3, 4 | Mega Smash (`Player1_MegaSmash`) | Atomic Burn (`Player2_AtomicBurn`) |
| 5, 6 | Mega Destroyer (`Player1_MegaDestroyer`) | Atomic Destroyer (`Player2_AtomicDestroyer`) |

### Items

| Item | Manual | Code |
|---|---|---|
| Life Tank | gives life back | two kinds: 2 units (`$008A54`) or the full 10 (`$008A74`) (C) |
| Cyber Ball | one more ball in the gauge | `$008AEE` (C) |
| Power Metal | the buggy | `$008A86` (C) |
| Weapons, from weak to strong | dog bone 1, arm of a robot 2, drum can 3, car 4 | the strengths were not checked |

### Enemies

| Manual | Our name before, or the guide's | Program |
|---|---|---|
| Armoured Soldier 1, the lowest rank | robots | `Robot_Run` |
| Armoured Soldier 2, iron balls on both arms | no certain match: perhaps the boxer robots, or the unused pictures with round fists | none |
| Bike Soldier | motorcycle | `BikeSoldier_Run` |
| Bird, dives from the sky | eagle | `Bird_Run`, `BirdChild_Run` |
| Dog | dog | `Dog` names |
| Mecha Ninja, with claws | not matched | none |
| Chameleon Army, spits a solvent | lizard | `Chameleon_Run` |
| Master Kong, throws its fist | Gorilla, boss of area 1 | `MasterKong_Run`, `TowerMasterKong_Run` |
| Carroid (CARROIDE in the title of area 2 in the ROM) | Car, boss of area 2 | `Carroid_Run`, `TowerCarroid_Run` |

The manual names no other boss: the names of the others stay those of the guide.

### Areas

| Area | Manual | Guide | Title in the ROM |
|---|---|---|---|
| 1 | forest around the town | Jungle | MECHANICAL FOREST ZONE! |
| 2 | collapsed highway | Highway | CRASH! CARROIDE! |
| 3 | swamp with sunken buildings | Main Street | DEEP TOWN! |
| 4 | streets, then the police station | Police Station | MAD! POLICE.MAN! |
| 5 | enemy robot factory | Factory | DEVILS FACTORY! |
| 6 | tower of the last enemy | Jeed Tower | LAST BATTLE OF JEED |

Not checked in the code: the three lives of a game. For the levels, the continues and the memory card see [menus.md](menus.md).

## Public pages

| Subject | Fact | Source |
|---|---|---|
| Players | player 1 is Maxima, player 2 is Rocky | [Wikipedia](https://en.wikipedia.org/wiki/Robo_Army), [Neo Geo fandom](https://neo-geo.fandom.com/wiki/Robo_Army) |
| Enemy group, city | Hell Jeed, Neo Detroit | the same pages |
| Last boss | the Professor (Dr. Hell Jeed in the manual) | the same pages |
| Stages | six levels, each with a sub-boss and a boss | the same pages |
| Objects | oil drum or barrel, wrecked car, robot arm used as a weapon | the same pages |
| Moves | PUNCH (A), KICK (C), JUMP (B), jump kick (C and B), DASH ATTACK, CYBER BALL, POWER METAL | How to Play screen of the ROM |

## Areas, enemies and bosses

Source: Robo Army FAQ/Walkthrough by Frank Grochowski, 2005, [GameFAQs](https://gamefaqs.gamespot.com/neo/582034-robo-army/faqs/34712), given by the owner
of the project. Names and facts only, none of its text. Most names are the author's own descriptions, not names given by SNK. The types are the numbers that the
spawn scripts of the ROM use; they were matched by the order of the enemies in the guide and by pictures taken in MAME in each area (forced start area).

| Area | Sub-boss (type) | Boss (type) |
|---|---|---|
| 1 Jungle | Robo Dog ($60), Jeep ($61) | Master Kong, "Gorilla" in the guide ($62) |
| 2 Highway | none | Carroid, "Car" in the guide ($65) |
| 3 Main Street | Eagle ($66) | Frog ($6B) |
| 4 Police Station | two Spiders ($AC makes two $6F) | Officer ($67) |
| 5 Factory | Commando ($6A) | Bubble-Bot ($68) |
| 6 Jeed Tower | Master Kong ($9E), Carroid ($C3), Officer and Dog ($CA, $C2) | Master-Bot ($6C), three stages |

| Enemy or object | Types |
|---|---|
| Robots | $20 to $2B |
| Shooter bots | $31 |
| Kicking robots, on the ground and beside the ropes | $41, $43, $44 and $46 |
| Boxer robots beside the ropes | $38, $39 |
| Robots on the ropes | $80, $81, $85 |
| Dogs | $50, $51, $55 |
| Bike Soldiers (motorcycles) | $52, $53 |
| Pyro bots | $71, $72, $7F |
| Birds, small Birds (eagles) | $79, $70 |
| Bats | $7A, $7B; in area 2 the guide says bat for $8A, which looks like a Bird |
| Scuba bots | $82, $83, $84, $88 |
| Mines, floating mines | $94, $95 |
| Shooting eyes | $86 |
| Spiders, Chameleon Army (lizards) | $69, $93 |
| Robots that throw parts | $75, $8B |
| Jet | $64 |
| Barrels, rolling barrels, cars, support beams | $5E, $5F, $5D, $5A |
| Prisoners | $C8, $CE |

## Not matched to the code

- Attacks without a shot of their own (charge, slash, punch, bite, club) and the three stages of Master-Bot: they are steps inside the routine of the boss.
- Two missiles of the Jeep, wall and rocket fist of Master Kong, web of the Spiders, homing missiles and laser of Master-Bot: no object identified with certainty.
- Laser, robot arm, dog leg: the routines of these items were not searched.
- Mecha Ninja and Armoured Soldier 2 of the manual: no type identified with certainty.
- Types $30, $33, $34, $36, $40, $42, $45, $47, $54, $6E, $73, $74, $76 to $78, $87, $89 and $92: no name in the guide or not seen on screen.
  Those that share a routine with a named type have its name.

Not read, refused by the network settings of the session: the NeoGeo Development Wiki (wiki.neogeodev.org) and StrategyWiki. The names of the NeoGeo Development
Wiki for the registers, the BIOS calls and the BIOS RAM were already in `symbols/bios/`.
