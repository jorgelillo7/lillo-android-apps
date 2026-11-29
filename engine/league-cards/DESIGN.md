# League Cards 2.0: design

Colours are in `game/palette.gd`; its tests check that they stay apart for every kind of colour
vision.

## Readability
- **Type** shows as a coloured disc under each unit, with a prop of the same colour:
  - defender: blue (`2b6fd6`), with a shield;
  - forward: orange (`f2a20c`), with a lance;
  - winger: green (`13a06f`), with a bow;
  - keeper: pink (`e05aa8`), with gloves.

  The shop cards, the plates' counts and the triangle legend use the same colours.
- **Team** shows as the body: white for the player, dark for the rival. The plates are blue for the
  player and pink for the rival.
- **Level** shows as size:
  - canteranos are small and grey;
  - level 1 is normal size;
  - level 2 is bigger, with a wider disc;
  - stars are the biggest, with a gold cap and a gold disc.
- **During a clash**, each unit has a health bar, and a bar at the bottom shows each side's share of
  health left. A star's ability calls out its name ("¡EL MURO AGUANTA!").

## Type
Luckiest Guy for titles and numbers, Fredoka for text meant to be read. Both are in
`lillo_core/fonts/`, shared with Summandos.

## Screens
- **Home:** division, titles, Grandes Llorones, finals won against each friend, and the nemesis
  ("Fabio te ha eliminado 3 veces. Revancha."). Buttons: Torneo, the week's Jornada, the jornada's
  table, and changing manager.
- **¿Quién eres?:** the seven managers plus Invitado.
- **The draw:** the round's duels with yours first, the rival's house, TOC and rule, and the
  rival's line for the draw.
- **The shop:**
  - the plates (hearts, counts by type);
  - the reporter's tip, which is always true;
  - shield and clausulazo buttons;
  - five cards, tagged CONTRA and ¡FUSIÓN!;
  - Caja, Vender, Renovar and ¡A la arena!;
  - the triangle.
- **The fight:** ×2, Saltar, the momentum bar, and banners for clausulazos, injuries and the veda.
- **Duel over:** a victory, a trip to the repesca or a trip to the final del llanto, with the
  rival's real line.
- **The end:**
  - the result and its ending text;
  - the change of division;
  - the chronicle's front page;
  - Compartir en el grupo (WhatsApp, as text);
  - in the jornada, the code to copy.

## Still placeholder
- The figures are `LilloFigure` with simple props.
- There is no icon, no sound and no Gemini art (`tasks.md` § 3).
- Portrait only.
