---
name: ¿Hay jaleo? Metropolitano (stadium-events)
description: Busy days around the stadium, for neighbours aged 50–70 — light, big text, one answer
colors:            # ui/theme/JaleoTheme.kt (LightPalette, DarkPalette; JaleoLight / JaleoDark)
  Background: "#FBF7F1"   # cream (dark: #141B2D)
  Surface: "#FFFFFF"      # list rows (dark: #1F2940)
  Text: "#1E1B18"         # ink (dark: #F4F1EA); Ink stays on every answer card in both looks
  SecondaryText: "#3F3A35"  # darker than usual on purpose: older eyes (dark: #D3D8E2)
  Accent: "#2F5D8A"       # primary (dark: #8FB8F2)
  Busy: "#F2B544"         # amber: a match tomorrow (dark: #F6C453)
  Max: "#E8705F"          # coral: concerts, finals, Champions League nights, Real Madrid and Barcelona (dark: #F08A7E)
  Calm: "#8CC7A4"         # green: a quiet day (dark: #93D3AE)
components:
  answer-card: "Busy / Max / Calm fill, Ink text, 28 dp corners, 40 sp answer; a 64 dp drawn picture beside the day line, never over the answer: a cone and a car (busy), a megaphone with confetti (biggest days), a bench with a sleeping cat (quiet)"
  old-copy: "with events checked over 48 hours ago, a quiet day keeps its green card but doubts in its own big text (PROBABLY not), with when it last checked under it and Try again"
  day-sheet: "a tap on a coming day: its answer, Tell someone and, when the event has one, its official page"
  offline-card: "a sleepy cloud with its cable unplugged beside the message"
  art: "glossy cartoon pictures in the icon's style (tools/art/illustrations.py, prompts in tools/art/prompts/), WebP in drawable-nodpi; decorative, text sizes untouched"
  upcoming-row: "Surface, 10 dp edge in Busy or Max, 21 sp day + 18 sp what"
  widget-one-row: "the day and the time over the answer, whole at 110 x 60 dp, the smallest size a launcher gives it"
  widget: "Follows the phone's mode: light, the answer card's colours with Ink text (drawable/widget_*.xml); dark, deep tones of them (busy #6E5217, max #7A3229, calm #2B5A40) with #F4F1EA text and a 2 dp edge in the dark palette's answer colour (drawable-night-v31/; the text through Glance's day/night ColorProvider). On Android 11 and older Glance fixes the text colour when it draws the widget, so the background is fixed with it (drawable/widget_*_dark.xml, picked in code): the look follows the phone at the next update, within 30 minutes"
  icon: "a ringing glossy amber bell with a stadium floodlight behind it, on the house's dark-blue gradient (#2A5682 → #13263A); drawn art (tools/art/illustrations.py), every size by tools/generate_icon.py, a hand-drawn bell glyph for the themed icon; a generic floodlight, no club colours or crest"
---

## Overview

**Light by default**, because dark text on a light background reads best for the people it is for,
outdoors and with tired eyes. The dark look follows the phone's dark mode, or the choice in About →
Appearance, like every app with two looks (`JaleoLight` / `JaleoDark`, `LilloStyle`). The home-screen
widget follows the phone's mode only (a widget can't read the in-app choice): on a dark phone it
keeps the answer's colour as a deep tone with light text, so it does not glare among dark widgets.

One screen, one question. The answer card's colour is the answer: amber for a match, coral for the
biggest days (concerts, finals, Champions League nights, Real Madrid and Barcelona), green for a quiet day. Text never sits in a light grey: secondary
text is a dark brown in light mode. Sizes are large on purpose (32 sp title, 40 sp answer, nothing
under 15 sp).

The shared system (`docs/design.md`) still applies: `LilloPage`, the About sheet, the screenshot
tests with the accessibility checks.
