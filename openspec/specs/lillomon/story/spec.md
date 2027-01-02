# Capability: story

The journey from home to the ninth stamp, the Lillostela and what comes after it: the maps and their
people, money, and the saved game.

- **Source:** `engine/lillomon/main.gd`, `engine/lillomon/story/`, `engine/lillomon/game/maps.gd`, `engine/lillomon/game/save.gd`,
  `engine/lillomon/game/feedback.gd`, `engine/lillomon/game/atlas.gd`, `engine/lillomon/view/screens.gd`,
  `engine/lillomon/view/minimap.gd`, `engine/lillomon/view/atlas_sheet.gd`
- **Verified by:** `engine/lillomon/tests/`; each scenario names its tests, and `scripts/check_specs.py` checks that they exist

---

### Requirement: The opening at home

A new game SHALL start in the player's room in Coslada: their mother is there and gives them the
letter, and the goal is the farm. Leaving home before the first lillomon SHALL go straight to the
farm, since the streets between are no place without one. There Aunt Tere SHALL introduce the
lillomon in a full-screen scene before she shows her three. A game already saved with a lillomon
SHALL continue where it was, without the opening.

#### Scenario: at home
- **WHEN** a new game begins **THEN** the player stands in their room with their mother, who gives the letter, and the goal names the farm
- *Verifies:* `test_a_new_game_starts_at_home_with_the_letter`

#### Scenario: out to the farm
- **WHEN** the player leaves home with no lillomon **THEN** they arrive at the farm, not in Valleaguado
- **WHEN** the player leaves home with one **THEN** they are on their doorstep
- *Verifies:* `test_leaving_home_the_first_time_goes_to_the_farm`

#### Scenario: the introduction
- **WHEN** the player first arrives at the farm **THEN** Aunt Tere introduces the lillomon once, in the words for a girl or a boy
- *Verifies:* `test_aunt_tere_introduces_the_lillomon_once`

#### Scenario: a game from before
- **WHEN** a saved game with a lillomon is continued **THEN** it goes on from its place, with no opening
- *Verifies:* `test_a_saved_game_skips_the_opening`

### Requirement: The route to the stamp

The farm cannot be left without a lillomon. Choosing one brings
the rival and a fight, then Coslada opens. After three captures the rival waits at the station;
beating him opens the road to San Fernando. The leader wants her two apprentices beaten first and
then gives the stamp. Losing a fight wakes the player, healed, where the team last rested. The
rival's second team stands a level under the player's strongest and never past two under the first
leader's, so training one creature far ahead does not raise him out of reach.

#### Scenario: gates
- **WHEN** the player tries the road to San Fernando before the rematch **THEN** the rival stops them
- **WHEN** the leader is spoken to before her apprentices are beaten **THEN** she does not fight
- **WHEN** the leader is beaten **THEN** the stamp is on the pass and saved
- **WHEN** the player's strongest stands far above the first leader's **THEN** the rival's second team stays two under hers
- *Verifies:* `test_the_farm_cannot_be_left_without_a_lillomon`,
  `test_choosing_a_lillomon_brings_the_rival_and_a_fight_then_coslada_opens`,
  `test_after_three_captures_the_rival_waits_at_the_station_and_beating_him_opens_the_road`,
  `test_the_road_to_san_fernando_waits_for_the_rematch`,
  `test_the_leader_wants_her_apprentices_beaten_and_then_gives_the_stamp`,
  `test_losing_to_the_leader_wakes_the_player_where_they_last_rested`,
  `test_the_rival_s_second_team_follows_the_player_s_best_and_stops_under_the_first_leader`

### Requirement: The grass is calm after a wild fight

After a wild fight, won, lost or left, the next three steps in the grass SHALL meet nothing, so
the player can walk out of it or on; then the grass is the grass again.

#### Scenario: three calm steps
- **WHEN** a wild fight has just ended and the player takes three steps in tall grass **THEN** nothing comes out at any of them, whatever the luck
- **WHEN** they go on walking in it **THEN** a creature comes out again
- *Verifies:* `test_the_grass_is_calm_for_a_few_steps_after_a_wild_fight`

### Requirement: Trainers ask first

Somebody who waits for a fight SHALL ask for it and take no for an answer: after their own lines
comes "¿Combate?" with "Sí" and "Ahora no". The focus waits on "Ahora no", and going back means no.
A no sets nothing and they ask again the next time. The rival's first fight, at the farm, is not
asked; his second and the leader's may be declined, and the road they guard stays shut until they
are won. A mark hangs over whoever would fight if asked now, and goes once they are beaten.

#### Scenario: a question before a fight
- **WHEN** a trainer is spoken to **THEN** they ask, and "Ahora no" leaves no fight, no flag and no coins
- **WHEN** they are spoken to again **THEN** they ask again, and "Sí" starts the fight
- **WHEN** a controller is in use **THEN** the focus is on "Ahora no", and B answers no without leaving the map
- **WHEN** the player takes their first lillomon **THEN** the rival's fight starts unasked
- *Verifies:* `test_a_trainer_asks_first_and_a_no_leaves_them_to_be_asked_again`,
  `test_the_question_waits_on_no_and_going_back_means_no`,
  `test_choosing_a_lillomon_brings_the_rival_and_a_fight_then_coslada_opens`

#### Scenario: declining the fights that open the way
- **WHEN** the rival's second fight is declined **THEN** he waits at the station and the road to San Fernando stays shut
- **WHEN** the leader is declined **THEN** no stamp is given and she asks again
- *Verifies:* `test_the_rematch_and_the_leader_may_be_declined_and_the_road_stays_shut`

#### Scenario: the mark of a fight on offer
- **WHEN** a map is entered **THEN** each unbeaten trainer carries the mark, the leader only once her apprentices are beaten
- **WHEN** a trainer is beaten **THEN** their mark goes
- **WHEN** the mark is a leader's or that of a trainer of a leader's grade **THEN** its bubble is gold with a crown or a star standing over it, a shape of its own and taller than the plain one, resting over the top of the trainer's picture; the day's rematch carries the same one
- *Verifies:* `test_a_mark_hangs_over_whoever_would_fight_if_asked`,
  `test_a_leader_and_a_trainer_of_a_leader_s_grade_carry_a_mark_of_their_own_shape`

### Requirement: Faces and figures

Somebody of a map SHALL speak with a face when one is drawn for them, for their trade or for their
figure, and with none otherwise. In a fight a trainer SHALL stand behind their creature, with one
mark for each creature they bring; nobody stands behind a wild one. A wild fight, a trainer's and
the leader's SHALL each play their own tune and a won fight the win tune; a tune not composed yet
gives way to the trainer's, or to none, without an error.

#### Scenario: who is speaking and who is fighting
- **WHEN** a person with no picture speaks **THEN** the box shows their name and no face
- **WHEN** a person with a picture speaks **THEN** their face is sharp: at least two pixels for each unit of the box, drawn smooth
- **WHEN** a trainer's fight starts **THEN** their figure is on their side and their team is counted
- **WHEN** the screen is on its side, near-square ones included **THEN** the trainer is whole on it and no status box covers their face
- **WHEN** the screen is upright, a foldable's short outer one included, and the foe's box holds every chip **THEN** the trainer stands whole on the screen, clear of the foe's plate and over the words
- **WHEN** the leader is fought before her tune is composed **THEN** the trainers' tune plays
- **WHEN** anybody who fights is met **THEN** they go by a first name and have a walking figure, a figure for the fight and a face
- *Verifies:* `test_a_fight_takes_the_tune_of_who_is_fought_and_falls_back_while_one_is_not_composed`,
  `test_every_trainer_has_a_first_name_a_figure_and_a_portrait`,
  `test_somebody_speaks_with_their_face_when_one_is_drawn_and_without_it_when_not`,
  `test_every_face_in_a_talk_is_drawn_sharp`,
  `test_a_trainer_stands_behind_their_creature_with_their_team_counted`,
  `test_a_trainer_stands_in_sight_beside_the_status_boxes_on_every_sideways_screen`,
  `test_the_trainer_never_covers_the_foe_s_box`

### Requirement: One tap, one step of a talk

A tap on the dialogue SHALL count once: it completes the line being written or goes to the next,
and the one that closes the box SHALL NOT press what the box was covering.

#### Scenario: the last line
- **WHEN** the last line is closed with a tap where the A button is **THEN** the talk ends and does not start again
- *Verifies:* `test_a_tap_that_closes_the_talk_does_not_start_it_again`

### Requirement: People to talk to

Each town of the demo (Puerto, Casco, Valleaguado, the station, the Real Sitio) SHALL have at least
four people who only talk, and whoever only talks SHALL say something else when spoken to again,
coming round to the first after the last; Aunt Tere speaks by the stage of the story, and the
guard at the bridge has his two lines and says so. A beaten trainer SHALL have more than one thing
to say too. Every line is written in Spanish and in English. Some of those who only talk SHALL walk a beat:
a straight line between two tiles and back, in plain sight, off the ways in and out, standing a
while at each end. They SHALL not step onto the player or onto a tile the player is stepping to,
the player SHALL not step onto theirs, and they SHALL stand still while anybody is speaking.

#### Scenario: talking twice
- **WHEN** somebody who only talks is spoken to a second time **THEN** they say something else
- **WHEN** a beaten trainer is spoken to a second time **THEN** they say something else
- *Verifies:* `test_the_towns_have_people_and_whoever_only_talks_has_more_than_one_thing_to_say`,
  `test_people_say_something_new_each_time_and_come_round_again`

#### Scenario: somebody walking
- **WHEN** the player stands on the next tile of a walker's beat **THEN** the walker waits
- **WHEN** a walker sets off **THEN** the tile ahead and the one they leave are both taken until they arrive
- **WHEN** a game saved on the first tile of a beat is opened **THEN** the walker is at the other end
- *Verifies:* `test_somebody_on_a_beat_walks_it_gives_way_and_turns_round`,
  `test_a_beat_is_a_straight_open_line_in_plain_sight_with_a_way_round`

### Requirement: Home has an inside

The door of the player's house in Valleaguado SHALL lead into a room with walls on its sides and a
back wall seen face on, and the room's way out SHALL lead back to the doorstep. The bed, the
bookcase and the television SHALL each have something to say.

#### Scenario: going home
- **WHEN** the player walks into the door of home **THEN** they stand on the mat inside
- **WHEN** the player walks out past the mat **THEN** they stand on the doorstep
- *Verifies:* `test_the_door_of_home_leads_into_a_room_with_walls_and_back_out`

### Requirement: The champion's house

The block at the west end of the Casco's square SHALL have a door into one room with walls on its sides,
a back wall seen face on and a mat, whose way out leads back to the doorstep. Luisín, the Last Stage's
champion, SHALL give the next of his tips each time he is spoken to, in both languages, and offer a
fight through the question trainers ask to whoever insists. His team SHALL be six final forms at
level 60, the highest a player's creature reaches, the same every time he is fought, with their hardest techniques picked, played as on hard whatever the difficulty.
Losing to him SHALL cost nothing: he heals the team where it stands, and he can be asked again.
Beating him SHALL dress the hero on the map in a champion's scarf from then on. The first win
SHALL be kept on record with the game, the team used and the time played by then, never written
over, and told on the pass; a game with a win but no record takes it from its next win. The Champion's
Stamp is not his to give at home: the pass SHALL show it, apart from the leaders' stamps and never
counted with them, once the Last Stage is won, which nothing in the demo does.

#### Scenario: the house and its room
- **WHEN** the player walks into the door of that block in the Casco **THEN** they stand on the mat of his room
- **WHEN** the player walks out past the mat **THEN** they stand on the doorstep
- **WHEN** the room names a picture of its own for a piece of furniture **THEN** that picture is used once it is drawn, and the usual one until then
- *Verifies:* `test_the_champion_s_house_in_the_casco_has_a_door_a_room_and_a_way_back`

#### Scenario: tips, then a fight for whoever insists
- **WHEN** he is spoken to **THEN** he gives a tip, and a different one the next time
- **WHEN** he is spoken to for the third time in a row **THEN** he asks "¿Combate?", and a no costs nothing
- **WHEN** every tip has been heard **THEN** the tips come round again, and the second time in a row is enough for the offer
- *Verifies:* `test_the_champion_gives_a_different_tip_each_time_and_offers_a_fight_to_whoever_insists`

#### Scenario: his team
- **WHEN** his team is made **THEN** it is six final forms at level 60, each using its hardest hit of its own elements, and somebody in it stands up to every element
- *Verifies:* `test_the_champion_s_team_is_at_level_60_in_final_forms_and_covers_itself`

#### Scenario: losing to him
- **WHEN** the player loses on easy **THEN** he has played as on hard, the team is healed in his room, no coin is lost, the last place rested is unchanged, the player can walk away and he can be asked again
- *Verifies:* `test_losing_to_the_champion_costs_nothing_and_leaves_the_player_on_their_feet_in_his_room`

#### Scenario: beating him
- **WHEN** the player beats him **THEN** the flag of it is kept, the prize is paid that first time only, and he offers a fight again with the same team
- *Verifies:* `test_beating_the_champion_sets_a_flag_pays_once_and_he_fights_again`

#### Scenario: the champion's scarf
- **WHEN** the player beats him for the first time **THEN** he gives a champion's scarf and the hero wears it at once
- **WHEN** the game is opened again or the map changes **THEN** the hero, girl or boy, still walks in it
- **WHEN** a hero's sheet with the scarf is not drawn **THEN** the plain sheet is used
- *Verifies:* `test_the_hero_wears_the_champion_s_scarf_once_luisin_is_beaten`,
  `test_beating_the_champion_sets_a_flag_pays_once_and_he_fights_again`

#### Scenario: the record of the first win
- **WHEN** the player beats him at home for the first time **THEN** the game keeps the team that went into the fight, species and level in order, and the time played by then
- **WHEN** the player beats him again **THEN** the record is not written over
- **WHEN** a game that beat him before records were kept beats him again **THEN** that win is the one recorded
- **WHEN** he has been beaten **THEN** the pass has a section for the record, headed by the time played, with the team's creatures small in a row and each one's level under it, and he quotes the time when he is asked for another fight
- **WHEN** the game is on the map, in a fight or on a screen of the world **THEN** its time played adds up, and is saved with it; the title does not count, and neither does the time the game spent paused or in the background
- *Verifies:* `test_the_pass_and_the_resting_place_are_saved`,
  `test_a_game_that_beat_the_champion_before_records_were_kept_gets_one_from_its_next_win`,
  `test_the_time_played_is_counted_on_the_map_and_the_first_win_is_shown_on_the_pass`,
  `test_beating_the_champion_sets_a_flag_pays_once_and_he_fights_again`

#### Scenario: the Champion's Stamp
- **WHEN** the Last Stage has been won **THEN** the pass shows the Lillostela, in gold, outside the leaders' boxes
- **WHEN** the pass counts its stamps or a road asks for one **THEN** the Champion's Stamp is not among them
- **WHEN** the player beats Luisín at home **THEN** no stamp is given and the Last Stage is not won
- *Verifies:* `test_the_champion_s_stamp_is_for_winning_the_league_and_apart_from_the_leaders`,
  `test_beating_the_champion_sets_a_flag_pays_once_and_he_fights_again`

### Requirement: An answer to the first leader

The grass of La Cañada, on the way to the Real Sitio, SHALL hold as one of its common creatures one
whose element beats two of the leader's three, at a level near hers and no harder to catch than the
other common ones; the sign at La Cañada SHALL name it and what its element beats.

#### Scenario: a starter that struggles
- **WHEN** the player walks the grass of La Cañada **THEN** about one creature in three is a Chivasco, of fire, which beats her plant and her metal
- **WHEN** the player reads the sign of La Cañada **THEN** it names the Chivasco and what fire beats
- *Verifies:* `test_the_grass_before_the_first_leader_holds_an_answer_to_her_team_and_a_sign_says_so`

### Requirement: La Cañada and San Fernando told at a glance

La Cañada SHALL be the drove road it is named after: a sand road four tiles wide from the north edge
to the south one, with its milestones, its trough and a flock, crossed by the street that joins
Coslada and San Fernando. The Hospital del Henares SHALL stand south of that street, with its white
canopy on tall columns. San Fernando SHALL run from west to east as the town does: the square with
the long front of the Royal Factory, a street with the weavers' houses, the round garden with its king
among cedars, the ring road, a channel, and the promenade between two rows of trees to the Jarama.
Everybody who stands there, every sign and every find SHALL be reached on foot and hidden by no
building. The way into La Subterránea keeps its place. Two trainers more on each map SHALL fight only
whoever speaks to them, shut no way and are not asked for by the leader; San Fernando's two only
talk until the first leader is beaten.

#### Scenario: the walk from the station to the river
- **WHEN** La Cañada is looked at **THEN** the drove road reaches both edges and the hospital is south of the street
- **WHEN** San Fernando is looked at **THEN** the factory, the king and the trees of the promenade follow each other eastwards and an open street joins the two squares
- **WHEN** the player looks for anybody, any sign or any find of either map **THEN** there is a way to it and no building stands over it
- **WHEN** the player walks past the drover, the runner, the gardener or the skater **THEN** no fight begins, and the leader fights without them beaten
- **WHEN** the gardener or the skater is spoken to before the first stamp **THEN** they talk, and with it they fight
- **WHEN** the ring road is followed north **THEN** it leads to the library, the theatre and the square of the clover, a dead end that asks for no stamp, with two optional trainers at the town's early levels
- *Verifies:* `test_the_drove_road_runs_north_to_south_with_the_hospital_south_of_the_street`,
  `test_the_real_site_goes_from_the_factory_to_the_river`,
  `test_the_ring_road_leads_north_to_the_library_the_theatre_and_the_square_of_the_clover`,
  `test_everybody_everything_and_every_sign_of_san_fernando_is_reached_and_seen`,
  `test_the_new_fights_can_be_walked_past`,
  `test_the_gardener_and_the_skater_fight_whoever_holds_the_first_stamp`, `test_the_way_into_the_cave_stays_as_it_was`

### Requirement: The road toward Mejorada

The path south of the Real Sitio SHALL open to whoever holds the first stamp and turn back
whoever does not, and SHALL lead to the Vega del Jarama, a route with tall grass, five
trainers whose strongest stand at levels 10 to 14 and who ask before they fight and shut no way, and
a thing to find. A ledge on it SHALL be jumped down in one stride and never climbed. A raised bank
SHALL be climbed only by its stairs and left by them or by dropping off its south face where no
earth wall stands under it. The Henares joins the Jarama on it, a footbridge SHALL cross below the
meeting, and a viaduct hangs over its south end. The far bank SHALL lead on, with no guard and no
stamp asked, past the Lagunas de la Presa to Mejorada del Campo. In the town, at the top of a flight
of red steps, a cathedral of scrap SHALL be one room, with creatures on any of its floor,
less often than in grass, a plaque and a thing to find; nobody stands in it, and stairs at the
back of its nave go down to the crypt.

#### Scenario: past the first stamp
- **WHEN** the player takes the path south out of the Real Sitio without the stamp **THEN** a notice sends them back
- **WHEN** the player takes it with the stamp **THEN** they are on the Vega del Jarama
- **WHEN** the player walks down onto a ledge **THEN** they land under it, and from below it is a wall
- **WHEN** the player walks the cathedral's floor **THEN** a creature may come out, and its ways out are the way in and the stairs down
- **WHEN** the player reaches the route's far end **THEN** nobody stands there and the road goes on to the lagoons
- **WHEN** a path runs along the top of a bank **THEN** it is as high as the bank: walked from the stairs and from the bank's lawn, never from below, and the bank's edge is drawn unbroken under it
- *Verifies:* `test_the_road_toward_mejorada_opens_with_the_first_stamp`,
  `test_the_road_toward_mejorada_leaves_the_real_sitio_and_reaches_the_town`,
  `test_the_cathedral_of_scrap_is_one_room_with_creatures_on_its_floor`,
  `test_a_ledge_is_jumped_down_and_never_climbed`,
  `test_a_raised_bank_is_climbed_by_its_stairs_and_left_by_them_or_off_its_south_face`

### Requirement: The second stamp, under the cathedral

Past the Vega the road SHALL go by the Lagunas de la Presa, with four trainers, a gate on its jetty
with something behind it, and a guard at the iron bridge, and south to Mejorada del Campo: a town
with a vet, a shop, a bench, people to talk to, five trainers, its town hall, its church, the cathedral
of scrap and, to the south-west, the road to the jetty. East of the town and leading nowhere else, the
Olivar Grande SHALL be a route with tall grass, three trainers and a ditch with something behind it.
Every trainer between the first stamp and the cathedral can be walked past. None of those roads asks for a stamp
beyond the first. A game kept by an earlier version on any tile of the four maps, at any point of the
story, SHALL open on the same map, on that tile or on free ground from which its goal can be walked to,
with its stamps, its team, its bag and what it had opened as they were.

The stamp of Mejorada SHALL be won in a workshop under the cathedral of scrap, reached by its
crypt. The leader there SHALL fight only whoever has beaten her two helpers, lead a team of
metal whose strongest stands four levels over the first leader's, fight in the cathedral, and give
the Scrap Stamp, the second box of the pass. The goal line SHALL send the holder of the first
stamp to Mejorada, then, once there, to its stamp, and after it toward the iron bridge.

Each obstacle SHALL be drawn as what it is (a bramble, a ditch, a gate, a drum, a heap of scrap,
a dark doorway) and have its own lines for facing it, for a party that cannot open it, for one
too weak, and for opening it.

#### Scenario: the road to Mejorada
- **WHEN** the map is looked at **THEN** the Vega, the olive grove, Mejorada and the lagoons are joined both ways with no stamp asked, and Mejorada has a vet and a shop
- **WHEN** a game saved by 0.15 on the Vega with the first stamp is opened **THEN** its goal points to Mejorada, nobody stands in its way, and walking into the town turns the goal to its stamp
- *Verifies:* `test_the_road_toward_mejorada_leaves_the_real_sitio_and_reaches_the_town`,
  `test_a_game_of_0_15_walks_on_to_the_second_stamp`, `test_the_goal_follows_the_story`

#### Scenario: a game kept before the road moved
- **WHEN** a game of 0.20 or 0.21 was closed on any tile of the four maps, before or after the crypt and with one, two or seven stamps **THEN** it opens on that map, nothing it had is lost, and the way toward its goal can be walked
- **WHEN** its team last rested on a tile of Mejorada that is now a building **THEN** it wakes in the town, on free ground
- *Verifies:* `test_a_game_kept_on_any_tile_of_the_old_road_goes_on_from_the_same_place`,
  `test_the_goal_is_a_walk_away_from_every_place_of_the_road`,
  `test_a_game_that_rested_in_the_old_town_wakes_in_the_new_one`

#### Scenario: under the viaduct
- **WHEN** the player walks under the viaduct of the Vega **THEN** it is over them and is seen through, and it is whole again once they are past
- *Verifies:* `test_the_viaduct_hangs_over_the_player_and_is_seen_through`

#### Scenario: any starter gets there
- **WHEN** a game holds only its starter, whichever it is **THEN** every obstacle between it and each leader opens with a technique that starter has learnt, and its breath covers all it can open in a closed room in one visit
- *Verifies:* `test_every_stamp_is_reached_by_any_starter_alone`

### Requirement: The third stamp, in the park

The road north out of the lagoons SHALL open to whoever holds the Scrap Stamp and turn back
whoever does not, with its own notice. It SHALL cross the Henares by the iron bridge, a route with
tall grass and four trainers where the rival waits between its two walls of lattice, tied over the
walkers' heads, with a third team (two creatures
of his own and, last, the one he chose against the player's starter), and reach Torrejón de
Ardoz: a town with a vet, a shop, people to talk to, four trainers, the town hall and the church on
its square, the railway station on the line the south road crosses, and a guard by the
road north. Of its two roads east the northern SHALL lead to Alcalá and the southern to the park.
Parque Europa SHALL hold the leader at the foot of its tower, at the end of an avenue behind
a ring of pigeons that any plain technique scatters: he fights only whoever has beaten his two
keepers, leads a team with rock in half of it whose strongest stands eight levels over the first leader's, fights
before his own backdrop and gives the Model Stamp, the third box of the pass. The goal line SHALL send the holder of the
second stamp to Torrejón, then to its stamp.

The park's monuments SHALL stand over whoever walks among them, each on the side of the park where it
really is: the tower and the atom are walked under, the gates of Alcalá and of Berlin walked through,
the lake crossed at the feet of the bridge of two towers. A monument, like anything of `over` with a
foot, is drawn before or behind the walkers by where its foot is, blocks only where it touches the
ground, and SHALL thin out while its solid part hides the player.

A game saved in any of the three places when they had another shape SHALL go on in the same place, on
ground the player can leave.

An obstacle MAY name the techniques that open it. Nine do, each off the way to any fight: a
bank by the bridge, a dry vine and a dark shed in the park, a dead beacon on the slope under
Paracuellos, the nests of the storks on the island of Alcalá, a washed-out path in the
gullies, a cold oven on the plain of Meco, a gap in the cliff top west of Rivas, and a wall of crates
by the stage on the hill of Vallecas. Each SHALL open only for a technique
that is one last form's own, never for another of the same element, and has something behind it;
its hint names the creatures that could.

#### Scenario: over the bridge
- **WHEN** the map is looked at **THEN** the lagoons' north road asks for the Scrap Stamp and has its notice in both languages, the bridge, Torrejón and the park are joined both ways with no stamp asked but on the road north, Torrejón has a vet and a shop, and the leader stands in the park with a team of rock, his own hall and two keepers to beat first
- **WHEN** a game takes the second stamp **THEN** its goal points over the bridge, and in Torrejón turns to the park's stamp
- *Verifies:* `test_the_iron_bridge_opens_with_the_second_stamp_and_leads_to_torrejon_and_its_park`,
  `test_a_game_of_0_15_walks_on_to_the_second_stamp`, `test_the_goal_follows_the_story`,
  `test_alcala_is_the_northern_road_east_and_the_park_the_southern`

#### Scenario: among the monuments
- **WHEN** the pigeons are still there **THEN** the two keepers, the kiosk and the dealers are met and the leader is not
- **WHEN** they are gone **THEN** the player walks under the tower to him
- **WHEN** a monument's solid part hides the player **THEN** it is seen through; in front of it, beside it or in one of its openings it is whole
- **WHEN** a game is loaded that was saved on any tile of the three places as they were **THEN** it opens there on ground that leads out
- *Verifies:* `test_the_pigeons_are_the_only_way_to_the_leader`, `test_the_way_through_every_monument_is_open`,
  `test_a_tall_piece_stands_among_the_people_with_its_foot_on_its_tile`,
  `test_it_thins_out_only_while_it_hides_the_player`,
  `test_it_stays_whole_while_the_player_shows_through_its_openings`,
  `test_a_game_saved_on_any_tile_of_the_old_torrejon_goes_on_where_the_player_can_leave`

#### Scenario: side rewards for grown creatures
- **WHEN** a last form faces the obstacle that names its technique **THEN** that technique is its one row
- **WHEN** a starter's middle form of the same element faces it **THEN** it has no row
- **WHEN** none of the thirteen is opened **THEN** every trainer and the leader are still met, and something lies behind each
- **WHEN** the rival is fought on the bridge **THEN** his third creature is the one he chose against the game's starter, at the level written for it
- **WHEN** each is walked to from the edge of its map with the creature that opens it **THEN** it opens, breath is paid, a find that was out of reach is taken, the way out is clear, and the saved game keeps it open and the find taken
- *Verifies:* `test_a_side_reward_opens_only_for_a_last_form_s_own_technique`,
  `test_every_side_way_is_walked_opened_and_kept`

### Requirement: The fourth stamp, on the cliff

The road north out of Torrejón SHALL open to whoever holds the Model Stamp and turn back whoever
does not, with its own notice. It SHALL lead through El Avalón, a route with tall grass and
trainers around a roundabout, under a motorway and past a radar in its dome, up to Paracuellos de
Jarama: a town over the valley, told by its brick church, its town hall and the runways seen from
its viewpoint, with a vet, a shop and people to talk to. In its control room the leader fights only whoever has beaten her two helpers, leads
four creatures whose strongest is of the wind and stands twelve levels over the first leader's,
and gives the Cliff Stamp, the fourth box of the pass, together with a bike. With the bike a step under the sky SHALL take half the time it would on foot, running
or not, and indoors the same as before; a game continued rides at once.

The Cliff Stamp SHALL open the way down: the slope under the town, with ledges that are only
jumped downward and the rival half-way with a fourth team, the estate and allotments by the river and,
west over it, the stone bridge of Viveros into the east end of the Barrio de la Estación, which nobody guards any more; without the stamp
each of those ways turns back with its notice. The goal line SHALL send the holder of the third
stamp up to Paracuellos, then to its stamp, and with it down to the bridge.

Eight optional trainers stand off the way along those maps and SHALL be worth a tenth of the usual
coins and experience, so that the leaders after them stay as hard. A game saved on any tile these
maps had SHALL go on where the player can stand and walk out.

#### Scenario: up to the cliff and home by the bridge
- **WHEN** the map is looked at **THEN** Torrejón's north road asks for the Model Stamp, the way from Torrejón to the control room runs through El Avalón and Paracuellos, the way from Paracuellos to the station runs down the slope and the allotments, each gated way asks for the Cliff Stamp with a notice in both languages, the station has no guard, and the leader needs her two helpers, gives the stamp and the bike and ends her four on a creature of the wind at the level of a fourth leader
- **WHEN** a game takes the third stamp **THEN** its goal points to Paracuellos, there to the stamp, and with it down the slope to Los Berrocales
- **WHEN** the goal lies past a way the game's stamps do not open **THEN** the minimap's mark points along a way they do open, and a game from before places were kept is shown no place past such a way
- **WHEN** a game had beaten the fourth leader without the bike **THEN** it is given on loading
- **WHEN** a game was saved on any tile of the five maps, on foot or with the bike, before they took their present shape **THEN** it wakes on that map, on ground with a way out
- **WHEN** the player stands at the viewpoint on an upright screen **THEN** the camera looks further west, so that the runways are seen
- **WHEN** any way between those maps is taken **THEN** it lands beside the way back, and every exit, person, sign and find is reached
- **WHEN** the Calle Real is followed east out of Paracuellos **THEN** it reaches Miramadrid on the same map, a quarter of flats and houses that leads nowhere else, with two optional trainers at the town's levels
- *Verifies:* `test_a_game_saved_on_any_tile_of_the_old_maps_goes_on_where_the_player_can_leave_walking_or_riding`,
  `test_every_way_in_and_out_of_the_road_to_paracuellos_agrees_with_the_one_back`, `test_every_exit_person_find_and_sign_of_the_road_to_paracuellos_is_reached_with_the_obstacles_open`,
  `test_at_the_viewpoint_a_tall_screen_looks_out_over_the_valley`, `test_the_bridge_goes_west_to_the_east_end_of_the_station`, `test_the_trainers_added_to_the_road_pay_a_tenth_and_speak_both_languages`,
  `test_the_calle_real_goes_on_east_to_miramadrid_and_the_old_town_stays_where_it_was`,
  `test_a_trainer_who_pays_a_share_gives_that_share_of_coins_and_experience`
- *Verifies:* `test_the_cliff_is_reached_through_el_avalon_and_the_bridge_home_opens_with_its_stamp`,
  `test_the_goal_follows_the_story`, `test_the_goal_is_never_pointed_at_through_a_way_the_game_s_stamps_do_not_open`

#### Scenario: the bike
- **WHEN** the fourth leader is beaten **THEN** the stamp and the bike are given and saved, a step under the sky takes half the time, a step indoors takes what it took, and a game entered again rides at once
- *Verifies:* `test_the_fourth_leader_gives_the_bike_and_under_the_sky_a_step_takes_half_the_time`

### Requirement: The fifth stamp, in Alcalá

A bike lane out of Torrejón SHALL open to whoever holds the bike, which comes with the Cliff Stamp,
and turn back whoever does not, with its own notice. It runs beside the railway, a route with
tall grass and trainers, to Alcalá de Henares: a town with a vet, a shop, people to talk to, a
trainer, and the rival under its arcades with a fifth team. In the cloister of its Old College the
leader, the beadle, fights only whoever has beaten his two students, leads four creatures whose
strongest is of the light and stands sixteen levels over the first leader's, and gives the
Cloister Stamp, the fifth box of the pass, together with a lantern. The town SHALL be known by what is
really there and where it is: the golden front of the college, a main street walked under the arcades of
both its sides, the church with its storks, the gate walked through on the way to the ruins, the bandstand
and the lone tower in the square. Its storks SHALL be met on its lawns, and nothing on its pavements. Mosaics and the paving of the court lie on the ground, under everybody.
A game saved on any tile these places had in another shape SHALL go on where the player can leave.
The trainers added off the way pay a tenth, and each has a second thing to say. South of the town lie the Roman ruins, a route, and under them the galleries: a place
with no light, entered only by whoever holds the lantern, where only the round it lights is seen
and creatures come out of the floor. The way through the galleries SHALL need no technique; their
far way out leads to the hills. East of the town an island in the river is a side trip.
Somebody who only talks MAY say something else once a stamp is held: the archaeologist at the
ruins turns back whoever has no lantern and lets its holder down. The goal line SHALL send the
holder of the fourth stamp down the cliff to the bridge and then to Alcalá, or straight to its
stamp once Alcalá is reached by any way, and with the stamp down to the galleries.

#### Scenario: by bike to Alcalá and down with the lantern
- **WHEN** the map is looked at **THEN** the lane out of Torrejón asks for the Cliff Stamp with the notice of the bike, the way to the cloister runs along the lane and through Alcalá, the galleries are reached only through the ruins and only with the Cloister Stamp, they are indoors and dark, the leader needs his two students, gives the stamp and the lantern and ends his four on a creature of the light at the level of a fifth leader, each obstacle of the stamp opens to the elements written for it, and the rival waits in Alcalá
- **WHEN** the fifth leader is beaten **THEN** the stamp and the lantern are given, the mouth of the galleries opens, the archaeologist says her other line, and in the galleries the player carries the round of light, which the ruins above do not show
- **WHEN** a game takes the fourth stamp and gets home **THEN** its goal points to Alcalá, there to the stamp, and with it to the galleries; one that reached Alcalá without going down the cliff is pointed to the stamp too
- *Verifies:* `test_alcala_is_reached_by_bike_and_its_galleries_only_with_the_lantern`,
  `test_the_fifth_leader_gives_the_lantern_and_the_archaeologist_lets_its_holder_down`,
  `test_the_goal_follows_the_story`

#### Scenario: the colleges' street of Alcalá
- **WHEN** Alcalá is walked east of the old college **THEN** the library, the colleges, the hermitage and the church stand there, the only way out of that end is the road to the island, no way there asks for a stamp, its trainers fight at the town's levels for a branch's share, the town has more built tiles than any other, and a game kept on the old east edge goes on from the same spot
- *Verifies:* `test_the_colleges_street_is_east_of_the_old_college_and_the_island_s_road_runs_through_it`,
  `test_the_town_is_the_biggest_of_the_road_and_its_new_trainers_fight_at_its_levels`,
  `test_a_game_kept_on_the_old_east_edge_wakes_on_the_road_and_walks_on`

#### Scenario: a town known at a glance
- **WHEN** the map of Alcalá is walked **THEN** the college stands to the east, the church and its tower to the west, the station to the north and the gate opens on the road to the ruins; both arcades of the main street are walked from end to end, and every person, sign, find and way out is reached
- **WHEN** the player walks the town **THEN** a stork may come out on any lawn, and nothing anywhere else
- **WHEN** a game saved on any tile of the old lane, town, court, ruins or island loads **THEN** the player stands where they can leave
- *Verifies:* `test_the_town_lies_as_it_does_college_east_tower_west_station_north_gate_to_the_ruins`,
  `test_calle_mayor_is_walked_under_the_arcades_of_both_sides`,
  `test_every_exit_person_find_and_sign_of_alcala_is_reached_with_the_obstacles_open`, `test_every_way_in_and_out_of_alcala_agrees_with_the_one_back`,
  `test_a_game_saved_on_any_tile_of_the_old_alcala_goes_on_where_the_player_can_leave`,
  `test_a_floor_lies_under_whoever_walks_on_it`,
  `test_the_trainers_added_pay_a_tenth_and_speak_both_languages`,
  `test_the_storks_of_the_old_town_are_met_on_its_lawns`

### Requirement: The sixth stamp, in Los Santos de la Humosa

The galleries SHALL come out on the hills south of the river: a route, the village of Villalbilla
with a vet and a shop, the gullies, a route on white gypsum whose short way is cut by a crack that
earth or rock fills and whose long way needs no technique, and Los Santos de la Humosa, a village
with a vet and a shop. In his workshop the leader, the plasterer, fights only whoever has beaten
his two hands, leads five creatures whose strongest stands twenty levels over the first leader's,
and gives the Gypsum Stamp, the sixth box of the pass, together with a rod. North of the village
a path goes down to a hermitage by the river and its bridge, which only the holder of that stamp
crosses. The goal line SHALL send the holder of the fifth stamp, once in the galleries, to Los
Santos and there to its stamp.

These hills SHALL be dry country under broom, not a green wood, and each of their places SHALL be
known by what stands in it: the badlands and the survey pillar of Los Cerros, the plain gable
church and the wash-house of Villalbilla, the round red Peña Bermeja with its two pines and the great gully among high banks of layered clay, the tower church and
the old school of Los Santos, the brick hermitage by the bridge. At the railing of Los Santos the
screen SHALL climb to show the valley, the river and the towns beyond it, never so far that the
player leaves the screen. A trainer on the hills outside the main fights pays a tenth and is
optional.

Water SHALL be fished by facing it and pressing: without the rod it says so; with it, a cast
where the place has something written to fish brings either nothing or a fight with one of its
creatures within its levels, never above the level under the player's strongest; a cast where
nothing is written brings nothing. Nobody worn out casts.

#### Scenario: the second village of Villalbilla
- **WHEN** Villalbilla is left by the west **THEN** the way leads to Los Hueros, which leads nowhere else and asks for no stamp, lies on the same sheet of the map west of the village, and its trainers fight at the hills' levels for a tenth
- **WHEN** a game kept on the old east edge of Villalbilla loads **THEN** it wakes on the same spot, now a road, and the village has a lower street of houses
- *Verifies:* `test_los_hueros_hangs_west_of_villalbilla_and_leads_nowhere_else`,
  `test_villalbilla_has_a_lower_street_and_a_game_kept_on_its_old_edge_walks_on`

#### Scenario: the gullies
- **WHEN** the gullies are walked **THEN** the red hill and the great gully stand in them, their banks are high enough to show every bed of clay, the village is reached with no obstacle cleared, and each of the two pockets waits behind its own
- *Verifies:* `test_each_place_has_its_landmark`, `test_the_gullies_are_walled_in_high_banks_with_their_short_cut_and_their_two_pockets`

#### Scenario: up to the village and down to the river
- **WHEN** the map is looked at **THEN** the way to the workshop runs from the ruins through the galleries, the hills, Villalbilla, the gullies and the village and exists only with the Cloister Stamp, the leader needs his two hands, gives the stamp and the rod and ends his five at the level of a sixth leader, the crack and the dry plot open to the elements written for them, the gullies are drawn as layered faces over a floor of pale ochre whose grain shows, the bridge at the hermitage asks for the Gypsum Stamp, and the place is on the third sheet of the map
- **WHEN** a cast is made **THEN** water with nothing written gives nothing, the river at the hermitage gives nothing or one of its creatures within its levels and under the player's strongest
- **WHEN** the player faces the river from the bridge **THEN** without the rod nothing is fished, with the rod and every creature worn out nothing is cast, and with both a cast is made
- **WHEN** a game takes the fifth stamp and reaches the galleries **THEN** its goal points to Los Santos and there to the stamp
- *Verifies:* `test_los_santos_lies_past_the_galleries_and_its_river_is_fished`,
  `test_water_is_fished_only_with_the_rod_and_by_somebody_on_their_feet`,
  `test_the_goal_follows_the_story`

#### Scenario: the hills are known at a glance
- **WHEN** each of the five maps is drawn **THEN** its landmarks are on it, its banks are faces of furrowed earth that join from tile to tile, and its new trainers are within reach and speak both languages
- **WHEN** the player walks up to the railing of Los Santos **THEN** the screen climbs row by row to the valley, and from the square it does not
- **WHEN** a game saved on any tile of these maps is opened **THEN** the player is on ground they can leave
- *Verifies:* `test_each_place_has_its_landmark`,
  `test_a_face_of_the_badlands_joins_its_neighbours_and_shows_the_ground_at_its_foot`,
  `test_the_trainers_of_the_hills_can_be_met_and_speak_both_languages`,
  `test_the_screen_climbs_to_the_view_only_at_the_railing`,
  `test_the_tints_of_the_dry_country_keep_the_grain_of_the_ground`,
  `test_a_game_saved_on_any_tile_goes_on_where_the_player_can_leave`

### Requirement: The seventh stamp, in Meco

Over the hermitage's bridge the Santos road SHALL run north, under the motorway, to a railway halt
named after Meco and far from it: its two tracks and two platforms are crossed on arrival, and past
them stand a hut, a stall that sells food, a roundabout and warehouses. From the halt a plain sixty
tiles wide runs west to the town, under a second motorway, with ripe wheat to the horizon that nobody
walks into. The drove road itself is only signposted, at the town's west edge. A flock in the Santos
road's gap moves for water or plant, and the way round through the pasture needs no technique; a
sown plot opens to dark or wind, and an old oven on the plain only to the Furnace Blast of a
Hornazo, each with a find behind. The rival waits at the halt with four. Meco SHALL have a vet
and a shop, the church on its square, with its brick tower and its red crossing, grain silos, a wash
house, a pelota wall, a café one goes into, Pan-Era, two padel courts with an ordinary
trainer beside them, the bakery and a house one goes into, Chalet Lillomon. In the bakery the
leader fights only whoever has beaten her two bakers, leads four creatures whose strongest stands
twenty-four levels over the first leader's, and gives the Loaf Stamp, the seventh box of the pass,
together with a folded boat. The goal line SHALL send the holder of the sixth stamp to Meco and
there to its stamp.

In the chalet a baby in a pram, with a Parlotín beside it, SHALL offer a fight that is none: said
yes or no, a few lines go by with the Parlotín shown, no fight screen opens, and nothing of the
game changes: no creature hurt, no experience, no coin, no flag. It can be asked again and again.

With the stamp of Meco the baby's dummy SHALL be missing: the baby cries each time it is spoken to and
offers no fight, whatever was played with it before. The dummy SHALL be found behind the sofa, by
looking at the sofa or by standing behind it (by its back or by its side), once; before the stamp the sofa says nothing. Handed back,
it turns out to be Chupetoso and comes along at level 25 with no fight, to the team or, when the team is
full, to the box; then the baby offers its fight that is none again, with another line first. Two flags
keep it (found, come along) and no save format changes. Once the Way is complete, and until Chupetoso
has come along, the goal SHALL be that errand, shown at Meco.

#### Scenario: the long walk to Meco
- **WHEN** the map is looked at **THEN** the way to the bakery runs from the hermitage through the Santos road, the halt, the plain and the town and exists only with the Gypsum Stamp, the plain is sixty tiles wide and three of its five signs give the same three kilometres to a town that never comes closer, the halt named after the town stands among warehouses, somebody camps half way, the four places are on the fourth sheet of the map and the chalet belongs to the town, the leader needs her two bakers, gives the stamp and the boat and ends her four at the level of a seventh leader, the rival brings four, the street to the next province is shut for the whole story with a guard beside it, the flock, the sparrows and the oven open to what is written for them and to nothing else, and the town has two padel courts, an ordinary trainer by them and a door into the chalet
- **WHEN** a game takes the sixth stamp **THEN** its goal points to Meco and there to the stamp
- *Verifies:* `test_meco_lies_a_long_walk_past_its_own_station`, `test_the_goal_follows_the_story`

In the café nobody serves, sells or fights. The doughnuts on its counter SHALL heal the whole
team once a day, for nothing, without becoming the place the player wakes at; asked again the
same day they say so and heal nobody.

#### Scenario: a doughnut a day
- **WHEN** a hurt team takes the doughnut **THEN** every creature is healed, no coin is paid and the place to wake at stays where it was; a second one the same day heals nobody, and the day after it heals again
- *Verifies:* `test_the_cafe_s_doughnut_heals_once_a_day_and_is_no_place_to_wake`

#### Scenario: the baby's fight
- **WHEN** the baby is asked three times, yes, no and yes **THEN** each time its Parlotín is shown, its lines go by, no fight screen opens, the player walks on and the game kept is the same to the letter
- *Verifies:* `test_the_baby_s_fight_hurts_rewards_and_traps_nobody`

#### Scenario: the dummy that got away
- **WHEN** a game with six stamps looks at the sofa or stands behind it **THEN** nothing is said and the game kept is the same
- **WHEN** a game that had played with the baby holds the stamp of Meco **THEN** the baby cries each time and gives nothing, the sofa gives the dummy up once, the baby's Parlotín translates and Chupetoso joins at level 25 with no fight screen, it is kept, the baby then says another line before its fight that is none, and the sofa holds only fluff
- **WHEN** the dummy is found by standing behind the sofa with a full team **THEN** it is found once and Chupetoso goes to the box
- **WHEN** the Way is complete **THEN** the goal is the errand until Chupetoso has come along, then the Pachanga until its first round is finished, and then that the Way is complete
- *Verifies:* `test_the_dummy_of_the_house_goes_missing_with_the_stamp_of_meco_and_comes_along_once_handed_back`,
  `test_the_dummy_is_found_by_standing_behind_the_sofa_and_goes_to_the_box_of_a_full_team`,
  `test_the_goal_follows_the_story`

### Requirement: The fossil of the museum and its file

In the square of the palace, by the door of the archaeology museum, Ruth SHALL ask for three pieces of a
fossil and its file, and each time say how many are carried and one rumour: about a piece still missing, a different one each
time while more than one is, naming its place and something that stands there, and that the way is shut to
whoever has no lantern yet. Near each piece somebody who already stood there says where they saw it, before their usual
words, only while it is asked for and missing. Each piece lies in sight, drawn as what it is. The
pieces lie in the hills, in the gullies and in the Roman galleries, each where a walker gets with nobody's
help, and what was picked up before she asked counts. The file is at the archive: a house by Alcalá's station that says
itself that the real one is elsewhere. Asked for it, Alberto from the Archive SHALL want an ink stamp on it,
which the window of the town hall gives with nobody behind it; with the stamp he finds the file on his own
desk, hands it over, and a Legajín at level 24 with it. Before Ruth has asked, he and the window say only their
own. With the three pieces and the file Ruth SHALL put the fossil together, one bone is left over, nobody asks,
and it wakes: Tortugón comes along at level 25 with no fight. Each joins the team, or the box when the team is full, once.

Both errands SHALL be optional: they shut no way, leave the goal of the Way as it is, and need no save format. While the
fossil is asked for, a line of its own under that goal says what is missing, and then that it can be taken to Ruth. The pieces
and the file are shown in the bag as carried for somebody, take no place in it, and leave it when handed in.

#### Scenario: from the first word to the last bone
- **WHEN** Ruth asks, the pieces are picked up, the archive sends for the stamp, the window stamps and the file and the pieces are brought **THEN** each step says its own, three pieces without the file are not enough, a Legajín and then a Tortugón join at their levels, the pieces and the file leave the bag, it is kept, and afterwards all three go back to their usual lines and give nothing twice
- **WHEN** the archive or the window is asked before Ruth has asked **THEN** they say their usual and nothing is kept
- **WHEN** the team is full **THEN** both go to the box
- **WHEN** the bag is opened with a piece **THEN** it is shown as carried for somebody
- *Verifies:* `test_the_fossil_wakes_once_its_three_pieces_and_its_file_are_brought`,
  `test_before_the_museum_asks_the_archive_and_the_window_say_only_their_own_and_pieces_may_be_found_first`,
  `test_a_full_team_sends_both_to_the_box`,
  `test_the_pieces_lie_where_a_walker_gets_with_no_test_of_others_and_are_gone_once_picked`,
  `test_the_bag_shows_what_is_carried_for_the_museum_until_it_is_handed_in`

#### Scenario: the clues
- **WHEN** Ruth is spoken to several times **THEN** the rumours of the missing pieces take turns, the one of a piece carried is told no more, with all three carried she asks for the paper, and without the lantern she says the way is shut
- **WHEN** the birdwatcher of the hills, the fossil hunter of the gullies or the scholar of the galleries is spoken to **THEN** each says where the piece near them lies only while it is asked for and missing, and then their usual
- **WHEN** the goal is read **THEN** under the goal of the Way it says what is missing for the fossil, only while it is asked for
- *Verifies:* `test_ruth_tells_a_different_rumour_each_time_and_only_of_the_pieces_still_missing`,
  `test_a_rumour_names_the_place_of_its_piece_and_says_when_the_way_to_it_is_shut`,
  `test_somebody_by_each_piece_says_where_it_is_only_while_it_is_asked_for_and_missing`,
  `test_the_goal_says_what_is_missing_for_the_fossil_under_the_goal_of_the_way`

#### Scenario: the coffee
- **WHEN** the phone's clock is from 11:00 to before 11:30 **THEN** the keeper of the archive is at a café table a few steps from his desk with a cup, attends to nobody and says he is back at half past eleven, something else each time he is pressed, and the note on his desk says the same hours; he is at his desk the rest of the day
- **WHEN** the errand of the file is half done then **THEN** nothing of it is lost: the stamp can be put meanwhile, and it goes on at his desk afterwards; his friendly keeps the same hours
- **WHEN** the hour comes while the player is on his map **THEN** he goes at their next step, never onto the tile they stand on, and spoken to beside his coffee once it is over he says so and goes
- **WHEN** he hands his creature over **THEN** its level is his own grade, 24
- *Verifies:* `test_the_keeper_of_the_archive_has_coffee_from_eleven_to_half_past_by_the_phone_s_clock`,
  `test_he_says_something_else_each_time_he_is_pressed_over_his_coffee`,
  `test_the_errand_of_the_file_waits_through_his_coffee`,
  `test_he_comes_and_goes_with_the_clock_while_the_player_walks_by_and_never_onto_them`,
  `test_his_friendly_keeps_the_same_hours`,
  `test_his_legajin_is_of_his_own_grade`

#### Scenario: with the Lillostela won
- **WHEN** either errand is waiting for its next word **THEN** that word comes before the friendly, and with it done the friendly is asked for and its winner is given no creature again
- *Verifies:* `test_an_errand_going_on_comes_before_the_friendly`,
  `test_with_the_lillostela_won_each_asks_for_a_friendly_and_hands_nothing_over_twice`,
  `test_they_are_two_new_people_and_the_one_of_the_blue_car_is_another`

### Requirement: The eighth stamp, in Rivas

South of Mejorada a jetty SHALL lead onto the Jarama only for the holder of the Loaf Stamp, with
which the boat comes, and say so to anybody else. The river is a map that is sailed: whoever has
the boat goes on its water, drawn in the boat and at a walking pace, and nobody else does; reeds
are never crossed, so the way from the north jetty to the south one is the water, past the convent on
its cliff and under a green railway bridge that hangs over the boat and thins out while it hides the player. Two of
its trainers sit in kayaks on the water and fight from there, nobody rows over them, a third
fishes from an islet and two more stand on the banks; a game saved where one of them is now goes on beside them. A wall of reeds that opens to metal or
plant shuts a backwater with a find, and nothing comes out of open water. No other water of the
game is sailed. Rivas SHALL lie round its lagoon as the real one does: the old town with its church, the
vet and the shop to the north-west, gypsum cliffs with a steam train at their foot to the north, and to
the south the visitors' centre with its tower and the elephant with her calf, then the river. The lagoon is looked at and
fished from its jetty, and in a bird hide the leader fights only whoever has beaten her two
helpers, leads five different creatures whose strongest stands twenty-eight levels over the first
leader's, and gives the Reed Stamp, the eighth box of the pass, together with a pair of shears.
West of the town a road runs between the Manzanares and gypsum cliffs three tiles high whose top is climbed by stairs; a gap in the top is
bridged only by the Silk Snare of a Sedalia, with a find behind. The goal line SHALL send the
holder of the seventh stamp to Rivas and there to its stamp.

Near the lagoon's jetty a shape SHALL show itself once: a heron of mist stands on the water, two
lines are said, it goes, and nothing else of the game changes; it is never seen again. Whatever
shows itself so SHALL be whole on the screen, over the words and with no line of the goal across it,
upright and sideways.

#### Scenario: down the river
- **WHEN** the map is looked at **THEN** the way to the hide runs from Mejorada down the river and through the town and exists only with the Loaf Stamp, the guard before the jetty is gone, the river is crossed by boat with nothing opened and not on foot, each of its trainers has water beside them that the boat reaches, the backwater opens only with its reeds, the lagoon is not sailed, the three places have something to fish and are on the fifth sheet of the map, the leader needs her two helpers, gives the stamp and the shears and fields four different creatures, the cliffs lead only back to the town past a fence with its notice, and the far end of the cliff top is reached only over the gap
- **WHEN** a game takes the seventh stamp **THEN** its goal points to Rivas and there to the stamp
- *Verifies:* `test_rivas_lies_down_the_river_and_only_the_boat_goes_there`, `test_the_goal_follows_the_story`

#### Scenario: Rivas told at a glance
- **WHEN** the lagoon is looked at **THEN** the cliffs and the church are north of its jetty, and the visitors' centre, the elephants, the hide and the iron bridge south of it
- **WHEN** the boat goes under the railway bridge **THEN** the bridge is drawn over it and is seen through, and only its two piers stop the boat
- **WHEN** the cliffs west of the town are looked at **THEN** their face is gypsum from its top to its foot, with its two ends cut
- *Verifies:* `test_the_lagoon_has_its_cliffs_to_the_north_and_the_centre_and_its_elephants_to_the_south`,
  `test_the_railway_bridge_hangs_over_the_boat_and_is_seen_through`,
  `test_the_faces_of_the_cliffs_are_gypsum_from_top_to_foot`,
  `test_rivas_lies_down_the_river_and_only_the_boat_goes_there`

#### Scenario: the town of Rivas is a branch up a lane
- **WHEN** the map is looked at **THEN** a lane between the church and the shop of the lagoon is the only way up to the town's centre, Covibar leads only back to the centre, no way among them asks for a stamp, no train goes there, nobody is up there before the boat, and the road down the river to the cliffs does not pass through the town
- **WHEN** the town is walked **THEN** the shop, the vet and the goal stay by the lagoon, wild creatures live only in the tall grass of its parks at the lagoon's levels, and its trainers fight at those levels
- **WHEN** the map of the Corredor is opened **THEN** the centre is north-west of the lagoon and Covibar north of the centre, on the river's sheet
- **WHEN** a game kept anywhere by the lagoon before the lane was cut is opened **THEN** it wakes by the lagoon, on ground
- *Verifies:* `test_the_town_is_a_branch_reached_only_by_the_lane_from_the_lagoon`, `test_the_road_down_the_river_does_not_pass_through_the_town`,
  `test_the_town_sits_north_west_of_the_lagoon_on_the_river_s_sheet`, `test_wild_creatures_of_the_town_live_only_in_its_parks_at_the_lagoon_s_levels`,
  `test_a_game_kept_anywhere_by_the_lagoon_before_the_lane_wakes_on_ground_by_the_lagoon`, `test_each_stage_reaches_what_it_opens_and_nothing_of_a_later_one`

#### Scenario: a game kept on the older river
- **WHEN** a game kept on any tile of the river, the lagoon's shore or the cliffs of 0.20 or 0.21 is opened **THEN** it goes on in the same map, on ground or water with a way out, with its stamps, flags and coins as they were
- **WHEN** it was kept afloat **THEN** it goes on afloat on the same tile while that is still open water
- *Verifies:* `test_a_game_kept_on_any_tile_of_the_old_river_goes_on_there_also_afloat`,
  `test_a_game_kept_afloat_stays_on_the_water_it_was_on`,
  `test_a_game_that_rested_by_the_old_lagoon_wakes_by_the_new_one`,
  `test_the_goal_is_a_walk_away_from_every_place_of_the_river`

#### Scenario: a shape on every screen
- **WHEN** the heron of Rivas or the eighth hill of Vallecas shows itself, upright or sideways **THEN** all of it is on the screen, off the box of the words, and the goal's line is away until it goes
- *Verifies:* `test_what_shows_itself_once_stands_clear_of_the_words_and_the_goal`

#### Scenario: trainers in their kayaks
- **WHEN** the player rows up to a kayaker and presses the action **THEN** the fight begins there, and the boat does not go onto their tile
- **WHEN** a game kept on the water where a kayaker is now, or on the landings where they stood, is opened **THEN** it goes on one tile beside them, or where it was
- *Verifies:* `test_a_kayaker_fights_from_the_water_and_the_boat_goes_round_them`,
  `test_a_game_kept_where_a_kayak_is_now_goes_on_beside_it`

#### Scenario: the boat and the heron
- **WHEN** the player stands on the river's jetty **THEN** without the boat the water stops them, and with it they go onto it with the boat drawn under them and nothing comes out
- **WHEN** the player comes within three tiles of the shape on the lagoon **THEN** its lines are said once, no creature is hurt, and coming near again shows nothing
- *Verifies:* `test_the_boat_goes_on_the_river_and_a_heron_of_mist_is_seen_once`

### Requirement: The ninth stamp, in Vallecas

The road west of the cliffs SHALL open only for the holder of the Reed Stamp, with which the
shears come, and say so to anybody else; beyond it a thicket of brush closes the way and is cut
by the shears the player holds, not by any creature. Past it lie an unbuilt quarter, the old
village with its vet, shop and station, an avenue, a neighbourhood below it and a hill above,
where the sound technician is one more trainer. On the avenue stands a bar one goes into, and in
it the stamp is kept by two people who fight as one: speaking to either opens the same fight, the
leader's mark hangs over both, one picture shows the two behind their creatures, and their one
team of at most six takes turns between them, each creature called out with a line of whoever
brings it. They fight only whoever has beaten the first of two helpers and either beaten the
second, won a game at the bar's dartboard, or carried one of them the glass the barman hands
over. They give the Neighbourhood Stamp, the ninth box of the pass and the last this version
holds, a wristband and a keepsake that does nothing. The goal line SHALL send the holder of the
eighth stamp to Vallecas, there to its stamp, and with it to the fair by the lake.

The dartboard SHALL offer a game of three darts against either of the two, as often as wanted:
a mark swings through the middle of the board along a line that turns, the action button or a
touch throws a dart where the mark is, a dart is worth more the nearer the middle and nothing
off the board, and the rival's three are drawn from that rival's own hand, one wild and one
steady, worth the same on average. The first game won gives a prize once; a game lost or tied
changes nothing.

Each of the five places SHALL be known at a glance: a crane over a block still in concrete among
empty plots; the church of the old village with its spire, two fountains and a round tree of air; the
motorway's bridge across the end of the avenue; two brick estates with tall arches; and on the hill
seven mounds of grass and a railing with Madrid beyond it, which the screen climbs to show. Each
landmark of that skyline is there once, with nameless roofs between them. The four
past the plots have streets past their edges, and only the avenue has stairs underground. Everybody,
every sign and every find SHALL be reached on foot and hidden by no building. Eleven trainers more
fight only whoever speaks to them, shut no way, are not asked for by the leaders, pay a tenth of the
usual coins and experience and hand one thing over.

#### Scenario: past the brush
- **WHEN** the map is looked at **THEN** the way from Rivas to the bar runs by the cliffs, the unbuilt quarter, the village and the avenue and exists only with the Reed Stamp, the brush is opened by the shears and by no element, the five places are on the sixth sheet of the map, the two of the bar share one stamp, one team and one picture and take turns, and the technician on the hill gives no stamp
- **WHEN** the helpers are counted **THEN** the first is always fought and the second may be replaced by the darts or by the errand
- **WHEN** a game takes the eighth stamp **THEN** its goal points to Vallecas, there to the stamp, and with it to the fair
- *Verifies:* `test_vallecas_lies_past_the_brush_and_two_keep_its_stamp_in_a_bar`, `test_the_goal_follows_the_story`

#### Scenario: Vallecas seen
- **WHEN** each of the five places is looked at **THEN** what it is known by stands there, the hills are seven, and no other place than the avenue has the stairs
- **WHEN** a building of any town has street on both sides **THEN** it stands on street, and with a lawn on either side it keeps its lawn
- **WHEN** the player looks for anybody, any sign or any find of Vallecas **THEN** there is a way to it and no building stands over it
- **WHEN** the player walks past any of the eleven **THEN** no fight begins, and the leaders fight without them beaten
- *Verifies:* `test_each_place_of_vallecas_has_what_it_is_known_by`,
  `test_it_is_city_and_only_the_avenue_has_stairs_underground`,
  `test_the_ways_in_and_out_agree_and_open_onto_ground`,
  `test_the_new_fights_of_vallecas_can_be_walked_past_and_pay_a_share_and_a_thing`,
  `test_a_building_stands_on_the_street_only_with_street_on_both_sides`,
  `test_everybody_everything_and_every_sign_of_vallecas_is_reached_and_seen`

#### Scenario: the brush
- **WHEN** the brush is faced without the shears **THEN** only a hint is said, whoever is in the team, and it stays
- **WHEN** it is faced with them **THEN** it opens and stays open
- *Verifies:* `test_the_brush_is_cut_with_the_shears_and_by_no_creature`

#### Scenario: the bar
- **WHEN** either of the two is spoken to before the helpers are done **THEN** the leader's waiting line is said
- **WHEN** a game of darts is lost or tied **THEN** nothing changes, and the first one won gives its prize and counts for the second helper, once
- **WHEN** the barman is spoken to **THEN** he hands over the glass once, and carrying it to whom it is for counts for the second helper
- **WHEN** the fight is won **THEN** the stamp, the wristband and the keepsake are the player's, each creature was called out by its own, and each of the two has his own words after
- *Verifies:* `test_the_bar_has_darts_and_an_errand_and_either_stands_for_a_helper`

#### Scenario: three darts
- **WHEN** the player faces the board and takes the game **THEN** the board has the screen, the action button throws one dart at a time, and after the third and the rival's total the bar is walked again
- **WHEN** back is pressed before the third dart **THEN** the bar is walked again and no game was played
- **WHEN** a dart's place is scored **THEN** the middle is worth most, each ring out less and off the board nothing, the mark passes through the middle again and again and beyond the edge, and the two rivals' hands are worth the same on average with different spreads
- *Verifies:* `test_three_darts_are_thrown_at_the_board_with_the_action_button`, `test_back_leaves_the_dartboard_without_a_game_played`, `test_a_dart_is_worth_more_nearer_the_middle_and_each_rival_has_a_hand`

### Requirement: Coslada and Vallecas are joined on foot

Between the Humedal of Coslada and the plots of Valdecarros SHALL lie three places: the flooded quarry of Ambroz, the
old village of Vicálvaro and the bare hill of Almodóvar. Both outer ends SHALL open with the Neighbourhood Stamp and,
without it, only a notice is read, so that no game walks to Vallecas before its road does. The guard of the Humedal
says why it is shut and, with nine stamps, that it is open. No part of the road needs the three.

Each SHALL be known without its sign: orange faces striped with white over a blue lagoon, with a hopper and a line of
pylons; a brick church with a square tower, a long barracks before a sandy pitch, a shop, a vet and the train; a
terraced hill climbed from side to side by one path, with a survey pillar on its flat top and, past it, the city, which
the screen climbs to show. Nine trainers there fight only whoever speaks to them, pay a tenth and hand one thing over;
the lagoon can be fished. The village, its halt included, is on the line between Villa de Vallecas and Coslada.

Once the way is open the goal's mark SHALL follow it whenever it is the shorter one, and the goal's words SHALL not
name only another way of going.

#### Scenario: the way on foot
- **WHEN** a game with eight stamps steps on either end **THEN** the notice is read and it is sent back; with nine it passes, both ways, by the lagoons, the village and the hill
- **WHEN** the player leaves any of the three **THEN** the neighbour is entered on open ground and leads back
- **WHEN** a game kept where the guard stood, or on the ground that is road now, is opened **THEN** it goes on in the Humedal on open ground
- *Verifies:* `test_the_way_on_foot_from_coslada_to_vallecas_opens_with_the_ninth_stamp`,
  `test_the_ways_in_and_out_land_on_open_ground_and_lead_back`,
  `test_the_guard_of_the_wetland_lets_nine_stamps_through`

#### Scenario: the map of the Corredor and the goal
- **WHEN** a game from before places were kept has nine stamps and stands in Vallecas **THEN** its map shows the way by San Fernando, Mejorada and Rivas and none of the three
- **WHEN** a game has nine stamps **THEN** from every place each of its goals is marked by a way that is open, and the champion's invitation says it can be reached by train or on foot
- *Verifies:* `test_a_game_from_before_places_were_kept_is_not_given_the_way_it_never_walked`,
  `test_every_goal_after_the_ninth_stamp_is_pointed_at_from_everywhere_by_an_open_way`,
  `test_the_invitation_of_the_champion_says_both_ways_to_go`

#### Scenario: the three places seen
- **WHEN** each is looked at **THEN** what it is known by stands there, and everybody, every sign and every find is reached and hidden by no building
- **WHEN** the hill is climbed **THEN** it is by its path and by nowhere else
- **WHEN** the player walks past any of the nine **THEN** no fight begins, and the leaders fight without them beaten
- *Verifies:* `test_each_place_on_the_way_to_vallecas_has_what_it_is_known_by`, `test_everybody_everything_and_every_sign_on_the_way_to_vallecas_is_reached_and_seen`,
  `test_the_top_of_the_hill_is_climbed_by_its_path`, `test_nobody_is_ever_shut_in`,
  `test_the_new_fights_on_the_way_to_vallecas_can_be_walked_past_and_pay_a_share_and_a_thing`,
  `test_everything_said_there_is_written_in_both_languages`

### Requirement: Trainers of a leader's grade

A sixth trainer of this grade, Arturo, SHALL wait inside Chalet Lillomon in Meco, with a first
creature none of the five has, and behave as they do in everything below.

A seventh, Adela, SHALL stand in Coslada, alone on the paving by the pond of the Puerto, on a
tile that shuts no way and that nothing hides. Her strongest is her own rabbit (Patty), of a line
nobody else carries and that lives nowhere, and she behaves as the others do in everything
below. Whatever counts or lists these trainers (the pass, the comeback, the row of the board) SHALL
read who they are from the maps, so that a game saved before she came finds one more to meet and
keeps every pin, polished pin and diploma it had.

Five special trainers SHALL wait in the first towns, three in Coslada (Gabriel on the green
before the station, Bruno in the square of the Casco, Emma on the coloured floor of Valleaguado) and two
in San Fernando (Rubén in the square of the Real Sitio, Amaya beside the library's door north of it), one to a place. None gives a stamp or shuts a way. Each SHALL
bring four creatures whose strongest is a first creature nobody else of the five has, with the
techniques planned for them, and fight as a leader does: changing creature, eating, working on the
figures, to a leader's music, in the street. Their strongest SHALL stand at the level of the
leader of the moment (`GRADE_OVER` over it, none today), growing with the stamps the player
holds, and one less on easy. The two of the Real Sitio SHALL leave the first of their four at
home while the player holds no stamp.

Before the question each SHALL warn that the fight is a leader's and that losing costs nothing.
Said no, nothing happens. Lost, the game stays where it stood with its team healed, no coin and
no place lost, and the trainer can be asked again. Won, the trainer gives coins and a thing (Amaya a creature in its place), has
other lines, asks for rematches as any trainer does with a line of their own, a lost one costing nothing either, and the pass counts
the gang's pins by name. All of this holds until the Lillostela is won; what they bring and give after it
is in "The special trainers come back after the Lillostela".

#### Scenario: who they are
- **WHEN** the maps are looked at **THEN** the five stand in those towns and the sixth in the chalet, give no stamp, each with four creatures and a different first creature as the last, at the level of the leader of the moment with none, one and three stamps, the two of the Real Sitio with three creatures while the player has no stamp, and the creatures with a plan fight with it
- **WHEN** a creature has not learnt what was planned for it **THEN** it fights with its usual techniques
- *Verifies:* `test_the_special_trainers_fight_at_a_leader_s_grade`

#### Scenario: the fourth of Coslada
- **WHEN** the map of the Puerto is looked at **THEN** she stands on the paved corner south-east of the pond, on nobody else's tile, the only one of them there, with nothing over her or in front of her, every tile that could be walked still walked to, and as small as the smallest of them on the map and in a fight
- **WHEN** her team is read **THEN** its last is her rabbit, hers alone, with a plan it knows at that level, and it follows the stamps as the others' do; the queen it grows into closes the six she comes back with and rides for her at the Jousts
- **WHEN** the station quarter and the streets north of the Real Sitio are looked at **THEN** Gabriel stands on the green before the station and Amaya beside the library's door and not before it, each the only one of them on the map, walked round, with everybody and every sign still reached; neither is left where they stood, and each keeps their id, team and prize, so a game that had beaten them keeps its pin
- *Verifies:* `test_the_fourth_child_stands_on_the_paving_by_the_pond_in_nobody_s_way`, `test_the_children_are_spread_one_to_a_place_and_each_is_walked_up_to`,
  `test_the_special_trainers_fight_at_a_leader_s_grade`,
  `test_the_two_children_stand_on_the_same_floor_as_everybody_and_shorter`,
  `test_she_fights_with_her_rabbit_from_the_port_to_the_jousts`

#### Scenario: a fight that can wait
- **WHEN** a game kept by 0.15 speaks to one of them **THEN** the warning comes before the question, and saying no leaves everything as it was
- **WHEN** the fight is lost **THEN** the game stays where it stood, its team healed and its coins untouched, the trainer not beaten, and that is saved
- **WHEN** the fight is won **THEN** the trainer is beaten, coins are paid and the pass names the pin
- *Verifies:* `test_a_trainer_of_a_leader_s_grade_warns_first_and_a_loss_costs_nothing`

#### Scenario: a rematch with one of the five
- **WHEN** the day's rematch with one of them is lost **THEN** the game stays where it stood with its team healed, nothing is taken and she still asks that day
- *Verifies:* `test_a_rematch_lost_to_a_trainer_of_a_leader_s_grade_costs_nothing_either`

#### Scenario: Amaya's gift box
- **WHEN** Amaya is beaten for the first time **THEN** she hands over a Regalín at level 10, to the team or to the box when it is full, once in a game, and it is saved
- **WHEN** a game that had beaten her before she had one talks to her **THEN** she hands it over then, with no fight, before any rematch of the day
- *Verifies:* `test_amaya_hands_over_the_gift_box_once_and_a_game_that_had_beaten_her_gets_it_at_the_next_talk`


### Requirement: A room with no air

A map MAY be a closed room: no creature comes out in it, walking in it SHALL give no breath
back, and what the player opened in it SHALL go back to its place when the room is left by the
way in, until the player has once reached its far side; from then on what is opened stays
open. A closed room SHALL always be left by the way in with nothing opened, and its far side
SHALL lead back into it. The first time down, one line SHALL say that no breath comes back
there; when things go back, one line SHALL say so.

The crypt of the cathedral is such a room: two drums that any plain technique pushes aside stand
between the stairs and the workshop, and a heap of scrap and a dark doorway shut a vault with
food and canteens in it.

#### Scenario: nothing comes back, and nothing traps
- **WHEN** the player walks in the crypt **THEN** no creature gets breath back, and outside it does again
- **WHEN** the crypt is left by the stairs with a drum moved **THEN** the drum is back, a line says so, and it is drawn in its place on the next visit
- **WHEN** the workshop has been reached once **THEN** what is opened in the crypt stays open, and that is in the saved game
- **WHEN** nothing has been opened **THEN** the way in is still the way out, and the workshop leads back into the crypt
- *Verifies:* `test_a_closed_room_is_never_a_trap`, `test_the_crypt_puts_its_drums_back_until_it_is_crossed`

### Requirement: A minimap and a map of the Corredor

While the player walks, a corner of the screen SHALL show the place they are in, small: its
ground, woods, water and buildings in their colours, every way out, the player as a dot, and the
goal as a gold diamond that pulses: on the tile to reach when the goal is in this place, else on
the ways out that lead toward it. It SHALL fit any place whole in the same corner, upright and
sideways, hide while somebody speaks, a fight or a screen is up, and take no step from the pad. A
tap on it, or "Map" on the pass, SHALL open the map of the Corredor: every place under the sky as
a box on a sheet, joined to its neighbours, with the player's place ringed and the goal's in
gold; a place the game has not been to is a blank box with no name. A game keeps the places it
has been to; one saved before they were kept SHALL show every place on the way from the farm to
where it stands, by the road there was then and never by a way that opened late. Every place SHALL have a spot of its own on its sheet and a short name in both
languages. The Corredor SHALL be drawn on more than one sheet, each with a name: the one opened is
the player's, a way that runs on to another sheet ends in an arrow on the side of the place it leaves by, and another sheet
is offered once the game has been to a place on it or is sent to one.

#### Scenario: the corner
- **WHEN** a saved game is continued **THEN** the minimap shows the place and the player, and the place is kept as seen
- **WHEN** somebody speaks **THEN** the minimap is not on screen
- **WHEN** any place is shown **THEN** it fits the corner whole and each of its ways out is marked
- *Verifies:* `test_the_minimap_follows_the_player_and_opens_the_map_of_the_corredor`,
  `test_the_minimap_draws_every_place_whole_in_its_corner`

#### Scenario: toward the goal
- **WHEN** a new game stands at home **THEN** the mark is on the door, and at the farm on Aunt Tere
- **WHEN** the goal is two places away **THEN** the marks are on the ways out that lead there
- **WHEN** a way that waits for a fight has been opened by winning it **THEN** the mark goes through it: from the wheel to the cable car, and from room to room of the Last Stage, to who waits in each and then onward
- *Verifies:* `test_the_atlas_points_at_the_goal_from_anywhere`, `test_the_mark_leads_from_the_wheel_to_the_last_room`

#### Scenario: the sheet
- **WHEN** the minimap is tapped **THEN** the map of the Corredor opens with the player's place, and back closes it
- **WHEN** it is opened from the pass **THEN** back returns to the pass
- **WHEN** a game from before places were kept is shown **THEN** every place on its way is drawn, and a house off the way is not
- **WHEN** the sheet is laid out **THEN** every place has its own spot on its sheet, a short name, and joins only its neighbours there; every sheet has a name in both languages
- **WHEN** a game that has been to Alcalá opens the map in Coslada **THEN** it shows the first sheet and offers the second, and choosing it draws the places of Alcalá
- *Verifies:* `test_the_minimap_follows_the_player_and_opens_the_map_of_the_corredor`,
  `test_the_atlas_shows_only_the_places_a_game_has_been_to`,
  `test_every_place_has_a_spot_on_the_atlas_and_a_short_name`,
  `test_a_way_to_another_sheet_leaves_a_place_on_the_side_it_really_does`,
  `test_the_map_of_the_corredor_turns_its_sheets`

### Requirement: A place says its name
On entering a place, house and room included, a card with its name SHALL slide in at the top of the
screen: the name large; under it, small, the town it is in when the name does not say it; and, in a
place with grass, how many of the lillomon that live there have been met and how many there are, by
day, by night and the rare one, naming none. A map gives its town as `town`; a building without one
takes that of the place it stands in, and a map with neither says its name alone.

The card SHALL wait for the change of place, a talk, a fight or a sheet to end, stay about two and a
half seconds without stopping the player or taking a touch, and go at once when any of those comes
up, without coming back. It SHALL never lie over the player, the small map, the pad, the buttons or a
cutout: it goes beside or under what is in the way, and leaves when the player walks under it. The
goal's line steps aside while it is up. A place left less than fifteen seconds before SHALL not say
its name again: coming back out of a house, or waking where the fight was lost.

#### Scenario: the card with the name
- **WHEN** any place is entered, upright or sideways, on long, short, 4:3 and near-square screens, in either language **THEN** the card is whole on the screen with no word cut, off the player, the small map, the pad and the buttons
- **WHEN** the wetland is entered with two of its five met **THEN** the card says its name, Coslada, and 2 of 5
- **WHEN** a talk or a fight starts **THEN** the card is gone in that frame; one that was up when the place was entered is let finish first
- **WHEN** the player comes straight back out of a house **THEN** the street does not say its name again
- *Verifies:* `test_the_card_fits_and_covers_nothing_wherever_a_place_is_entered`,
  `test_every_place_says_its_name_and_the_town_only_when_the_name_does_not`,
  `test_the_card_stays_a_moment_while_the_player_walks_and_goes`,
  `test_the_card_waits_for_the_change_of_place_and_goes_at_once_with_a_talk_or_a_fight`,
  `test_coming_back_out_or_waking_where_the_fight_was_lost_does_not_repeat_the_name`,
  `test_the_card_gives_way_to_the_player_who_walks_under_it`, `test_the_card_keeps_off_the_notch`,
  `test_a_place_says_how_many_of_its_lillomon_have_been_met`

### Requirement: The goal's line keeps off a room
The goal's line SHALL be at the top of the screen. A room does not fill a screen on its side: where
the room reaches up under the line, the line SHALL be written in the band beside the room, or under
the room when that band is too thin; where neither has height for it above the controls, it stays at
the top.

#### Scenario: the goal in a room with the phone on its side
- **WHEN** home is entered with two lines of goal, sideways, upright or near-square **THEN** every line is whole, off the small map and the controls
- *Verifies:* `test_the_goal_s_two_lines_are_whole_at_home_on_near_square_screens`,
  `test_the_goal_is_written_beside_or_under_a_room_that_reaches_the_top_of_the_screen`

### Requirement: The world is drawn on whole pixels
The world has one tile size, which every view reads. Its zoom is chosen for the screen so that one
pixel of the art is a whole number of screen pixels, upright and sideways, and the map is laid on
whole screen pixels. A walking sheet gives its own frame size: four frames across and a row for
each way faced, so people of any height stand by their drawn feet and a mark rests on their head.

#### Scenario: a whole number of screen pixels to an art pixel
- **WHEN** the game is shown on a phone 720, 1080, 1220, 1260 or 1440 across, a tablet or a handheld sideways **THEN** an art pixel covers a whole number of screen pixels and a tile stays near its size
- **WHEN** there is no window yet **THEN** the zoom is the one of the 720 base
- *Verifies:* `test_an_art_pixel_is_a_whole_number_of_screen_pixels_on_every_screen`

#### Scenario: people of any frame size
- **WHEN** a walking sheet is 64x128 or 128x192 **THEN** its frame is a quarter of each side
- **WHEN** somebody is put on the map **THEN** their drawn feet are just above the foot of their tile, and a mark over them rests on their drawn head
- *Verifies:* `test_a_walking_sheet_gives_its_own_frame_size`,
  `test_somebody_stands_by_their_feet_and_a_mark_sits_on_their_head_whatever_the_frame`

#### Scenario: walking on
- **WHEN** a direction is held across several tiles **THEN** the player moves the same distance every frame, with no stop on the tiles between
- *Verifies:* `test_a_held_direction_walks_on_at_one_pace_with_no_stop_between_tiles`

### Requirement: Panels that read at their own size

A panel whose contents are taller than the screen SHALL scroll, with its last row kept under the
list, and never be made smaller to fit its height. The team screen SHALL say the game saves
itself and have its way back across the whole width. A creature's page SHALL show its breath as
it stands out of its top, and mark the one that goes first without a button that does nothing.
The goal line SHALL stand on a dark backing of its own, and a place's name on a card.

#### Scenario: nine techniques
- **WHEN** a creature with nine techniques opens the page that picks them on a screen too short for them **THEN** the list scrolls at its own size, every row as tall as the next, and "Done" stays on screen
- *Verifies:* `test_a_panel_too_tall_for_the_screen_scrolls_at_its_own_size`

#### Scenario: a near-square screen
- **WHEN** the hero, difficulty, first lillomon, team or box screen opens on a handheld's near-square screen, 827 by 720 **THEN** it is whole, at its own size, with nothing to scroll
- *Verifies:* `test_a_sheet_keeps_its_full_size_on_a_near_square_screen`

#### Scenario: what a new player looks for
- **WHEN** the team screen is open **THEN** it says the game saves itself and the way back runs its whole width
- **WHEN** a creature's page is open **THEN** its breath is among its figures and no button is dead
- **WHEN** the box is open **THEN** its page arrows are a whole finger across
- *Verifies:* `test_the_team_and_creature_pages_say_what_a_new_player_looks_for`

### Requirement: Nobody walks out of sight

A tree's crown is drawn over the tile above it. Inside a map, no tile that can be walked SHALL
lie right above a tree; along the wood that rims a map a walker may pass half behind it.

#### Scenario: no path under a crown
- **WHEN** any map is read **THEN** no walkable tile lies above a tree that is not in the two outer columns
- **WHEN** the south path of Valleaguado is walked **THEN** every tile of it is in full view, with hedges under it
- *Verifies:* `test_nobody_walks_out_of_sight_behind_a_tree_inside_a_map`

#### Scenario: nothing before a door
- **WHEN** any map is read **THEN** the tile before every door of every building, both of a pair of terraced houses included, can be walked, and nothing to be picked up or cleared lies on it
- *Verifies:* `test_nothing_stands_before_a_door`

### Requirement: Things to find

Maps SHALL hold things lying on open ground, in sight and off the ways in and out. The action
button facing one SHALL put it in the bag and say what it is; each is found once in a game and the
save keeps that.

#### Scenario: picking something up
- **WHEN** the player takes a thing found on the ground **THEN** the bag holds one more of it and the ground is clear
- **WHEN** the map is entered again, or the game opened again **THEN** it is not there
- *Verifies:* `test_a_thing_found_goes_in_the_bag_once_and_is_gone_for_good`,
  `test_things_to_find_lie_in_sight_on_open_ground_one_flag_each`

### Requirement: A technique opens the way

A map MAY hold an obstacle that a technique opens. In La Cañada a dry bramble shuts the corner
in the north-east, with two bags of popcorn and a canteen behind it. The action button facing
an obstacle SHALL list only who can open it: one row for each creature of the party still
standing that has learnt a technique of fire or metal, chosen for its fights or not, with the
creature's small sprite and the cheapest such technique it knows under its name at the creature's
own strength, and nothing else: no cost and no breath; never the whole list of techniques. Every
row can be pressed. Choosing a row whose creature is short of the breath the technique costs at
the strength the obstacle asks SHALL say in one line that it is out of breath and how breath comes
back (walking, a bench, a canteen), and the obstacle stays. Any other row SHALL take that breath
from the creature and open the
obstacle for good, kept in the saved game. With no such technique in the party the button SHALL
say one line naming the elements that would do, or that the party lacks the strength, and open
nothing.

The warden of La Cañada, named as such, SHALL point at the bramble and say what clears it, and La Cañada has a
bench.

Breath spent on the map stays spent. Each creature standing SHALL get one of breath back every
four steps, never over its top, and all of it on a bench, at the vet's, from a canteen and at the
end of a fight, as before.

#### Scenario: only what can open it
- **WHEN** the player faces the bramble with a Cangrillo that knows a metal hit, a Chispín, a Chivasco out of breath and a creature that is down **THEN** the menu has Cangrillo's row and Chivasco's, each its sprite and its technique and no more, and the way out, one under another
- **WHEN** a Hornazo that knows several fire techniques is in the party **THEN** it has one row, with the cheapest, and choosing it costs that technique's breath
- **WHEN** the way out is chosen **THEN** nothing is spent and the bramble stays
- *Verifies:* `test_the_bramble_lists_only_what_can_open_it`

#### Scenario: nobody can
- **WHEN** nobody in the party has learnt a technique of fire or metal **THEN** one line says what would burn or cut it, no menu opens and the bramble stays
- **WHEN** an obstacle asks a strength the party's fire creature has not reached **THEN** it is not listed
- *Verifies:* `test_nobody_able_gets_a_hint_and_the_bramble_stays`

#### Scenario: opened for good
- **WHEN** the row of a Chivasco out of breath is chosen **THEN** one line says it is out of breath and how breath comes back, nothing is spent and the bramble stays
- **WHEN** Cangrillo's row is chosen **THEN** it pays the breath, the bramble is gone and both are in the saved game
- **WHEN** the map is entered again **THEN** the bramble is not there, and what lay behind it can be taken: two bags of popcorn and a canteen
- *Verifies:* `test_opening_the_bramble_costs_breath_and_is_kept`

#### Scenario: breath comes back
- **WHEN** the player walks four steps **THEN** each creature standing has one more of breath, never over its top, and one that is down has none
- **WHEN** the party sits on a bench, is healed, drinks from a canteen or ends a fight **THEN** its breath is full
- *Verifies:* `test_breath_spent_on_the_map_comes_back_walking_and_on_a_bench`

#### Scenario: no starter is left out
- **WHEN** a game is played with any starter **THEN** by La Cañada its party can open the bramble: Cangrillo and Lagarroca with a technique of their own from level 7, Chispín with the Chivasco that lives in that grass
- **WHEN** the map is looked at **THEN** the bramble is the only way to what lies behind it, nothing else to find lies beside it, the map has a bench and the warden's lines name the bramble and fire
- *Verifies:* `test_every_starter_can_open_the_bramble_with_what_the_road_gives`

### Requirement: Out of the way, and quiet when asked

The pad and the Team button SHALL not be drawn while a line of dialogue or a question is on
screen, and come back with the world; the Team button is a full finger tall. The pad SHALL be
big enough to steer without looking at it. The team screen
SHALL have a switch for the effects and another for the music beside the text speed: off, it is not
heard, and the choice is kept for the next time the game is opened.

#### Scenario: nothing over the words
- **WHEN** a line is said or a trainer asks **THEN** the pad is hidden, and it is back when the words go
- *Verifies:* `test_the_pad_gives_way_to_a_line_and_comes_back`

#### Scenario: a big pad
- **WHEN** the world is shown upright, sideways or on a near-square screen **THEN** the pad takes at least two fifths of the short side, whole on screen, clear of the hero in the middle and of the run switch
- *Verifies:* `test_the_pad_is_big_and_clear_of_the_hero_and_the_buttons`

#### Scenario: sound off
- **WHEN** either switch of the team screen is pressed **THEN** its sound is off and the other's goes on, the button says so and the setting is stored; pressed again, it is back
- **WHEN** the Team button is tapped twice **THEN** the second tap does not reach a sound switch that opens under it
- *Verifies:* `test_effects_and_music_are_switched_apart_from_the_team_screen_and_kept`,
  `test_the_sound_switch_takes_no_press_meant_for_the_team_button`

### Requirement: The closing screen of the Way

Ending the Way under the clock SHALL open a closing screen, which waits for the player: that the
Way is complete, how the game went (build, difficulty, team, seen, owned and caught) and a button
that shares that with three questions to answer, through the share sheet, or the clipboard where
there is none. No leader SHALL open it: beaten, each says where the road goes on. Each stamp of
the version has its mark for the pass and its name. The message carries nothing about the person.

#### Scenario: the closing screen
- **WHEN** the first leader is beaten **THEN** no screen opens, the goal points down the river, and spoken to again she says where the next stamp is and does not fight
- **WHEN** the last leader is beaten, in her or his own hall **THEN** no screen opens, and spoken to again there is a line and no fight
- **WHEN** Luisín is beaten under the clock **THEN** the closing screen is up and the world waits until "Keep playing"
- **WHEN** the message is built **THEN** it has the build, the difficulty, the team and the three questions, in the game's language
- *Verifies:* `test_the_leader_wants_her_apprentices_beaten_and_then_gives_the_stamp`,
  `test_no_leader_closes_the_story_and_every_stamp_has_its_mark`,
  `test_the_way_ends_under_the_clock_with_the_lillostela`,
  `test_the_feedback_message_says_how_the_game_went_and_asks_three_questions`

### Requirement: A rematch a day

With a stamp held, one beaten trainer a day SHALL ask for another fight: they carry the mark, the goal line
names them and their place under the road ahead, and they ask as every trainer does. Ordinary trainers take
turns, never a leader, the rival or the champion: nobody asks two days running while another has been
beaten, and whoever it is stays the whole day. They bring their own
creatures, every one raised by the same levels so that the strongest stands one under the player's best, grown
into what it would be by then, and never under their first levels (a special trainer who has come back
after the Lillostela brings the six of the comeback). A win SHALL pay 20 coins whatever the
levels, no item, and spend the day, all in the save that closes the fight; a no or a loss spends nothing.

A phone's clock put back SHALL give no other rematch that day (moving it back and forth again can, for its 20
coins). One that was far ahead when a
rematch was won SHALL not shut them out once it is put right: they come back the day after. The flag is
additive: a game saved before it has had none yet.

#### Scenario: once a day
- **WHEN** a trainer beaten before asks and loses again **THEN** 20 coins are paid, their mark and the line go, and they only talk until the day turns, with the game open or not
- **WHEN** no stamp is held **THEN** nobody asks
- **WHEN** the rematch is declined or lost **THEN** they are still waiting that day
- **WHEN** the game is put away at any moment of it **THEN** the saved game has the win, the coins and the experience, or none of them
- *Verifies:* `test_a_beaten_trainer_asks_for_a_rematch_once_a_day`,
  `test_a_lost_or_declined_rematch_leaves_them_waiting`,
  `test_a_rematch_is_won_paid_and_spent_in_one_save_however_it_is_cut`

#### Scenario: who, with what, and when
- **WHEN** somebody else is beaten that day, or the game is opened again **THEN** today's trainer is the same
- **WHEN** a month passes with one, two, nine or twelve beaten **THEN** each has as many days as the rest, and with more than one nobody has two running
- **WHEN** the player's best is at level 12 **THEN** the strongest of the team is at 11, and never under what it was
- **WHEN** the clock goes back, or far ahead and back **THEN** there is no other that day, and the next day there is one
- **WHEN** the flag is missing or is not what it should be **THEN** it reads as none yet
- *Verifies:* `test_the_beaten_trainers_take_turns_and_today_s_is_the_same_all_day`,
  `test_nobody_asks_two_days_running_while_there_is_another`,
  `test_a_rematch_team_stands_a_level_under_the_player_s_best_and_never_under_its_first`,
  `test_a_rematch_a_day_whatever_the_clock_does`, `test_a_flag_that_is_not_one_reads_as_no_rematch_yet`

### Requirement: Money, shops and the vet

A beaten trainer SHALL pay by the level of their strongest creature, and so does the rival each
time he is beaten. Food gives back health up to a fixed amount, the same for a leader's creature
as for the player's, and its card says how much: a bocata half the creature's health and never
over 30, a wedge of tortilla up to 75. San Fernando's shop sells the wedge, which also
clears what ails a creature, for more than two bocatas. A shop sells at its price and
refuses without enough coins. The vet heals at once for a fee, takes what the player has when it is
less, and is where the player wakes after a lost fight.

#### Scenario: coins
- **WHEN** the player buys with too few coins **THEN** nothing is sold
- **WHEN** the vet heals **THEN** the team is whole and the fee is paid
- **WHEN** the rival is beaten at the station **THEN** he pays by the level of his strongest
- **WHEN** a wedge of tortilla is given to a hurt, ailing creature **THEN** it is healed and well, and a fallen one is not raised
- **WHEN** a bocata or a wedge is given to a creature at level 12 or at level 50 **THEN** it gets the same health back, never over its top
- **WHEN** a bocata is given to a creature with less than 60 health in all **THEN** it gets half its health back
- *Verifies:* `test_a_shop_sells_at_its_price_and_refuses_without_enough_coins`,
  `test_a_shopkeeper_opens_the_counter_and_buying_is_saved`,
  `test_the_vet_heals_at_once_and_is_where_the_player_wakes`,
  `test_waking_at_home_the_first_time_the_mother_tells_the_way_back`, `test_a_trainer_fights_once_and_gives_something`,
  `test_after_three_captures_the_rival_waits_at_the_station_and_beating_him_opens_the_road`,
  `test_a_wedge_of_tortilla_heals_more_than_a_bocata_clears_what_ails_and_is_sold_in_san_fernando`,
  `test_food_heals_a_fixed_amount_whatever_the_size_of_the_creature`

### Requirement: The Last Stage, at the Casa de los Sellos

Past the watchman the cable car by the big wheel SHALL go down to a square fenced off for works,
with a medic and a stall, where an invented office building, the Casa de los Sellos, opens to
whoever holds the ninth stamp. Inside are six fights in a row, each in its own room and each
fought with the team as written: the rival in the waiting room, the heads of three invented
offices, Don Segismundo, the Director of the Casa, and, under the clock, Luisín, the only one called champion. The nine who
keep the stamps are called guardasellos (Stampkeepers) wherever a text names them; no text speaks of a president. Each room's far door SHALL stay
shut until its fighter is beaten. There is no vet inside, but once each of the first five is
beaten the team is healed, without moving where the player rests. Losing any of the six SHALL wake the player
before the medic of the square with the six fights to do again, and nobody else's fight undone;
each of the six pays its prize the first time only.
None of the six asks for a daily rematch.

The strongest creature of each of the six SHALL stand above that of the one before, and Luisín's
above everybody's on the road. Don Segismundo and Luisín wear a crown over their fight mark.

Beating Luisín there SHALL end the Way: the clock room shakes and the tune stops, the player is
taken down to the square, where neighbours met along the Way stand gathered and the six Old
Ones cross one after another, each in its own picture and far larger than anybody there, the
rest is told there, the Lillostela is shown over the whole screen with the
nine stamps on it and goes on the pass apart from the nine boxes with how long the game had been
played, his scarf is worn by whoever had none, and the closing screen is shown, there and nowhere
earlier. The goal line SHALL send the winner over the watchman to the square, then to the Casa,
and afterwards to Luisín's home (see "The Old Ones"). Some people speak differently afterwards.

#### Scenario: the way up
- **WHEN** the maps are looked at **THEN** the cable car waits for the watchman, the Casa for the ninth stamp, the six are met in order with each door waiting for its fighter, no team shows a picture twice, each one's strongest stands above the one before and Luisín's above the whole road, the last two wear a crown, the team is healed after each of the first five, and none of them is among the daily rematches
- *Verifies:* `test_the_last_stage_is_six_fights_in_order_behind_the_ninth_stamp`

#### Scenario: a fall
- **WHEN** the player loses to the third of the six **THEN** the player wakes before the medic of the square, the six wait again, the watchman stays beaten, and it is saved so
- *Verifies:* `test_losing_in_the_last_stage_starts_it_again_from_the_square`

#### Scenario: what they are called
- **WHEN** any text or store listing is read **THEN** none says leader or president, the first scene names the Stampkeepers once, Don Segismundo calls himself an A1 and leaves for tomatoes when beaten, and once the ending is told he is met in the square
- *Verifies:* `test_the_nine_are_stampkeepers_and_the_casa_has_no_president`

#### Scenario: healed between fights
- **WHEN** Don Segismundo is beaten **THEN** the team is as good as new, his door opens, the rest point has not moved and the Way is not over
- **WHEN** one of the six is beaten again after a loss **THEN** no prize is paid a second time
- *Verifies:* `test_each_of_the_six_has_the_team_healed_and_opens_a_door`

#### Scenario: under the clock
- **WHEN** Luisín is beaten under the clock **THEN** the ending is told down in the square with the neighbours gathered, the Lillostela is shown over the whole screen with its nine stamps, is won and shown on the pass with the time played, the scarf is worn, the closing screen waits, the goal says the Way is complete and people have heard
- *Verifies:* `test_the_way_ends_under_the_clock_with_the_lillostela`, `test_the_goal_follows_the_story`

### Requirement: The journey is a pilgrimage

What a player reads SHALL call the journey the Way of Stamps ("el Camino de los Sellos"), its
end the Last Stage ("la Última Etapa") and what is won there the Lillostela, a certificate; no
text, store listing or release note in either language speaks of a league. Aunt Tere says it
once at the start: nine stamps, then the Last Stage. Ids and saved flags of published versions
keep their names, so that older games load.

#### Scenario: no league
- **WHEN** every text of both languages, the store listings and the release notes are read **THEN** none holds the word league
- *Verifies:* `test_nothing_a_player_reads_speaks_of_a_league`

### Requirement: The fair by the lake, at night

With the Neighbourhood Stamp, with which the wristband comes, the stairs of the metro on the
avenue of Vallecas SHALL lead to a lake with a vet and a shop, and say why to anybody else; the
same stairs lead back. West of the lake lies an invented fair shut for the night: its avenue, a
witch train that is dark and walked round its walls, a roller coaster climbed on foot up three
tiers, and the square of the big wheel. The lake, the avenue, the coaster and the wheel SHALL be
lit and lived in as by night at any hour of the clock. On the wheel's square a night watchman,
a boss who is no leader and gives no stamp, fights with six different creatures at written
levels; he asks for no rematch. The staff gate between the avenue and the wheel SHALL stay shut
both ways until he is beaten. A generator opened by lightning or fire shortens the witch train,
opens a siding on the coaster and a yard of prizes on the avenue, where a shut booth opens only
to one last form's own technique. The avenue SHALL be told at a glance by its painted gate, which
is walked through, its bumper cars, its duck pond and its strength tester under strings of
lanterns, with coloured light over the rides after dark and the wheel and the coaster showing over
the trees to the north; none of them asks for money or bets. The goal line SHALL send the holder of nine stamps to the fair
and, past the watchman, to the cable car.

#### Scenario: the way through the rides
- **WHEN** the map is looked at **THEN** the wheel is reached from the avenue of Vallecas by the lake, the fair, the witch train and the coaster and only with the ninth stamp, the four places under the sky are night at noon and on the seventh sheet of the map, the dark ride asks for the lantern, the watchman has six different creatures and no stamp and is not among the daily rematches, the staff gate opens only once he is beaten, and the yard, the booth and the siding lie behind their obstacles
- *Verifies:* `test_the_fair_by_the_lake_is_night_at_any_hour_and_its_watchman_keeps_the_gates`

#### Scenario: the avenue at a glance
- **WHEN** the avenue is entered **THEN** its gate is passed under its arch, its rides are there to be read about, and each of its coloured lights shines inside or just past the map
- *Verifies:* `test_the_avenue_of_the_fair_has_its_gate_its_rides_and_their_lights`

#### Scenario: the watchman
- **WHEN** the staff gate is stepped on before he is beaten **THEN** a notice is said and the player is sent back
- **WHEN** he is beaten **THEN** no stamp is given, the goal points to the cable car and the gate leads to the avenue
- *Verifies:* `test_the_watchman_of_the_fair_is_fought_before_the_wheel_and_opens_the_staff_gate`, `test_the_goal_follows_the_story`

### Requirement: The lake and the Puerta del Sol, told at a glance

The lake SHALL show its jet, its boats by the boathouse and its pines, with the halt of the service train
south of the water; what lies in its reeds is reached only by boat. The Puerta del Sol SHALL be a paved
square closed on every side by its houses, with no grass or trees in sight: the red and white building with
the clock tower at the top, stopped at five to twelve and at twelve once the ending has made it strike, the king on his horse, the white statue on its
column and the glass dome, its streets fenced off for the works. No sign, building or statue there SHALL
carry a real brand, a flag, a coat of arms or the mark of the underground. The trainers added to these
places and to the fair are optional and worth a tenth, and each leaves an item. A game kept on any tile of
the earlier shapes of these maps SHALL go on in the same place, whatever it had won.

#### Scenario: what is where
- **WHEN** the maps are looked at **THEN** every door leads to every other on foot, everybody and every sign can be reached, the halt stands by the line and no water lies south of the road, and the square shows no grass however far the screen reaches
- *Verifies:* `test_every_way_to_the_end_is_open_from_every_door`, `test_everybody_and_everything_to_read_can_be_reached`, `test_the_station_is_by_the_line_and_the_lake_away_from_it`, `test_the_picnic_in_the_reeds_is_only_reached_by_boat`, `test_the_square_is_closed_by_houses_with_no_grass_in_sight`, `test_the_optional_fights_pay_a_tenth_and_leave_something`

#### Scenario: the clock strikes
- **WHEN** the square is seen before the ending, or in a game closed while it was being told **THEN** the clock stands at five to twelve
- **WHEN** the ending gathers the neighbours in the square, or a game with the Way complete is opened there, also one finished in an earlier version **THEN** it stands at twelve
- *Verifies:* `test_the_clock_of_the_square_stands_at_twelve_once_it_has_struck`, `test_the_way_ends_under_the_clock_with_the_lillostela`, `test_a_game_closed_while_the_ending_is_told_tells_it_again`

#### Scenario: an older game
- **WHEN** a game kept on any tile of the lake, the fair or the square as they were is opened, before the watchman, with the ending owed or with the Way complete **THEN** it goes on in that place on ground that leads out
- *Verifies:* `test_a_game_saved_on_any_tile_of_the_old_maps_goes_on_from_there_whatever_it_had_won`

### Requirement: The Big Match

Javi, at a padel court in Alcalá, SHALL ask for eight partners, one from each of eight zones,
among people the road already has; it is never needed for the road and can be done in any
order. Once he has asked, somebody of a zone says yes when spoken to, if no one of that zone has
yet; a trainer says yes only once fought, and a trainer beaten in a game saved by an earlier
version counts. Whoever else could have played for a zone says once that they will come and
cheer, and the ball boy says once what his part is. The goal SHALL show the count on a line of
its own under the goal of the road. Javi pays coins and a bag at three and at six, once each.
With eight he takes the player to the courts of Meco for one fight against him alone,
a team of six, fully grown and four levels under the leader of the moment
for the stamps held, so that a careful player wins about half the time on arriving; losing it costs
nothing. Winning gives a trophy and a racket that do nothing, and coins, once, and after it he
plays a rematch a day at his court.

After that fight the match itself SHALL be played with the racket: a set of three points, the player
and the partner of Coslada against Javi and Luisín. The ball bounces where a ring closes and the
action button or a touch gives it back: on the bounce it wins the point, near it the rally goes on
quicker, and the third one given back wins the point; far off, or not at all, the point is theirs. It
SHALL last under a minute whatever happens, be left at any moment by a button on the screen or by going back,
and change nothing of the game: won, lost or left, only what Javi says of it differs. He offers
another set whenever there is no rematch left that day.

#### Scenario: partners
- **WHEN** nobody has asked **THEN** nobody speaks of the match
- **WHEN** Javi has asked **THEN** the goal shows none of eight under the goal of the road, a beaten trainer of a zone says yes, another of the same zone says once that they will cheer, a trainer never fought does not say yes, and at three Javi pays once
- *Verifies:* `test_javi_gets_up_a_big_match_with_one_partner_from_each_zone`

#### Scenario: the match
- **WHEN** eight have said yes and Javi is spoken to **THEN** the fight is at the courts of Meco against him alone, his strongest four levels under the leader of the moment and one less on easy; winning gives the trophy, the racket and the coins, the goal says no more of it, and from the next day he plays one rematch a day
- *Verifies:* `test_the_big_match_is_played_at_meco_against_javi_alone_and_pays_once`,
  `test_the_big_match_stands_four_levels_under_the_leader_of_the_moment`

#### Scenario: the set with the racket
- **WHEN** every ball is given back on the bounce **THEN** the set is won; **WHEN** none is **THEN** it is lost; **WHEN** the button or back is pressed **THEN** it is left; and in all of them the coins, the bag, the team and the saved game are as they were
- **WHEN** the button is pressed with the ball still far **THEN** nothing happens
- **WHEN** it is seen upright and sideways, in both languages **THEN** the court is whole, and the words and the button are whole and off it
- *Verifies:* `test_a_set_is_won_lost_or_skipped_and_nothing_is_won_or_lost_with_it`,
  `test_a_stroke_on_the_bounce_wins_the_point_and_one_far_off_loses_it`, `test_the_longest_match_is_under_a_minute`,
  `test_a_press_while_the_ball_is_far_is_no_stroke_and_a_touch_is_one`,
  `test_the_court_and_its_words_fit_every_screen_without_meeting`

#### Scenario: the picture behind a special fight
- **WHEN** a leader, a trainer of a leader's grade, a boss or a fighter of the Last Stage is fought under a roof **THEN** the picture behind is not one of the open air, save in a courtyard; in the open, one of a leader's grade fights before an open-air picture; and the Big Match is fought before a padel court
- *Verifies:* `test_every_special_fight_has_a_picture_of_its_place_behind_it`

### Requirement: The deals of the park

At a folding table in the park of Torrejón, one who deals and two partners SHALL offer, once a
day, to put a stake in one of three deals. The stake is fixed by the stamps held and told before
paying, and is refused when paying it would leave less than a vet's fee. Each deal's result is
fixed and told the next day as a story: one gives nothing back, one gives the stake back with
fifteen in a hundred, one gives back half. No deal is a game of chance in name, picture or rule.
After three deals lost running, or the fifth deal whatever they gave, the three are gone the
next day: a note on the table tells it, pays the deal that waited and says they are held at an
invented guard post in Meco. There the guard names three neighbours to settle with: two take
their ticket's money back and one wants an apology in writing, which the one who deals writes.
With the three settled the guard lets them go, a deal still waiting is paid then, the one who deals hands over a creature met
nowhere else, and from then on the table is a lemonade stall that heals, once a day and for
nothing, whoever of the team is worst off. Nobody of the deals fights until the stall's back
room, and the deals are never needed for the road. The name of the one who deals is written in one text.

#### Scenario: a deal
- **WHEN** the stake would leave less than a vet's fee **THEN** it is not taken
- **WHEN** a deal is chosen **THEN** the stake is paid, no other is offered that day, and the next day its result is told and paid before a new offer
- *Verifies:* `test_the_one_who_deals_takes_a_stake_a_day_and_tells_the_result_the_next`, `test_a_deal_gives_back_a_fixed_share_and_three_lost_running_or_five_in_all_end_them`

#### Scenario: held and got out
- **WHEN** three deals have been lost running **THEN** the day after the last the three are gone from the park, the note settles what waited, the goal says where they are, and at Meco two neighbours are paid back, one is given the apology, the guard lets them go, the creature is handed over and the stall heals one of the team a day
- *Verifies:* `test_the_three_of_the_deals_are_held_at_meco_and_got_out_by_settling_with_three_neighbours`

#### Scenario: a deal nobody read the note of
- **WHEN** the three are let go while a deal still waits **THEN** it is paid there and nothing is left waiting
- *Verifies:* `test_a_deal_still_waiting_is_paid_when_the_three_are_let_go`

### Requirement: The back room of the stall
Once a day, after the glass, the one who deals SHALL offer the back room: a fight of one
against one in which the player puts up creatures and he puts up a rare one. The offer, and
every question that can cost a creature, waits on the no.

What can be put up SHALL be only a species that lives wild (the grass of a place by day and by
night, its rare one, what a rod brings up) or a form grown from one, and never one of a kind, a
legendary, an Old One or one given by somebody. Of the lines a player could start with that
also live wild, only the one the save says it started with stays out, in any of its forms; a
save that does not say keeps them all. How common a line is comes
from how often it appears in those lists: the third that appears least is rare, the third that
appears most is common. A rare or uncommon creature goes alone; a common one goes with two more
common ones, and the player marks which of the three fights. A group that would leave the team
with nobody able to fight, or nobody able to open an obstacle still closed, cannot go. What
cannot go is shown dimmed under its reason.

What he puts up SHALL be a rare line of a place the player has reached, settled by the day and
the creature that fights before anything is played, never of the forbidden ones, in a form that
is not strong against the player's by element and at its level. Only a pairing in which the
hits each side needs stand within a fixed band is offered; for a creature with none, he says he
has nothing and another is chosen. The creature that fights is shown, with its level
and the names of what can be lost, before the last question; its temperament is settled with
the offer, and kept in the save while he keeps something.

A first form that lives in no grass or water while a form grown from it does, and that nobody
hands over, SHALL be his alone: once the Lillostela is won and while the game has never had one,
he says before the choice that he brings it, and puts it up as it is, at the player's level,
whatever is put up against it. Once had, it can be put up like what lives wild.

The fight SHALL be fought as a trial is: a rested copy of the player's creature, alone, the bag
shut, no experience and no coins. The day's try is written before the fight, the first and the
one to win them back alike, so closing the game half-way costs that day's try and never a
creature. His creature fights on a sugar rush that raises its attack and speed, said in words
when the fight opens and marked on its box, and carries no food at any difficulty. No turn wears
the rush off; a technique that lowers attack or speed does, and when neither is left raised the
mark goes and he says so in one line.

The back room is closed for the day it was last played. A day written by a clock that ran ahead
closes the first offer for one more day at most, and never the fight to win them back, which is
closed only on that same day. Spoken to again on that day while he keeps some, he says who he
keeps and to come back the next day.

Won, the creature that fought joins as it fought, at that level, and is noted as owned. Lost, he keeps everything that was
put up, whole, in the save, and from then on the back room offers only the fight for them, in
which a creature of the player's fights and none is put up, against the same rare one until
the matter is closed. Only a creature whose fight stands inside the band of the first one is
taken, the others dimmed under their reason, and with nobody inside it the nearest one is. That fight lost changes nothing. That fight won, the player chooses:
everything he keeps comes back, or his rare one joins at the level of
that fight and what he keeps is his for good, which is asked a second time naming them. Neither
answer is taken before the question has been on screen, and going back takes neither: the win
is kept and he asks again when next spoken to, whatever the day, as he does after a game closed
at the choice. What is said of the kept ones is said of one or of several as they are.

No word of games of chance, of what is put up as money, or of anything but lemonade and sugar
is used in its texts.

#### Scenario: who can be put up and what he puts up
- **WHEN** the choice is shown **THEN** a gift, one of a kind, the last able fighter and the only opener of a closed way are dimmed under their reason, a common one asks for three and the rest go alone
- **WHEN** he puts one up **THEN** it is a rare line of a place reached, the same for the same day and creature, at the player's level and not strong against it by element
- *Verifies:* `test_only_what_lives_wild_and_was_not_given_is_ever_put_up`, `test_what_the_dealer_puts_up_is_rare_of_the_places_reached_and_never_forbidden`, `test_what_he_puts_up_is_settled_by_the_day_and_never_beats_the_player_s_by_element`, `test_a_common_one_goes_in_threes_and_the_rest_alone`, `test_the_last_fighter_a_gift_and_the_only_opener_stay_out`, `test_the_board_marks_three_common_ones_and_picks_a_lone_one_at_a_touch`, `test_every_row_of_the_choice_holds_its_lines_in_both_languages_and_dims_what_cannot_go`, `test_every_reason_is_drawn_inside_its_row_in_both_languages`, `test_only_the_line_the_player_started_with_stays_out_of_the_starters`, `test_a_third_common_one_that_would_leave_nobody_to_fight_is_not_taken`, `test_a_full_box_does_not_hold_the_choice_up`

#### Scenario: the one only he has
- **WHEN** the Lillostela is won and the game never had the first form only he has **THEN** he says so before the choice, puts it up at the player's level, and won it joins as that first form with no coin changing hands
- **WHEN** the game has had one **THEN** the back room puts up its rare lines as ever
- *Verifies:* `test_the_back_room_puts_up_the_one_only_it_has_while_the_game_never_had_it`

#### Scenario: the fight and what it leaves
- **WHEN** the player says no at any question or walks away from the choice **THEN** nothing changes and the offer is still there
- **WHEN** the fight is won **THEN** his rare one joins, the creature that fought is as it was, and the back room is closed until the next day
- **WHEN** the fight is lost **THEN** what was put up is his, whole in the save and in the file, and the back room is closed until the next day
- **WHEN** the game is closed during the fight **THEN** the file holds the day's try as spent and everything else as before it
- **WHEN** a technique leaves neither his attack nor his speed raised **THEN** the rush is over and it is said once
- **WHEN** the team is full **THEN** what is won, and what comes back, goes to the box
- *Verifies:* `test_saying_no_leaves_everything_and_the_offer_for_later`, `test_winning_brings_his_rare_one_and_costs_nothing`, `test_losing_leaves_it_whole_with_him_and_it_survives_the_file`, `test_closed_half_way_costs_the_day_s_try_and_nothing_else`, `test_a_rush_raises_attack_and_speed_and_no_turn_wears_it_off`, `test_lowering_what_the_rush_raised_ends_it_and_on_hard_he_carries_no_food`, `test_with_a_full_team_what_is_won_or_comes_back_goes_to_the_box`, `test_three_common_ones_go_together_and_come_back_together`

#### Scenario: winning them back
- **WHEN** he keeps creatures **THEN** the only fight is for them, nothing is put up, and losing it leaves them and his offer as they were
- **WHEN** it is won **THEN** the first answer brings all of them back, and taking his rare one is asked twice and leaves them with him for good
- **WHEN** the game is closed at the choice, or the player goes back from it **THEN** the win is in the file and the choice is asked again
- **WHEN** the game is closed during that fight **THEN** the day's try is spent and he still keeps them
- **WHEN** the save holds a day ahead of the clock **THEN** the fight for them is still offered
- **WHEN** he is spoken to again the day they were lost **THEN** he names them and says to come back the next day
- **WHEN** a save holds a kept creature that cannot be read, or none **THEN** it loads, and what can be read is given back
- *Verifies:* `test_while_he_keeps_some_the_only_fight_is_for_them_and_his_offer_stays`, `test_taking_his_closes_the_deal_after_asking_twice`, `test_the_second_question_names_them_and_waits_on_the_no`, `test_closed_at_the_choice_the_win_is_kept_and_asked_again`, `test_a_game_from_before_the_back_room_and_a_broken_one_are_safe`, `test_the_stall_s_sign_and_the_back_room_speak_both_languages_without_a_forbidden_word`, `test_one_kept_is_spoken_of_as_one_and_three_as_three`, `test_the_fight_to_have_them_back_takes_only_who_stands_inside_the_band_or_the_nearest`, `test_the_stall_stands_with_its_sign_once_the_three_are_free`, `test_a_clock_moved_ahead_and_back_does_not_lock_the_back_room`, `test_spoken_to_again_the_same_day_he_says_who_he_keeps`, `test_the_choice_after_winning_takes_no_press_meant_for_the_fight`, `test_closed_during_the_fight_to_have_them_back_costs_the_try_and_nothing_else`, `test_the_words_fit_anybody_and_say_what_they_mean`

#### Scenario: the name in one place
- **WHEN** the texts are read **THEN** only one of them spells out the name of the one who deals, and none about the deals uses a word of games of chance or of prisons
- *Verifies:* `test_the_name_of_the_one_who_deals_is_written_in_one_place`

### Requirement: The scout and his rival

A scout in the Casco of Coslada SHALL ask, once a day, to be shown a creature of an element at a
level or over. The element is one that lives in the grass of a place the player has been to, the
level is never over the highest that kind is met at there nor over what the stamps held allow,
and with nowhere known any creature will do. The creature is shown from the team and stays
with the player; showing one that fits is paid a small sum, once a day, and counted. From eight
stamps he sends for the line-up of his rival at the bar of the darts; the rival hands it over and
asks for the scout's, each pays for the other's, and both say they know. With the bar's stamp
held and the line-ups gone both ways, the last matchday is played: the player chooses whom to
help after being told that the one helped gives his prize now and the other's comes a season
later, a season being so many more creatures shown. The scout's prize is a whistle: once a day
the first meeting in the grass of a place that has a rare creature is with it. The rival's is a
dart: once a day, on the screen where a treat is offered to a wild creature, a button of its own
throws it and adds a fixed share to the chance of the next offer; the button shows only while
the dart is unused that day and would change an offer, an offer made without it leaves it for
another, and it makes no offer certain and does nothing for a kind that never joins or a
legendary. The whistle says on screen when it has acted. Nobody here fights, and none of it is needed for the road.

Once the Lillostela is won, with every day's request that is met he SHALL also offer a Parlotín of
a low level, with no end to it, and it joins only on a yes: nothing here can be let go, so none is
handed over unasked. Its temperament is one whose last form the game has never had and that
no creature of that line it holds already has, while there is any, and any of the three after
that; it is said before the answer. None of that line is ever put up in the back room.

#### Scenario: shown, not given
- **WHEN** a creature that fits is in the team **THEN** it is paid for once that day and stays in the team
- **WHEN** eight stamps are held **THEN** the line-ups go from one to the other through the player, each paid once
- **WHEN** the last matchday is played **THEN** the cost of the choice is told before choosing, who is helped gives his prize, and a season later the other's comes
- *Verifies:* `test_the_scout_is_shown_a_creature_a_day_and_two_rivals_trade_line_ups_through_the_player`, `test_the_scout_asks_for_what_lives_where_the_player_has_been_and_the_dart_makes_nothing_sure`

#### Scenario: one more every day after the Lillostela
- **WHEN** the day's request is met after the Lillostela **THEN** a Parlotín is offered with the temperament of a last form still missing, said before the answer, and on a yes joins at a low level, once that day, and the request is paid as ever
- **WHEN** the answer is no **THEN** none joins and the request is paid all the same
- **WHEN** all three last forms are had **THEN** he goes on offering one, of any temperament
- *Verifies:* `test_the_scout_hands_over_one_with_the_temperament_still_missing_and_never_stops`,
  `test_the_scout_s_temperament_is_one_whose_last_form_is_missing_and_not_being_raised`

#### Scenario: the whistle and the dart
- **WHEN** the whistle is held and grass with a rare creature is walked **THEN** the day's first meeting there is with the rare one
- **WHEN** the dart is held **THEN** the offer screen has its button, an offer made without pressing it does not spend it, the offer made after pressing it does, and that day no other offer has it
- *Verifies:* `test_the_whistle_brings_the_rare_one_once_a_day_and_the_dart_goes_with_the_first_offer`

### Requirement: The Wayfarers

Three legendary creatures SHALL be met after the ending, each at its own place: a notice at the
end of a platform, a well in the galleries, a pond in an empty plot. Before the ending the place
is only a sign, and it reads the same after its creature has joined. In between, acting on it
asks for what brings the creature: the snake comes where the map is lit as by night, so at the
halt after dark and at the lake's station at any hour; the newt comes at the third cast of the
rod running, counted from when the map was entered; the toad comes by night, or by day when a
creature of the team pays the breath of a technique of Darkness, which opens nothing for good.
A team worn out or a bag with no treat stops there and says why. Then its scene is played, with
the goal, the minimap and the controls away, the map darkened and the creature shown far larger
than any other, and it is fought as a rare wild creature at level 52, over every creature of the Last Stage, announced in words of
its own and drawn larger than ordinary creatures: its picture is on a grid half as large again, shown at
everybody's pixel size. Its bright parts breathe, specks of its own drift off it, a wild one comes
out of the dark as a shadow before the light finds it, and it is fought to a Stampkeeper's tune. Where the night brought it the place of the
fight is shown in the dead of night, with stars on its sky for the toad, and the gallery stays the dark place it is;
the Lucky Dart has no part in it. It joins as any wild creature does, with a treat after it
is beaten, and remembers a treat refused; until it joins, the meeting can be had again without
limit. One that joins is noted, puts a way stamp on the pass and, with the three, a mention on
the pass and on the Lillostela, which can be seen again from the pass. The album lists the three
apart and counts them apart, and after the ending the goal says how many are in until all are.

#### Scenario: only a sign until the ending
- **WHEN** the place is acted on before the ending **THEN** its notice is read and nothing comes; the well's notice changes once the ninth stamp is held
- **WHEN** the bag holds no treat or the team is worn out **THEN** the rite does not start and the reason is said
- *Verifies:* `test_before_the_ending_the_place_is_only_a_sign`, `test_a_bag_without_treats_or_a_team_worn_out_stops_the_rite`

#### Scenario: what brings each one
- **WHEN** the halt's notice is acted on by day **THEN** nothing stops; by night, or at the lake at noon, the snake does, at its level, rare, larger than the player's creature, its place shown by night, with no dart and with the goal and the pad away until the fight is over
- **WHEN** the rod is cast into the well **THEN** the first two casts only say something and the third brings the newt; without a rod nothing is cast, and the count starts again on coming back
- **WHEN** the pond is acted on by day **THEN** it sleeps unless a technique of Darkness is paid for, and by night it is there by itself
- *Verifies:* `test_the_snake_stops_by_night_and_at_the_lake_at_any_hour_until_it_joins`, `test_the_newt_takes_a_rod_and_three_casts_and_comes_back_after_three_more`, `test_the_toad_comes_by_night_or_when_a_technique_brings_the_night`

#### Scenario: it comes back until it joins
- **WHEN** a treat is refused or the creature is let go **THEN** nothing is noted but the treat it ate, and the place can be asked again
- **WHEN** it takes the treat with the team full **THEN** it waits in the box, it is noted as joined and every place of its kind goes quiet
- *Verifies:* `test_the_snake_stops_by_night_and_at_the_lake_at_any_hour_until_it_joins`, `test_the_newt_takes_a_rod_and_three_casts_and_comes_back_after_three_more`

#### Scenario: where it shows
- **WHEN** one has joined **THEN** the pass shows its way stamp, and with the three the mention is on the pass and on the Lillostela
- **WHEN** the album is opened **THEN** the three are a group of their own, counted apart from the rest
- **WHEN** the ending is behind and not all three are in **THEN** the goal says how many are
- *Verifies:* `test_those_that_joined_show_in_the_album_on_the_pass_and_in_the_goal`, `test_every_legendary_has_a_place_its_words_and_its_pictures`

### Requirement: The Old Ones

Six creatures of the same strength, above any last form, SHALL belong to nobody but Luisín: none
lives wild, none is in another trainer's team, and none can be caught, so a beaten one never
waits for a treat. Each has its picture, its poses, a page in both languages and a technique of
its own, and is drawn larger than other creatures in a fight, as the legendaries are, whole on the
screen. Four of them (Teselonte, Alcarrión, Avutarca, Martinebla) are drawn on the legendaries'
grid of 96, so that one of their pixels is one of the backdrop's, with something small on each
that says how large it is; Cortadón and Sietelomas keep their pictures of 64, shown as large. A
creature's poses SHALL be drawn in the pixels of its picture, and a towering creature SHALL keep
its size, whatever its grid.

Until the Last Stage is won Luisín SHALL fight at home with the team he always had. After it he
shows once who lives with him now and fights with the six, at the champion's level, as often as
asked: three at a time, in the difficulty of the game, with the team healed between, and all six
again after a loss. Losing costs nothing: he heals the team where it stands. A team at the level
a player reaches SHALL be able to win. The first win SHALL pay its
prize once, keep the time played, give a cup that the player carries home and sets on the shelf
there by reading it (a cup won before it was carried stands there already; the shelf says what is
on it, and says it is empty before), show on the pass, and turn the goal
line to the Way complete; a win at his home before the Last Stage does none of this and its
record stays apart. A game saved before them loads with no cup.

The album SHALL count the six apart from the rest and from the legendaries, under a heading of
their own shown once one of them has been met.

#### Scenario: nobody's but his
- **WHEN** the creatures, maps and teams are looked at **THEN** the six are drawn, told and equally strong, each uses its own technique at his level, none lives wild or is another trainer's, and a beaten one does not wait for a treat
- *Verifies:* `test_the_six_are_drawn_named_and_told_and_nobody_meets_or_catches_them`

#### Scenario: as large as a Wayfarer
- **WHEN** one of the six comes out upright **THEN** it stands nearly as large as a Wayfarer, less what the plate beside it takes, each of its pixels a whole number of the screen's, none of it past the edge of the screen, and its three poses keep the pixel of its picture at rest; its picture is 64 or 96 pixels a side, and one of 96 is of a creature drawn too large for 64, each of its pixels the size of the backdrop's
- **WHEN** the six cross the square in the ending **THEN** each is as large as the others, at a whole number of its own pixels, whatever the grid of its picture
- **WHEN** the screen is laid out again under it, as when the words change **THEN** it stays the size it was
- **WHEN** a Wayfarer attacks or is hurt **THEN** its pixels are those of its picture at rest and its feet stay on the ground
- **WHEN** the screen is sideways **THEN** each stands whole on the screen and no plate is over it, whatever the grid of its picture
- *Verifies:* `test_the_six_stand_as_large_as_a_wayfarer_whole_on_the_screen_in_their_poses_too`, `test_a_wayfarers_pixels_do_not_grow_when_it_moves`, `test_sideways_an_old_one_stands_whole_on_the_screen_and_clear_of_the_plates`, `test_in_the_ending_the_six_cross_the_square_in_their_own_pictures`

#### Scenario: before the Last Stage
- **WHEN** he is fought at home with the Last Stage not won **THEN** he brings the team he always had and the six are not beaten
- *Verifies:* `test_the_champion_keeps_his_own_six_at_home_until_the_last_stage_is_won`

#### Scenario: the cup
- **WHEN** the six are beaten twice after the Last Stage **THEN** the first visit he shows who lives there, both visits are against the six at his level, three at a time with the team whole after the rest, the prize is paid once, the first time played stays, the goal says the Way is complete, the six are in the album as seen, it is kept in the save, the pass shows the cup and it stands at home, where the shelf says so
- *Verifies:* `test_beating_the_six_gives_the_cup_once_a_record_and_the_end_of_the_goal`,
  `test_the_goal_follows_the_story`

#### Scenario: what stands on the shelf
- **WHEN** nothing is won **THEN** the shelf is empty; with the cup set there it shows the cup, with the Big Match's trophy and racket those, with both all three, and a cup still carried is not on it
- **WHEN** the shelf with everything on it is read **THEN** it says so
- *Verifies:* `test_the_shelf_shows_what_has_been_won_and_set_on_it`

#### Scenario: the note on his door
- **WHEN** the letterbox at his door is read with the Lillostela won **THEN** it carries a note not to ring, because they wake up; before, it does not
- *Verifies:* `test_the_champions_door_gets_a_note_once_the_old_ones_live_there`

#### Scenario: within reach
- **WHEN** an ordinary team with the three legendaries, at the highest level a player's creature reaches, fights forty visits hitting its hardest and eating nothing **THEN** it wins some and loses some
- *Verifies:* `test_the_cup_can_be_won_by_a_team_at_the_level_a_player_reaches`

#### Scenario: a loss
- **WHEN** the six win **THEN** nothing is paid or lost, the team is healed in his room, the goal still sends there and the shelf at home is empty
- *Verifies:* `test_losing_to_the_six_costs_nothing_and_the_shelf_stays_empty`

#### Scenario: an older game
- **WHEN** a game as the published version writes it, with the first stamp and the champion beaten at home, is loaded **THEN** it has its team, box and coins, no cup, its record of that win, no ending owed, nothing of what came later, and the champion's own six at his home
- *Verifies:* `test_a_save_from_before_them_loads_with_no_cup_and_no_record`

#### Scenario: a page apart
- **WHEN** the album is opened before and after two of them are met **THEN** their heading shows only afterwards with their count, and the count of the rest does not move
- *Verifies:* `test_the_album_counts_them_apart_and_only_once_one_is_seen`

#### Scenario: in the square
- **WHEN** the ending gathers the square **THEN** the six cross it in their own pictures, in full colour, several times the size of a creature
- *Verifies:* `test_in_the_ending_the_six_cross_the_square_in_their_own_pictures`

### Requirement: Three games side by side

The game SHALL keep three games apart, each with the difficulty it was started on; the first is
where the only game of an earlier beta is found. Each row SHALL say its first creature, its stamps, the
place, the time played and the difficulty. A game is erased from its own row, after asking.

#### Scenario: one game does not touch another
- **WHEN** a game is saved or erased **THEN** the other two are as they were, and an earlier beta's game opens as the first
- **WHEN** a game is erased and the settings file is lost later **THEN** the erased game does not come back
- **WHEN** a game of 3 h 12 min in San Fernando is listed **THEN** its row says both
- *Verifies:* `test_the_list_of_games_tells_them_apart`, `test_three_games_are_kept_apart_and_the_first_is_the_old_one`,
  `test_an_erased_game_does_not_come_back_from_the_backup`

### Requirement: Saved games and the back button

The game SHALL save the party, box, bag, coins, stamps, story and difficulty, and load the saves of
earlier betas. The phone's back button goes one screen up: from a page opened inside the team screen to
the team, from the team to the world, from a half-chosen new game or the list of games to the title.
From the world to the title (saving) and from the title out of the game it SHALL ask first, and back
over that question is the no, so that pressing it on and on leaves neither. One press closes one thing. In a fight it, and a controller's B, close the list
open over it, never the one that asks who goes in next; with none open they do nothing. While the screen fades or somebody walks in, it waits. A tune loops at its end.

#### Scenario: keeping a game
- **WHEN** a save of the last beta is loaded **THEN** its party, stamps and coins are there and the difficulty is normal
- **WHEN** a game saved before the time played and the champion's record were kept is loaded **THEN** it has no time played and no record, keeps the rest, and is written back in the current format
- **WHEN** back is pressed on a creature's page **THEN** the team shows, and a second press closes it and the game stays in the world
- **WHEN** back is pressed while choosing the hero of a new game **THEN** the title shows and the game is not started
- **WHEN** back or Escape is pressed on the map, once or forty times **THEN** a question comes and goes and the player is still on the map; a yes keeps the game and shows the title
- **WHEN** it is pressed at the title, once or forty times **THEN** the game stays open; a yes to the question closes it
- **WHEN** back or B is pressed with the team, the bag or the help open over a fight **THEN** the list closes and the turn is still to be chosen; the change after a fall stays
- **WHEN** back is pressed while the screen fades into another place or scene **THEN** the game stays in the world and the scene goes on
- **WHEN** a tune is made to loop **THEN** its loop ends where the tune ends
- *Verifies:* `test_the_save_keeps_the_party_the_box_and_the_bag`, `test_a_saved_game_of_the_last_beta_still_loads`,
  `test_a_game_saved_before_the_time_played_was_kept_loads_with_none_and_no_record`,
  `test_an_older_save_counts_its_captures_and_keeps_its_story`,
  `test_the_phone_s_back_button_closes_the_team_screen`,
  `test_back_from_a_new_game_goes_to_the_title_and_does_not_leave_it_half_started`,
  `test_back_waits_for_a_fade_to_end`,
  `test_leaving_the_map_is_asked_and_no_number_of_presses_gets_past_the_question`,
  `test_leaving_the_game_is_asked_at_the_title_and_never_reached_by_pressing_on`,
  `test_back_from_the_games_kept_is_the_title_and_the_next_press_only_asks`, `test_each_press_of_escape_closes_one_screen`,
  `test_back_closes_a_list_open_over_a_fight_and_never_the_forced_change`,
  `test_a_tune_loops_at_its_end_and_not_before`

### Requirement: The title looks for an update

The title SHALL have a button that opens the game's own page on Google Play, where a new version is
offered when there is one. The game SHALL check nothing by itself and ask for no permission.

#### Scenario: the button and the controller
- **WHEN** the title shows **THEN** the button is there, it leads to this game's page and a controller still starts on play
- *Verifies:* `test_the_title_offers_the_store_page_and_a_controller_starts_on_play`

### Requirement: The world stands still behind the title

While the title screen is up the world SHALL not move: the pad is let go, no direction held on a key, a
stick or a thumb that was on the pad walks the player, and no step or talk under the title counts.

#### Scenario: back to the title with a direction held
- **WHEN** the player goes back to the title with a thumb on the pad, and lifts it later **THEN** the player stays where the game was left
- **WHEN** a direction key is held at the title **THEN** the player behind it does not move
- **WHEN** the title is up over tall grass and the keys are worked **THEN** no fight begins
- *Verifies:* `test_nobody_walks_under_the_title`, `test_keys_do_not_walk_under_the_title`,
  `test_no_fight_begins_under_the_title`

### Requirement: A game reopens where it was left

A game SHALL reopen where the player stood whenever the game itself let them stand there: on the water
of a sailed map once they have the boat, and on ground that somebody who has left the map used to hold.
The copy kept while a fight lasts holds the same place. A place that is no longer ground
SHALL open on the nearest tile of the same map the player can stand on and walk out from, and so SHALL
the place the team rested at; water without the boat, or a map with no such tile, SHALL wake the player
where the team last rested, or at home, with the team and the coins as they were.

#### Scenario: closed in the boat or where somebody stood
- **WHEN** the game is closed on the water of the river or of the lake, in the boat **THEN** it opens there
- **WHEN** a fight begins from the boat **THEN** what is kept during the fight is that place
- **WHEN** the game is closed on the tile of somebody who has left the park **THEN** it opens in the park
- **WHEN** a saved place is water and the game has no boat **THEN** it opens at home, or where the team last rested, with the team whole
- **WHEN** a saved place is any tile of the road to Meco that is now a wall, a field or a building **THEN** it opens on the same map, on free ground close by, never shut in behind an obstacle still closed
- *Verifies:* `test_a_game_kept_in_the_boat_reloads_on_the_water`, `test_a_fight_begun_from_the_boat_holds_the_place`,
  `test_a_game_kept_where_somebody_absent_used_to_stand_reloads_there`,
  `test_a_place_no_longer_good_wakes_at_home_or_where_the_team_rested`,
  `test_a_game_kept_on_ground_that_is_no_longer_ground_goes_on_at_the_nearest_tile_that_is`,
  `test_a_game_moved_to_free_ground_can_walk_out_of_it`

#### Scenario: the map has changed since
- **WHEN** a game kept on any tile that could be walked on in the older Cañada, the older San Fernando or any of the five older places of Vallecas is opened **THEN** it goes on in the same map: on that tile when it is still open, else on a free one with a way out
- *Verifies:* `test_a_game_kept_on_the_older_ground_of_san_fernando_goes_on_in_the_same_place`,
  `test_a_game_kept_on_the_older_ground_of_vallecas_goes_on_in_the_same_place`

### Requirement: A game closed half-way

The phone may close the game at any moment, so what is saved SHALL always be a game that can go on.
While a fight lasts, what is saved is the game as it stood before it, with only the time played
still counting: closing the game gets nobody out of a fight with its experience, and nothing spent
in it is lost. When the fight ends, all it leaves (flag, coins, item, stamp, creature caught, or the team
healed where it wakes) SHALL be saved at once, before a word is said of it. The rival's first fight costs
nothing to lose: a game closed between the choice of the first lillomon and the end of that fight
goes on after it, with the first bag and the pocket money and without the fight's prize or experience.

A game an earlier version saved half-way SHALL be put right when it is continued, once: a lillomon
and no first gift gets the first bag, the pocket money and the story under way; a leader beaten and
no stamp gets the stamp; a team with nobody standing wakes healed where it last rested. Any other
game SHALL NOT be changed. Coins or an item an earlier version did not pay leave no trace in
the save, and are not given.

The ending of the Way is owed from the moment the Last Stage is won until it has been told to its
end: a game closed while it is told SHALL tell it again when it is continued. Somebody a map has a
place for and who is not there SHALL hold no tile.

#### Scenario: closed in the first scene
- **WHEN** the game is put away at any moment from the choice to the last goodbye **THEN** the saved game has the first bag once, the pocket money and the goal of catching three
- **WHEN** it is killed in the first fight and continued **THEN** the rival waits at the station after three captures, and nothing is given twice
- *Verifies:* `test_a_game_put_away_at_any_moment_of_the_first_scene_goes_on_after_it`,
  `test_a_game_killed_in_the_first_fight_reaches_the_rematch`

#### Scenario: closed while the ending is told
- **WHEN** a game with the Last Stage won and its ending owed is continued **THEN** the neighbours gather and the Lillostela is shown again, and once it is told to the end it is owed no more
- *Verifies:* `test_a_game_closed_while_the_ending_is_told_tells_it_again`

#### Scenario: nobody there
- **WHEN** the three of the deals are not at the guard post, or not at their table **THEN** their tiles can be walked
- *Verifies:* `test_whoever_is_not_there_holds_no_tile`

#### Scenario: closed after a fight that counts
- **WHEN** the game is put away at any moment of the leader's fight and her words after it **THEN** the saved game has her defeat, her prize and her stamp, or none of them
- **WHEN** the same happens with the rival at the station or with the champion **THEN** his defeat and his prize go together too
- *Verifies:* `test_a_game_put_away_at_any_moment_of_the_leader_s_defeat_has_all_of_it_or_none`,
  `test_a_game_killed_on_the_leader_s_last_words_opens_the_road_south`,
  `test_the_rematch_is_won_and_paid_in_one_go_however_it_is_cut`,
  `test_the_champion_is_beaten_and_pays_in_one_go_however_it_is_cut`

#### Scenario: closed in a fight
- **WHEN** the game is closed with a foe fallen and food eaten **THEN** it opens before the fight: the experience, the health and the bag of then, and the trainer still to be beaten
- **WHEN** a wild creature is caught **THEN** it is saved together with the treat it cost and the food it brings
- **WHEN** a fight is lost **THEN** no saved game has the whole team down
- *Verifies:* `test_a_game_closed_in_a_fight_goes_back_to_before_it`,
  `test_a_game_on_hold_is_stored_as_it_was_until_it_is_released`,
  `test_a_caught_creature_is_kept_with_what_the_fight_cost_and_not_before`,
  `test_a_lost_fight_is_never_saved_with_the_team_down`

#### Scenario: a game an earlier version left stuck
- **WHEN** a game with a lillomon and no first gift is continued, whatever its version **THEN** it has the gift, once, and its captures count
- **WHEN** a game with the leader beaten and no stamp is continued **THEN** it has the stamp, once
- **WHEN** a game with its whole team down is continued **THEN** it opens healed where the team last rested
- **WHEN** any other game is continued **THEN** nothing in it changes
- *Verifies:* `test_a_game_left_in_the_first_scene_gets_what_it_lacked_once`,
  `test_a_game_stuck_after_the_first_fight_is_put_right_when_continued`,
  `test_a_leader_beaten_without_a_stamp_gives_it_on_opening_the_game_once`,
  `test_a_game_saved_with_its_whole_team_down_opens_healed_where_it_last_rested`,
  `test_a_healthy_game_is_never_mended`

### Requirement: The hour of the day

The map SHALL be lit for the phone's hour, and the creatures of the night (20:00 to 06:00) SHALL
come out while it is drawn dark, with its lamps lit. The hour SHALL be read again on every step, on
entering a map and when the game comes back from the background.

#### Scenario: night falls
- **WHEN** the game comes back from the background at 20:00 **THEN** the map is dark, its lamps are lit and the creatures of the night are about
- **WHEN** the next step or the next map finds another hour **THEN** the light and the creatures are those of that hour
- *Verifies:* `test_the_hour_is_read_while_the_game_is_played`

#### Scenario: every kind of street lamp gives light
- **WHEN** a town that draws its lamps with a picture of its own (one bent over the road, three or five lanterns on a post) is entered after dark **THEN** each of them gives light, as the plain ones do
- *Verifies:* `test_every_kind_of_street_lamp_gives_light_after_dark`

### Requirement: A day is the phone's day

Whatever is once a day (the doughnut, the stall, the deals, the scout, the rematches, the whistle, the
dart, the coins put aside, a case left at a counter) SHALL turn at midnight by the phone's own date.
A day stamped by a game that counted days by universal time is at most one away, and SHALL never keep
anything shut past the day after tomorrow.

#### Scenario: midnight and an older stamp
- **WHEN** the day is asked **THEN** it is the day of the phone's date
- **WHEN** a doughnut was stamped one day ahead of today **THEN** there is none today or tomorrow, and there is one the day after
- **WHEN** it was stamped one day behind **THEN** there is one now
- *Verifies:* `test_a_day_turns_at_the_phone_s_midnight_and_a_stamp_of_the_other_count_never_strands`

### Requirement: Somebody to fight on the way

Every map between the first town and the first stamp SHALL have a trainer who asks for a fight
when spoken to, with more than one creature, and the leader SHALL bring three.

#### Scenario: trainers before the leader
- **WHEN** the player walks from the wetland to the Real Sitio **THEN** each map on the way, the Puerto and the Casco among them, has a trainer with two creatures or more
- **WHEN** the player meets the first leader **THEN** she has three creatures
- *Verifies:* `test_every_map_on_the_way_to_the_first_stamp_has_somebody_to_fight`

### Requirement: Played with a controller or a keyboard

The game SHALL be playable without touching the screen: the directions walk and move between
buttons, A talks and presses the button in focus, B goes one step back and Start, X or Y opens the
team from the map. On the map B (or Shift) held SHALL make the player run, a step in about half
the time, and does not leave the map; on a touch screen a switch beside the action button SHALL do
the same without holding, start switched on and be kept between sessions. Inside a building the
player SHALL walk, whatever the switch says, so a door in a small room is easy to hit. While such a device is in use one button of the screen on top SHALL hold the
focus, ringed; on the map none does. A touch puts the focus away.

#### Scenario: a controller in the menus and on the map
- **WHEN** a controller button is pressed on the title **THEN** a button of the title holds the focus
- **WHEN** the player is on the map **THEN** no button holds the focus and Start opens the team
- **WHEN** the screen is touched **THEN** the focus goes away
- **WHEN** A is pressed on any controller **THEN** it talks, moves a line on or presses the button in focus, and B leaves an open screen
- **WHEN** B is held on the map **THEN** the player runs, and walks again when it is let go
- **WHEN** B is pressed on the map **THEN** the press is taken there: nothing under the map hears it, and let go under a talk that began meanwhile it does not stay held
- **WHEN** a game is opened for the first time **THEN** the run switch is on
- **WHEN** the run switch is touched **THEN** it turns, and the player runs while it is on
- **WHEN** the player is inside a building with the run switch on **THEN** they walk, and run again outside
- *Verifies:* `test_a_controller_keeps_a_button_in_focus_goes_back_and_a_touch_puts_it_away`,
  `test_a_controller_s_a_talks_and_presses_and_its_b_goes_back`,
  `test_b_held_on_the_map_runs_and_the_touch_switch_stays_on`,
  `test_b_on_the_map_is_taken_to_run_and_reaches_nothing_else`,
  `test_b_over_a_talk_a_question_or_a_screen_goes_back_and_does_not_run`,
  `test_inside_a_building_the_player_walks_even_with_the_run_switch_on`

### Requirement: The whole screen steers

On the map a touch anywhere that is not on a button SHALL steer the player towards its side of
them: right of the player walks right, above walks up, the furthest way winning. A touch on the
player does not steer, dragging the finger round turns them, and letting go stops them. The pad
still steers from its own centre, and the A button, the run switch and the Team button keep their
touches.

#### Scenario: touching the map
- **WHEN** the player touches the screen to the right of the figure **THEN** it walks right until the finger is lifted
- **WHEN** the touch is on the Team button or on the pad **THEN** the button takes it, or the pad steers as before
- *Verifies:* `test_a_touch_anywhere_on_the_map_steers_towards_its_side_of_the_player`

### Requirement: The controls keep clear of the phone's cutouts

The pad, the A button, the run switch and the Team button SHALL sit inside the screen's safe area, as
the goal line, the minimap, the talk and the fight do: a camera hole, rounded corners or a system bar on
any side pushes them in by what it takes, upright or sideways, and a plain screen leaves them where they were.

#### Scenario: a cutout on a side
- **WHEN** the safe area keeps room on the left, the right and the foot of the screen **THEN** the pad, the A button, the run switch and the Team button are wholly inside it, the Team button at its own size
- **WHEN** it keeps none **THEN** they are where a plain screen has them
- *Verifies:* `test_the_pad_and_the_team_button_keep_clear_of_a_cutout_on_any_side`

### Requirement: Every way between places holds at every stage

Each place SHALL be named in the stage of the story that opens it, and at each stage a game SHALL walk
to every place opened so far and to none of a later one, with its obstacles open or shut, and from
wherever it walks it SHALL be able to walk home. At the end every tile that can be stood on SHALL be
walked to, but twelve of grass in El Cerro.

A way out SHALL land on free ground that is no other way out, no more than two tiles from the way
back, and the press that crossed it, held, SHALL NOT cross back. A way that is shut SHALL put the
player back on the tile they came from. A train SHALL leave the player on free ground before the
panel. There SHALL be ground beside whoever heals, and the mark of a map SHALL point only at ways that
are open and walked to. No rim tile that can be walked SHALL be a way out nobody can step on.

A game kept on a tile that is now a wall or a doorway SHALL wake on ground beside it, and never on a
way out, open or shut; a tile that a map's growth carries onto a way out wakes beside it too, while a game
kept on a way out that is still one goes on there; one kept on the rim of a street stays where it is.

#### Scenario: the ways, stage by stage
- **WHEN** the story is walked from home at each of its stages **THEN** every place is in one stage, each stage reaches what it opens and nothing later, home is walked back to from everywhere, and at the end no tile is left unwalked but the twelve of El Cerro
- *Verifies:* `test_every_place_is_named_in_the_stage_that_opens_it`,
  `test_each_stage_reaches_what_it_opens_and_nothing_of_a_later_one`,
  `test_whoever_walks_somewhere_can_walk_home_at_every_stage`,
  `test_at_the_end_every_tile_that_can_be_stood_on_is_walked_to`

#### Scenario: crossing a way
- **WHEN** every way out is read **THEN** it lands on free ground beside the way back, and the tile after it in the direction it was entered by is not a way back
- **WHEN** a way that a stamp, a flag or the rival shuts is read **THEN** it is stepped on from the map, and nothing puts the player back to a fixed side of it
- **WHEN** the halts, the healers and the marks are read at every stage **THEN** a train leaves the player looking at the panel, there is ground beside whoever heals and where the story stands the player, and a mark shows only open ways that are walked to
- *Verifies:* `test_a_way_out_lands_on_free_ground_beside_the_way_back`,
  `test_the_press_that_crosses_a_way_does_not_cross_back`,
  `test_a_shut_way_sends_the_player_back_onto_the_map`,
  `test_a_train_leaves_the_player_on_free_ground_before_the_panel`,
  `test_beside_whoever_heals_there_is_ground_at_every_stage`,
  `test_the_mark_points_only_at_ways_that_are_open_and_walked_to`

#### Scenario: a game kept on a door or a wall
- **WHEN** a game kept on a tile of the avenue that is now a wall or on a door of Paracuellos or Rivas is opened, with no stamp and with nine **THEN** it wakes in the same place, on ground, and on no way out
- **WHEN** a game kept on a way out of any map is opened **THEN** it goes on there; **WHEN** a game written before a map grew is carried by that growth onto a way out **THEN** it wakes on ground beside it, on no way out
- *Verifies:* `test_a_game_kept_on_a_tile_that_is_now_a_door_or_a_wall_wakes_beside_it`,
  `test_a_game_kept_on_a_way_out_stays_and_one_carried_onto_it_by_a_map_that_grew_wakes_beside_it`

#### Scenario: Torrejón is three maps and the bike lane is asked for at the last of them
- **WHEN** the map is looked at **THEN** the centre's two roads east both lead to the east end, the west end leads only back to the centre, only the east end's upper way leads to La Garena and both its tiles ask for the Cliff Stamp with the notice of the bike, the way to the park and every other way among the three maps asks for nothing, La Garena opens back on the east end, with three stamps no way on foot leads from any of them or from the park to La Garena, the halt of Torrejón is on the centre's platform under its sign and offers no halt that has not been walked to, the three maps lie side by side on the atlas with the park south of the east end, no wild creature lives in them, and who was in the old town is in its centre
- *Verifies:* `test_only_the_east_end_s_way_to_the_bike_lane_asks_for_the_cliff_stamp`, `test_the_train_sells_no_ticket_past_the_lane_to_who_has_not_walked_there`, `test_the_three_maps_of_torrejon_lie_side_by_side_on_the_atlas`, `test_alcala_is_the_northern_road_east_and_the_park_the_southern`, `test_each_stage_reaches_what_it_opens_and_nothing_of_a_later_one`

#### Scenario: a game kept in Torrejón before the town grew
- **WHEN** a game written before the town had three maps is opened **THEN** it wakes in the centre on the same spot of the old map, by the same building, where the team rested moves the same way, no tile of the old map wakes on another map, off the ground or on a way that asks for a stamp, who stood by the old way to the lane stands on the same road a map short of the gate, which stays shut to it, a game written again is not moved twice
- *Verifies:* `test_a_game_kept_in_torrejon_before_it_grew_wakes_on_the_same_spot_of_its_centre`, `test_no_game_kept_in_the_old_torrejon_wakes_past_the_way_that_asks_for_a_stamp`

#### Scenario: a game kept in Guadalajara before the town grew
- **WHEN** a game written before the town had two maps is opened **THEN** one kept in the north of the old town wakes in the north map by the same building, before the palace door if it stood there, one kept in the old south wakes on the main street's map by the same building, before the door of the half church if it stood there, where the team rested moves the same way, no tile of the old map wakes off the ground, on a way out or shut in, a game written again is not moved twice and one written now is left where it is
- *Verifies:* `test_a_game_kept_in_the_old_town_before_it_grew_wakes_by_the_same_building`,
  `test_a_game_kept_in_the_south_of_the_old_town_wakes_on_the_main_street_s_map`

### Requirement: The maps follow the town

The maps SHALL join as the real places do: the Humedal leads to Barrio del Puerto and the Puerto to
the old town; the Humedal SHALL NOT open on the old town. San Fernando SHALL lie east of Valleaguado, over
La Cañada, and the station north of the drove road. Whoever comes to La Cañada without the rival's
rematch won SHALL be stopped, from the station and from Valleaguado alike. A street drawn on past the rim of a map
with no way out there SHALL stop the player at the rim and say that it leaves the demo.

What stands higher than the walkers SHALL be drawn over them: a motorway bridge, a platform's canopy.
It SHALL thin out while it hides the player, and the marks of a fight are drawn over it.

#### Scenario: under the bridge
- **WHEN** the player walks under the motorway on the plain of Meco **THEN** the bridge is over them and is seen through, and it is whole again once they are past
- *Verifies:* `test_a_bridge_hangs_over_the_walkers_and_thins_out_over_the_player`

#### Scenario: open country
- **WHEN** the plain's edge is looked past, corners too **THEN** the wheat goes on, and it cannot be walked into
- *Verifies:* `test_ripe_wheat_carries_on_to_the_horizon_and_nobody_walks_into_it`

The towns SHALL be told by what they have in reality. In Coslada: a pine wood with paths of
pale gravel round a reedy lagoon with a dry rim, crossed on boards past a bird hide and a storks' nest, in the Humedal; the lake, the ringed olive tree and the velodrome of the Puerto; the round brick town hall
on a bare paved square, with its church and its glass station, in the Casco; the Woman, a
bronze that comes out of the ground from the waist up, on the roundabout met first on leaving the Casco, and a lake crossed by a wooden deck in Valleaguado; the station called San Fernando and the old
station house in its quarter, whose bridge leaves to the east. A game kept on any tile these maps had
before SHALL open on the same map, on free ground it can walk out from.

#### Scenario: a town's edge
- **WHEN** Torrejón's edge is looked past **THEN** its three maps are town, the centre has streets and flats to the west, the south and the east and country to the north, the east end has country to the east, and the roads out of an open side go on
- *Verifies:* `test_torrejon_has_streets_on_three_sides_and_country_north_and_its_east_end_has_country_east`, `test_the_roads_out_of_an_open_side_go_on`

#### Scenario: landmarks of other places
- **WHEN** Meco, the Cañada, the Albufera, the Isla del Colegio and the hill of Almodóvar are looked at **THEN** they have the brick church with its tall tower, the rock of the hospital, the back of a stand with nothing written on it, a small play castle, and a table of level terraces with a mast and a model glider beside the man who flies it
- *Verifies:* `test_what_each_place_is_told_by_stands_in_it`, `test_the_top_of_the_hill_is_climbed_by_its_path`, `test_the_glider_is_a_model_beside_the_man_who_flies_it_and_a_mast_stands_on_the_hill`

#### Scenario: Coslada at a glance
- **WHEN** the maps of Coslada are looked at **THEN** each has its landmarks, where they really are, nobody else has its town hall, and everybody, every sign and every find is reached and in sight
- **WHEN** a game was kept on a tile of theirs that is now a wall, water or a thing **THEN** it opens on the same map, on free ground it can walk out from, and on every other tile it does not move
- **WHEN** the player wants no fight **THEN** the ten trainers added there can be walked past, nobody asks for them, and all are under the first leader's level
- *Verifies:* `test_the_square_has_its_round_town_hall_and_its_own_paving`, `test_the_woman_looks_up_from_her_roundabout_west_of_the_library`,
  `test_the_humedal_lies_in_a_pine_wood_with_paths_of_pale_gravel`,
  `test_the_humedal_alone_fights_before_its_pine_wood`,
  `test_the_naturalario_stands_past_the_meadow_where_nobody_walks`,
  `test_the_lake_lies_between_the_library_and_the_shopping_centre_and_is_crossed_by_its_deck`,
  `test_the_station_is_shared_by_two_towns_and_the_bridge_leaves_to_the_east`,
  `test_the_wetland_is_a_dry_meadow_with_a_pool_and_rows_of_pines`,
  `test_the_lagoon_of_the_humedal_is_crossed_on_boards_past_the_hide_and_the_storks`,
  `test_the_dry_rim_of_the_lagoon_lies_round_its_water`,
  `test_everybody_everything_and_every_sign_of_coslada_is_reached_and_seen`,
  `test_a_game_kept_on_the_older_ground_of_coslada_goes_on_in_the_same_place`,
  `test_the_new_fights_can_be_walked_past_and_stay_under_the_first_leader`

#### Scenario: from the wetland to the old town
- **WHEN** the player leaves the Humedal for the town **THEN** the next map is Barrio del Puerto, and the old town comes after it
- *Verifies:* `test_the_way_from_the_wetland_to_the_old_town_goes_through_the_port_quarter`

#### Scenario: San Fernando, across the drove road
- **WHEN** the player leaves Valleaguado by its east rim or the station by its own **THEN** the next map is La Cañada, San Fernando comes after it, and the sheet of the Corredor draws them so
- **WHEN** the rematch is not won **THEN** the gold mark leads from Valleaguado to the station and neither way opens; once it is, the mark leads over La Cañada from both
- *Verifies:* `test_san_fernando_lies_beside_valleaguado_and_the_station_north_of_the_drove_road`,
  `test_the_mark_goes_to_the_station_for_the_rival_and_east_once_he_is_beaten`,
  `test_the_road_to_san_fernando_waits_for_the_rematch`

#### Scenario: a round walk through El Cerro
- **WHEN** the player has the first stamp **THEN** El Cerro joins Valleaguado to the Humedal, and the home town is a round walk
- **WHEN** they do not **THEN** El Cerro is entered and left by Valleaguado only, the path to the Humedal says what it asks for, and no mark points down it
- **WHEN** a game from before places were kept is opened **THEN** it is not given El Cerro as a place it has been to
- *Verifies:* `test_the_home_town_is_a_round_walk_once_the_first_stamp_is_won`,
  `test_nobody_new_goes_round_the_first_steps_by_the_pine_hill`,
  `test_the_atlas_shows_only_the_places_a_game_has_been_to`

#### Scenario: the ring closes with the ninth stamp
- **WHEN** a player with nine stamps follows the mark from Valleaguado **THEN** it leads over El Cerro and the Humedal to Vicálvaro and on to Vallecas
- **WHEN** they follow it from San Fernando **THEN** it leads down the river, by Mejorada and Rivas, which is one map fewer
- *Verifies:* `test_with_nine_stamps_the_mark_takes_the_ring_from_the_home_town_and_the_river_from_san_fernando`

#### Scenario: the palace of the storks
- **WHEN** the player leaves Alcalá by its west side **THEN** they come to the archbishops' palace over its square, with the wall south of it, a nest on every tower and an arch to walk through
- **WHEN** they walk the tall grass of the orchard **THEN** storks come out, at the levels of the town
- *Verifies:* `test_the_palace_stands_over_its_square_and_a_nest_on_every_tower_of_the_wall`,
  `test_the_storks_of_the_orchard_are_met_at_the_level_of_the_town`

#### Scenario: Velilla, off the river
- **WHEN** the player lands on the east bank of the Jarama below Mejorada **THEN** a path leads to Velilla de San Antonio, and in its lagoon bites a creature met in no other water or grass
- **WHEN** Velilla is walked **THEN** streets with a library, an auditorium and houses lie east and south of its square, the river is still its only way out, its new trainers fight at its levels for a tenth, and a game kept in the old town wakes on the same spot
- *Verifies:* `test_velilla_is_reached_by_boat_and_its_lagoon_holds_what_no_other_water_does`,
  `test_velilla_has_its_streets_east_and_south_of_the_square_and_still_only_the_river_leads_there`

#### Scenario: fights off the road
- **WHEN** a trainer of El Cerro, the palace or Velilla is beaten **THEN** they pay a tenth, and their team is within the levels of their map
- *Verifies:* `test_whoever_was_added_off_the_road_pays_a_tenth_within_the_levels_of_the_place`

#### Scenario: a railway to walk under
- **WHEN** the player walks into Valleaguado from the old town, along the cycle lane by the Torote or down the south road of the lagoons **THEN** the railway goes over them on its bridge and is seen through
- *Verifies:* `test_the_railway_crosses_over_the_road_where_the_towns_change_side_of_it`

#### Scenario: neighbours with no way on foot
- **WHEN** the player reads the signpost by Alcalá's station, at the top of the gullies or by the iron bridge of Rivas **THEN** it points to Meco, Anchuelo and Arganda
- *Verifies:* `test_a_signpost_tells_the_way_to_each_neighbour_that_has_no_map_or_no_road`

#### Scenario: a street that joins two maps
- **WHEN** the player walks out by any lane or pavement of a street that has a way out **THEN** they reach the next map on the same line
- *Verifies:* `test_a_street_with_a_way_out_lets_the_player_out_by_its_whole_width`

#### Scenario: a street that leaves the demo
- **WHEN** the player walks south along the drove road of La Cañada to the rim **THEN** they stop one tile short and are told why
- *Verifies:* `test_a_street_that_leaves_the_map_with_no_way_out_stops_the_player_and_says_so`

### Requirement: A name on the Lillostela, picked and never typed

The player SHALL be asked for a name once, at the end of the Way before the Lillostela is shown, and
SHALL be able to change it from the pass once the Lillostela is won. The name is picked from a fixed
list, or none; there is nowhere to type. A button in reach of a finger and of a controller, and back,
SHALL close the list with the name as it was. No name of the list is borne by anybody in the game or is a
word of it. The Lillostela SHALL be made out to the name picked, which fits its band, and to nobody in
particular with none. The name is kept in the save; a save without one, or with a name that is not of
the list, opens with none and loses nothing. The pass SHALL count the diplomas won on the board of trials.

#### Scenario: the list and the save
- **WHEN** the names are looked at **THEN** none is anybody's name or a word of the game in either language, a name picked is kept, a name not of the list is not taken, and a game saved before there were names opens whole with none
- *Verifies:* `test_the_names_for_the_lillostela_are_a_list_nobody_in_the_game_bears`

#### Scenario: on the sheet and from the pass
- **WHEN** the Lillostela is shown with no name **THEN** it says what it always said; with the longest name, for either hero, the line fits its band
- **WHEN** the holder of the Lillostela opens the pass **THEN** a button leads to the names, which are buttons with nothing to type in, the one picked is written in the save and on the pass; without the Lillostela there is no such button
- **WHEN** the Last Stage is won **THEN** a name is picked before the Lillostela is shown
- **WHEN** the list is closed by its button or by back **THEN** the name stays as it was, and at the end of the Way the Lillostela is made out to nobody in particular
- *Verifies:* `test_the_lillostela_is_made_out_to_the_name_picked_and_the_longest_fits`,
  `test_a_name_is_picked_from_the_pass_and_never_typed`, `test_the_list_of_names_has_a_button_that_closes_it`,
  `test_the_names_asked_at_the_end_of_the_way_may_be_closed_by_button_or_by_back`, `test_the_way_ends_under_the_clock_with_the_lillostela`

#### Scenario: diplomas on the pass
- **WHEN** no trial is won **THEN** the pass shows no diplomas; with two won it counts two of all
- *Verifies:* `test_the_pass_counts_the_diplomas`

### Requirement: The special trainers come back after the Lillostela

Once the Lillostela is won, each of the special trainers SHALL fight again in their usual place, with
a team of six in place of the four they had: their star in its last form, using its own technique in
one of two written plans, of which each fight brings one. Their levels SHALL follow the rematch rule in
place of the stamp rule: the star one level under the player's best creature, the rest keeping their
distance to it, and nobody under the level written. The fight is a leader's. Losing SHALL cost nothing:
the game stays where it stood, healed. Winning SHALL pay coins and polish that trainer's pin, which the
pass counts; whoever had never beaten that trainer SHALL also get the first pin and what the first win
gives. Before the Lillostela nothing of this shows: they bring the team they always had. The day's
rematch with one of them SHALL bring the six once they have come back.

No line of creatures (a creature and all it grows into) SHALL be carried by two of the special
trainers and the friends of the friendlies, in the four a child first brings, the six they come
back with, their mounts at the Jousts, a friend's five or the star any of them hands over: who meets
them all meets a different team each time. One exception: three of Ruth's five (the milestone,
the espadrille and the boulder) and two of Alberto from the Archive's (the book and the hovering kestrel) are also in a child's
comeback or mount, never in a child's first four; his Siestal is of the line of two of the manager's; and his grown Grafitón is
the one last form whose first form a child, Gabriel, brings small to a first fight. Nobody else has such an exception. The captain of the Big Match, the cousins and the champion
are outside this rule.

The sixth, who waits in Meco, SHALL open his first fight with the rag rabbit he sleeps with, which is
its king by the time the fight stands at a level where it has grown, and SHALL come back with that
king as the last of his six, with its own technique in both plans; the first creature he always had
stays in both teams as one more.

#### Scenario: the teams that come back
- **WHEN** the teams are read **THEN** there is one for every special trainer of the maps, in the maps' order, and each has six, ends in the last form of the line that trainer always had, shared with nobody, with two different plans that both use its own technique and that it can use at the level written; a player at the highest level meets the star one level under
- **WHEN** the teams they first bring, the teams that come back, the mounts of the Jousts, the friends' teams and the stars are read together **THEN** no line of creatures is in the hands of two of them but for those of the two of Alcalá named above, of which no child brings to a first fight more than Gabriel's small Garabato, the rabbit's line is on nobody's bench but its owner's, and the hare of the fields is on nobody's
- **WHEN** the sixth's teams are read **THEN** the rag rabbit opens his first fight, grown into its king with seven stamps, and the king closes the six he comes back with
- **WHEN** the fourth of Coslada, never beaten, is beaten after the Lillostela **THEN** she brought six with her rabbit in its last form and its own technique, one level under the player's best, and the first pin, the polished pin and her present are given, and the pass counts her among those to meet
- *Verifies:* `test_the_gang_come_back_with_six_their_star_in_its_last_form_and_two_plans`,
  `test_the_rabbit_is_one_child_s_star_and_on_nobody_else_s_bench`,
  `test_no_line_of_creatures_is_carried_by_two_of_the_children_and_the_friends`,
  `test_dudurrey_rides_first_in_arturo_s_last_bout_and_the_rabbit_is_in_his_fights_in_meco`,
  `test_the_fourth_of_coslada_comes_back_with_six_and_her_rabbit_in_its_last_form`

#### Scenario: the fight, its pin and what a first win gives
- **WHEN** one of them already beaten is spoken to after the Lillostela **THEN** six come, as a leader's fight, and winning pays, sets the polished pin in the saved game and on the pass, and gives no second first-win present
- **WHEN** one never beaten is beaten after the Lillostela **THEN** the first pin, the polished pin, the thing and the creature a first win gives are all given
- **WHEN** the fight is lost **THEN** no pin is set, no coin is lost, and the team stands healed where it was; and without the Lillostela the team of four comes
- *Verifies:* `test_after_the_lillostela_one_of_the_gang_fights_with_six_and_polishes_the_pin`,
  `test_whoever_never_beat_one_of_the_gang_still_gets_the_first_win_s_gifts`,
  `test_losing_to_one_of_the_gang_come_back_costs_nothing_and_before_the_lillostela_nothing_changes`


### Requirement: Friendlies with six friends after the Lillostela

Once the Lillostela is won, six friends who stand on the maps for other business (the manager in the
Casco, the one by the car on the hump, the mayor of Villanueva, the one who deals in the park, and the two of the museum and the archive of Alcalá) SHALL
each ask for a friendly before anything else when spoken to, until one is won that day. Each brings
four creatures of their own, all last forms, and a fifth, a last form with its own technique, their
star, of lines no other of the six carries but for the Siestal of the archive, each fighting to a plan of its own, all five two
levels over the player's best, nobody under the level written nor past the highest. The fight is a leader's, in the street. No coin SHALL be asked for, staked or paid.
Losing SHALL cost nothing: the game stays where it stood, healed, and the friendly can be asked for
again the same day. Said no, the friend goes on with their usual business in the same talk. Before
the Lillostela, and while the one who deals is held in Meco, nothing of this shows.

#### Scenario: the six and their teams
- **WHEN** the teams are read **THEN** there are six friends with four last forms and their star each, no line in two teams but for that Siestal, the creatures written at any height and each with a plan it knows, all five two levels over the player's best and nobody under the level written, and each has lines to ask twice, for a friendly lost and for one won, in both languages
- *Verifies:* `test_the_friends_have_four_of_their_own_and_their_star_for_a_friendly_at_the_player_s_height`

#### Scenario: a friendly a day
- **WHEN** one of them is spoken to with the Lillostela won and the friendly is won **THEN** the four fought as a leader's team at the player's height, the day is kept, no coin changed hands, the same day they only say their usual lines, and the day after they ask again
- **WHEN** the friendly is lost **THEN** the day is not spent, the team is healed where it stood and no coin is lost
- **WHEN** the Lillostela is not won, or the one who deals is held in Meco **THEN** nobody asks for a friendly
- *Verifies:* `test_a_friend_asks_for_a_friendly_a_day_that_pays_no_coin_and_costs_nothing_lost`,
  `test_no_friendly_is_asked_before_the_lillostela_nor_of_the_one_held_in_meco`


### Requirement: A star handed over once

Eight people SHALL each hand over, once, a creature of one form that only they carry, at level 40: three
of the special trainers when their comeback is won, four of the friends when a friendly of theirs is
won (the star of the two of Alcalá is the creature of their errand, and is not given again), and the captain of the Big Match once the match is won. A ninth, the princess of the Port, SHALL
hand over when her comeback is won the first form of her rabbit's line of two, at a level under the
one it grows at, so that both of its pages are had. It SHALL be given in the same talk as
that win, or, to a game that had already won it, the next time that person is spoken to, before
anything else they say. It joins the team, or the box when the team is full, and is counted as owned.
Who gives which is one list, and one more is one more row in it.

#### Scenario: given once, also to a game past the moment
- **WHEN** the list is read **THEN** eight give one of one form each, with its page among the last and words for it in both languages; a child beaten since coming back, a friend beaten in a friendly and the captain with the match won have theirs to give, and nobody else
- **WHEN** a game that had already beaten one of them speaks to them with a full team **THEN** the creature goes to the box at level 40, is counted as owned and is not given again
- **WHEN** a friend's first friendly is won **THEN** the star is handed over in that talk and joins the team
- **WHEN** the Big Match is won with a full team **THEN** the captain hands his own over in that talk and it goes to the box
- **WHEN** the princess of the Port is beaten after the Lillostela **THEN** she hands over a small rabbit under the level it grows at, once, in her own words in both languages; a game that had already beaten her gets it at the next talk
- *Verifies:* `test_a_star_is_handed_over_once_by_whoever_was_already_beaten_and_goes_to_the_box_of_a_full_team`,
  `test_beaten_after_the_lillostela_she_hands_over_a_small_one_once`,
  `test_a_game_that_had_already_beaten_her_gets_it_at_the_next_talk`,
  `test_a_friend_asks_for_a_friendly_a_day_that_pays_no_coin_and_costs_nothing_lost`,
  `test_the_big_match_is_played_at_meco_against_javi_alone_and_pays_once`

### Requirement: The road east of Meco

The street that leaves Meco to the east SHALL stay shut for the whole story and open once the Lillostela
is won: until then whoever steps on it is told why and stays, and the guard who stands beside it
says the same; from then on the way is walked and he has other words. Past it there SHALL be three places in a row, each leading only to its neighbours: the
tractor track, Villanueva de la Torre and Alovera. The track is dry, with no water and no ford; its
landmark is a hump of the track's own earth, ten tiles long and from verge to verge, with a small blue
car resting on its crest and Alberto, whose car it is, standing under it; the way round is one tile
wide along its foot. Villanueva has its church, its town hall, a
roundabout with a winged statue, a shop, a vet, and Pablo, the mayor, who talks and does not fight, at
the door of a chalet painted blue, white and red under a flag of the same three. In Villanueva the way to Alovera leaves by the east, north of the square, and comes into Alovera by its west; the road east, which is
Azuqueca's, SHALL be shut with a notice until Alovera has been walked into, and asks for no stamp. In Alovera the lane
south is open, the combine that stood across it pushed into the wheat beside it, and it leads to Azuqueca with nothing asked; the fenced works of a beach lie beside that lane with a bather already saving a place at the fence, somebody beside
each says why, and no tile of any rim without a way out can be stood on. No way out of these places SHALL name a map that
does not exist.

Past them there SHALL be Azuqueca de Henares and, south of it, its bird ponds. Azuqueca is known at
first sight: the church with its tower, its porch of five arches and the palm before it; the town hall
south-west of it; the church that was moved stone by stone on the west side, with the stone ball of
its roundabout; the hermitage in its park beside the lane from Alovera; the three pencils of the park;
the bandstand; in the park of the north, north of the church and a little west, a wooden play ship eight tiles long on its sand, with a lookout at its foot who has seen the wheat move and does not say what moves it; the station, where Lejanías stops, on the town's side of a railway that crosses the
whole map and is walked over only by a footbridge, with steps down on each side of the rails and the standing train clear of it; and the glassworks with its four chimneys beyond the tracks. None of these pictures is cut by an
edge of the map. The ponds are two large and two small with straight banks, round islets and birds of
four kinds, the plant's three round tanks fenced on the west, the river down the east and round the
south, and a hide. The road on to Guadalajara SHALL be shut by a float of the parade that fills the
end of the main street, with its builder beside it and a sign. The path up the river is open: the
nest that lay across it lies beside it, the birdwatcher still whispers, and the path leads to the old
bridge of Guadalajara with nothing asked. There is no map of the beach.

Up the river there SHALL be the old bridge of Guadalajara: a river that runs the whole height of the
map and that nobody wades, crossed only by a deck eleven tiles long whose face of unequal arches lies
on the water under it; on the west bank the station where the line ends, with a train on it, and the
road to Azuqueca, which lets nobody out and says why; on the town bank, downstream, a small zoo of two
paddocks with deer and mouflons that is walked round and only looked at. Its keeper and a visitor who
counts steps joke about places where creatures are caught by the step; they name no other game, nothing
is caught, sold or counted there, and no animal is named that is not in a paddock. What is wild here is
between levels 48 and 51 and those who fight carry up to 52.

Uphill from the bridge there SHALL be the old town of Guadalajara in two maps. The north one is entered
at its north edge west of the palace: the palace of the diamond points at the top left with its door
left of the middle, the town hall below it on the main square with its painted houses, Santiago and the
palace that is a school east of the square, the tower of the wall with its little bridge and the brick
church just west of it on a little square of its own, the market and the library's palace on its square. It is larger than any village of
the road. The main street leaves it by the south edge into the second map, where it runs between rows
of houses past the church of El Carmen and the little garden of the sea god, with San Nicolás on its
east side, to the south square, five rows deep north of the half church, which is turned to face south, and the park with the white
bandstand, from which the promenade of San Roque is reached. The town is paved and climbs by lines of
steps; in the north map grass is kept to its two ravines and the castle's bank, and tall grass to the
ravines alone, the west one five tiles wide; in the south map the only grass is the park's and nothing
is wild. Nobody walks where a building's picture would cover them. A resident names the eight things of
the town. The palace door leads to its courtyard, a room longer than wide with eight columns down each
long side, where a storyteller tells the battle of the
kitchen and never reaches the end: "El final está en el libro. El libro está en Hita." Nothing said in
the courtyard names what ends the tale. The street leaves the town by its east edge for the countryside,
past a stage set beside it for a rehearsal, with its director and a sign. That way SHALL open only for a
game that has walked into the courtyard; before, stepping on it tells where the tale is told and puts the
player back, and the director says the same. The town gives no
stamp; what is wild is between 48 and 51 and those who fight carry up to 52.

East of the town there SHALL be the promenade of San Roque, a dead end whose only way is back west:
a park with a hermitage, pools and a block playground to the north, and to the south a walled garden
with the pantheon among four cypresses. The pantheon is seen from outside only: nobody goes in, no
door of it opens, and neither its signs nor its gardener say who it was built for or what it holds.

East of the old town there SHALL be the countryside, one map entered by its west edge low down and left
by its north edge right of the middle: a road through cereal nobody walks into, past the church of the
bell-gable between two pines with its bronze plaiter, two fingerposts to the east and one to the west, a
few plain roofs east of the road, one bridge over the stream in the upper half, the monastery in its
poplars west of the road on the far bank, and the climb. Beyond the top of the map rise the table hill
on the left and, taller, the pointed hill with its village on the right. Past the bridge the wheat SHALL
part once for whoever walks by: a broad line climbs between the two hills and closes, and its wake stays
pressed on the field. Nothing names what parted it and no creature comes of it there: what parted it lives in no grass. One of the children is
met at the bridge until the lists open, on the way and not to be fought. What is wild is between 49 and 52, and no bird of the
steppe is claimed for this road. Two things stand in
the way of a small prize and of nothing else: straw bales across the west end of the monastery's lane, moved
by earth or fire, and, in Hita, the dark of the back room of the one cave that is walked into, lit by
what lights the crypt's. Each is opened by a creature caught on the way, as it is caught; the cave keeps
things cool and holds nothing else.

North of it there SHALL be Hita, the end of the road: the hill rises beyond the top of the map, its
summit drawn north-east of the square; under it a slope with tall grass, a cut bank of red clay with three
cave doors, a lane of plain houses, and the upper square with the town hall, the brick house of the
book, the roofless church with its one arch and the church with the tower at its left end. A parapet
with steps divides it from the lower square, which has one tree and a small fountain and falls to the
gate of the wall at its south-west corner: an arch between two feet, walked through. Outside the gate
stand the pillory and the trough, and below the wall, to the south-east, the lists: a ring of sand
inside a red barrier, stone steps on the north side only, a white warrior at the entrance, a quintain
in a corner. The road passes outside the west wall and goes on north with no way out. Somebody heals
and somebody sells. The book SHALL be read in its house, a room that leads only back to Hita: its last
page tells the battle of the kitchen, pots for helmets and pans for shields, the leek, the prawns of
the Henares and the whale that ends it with a hug. The keeper of the book stands on the sand of the
lists, where the Frying Pan Jousts are held; she neither fights nor sells, nothing she or the lists'
sign says reads as unfinished or put off, no Wayfarer's place is there, and the Wayfarers are still three. No line of Hita names a festival, a
season of fasting, drink or a love story. What has no photograph is plain and its sign says nothing of
its look.
Something is found in its garden. What is wild is between 49 and 52 and those who fight carry up to 52.

The wheat that moves without wind SHALL leave traces all along the road, in places that were there
before, and nothing but traces: a furrow one tile wide across the track, laid on the ground and walked
over, with a second line in pen on the hump's sign; the one report the retired guard of Villanueva never
filed and a line more on the sign of the winged statue, which says nothing of which way the real one
looks; a hollow in the sand of Alovera's beach works, told by a post outside its fence, and one line more from the
explorer once she has been beaten; one wake of pressed wheat that runs out of Azuqueca by its edge over
a field nobody walks, a witness and a sign at the field's edge; a line in the logbook of the hide, and,
in the river's reeds by the ponds' north way out, a back that shows once, all of it in the water, and is gone; nobody leaves by
that way without coming near it. The guard of Meco, once the
Lillostela is held and not before, has heard that the stamps over there are ribbons. No other of these
words names ribbons, and none names a whale, the lists or their town; none is taken back later, since
each tells of something that happened. What shows once, by the hide and between the two hills, SHALL no
longer show to a game the whale has joined. No creature comes with any of it: what parts the wheat
lives in no grass. The one tile that changes for a trace is the post of the hollow, and a game kept
on it SHALL wake beside it.

From the Lillostela until the lists of Hita open, each of the seven children SHALL be seen once on the
road, only to be spoken to: one at the east end of Meco with his back to whoever comes, facing the
wheat, who goes once Villanueva has been entered; one below the hump and off the way round it, one by the roundabout of the
statue, one at the fence of the beach works, one by the hide, one before the palace of the points, one
on the little bridge, whose legend she tells as hearsay, and the one at the stream's bridge. None of
them fights, pays, gives or is counted among the trainers there, each keeps the fight at home, and each
stands on a tile where nobody arrives, shuts no way and is hidden by no picture. A game kept on a tile
where one of them now stands SHALL wake beside them, and where it was when they are not there.

Nobody on the road gives a stamp and the highest level stays as it was: what is wild on the track is
between levels 44 and 46, and those who fight carry between 45 and 49 and pay a tenth. In Azuqueca
and its ponds those who fight carry between 49 and 52, a little above the end of the Way and well
under the highest level, which stays at 60; what is wild in the ponds is between 47 and 50. Nothing is wild
in the three towns. The five places have a sheet of their own on the map, and once Luisín's house has
been seen the goal SHALL name Villanueva until it has been walked into, then Alovera, then Azuqueca
and then its ponds, the old bridge, the old town, its main street and the promenade, each until it has.
In Alovera the square SHALL lie between the church's arcade and the town hall, with the fountain in it.
Meco SHALL have a street of three pairs of twin houses along its south, none of which opens, and one sign
for them.

#### Scenario: the way opens with the ending
- **WHEN** the way out of Meco is read with nine stamps and the night watchman beaten **THEN** it is shut and nobody is sent east; with the Lillostela won it is open, the map gives the way to Alovera and back through the track and Villanueva, and its notice exists in both languages
- **WHEN** the guard of Meco is read **THEN** he is always there, beside the way and never on it, the tile before the way is free, and he has other words once the Lillostela is won, in both languages
- **WHEN** the player steps on the way in the game with nine stamps **THEN** the notice is told and the player is put back; with the Lillostela the goal names Villanueva, the way leads to the track, the track to Villanueva and Villanueva to Alovera, and having walked into Villanueva the goal moves on
- *Verifies:* `test_the_street_east_of_meco_sends_back_until_the_lillostela_and_then_leads_on`,
  `test_the_road_east_opens_once_the_story_is_won_and_not_a_step_before`,
  `test_the_guard_of_meco_stands_beside_the_way_and_says_another_thing_once_it_opens`

#### Scenario: the estate of Meco
- **WHEN** Meco is read **THEN** three pictures of twin houses stand south of the old town, a paved street runs before every one of their doors, none of the doors is a way out, and one sign names the estate and can be read from the street
- *Verifies:* `test_meco_has_a_street_of_twin_houses_along_its_south_and_one_sign_for_them`

#### Scenario: every way of the road and where it ends
- **WHEN** the ways of the six maps are read **THEN** each leads to a map that exists, lands on open ground that is not another way out, and is answered by a way back; Villanueva's way to Alovera is on its east rim, north of the square, and the two tiles of the road east further south lead to Azuqueca once Alovera has been seen, with their notice, no stamp, and a sign that names the road
- **WHEN** Alovera is walked from its ways in **THEN** it leads back to Villanueva and on to Azuqueca with nothing asked, nobody can stand on the sand of the works, the combine stands off the lane and the lane is walked to the map's edge, no rim tile without a way out is reached in any of the five, and the worker, the farmer and their two signs can be reached
- *Verifies:* `test_every_way_of_the_road_lands_on_open_ground_and_leads_back`,
  `test_alovera_has_its_works_fenced_and_its_lane_open_and_no_rim_of_the_road_can_be_stood_on`

#### Scenario: houses on the empty lots
- **WHEN** Alovera, Azuqueca and Mejorada are read **THEN** each new house stands where its picture is, its door is walked up to, and no way out, person, sign or find of the town is shut by it
- **WHEN** a new neighbour of those towns or of Villanueva is spoken to **THEN** they only talk, twice, in both languages
- **WHEN** the houses of the towns are counted **THEN** the bigger town has more: Azuqueca, Paracuellos, Mejorada, Meco, Alovera, Velilla, Villanueva, in that order, and Villanueva has as many neighbours as Los Santos
- **WHEN** Mejorada is left for the river **THEN** the way starts at the new south edge, past a street of houses, still asks for the boat, and the way back lands beside it; a game kept on any tile of the old town wakes on ground with a way out
- **WHEN** the maps of the road east are read **THEN** nobody, no sign and no find stands behind a lamp, under a tree's crown or under the wood that closes the map
- *Verifies:* `test_the_new_houses_stand_on_their_lots_with_a_door_that_is_walked_up_to`,
  `test_the_new_neighbours_are_reached_and_speak_twice_in_both_languages`,
  `test_no_way_person_sign_or_find_of_the_old_towns_is_shut_by_a_new_house`,
  `test_the_bigger_town_has_more_houses`,
  `test_mejorada_ends_in_a_street_before_the_river_and_the_way_to_it_starts_at_the_new_edge`,
  `test_nobody_sign_or_find_of_the_road_east_stands_behind_a_tree_or_a_lamp`

#### Scenario: what is in the way on the road east
- **WHEN** Alovera, Azuqueca and Guadalajara are read **THEN** each has one thing in the way that yields to an element and names no technique: sand blown against a beach hut to wind, the bank the play ship sits on to water, a stuck door between the palace and the old wall to metal or rock; each has its four lines in both languages and a drawn picture
- **WHEN** none of the three is opened **THEN** every person, sign, way out and other find of its town is still reached, and only a small prize of food and drink waits behind it, which its words name
- **WHEN** one is walked up to with a creature of the tall grass that brings its element, as it is caught **THEN** it opens, breath is paid, it is gone, the prize is taken and the saved game keeps it open; one that has not grown opens nothing
- **WHEN** the creatures caught before the road east are tried as they are caught **THEN** more than one of them opens each
- *Verifies:* `test_what_is_in_the_way_on_the_road_east_opens_for_its_element_and_hides_only_a_small_prize`,
  `test_what_is_in_the_way_on_the_road_east_yields_to_creatures_caught_before_it`

#### Scenario: Azuqueca and its ponds
- **WHEN** Azuqueca is read **THEN** its church, town hall, moved church, hermitage, station, glassworks and bandstand have their pictures, each whole under the top of the map and before its east edge; the town hall is south-west of the church and the moved church west of and below the town hall; the railway crosses the whole map with the station on the town's side and the glassworks beyond; the rails are crossed on four tiles only, all under the one footbridge, whose steps come down on each side and which the standing train does not touch; the palm, the pencils and the stone ball are there; and the train sells a ticket to it only once it has been walked into
- **WHEN** the ways on are read **THEN** Azuqueca leads to Villanueva, Alovera and the ponds, the ponds back and on to the old bridge with nothing asked, there is no map of the beach, the float stands from the end of the main street to the edge and nobody walks through it or leaves by the east, the nest lies off the river path and the path is walked to the map's edge, and beside each there is somebody who does not fight, can be asked, has more to say a second time in both languages, and a sign; every line of the birdwatcher is a whisper
- **WHEN** the old bridge is read **THEN** the river or the deck over it is in every row and no tile of water is stood on, the deck is twenty-two tiles that are all walked, its one face is laid from the deck's south side and for five rows below the deck there is water under its whole length but the last tile, where the town wall stands, the station is west of the deck, the animals of the zoo stand east of the deck's west end and south of it where nobody walks, the first ways lead to the ponds, nobody reaches the west edge and a sign says why, the line's last halt is here and sells a ticket only once walked into, a train stands on the line, and what is wild is between 48 and 51
- **WHEN** the old town is read **THEN** both ways from the bridge are on the north edge west of the palace, the palace is in the top third and the left half with the town hall under it, its door is the fourth tile of eleven and leads to the courtyard, the brick church a few steps west of the tower of the wall, the two towers, the ruins, the houses of the main square in a line with the town hall, the market, the apse, the brick palace, Santiago east and a little north of the square with the palace that is a school beside it, and the library's palace stand in the town with the little bridge where the street crosses the ravine, the main street leaves by the south edge, the map holds at least 1600 tiles, the resident does not fight and names the eight in both languages, what is wild is between 48 and 51 and there is no stamp
- **WHEN** the old town's ground is read **THEN** tall grass grows only in the west ravine and in the one under the little bridge, grass only there and on the castle's bank, the west ravine is five tiles wide, the picture of its roofs, steps and ravine walls is laid on it, and in the main street's map there is no tall grass, no grass but the park's and nothing wild
- **WHEN** the main street's map is read **THEN** its ways lead back to the north map, where the street left it, and east to San Roque, at least eight house fronts stand on both sides of the street, the half church closes the south at its height behind a square five rows deep, the little garden comes before it with San Nicolás on its east side, the park is east of the square, El Carmen, the two fountains and the old gate stand there, and in neither map is a walked tile covered by a building's picture
- **WHEN** the courtyard is read **THEN** it is a room longer than wide that leads only back to the town, eight columns stand down each long side, the storyteller only tells, his tale has hens, pots, a leek and prawns from the Henares in both languages, both times he ends on the book that is in Hita, and no line of the room names what ends the tale
- **WHEN** the way to the countryside is read **THEN** the stage reaches the map's edge and stands north of the street, the street leaves by two tiles of the east edge that ask for the courtyard to have been walked into and for no stamp, the Lillostela alone does not open them, the map sends nobody to Hita before that nor from a game that has not ended the Way, no train stops past Guadalajara, nobody walks through the stage or out by the east but by a way, and the director by it does not fight, sends to the tale and has other words once the way is open, in both languages
- **WHEN** the countryside is read **THEN** it leads back to the old town by the west and on to Hita by the north, right of the middle, with nothing asked; every way of the three maps lands on open ground that is not another way and has its way back; no rim tile without a way is walked; the stream is in the upper half and crossed on two tiles under the bridge's picture; the monastery is west of the road on the north bank with its front walked up to and no door; poplars line the stream; two plain houses stand east of the road on the south bank; the church stands in the lower third between two pines; the hills' picture rises from the top row and the screen climbs to it
- **WHEN** the wheat of the countryside is read **THEN** one thing shows once in wheat nobody walks, past the bridge and near enough to the road, with words in both languages that name no whale; its wake lies on the field; the child at the bridge only talks and keeps the fight at home; and what parted the wheat lives in no grass
- **WHEN** Hita is read **THEN** the hill's picture rises from the top row over the middle of the map, the gate stands among the walkers with two feet and two tiles walked through in the west third and below the fountain, a parapet with steps lies between the two squares, the town hall is north-west of the fountain, the house of the book north-east, the roofless church east of it and the church of the tower east of that, the lists lie below and east of the gate with more than forty tiles of sand all walked, steps on their north side only and their barrier round them, the pillory, the trough, the warrior, the quintain and the tilt stand there, three cave doors are in the bank, nobody walks behind a building, and somebody heals and somebody sells
- **WHEN** the book is read **THEN** its house's own door leads to a room that leads only back, the last page has the kitchen, pots, pans, the leek, the prawns, the Henares, the whale and the hug in both languages, and no sign of Hita or of the room, nor the guide or the keeper, names a festival, a fast, drink, a love story or a cellar
- **WHEN** the lists are read **THEN** the keeper stands on the sand, has a portrait, neither fights nor sells, says nothing in either language, whatever the player lacks, that reads as shut, unfinished or put off to another day, the quintain's sign is the one written, no legend is fought there and the Wayfarers are three
- **WHEN** the bales of the countryside and the dark room of Hita's cave are read **THEN** each can be faced, every person, sign and way out is reached with it still shut, only its prize lies behind it, a creature wild on the road east opens it at the level it is met, it asks for no species' own technique, and its four lines are in both languages with no word of wine in the cave's
- **WHEN** the people of the two places are read **THEN** each stands alone on a tile, can be spoken to, is not behind a roof, has a name and, unless fighting, healing or selling, something more to say a second time, in both languages; every sign can be read and is not behind a roof; what is found can be reached; those who fight are trainers of the road, carry creatures that exist between 49 and 52 and give something; and the signs of the cave doors and of the few houses by the bridge say nothing of their look, no hermitage is there, and no sign claims a reserve, a bustard or a stork
- **WHEN** San Roque is read **THEN** its two ways lead back to the main street's map by the west, no tile of the pantheon is walked or is a way, the tile before its steps is walked, there are four cypresses, one thing is found south of the pantheon's north side where it can be reached, the pantheon's signs and gardener name no dead, tomb, crypt or title in either language, and what is wild is between 49 and 52
- **WHEN** the zoo's people and signs are read **THEN** they only talk, nothing to catch with is found there, and in both languages no line names another game, its things, or an animal that is not in a paddock
- **WHEN** the ponds are read **THEN** islets lie in the water, birds of four kinds stand there, three round tanks stand on the west behind the fence, the hide is there, the river runs down the east side and round the south, and one sign names the four ponds together
- **WHEN** the wheat is read **THEN** one wake lies on wheat that nobody walks and reaches the map's edge, the witness stands at the field's edge and does not fight, his sign and the hide's logbook are there in both languages, one thing is glimpsed before the city, by the hide, and what parted the wheat lives in no grass
- **WHEN** the park of the north is read **THEN** the ship is eight tiles long, whole under the top of the map, north and a little west of the church, throws no wall's shade, has sand that is walked along its whole foot, a lookout there who does not fight and a sign, and neither names what moves the wheat in either language
- *Verifies:* `test_the_old_bridge_joins_the_station_bank_to_the_town_bank_over_a_river_nobody_wades`,
  `test_the_old_town_is_entered_by_the_north_and_shows_the_palace_first_and_the_rest_a_resident_names`,
  `test_the_old_town_is_paved_and_keeps_its_grass_to_the_ravines_the_bank_and_the_park`,
  `test_the_main_street_runs_between_house_rows_to_the_south_square_and_its_park`,
  `test_the_storyteller_of_the_courtyard_never_reaches_the_end_and_sends_to_hita`,
  `test_the_stage_stands_beside_the_street_that_leaves_for_the_countryside`,
  `test_the_way_to_the_countryside_opens_once_the_tale_has_been_heard`,
  `test_the_countryside_lies_between_the_old_town_and_hita_and_leads_to_both`,
  `test_the_stream_is_crossed_by_one_bridge_in_the_upper_third_with_the_monastery_beyond_it`,
  `test_the_wheat_parts_once_more_between_the_two_hills`,
  `test_hita_is_known_by_its_hill_its_gate_its_square_its_ruin_and_its_lists`,
  `test_the_book_is_read_in_its_house_and_tells_only_the_battle_of_the_kitchen`,
  `test_the_keeper_of_the_lists_neither_fights_nor_sells_and_every_word_of_hers_reads_as_whole`,
  `test_everybody_in_the_countryside_and_in_hita_can_be_reached_and_speaks_both_languages`,
  `test_the_bales_and_the_dark_room_hide_a_small_prize_and_nothing_of_the_story`,
  `test_what_has_no_photograph_says_nothing_of_its_look`,
  `test_the_promenade_ends_at_the_pantheon_which_is_only_seen_from_its_garden`,
  `test_the_zoo_is_only_looked_at_and_its_people_say_so_without_naming_any_other_game`,
  `test_the_park_of_the_north_has_a_ship_on_dry_land_and_a_lookout_who_has_seen_the_wheat_move`,
  `test_azuqueca_is_known_at_first_sight_and_none_of_it_is_cut_by_the_edge`,
  `test_the_road_on_from_azuqueca_is_shut_by_a_float_and_the_river_path_is_open_past_its_nest`,
  `test_the_ponds_have_straight_banks_round_islets_the_plant_to_the_west_and_the_river_east_and_south`,
  `test_the_wheat_that_moves_without_wind_leaves_one_wake_a_witness_and_a_line_in_a_logbook`

#### Scenario: the traces of what moves the wheat
- **WHEN** the track is read **THEN** one piece lies on its ground, one tile wide, from the wheat across the verge and the whole track, nothing stands on it and the track is walked as before
- **WHEN** the beach works are read **THEN** a hollow lies on their sand only, its words are on a post of their own right outside the fence, in both languages, read from two sides with everybody and every find still reached, and a game kept where the post stands wakes beside it
- **WHEN** the new words are read **THEN** each is in both languages, the guard's line of ribbons is said only with the Lillostela, the pen line, the report, the statue's line and the explorer's are the ones written, and no other names a whale, the lists, their town or ribbons
- **WHEN** the ponds are read **THEN** one thing shows once where nobody walks, with reeds beside it, near the tile before each way out to the north and not on top of those ways, and it and the one between the two hills are kept from a game the whale has joined
- **WHEN** a game the whale has joined comes near either **THEN** nothing shows and nothing is noted; after the hug and before it joins, it shows
- **WHEN** the back shows to a player about to leave by the north, on a phone held upright or lying **THEN** it is whole on screen and clear of the words
- *Verifies:* `test_a_furrow_crosses_the_track_and_stays_ground`,
  `test_the_sand_of_the_beach_works_keeps_the_shape_of_something_that_lay_there`,
  `test_no_new_word_names_the_whale_the_lists_or_their_town_and_only_the_guard_has_heard_of_ribbons`,
  `test_a_back_shows_once_over_the_reeds_of_the_ponds_until_the_whale_has_joined`,
  `test_what_shows_once_does_not_show_to_a_game_the_whale_has_joined`,
  `test_what_shows_itself_once_stands_clear_of_the_words_and_the_goal`

#### Scenario: the children seen on the way
- **WHEN** the road is read **THEN** each of the eight places has its child with their own figure and name, no team, stamp, pay or gift, shown from the Lillostela until the lists open (the one of Meco until Villanueva is entered), each still fights at home and never leaves it, and the last of them is in the lists once they open
- **WHEN** the ways of the maps are followed from Meco without entering Villanueva **THEN** no map of the road past it is reached, the road itself asks for the Lillostela, and the train only stops where the player has walked
- **WHEN** their words are read **THEN** they are the ones written, in both languages, neither of the two who speak of a creature says it is beside her, the one by the roundabout stands clear of the skater who fights and by the statue's sign, the one of Meco does not repeat what he says at home, and the legend of the bridge is told as what people say
- **WHEN** each stands on the map **THEN** only their own tile is shut, they can be walked up to, nobody arrives there on foot or by train, no trainer stands right before them, and no sign or find shares the tile
- **WHEN** a game kept on one of their tiles is opened at each stage of the road **THEN** it wakes on free ground beside them while they are there, and on the same tile when they are not
- **WHEN** their figures, what shows once, the furrow, the hollow and the hollow's post are set against every picture that stands or hangs on their maps **THEN** none is painted over
- *Verifies:* `test_each_child_is_seen_on_the_road_from_the_lillostela_until_the_lists_open_and_is_never_fought`,
  `test_what_the_children_say_on_the_way`,
  `test_nobody_reaches_the_road_past_villanueva_without_entering_it`,
  `test_nobody_new_cuts_a_way_or_stands_where_somebody_arrives`,
  `test_a_game_kept_where_somebody_now_stands_wakes_beside_them_and_on_them_never`,
  `test_nothing_stands_over_the_children_and_the_traces_seen_on_the_road_before_the_lists`

#### Scenario: what is seen on it
- **WHEN** the track is read **THEN** the hump covers ten tiles of the track's three rows and rises over them, nobody walks through it, the way round is one tile wide, the track reaches both its feet and both ends of the map are joined round it, no row holds water, a ford or a bridge, it is drawn as ground, and Alberto stands under the crest facing his car, off the way round, and does not fight
- **WHEN** Villanueva is read **THEN** its church, town hall, painted chalet and houses have their pictures, the statue stands on the roundabout, Pablo stands at his own door and does not fight, he and Alberto have their own figures and speak in both languages, and there is a shop and a vet
- *Verifies:* `test_the_hump_lies_across_the_track_with_the_car_on_it_and_its_owner_beside`,
  `test_villanueva_has_its_mayor_its_square_and_its_roundabout`

#### Scenario: who is met on it
- **WHEN** everybody, every sign and every find of the five maps is read **THEN** each can be reached, is drawn, and is written in both languages, and the places are named in both
- **WHEN** those who fight are read **THEN** they ask for a rematch like any trainer, pay a tenth, speak before, after losing and afterwards in both languages, carry creatures that exist between levels 44 and 50 and under the highest (between 49 and 52 from Azuqueca to Guadalajara, where nobody gives a stamp and the highest level is still 60), nothing is wild in the towns, and what is wild in the ponds is between 47 and 50
- **WHEN** the map and the goal are read **THEN** the five places are on the ninth sheet, and a game that has won the Lillostela is sent to Luisín's house first, then to Villanueva, Alovera, Azuqueca, the ponds, the old bridge, the old town, its main street, the promenade, the courtyard of the tale, the countryside and Hita in turn, and no longer once it has been to all; the countryside is on the same sheet east of the old town and Hita north of it
- *Verifies:* `test_everybody_on_the_road_can_be_reached_and_speaks_both_languages`,
  `test_who_fights_on_the_road_is_past_the_league_and_under_the_cap`,
  `test_the_road_has_a_sheet_of_its_own_and_a_goal_that_names_it`,
  `test_the_goal_names_the_tale_then_the_countryside_then_hita`

### Requirement: The rules of the Frying Pan Jousts

The jousts of the lists of Hita SHALL be held as data, in one list of knights that is open: nothing
that reads it says how many there are. Each knight SHALL be one of the children who fight at a
leader's grade, once, with two inks, a device of eleven rows of eleven dots (cloth or one of the two
inks) unlike any other's, and a team of ordinary last forms that are drawn: a squire at 49 to 51 and a
mount two levels over it, each with a plan of three techniques it has learnt by that level, the mount's holding its
own. No two knights SHALL ride the same creature. Exactly one knight, the last of the list, SHALL close the lists: three creatures at 52, 54 and
56, offered only once every other ribbon is held. A knight's team SHALL come as written, or with every
creature moved by the same levels so that its strongest is one under the player's best, never lower.

The lists SHALL ask, in this order, for the Lillostela, for the book's last page read and for a team
of four. Two creatures ride in a bout and three in the last one. Whoever rode last SHALL sit the next
bout out, unless too few would then be left to ride, when nobody rests; a creature keeps that mark in
the saved game, one saved without it has not ridden, and when the sitting ends nobody in the team or
the box is left marked. A knight beaten SHALL leave a ribbon that stays, whatever the order they are
beaten in, and the lists are won with the one who closes them; a game that lacks a ribbon of the list
as it stands has that knight to beat before the last. A knight offers the bout as often as wished
until beaten and then once on each later day.

The first win over a knight SHALL pay, with the ribbon, no more than a daily rematch pays, and teach
as any fight; fought again a bout SHALL pay nothing, and all the knights fought again in a day SHALL
teach, between them, no more than the creatures of one daily rematch would.

#### Scenario: the knights
- **WHEN** the list is read **THEN** each knight is one of the children, once, with two different inks that are colours, a device of the size written in the three dots allowed, with something drawn and unlike the others', and a team of as many as ride, every one an ordinary last form with its picture and poses
- **WHEN** who closes is looked for **THEN** exactly one does, the last of the list, with three at 52, 54 and 56, and every other rides with a mount two levels over the squire and within a level of the one the legendaries are met at
- **WHEN** a plan is read **THEN** it is three techniques its creature has learnt by its level, it is the set the creature then fights with, and the mount's holds its own technique
- **WHEN** a team is asked for a player whose best is at or under what is written **THEN** it is as written, species, levels and plans; over it, the mount is one under that best, every creature has moved by the same levels and none is another species or past the highest level
- **WHEN** every team is read **THEN** no creature is in two of them, and the first knight's mount is the one he leads with when he comes back
- *Verifies:* `test_every_knight_is_one_of_the_children_with_two_inks_a_device_and_a_team_that_exists`,
  `test_no_two_knights_ride_the_same_creature`,
  `test_one_knight_closes_the_lists_with_three_and_the_others_ride_in_pairs_at_the_levels_written`,
  `test_every_knight_s_creature_fights_with_a_plan_it_has_learnt_by_its_level`,
  `test_a_knight_s_team_comes_one_under_the_player_s_best_and_never_under_what_is_written`

#### Scenario: entering, ribbons and days
- **WHEN** a game without the Lillostela, the book read or four creatures asks to enter **THEN** it is told the first of those it lacks, in that order, and nothing with all three
- **WHEN** knights are beaten in any order **THEN** each ribbon is kept, also in the saved game, the last knight is shut until every other is held, the lists are won with the last one, and a game that lacks one ribbon of the list is neither whole nor offered the last
- **WHEN** a knight has been beaten **THEN** the bout is not offered again that day and is on each later day, each knight with a day of their own, with no coins a second time
- *Verifies:* `test_the_lists_ask_for_the_lillostela_then_the_book_then_a_team_of_four`,
  `test_a_ribbon_stays_and_whoever_closes_waits_for_every_other`,
  `test_a_knight_beaten_offers_the_bout_again_once_on_each_later_day`

#### Scenario: who rests
- **WHEN** a pair has ridden **THEN** exactly those two are marked, in the team and the box, and they sit the next bout out; with too few left free for the bout's size nobody rests, so a team that entered can always ride
- **WHEN** the sitting ends **THEN** nobody in the team or the box is marked and the ribbons stay
- **WHEN** a creature is saved and read **THEN** it keeps whether it rode, in the team and in the box, and a creature or a game saved without the field loads with nobody marked, in the same format
- *Verifies:* `test_whoever_rode_last_sits_the_next_bout_out_unless_too_few_would_be_left`,
  `test_when_the_sitting_ends_nobody_is_left_marked`,
  `test_a_creature_keeps_whether_it_rode_last_and_one_saved_before_the_lists_did_not`

#### Scenario: what a bout gives
- **WHEN** a knight is beaten for the first time **THEN** the coins paid are no more than a daily rematch's and the bout teaches whole
- **WHEN** every knight is fought again in one day **THEN** no coins are paid and what they teach, by the creatures they bring, is no more than the six of a daily rematch
- *Verifies:* `test_a_day_of_bouts_fought_again_is_worth_no_more_than_a_daily_rematch`

### Requirement: The Frying Pan Jousts are played in the lists

Reading the last page of the book in its house SHALL be what the lists ask for, noted once and saved.
The keeper SHALL say, to a game that lacks the Lillostela, the book read or a team of four, which of
them it is, in lines that read as whole; with all three she lends the pot and reads the rules once
(two ride, the bag stays shut, everybody comes rested, whoever rode rests the next bout, a ribbon won
is kept) and then, that time and every later one, shows the board. From that moment the knights and
the judge stand on the sand: each knight with the figure and name they have at home, a line, another
the second time and one of good losing once their ribbon is held; they are nobody's trainer of the
road, of no leader's grade and give no stamp, so the trainers of the road and the children who fight
at home are who they were. The judge is a pram that says its lines and does nothing, with no
name but the judge.

The board SHALL show a row a knight, read from the list: the device drawn dot by dot in its two inks,
the title, the mount with its elements, the ribbon once won, and a line that says whether the knight
waits, has jousted today or closes the lists; whoever closes is shut until every other ribbon is held.
No line of it counts the knights. Picking a knight SHALL ask who rides: the team with pictures, marked
at a touch up to as many as ride, whoever rests dimmed, named as resting and never marked, a line that
says who rests or that nobody has to, and a button to ride only with as many marked as ride.

A bout SHALL be fought by the creatures picked, the player's own, which learn, against the knight's
team at the level written for the player's best, before the picture of the lists, with the bag shut
and everybody healed before and after. Won or lost, those who rode are marked. A bout won ties the
ribbon, pays what the first win pays and spends that knight's bout for the day; a bout lost takes
nothing and sends nobody to wake. A knight on the sand offers the same bout when there is one to give.
Leaving Hita SHALL end the sitting: nobody in the team or the box stays marked, and the ribbons stay.

#### Scenario: the book, the keeper and the sand
- **WHEN** the last page is read **THEN** it reads as it did, the game notes it and saves it, and the lists no longer ask for it
- **WHEN** the keeper is spoken to by a game that lacks something **THEN** she says which, the Lillostela before the book and the book before the team, and neither a board nor anybody new on the sand comes of it
- **WHEN** nothing is lacking **THEN** she lends the pot and reads the rules, once, the knights and the judge come to the sand, and the board is shown that time and each later one
- **WHEN** the people of the sand are read **THEN** every knight of the list stands on sand with the figure of home, from the lists' opening only, with no team, grade, stamp or gift, three texts and a title in both languages; the judge is a pram with the lines written and no name but the judge; and the trainers of the road are as many as they were
- *Verifies:* `test_the_last_page_read_in_its_house_is_what_the_lists_ask_for`,
  `test_the_keeper_says_what_is_missing_and_opens_the_lists_only_with_all_of_it`,
  `test_the_knights_and_the_judge_stand_on_the_sand_once_the_lists_are_open_and_are_nobody_s_fight`

#### Scenario: the board and who rides
- **WHEN** the board is shown **THEN** it has a row for each knight of the list with its device, title, mount and elements, only whoever closes is shut, and no line counts the knights; with every other ribbon held the last opens, a knight beaten today is shut with the ribbon tied, and gives a bout the day after
- **WHEN** the riders are picked **THEN** a touch marks and a second unmarks, no more than ride are ever marked, the button to ride shows only then, and they go in the order marked; whoever rests is named as resting and cannot be marked; one line says who rests, or that nobody has to when too few would be left; going back picks nobody
- *Verifies:* `test_the_board_has_a_row_a_knight_with_device_title_mount_and_ribbon_and_says_no_number`,
  `test_the_riders_are_marked_at_a_touch_and_whoever_rests_is_shown_and_cannot_go`

#### Scenario: a bout
- **WHEN** a bout is lost **THEN** nobody wakes elsewhere, no coins or things are taken, no ribbon is tied, everybody of the team and the box is healed and those who rode are marked
- **WHEN** a bout is won **THEN** it was fought before the lists by the pair picked, the player's own, with the bag shut against the knight's team at its level; the ribbon is tied and saved, the first win's coins are paid, the pair that rode is the one marked, they have learnt, and that knight gives no other bout that day
- **WHEN** the knight is spoken to on the sand a later day **THEN** the bout is offered and whoever rode last rests
- **WHEN** Hita is left **THEN** nobody is left marked and the ribbon stays
- *Verifies:* `test_a_bout_won_ties_the_ribbon_pays_once_and_rests_the_pair_and_one_lost_takes_nothing`

### Requirement: The whale ends the jousts, and the Rural Lillostela

When the knight who closes the lists falls, the whale SHALL end the jousts, with nothing asked of the
player: the sand shakes, its shape rises over the lists far larger than any creature, everybody of
the team and the box is healed, the lines of the book's ending are said, and it leaves with no fight;
it is noted as seen and not as had. Then the Rural Lillostela SHALL be shown over the whole screen:
a sheet of its own drawn by code in the gold one's size, with its title, "dryland" written under it,
who, the ribbons held each in the place its knight has on the list in a grid sized from the list, its last row
centred when it is not full, each drawn as a ribbon (a pin, two bands in the knight's inks, a swallowtail end) as
on the board and the pass,
the whale noted, and the keeper signing for the author of the book, who could not come. The coming
is noted as seen before the sheet is closed, never comes twice, and a game that won the lists and
has not seen it sees it from the keeper. From then on the keeper speaks of the ending and each knight
gives a bout a day.

The pass SHALL show the ribbons held from the first one, and beside the button of the gold
Lillostela one for the Rural once the lists are won. The gold Lillostela is as it was.

#### Scenario: the ending
- **WHEN** the last knight falls, with three riding against three **THEN** every line of the ending is said, the whale is seen and not fought or had, everybody is healed, the coming is saved as seen, the sheet is shown with every ribbon, and on closing it the map is lit and the board is not brought back
- **WHEN** the keeper is spoken to afterwards **THEN** she speaks of the ending and shows the board, and the whale does not come again; with the whale joined she says so and sends nobody to the bridge
- **WHEN** a knight is spoken to afterwards **THEN** they say their line about the ending, each has one in both languages, and an ending seen from the sand does not shut the board the next time it is opened
- **WHEN** a fight lost wakes the player elsewhere **THEN** nobody is left marked as having ridden
- **WHEN** a game that won the lists without seeing the ending speaks to the keeper **THEN** the ending is played
- *Verifies:* `test_when_the_last_knight_falls_the_whale_ends_the_jousts_once_and_the_rural_lillostela_is_shown`,
  `test_a_game_closed_before_the_whale_was_seen_sees_it_from_the_keeper`

#### Scenario: the sheet and the pass
- **WHEN** the Rural Lillostela is shown **THEN** its picture exists at the gold one's size, it says its title, "dryland", who, the whale's name and who signs, the ribbons held hang inside the paper kept for them each in a place of its own, the grid has as many columns as the list asks for, a last row that is not full hangs centred, a ribbon is drawn as one and not as a flag, no line counts anything, and the gold one is shown as before when asked for
- **WHEN** the pass is shown **THEN** a game with no ribbon shows none, one with a ribbon shows the row with it, and only a game that won the lists has the button to the Rural Lillostela, which opens it and comes back
- **WHEN** the sheet is laid out **THEN** the line of who signs lies wholly on it, in a few lines
- *Verifies:* `test_the_rural_lillostela_holds_the_ribbons_in_a_grid_sized_from_the_list_and_who_signs`,
  `test_the_pass_shows_the_ribbons_from_the_first_and_the_rural_lillostela_once_the_lists_are_won`,
  `test_who_signs_the_rural_lillostela_is_written_inside_the_sheet`

### Requirement: The wake that is waited for

From the ending of the Jousts seen until the whale has joined, a wake of parted cereal SHALL rest on the countryside
by the bridge over the stream, on open walked ground with nobody, no sign and nothing found on it.
Walking past it does nothing. Standing still beside it for three seconds SHALL bring the whale: the
wheat parts, the line that it is waited for and not looked for is said, and it is fought at the level
of the Wayfarers and as they are, a treat in the bag asked for and a worn-out team turned away with
their lines, the dart of no use. It joins by being won over, noted under a flag of its own that is
no Wayfarer's; then the wake is gone. Fed, let go or lost to, it stays, and comes again only to
whoever has taken a step and waited again. The album keeps it as the last page of all, says of it that it is waited for, and counts
it as any other creature: seen once the ending is seen, the player's once it joins. The wait SHALL
not count while a menu, a dialog or a fight is open or the player is held, and starts from nothing
after each and after a step. The wake, three tiles across, SHALL be covered by no tree or lamp.

#### Scenario: where the wake rests and when
- **WHEN** the map is read **THEN** the wake's tile is open walked ground by the bridge, with nothing on it and room to stand beside, and its picture exists
- **WHEN** the lists are not won, or their ending has not been seen **THEN** there is no wake and waiting brings nothing; seen, one wake lies there however often the map is looked over; joined, it is gone and waiting brings nothing
- *Verifies:* `test_the_wake_rests_on_open_ground_by_the_bridge_from_the_lists_won_until_the_whale_joins`

#### Scenario: waiting
- **WHEN** the player passes by, a tile every two seconds, pushes on, or stands a tile further off **THEN** nothing comes
- **WHEN** the player stands beside it three seconds **THEN** the two lines are said and one Ballenares is met at the Wayfarers' level as a rare wild creature
- **WHEN** it is let go, or fed and not won over **THEN** the line for each is said, the wake stays, nothing comes to whoever has not moved, and after a step and three seconds it comes again
- **WHEN** it is won over **THEN** it is the player's, the flag is stored, the Wayfarers are who they were, the wake is gone and waiting brings nothing more
- **WHEN** the bag has no treat, or the team is worn out **THEN** the Wayfarers' line for it is said and there is no fight; a fight lost wakes the player as any other and the wake is there on coming back
- *Verifies:* `test_walking_past_the_wake_brings_nothing_and_three_seconds_of_standing_still_bring_the_whale`,
  `test_a_bag_without_treats_a_team_worn_out_or_a_fight_lost_leave_the_whale_waiting`

#### Scenario: the whale in the album
- **WHEN** its page is asked where it lives **THEN** the line says it is waited for
- **WHEN** the whale is seen, and then had **THEN** the album's count of seen, and then of the player's, goes up by one, and its page is the last of the legendaries
- *Verifies:* `test_the_album_counts_the_whale_like_any_other_and_says_it_is_waited_for`

#### Scenario: the wait is the player's own
- **WHEN** a menu, a dialog or a fight is open, or the player is held, for longer than the wait **THEN** nothing comes, and after each two seconds more bring nothing either
- **WHEN** the player steps to another tile beside the wake **THEN** the count starts again, and three whole seconds bring the whale
- **WHEN** the wake's three tiles are read with the people, signs and finds of the road **THEN** no lamp stands before them and no crown is over them
- *Verifies:* `test_the_wait_beside_the_wake_does_not_count_under_a_menu_a_dialog_or_a_fight_and_starts_again_after`,
  `test_nobody_sign_or_find_of_the_road_east_stands_behind_a_tree_or_a_lamp`

#### Scenario: what changes while the player stands there
- **WHEN** the keeper first opens the lists, spoken to from each tile beside her **THEN** the knights and the judge are on the sand at once, drawn, each on its own tile, none on the player's or on a tile the keeper is spoken to from, and they can be spoken to without leaving Hita
- **WHEN** the ending is seen **THEN** nobody comes to Hita and nobody leaves it
- *Verifies:* `test_the_knights_come_to_the_sand_at_once_and_nobody_lands_on_the_player_or_beside_the_keeper`

### Requirement: The brother lost in the wheat

Once the ribbon of the knight who closes the lists is held, and never before, that knight SHALL tell
that his Dudú has a brother lost in the wheat of the countryside, and how it is found: right after
the bout that ties the ribbon, before the whale comes, and, in a game that already holds the ribbon,
the first time he is spoken to on the sand, at every stage from then on: the ending not yet seen,
seen, and the whale joined. His own Dudú is never lent nor given. Until the brother is found he says
again where it is, and once it is found he gives thanks, once.

From his word heard until the brother has joined, a mark of knotted cloth SHALL stand out of the
corner of the wheat patch in the middle of the countryside, on a tile of wheat with open ground
beside it, far from the whale's wake, smaller than it and with another picture, with nobody, no sign
and nothing found beside it and no tree over it. Before his word nothing shows there and waiting
there brings nothing. Standing still beside the mark for two seconds SHALL bring a Dudú at level 30
that joins for good with no fight and nothing asked: the team, or the box when the team is full. It
is noted as joined before anything is said, so it comes once a game and cannot be lost. The wait does
not count while the player moves, pushes on or is held. Standing by the mark SHALL never bring the
whale, nor standing by the wake the brother, while both are there.

That knight's last bout SHALL open with a Dudurrey, at the level and with the three techniques
written, the mastiff still his mount; no other knight rides with one, and his fight at home and his
comeback keep the teams they had.

The goal SHALL name the search only between his word and the finding, in a line no wider than the
goals a phone already shows. No map changes for it, and a game with no such flag, or with the word
noted and no ribbon, sees no mark and gets nothing.

#### Scenario: Arturo's word
- **WHEN** he is spoken to with every other ribbon held and not his **THEN** he says nothing of the brother and nothing is noted
- **WHEN** he is spoken to with his ribbon held, whether the ending has not been seen, has been seen, or the whale has joined **THEN** he stands on the sand, tells the whole of it first and then what he says of the day, and it is noted and kept at once
- **WHEN** he is spoken to again **THEN** he says where again and not the whole; once it is found he gives thanks, and the time after only his line of the day
- **WHEN** his bout is won for the first time **THEN** his line, then the brother, then the whale's coming are heard in that order, and nothing is handed over there
- *Verifies:* `test_arturo_tells_of_the_lost_brother_only_with_his_ribbon_held_and_at_every_stage_after`,
  `test_the_bout_won_against_arturo_ends_with_his_word_of_the_brother_before_the_whale_comes`,
  `test_when_the_last_knight_falls_the_whale_ends_the_jousts_once_and_the_rural_lillostela_is_shown`

#### Scenario: the mark and the wait
- **WHEN** the map is read **THEN** the mark's tile is wheat at the corner of the patch with four or more tiles of plain ground beside it, nobody and nothing within reach of it, far from the wake, its picture within a tile and under half the wake's width
- **WHEN** his word has not been heard **THEN** no mark shows and nine seconds there bring nothing; heard, one mark shows however often the map is looked over; joined, it is gone
- **WHEN** the player stands a tile further off, walks past a tile a second, pushes on or is held **THEN** nothing comes; after two whole seconds beside it the two lines are said, a Dudú at 30 hugs the player's leg and joins the team, with no fight, a bag without treats and a creature down notwithstanding
- **WHEN** it has joined **THEN** it is seen and had in the album, the game is kept with it, the mark is gone and waiting again brings no other; with the team full it goes to the box
- **WHEN** the mark's tile is read with the people, signs and finds of the road **THEN** no lamp stands before it and no crown is over it
- *Verifies:* `test_the_mark_stands_at_the_corner_of_the_wheat_only_while_the_lost_one_is_sought`,
  `test_two_seconds_of_standing_still_beside_the_mark_bring_the_lost_one_for_good_and_only_once`,
  `test_nobody_sign_or_find_of_the_road_east_stands_behind_a_tree_or_a_lamp`

#### Scenario: the king in the lists
- **WHEN** the team of whoever closes the lists is read **THEN** it is a Dudurrey at 52 with Cape of Stars, a shove and a daybreak, all learnt by then, then the bulrush and the mastiff as they were; no other knight has one, and his team at home and his comeback team are the ones written before
- *Verifies:* `test_dudurrey_rides_first_in_arturo_s_last_bout_and_the_rabbit_is_in_his_fights_in_meco`,
  `test_every_knight_s_creature_fights_with_a_plan_it_has_learnt_by_its_level`

#### Scenario: the wake and the mark apart
- **WHEN** the whale waits, with Arturo heard or not **THEN** no tile beside the mark is beside the wake, nor the other way round
- **WHEN** the player stands beside the wake for as long as it takes **THEN** no Dudú comes; beside the mark, no whale; and once the Dudú has joined the whale still waits and its wake still lies
- *Verifies:* `test_the_wake_and_the_mark_never_answer_for_each_other`

#### Scenario: the goal, and games without the ribbon
- **WHEN** the goal is read before his word, between it and the finding, and after **THEN** it names the search only in between, as a line of its own, no wider in either language than a goal already shown
- **WHEN** a game holds the word noted and not his ribbon **THEN** no mark shows, waiting brings nothing and the goal says nothing; nobody of any map comes or goes by the search
- *Verifies:* `test_the_goal_names_the_search_only_between_arturo_s_word_and_the_finding_and_fits_a_phone`,
  `test_nobody_holds_one_before_arturo_s_ribbon_by_any_flag_an_old_game_carries`

### Requirement: The train between halts already walked

Eleven places are halts of the train, offered in the order the line meets them: the lake, Villa de
Vallecas, Vicálvaro, Coslada's old town, the station quarter, Torrejón, La Garena, Alcalá, Meco's halt, Azuqueca and Guadalajara, where the line ends. A ticket SHALL name a halt as its panel does, and SHALL be picked on a map of the line that the game draws and that a panel shows from the first day, to be looked at, before any train runs. That map SHALL keep the name of a halt the game has not told yet. Once the sixth stamp is held the trains run, and reading the panel of a halt SHALL then offer a
ticket to every other halt the player has already walked into, and to no other place. The ticket SHALL
cost nothing, and taking it SHALL leave the player in front of that halt's panel, with the game kept
there. No part of the road SHALL need the train: every place is reached on foot as before.

#### Scenario: the halts
- **WHEN** the halts are read **THEN** each has its panel on its map, ground to stand on in front of it, and a name in both languages
- *Verifies:* `test_every_halt_of_the_train_has_its_panel_and_a_square_to_stand_on_before_it`

#### Scenario: when a ticket is sold, and where it takes
- **WHEN** a panel is read before the sixth stamp, or with no other halt walked **THEN** the line is shown with no halt to pick, and says why
- **WHEN** it is read with the trains running **THEN** only halts walked are offered, never the one it stands in; staying changes nothing; a halt picked puts the player at its panel, for no coins, with the game kept there, and the way back is sold the same way
- *Verifies:* `test_a_ticket_is_sold_only_with_the_trains_running_and_only_to_halts_already_walked`,
  `test_the_train_takes_the_player_to_the_panel_of_a_halt_walked_and_staying_costs_nothing`,
  `test_the_station_of_the_old_town_sells_its_ticket_too`

#### Scenario: the map of the line
- **WHEN** the panel of a halt has been read **THEN** the line is drawn with every halt in the order the train meets them, each by the name on its panel: the one the player is at is marked, the others walked are picked by finger, controller or keyboard when the trains run, and the rest show as shut, with a name only if the atlas has the place or the goal lies there
- **WHEN** the screen is upright **THEN** the line runs down it; sideways it runs across, folding into rows when the halts would stand too close; every halt and Stay are on the screen and of a size for a finger, no name is cut, and the sheet is not made smaller to fit; turning the phone lays it out again and a halt picked then is where the train goes
- **WHEN** a name is wider than its halt **THEN** a finger anywhere on it picks that halt and no other, and in a folded line with few halts walked the arrows still reach each of them
- **WHEN** a halt is added to the line **THEN** it is one more entry: the map takes its halts and their order from the line and no number of them is written in it
- **WHEN** Stay or Back is pressed **THEN** the player stays, as before
- *Verifies:* `test_the_halts_stand_in_the_order_of_the_line_whatever_their_number_and_the_screen`, `test_a_halt_more_is_one_entry_more_and_the_map_takes_its_order_from_the_line`, `test_the_map_marks_where_the_player_is_sells_to_walked_halts_only_and_keeps_untold_names`, `test_before_the_trains_run_the_map_is_only_looked_at_and_says_so`, `test_the_map_fits_every_screen_and_a_controller_walks_it_along_the_line`, `test_a_finger_on_a_wide_name_picks_its_own_halt_and_a_fold_loses_no_halt_to_the_arrows`

### Requirement: The first creatures not chosen

Once the Lillostela is won, aunt Tere SHALL hand over, at the next talk and all at once, every
creature a game can begin with that the game has never had, at a low level: the two not chosen,
or all three for a game begun with one retired from the first choice. Each is given once, and a
game already past the Lillostela gets them the next time she is spoken to.

#### Scenario: handed over to be raised
- **WHEN** she is spoken to before the Lillostela **THEN** nothing is handed over
- **WHEN** she is spoken to after it **THEN** the first creatures never had join at a low level, it is saved, and the next talk hands over nothing more
- **WHEN** the game began with a creature retired from the first choice **THEN** all three join
- *Verifies:* `test_aunt_tere_hands_over_the_first_creatures_never_had_once_the_lillostela_is_won`,
  `test_a_game_begun_with_a_former_first_creature_gets_all_three`

### Requirement: The two creatures of the Bar de la Esquina

Cubitín and Galletín SHALL be creatures of one form, with the figures of a last form and a technique of
their own each, met nowhere in the grass. The two keepers of the ninth stamp SHALL fight with them as
the last two of their five, each sending his own. Once the stamp is held the keepers SHALL offer the
two and the player picks one, which joins four levels under the player's best and never under the weakest of that team; a game that
already holds the stamp is offered them at its next talk. The other SHALL come when the keepers' trial
of the board has been won, at the next talk, and both at once for whoever had won it before picking.
Each is given once. Going back from the choice SHALL pick neither, and it is asked again at the next talk.

#### Scenario: who they are
- **WHEN** the keepers' team is read **THEN** the two are its fourth and fifth, sent by the keeper each belongs to; each has one form, a technique of its own, a page in both languages, its four pictures, and lives on no map
- *Verifies:* `test_the_keepers_of_the_bar_fight_with_their_two_and_neither_is_met_in_the_grass`

#### Scenario: one picked, the other earned
- **WHEN** a game with the ninth stamp talks to the keepers **THEN** it picks one, which joins and is saved as picked, and is not asked again
- **WHEN** their trial of the board is won and they are spoken to **THEN** the other joins, once; whoever had won it before picking gets both in the same talk
- **WHEN** the player goes back from the choice **THEN** nothing is picked or given, and the next talk asks again
- *Verifies:* `test_a_game_with_the_ninth_stamp_picks_one_of_the_two_and_the_other_comes_with_their_trial`,
  `test_whoever_won_their_trial_before_picking_gets_both_at_once`,
  `test_going_back_from_the_choice_of_the_two_picks_neither_and_it_is_asked_again`

### Requirement: La Subterránea, under San Fernando

An optional place SHALL open under San Fernando with that town's stamp: a hall, a far end and a den,
reached by stairs beside the market that a game without the stamp is told about by a notice of its
own. Wild creatures SHALL be met only on the untiled floor of the far end, and nobody arrives or
stands on it. The den SHALL be reached only past a pallet of tiles that an earth, rock or metal
technique shifts. Its texts in both languages, its names and its pictures SHALL be about the tiling
and nothing else: none says what the place was meant to be. None SHALL use the words metro, line,
station, train, platform or tunnel works, nor joke about cracks, damp, damaged houses or evictions.

#### Scenario: the way in and down
- **WHEN** a game holds San Fernando's stamp **THEN** the stairs lead to the hall, the hall to the far end and the far end to the den; without the stamp the stairs stay closed
- **WHEN** the pallet stands **THEN** the den's stairs cannot be walked to; once it is shifted they can, and the way back is open
- *Verifies:* `test_la_subterranea_opens_with_san_fernando_s_stamp_and_leads_to_the_den`,
  `test_the_den_is_reached_only_past_the_pallet_of_tiles`

#### Scenario: what nobody says
- **WHEN** the texts of its maps, people, signs, finds and creatures are read in both languages **THEN** none holds a word of that list
- *Verifies:* `test_nobody_in_la_subterranea_says_what_it_was_meant_to_be`

### Requirement: The mask kept from the den

The den's find SHALL be a mask kept for good: one flag of the game, shown in the bag under what is
carried and never used up. While it is kept, the first hit to land of the creature that opens each
fight SHALL take a quarter of the foe's whole breath, never under four, once a fight, and the fight
says so. A creature sent in later SHALL not carry it, and a fight with a lent team SHALL not have it.

#### Scenario: found, kept and shown
- **WHEN** the find in the den is picked up **THEN** the game keeps the mask, the find is gone for good, and the bag shows it with what it does
- *Verifies:* `test_the_mask_found_in_the_den_is_kept_for_good_and_shown_in_the_bag`

#### Scenario: what it does in a fight
- **WHEN** the creature that opens the fight lands its first hit **THEN** the foe loses a quarter of its whole breath, at least four, once
- **WHEN** another creature of the team hits, or the game has no mask **THEN** nothing is taken
- **WHEN** a trial of the board is fought by a game that keeps the mask **THEN** the fight has none
- **WHEN** that first hit knocks the first foe out **THEN** the mask is spent and the next foe keeps its breath
- **WHEN** the foe hit has no breath **THEN** the mask is spent and a line says it found none
- *Verifies:* `test_the_mask_takes_breath_with_the_first_hit_of_the_creature_that_opens_the_fight_and_no_other`,
  `test_the_mask_is_spent_by_the_hit_that_knocks_the_first_foe_out`, `test_the_mask_says_so_when_the_foe_has_no_breath_to_take`,
  `test_a_trial_won_gives_its_prize_once_and_changes_nothing_else`

### Requirement: Where to heal, said before the first stamp

Before the first stamp, a trainer's question SHALL carry one line in the game's voice saying where
to heal when the creature that would open the fight is under half its health: once for each
trainer, before the question itself, and never after the first stamp. The opening fight with the
rival asks nothing, so it never carries it.

#### Scenario: said once, to whoever needs it
- **WHEN** a trainer asks for a fight and the first creature standing is under half its health **THEN** the line is said before the question, and not again by that trainer
- **WHEN** the team is healthy, or a stamp is held **THEN** it is not said
- *Verifies:* `test_a_hurt_first_creature_is_told_where_to_heal_once_a_trainer_and_only_before_the_first_stamp`

### Requirement: Going back with a controller or a keyboard

B or Escape over a text already read SHALL move it on, and close its last line, without leaving the
map. Over a talk that ends in a question it SHALL answer nothing until the question is on screen and
its answers have waited as long as a finger must; then it is the refusal. E or Tab SHALL open the
team from the map, as Start, X and Y do. A place's card and the goal SHALL never be among
the pad and the buttons.

#### Scenario: B reads on and refuses only a question shown
- **WHEN** B is pressed over a read line **THEN** the next line shows, and the last one closes
- **WHEN** B is pressed while a trainer is still talking, or the instant the question appears **THEN** nothing is answered; once the answers have waited, B is the no
- *Verifies:* `test_b_moves_a_read_text_on_and_refuses_only_a_question_on_screen`

#### Scenario: the team by keyboard
- **WHEN** E is pressed on the map **THEN** the team opens
- *Verifies:* `test_the_team_opens_from_the_map_by_keyboard`

#### Scenario: words off the controls
- **WHEN** a place is entered **THEN** its card touches neither the pad nor a button
- **WHEN** a room ends among the controls **THEN** the goal stays at the top; while it ends above them the goal goes under the room
- *Verifies:* `test_the_card_fits_and_covers_nothing_wherever_a_place_is_entered`,
  `test_the_goal_is_written_beside_or_under_a_room_that_reaches_the_top_of_the_screen`

### Requirement: The four masters

Four people off the main road SHALL each have a style and teach it: Eufrasia by the market of Torrejón
(getting in first), Hipólito at the fountain of Los Hueros (holding on), Eustaquio at the fountains of
Covibar (breathing) and Nela among the poplars of San Roque (making a tangle). Each offers a fight, as a
trainer does, with creatures that already carry their style; the prize is a tenth of the usual one. Won
once, they teach right away and at every talk after, for free and as often as wanted: they are nobody's
daily rematch. A defeat teaches nothing. The last words of a master name where the next one is.
Eufrasia is met with two stamps and Hipólito with five; Eustaquio runs on until Reme is beaten, and
Nela stands on the road opened by the Last Stage.

A plan of a team in the data can carry a master's technique (`with_plan`), one a creature, so any fight
written can bring them.

The lesson SHALL take two screens. The first shows what the style teaches and the team, each with the
master's technique it has. The second shows, for one creature, each technique with its element, power,
breath and effect at the rank it would have; one it cannot be taught is grey and says why (it knows it,
it learns it alone at a level, it has it now). Under them, or beside them on a wide screen, stand its
three as they are and as they would be: touching one of the three picks the one it leaves, and a line
says whether that one is forgotten. Nothing changes until it is confirmed; going back changes nothing.

#### Scenario: the masters
- **WHEN** the maps are read **THEN** each style has its master on one, who fights with that style, and each style is three to five techniques no other teaches, none a signature
- *Verifies:* `test_every_style_has_its_master_on_a_map`, `test_each_master_teaches_a_short_list_that_no_other_does`,
  `test_a_master_s_own_creatures_show_what_they_teach`, `test_a_plan_can_carry_a_master_s_technique`,
  `test_no_plan_of_the_gang_or_the_lists_teaches_by_accident`

#### Scenario: a lesson
- **WHEN** a master is beaten **THEN** the lesson opens, and what is confirmed is learnt and saved
- **WHEN** a beaten master is spoken to again **THEN** the technique can be changed without paying, and walking away changes nothing
- **WHEN** the fight is lost **THEN** there is no lesson
- *Verifies:* `test_beating_a_master_opens_the_lesson_and_what_is_picked_is_learnt`, `test_losing_teaches_nothing`,
  `test_a_beaten_master_teaches_again_for_free_and_walking_away_changes_nothing`, `test_the_lesson_outlives_closing_the_game`

#### Scenario: the screens
- **WHEN** a lesson is shown upright or sideways, in either language **THEN** every word is inside its row
- **WHEN** a controller is used **THEN** the first technique that can be learnt has the focus, and back returns to the team
- *Verifies:* `test_the_screens_hold_their_words_on_every_shape_in_both_languages`, `test_a_controller_goes_from_the_technique_picked_to_teaching_it`

### Requirement: The Pachanga on Alovera's beach

Once the Lillostela is won, a referee SHALL stand by the works of Alovera's beach with the mark of a
fight, until the first round is finished, and offer the Pachanga: winner stays on. Luisín tells of it
the first time he is visited at home after the Lillostela, and with everything else done the goal names
it until its first round is finished. The road and its goals do not change.

A round SHALL be one fight with each of eight friends (Javi, Rubén, Fabio, Luisín, `name_negociante`,
Manu, Alberto and Pablo), in an order drawn each time, each with one creature of their own: at the
highest level, in its last form, with three techniques that include its own and may include a master's.
Nobody brings one another has brought that round, and each round a friend brings another of theirs
while they have one. The rounds are data (`LillomonPachanga.ROUNDS`): from the second each friend picks
the creature best matched against those of the player's still standing; from the third theirs starts
with its attack raised, and from the fourth its speed too; on tough all start faster. From the third
Luisín may bring one of the Old Ones, only to a player who has seen it at his home: it counts as seen,
never as had.

The player fights with rested copies of the team and the bag shut, as on the trials' board: nothing is
learnt, and the team, the bag, the coins and the place stay as they were. Within a round health, breath
and states SHALL carry over from one fight to the next, and what raises or lowers a figure SHALL not.
Before each fight the referee says how many are won in a row, the record, who comes and with what, and
the player picks who opens among those standing, whoever ended the last fight offered first. After a
round the team rests and the player may stop. The run ends when the whole team has fallen, with no
coins lost and no waking elsewhere.

The record (fights won in a row) and the most rounds finished in one run SHALL be kept in the flags of
the saved game, noted as each fight is won; the run is not kept, so a game closed half-way loses it and
gains nothing. The first round finished gives a pennant on the pass, once; the third, a photo of the
friends round the player, seen again from the pass, and the pennant turns golden. It can be played again
at any time.

While it is played the friends stand on the sand, and they leave it when it ends. They keep every other
place they have on the maps.

#### Scenario: who comes and with what
- **WHEN** the teams are read **THEN** each friend has three or more last forms at the highest level with three techniques they can use, their own among them, and only Luisín has Old Ones, brought from the third round to who has seen them
- **WHEN** a round is drawn **THEN** every friend comes once, no creature comes twice, and each brings another than in the rounds before
- **WHEN** the second round begins **THEN** each picks against those still standing, whatever the dice, and no later round is raised less than the one before
- *Verifies:* `test_eight_friends_bring_grown_creatures_at_the_top_with_three_techniques_they_can_use`,
  `test_the_old_ones_belong_to_luisin_alone_and_only_to_who_has_seen_them`, `test_a_round_is_every_friend_once_in_an_order_of_its_own`,
  `test_each_round_every_friend_brings_another_and_nobody_repeats_one_of_the_round`, `test_from_the_second_round_they_pick_against_whoever_still_stands`

#### Scenario: what is carried from fight to fight
- **WHEN** a fight of a round ends **THEN** health, breath and states stay as they are and the figures go back, and any other fight gives the breath back
- **WHEN** the next fight begins **THEN** the bag is empty and whoever was picked opens it
- **WHEN** the question of who opens is shown upright or sideways, in either language **THEN** the words of each row are clear of its sprite and end inside it
- *Verifies:* `test_a_fight_that_carries_leaves_health_breath_and_states_and_takes_the_figures_back`, `test_a_foe_can_start_raised`,
  `test_nothing_heals_between_the_fights_of_a_round_and_who_opens_is_picked`,
  `test_the_rows_of_who_opens_keep_their_words_off_the_sprite_on_every_shape`

#### Scenario: a run
- **WHEN** a fight is lost **THEN** the record is kept, and the team, the bag, the coins, the album and the place are as before
- **WHEN** a round is finished **THEN** the team is healed, the pennant is given the first time only, and the player can stop there
- **WHEN** the third round is finished **THEN** the photo is shown once, its foes started raised, and an Old One met is not had
- **WHEN** the game is closed half-way **THEN** what was won in a row is the record and nothing of the run is in the save
- *Verifies:* `test_a_run_lost_costs_nothing_and_leaves_the_team_the_bag_and_the_place_as_they_were`,
  `test_a_round_won_heals_the_team_gives_the_pennant_once_and_can_be_left_there`,
  `test_the_third_round_gives_the_photo_and_its_foes_start_raised`, `test_closing_the_game_half_way_loses_the_run_and_keeps_the_record`,
  `test_the_record_and_the_rounds_only_go_up_and_live_in_the_flags`

#### Scenario: where it is and who tells of it
- **WHEN** the Lillostela is not won **THEN** the referee is not there; with it, the referee stands by the fence with the mark of a fight until the first round is finished
- **WHEN** it is played **THEN** the eight stand on free sand, and are gone from it when it ends
- **WHEN** everything else is done **THEN** the goal names it until its first round is finished, and Luisín's words at home name the place in both languages
- *Verifies:* `test_the_referee_only_stands_there_with_the_lillostela_won_and_can_be_reached`,
  `test_the_mark_of_a_fight_hangs_over_the_referee_until_the_first_round_is_won`, `test_the_friends_keep_their_places_while_it_is_played`,
  `test_the_goal_tells_of_it_once_all_the_rest_is_done`, `test_every_friend_and_the_referee_have_their_words_in_both_languages`

#### Scenario: the pass and the photo
- **WHEN** the pass is shown **THEN** it has no row for the Pachanga before the first round, the pennant and the record after it, and the button to the photo after the third
- **WHEN** the photo or the pass is shown upright or sideways, in either language **THEN** the photo is whole on the screen with the eight, the player and the referee, and the row fits its width
- *Verifies:* `test_the_pass_shows_the_pennant_and_opens_the_photo`, `test_the_photo_and_the_pass_fit_every_shape_in_both_languages`

### Requirement: The maps' data is complete

Everything the data of a map names SHALL exist, in both languages, before it can be met: a new map, a
person, a sign or a picture that lacks a piece fails here and not in front of a player. The rules hold
for every map there is, with no list to keep.

#### Scenario: everything drawn
- **WHEN** the rows of any map are read **THEN** they are a rectangle of known tiles, and every tile has its ground or its picture
- **WHEN** a building stands on any map, or a piece hangs over it **THEN** its picture exists, a building's is as wide as the tiles it stands on and at least as tall, and no picture is named for a corner where nothing stands
- **WHEN** a person is on any map **THEN** their actor has a walking sheet whose frames are one tile wide, and a trainer has a figure drawn whole or their own from the map
- **WHEN** something is in the way on any map **THEN** it is drawn, and never as the scenery of that map is
- **WHEN** a fight's backdrop fills an upright screen **THEN** no blank band of cloud crosses it
- *Verifies:* `test_every_map_is_a_rectangle_of_known_tiles`,
  `test_every_building_and_every_thing_on_a_map_has_its_picture`, `test_every_named_building_has_its_picture`,
  `test_every_building_covers_the_tiles_it_stands_on`, `test_every_picture_hung_over_a_map_exists`,
  `test_every_piece_that_stands_or_hangs_is_drawn_and_its_foot_is_on_the_map`,
  `test_every_terrain_has_its_row_of_tiles_and_every_thing_its_picture`, `test_every_person_has_a_walking_sheet`,
  `test_every_trainer_has_a_figure_drawn_whole_or_their_own_from_the_map`,
  `test_a_thing_in_the_way_never_looks_like_the_scenery_of_its_map`,
  `test_every_backdrop_fills_an_upright_screen_with_no_blank_band_of_cloud`

#### Scenario: everything said
- **WHEN** the two languages are compared **THEN** they hold the same keys, and every map, person and trainer has a name and lines
- **WHEN** a sign is drawn on any map **THEN** it has words, it stands on something, and there is ground beside it to read it from
- **WHEN** two people live in different places **THEN** they do not share a first name
- **WHEN** a place is named on the atlas in either language **THEN** the name fits its room
- **WHEN** a trainer pays a share **THEN** they give a thing or teach
- *Verifies:* `test_both_languages_have_the_same_words`, `test_every_drawn_sign_speaks_and_no_sign_is_bare_ground`,
  `test_every_sign_can_be_faced_from_somewhere`,
  `test_two_people_of_different_places_do_not_share_a_first_name`, `test_the_names_of_the_atlas_fit_their_room`,
  `test_a_trainer_who_pays_a_share_still_gives_a_thing_or_teaches`

#### Scenario: everything reached
- **WHEN** any way out of any map is taken **THEN** it lands on ground, and not on another way out
- **WHEN** the whole world is walked from the start with every obstacle open **THEN** every tile that can be stood on is reached, and everybody can be talked to
- **WHEN** a road is closed by a guard **THEN** there is no way out beside them
- **WHEN** a person stands on any map **THEN** no building and no tree hides them, and the crowd of the ending stands on free ground in sight
- *Verifies:* `test_every_exit_leads_to_ground_and_back`, `test_everything_can_be_walked_to_from_the_start`,
  `test_a_closed_road_has_a_guard_and_no_exit`, `test_nobody_stands_hidden_behind_a_building_or_under_the_trees`,
  `test_the_ending_puts_nobody_on_somebody_or_behind_a_building`

#### Scenario: the tool that measures the road
- **WHEN** the road of `tools/playthrough.gd` is read **THEN** it names only places and people the maps hold
- *Verifies:* `test_the_playthrough_s_road_names_only_places_and_people_the_maps_hold`

### Requirement: The ground joins up

A tile SHALL be drawn by its neighbours: a patch of ground has its edges and corners, a fence joins the
fences beside it, and a thing that stands on a tile shows the ground beside it. Past the edge of a map
the country goes on as it is there: a path carries on, a town has a street and blocks, the country its
woods or its scrub, and a room only its wall.

#### Scenario: edges, corners and what stands on them
- **WHEN** a tile lies alone, on an edge, on a bend or in the middle of a field **THEN** it takes rounded corners, that edge, the inside corner or the whole piece
- **WHEN** a fence, a lamp or a foot of something stands on a tile **THEN** the fence joins its neighbours and the ground under the thing is the ground beside it; reeds beside a bridge grow on the bank
- **WHEN** a patch of tall grass is drawn **THEN** its blades rise over the tile behind its top row and leave most of it in sight
- *Verifies:* `test_a_tile_alone_takes_rounded_corners_and_one_in_a_field_is_whole`,
  `test_a_tile_on_an_edge_takes_that_edge`, `test_a_bend_takes_an_inside_corner`,
  `test_a_fence_joins_the_fences_next_to_it`, `test_a_lamp_stands_on_the_ground_beside_it`,
  `test_the_foot_of_a_piece_is_in_the_way_and_lies_on_the_ground_beside_it`,
  `test_reeds_beside_a_bridge_grow_on_the_bank`,
  `test_tall_grass_has_blades_that_rise_over_the_tile_behind_it`

#### Scenario: past the edge
- **WHEN** a path leaves the map **THEN** it carries on past its edge
- **WHEN** the player looks past a town, the country, a slope of scrub or a room **THEN** there is a street and blocks, the woods, bare ground with a bush here and there, or only the wall
- *Verifies:* `test_a_path_that_leaves_the_map_carries_on_past_its_edge`,
  `test_past_a_town_s_edge_come_a_street_and_blocks_and_past_the_country_s_the_woods`,
  `test_past_a_slope_of_scrub_there_is_no_wood`, `test_past_the_edge_of_a_room_there_is_only_its_wall`

### Requirement: Who comes out of the grass

Wild creatures SHALL come out only where the grass is tall, on few of its steps, under the level of the
player's best and never under 2. Some come out only at night, and each place may have one that comes out
now and then; the creatures the game gives are in no grass but where a map says so.

#### Scenario: a step in the grass
- **WHEN** the player steps on tall grass **THEN** now and then a creature of that place comes out, and on a path none does
- **WHEN** the player's best stands low **THEN** what comes out stays under it, and never under level 2
- **WHEN** it is night **THEN** those of the night come out too, and by day they do not
- **WHEN** the fight begins **THEN** it can be run from
- *Verifies:* `test_tall_grass_meets_wild_creatures_and_nothing_else_does`,
  `test_wild_creatures_stay_under_the_players_best`, `test_some_creatures_only_come_out_at_night`,
  `test_a_rare_creature_comes_out_now_and_then`, `test_tall_grass_starts_a_wild_fight_that_can_be_run_from`

### Requirement: Games of older versions open whole

A game kept by any version that was ever released SHALL open with its team, its box, its bag, its coins and
all it had done, and on ground that leads somewhere: when a map has grown at the top, on the same spot
of it, moved once and never twice.

#### Scenario: opened by this version
- **WHEN** a whole game kept by 0.20.1 is opened **THEN** nothing of it is lost, it stands where it was left and it walks on
- **WHEN** a game was kept on any tile of the maps of 0.20.1 **THEN** it opens on ground with a way out
- **WHEN** a game was kept in Meco before the map grew at the top **THEN** it wakes on the same paving, and saved and opened again it does not move
- **WHEN** a game has the first stamp of 0.15, or comes from before there was a bag **THEN** it loads whole, and has the bag that the first fight gives
- **WHEN** a game was kept behind something it had already opened **THEN** it stays there
- *Verifies:* `test_a_game_of_0_20_1_opens_whole_and_walks_on`,
  `test_a_game_saved_on_any_tile_of_an_older_version_opens_on_ground_that_leads_somewhere`,
  `test_a_game_kept_in_meco_before_it_grew_at_the_top_wakes_on_the_same_spot`,
  `test_a_game_saved_by_0_15_with_the_first_stamp_loads_whole`,
  `test_a_save_from_before_the_bag_gets_one_after_the_first_fight`,
  `test_a_game_kept_behind_an_obstacle_it_has_opened_stays_there`,
  `test_a_game_kept_behind_the_opened_bramble_stays_there`

### Requirement: The package holds the game and nothing else

What opens the game at any place for a test or a picture SHALL be the game itself with a way in, SHALL
stay out of the package, and the game SHALL take nothing from the command line. Tests SHALL keep their
games in a file of their own.

#### Scenario: what is left out
- **WHEN** the export's filter is read **THEN** the staging scene, the tests and the tools are left out, and no script of the game reads the command line
- **WHEN** a test keeps a game **THEN** it goes to the tests' own file
- *Verifies:* `test_the_debug_set_up_stays_out_of_the_package_and_the_game_does_not_lean_on_it`,
  `test_the_debug_set_up_is_the_game_itself_with_a_way_in`, `test_nothing_under_tools_is_imported`,
  `test_the_tests_keep_their_games_away_from_the_player_s`
