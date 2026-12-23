# Last one standing? — Operations

Run from the **repo root** after `source scripts/env.sh`. Repo-wide commands and scripts:
[docs/operations.md](../../docs/operations.md).

Module paths: app `:apps:tournaments:app`, logic `:apps:tournaments:domain`.
Package: `com.jorgelillo.tournaments` (minSdk 24, every app's `appMinSdk`).

## Develop

| Task | Command |
|---|---|
| Unit tests (domain) | `./gradlew :apps:tournaments:domain:test` |
| App tests (flow, ViewModel, screens, screenshots) | `./gradlew :apps:tournaments:app:testDebugUnitTest` |
| Screenshot tests | `./gradlew :apps:tournaments:app:verifyRoborazziDebug` (re-record on purpose: `recordRoborazziDebug`) |
| Lint | `./gradlew :apps:tournaments:app:lintDebug` |
| Install debug | `./gradlew :apps:tournaments:app:installDebug` |
| Smoke test (release) | `apps/tournaments/tools/smoke_test.sh` |
| Regenerate icons (from tools/art/icon.png) | `.venv/bin/python apps/tournaments/tools/generate_icon.py` |
| Redraw art with Gemini (billed per image; prompts in tools/art/prompts/) | `.venv/bin/python apps/tournaments/tools/art/illustrations.py [id ...]` |
| Store screenshots | emulator running: `apps/tournaments/tools/capture_store_screenshots.sh` (`CAPTURE_DEVICE=tablet` for `store/raw-tablet/`; `--foldables` for the foldable set alone, which a phone run takes too, into `store/raw-foldable/`), check `store/raw*/`, then `.venv/bin/python apps/tournaments/tools/generate_store_assets.py` |
| Import a shared link on the emulator | `adb shell "am start -a android.intent.action.VIEW -d '<link>' com.jorgelillo.tournaments"` |

UI test tags (`scripts/tap-text.sh`, dialogs included): `new`, `import`, `import_text`,
`import_ok`, `stats`, `about`, `tournament_<id>`, `name`, `game`, `date`, `date_ok`,
`format_<n>` (0 knockout, 1 Swiss, 2 league), `who_plays`, `bo_0|1|2`, `rounds_less`, `rounds`, `rounds_more`, `cut_0..3`, `player`, `add_player`, `start`, `share`, `menu`,
`edit_names`, `edit_player_<n>`, `save_names`, `again`, `again_menu`, `redraw_menu`, `unpair_menu`, `export_image`, `export_csv`, `delete`, `delete_ok`, `tab_matches|bracket|standings`,
`match_<stage>_<round>_<slot>` (stage `elimination` or `swiss`; round-1 slots follow the seed
order 1-8, 4-5, 2-7, 3-6…), `card_<round>_<slot>`, `winner_a|b`, `draw`, `score_<loser games>`,
`comment`, `preview`, `resets_later`, `clear_resets_later`, `cut_warning`, `rematch`, `save`, `clear`, `next_round`, `top_cut`, `champion`, `matches`, `bracket`,
`bracket_rounds` and `round_<n>` (a phone upright: one round at a time), `zoom_in|out|fit` (a
fitted bracket too big for full size on a screen that is not short, such as a tablet; a landscape
phone has pinch only),
`standings`, `qr`, `send_link`, `share_image`, `share_too_big`, `replace_dialog`, `replace_keep`,
`replace_confirm`, `leaderboard`, `back`.

## Share links (App Links)

`https://jorgelillo7.github.io/t/#<code>` carries the tournament: compact JSON → raw deflate →
base64url, prefixed with the format version `1` (`domain/Share.kt`). 64 players with comments
are ~1.2 KB; above `Share.QR_MAX_CHARS` the QR is hidden and only the link is shared.

Opening the link in the app needs `jorgelillo7.github.io/.well-known/assetlinks.json` to list
`com.jorgelillo.tournaments` with the SHA-256 of every signing certificate (debug key, upload key,
Play app signing key).

## Release

Upload key (created 13 Oct 2026 with `scripts/new-upload-key.sh`, see [docs/signing.md](../../docs/signing.md)):

| | |
|---|---|
| File | `~/Projects/documentation/keys/tournaments/upload-tournaments.jks` (+ off-Mac backup) |
| Alias | `upload` |
| Serial | `8de29d28a34bc4ad` |
| SHA-1 | `B9:30:1A:DE:50:39:BA:FF:5F:D9:70:02:94:21:FF:07:8B:90:61:87` |
| SHA-256 | `2F:3A:F8:8E:A6:79:17:86:09:7F:7B:1D:AA:9A:0B:EF:F9:54:02:29:EB:26:B7:BD:DD:E0:8E:89:ED:A6:FF:47` |

The App Links in `assetlinks.json` need the **Play app signing** key's SHA-256 (Play Console →
App integrity), not this one: Play re-signs the bundle. Play app signing SHA-256:
`55:3E:89:06:A5:92:3D:3F:D5:B0:2E:FF:C0:AA:5C:74:A6:D4:E7:2D:DD:F5:AF:A0:6C:F5:BB:F2:AE:6D:6A:B5`
(in `assetlinks.json` since 2026-10-22, with the upload and debug keys).

Version history: [release-notes.md](release-notes.md).
