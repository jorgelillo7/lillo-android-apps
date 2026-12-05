# Putt Dash — Release notes

Newest first. User-facing notes per language are in
`play/src/main/play/release-notes/<locale>/default.txt` (the current version's).

Before any upload: `engine/minigolf/tools/smoke_test.sh` on the emulator (OPERATIONS.md).

| versionCode | Version | Date | Notes |
|---|---|---|---|
| 3 | 1.0.2 | 2026-12-05 | The game opens on the menu; only the very first launch starts straight on the first hole (before, every launch did until that hole was finished in a course). Also carries 1.0.1's windmill and aim-colour fixes |
| 2 | 1.0.1 | 2026-12-05, internal testing only | The windmill draws both of its crossed sails (only one was drawn, so the ball hit an invisible one on El molino and Sierra's windmill hole); the aim dots turn from white to yellow to red with the shot's power |
| 1 | 1.0 | 2026-12-03, live on Google Play | First version. Today's round: three holes drawn from the date, the same for everybody, the first round of the day official; "Send to the group" copies a message with the time, medals and a link whose code carries each hole's time and the ball's path; "Paste a result" reads friends' codes from the clipboard into the day's table, and their ghosts race on the holes. Three courses of six holes (Meadow, Coast, Sierra: rails, bumpers, ramps, a windmill, sand, a boardwalk, a boost strip, jumps, ice, sliding gates), each with bronze, silver and gold times and a reference run the tests replay; courses open with a medal on every hole of the one before. Stroll (no clock) and pass and play for 2 to 4. Pull back anywhere to shoot, with a cancel zone, haptic steps and an aim line that shows the first bounce; shoot again as soon as the ball is slow. A close camera behind the ball looking down the track (it pulls out while aiming and looks past the lighthouse); pebble islets with chalk bands, coral undersides and waterfalls over a sea of clouds, chunky white rails with each course's stripe, trees, rocks and flowers that sway, a Spanish-summer landmark beyond every cup (windmill, lighthouse, bandstand, beach bar, fountain, cable car), a trail, dust and confetti; day and dusk looks. Spanish and English. Slim arm64 APK 18.8 MB (no 3D physics in the engine); stress run (biggest hole, eight ghosts, the reference shots) about 2.4 ms a frame on the M1; smoke test passed on the emulator |
