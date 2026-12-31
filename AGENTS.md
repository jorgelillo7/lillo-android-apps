# AGENTS.md

Role notes for the shared subagents (`dev`, `qa`, `reviewer`, `security`, `spec`, `designer`,
defined in lillorepo `system/agents/` and installed into `~/.claude/agents/`). Read `CLAUDE.md`
first: commands, conventions and traps for every role are there. This file only adds what a role
needs beyond it.

## designer

**Where things go.** For a game `engine/<game>/`:
- the Blender scripts that make its assets: `engine/<game>/tools/blender/`, one script per pack,
  runnable as `/Applications/Blender.app/Contents/MacOS/Blender -b -P <script> -- <args>`;
- what they make: `engine/<game>/assets/<area>/` (League Cards' footballers live in
  `assets/players/`);
- third-party files the scripts read are fetched, not committed, and pinned by URL and SHA-256 in the
  script that reads them (Summandos' `soldiers.py`); a model a game ships as it came goes in
  `assets/models/models.txt` (`<file> <sha256> <url> <animations kept>`, read by
  `scripts/engine-assets.sh`; no game has one today).

**Rigs in use.**
- League Cards' footballer is Kenney's Animated Characters `characterMedium.fbx` (CC0, committed
  in `engine/league-cards/assets/players/` with its `idle`, `run` and `jump` clips). Its bones carry
  Mixamo's names without the prefix (Hips, Spine, Neck, Head, LeftUpLeg, RightLeg, RightFoot…), so
  any humanoid library retargets onto it by name. `view/models.gd` loads the clips into one
  library and builds a kick from the idle pose in code; a real kick clip replaces that.
- Summandos' pencils are our own meshes on KayKit's `Rig_Medium` with its clips (`soldiers.py`); its
  bosses share a small rig and three clips of our own (`sharpener.py`).

**Libraries.** CC0 only, from the author: KayKit Character Animations 1.2 and Quaternius'
Universal Animation Library 1 and 2 are on OpenGameArt as direct zips
(`opengameart.org/sites/default/files/<file>.zip`; the site answers scripts only with a browser
user agent). The bought KayKit Skeletons EXTRA pack is in `~/Projects/documentation/assets/` and
never enters the repo (`engine/README.md`, "Bought assets"): a script may read it on this Mac, and
its output must not contain its meshes or textures.

**Checks.** A new pack's clips are kept by name in the model's `.import` (`keep_animations.gd`);
credit the library on the game's About card; look at the clip in the game with
`scripts/engine-shot.sh` (upright and `--landscape`) at the moment it plays; the arm64 APK should
stay near 25 MB (`scripts/engine-export.sh --arm64`).
