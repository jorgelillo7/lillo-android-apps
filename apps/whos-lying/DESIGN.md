---
name: ¿Quién miente? (whos-lying)
description: The impostor party game — cream menus by day, navy at night, a warm sunset brand and glossy 3D-cartoon illustrations
character: "Sunset: orange-red to act, turquoise for the word, pink for the impostor, amber for hints, green to move on"
light:             # NeonLight (ui/theme/Theme.kt)
  Cream: "#FFF6EE"        # background (from #FFE3CC at the top)
  Card: "#FFFFFF"         # cards, tiles, sheets
  CardHigh: "#FFE9D9"     # raised cards, selected tiles
  Ink: "#121735"          # text
  Muted: "#5A6082"        # secondary text
  Brand: "#D63A1F"        # brand fill: Play, selection; white text on it (4.7:1)
  BrandText: "#B4380F"    # brand as text
  TurquoiseText: "#006B5A"
  PinkText: "#B0124F"
  AmberText: "#7F4C00"
dark:              # NeonDark
  Navy: "#0B1030"         # background (from #1D2466 at the top)
  Card: "#161C45"         # cards, tiles
  CardHigh: "#212A5C"     # raised cards, selected tiles
  Ink: "#F2F0FF"          # text
  Muted: "#AEB3D9"        # secondary text
  Brand: "#D63A1F"        # brand fill (white text on it). Not for text on navy (4.0:1)
  BrandText: "#FF9A4D"
  TurquoiseText: "#6AE7D0"
  PinkText: "#FFA3C8"
  AmberText: "#FFE29A"
fills:             # the same in both looks
  Turquoise: "#00E0B8"    # the secret word, civilians
  Pink: "#FF4D94"         # impostors, danger, your own packs (edge)
  Amber: "#FFC94D"        # hints, warnings
  Go: "#00D26A"           # go actions: hide the card, vote, next round
  OnFill: "#0B1030"       # text and icons on those fills
hero: ["#C2410C", "#B0122F"]   # summary hero, white text
stages:
  reveal: ["#B8360F", "#A3122C"]   # reveal, countdown, debate, vote, ranking; white and AmberText pass 4.5:1
  civilians: ["#0A72D6", "#2346E8"]
  impostors: ["#BE185D", "#86198F"]
  journalist: ["#B45309", "#92400E"]
  curtain: ["#2A3380", "#161C45"]
components:
  home: "the title, then the summary hero only once a group exists (leader, game N of M, mode): real state; a first launch has none. Settings & info behind the info icon at the top right, as in every app"
  stages: "reveal, countdown, debate, time up, voting, expose, result, ranking and podium play on vivid backdrops (RevealBackdrop and the outcome gradients) inside NightStage: the same in both looks"
  pack-row: "Card, accentEdge(Pink) for the group's own packs"
  pack-tile: "Card with the pack's illustration on a warm glow; selected: CardHigh + 3dp Brand border, turquoise tick"
  role-card: "Navy card, 3dp border in the role colour; the role portrait on a glow of that colour above, role line and word below"
  go-button: "LilloBigButton with Go fill, OnFill text"
  new-tag: "Brand pill, white text: a seasonal pack's tile and row, and the home's Packs shortcut while it is in season"
  seasonal-note: "Home, under the title, upright with normal text only: Card row with Brand accentEdge, pack art, name, New tag, words and last day"
  sample-badge: "Amber pill with OnFill text at the top right of every sample-round screen"
---

## Overview

A party game. The menus (home, players, setup, packs, drawing, sheets) follow the phone, or the
look picked in About: **cream by day, navy by night**. The round itself plays on vivid stages
(the warm sunset for the reveal and the vote, blue, raspberry or amber for who won) that look the
same in both, so the moment of the game never changes with the phone's setting.

## Illustrations

One glossy 3D-cartoon style (memoji-like: big heads, soft rounded shapes, warm studio light, no
outlines), anchored on the civilian's portrait and drawn by `tools/art/illustrations.py` (Gemini;
prompts in the script, WebP in `res/drawable-nodpi/`). Original characters only: no real person,
no brand, no text in the art. The impostor wears a black domino eye mask and a fedora, never a
hand-held white theatre mask. Role portraits 384×512, scenes 512, pack tiles 256, mode
badges 192. Built-in packs show their art; a group's own packs keep their emoji. Players are a disc with
their initial in white on a gradient picked by seat (eight gradients, each ≥ 4.5:1 for white), never a face. A card whose holder does not know
their role (Mysterious) shows the sealed envelope, the same for everyone.

## Rules

- Roles have fixed colours: civilians turquoise, impostor pink, journalist amber. Never swap them.
- Brand (orange-red) is for acting and selection; it never marks a role.
- "Go" (green) is the only colour for the action that moves the round forward.
- Fills (brand, turquoise, pink, amber, go) carry `OnFill` or white; as text each accent has its
  own tone per look (`Neon.TurquoiseText`, `PinkText`, `AmberText`, `BrandText`).
- A new round screen on a vivid backdrop goes inside `NightStage`.
- Screenshots: the menus in both looks, upright and landscape; the stages in the dark look (voting
  also in the light one, to show it is the same); the home with a group, the debate, the guesses, the
  pack editor, the podium and the records also at twice the font size.
