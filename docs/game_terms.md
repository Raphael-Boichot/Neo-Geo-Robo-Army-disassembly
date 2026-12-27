# Words of the game

Facts taken from public pages, used as leads for the names. The code decides.

| Subject | Fact | Source |
|---|---|---|
| Players | player 1 is Maxima, player 2 is Rocky | [Wikipedia](https://en.wikipedia.org/wiki/Robo_Army), [Neo Geo fandom](https://neo-geo.fandom.com/wiki/Robo_Army) |
| Enemy group, city | Hell Jeed, Neo Detroit | the same pages |
| Last boss | the Professor | the same pages |
| Stages | six levels, each with a sub-boss and a boss | the same pages |
| Objects | oil drum or barrel, wrecked car, robot arm used as a weapon | the same pages |
| Moves | PUNCH (A), KICK (C), JUMP (B), jump kick (C and B), DASH ATTACK, CYBER BALL, POWER METAL | How to Play screen of the ROM |

## Areas, enemies and bosses

Source: Robo Army FAQ/Walkthrough by Frank Grochowski, 2005, [GameFAQs](https://gamefaqs.gamespot.com/neo/582034-robo-army/faqs/34712), given by the owner
of the project. Names and facts only, none of its text. Most names are the author's own descriptions, not names given by SNK. The types are the numbers that the
spawn scripts of the ROM use; they were matched by the order of the enemies in the guide and by pictures taken in MAME in each area (forced start area).

| Area | Sub-boss (type) | Boss (type) |
|---|---|---|
| 1 Jungle | Robo Dog ($60), Jeep ($61) | Gorilla ($62) |
| 2 Highway | none | Car ($65) |
| 3 Main Street | Eagle ($66) | Frog ($6B) |
| 4 Police Station | two Spiders ($AC makes two $6F) | Officer ($67) |
| 5 Factory | Commando ($6A) | Bubble-Bot ($68) |
| 6 Jeed Tower | Gorilla ($9E), Car ($C3), Officer and Dog ($CA, $C2) | Master-Bot ($6C), three stages |

| Enemy or object | Types |
|---|---|
| Robots | $20 to $2B |
| Shooter bots | $31 |
| Kicking robots, on the ground and beside the ropes | $41, $43, $44 and $46 |
| Boxer robots beside the ropes | $38, $39 |
| Robots on the ropes | $80, $81, $85 |
| Dogs | $50, $51, $55 |
| Motorcycles | $52, $53 |
| Pyro bots | $71, $72, $7F |
| Eagles, small eagles | $79, $70 |
| Bats | $7A, $7B; in area 2 the guide says bat for $8A, which looks like an eagle |
| Scuba bots | $82, $83, $84, $88 |
| Mines, floating mines | $94, $95 |
| Shooting eyes | $86 |
| Spiders, lizards | $69, $93 |
| Robots that throw parts | $75, $8B |
| Jet | $64 |
| Barrels, rolling barrels, cars, support beams | $5E, $5F, $5D, $5A |
| Prisoners | $C8, $CE |

## Not matched to the code

- Attacks without a shot of their own (charge, slash, punch, bite, club) and the three stages of Master-Bot: they are steps inside the routine of the boss.
- Two missiles of the Jeep, wall and rocket fist of the Gorilla, web of the Spiders, homing missiles and laser of Master-Bot: no object identified with certainty.
- Power up, laser, robot arm, dog leg: the routines of these items were not searched.
- Types $30, $33, $34, $36, $40, $42, $45, $47, $54, $6E, $73, $74, $76 to $78, $87, $89 and $92: no name in the guide or not seen on screen.
  Those that share a routine with a named type have its name.

Not read, refused by the network settings of the session: the NeoGeo Development Wiki (wiki.neogeodev.org) and StrategyWiki. The names of the NeoGeo Development
Wiki for the registers, the BIOS calls and the BIOS RAM were already in `symbols/bios/`.
