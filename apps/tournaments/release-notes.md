# Last one standing? — Release notes

Newest first. User-facing notes per language are in
`app/src/main/play/release-notes/<locale>/default.txt` (the current version's).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 11 | 1.9 | 2026-12-06 | Fixes from the review: a Swiss played past its recommended rounds pairs from a round-robin rotation (no rematch, one bye each, instant for 64 players); a result corrected after the top cut started seeds it again; a double tap on "Pair round" or "Start top N" no longer crashes; a link at the same revision with other results asks before replacing; a link is refused unless each match sits where its tournament has one; setup shows the rounds and cut it creates and says how many a long list left out; confetti once per champion; the "clears what came after" warning only when the winner changes; Rematch marked on a Swiss match; baseline-profile journey through setup, matches and bracket |
| 10 | 1.8.1 | 2026-12-05 | Baseline profiles regenerated against the current code, so the app starts sooner and its first screens run smoother; nothing else changes for users |
| 9 | 1.8 | 2026-12-01, production | New launcher and store icon drawn as art (a golden trophy on blue-into-navy, tools/art/illustrations.py, every size by tools/generate_icon.py); drawn pictures (WebP) instead of emoji in the summary hero (swords or trophy), the tournament cards (trophy, knight, swords) and the champion banner; an empty podium on a home with no tournament; the About sheet shows the icon on its blue |
| 8 | 1.7 | 2026-11-25 (production upload through the Release workflow) | Result and Share sheets on core LilloSheet (48dp handle); the date picker opens as text input on short screens; compileSdk 37.2, Compose BOM 2026.11, Lifecycle 2.11.1; baseline profile |
| 7 | 1.6 | 2026-11-15 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | About opens expanded and scrolls (core LilloSheet): the language button and everything below it reachable in landscape and on handhelds; baseline profile |
| 6 | 1.5 | 2026-11-14 (production upload through the Release workflow; waits for the approval in GitHub, then Google's review) | A link is offered only if the other phone can read it; confetti honours Remove animations; baseline profile |
| 5 | 1.4 | 2026-11-13 (production) | Light and dark looks (a trophy room by day, a floodlit stadium by night, Appearance in About); the bracket round by round on a phone; a link with a newer copy asks before replacing; imported tournaments validated; stored data set aside, never overwritten, when unreadable; targetSdk 37; baseline profile, new store screenshots |
| 4 | 1.3 | 2026-11-03 (production) | Haptic when the champion is decided; ⚔️/🏆 header; spring press; baseline profile |
| 3 | 1.2 | 2026-10-31 (production) | New palette from seed #2B3FD8 (Vibrant): indigo surfaces, lilac accent, gold for winners; status edges; summary hero on the empty home; baseline profile, new store screenshots |
| 2 | 1.1 | 2026-10-30 (production) | Home summary header (LilloSummaryHero): in progress / finished, next matches, last champion; two panes on tablets in landscape; rate link; baseline profile |
| 1 | 1.0 | 2026-10-21 (internal testing), 2026-10-24 (production draft, sent for review by hand: an app's first production release) | First version: knockout and Swiss, two-sided bracket, results with comments, share by link / QR, image and CSV export, hall of fame |
