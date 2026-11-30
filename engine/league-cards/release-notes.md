# ¿Quién llora esta jornada? — Release notes

Newest first. From 2.0 the app is the Godot game in `engine/league-cards/`; earlier versions were
the Compose card game in `apps/league-cards/`. User-facing notes are in
`play/src/main/play/release-notes/es-ES/default.txt` (the current version's).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 15 | 2.0.4 | 2026-11-30 | A varied shop: pairs of one type for 2 M less than two singles, promesas (a 2 M canterano who plays as bought from his second asalto), no card twice in a shop, keepers single; newcomers drop onto the pitch as they are bought |
| 14 | 2.0.3 | 2026-11-29 (internal from the Mac, promoted to production through the Release workflow) | A buyout no longer wins the asalto on its own: the stolen star debuts at half form without its ability, and the canterano left in the victim's gap plays that asalto as a bought player (DEBUT_FORM 0.5, STEP_UP 2.2; lillogafe's fired-up stars skip the debut); 7" and 10" tablets get different shots |
| 13 | 2.0.2 | 2026-11-29 (internal from the Mac, promoted to production through the Release workflow) | Everyone starts afresh: the 1.x save is no longer read and the veteran line and notice are gone (the owner's call); the version shows on the home |
| 12 | 2.0.1 | 2026-11-29 (internal from the Mac, promoted to production through the Release workflow) | A soft sound set (sine and triangle tones, the mix 6 dB down, no crowd noise) with a home switch; tablet screenshots of 2.0; rows ordered as a football team (forwards nearest the halfway line, keeper in goal); each unit's type shown over its head |
| 11 | 2.0 | 2026-11-29 (production upload from the Mac with `scripts/engine-release.sh`) | El Gran Llorón: the Godot game replaces the card game under the same package and upload key; a knockout of the league's eight with repesca and final del llanto, a shop with fusion, shields and buyouts, seat powers, footballers in team kits, a night stadium, sound, divisions, the weekly jornada and its `/j/` page; the 1.x record (seasons, titles, endings) is read once and kept, a season under way is dropped |
| 10 | 1.8 | 2026-11-25 (production upload through the Release workflow) | Table sheet on core LilloSheet: opens full height and scrolls; compileSdk 37.2, Compose BOM 2026.11, Lifecycle 2.11.1; baseline profile |
| 9 | 1.7 | 2026-11-15 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | About opens expanded and scrolls (core LilloSheet): every row reachable in landscape and on handhelds; baseline profile |
| 8 | 1.6 | 2026-11-14 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | Light and dark looks (the chat by day and at night, Appearance in About); rules folded for a returning player; About reachable in landscape (core); confetti honours Remove animations; baseline profile, new store screenshots |
| 7 | 1.5 | 2026-11-13 (production) | Stored season set aside, never overwritten, when unreadable; targetSdk 37; baseline profile |
| 6 | 1.4 | 2026-11-03 (production) | Header face reacts to the season (😎/🙂/😭); haptic on answering a card; spring press; baseline profile |
| 5 | 1.3 | 2026-10-31 (production) | New palette from seed #00A884 (Vibrant): pitch-green surfaces, near-white text; gold edges for unlocked trophies and won leagues; baseline profile, new store screenshots |
| 4 | 1.2 | 2026-10-30 (production) | Home summary header (LilloSummaryHero): league, seasons, titles, season in progress, best finish; rate link in About; baseline profile |
| 3 | 1.1 | 2026-10-27 (production) | Long cards read whole on small phones with large fonts (compact card, text scrolls past 14sp; tester's Oppo Reno 12 F), smaller meters and chat bubble on low screens, two panes on tablets in landscape, baseline profile, new phone store screenshots |
| 2 | 1.0 | 2026-10-24 (production draft, sent for review by hand: an app's first production release; with the private deck, every member gave their OK) | Short season (half the matchdays, mapped onto the deck calendar), visible autosave note, readable meters (solid fill + value), no repeated chat lines per season and {position}/{leader}/{last} placeholders, stacked answers and auto-sized card text on handhelds / large fonts, release-clause story in the private deck |
| 1 | 0.1 | 2026-10-21 (internal testing) | First test build: 19-matchday season, cards, four meters, matchday group chat, table, joker, achievements, endings collection, history |
