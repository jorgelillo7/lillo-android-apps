# Monster-taming RPG ("Lillomon", working title): study and proposal

Status: **in open testing on Google Play** (`engine/lillomon`): Coslada and San Fernando up to the
first stamp, 37 creatures. The first full release is three stamps and 50 to 60 creatures, finished
well; the rest of this plan comes after it. What the game does today is in
`openspec/specs/lillomon/`. The owner's brief: a creature-collecting RPG for Android in the
classic handheld mould (about 150 creatures, nine badges, run, bike, fish, cross water), modernised,
with a top-down 2D look like an RPG Maker game, set in the Corredor del Henares, mixing ideas from
the monster-taming genre, from partner-monster games with branching evolutions, and from the old
console RPGs with spell ranks. **Nothing copied**: no creature, name, map, story, text, sprite or
music of any existing game. Standing terms: free, no ads, no purchases, no account, no server.
Written 2026-12-08.

Costs use one unit: a **session** is one focused working session that ends in a reviewable PR.

## 1. What can and cannot be used

Not legal advice; the line the plan is drawn on.

| Free to use (ideas, rules, genre) | Not used (someone's expression or trademark) |
|---|---|
| Catching, raising and evolving creatures; turn-based battles with four techniques | Any existing creature: its design, silhouette, name or cry |
| Eight leaders with a badge each, a final league, a rival | Any existing game's map, towns, story, dialogue or music |
| Running, a bike, fishing, crossing water | Trademarked words (the genre leader's game, ball and encyclopedia names) |
| Elements with strengths and weaknesses; damage formulas (maths) | An existing type chart with its names, or an existing move list |
| Pixel art in a 16-bit handheld style; a top-down tile world | Sprites, tiles or screens traced from, or laid out like, an existing game |

- **Rules of our own anyway.** A type chart and move list written from scratch are safer and make
  a better game: nobody plays it from memory.
- **Patents.** The genre's recent lawsuit was about patents on modern mechanics (aiming and
  throwing a capture item in real time, riding creatures), not copyright; by mid-2026 a US patent
  on summoning a character to fight had been revoked and a Japanese capture application rejected,
  and the suit had been narrowed to an old version of the defendant's game. The court's opinion was
  due in November 2026 and was **not found**: check it before release. Menu-driven, turn-based
  capture is the oldest form and the one this plan uses.
- **Precedent.** Coromon (about 4.5M installs, 4.5), EvoCreo (1.8M, 4.2) and EvoCreo 2 (paid,
  4.7), and Nexomon are on Google Play with their own creatures and worlds (section 1b).
- **Real places, invented people.** Town names of the Corredor del Henares are place names and
  free to use. No real person appears: every leader, the rival and the final champion are invented
  characters, and no real business or brand is drawn or named.
- **Name.** A web search found no game, app or trademark called "Lillomon". Before it is fixed:
  search the EUIPO and Spanish registers (Google Play has none, section 1b). The "-mon" ending is used by several
  unrelated games.

## 1b. Competition on Google Play

Read from each listing on 2026-12-08 (English listing, US store).

| Game (developer) | Installs | Rating (reviews) | Price | Ads / IAP | Size of the game | Updated |
|---|---|---|---|---|---|---|
| Coromon (Freedom Games) | 1M+ | 4.6 (24.6K) | Free start, $4.99 unlocks the story | IAP | 120+ creatures, 6 zones, online duels, difficulty settings | Sep 2025 |
| Nexomon: Extinction (VEWO) | 1M+ | 4.6 (52.4K) | First chapter free | ads + IAP | 381 creatures, 9 elements | Jun 2026 |
| Nexomon (VEWO) | 1M+ | 3.9 (56.1K) | Free start, $0.99 unlocks | ads + IAP | 300+ creatures, 10 regions, 7 starters | Jun 2026 |
| EvoCreo (ilmfinity) | 1M+ | 4.4 (56.1K) | Free | ads + IAP | 170+ creatures, 30 hours, offline, arena | Oct 2026 |
| EvoCreo 2 (ilmfinity) | 100K+ | 4.7 (20.6K) | $4.99 | IAP (DLC), no ads | 300+ creatures, 200+ moves, 100+ traits, offline | Nov 2026 |
| Battlemons (FDG) | 100K+ | 4.3 (3.8K) | Free | ads + IAP | 56 creatures, 10 elements, 5 regions, stamina, auto battle | Nov 2026 |
| Siralim 3 (Thylacine) | 10K+ | 4.7 (1.1K) | $4.99 | none | 700+ creatures, random dungeons, gamepad | Jul 2019 |

### What players say

- **Paywalls and ads are the loudest complaint.** Nexomon: "free, up till the third boss, then you
  are REQUIRED to make a purchase"; Nexomon: Extinction: "an ad before and after every capture";
  Coromon: a player stopped at the paywall after three years of the demo. The two best rated
  (EvoCreo 2, Siralim 3) are the ones with no ads, and say so in their listings.
- **Slow and grindy battles.** Coromon: "grindy at times, battles are sometimes slow"; Battlemons:
  "our turn takes a lot of time". Players ask for a faster battle speed.
- **Too little variety between creatures' moves.** Nexomon: Extinction: "not a massive amount of
  move variety"; EvoCreo: "too few attacking abilities… a lot are similar".
- **Lost saves.** Nexomon and EvoCreo reviews both tell of progress gone on reinstall.
- **What is praised**: pixel art and creature designs, roaming "without being level gated",
  difficulty options, a story with humour, nicknames for creatures (asked for where missing).
- The comparison with the genre's leader is made in almost every review, as praise: "clearly took
  inspiration… but improved on them with their own originality". None of these games was taken down.

### The gap

Every one of them is a fantasy world in English, big (120 to 700 creatures) and paid for somehow.
None is **free with no ads and no purchase**, none is set in **a real place its players know**,
and none is written in Spanish first. That is the room for this game: smaller (150), whole and
free, quick battles (a speed setting from the start), techniques that differ, a save that
survives a reinstall (Android backup, plus an export link), and the towns of the Corredor.
No app on Play is called Lillomon or close to it (nearest: "Lillio", a nursery app; "Drakomon").

## 2. The game in a few lines

A child of Coslada gets a first creature and follows the Corredor east, town by town, earning
**sellos** (badges), comes back by train through Vallecas for the ninth, crosses a fairground
by night and reaches the Liga in Madrid and, at its top, the **President of the Community**, an invented character. A rival from the
same street keeps turning up. A thread runs under it: something is waking the old creatures of the
Henares (the river, the Roman city under Alcalá), and the player finds out why.

### The world: the Corredor del Henares

| # | Town | Its place in the game |
|---|---|---|
| start | **Coslada** | Home, the first creature, the mascot in the square of Valleaguado |
| 1 | **San Fernando de Henares** | Riverside woods and the old royal factory: first leader |
| 2 | **Mejorada del Campo** | Where the Henares meets the Jarama; a hand-built cathedral of scrap as a puzzle dungeon |
| 3 | **Torrejón de Ardoz** | A park of miniature monuments as a second puzzle dungeon |
| 4 | **Paracuellos de Jarama** | A detour north of Torrejón: the cliffs over the Jarama; the bike |
| 5 | **Alcalá de Henares** | The biggest town: university, storks on every tower, the Roman city below as the long dungeon |
| 6 | **Los Santos de la Humosa** | A village on a height south of the river, reached over the hills of **Villalbilla**; gypsum gullies |
| 7 | **Meco** | Cereal plains, wind, steppe birds; a station a long walk from its town |
| 8 | **Rivas-Vaciamadrid** | Lagoons and cliffs by the Jarama, south of Mejorada, on the way to the city |
| 9 | **Vallecas** | Into the city: the last leader on the seven hills of the Cerro del Tío Pío, the hardest streets |
| before the league | **The fairground** | An invented amusement park in the Casa de Campo, closed for the night: the last dungeon, its rides as the way through |
| league | **Madrid, Puerta del Sol** | The Liga and the President, in the building with the clock |
| after the ending | **Guadalajara province** | Over the regional border once the Liga is won, each town with a stamp of its own: **Villanueva de la Torre** (the first town across), **Alovera** ("Madrid's beach", an artificial lagoon with sand: the joke is that Madrid's beach is in Guadalajara; the real one is a project expected to open in summer 2028, so the game's has a name of its own and its state is checked when the town is built), **Azuqueca de Henares** (warehouses, glass and lagoons, the best fishing), **Guadalajara** (the palace town at the end of the line) and **Hita**, a walled hill village with cellars dug into the hill as caves, whose summer medieval fair is the last challenge: a **tournament in the lists**, fight after fight with no rest between, against knights and masked botargas |

- **Nine badges, and the game says so**: people remark that everywhere else there are always
  eight (no other game is named). The badges are won in one fixed order, the one above: each
  leader's gift opens the road to the next, so every path a player can take has been played.
- **The badges are stamps on a pass** (*credencial*), as on a pilgrim's way: fourteen in all with
  the five of Guadalajara. Lost pilgrims turn up along the route. The shell and the arrow are
  drawn by us; the official emblem of the real way is not used.

Every badge is won in the Community of Madrid, so its President is the champion of all of them.
The fairground is our own: no real park's name, rides, mascots or layout.
Hita's tournament is our own event in the spirit of a medieval joust: the real festival's name,
programme, performers and organisers are not used.

Routes follow what is really there: the Henares and the Jarama (water to cross and fish), the
railway and the A-2, the cerros (Viso, Ecce Homo), the Vía Verde for the bike. **The commuter train is
fast travel**: a station opens once its town is reached. In the game it is called "Lejanías", with a sign of
its own drawn from nothing, never the real service's name or mark.

### The real ground

Towns are drawn from what is there, their quarters kept, as little invented as possible. A study
of each town (quarters, layout, landmarks, feasts, what to leave out) was made in December 2026
from Wikipedia, OpenStreetMap and town sites; these are the facts the maps rest on. Each is
checked again when its town is built.

- **The Henares** runs east to west through the whole route and meets **the Jarama** north-west
  of Mejorada; the Jarama runs north to south under Paracuellos' cliff and east of San Fernando.
- **The railway and the A-2** follow the north bank: Guadalajara, Azuqueca, Meco,
  Alcalá-Universidad, Alcalá, La Garena, Soto del Henares, Torrejón, San Fernando, Coslada,
  Vicálvaro, Santa Eugenia, Vallecas, Atocha. No train reaches Mejorada, Paracuellos, Villalbilla,
  Los Santos, Rivas' lagoons, Villanueva, Alovera's lagoon or Hita: those are walked or cycled.
- **Coslada**: the town's own station is **Coslada Central**, in El Casco, between the Humedal
  and Valleaguado; the metro stops at Barrio del Puerto, Coslada Central and La Rambla.
  Valleaguado's landmark is the lake of La Rambla with its waterfall and stage. The Barrio de la
  Estación is to the north, and its station is called **San Fernando** though it stands in
  Coslada, on the boundary: a joke the game makes. The beta's maps are rebuilt to this.
- **Local colour worth keeping**: the tortilla day of February in three towns; storks on every
  tower of Alcalá; a real piece of a famous wall in Torrejón's park; Vallecas' water fight of
  July, a "seaport" with no sea; a road really called "of the potato" and a winged victory on a
  roundabout in Villanueva, whose roads no guard closes ("there used to be one policeman, but he
  retired and we have none"); a church moved stone by stone in Azuqueca.
- **Left out**: Paracuellos' cemetery, Meco's prison, any football club, band, living artist's
  work or real person, any brand (the lagoon's promoter, factories, bakeries, the neon sign in the
  Puerta del Sol), the real amusement park and zoo, coats of arms, and the Hita festival's name.

### Getting about, without field moves

No creature has to carry a move to pass an obstacle. The player gets **key items**: running shoes
from the start, the bike, a fishing rod (three kinds of water), an inflatable boat for the rivers,
a lantern for caves, shears for brambles. Each opens routes back in earlier towns.

## 3. Rules: three sources, one system

### Elements and temperaments (our own chart)

Two axes, so a creature is read in two ways and the chart is not any existing one.

- **Element** (one, sometimes two), ten in all, with plain names a player already knows:
  **Fuego**, **Agua**, **Planta**, **Viento**, **Roca**, **Rayo**, **Metal**, **Tierra**, **Luz**,
  **Oscuridad**. Eight form a wheel where each beats two, except wind, which beats only earth; every
  link is one a player can guess (water puts out fire and wears down rock; rock stops wind and does not carry
  lightning; lightning runs through water and metal; earth grounds lightning and smothers fire;
  fire burns plants and melts metal; plants drink water and break earth; metal cuts rock and
  plants; wind lifts earth). **Luz and Oscuridad** beat each other, are neutral to the rest and
  are rare. No immunities.
- **Three starters that are not fire, plant and water**: **Cangrillo** (Agua, a river crayfish),
  **Lagarroca** (Roca, a lizard with a back of slates) and **Chispín** (Rayo, a sparrow charged by
  the cables): water beats rock, rock beats lightning, lightning beats water. The rival takes the
  one that beats the player's.
- **Temperament**, a triangle on top, from the partner-monster tradition: **Madrugador** (early
  bird) beats **Siestero** (napper), Siestero beats **Trasnochador** (night owl), Trasnochador
  beats Madrugador. It adds a tenth to damage, so it tips a close fight and never decides one
  alone: at a quarter, simulation showed it deciding nine fights in ten between equals.

### Techniques in ranks (the old console RPG idea)

A creature knows four **techniques**. Each technique is a family with three ranks, written with
plus signs: **Ascua**, **Ascua+**, **Ascua++**. A rank is reached by level and by using the
technique, and it can change more than power: + may hit every enemy, ++ may add an effect.

- This is what the owner asked about, and it fits well: about **45 families** to design and name
  instead of 150 to 200 separate moves, and growth the player sees on the menu.
- **One energy bar per creature** (working name **aliento**), spent by rank, instead of a count
  per move: ++ costs most, a rest turn gives some back. Fights get a choice every turn.
- What is **not** taken from those games: a time bar, classes or parties of four acting at once.
  Battles stay one against one (two against two for some leaders), in turns, by speed.

### What simulation settled

A validator played some 100,000 fights with the real rules in December 2026. Kept from it:

- **Fights of about four turns at every level.** Shorter, and only the match-up of elements
  matters: breath, rest, states and support techniques never come into play.
- **Four figures are enough** (health, attack, defence, speed); no hidden values per creature.
  Speed adds to the chance of a critical hit. Two simple additions are agreed for later: a
  favourite figure each creature is born with (+10 %, shown on its page) and a figure the player
  raises at levels 10, 20, 30 and 40.
- **Level 50 is the top.** Reaching the mid-forties by the last badge takes about 340 beaten
  creatures, which the trainers and the tall grass of nine towns give.

### Levels that follow the player

The player goes where they like, so nobody's level is fixed.

- **Leaders** by badges held: their strongest stands at 11 + 4 × badges (11 for the first, 43
  for the ninth; technique ranks open at 12, so the first leader has none the player lacks), with teams of two growing to five. The Liga stands near 48. The one
  past the top level is the champion, **Luisín**, at home after the Liga: level 60, the challenge
  once the game is won.
  Simulated with the first leader's team grown, the later ones come out uneven (the sixth the
  hardest), so each is tuned when its team is written.
- **Route trainers** three to five levels under the next leader.
- **Wild creatures** have a floor that rises with badges and never stand above the player's
  strongest less one.
- **The rival** stands a level under the player's strongest, within reach of the next leader.

### Evolution: mostly straight, a few that branch

About **60 lines** make the 150: some thirty of three stages, twenty of two, ten creatures that
never change, and **five or six lines that fork** by a rule the player can see (temperament, the
time of day, the place). A web where anything becomes anything is not wanted: it sends players to
a guide. One or two lines may end in the same last form, as a surprise.

**The mascot is the first to fork.** **Parlotín**, a monk parakeet of the parks that repeats
whatever it hears, joins every player in Valleaguado, grows into **Parlanchón** at 16 and, at 32,
by its temperament, into **Pregonal** (Luz and Viento), **Siestal** (Planta) or **Chulapal** (Rayo
and Oscuridad).

Two players with the same first creature can end with different ones. No trading is needed to
complete anything; a link (as in the other games here, data in the link, no server) can pass a
creature to a friend later.

### The rest

Capture comes after the fight, not in it: a wild creature left without health yields, and the player
offers it a treat or lets it go. One offer; odds from the species, the treat (**pipas**, then **palomitas**)
and a clean win; a capture gives half the experience. Treats, food and water are bought with coins won from
trainers in corner shops; a **vet** in each town heals in one press and charges. In a beta, roads not built
yet are closed by a guard. A box
opened anywhere. Saved on the phone; three save slots.

## 4. Look: a 2D tile world

- **Top-down, 16×16 tiles drawn at whole multiples**, four-direction walking sprites, the look of
  a 16-bit handheld RPG or an RPG Maker game; our own palette and tiles. Upright and sideways.
- **Battles**: the two creatures as large pixel sprites (front and back), a plain panel below.
- **Rounded cartoon creatures, not realistic animals**: a few big simple shapes, a large head,
  large eyes, no drawn fur or feathers. The mascot is the style reference of every other.
- **Creatures from the land**: storks, bustards and kestrels, carp and crayfish of the Henares,
  foxes and hares of the cerros, bats of the Roman cellars, things of rail and warehouse. Our own
  designs, each checked against the genre's well-known creatures before it is kept.
- **Where the art comes from**: tiles and people from a CC0 set restyled to one palette, or drawn
  by the `designer` agent; creatures by the designer agent to a strict sheet (size, palette,
  outline, light from the left), reviewed in batches by the owner. **This is the plan's main
  risk**: 150 creatures, twice each, that look like one game.

## 5. Tech

- **Godot 2D under `engine/`**, on `lillo_core` (settings, texts, audio, share links, the store
  and release scripts). Lighter than the three 3D games: no slim-engine work expected.
- **Rules in `game/`, pure and tested** (GUT): the chart, damage, capture odds, experience,
  evolution, the save format (pinned by a test from its first release). **Data as files**:
  creatures, techniques, maps and dialogue are data the tests walk (every map exit leads somewhere,
  every creature can be met, every badge can be won by a reference team).
- **Maps** as Godot TileMap layers, edited in Godot; a checker script proves no player can be
  locked in.
- English and Spanish from the first build.

## 6. Milestones

| # | What | Cost |
|---|---|---|
| 0 | **Competitor pass on Google Play** (section 1b, done) and the name check in the trademark registers | done / owner |
| 1 | **Art test**: 12 creatures (4 lines), one tile set, the player and two people. The owner says yes or no to the look | 2 sessions |
| 2 | **A playable slice**: Coslada, two routes, San Fernando and its leader; 15 creatures, 12 technique families, capture, the box, saving, running and the rod | 6 to 8 sessions |
| 3 | The owner plays it on the phone and decides: go on, change or stop | — |
| 4 | **Chapters**, each a release: badges 2 and 3 (50 to 60 creatures: the first full release), 4 to 9 (about 110), the fairground, the Liga and the ending (150); the Guadalajara towns after it, with rarer creatures | 8 to 12 sessions each |

Milestones 0 to 2 are done and the game goes on in open testing. Nothing after the first full release
is promised before it.

## Risks

| Risk | What is done about it |
|---|---|
| Creature art not at the level of the owner's other games | Milestone 1 exists to find out early, on 12, not on 150 |
| Size: content is months of work | Chapters that are each a whole game to play; stop after any |
| A creature or name too close to an existing one | Each checked before it is kept; the chart, techniques and world are our own |
| A patent on a mechanic | Menu-driven turn-based capture only; the lawsuit's outcome checked before release |
| Balance over 150 creatures | Reference teams in tests; leaders scale with badges; the simulation is run again with each batch of creatures |

## Sources

- [Coromon on AppBrain](https://www.appbrain.com/app/coromon/com.tragsoft.coromon), [EvoCreo on AppGoblin](https://appgoblin.info/apps/ilmfinity.evocreo.main.android), [EvoCreo 2 on AndroidRank](https://www.androidrank.org/application/evocreo2_monster_trainer_rpg/com.ilmfinity.evocreo_2), [Pocket Gamer's monster-taming list](https://www.pocketgamer.com/coromon/top-monster-taming-mobile-games)
- [Hita's medieval festival: jousts on horse and foot each July since 1961](https://www.vinetur.com/2025070289325/festival-medieval-de-hita-un-viaje-en-el-tiempo-entre-juglares-y-caballeros.html)
- [US patent on summoning and battling revoked](https://wccftech.com/us-patent-office-revokes-controversial-nintendo-patents-summoning-battling-characters/amp/), [a capture application rejected in Japan](https://www.gamesradar.com/games/survival/as-palworld-lawsuit-drags-on-nintendo-tries-and-fails-to-secure-another-patent-on-monster-capturing-mechanics/), [the suit narrowed](https://windowscentral.com/gaming/nintendo-wanted-to-block-palworld-now-it-faces-a-0-percent-chance-and-a-measly-usd30k-payout)
