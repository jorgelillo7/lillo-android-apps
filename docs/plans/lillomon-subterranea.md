# Lillomon: La Subterránea

Built in 0.20. The behaviour is in `openspec/specs/lillomon/story/spec.md` (the place, the mask) and
`creatures/spec.md` (the raccoons); this keeps the rules its texts follow and what was measured.

## The rule of its texts

Something below ground, abandoned after years of trying to tile it. Nobody says what it was meant to
be; the neighbours only agree that it was needed. The joke is the tiling and nothing else: walls half
tiled, each stretch in another pattern, boxes of tiles by the hundred, a tiler who is always one box
short.

What its texts, names and pictures never use: the words metro, line, station, train, platform or
tunnel works, and any joke about cracks, damp, damaged houses or evictions.
`test_nobody_in_la_subterranea_says_what_it_was_meant_to_be` holds the list for every text of its
maps, in both languages; a new text there is covered by it.

## What is there

Three maps (`subterranea`, `subterranea_fondo`, `guarida`), entered by stairs beside San Fernando's
market with that town's stamp. The walls' panels, the boxes, the den's heap and the mask are drawn by
`tools/generate_subterranea.py`. Wild creatures (Mapillo, Callejín, Latacol; Muellín rarely) at 12 to
14 on the untiled floor of the far end only; three trainers at 13 to 15; a pallet of tiles before the
den that an earth, rock or metal technique shifts.

## Measured

`tools/playthrough.gd -- under` plays it straight after the first stamp, 100 games a cell on normal.

- Bots that heal lose 0.0 to 0.1 fights there; the careless one 0.5 to 0.8 to each trainer, as on the
  way to the first stamp. It suits a team that has just won San Fernando.
- A game that does it leaves with its first creature at 14 or 15 where it would have had 12: the Vega
  and Mejorada come a little easier to it.
- The mask, over eight pairings at 14, 30 and 60 with two bots: taking four breath moved the share of
  fights won by one or two points early and by nothing late; a quarter of the foe's whole breath
  moves it by one to four points at every level, and by twenty in one pairing. It is a quarter, never
  under four.
- Mapachorro ranks at 35 of 100 one against one at the highest level (`rank 8 mapachorro`).
- On a visit to the six Old Ones with a team of five at 60, the mask takes the visits won from 97 to
  98 of 100 on normal and from 85 to 94 on hard.
