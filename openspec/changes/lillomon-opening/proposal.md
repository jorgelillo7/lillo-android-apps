# Lillomon: the opening at home

## Why

A new game starts in the middle of the farm with the letter already read: the player does not know
who they are, where they live or what a lillomon is, and the first choice of the game comes a few
seconds later. The owner's word after playing on a handheld: "it starts very abruptly; put in a house
and the letter, and a short mentor's introduction".

## What changes

A new game, after "Who are you?" and "How do you want to play?":

1. **At home.** The player is in their room in Coslada (the `casa` map, which exists), in the
   morning, and can walk about. Their mother is there for this scene only.
2. **The letter.** She gives it: the two lines of today's `intro`, said by the letter as now. Then
   the goal reads "Ve a la granja de Tía Tere" / "Go to Aunt Tere's farm".
3. **Out of the door.** Leaving home before the first lillomon goes straight to the farm with a
   fade, instead of to Valleaguado: the streets between need a lillomon to walk safely.
4. **Aunt Tere introduces the lillomon.** On arriving, a full-screen scene: her portrait as drawn
   over the farm's fight backdrop, and Parlotín, the mascot, hopping beside her while she speaks.
   Six short lines, skippable line by line like any dialogue:
   - "¡Hola, cielo! Bienvenido al Corredor del Henares." (girl: "Bienvenida")
   - "Soy Tere. Llevo toda la vida en esta granja, rodeada de bichos con mucho genio."
   - "Los llamamos lillomon. Viven en las riberas, en los tejados, en las canteras…"
   - "Unos se hacen amigos tuyos y se pelean con otros por ti. Nunca a lo bruto: gana el más listo."
   - "En cada pueblo del Corredor hay quien los entrena. Y dan sellos a quien les gana."
   - "Pero para salir al camino hace falta un compañero. Ven, que te los enseño."
5. The farm goes on as today: `tere_hello`, the choice of the three, the first fight with Izan.

## What stays

- Games already saved continue where they were: the opening only runs in a new game.
- The room, the mother's house, the farm and the first fight are the same maps and the same fight.
- No new billed art: the mother and Parlotín are drawn already; Aunt Tere's portrait is shown as
  drawn (`portraits.py --recut tere`).
- Nothing borrowed: the scene is a mentor's welcome, a genre commonplace; words, people and places
  are ours, in both languages.

## Left out

Naming the hero, choosing a nickname for the first lillomon, a tutorial fight: none was asked for.
