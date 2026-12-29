# docs/ — index

One entry per document. Runbooks first, then setup, then reference.

## Operations

| Doc | What's in it |
|---|---|
| [`operations.md`](operations.md) | Repo-wide runbook: prerequisites, build/test, shared scripts, release steps. Per-app commands live in `apps/<app>/OPERATIONS.md` |
| [`publishing-on-google-play.md`](publishing-on-google-play.md) | End-to-end Play checklist: account, signing, App content declarations, store listing, release tracks, review |
| [`adding-a-new-app.md`](adding-a-new-app.md) | Folder layout, Gradle setup, icon, privacy policy and store assets for a new app |
| [`signing.md`](signing.md) | Upload keys: create one per app (`scripts/new-upload-key.sh`), where it lives, Google Drive backup (`scripts/backup-upload-key.sh`), lost key |

## Setup

| Doc | What's in it |
|---|---|
| [`setup/toolchain.md`](setup/toolchain.md) | Versions in use, how to upgrade them, and the gotchas we hit (AGP 9, R8, JDK) |

## Reference

| Doc | What's in it |
|---|---|
| [`design.md`](design.md) | The design system: colour recipe, typography, components, motion; each app's palette in `apps/<app>/DESIGN.md` |
| [`decisions.md`](decisions.md) | The choices that shape the repo, one line each with its reason and PR |
| [`../openspec/project.md`](../openspec/project.md) | What each app must keep doing: the behaviour specs and change proposals |
| [`lessons-learned.md`](lessons-learned.md) | Things that went wrong once and how to avoid them |

## Per app

| App | Operations | Release notes |
|---|---|---|
| Is it Christmas yet? (countdown and advent calendar) | [`OPERATIONS.md`](../apps/christmas-countdown/OPERATIONS.md) | [`release-notes.md`](../apps/christmas-countdown/release-notes.md) |
| What next? (decision wheel) | [`OPERATIONS.md`](../apps/decision-wheel/OPERATIONS.md) | [`release-notes.md`](../apps/decision-wheel/release-notes.md) |
| Who's lying? (impostor game) | [`OPERATIONS.md`](../apps/whos-lying/OPERATIONS.md) | [`release-notes.md`](../apps/whos-lying/release-notes.md) |
| Last one standing? (tournaments) | [`OPERATIONS.md`](../apps/tournaments/OPERATIONS.md) | [`release-notes.md`](../apps/tournaments/release-notes.md) |
| ¿Quién llora esta jornada? (league cards, engine game) | [`OPERATIONS.md`](../engine/league-cards/OPERATIONS.md) | [`release-notes.md`](../engine/league-cards/release-notes.md) |
| ¿Te pilla la chancla? (slipper runner) | [`OPERATIONS.md`](../apps/slipper/OPERATIONS.md) | [`release-notes.md`](../apps/slipper/release-notes.md) |
| ¿Hay jaleo? Metropolitano (stadium events) | [`OPERATIONS.md`](../apps/stadium-events/OPERATIONS.md) | [`release-notes.md`](../apps/stadium-events/release-notes.md) |
| La penúltima (bar rounds; a wrapper of its web page) | [`OPERATIONS.md`](../apps/penultima/OPERATIONS.md) | [`release-notes.md`](../apps/penultima/release-notes.md) |
| ¿Hoyo en uno? / Putt Dash (minigolf race, engine game) | [`OPERATIONS.md`](../engine/minigolf/OPERATIONS.md) | [`release-notes.md`](../engine/minigolf/release-notes.md) |
| Lillomon (monster-taming RPG, engine game, in open testing on Play) | [`OPERATIONS.md`](../engine/lillomon/OPERATIONS.md) | [`release-notes.md`](../engine/lillomon/release-notes.md) |
| Summandos (engine game) | [`OPERATIONS.md`](../engine/summandos/OPERATIONS.md) | [`release-notes.md`](../engine/summandos/release-notes.md) |

## Plans

Engine games (Godot): [`engine/README.md`](../engine/README.md).

Design decisions of apps that needed a plan before coding:
[`plans/fake-ad-games.md`](plans/fake-ad-games.md), [`plans/fake-ad-games-tech.md`](plans/fake-ad-games-tech.md),
[`plans/tournaments.md`](plans/tournaments.md), [`plans/stadium-events.md`](plans/stadium-events.md),
[`plans/slipper.md`](plans/slipper.md),
[`plans/games-improvements.md`](plans/games-improvements.md),
[`plans/minigolf.md`](plans/minigolf.md); Lillomon's [`plans/monster-rpg.md`](plans/monster-rpg.md) (the first study),
[`plans/lillomon-strategy.md`](plans/lillomon-strategy.md), [`plans/lillomon-catching.md`](plans/lillomon-catching.md),
[`plans/lillomon-stamps-4-9.md`](plans/lillomon-stamps-4-9.md), [`plans/lillomon-gang.md`](plans/lillomon-gang.md),
[`plans/lillomon-andariegos.md`](plans/lillomon-andariegos.md) and [`plans/lillomon-subterranea.md`](plans/lillomon-subterranea.md);
[`plans/league-cards-2.0.md`](plans/league-cards-2.0.md) and [`plans/league-cards-2.0-deck.md`](plans/league-cards-2.0-deck.md) (both superseded by 3.0),
[`plans/slipper-art-pass.md`](plans/slipper-art-pass.md), [`plans/summandos-art-pass.md`](plans/summandos-art-pass.md),
[`plans/whos-lying-art-pass.md`](plans/whos-lying-art-pass.md); ideas not started yet: [`plans/game-ideas.md`](plans/game-ideas.md).

Shared scripts: [`scripts/README.md`](../scripts/README.md). Branding: [`branding/`](../branding).
Claude Code skills: [`.claude/skills/`](../.claude/skills) — `new-android-app`, `release-android-app`, `upgrade-android-deps`, `check-android-env`, `play-status`, `engine-game`, `slim-engine`, `lillomon-top`, `lillomon-cards`.
