# Tasks

Following the `engine-game` skill and `engine/summandos`'s layout. Test names are GUT functions in
`engine/league-cards/tests/`.

## 1. Spike: can a Godot build replace the Compose app?

- [x] An empty Godot project with package `com.jorgelillo.leaguecards`, versionCode 11, signed
  with today's upload key, installed over 1.8 on the emulator
- [x] Read the 1.x save (`files/datastore/league.preferences_pb`, key `"state"`) from GDScript
- [x] targetSdk 36 against Play's requirement, minSdk 24 against today's (`design.md` § 11)
- [ ] The owner uploads the spike bundle as a draft to internal testing to see Play's checks
- [ ] A fixture copied from a real 1.8 install into `tests/fixtures/` for the migration tests

## 2. The game (playable prototype in `engine/league-cards/`)

- [x] Project from Summandos' layout: `project.godot`, `export_presets.cfg` (package
  `…leaguecards.maqueta` until § 4), `addons/lillo_core` link, `tests/test_core_link.gd`,
  `engine-profile.py`, README, DESIGN, OPERATIONS
- [x] The fonts move to `lillo_core/fonts/`, shared with Summandos
- [x] Lines and names from `deck-selection.md` in `game/catalog.gd`
- [x] Bracket, repesca and final del llanto (`test_tournament.gd`)
- [x] Shop, fusion with canteranos, selling, shields, clausulazos with money at the next shop,
  growing income, interest, rising rerolls (`test_market.gd`)
- [x] The arena: triangle, front line, chant, injuries, star abilities, event log
  (`test_arena.gd`)
- [x] One visible rule per TOC, the league market (`test_rivals.gd`)
- [x] Random streams of their own, the tutorial tournament, lines once a tournament
- [x] Identity, divisions, records against friends, nemesis (`test_progress.gd`)
- [x] Chronicle, WhatsApp share as text, weekly jornada with codes, table and ghost teams
- [x] Balance in `tools/balance.gd` and `tools/matchups.gd`; `test_balance.gd`
- [x] View: home, who you are, draw, shop (CONTRA and ¡FUSIÓN! tags, tip, sell), arena (type
  discs and props, health bars, momentum bar, callouts, ×2, skip), duel over, end with the
  front page; colours checked for colour blindness
- [ ] Save and resume a tournament under way
- [ ] Landscape and tablet layout
- [ ] The rivals' tactics between asaltos (cut from the first 2.0)
- [ ] Market events for division 4 and up (Recálculo, Corralito, Semana Santa)
- [ ] Anything a second game would reuse (the arena's clash of rows, the bracket view) goes to
  `lillo_core` with its tests in `engine/core/tests/`
- [ ] Screenshots of every screen upright and sideways (`scripts/engine-shot.sh`)

## 3. Art, sound and sharing

- [ ] New icon: `tools/generate_icon.py` (the crying cup on a shield), checked with
  `scripts/engine_icon_preview.py`, shown to the owner before it is committed
- [ ] `tools/generate_art.py` + `tools/art_prompts.json` (Gemini over REST, key from Secret
  Manager at run time, never stored): arena backdrop, house crests, card illustrations; no real
  likenesses, nothing imitating another game; generated PNGs committed
- [ ] `tools/generate_sounds.py` on `lillo_sfx.py`
- [ ] The chronicle as an image through an Android share plugin
- [ ] A `/j/` page on jorgelillo7.github.io (that repo) that opens a jornada code as a link

## 4. Play and release

- [x] Package `com.jorgelillo.leaguecards`, versionCode 11+, the upload key, `user_data_backup`
  on (the 1.x save was read in 2.0 and 2.0.1; dropped in 2.0.2, everyone starts afresh)
- [x] `play/` module (`:engine:league-cards:play`, namespace `com.jorgelillo.leaguecards`) with
  the listing moved from `apps/league-cards/app/src/main/play/`, rewritten for the new game, new
  store graphics from `tools/capture_store_screenshots.sh` and `generate_store_assets.py`
- [ ] Release workflow treats league-cards as an engine game; `play-status` still finds it
- [x] `tools/smoke_test.sh` on the exported APK (from 2.0.2); baseline profile does not apply. For 2.0 the release
  APK was checked by hand on the emulator instead: installed over a 1.8 release build holding a
  season under way, it started, kept the package and showed the notice
- [x] Release 2.0: release notes (es, en), `release-notes.md` carried over from
  `apps/league-cards`, `scripts/engine-release.sh engine/league-cards`

## 5. Docs and specs

- [x] `docs/decisions.md`: the public deck with the managers' consent (and why), league-cards as
  the second engine game
- [x] `engine/README.md`, `CLAUDE.md`, root README's engine table, `openspec/project.md`
  (as a prototype, not live)
- [ ] Specs moved from this change into `openspec/specs/league-cards/` (`tournament`, `rivals`,
  `trophies`) when 2.0 ships; `python3 scripts/check_specs.py` clean

## 6. Retirement, after 2.0 is live on production

- [ ] One change removing `apps/league-cards` and its modules, `leagueCards.privateDir`, the
  Release workflow's private-deck step and bundle check, `league-cards` in
  `scripts/set-release-secrets.sh`, the README warning, the forced-sample captures, the
  private-deck test, `openspec/specs/league-cards/season/`
- [ ] With the owner's confirmation: delete the `LEAGUE_DECK_GZ_BASE64` secret and
  `../lloros-league`
