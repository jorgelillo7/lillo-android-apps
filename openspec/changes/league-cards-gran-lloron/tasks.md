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

## 2. The game

- [ ] Project from Summandos' layout: `project.godot`, `export_presets.cfg` (package changed),
  `addons/lillo_core` link, `tests/test_core_link.gd`, `engine-profile.py`; README, DESIGN,
  OPERATIONS from the start
- [ ] Public deck `assets/deck/league.json` from `deck-selection.md` and invented stars; its
  validation (`test_the_deck_is_valid`, `test_problems_catch_broken_references`,
  `test_every_ending_has_a_text`)
- [ ] Bracket and repesca (`test_the_draw_follows_the_seed`,
  `test_everyone_plays_two_or_three_duels`, `test_losing_the_repesca_final_is_el_gran_lloron`)
- [ ] Market and hand (`test_a_star_moves_only_through_the_market`,
  `test_a_buyout_pays_the_clause_and_cannot_be_refused`, `test_the_fichaje_estelar_works_once`,
  `test_the_late_movers_see_the_players_move`, `test_managers_out_of_the_bracket_still_trade`)
- [ ] Arena simulation into an event log (`test_an_asalto_ends_and_costs_the_loser_a_heart`,
  `test_a_striker_hits_hard_on_the_first_clash`, `test_a_wall_absorbs_the_first_hits`,
  `test_a_tactic_changes_only_its_asalto`, `test_same_seed_and_moves_give_the_same_tournament`,
  `test_a_saved_tournament_resumes_exactly`)
- [ ] TOCs and chat (`test_the_farmer_buys_rising_stars_early`,
  `test_the_hunter_goes_for_the_leaders_best_star`,
  `test_the_speculator_trades_almost_every_round`, `test_the_patient_one_almost_never_trades`,
  `test_the_last_minute_one_acts_only_late`, `test_the_collector_keeps_its_favourites`,
  `test_the_arsonists_buyout_sets_off_others`,
  `test_chat_lines_do_not_repeat_and_placeholders_are_filled`, `test_a_buyout_is_told_in_the_chat`)
- [ ] Reporter (`test_the_reporters_tip_is_true`, `test_the_chronicle_tells_the_rounds_main_fact`,
  `test_the_final_chronicle_names_the_champion_and_the_gran_lloron`,
  `test_chronicles_do_not_repeat_until_they_run_out`)
- [ ] Progress, trophies, 1.x record (`test_an_achievement_unlocks_after_its_count_once`,
  `test_the_end_unlocks_the_built_in_achievements_once`,
  `test_the_history_keeps_the_last_30_newest_first`, `test_an_ending_stays_locked_until_seen`,
  `test_a_1x_save_keeps_its_record_and_drops_the_season`,
  `test_an_unreadable_1x_save_is_left_alone`, `test_a_player_is_new_until_something_is_played`)
- [ ] Balance in `tools/balance.gd` (`test_a_careful_player_wins_sometimes_and_a_passive_one_rarely`,
  `test_no_toc_dominates`)
- [ ] View: home (house name, play, resume, rules folded), market with the hand and the tip,
  the arena (`LilloFigure` units moved by `LilloFormation`, `LilloCrowdView` stands, VS and
  hearts, buyout banner, skip and double speed), chat, bracket, win screen, trophies, About;
  palette in `game/palette.gd` with `LilloColours` checks, words in `game/texts.gd` (es, en)
- [ ] Anything a second game would reuse (the arena's clash of rows, the bracket view) goes to
  `lillo_core` with its tests in `engine/core/tests/`
- [ ] Screenshots of every screen upright and sideways, both looks (`scripts/engine-shot.sh`)

## 3. Art and sound

- [ ] New icon: `tools/generate_icon.py` (the crying cup on a shield), checked with
  `scripts/engine_icon_preview.py`, shown to the owner before it is committed
- [ ] `tools/generate_art.py` + `tools/art_prompts.json` (Gemini over REST, key from Secret
  Manager at run time, never stored): arena backdrop, house crests, card illustrations; no real
  likenesses, nothing imitating another game; generated PNGs committed
- [ ] `tools/generate_sounds.py` on `lillo_sfx.py`

## 4. Play and release

- [ ] `play/` module (`:engine:league-cards:play`, namespace `com.jorgelillo.leaguecards`) with
  the listing moved from `apps/league-cards/app/src/main/play/`, rewritten for the new game, new
  store graphics from `tools/capture_store_screenshots.sh` and `generate_store_assets.py`
- [ ] Release workflow treats league-cards as an engine game; `play-status` still finds it
- [ ] `tools/smoke_test.sh` on the exported APK; baseline profile does not apply
- [ ] Release 2.0: `version/code` 11+, release notes (es, en), `release-notes.md` carried over
  from `apps/league-cards`, `scripts/engine-release.sh engine/league-cards`

## 5. Docs and specs

- [ ] `docs/decisions.md`: the public deck with the managers' consent (and why), league-cards as
  the second engine game (reversing the line that Compose games stay in `apps/`)
- [ ] `engine/README.md`, `CLAUDE.md` (apps list, two-kinds table, Releasing), root README's
  engine table, `openspec/project.md` (row moved to the engine games)
- [ ] Specs moved from this change into `openspec/specs/league-cards/` (`tournament`, `rivals`,
  `trophies`); `python3 scripts/check_specs.py` clean

## 6. Retirement, after 2.0 is live on production

- [ ] One change removing `apps/league-cards` and its modules, `leagueCards.privateDir`, the
  Release workflow's private-deck step and bundle check, `league-cards` in
  `scripts/set-release-secrets.sh`, the README warning, the forced-sample captures, the
  private-deck test, `openspec/specs/league-cards/season/`
- [ ] With the owner's confirmation: delete the `LEAGUE_DECK_GZ_BASE64` secret and
  `../lloros-league`
