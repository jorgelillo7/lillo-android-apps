# Who's lying? — Operations

Run from the **repo root** after `source scripts/env.sh`. Repo-wide commands and scripts:
[docs/operations.md](../../docs/operations.md).

Module paths: app `:apps:whos-lying:app`, logic `:apps:whos-lying:domain`.
Package: `com.jorgelillo.whoslying` (minSdk 24, every app's).

## Develop

| Task | Command |
|---|---|
| Unit tests (rules) | `./gradlew :apps:whos-lying:domain:test` |
| App tests (ViewModel, flow, stored state, screenshots) | `./gradlew :apps:whos-lying:app:testDebugUnitTest` |
| Lint | `./gradlew :apps:whos-lying:app:lintDebug` |
| Install debug | `./gradlew :apps:whos-lying:app:installDebug` |
| Reset (players, packs, settings) | `$ADB shell pm clear com.jorgelillo.whoslying` |
| Run in Spanish | `$ADB shell cmd locale set-app-locales com.jorgelillo.whoslying --locales es-ES` |
| Smoke test (release build, emulator running) | `apps/whos-lying/tools/smoke_test.sh` |
| Full battery: every mode and ending, match, packs, Spanish, landscape (release APK built, emulator running headless) | `python3 apps/whos-lying/tools/battery_test.py [scenario …]` |
| Redraw illustrations (Gemini, billed per image; missing ones, or the ids given) | `.venv/bin/python apps/whos-lying/tools/art/illustrations.py [id …] --raw <dir>`, then look at each image large |
| Regenerate icons (from `tools/art/icon.png`) | `.venv/bin/python apps/whos-lying/tools/generate_icon.py` |
| Store screenshots | emulator running + app installed: `apps/whos-lying/tools/capture_store_screenshots.sh` (`--foldables` for the foldable set alone, which a phone run takes too, into `store/raw-foldable/`; its 3:4 shape is valid only if Play lists the app as a game, an app needs a landscape 4:3: check the category in Play Console, and for an app use `foldable-wide` instead of `foldable-tall`), check `store/raw*/`, then `.venv/bin/python apps/whos-lying/tools/generate_store_assets.py` |

UI test tags (usable with `scripts/tap-text.sh`, dialogs included): `welcome_ok`, `welcome_dont_show`, `welcome_feedback`, `play`, `how_to`, `modes`,
`packs`, `about`, `modes_info`, `modes_sheet`, `timer`,
`choose_packs`, `pack_<id>`, `select_all_packs`, `clear_packs`, `packs_done`, `picker_new_pack`, `settings_sheet`, `language`,
`language_system|es|en`, `share`, `rate`, `privacy`, `player_name`, `add_player`, `continue`, `players_row`, `rename_<player>`, `mode_original|mysterious|chaos`, `mode_desc`, `impostors_plus|minus`, `journalists_plus|minus`, `cap_warning`, `continue_match`, `home_new_match`,
`hint`, `start`, `tap_to_reveal` (the curtain: swipe it up, e.g. `adb shell input swipe 540 1700 540 700 800`), `secret_word`, `hide`, `go_vote`, `timer`, `debate_out`, `vote_<player>`,
`confirm_vote`, `back_to_debate`, `exposing`, `eliminated`, `keep_playing`, `result_title`,
`rounds_row`, `timer_row` (each opens a list: `rounds_option_<n>`, `timer_option_<seconds>`), `secret_role`, `secret_hint`, `time_up`, `rounds_left`, `see_winner`, `podium_title`, `new_match`,
`drawing`, `canvas`, `ink_0..6`, `ink_wheel` (colour wheel: `color_wheel`, `color_brightness`, `color_use`), `players_full`, `undo`, `clear`, `share_drawing`, `play_again` (result → ranking), `next_round`, `rank_<player>`, `reset_scores`,
`sample_round` (home, no group yet), `sample_badge`, `seasonal_pack`, `packs_new`, `pack_new_<id>`, `last_guess`,
`guess_text`, `guess`, `guess_was_right` (`guess_was_right_confirm`), `guess_nearly_yes|no`, `timer_more`, `leave_round`, `open_stats` (`stats_sheet`, `clear_stats`, `clear_stats_confirm`), `share_podium`, `pack_emoji`, `reveal_all`, `reveal_all_confirm`, `play_again`, `home`, `new_pack`, `pack_name`, `pack_words`,
`pack_help`, `save_pack`, `delete_pack` (`delete_pack_confirm`), `back`, `import_pack` (`pack_import_text`, `pack_import_ok`), `share_pack_<id>` (`pack_send`, `pack_qr`,
`pack_too_big`), `copy_pack_ok`, `report` (result; `report_sheet`, `reason_<n>`, `report_comment`, `report_send`),
`result_facts_row`, `impostors`, `journalists`, `settings_how_to`, `settings_modes`, `settings_welcome` (settings sheet
rows), `hero_leader`, `hero_match` (home hero chips).

## Release

Releases follow the `release-android-app` skill.

Version history: [release-notes.md](release-notes.md). Version code 1 is burnt: it was uploaded
to the bundle library by mistake and never released.


Upload key (created 5 Oct 2026 with `scripts/new-upload-key.sh`, see [docs/signing.md](../../docs/signing.md)):

| | |
|---|---|
| File | `~/Projects/documentation/keys/whos-lying/upload-whos-lying.jks` (+ off-Mac backup) |
| Alias | `upload` |
| Serial | `bd4c0d6a8362aa0` (valid until Feb 2054) |
| SHA-1 | `A9:9E:E3:39:4B:17:81:7F:0E:21:D5:C7:FC:BA:8C:35:33:02:73:A3` |
| SHA-256 | `85:7F:D2:53:4D:0A:5A:BE:FF:67:B8:8E:06:4B:B0:FB:9C:5B:BE:CF:DE:85:4B:08:6C:14:37:B7:34:B8:1A:3D` |

Play app signing SHA-256 (what installs from Play carry; in `assetlinks.json` for the `/p/` pack links
since 2026-10-22): `71:51:26:6B:B6:C3:24:11:52:0B:C2:2B:49:C1:C8:DC:54:EE:F3:08:00:1A:BF:EA:7B:EE:C9:34:5D:64:ED:78`

```bash
./gradlew :apps:whos-lying:app:bundleRelease
scripts/verify-bundle.sh apps/whos-lying/app/build/outputs/bundle/release/app-release.aab
```

## Report-a-word form

"Report this word" (result screen) opens a Google Form **in the browser**, prefilled with the word,
the impostor's word, the pack, the language, the reasons ticked in the app and the comment. The
player only taps *Enviar*. The app itself never goes online.

| What | Where |
|---|---|
| Public form (what players see) | https://docs.google.com/forms/d/e/1FAIpQLSf36XFjNcuWZLrEj4Msc01SdGrY8a-2GlxUy_DqQ-quov1dAQ/viewform |
| Apps Script project | "Script - ¿Quién miente? · Reportar palabra": https://script.google.com/home/projects/1FNOkHu9I9jCSLiGsM6TFvQ6dToGux63-maHfHmXYkFcYOqSnybrjeCzC/edit (only Jorge's account can open it) |
| Form (editor) | "¿Quién miente? · Reportar palabra" in Jorge's Drive: https://docs.google.com/forms/d/1OEuZyjM4Q5QXzl2CgJ3glTMhB-jAflMf_tzwsExqIZY/edit |
| Responses sheet | "¿Quién miente? · Reportes" in Jorge's Drive: https://docs.google.com/spreadsheets/d/14jC9J5dxli3qCMN7Q8_XXCbH_iXv-t2VpSyJptswxBk/edit |
| Script source | `tools/create_report_form.gs` (the copy in Apps Script is the same code) |
| Form URL and field ids used by the app | `app/src/main/kotlin/com/jorgelillo/whoslying/ui/WordReport.kt` |

**Changing texts** (title, description, thank-you message, question titles): edit the form directly
in Google Forms. Field ids don't change, so the app keeps working.

**Adding or replacing fields, or recreating the form** (the script always creates a *new* form):

1. Edit `tools/create_report_form.gs` here, paste it into the Apps Script project above, save and **Run** `createReportForm`.
2. From the execution log, copy the `Prefilled:` link. It holds the new form URL and one
   `entry.<id>=<PLACEHOLDER>` per field (placeholders are just markers; players never see them).
3. Update `FORM_URL` and the `entry.*` constants in `WordReport` and in `WordReportTest`, which pins them; ship a new version.
4. Keep the old form open until most players have updated (old versions still point to it), then
   close it in Forms (*Responses → Accepting responses: off*).

Run the script **once**: each run creates another form and sheet with the same names (three
copies existed until 2026-11-07). To tell which Drive form the app uses, open
`https://docs.google.com/forms/d/<edit id>/viewform`: it redirects to the public `/d/e/…` URL,
which must match `FORM_URL`. Trash the copies that don't match.

Opening the `Prefilled:` link yourself shows the placeholders (PALABRA, PARECIDA…); that's
expected. The app replaces them with the real values.

## Decided against

- **Play Games Services / achievements** (suggested by Play Console because the app is a game):
  it needs the internet permission and identifies players by their Google account, which breaks
  the "no data, no accounts" promise (privacy policy, Data safety, welcome note), and achievements
  fit badly a one-phone party game where the phone owner isn't the only player. Dismiss the
  suggestion in the console.
