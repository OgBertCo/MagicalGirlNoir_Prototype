# Magical Girl Noir

## Case 01 · The Missing Minutes

Three girls from the high school newspaper investigate a robbery at the neighborhood jeweler. They can follow a clue into the city's shadow by sticking on a false mustache and saying something terribly world-weary. The outfit changes. They are still sixteen. The mustaches came twelve to a sheet.

A compact single-player mystery in present-day Bellflower. Daylight has the candy colors of an after-school anime. Across the cut, the same town is a rain-streaked black-and-white crime picture. The girls play their new roles in absolute earnest, even when a mustache is coming unstuck.

## The club

| Lead | Day job and look | Private eye | Trick weapon | Special | HP |
|---|---|---|---|---|---|
| Rina Aki | Reporter, coral side ponytail and star clip. Has never met a deadline she couldn't chase. | Red, charcoal trench and curling handlebar | Hot Lead, a fountain-pen repeater that sends a line of ink through suspects | Stop Press, a dash | 125 |
| Sumi Kurose | Photographer, blue bob and round glasses. Takes the facts personally. | Specs, pale fedora and pencil mustache | Flashbulb, a box camera with a scatter of flash powder | Overexpose, a stunning flash | 135 |
| Momo Bell | Treasurer, honey buns and gold ribbons. Keeps receipts for everything. | Big Bill, derby and walrus mustache | Petty Cash, a coin launcher with guided change | Rain Check, a portable shield | 145 |

Paired chibi voxel bodies share proportions and hair cues. Day means sailor collars, bows and satchels. The other side gets lapels, hats, gloves and three styles of glue-on whiskers. Each girl takes one daylight lead and two night shifts.

![The press club's two identities](docs/images/noir_title.png)

## Detective kits

| Weapon | Ammunition | Firing behavior | Trick on 1 |
|---|---|---|---|
| Hot Lead | 18 ink shots, 300 reserve | A fast line of ink can pierce two targets. | Stop Press dashes in the movement direction. It holds two charges and regains one every three seconds. |
| Flashbulb | 8 flashes, 48 reserve | Each flash throws ten pellets. Aiming tightens the spread. | Overexpose stuns nearby Negatives for 2.6 seconds within 12 meters. |
| Petty Cash | 24 coins, 200 reserve | Coins bend toward a visible enemy within 14 degrees of the shot. | Rain Check sets up a six-second barrier in front of Momo. |

All three have a 120-point slow-motion gauge. Press **2** for three seconds of Freeze Frame, or aim during a sprint or slide. Kills return 14 gauge points and up to 5 HP. A magazine reloads when empty. All three carry fists as a backup. The first 2.8 seconds of each fight are safe. Hits grant another 0.32 seconds to escape a burst.

## The Negatives

| Opponent | HP | Behavior |
|---|---|---|
| Cutout | 50 | Fires bursts of ink at street level. |
| Snip | 40 | Rushes the player with a short windup before a close-range slash. |
| Long Shot | 55 | Telegraphs a precise shot across the room. |
| Ring Binder | 145 | A heavy that fires three large ink blots. |
| The Cut | 1,250 | A projector-headed strip of film. He calls for a retake at two-thirds and one-third health, bringing more Negatives onto the set. |

## Bellflower

The shopping lane has striped awnings, pink trees and a coin photo booth. The booth leads to wet brick alleys and a darkroom full of enlargers. The school has wood floors, desks, records and turquoise trim. Its negative runs through the record exchange and a padded broadcast studio. Outside the Starling, a gold marquee hangs over the ticket window. Inside, velvet seats and ticking projectors lead to a final checkerboard theater. Each location has its own level theme.

The daylight interface uses cream paper and pink ink. Each transformation wipes from a school portrait to the same girl's detective portrait. The streets and interiors lose their color under film grain and a vignette, with driven rain in Flash Alley. A few HUD colors identify the detective and guide the player. The pause page shows the actual voxel costume alongside a line from her private thoughts.

## Case route and story spoilers

The long-lost Witness Stones hold what Bellflower saw (ruby), heard (sapphire) and swore (amber). The villain is the Cut, the strip of discarded film that has spent a century on the projection-room floor. He wants to edit the town so nobody can testify that he stole it. Each recovery restores a different piece of evidence. In the end, an uncut promise on a cheap school recording undoes him.

| # | Stage | Lead | Play and revelation |
|---|---|---|---|
| 01 | A Hole in the Afternoon | Rina · investigation | Visit Lark & Son. Interview the jeweler, inspect the intact case and look at the photo booth. Find how a thief got through sealed glass. |
| 02 | Flash Alley | Rina · FPS | Follow the booth's negative into a rain-soaked backstreet. Fight through the contact sheets and reach the darkroom. |
| 03 | Prints Charming | Sumi · FPS | Smash the enlargers and recover the ruby. A developed frame shows a school broadcast with no sound. |
| 04 | Dead Air Club | Sumi · investigation | Interview a clubmate, check the broadcast log and inspect a record. Trace a sound that arrived before it was played. |
| 05 | The B Side | Momo · FPS | Pursue the signal across the record stacks. Open the studio using its pass and get to the transmitter. |
| 06 | Please Hold | Rina · FPS | Keep the airwaves open under attack to retrieve the sapphire. A voice promises a free show at the old cinema. |
| 07 | Admit Three | Momo · investigation | Compare a ticket, a poster and an usher's testimony. Deduce which screening can still be changed. |
| 08 | Reel Trouble | Sumi · FPS | Break the splicers feeding the projection room, fight through the stalls and reach the last reel. |
| 09 | The Final Cut | Momo · FPS | Face the Cut in his theater, recover the amber and play back his promise. Return the jewels and file the story before homeroom. |

## How it plays

- Three hand-built third-person stages. Walk 2.8 m/s, run 6.2. Explore freely, examine objects and interview witnesses. A notebook retains evidence for comparison. Wrong answers give specific hints and unlimited retries. A correct inference earns the dramatic transformation.
- Six authored first-person stages. Base movement is 7.2 m/s with a 10 m/s sprint. Rina moves at base speed, Sumi is 4% faster and Momo is 3% slower. The existing jump, slide, kicks, wall kicks, mantling and hurdles remain available. Health and ammunition reset on entry and retries.
- The normal campaign saves the next stage in `user://missing_minutes.cfg` after each completed one. Case files lets players visit all nine stages independently. A replay, editor test or direct stage launch leaves the checkpoint untouched. Clues last for the current investigation attempt.
- English dialogue, newspaper layouts, comic portraits and original models. Speech stays skippable. Combat subtitles and the highlighted bylines in the ending follow the current speaker.

## Sound and performance

The press club performs its own detective serial. Rina starts in a stage whisper and loses it when the glue catches her teeth. Sumi almost gets away with her deadpan delivery until she confuses the yearbook photographer with the coroner. Momo can sustain a shakedown right up to the discovery of exact change.

| Character | ElevenLabs voice | Direction |
|---|---|---|
| Rina / Red | Clover | Eager reporter doing her best gravelly confessional |
| Sumi / Specs | Molly Cool | Precise, slightly nasal, dry even under fire |
| Momo / Big Bill | Anne Marie | Mob boss until the subject turns to bargains |
| Mr. Lark | Ozzy | Flustered shopkeeper |
| Pia | VALF | Breathless school announcer |
| Velvet | Alice | Unflappable head usher |
| The Cut | Blackwood | A villain convinced he should have top billing |

The title, nine stages and newspaper ending each have a score. The daytime arrangements feature bright keys, flute and clarinet. The action tracks bring in growling saxophones, muted brass, breakbeats and the orchestra for the final reel. A stage's music carries from its case card into play. Shop traffic, school hallways, rain, studio crackle and projector chatter place the action. Hot Lead clacks like a typewriter, Flashbulb cracks like flash powder and Petty Cash spits coins.

The [recording catalog](game/defs/recordings.json) links every selected ElevenLabs take to its local Ogg Vorbis file. [NoirAudio](game/noir/soundtrack.gd) switches sound banks, queues lines and dips the music and action under speech. The player's mix lives in `user://noir_mix.cfg`. The [mic test](game/noir/mix.gd) lets players hear the two jokes per detective without disturbing a paused radio exchange.

## Milestones

1. Build the paired cast, weapons and title. Check the character sheets and firing range.
2. Connect the first investigation to a transformation, shootout and return to the case file.
3. Complete the remaining investigations, fights, stone recoveries, boss and newspaper ending.
4. Verify the campaign, combat balance, checkpoint and level editor with the [test runs in the README](README.md#run-or-test-a-stage).

## Project files

- The [casebook](game/defs/casebook.gd) holds the stage sequence, interviews, detective tips and deductions. [Game scripts](game/noir) drive the two modes, scene changes, title and ending.
- The [level files](game/levels) pair each `noir_*.txt` grid with a JSON sidecar. Keep the sidecar ID when editing a case map so F5 uses the right game mode.
- [Cast and weapon builder](game/tools/noir_cast.gd) and [prop builder](game/tools/noir_props.gd) generate the original voxel assets. [Art notes](game/assets/noir/ART.md) record the portrait atlas and its prompt.
- The [engine reference](docs/ENGINE.md) covers BERT-FORGE. Its sample data and tools remain available separately.

## Decisions

- 2026-12-23 · Free inquiry, hints and retries, brisk forgiving shooting with trick weapons and slow motion. Keep the engine generic and preserve the sample as a development reference. The main game opens directly into this case's title screen.
