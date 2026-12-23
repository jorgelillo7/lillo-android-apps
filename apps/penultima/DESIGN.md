---
name: La penúltima (penultima)
description: The page's own look, a bar at night; the app only adds an icon, a splash and two notices in the same colours
colors:            # ui/PenultimaTheme.kt (res/values/colors.xml has Barra alone); the page's tokens (lillorepo packages/penultima/web/app.css)
  Barra: "#1A1210"     # background, splash, status and navigation bars
  Tabla: "#2A1D19"     # surfaces
  Borde: "#8B7567"     # outlines
  Crema: "#FFF4E4"     # text
  Corcho: "#CDB9A6"    # secondary text
  Naranja: "#FF9F1C"   # the round button; the notices' main button
  Vermut: "#C1272D"    # the icon's background (tools/generate_icon.py)
components:
  icon: "the page's bottle cap with a caña on vermouth red (#C1272D), built from the page's own drawings (web/icons.js, scripts/icon.py in lillorepo) by tools/generate_icon.py: adaptive foreground, a monochrome glyph (the cap's ring and the glass) for themed icons, the Play icon"
  splash: "the cap with the caña on Barra (drawable/splash.xml), the same picture the browser shows while the page loads"
  notification-icon: "a beer mug outline, 24 dp (drawable/ic_notification.xml): the small icon of a notification whose page gives none"
  notice: "LilloPage on Barra: the splash picture, a headline, one paragraph, and one or two buttons (Try again; Get Chrome when the phone has an app store). With no browser it also shows the page's address, to open elsewhere"
---

## Overview

**One look, dark**, because the page has one: a bar at night, cream text on dark wood, an orange
bottle cap to press. The app follows it everywhere it draws something itself, so that nothing
changes colour between the icon, the splash, the page and a notice: the system bars and the
splash are `Barra`, and the notices use the page's palette through a single dark `LilloStyle`
(`PenultimaStyle`). There is no light look and no Appearance setting.

Everything else on screen is the page, drawn by the browser: its design is in lillorepo,
`packages/penultima/DESIGN.md`. To change a colour, change it there first and bring it here.

The shared system (`docs/design.md`) applies to the notices: `LilloPage`, `LilloBigButton`,
`LilloSecondaryButton`, and the screenshot tests with the accessibility checks.

## What the browser decides

- On a wide screen (a tablet, an unfolded foldable) Chrome draws the status bar in the phone's
  own light or dark colour, not in `Barra`.
- The first time the app opens, Chrome shows its line "Running in Chrome" at the bottom, once.
- A notification shows the picture the page sends (its cap) beside the text; the small icon is
  the page's badge, or the mug above when the page gives none.
