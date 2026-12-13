# lillomon: the road toward Mejorada and the cathedral of scrap

## Why

The demo ends at the first stamp and the world ends with it: the guard south of the Real Sitio
shuts the only road on. A player who has the stamp has nothing new to walk into, and nothing to
do with a team that has just grown.

## What changes

- **A route south-east of the Real Sitio**, the Vega del Jarama: the path the guard shut now leads
  out of town along the river, for whoever holds the first stamp; a notice turns back whoever
  does not. Tall grass with creatures at levels 9 to 12, sand and reeds by the
  water, ledges that can be jumped down and not climbed, a thing to find.
- **Four creatures of its own**: Barbillo (water), which grows into Barbazo (water and metal) at
  level 13, Chatarraca (metal and wind) and Muellín (earth and metal).
- **Three trainers on it**, at levels 10 to 14, each with a first name. They ask "¿Combate?" like
  everybody else and none of them shuts the way.
- **A cathedral of scrap at its end**: one room, walked into from the route. It is an invented
  building raised by hand out of what others threw away; nobody real appears in it or is named.
  Creatures come out anywhere on its floor, less often than in grass, a plaque tells what the place
  is and something worth the walk lies at the back.
- **The guard moves** to the far end of the route, where the road goes on to Mejorada. The demo's
  end is unchanged: it is the stamp, and the road past the guard stays shut.

## Out of scope

- Mejorada itself, its leader and its stamp.
- The route in the balance simulation: it lies after the leader, where the simulated game stops.
- A grown form for Chatarraca and Muellín.

## Spec

`openspec/specs/lillomon/story/spec.md` gains "The road toward Mejorada" (the route is reached from
the Real Sitio, holds three trainers who ask and a thing to find, a ledge is one-way, the cathedral
is one room with creatures on its floor, the guard stands at the route's far end), each scenario
with its GUT test.

## Tasks

- [x] Maps `vega` and `catedral`, the exit from the Real Sitio, the guard moved
- [x] Sand and the cathedral's floor walkable; a ledge jumped down only
- [x] Creatures on a map's own ground (`lair`), with their own odds
- [x] Texts in Spanish and English; tests; spec
- [ ] Delete this folder when the branch merges
