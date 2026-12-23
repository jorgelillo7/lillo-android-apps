# Fake-ad games (idea, a collection)

Status: **the first one, Summandos, is on Google Play** ([`engine/summandos`](../../engine/summandos)); the rest are ideas. Technology study: [fake-ad-games-tech.md](fake-ad-games-tech.md).

Mobile ads often show a quick, satisfying mini-game that the installed app barely contains. The
idea is a collection that delivers those ads as real games, as faithful to the ad as possible in
mechanics, pacing, camera and feel, with our own art, characters and names (never a game's name,
characters or look).

Leaving the Kotlin/Compose stack is allowed (Godot, Unity…) if real 3D or crowds of 1,000+ need
it. The engine is decided during the study and recorded in [decisions.md](../decisions.md).

Two kinds of target, both welcome:

- **The ad is fake**: the advertised game is something else, so the ad's mini-game does not exist
  as a full game. We build it.
- **The ad is real but the game is buried**: the mechanic is there, but every level ends in
  interstitials, coins, chests and "watch a video for ×8". We build the same mechanic without any
  of that: no ads, no currency, no purchases.

## Reference ads

What each ad shows, and what the advertised game really is. The ad is what we build.

| Ad mechanic | Seen in ads for | What the ad shows | What the real game is |
|---|---|---|---|
| Maths gates crowd runner — **game one** (v1 as a shooting squad, see below) | Top War, Last War: Survival; real games built on it: Count Masters: Crowd Runner 3D (the genre's reference: lead a crowd down a corridor through + / × gates to a horde at the end), Mob Control (a cannon at the bottom fires the crowd up lanes of gates at an enemy base), Weapon Craft Run (gates upgrade the weapon instead of the crowd) | A squad runs along a bridge, shooting or passing through blue gates (+20, ×2) and red ones (−15) to grow before a giant boss or an enemy army | Base-building strategy and resource management; Last War has a few similar mini-games early on |
| Number tower | Hero Wars | A knight picks which monster to fight by power (10 vs 5), absorbs the weaker ones and climbs to rescue a princess | Turn-based auto-battle RPG with little direct control |
| Pull the pin (rescue) | Homescapes, Gardenscapes | A character trapped in a burning or freezing house; pull pins in the right order to save him | Match-3 to earn stars and decorate a mansion |
| Pull the pin (treasure and lava) — **game two** | Evony: The King's Return, Royal Match, Homescapes | Pull pins so gold falls on the hero while lava or monsters fall elsewhere | Multiplayer empire strategy; a few pin levels added later |
| Makeover choices | Project Makeover | A dramatic story where someone needs a makeover; the ad picks the wrong choices on purpose | Match-3 with basic outfit and decoration choices |
| Lv. 1 to Lv. 100 | Mafia City | A level-1 crook robs a bank, picks money off the floor and becomes a boss surrounded by luxury | Static building management, timers and clan auto-battles |
| Unscrew by colour | Screwdom (and many screw-puzzle clones) | A 3D house or toy covered in coloured screws; rotate it, tap a screw and it flies to the box of its colour at the top (3 holes; a full box leaves and a new one comes) or to a 5-hole waiting row; pieces fall as their screws go; fill the waiting row and you lose | Close to the ad, but buried in ads, coins and rewarded-video multipliers after every level |
| Upgrade-with-cash tower defense | (screenshots to come) | Defend against waves, spend the cash on upgrades | — |
| Idle-arcade farm | (screenshots to come) | Cut corn, collect eggs, sell them, buy upgrades | — |

Other common ad mechanics to look at: draw a line to protect, rescue-the-hero doors, merge
soldiers, stack runner that builds a bridge, parking jam, colour sort.

## Game one: Summandos

Name: **Sumandos** in Spanish, **Summandos** in English (a *summand* is each number in a sum, and
both play on *Commandos*: a squad of sums). Package `com.jorgelillo.summandos` (English, like
every app's), folder `engine/summandos`. Outside the apps' question pattern on purpose: a game is
found by its mechanic, and a short name reads better on the icon. No look borrowed from
*Commandos*, a registered game title: only the word play.

## Game one: v1 scope (chosen by the owner)

- **A shooting squad, not a cannon**: a soldier runs up the track firing at the enemies coming the
  other way; the gates grow or shrink the platoon behind him, and every soldier shoots.
- **Weapon power-ups** on the track kill more enemies (spread, rate, damage), but they sit where
  taking one means missing a gate: a real trade-off between firepower and platoon size.
- **Maths for adults**: powers, roots, simple equations and percentages, all solvable in your head.
- **Think pause**: time stops for 5 seconds only at the hardest pairs of gates.
- **Nothing to sell**: no ads, no coins, no purchases.

## Game one: modes

Built: four modes on the same tracks, 30 generated levels each (10 in expert), chosen from the menu.

| Mode | Gates | Colours | Pace |
|---|---|---|---|
| **Easy** | `+20`, `−15`, `×2`, `÷2` | Teal grows, purple shrinks | Real time |
| **Normal** | Adds percentages, `×5`, operands as small sums (`×(3+4)`, `+21÷3`) | Teal / purple | Real time |
| **Grown-up** | Powers, roots, equations (`+x` over `3x+5=26`) | **All the same gold**: the colour gives nothing away | Real time, think pause before 1–3 gates a level |
| **Expert** (10 levels) | Two-step operands on both gates of every pair (`×(2³−5)`, `+(√144÷3)`, `+x` over `3x+4=x+18`), no weapons | Gold | A 5-second think pause before every gate; **the worse gate loses the level at once**, and the result card says what each gate would have left |

**Think pause**: time stops for 5 seconds only at the hardest pairs of gates.
- **Nothing to sell**: no ads, no coins, no purchases.

## Game one: modes

The owner wants more than the ad's single pace. Two modes on the same tracks and engine, the second with think pauses:

| Mode | Gates | Pace |
|---|---|---|
| **Classic** | What the ads show: `+20`, `×2`, `−15` | Real time, no stopping |
| **Maths** | Expressions solvable in your head: `×(12 ÷ 4)`, `+(5² − 10)`, `−2³`, `×√49`, a simple equation (`+x` where `3x = 21`), percentages (`+50 %`) | Real time, except the hardest pairs: **think pause** |

**Think pause**: only for the hardest pairs of gates (the generator rates each pair; the top tier pauses), time stops with 5 seconds to choose and a countdown on screen; no choice in time takes the left gate. Easy pairs never stop the run.

What makes Maths a puzzle: the better gate depends on the crowd you bring. With 20 units,
`×3` (60) beats `+30` (50); with 10 it loses (30 against 40). So gates are generated per level from
the expected crowd, the better one is never always the bigger number, and a test checks every
generated pair has exactly one better choice and stays within the mode's difficulty (operands,
operations, size of the intermediate results).

## Game one: competitors on Google Play (2026-11)

| App | Downloads | Rating | Ads / purchases | What it is |
|---|---|---|---|---|
| Count Masters: Crowd Runner 3D (Freeplay) | 100M+ | 4.5 | ads + IAP | The genre's reference: + / × gates, a clash at the end |
| Mob Control (Voodoo) | 100M+ | 4.0 | IAP | A cannon fires the crowd at an enemy base; cards, champions |
| Epic Crowd Run 3D | 5K+ | 4.4 | ads + IAP | Count Masters clone |
| Math Runners: Crowd War | 10K+ | — | ads | Crowd runner with maths gates |
| Math Runner 3D (practical.labs) | 10+ | — | none | **Closest**: "is +25 better than ×2? it depends on your crowd", plus sums on the road; coins |
| Math Rush (tinhammer) | 1+ | — | ads + IAP | **Closest**: add / × / − / % gates, pick the bigger result, 200 levels |
| Math Blob Run, Race to Learn, Run with Math… | 500–100K+ | 4.4 | mixed | Kids' "run through the right answer" quizzes, not crowd maths |

Complaints about the big two are ads (30–60 s, unskippable, missing rewards) and pay-to-win.

**Honest reading**: comparing gates by the crowd you carry is not new, two tiny apps already do it.
Nobody stops time to think, nobody goes past the four operations and percentages (powers, roots,
equations), and no crowd game is free of ads, coins and purchases at once. The room is "done
well, for adults who like mental maths, with nothing to sell", not a new genre.

## Leads

- KFC's "Original Fake Games": playable versions of fake ads (rolling barrels, a trapped king, a
  giant pin). [The Drum](https://www.thedrum.com/opinion/2025/04/08/why-we-made-phony-game-ads-reality-kfc)
- A developer who turned fake ads into a real game. [80.lv](https://80.lv/articles/game-developer-turned-fake-mobile-game-ad-into-real-game)
- "Fake Mobile Game", a parody with maths gates and knights. [itch.io](https://ray3d.itch.io/fake-mobile-game)
- Games that really play like the ads (forum thread). [Straight Dope](https://boards.straightdope.com/t/games-which-actually-play-like-the-fake-mobile-ads/1003054)
- Pull the pin, its history and effect. [PocketGamer.biz](https://www.pocketgamer.biz/the-evolution-of-pull-the-pin-why-is-this-a-good-thing-for-the-games-industry)
- How fake games fail expectations (study). [Penn State](https://psu.edu/news/research/story/five-ways-fake-mobile-games-fail-meet-advertised-expectations)

## The study should answer

- Which ads to build first, and whether they ship as one app with many games or one app each.
- The engine: Compose Canvas with fake perspective, or Godot/Unity for real 3D and big crowds.
- What each game needs beyond the ad's 30 seconds to stay fun: levels, upgrades, difficulty curve.
