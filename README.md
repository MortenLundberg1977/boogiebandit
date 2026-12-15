# Boogie Bandit

*New York, 1977. The disco never stops, and neither do you.*

A top-down getaway game for the Commodore 64, written in 6502 assembly. You are
Vinnie "Boogie" Marchetti: drive a 70s sedan through a big smooth-scrolling
New York, pull the job at the bank the
arrow points to (KAPOW! ZOWIE! KACHING!), shake off the police, change cars or
get a new paint job, and bring the loot to your friend's house in the suburb.

**Download:** [boogiebandit.d64](https://github.com/MortenLundberg1977/boogiebandit/releases/latest/download/boogiebandit.d64)
(disk image, `LOAD"BOOGIE",8` then `RUN`) or
[boogie.prg](https://github.com/MortenLundberg1977/boogiebandit/releases/latest/download/boogie.prg),
the latest version; older ones on the [Releases](https://github.com/MortenLundberg1977/boogiebandit/releases) page.

**REU edition:** [boogie-reu.prg](https://github.com/MortenLundberg1977/boogiebandit/releases/latest/download/boogie-reu.prg),
also on the disk image (`LOAD"BOOGIE REU",8`). The same game, plus extras
for machines with a RAM Expansion Unit (a 1764/1750, or a Kung Fu Flash or
emulator with its REU switched on): when Vinnie is busted, the front page of
THE DAILY BOOGIE shows his lineup photo (six different front pages: BUSTED!,
GOTCHA!, NABBED!, CAUGHT!, JAILED!, THE END!; until fire or SPACE), and every new
job plays one of three driving tunes ("Getaway Groove", "Hot Asphalt",
"Midnight Meter"), never the same twice in a row. Before a card shop job
Vinnie ponders in a thought cloud which card to take. A yellow REU badge on the title
picture shows that the REU was found. Without an REU it plays exactly like
the standard one.

The REU edition also plays a little differently (since 2.15.0):
- **The mechanic:** the paint garage is a mechanic now. Up, down and fire pick
  a new paint job ($300, as before), a tuned engine ($500: about 10% more top
  speed and acceleration a stage) or better tires ($500: about 10% sharper
  turns and more grip a stage), up to stage 3 each. The tuning belongs to the
  car: steal another car, take a bus, get busted or start a new game, and it
  is gone.
- **Pew Pew or Wits and charm:** at each bank or card shop a thought cloud
  asks how to do the job (up, down and fire). Pew Pew is the robbery as
  always. Wits and charm is a talk with the teller in three rounds, in a box
  over the street: pick Vinnie's answer from three: one charming, two where
  he fumbles it ("IS THAT A GOLD TOOTH?"). Two good answers: a quiet
  job, the loot without an alarm, no wanted star, no guard. Otherwise the
  alarm goes off: the loot, a wanted star and one more police car than usual.
- **Just looking:** walk into any other bank or card shop and Vinnie asks
  something silly ("CAN I BORROW YOUR BATHROOM?", "DO YOU SELL GOLDFISH?");
  the teller or the owner answers, and he is back on the street (2.16.0).

The logo on the title picture shines (2.16.0).

![Title](screenshots/1_title_b.png) ![Robbery](screenshots/5_robbery_1.png)
![Chase](screenshots/10_chase.png) ![City map](screenshots/11_city_map.png)
![Officer shooting](screenshots/16_officer_shooting.png) ![Paint garage](screenshots/15_paint_garage.png)
![Guard on foot](screenshots/20_guard.png) ![Friend's house](screenshots/21_friends_house.png) ![Dancers](screenshots/22_dancers.png)

## How to play

- Every job has a timer (top, next to the fps). Rob the place before it runs
  out, or that job is off and you lose a heart.
- Each robbery adds a wanted star, and that many police cars come after you.
  A guard comes out of the door behind you too (green; at a card shop the
  purple owner). After two seconds he runs after you, a bit slower than
  you walk; get to the car, or around a
  block, before he grabs you.
  Lose them all and you get a $500 bonus. If one catches you, you're BUSTED!
- The city is 8 avenues by 16 streets, with 16 banks and 16 card shops to
  rob (CARDS sign with a playing card; a smaller take
  of $200-$900). The first target is different each game.
- The loot only counts once it is at your friend's house, out in the green
  suburb at the south end of town (the yellow roof, bottom left; yellow on the
  city map). Stop in his driveway, but not in the getaway car (steal another
  one or have it repainted first), or walk up the driveway on foot; and not
  with the police after you: SAFE!
  LEVEL UP! The loot goes
  to your score with a $1,000 x level bonus, and the police start gentle
  again. You can do several jobs before you go there, but the police get
  tougher with each one. When you carry loot in a clean car, the arrow
  turns to your friend's house.
- If one catches you, you're BUSTED!: the police keep your car and all the
  loot you carry, and you go on on foot.
- Steal a parked car: walk up to one and press fire. During a chase, the
  police only notice if one of them is very close; otherwise they lose your
  trail. Stolen cars are back in their spots next game.
- The police get tougher with every bank you rob. The first chase is a single
  slow car. After that, officers stop, get out and shoot (dodge the bullets
  or duck behind a building), and from the third job on they set up
  roadblocks ahead of you. You can just squeeze past one on the sidewalk.
- Six paint garages (look for the yellow PAINT sign; small yellow marks on
  the city map). Stop inside the spray booth: $300 for a new colour, paid
  from the loot you carry (else from your score; always a
  different one; it takes a second). Your car is then no longer the getaway
  car, so you can take the loot to your friend's house in it, and during a
  chase the police lose your trail.
- The arrow (lower left): press A to switch between the next job (yellow
  arrow), your friend's house (green), the nearest paint garage (pink) and
  the nearest disco (purple).
- Three discos in town (DISCO sign, a glitter ball on the black roof). Walk
  in on foot: DISCO! Vinnie dances, the police lose his trail (ESCAPED!,
  $500), the chopper flies off and one wanted star goes.
- The police get tougher the more often you escape them in a game: slow at
  first and quick to give up, from about 20 escapes nearly as fast as your
  car and harder to shake off.
- The police chopper: from your fifth escape, a chase with three wanted
  stars brings a helicopter
  (a gunship seen from above, its rotor spinning; the REU edition needs the
  REU for it).
  While it follows you there is no escape: police cars keep coming, and a
  paint job or a stolen car does not fool anyone. It is a bit slower than
  your car, so a long run can leave it behind (it gives up two screens
  away), or lose it at a disco.
- Ram a cab or a parked car at full speed and Vinnie goes through the windscreen, three car
  lengths down the road. Walk back to the car (or steal another).
- Three hearts, then game over. The best five bandits make the table on the
  title screen, with the whole gang dancing under it.
- Watch out for the yellow cabs, and the city bus: it stops at every bus stop
  (the signs along the avenues) for two seconds. While it waits there you can
  hijack it: walk up to it and press fire. It is slower than a car, but it
  is not the getaway car.
- On foot you can't walk through cars, cabs or the bus.
- Saving (when the game was started from the disk, e.g. the .d64 on a Kung
  Fu Flash or a real 1541): the high score table is saved to the disk
  whenever someone makes it, and loaded at start. Press F1 while playing: the
  city map opens and the game is saved (score, hearts and level; the job
  under way and the loot you carry are not), GAME SAVED in the corner, or NOT
  SAVED without a disk. On the title pages F1 continues the saved game
  ("F1 CONTINUES SAVED GAME" above the table), starting with a fresh job.
  Both editions use the same file, BOOGIE SAVE.

## Controls (joystick in port 2)

| | |
|---|---|
| Up / down | accelerate / brake and reverse |
| Left / right | steer (on foot: walk) |
| Fire | get out of the car (nearly stopped), get back in (next to it), steal a parked car (next to it) |
| SPACE | city map (fire or SPACE to drive on) |
| F1 | save the game (on the title: continue the saved game) |
| M | music on / off |
| A | the arrow: next job / friend's house / nearest paint garage / nearest disco |
| D | raster time bar in the border (CPU time of each frame) |

Floor it from a standstill or slide through a corner and you leave rubber on
the road. The car turns smoothly, in 32 directions.

## Building

Needs Java, `KickAss.jar` in the parent folder (or `KICKASS_JAR` set) and
VICE (`x64sc`, `c1541` on `PATH`).

```
build.bat run
```

builds `build\boogie.prg` and a disk image `build\boogiebandit.d64`, and
starts VICE. On a real C64 from the disk:
`LOAD"BOOGIE",8` then `RUN`.

With a Kung Fu Flash cartridge on USB, every `build.bat` also sends the game
straight to the C64, which starts it. The C64 must show the Kung Fu Flash menu
(press the cartridge button first: a running game is not stopped); otherwise
the build says "Not sent" after 20 seconds (`KFF_WAIT`) and carries on.
`build.bat nosend` skips sending. This uses `ef3usb.exe`, the modified EasyFlash 3 USB tool from the
[Kung Fu Flash repository](https://codeberg.org/KimJorgensen/KungFuFlash/src/branch/master/3rd_party/ef3utils),
looked for in `..\tools\ef3utils` (or set `EF3USB_EXE`). The cartridge's COM
port is found automatically; set `KFF_PORT` (e.g. `COM3`) to choose it.

All graphics, the title picture, the fonts and the music are generated at
build time from the sources; there are no binary assets.

Made in 2026 by Morten.
