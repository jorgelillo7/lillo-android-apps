package com.jorgelillo.slipper.domain

import com.jorgelillo.slipper.domain.GameConfig as C
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertTrue

/** What makes a run more than jumping: near misses, the combo, power-ups, the cat, the warnings. */
class FeaturesTest {
    private fun bare(
        furniture: List<Furniture> = emptyList(),
        slippers: List<Slipper> = emptyList(),
        croquetas: List<Croqueta> = emptyList(),
        cats: List<Cat> = emptyList(),
        powerUps: List<PowerUp> = emptyList()
    ) = World(
        seed = 1,
        chunks = listOf(Chunk(0, -100.0, 1e9, Room.KITCHEN)),
        furniture = furniture,
        slippers = slippers,
        croquetas = croquetas,
        cats = cats,
        powerUps = powerUps,
        nextThrow = 1e9
    )

    private fun run(w: World, seconds: Double, input: (World) -> Input = { Input.NONE }): World {
        var world = w
        repeat((seconds / C.STEP).toInt()) { world = Engine.step(world, input(world)) }
        return world
    }

    @Test
    fun aHighSlipperOverAStandingKidIsANearMissAndOpensTheGap() {
        val w0 = bare(slippers = listOf(Slipper(-4.0, SlipperKind.HIGH, speed = 70.0)))
        val w = run(w0, 0.5)
        assertEquals(1, w.nearMisses)
        assertEquals(C.NEAR_MISS_POINTS, w.bonus)
        assertTrue(w.gap > C.START_GAP - 1, "the near miss gained ground (${w.gap})")
    }

    @Test
    fun croquetasInARowBuildACombo() {
        // Three croquetas a few units apart: eaten well within the combo window.
        val w = run(bare(croquetas = listOf(Croqueta(10.0, 0.5), Croqueta(16.0, 0.5), Croqueta(22.0, 0.5))), 0.9)
        assertEquals(3, w.eaten)
        assertEquals(3, w.combo)
        assertEquals(10 + 20 + 30, w.bonus)
        assertEquals(listOf(10, 20, 30), w.events.filter { it.kind == EventKind.CROQUETA }.map { it.value })
    }

    @Test
    fun theComboResetsAfterAPause() {
        val far = C.RUN_SPEED * (C.COMBO_WINDOW + 1)
        val w = run(bare(croquetas = listOf(Croqueta(10.0, 0.5), Croqueta(10.0 + far, 0.5))), 4.0)
        assertEquals(2, w.eaten)
        assertEquals(20, w.bonus)
    }

    @Test
    fun theSandwichBlocksOneHit() {
        val w0 = bare(
            powerUps = listOf(PowerUp(PowerKind.SANDWICH, 6.0, 0.0)),
            furniture = listOf(Furniture(FurnitureKind.CHAIR, 30.0), Furniture(FurnitureKind.CHAIR, 60.0))
        )
        val afterFirst = run(w0, 1.2)
        assertNotNull(afterFirst.lastEvent(EventKind.BLOCKED))
        assertFalse(afterFirst.shield)
        assertEquals(null, afterFirst.lastEvent(EventKind.STUMBLE))
        val afterSecond = run(afterFirst, 1.5)
        assertNotNull(afterSecond.lastEvent(EventKind.STUMBLE), "the second chair trips him")
    }

    @Test
    fun skatesAreFasterAndCrashThroughFurniture() {
        val w0 = bare(
            powerUps = listOf(PowerUp(PowerKind.SKATES, 6.0, 0.0)),
            furniture = listOf(Furniture(FurnitureKind.CHAIR, 30.0))
        )
        val w = run(w0, 1.5)
        assertNotNull(w.lastEvent(EventKind.CRASH))
        assertEquals(0.0, w.kid.stumble)
        assertTrue(w.gap > C.START_GAP, "she falls behind while he skates (${w.gap})")
    }

    /** On skates the kid covers `SKATES_SPEED` times the ground he would on foot. */
    @Test
    fun onSkatesHeCoversMoreGround() {
        val onFoot = run(bare(), 2.0)
        val onSkates = run(bare().copy(skates = C.SKATES_TIME), 2.0)
        assertEquals(C.SKATES_SPEED, onSkates.distance / onFoot.distance, 1e-6)
        assertTrue(C.SKATES_SPEED > 1.0)
    }

    @Test
    fun theCatWalksTowardsTheKidAndTripsHim() {
        val w = run(bare(cats = listOf(Cat(40.0))), 1.5)
        assertTrue(w.cats.single().fled)
        assertNotNull(w.events.lastOrNull { it.kind == EventKind.STUMBLE })
    }

    @Test
    fun sheWindsUpBeforeEachThrowAndTheNextKindIsKnown() {
        var w = Engine.start(seed = 5)
        var windUpSteps = 0
        var lastThrow = 0.0
        var throwsSeen = 0
        repeat((40 / C.STEP).toInt()) {
            val next = Engine.step(w.copy(gap = C.MAX_GAP), Input.NONE)
            if (next.throws > w.throws) {
                assertEquals(w.nextKind, next.slippers.last().kind, "the warned kind is the thrown kind")
                // The second of a pair comes sooner than a wind-up; every other throw is warned in full.
                if (next.time - lastThrow > C.WIND_UP + 0.05) {
                    assertTrue(windUpSteps * C.STEP >= C.WIND_UP - 2 * C.STEP, "warned ${windUpSteps * C.STEP}s")
                }
                lastThrow = next.time
                throwsSeen++
                windUpSteps = 0
            } else if (next.windingUp) {
                windUpSteps++
            }
            w = next
        }
        assertTrue(throwsSeen > 10)
    }

    @Test
    fun laterSomeThrowsComeInPairs() {
        // Throw a long run without getting caught: keep the gap open by hand.
        var w = Engine.start(seed = 9)
        val gaps = mutableListOf<Double>()
        var lastThrow = 0.0
        repeat((90 / C.STEP).toInt()) {
            val next = Engine.step(w.copy(gap = C.MAX_GAP), Input.NONE)
            if (next.throws > w.throws) {
                gaps += next.time - lastThrow
                lastThrow = next.time
            }
            w = next
        }
        assertTrue(gaps.any { it < C.DOUBLE_GAP + 0.05 }, "a pair came: $gaps")
    }

    @Test
    fun theStartIsNeverEmpty() {
        val w = Engine.start(seed = 3)
        assertTrue(w.chunks.first().start < -20, "the house reaches behind the kid at the start")
    }

    @Test
    fun scoreIsDistanceAndBonus() {
        val w = bare().copy(distance = 100.0, bonus = 25)
        assertEquals((100 * C.POINTS_PER_UNIT).toInt() + 25, w.score)
    }

    // The tupper ("for later"): croquetas near him are eaten without making her angrier.

    /** A croqueta above his head: out of reach on foot, inside the tupper's box. */
    private val aloft = Croqueta(8.0, 13.0)

    @Test
    fun withTheTupperOpenCroquetasAroundHimAreEatenAndScore() {
        val without = Engine.step(bare(croquetas = listOf(aloft)), Input.NONE)
        assertEquals(0, without.eaten, "out of reach without the tupper")
        val w = Engine.step(bare(croquetas = listOf(aloft)).copy(tupper = C.TUPPER_TIME), Input.NONE)
        assertEquals(1, w.eaten)
        assertEquals(C.POINTS_PER_CROQUETA, w.bonus)
        assertTrue(w.croquetas.isEmpty())
    }

    @Test
    fun theTupperDoesNotMakeHerAngrier() {
        val tupper = Engine.step(bare(croquetas = listOf(aloft)).copy(tupper = C.TUPPER_TIME), Input.NONE)
        assertEquals(1, tupper.eaten)
        assertEquals(0, tupper.angerEaten)
        assertEquals(0.0, tupper.anger)
        val byHand = run(bare(croquetas = listOf(Croqueta(8.0, C.LOW_Y))), 0.5)
        assertEquals(1, byHand.angerEaten, "a croqueta eaten the normal way still angers her")
        assertEquals(C.ANGER_PER_CROQUETA, byHand.anger)
    }

    @Test
    fun theTupperReachIsA28By20BoxAroundTheKid() {
        // The kid is 7 wide at x = 0, so the box spans x -10.5..17.5 and, with him on the floor, y -4.5..15.5.
        fun eatenAt(x: Double, y: Double) =
            Engine.step(bare(croquetas = listOf(Croqueta(x, y))).copy(tupper = C.TUPPER_TIME), Input.NONE).eaten
        assertEquals(1, eatenAt(x = 13.0, y = 6.0), "inside, to the front")
        assertEquals(1, eatenAt(x = -12.0, y = 6.0), "inside, behind (its right edge reaches in)")
        assertEquals(0, eatenAt(x = 19.0, y = 6.0), "too far ahead")
        assertEquals(0, eatenAt(x = 8.0, y = 17.0), "too high")
    }

    @Test
    fun theTupperRunsOutAfterItsTime() {
        val w = run(bare().copy(tupper = C.TUPPER_TIME), C.TUPPER_TIME + 0.1)
        assertEquals(0.0, w.tupper)
        val later = Engine.step(w.copy(croquetas = listOf(Croqueta(w.distance + 8.0, 13.0))), Input.NONE)
        assertEquals(0, later.eaten)
    }

    @Test
    fun pickingUpTheTupperOpensItForItsTime() {
        val w = Engine.step(bare(powerUps = listOf(PowerUp(PowerKind.TUPPER, 2.0, 0.0))), Input.NONE)
        assertEquals(C.TUPPER_TIME, w.tupper)
    }

    private fun powerKinds(seeds: LongRange = 1L..400L, chunks: IntRange = C.POWERS_FROM_CHUNK..60) =
        seeds.flatMap { seed -> chunks.flatMap { House.build(seed, it, 0.0).powerUps } }

    @Test
    fun aChunkGetsAPowerUpAtThePowerShareAndTheKindsAreSplitSandwichSkatesTupper() {
        val chunks = 400 * (60 - C.POWERS_FROM_CHUNK + 1)
        val all = powerKinds().groupingBy { it.kind }.eachCount()
        val total = all.values.sum()
        assertEquals(C.POWER_SHARE, total.toDouble() / chunks, 0.02)
        fun share(k: PowerKind) = (all[k] ?: 0).toDouble() / total
        assertEquals(C.SANDWICH_SHARE, share(PowerKind.SANDWICH), 0.04)
        assertEquals(C.SKATES_SHARE, share(PowerKind.SKATES), 0.04)
        assertEquals(1 - C.SANDWICH_SHARE - C.SKATES_SHARE, share(PowerKind.TUPPER), 0.04)
    }

    // The TV remote: she watches her soap opera instead of throwing.

    private fun livingRoomChunks() = (C.REMOTE_FROM_CHUNK..80).filter { House.room(it) == Room.LIVING_ROOM }

    @Test
    fun theRemoteOnlyAppearsInTheLivingRoomFromItsChunkOn() {
        val remotes = (1L..300L).flatMap { seed ->
            (C.POWERS_FROM_CHUNK..80).flatMap { index ->
                House.build(seed, index, 0.0).powerUps.filter { it.kind == PowerKind.REMOTE }.map { index }
            }
        }
        assertTrue(remotes.isNotEmpty(), "it does come up")
        assertTrue(remotes.all { it >= C.REMOTE_FROM_CHUNK && House.room(it) == Room.LIVING_ROOM }, "$remotes")
    }

    @Test
    fun inTheLivingRoomTheRemoteTakesItsShareAndTheSandwichDrops() {
        val powers = (1L..600L).flatMap { seed ->
            livingRoomChunks().flatMap { House.build(seed, it, 0.0).powerUps }
        }.groupingBy { it.kind }.eachCount()
        val total = powers.values.sum().toDouble()
        fun share(k: PowerKind) = (powers[k] ?: 0) / total
        assertEquals(C.REMOTE_SHARE, share(PowerKind.REMOTE), 0.03)
        assertEquals(C.SANDWICH_SHARE_WITH_REMOTE, share(PowerKind.SANDWICH), 0.03)
        val rest = 1 - C.REMOTE_SHARE - C.SANDWICH_SHARE_WITH_REMOTE
        val skatesOfRest = C.SKATES_SHARE / (1 - C.SANDWICH_SHARE)
        assertEquals(rest * skatesOfRest, share(PowerKind.SKATES), 0.03)
        assertEquals(rest * (1 - skatesOfRest), share(PowerKind.TUPPER), 0.03)
    }

    @Test
    fun pickingUpTheRemoteStartsTheSoapOpera() {
        val w = Engine.step(bare(powerUps = listOf(PowerUp(PowerKind.REMOTE, 2.0, 0.0))), Input.NONE)
        assertEquals(C.REMOTE_TIME, w.remote)
    }

    @Test
    fun whileTheRemoteIsOnSheFallsBehindFasterAndFurther() {
        val full = bare().copy(gap = C.MAX_GAP)
        val calm = run(full, 2.0)
        val watching = run(full.copy(remote = C.REMOTE_TIME), 2.0)
        assertEquals(C.MAX_GAP, calm.gap, 1e-9)
        assertEquals(C.MAX_GAP + C.REMOTE_EXTRA_GAP, watching.gap, 1e-9)
        val slow = bare().copy(gap = 12.0)
        val closer = run(slow, 1.0).gap
        val far = run(slow.copy(remote = C.REMOTE_TIME), 1.0).gap
        val kidSpeed = Engine.runSpeed(0.5)
        assertTrue(far - closer > kidSpeed * (1 - C.REMOTE_PACE - 0.93) * 0.8, "far $far vs $closer")
    }

    /** With the remote she runs at `REMOTE_PACE` of his speed instead of `GRANDMA_PACE`: the gap opens that much faster. */
    @Test
    fun fromACloserGapTheRemoteOpensItAtHerSlowerPace() {
        val slow = bare().copy(gap = 12.0)
        val closer = run(slow, 1.0).gap
        val far = run(slow.copy(remote = C.REMOTE_TIME), 1.0).gap
        val kidSpeed = Engine.runSpeed(0.5)
        assertTrue(C.GRANDMA_PACE > C.REMOTE_PACE)
        assertTrue(far - closer > kidSpeed * (C.GRANDMA_PACE - C.REMOTE_PACE) * 0.9, "far $far vs $closer")
        assertTrue(far < C.MAX_GAP + C.REMOTE_EXTRA_GAP, "not capped: the pace is what is measured")
    }

    @Test
    fun whileTheRemoteIsOnSheDoesNotWindUpOrThrowButTheThrowsStillAdvance() {
        // Same seed and inputs; one run has the remote on from the start, so every throw due in
        // the window is dropped. The schedule (count, next time, next kind) must not move.
        var calm = Engine.start(seed = 11)
        var watching = Engine.start(seed = 11).copy(remote = C.REMOTE_TIME)
        repeat((8 / C.STEP).toInt()) {
            calm = Engine.step(calm.copy(gap = C.MAX_GAP), Input.NONE)
            watching = Engine.step(watching.copy(gap = C.MAX_GAP), Input.NONE)
            assertEquals(calm.throws, watching.throws, "at ${calm.time}")
            assertEquals(calm.nextThrow, watching.nextThrow)
            assertEquals(calm.nextKind, watching.nextKind)
            if (watching.remote > 0) {
                assertTrue(watching.slippers.isEmpty(), "no slipper while she watches (${watching.time})")
                assertFalse(watching.windingUp)
            }
        }
        assertTrue(calm.throws > 1)
        assertTrue(watching.slippers.isNotEmpty() || watching.throws > 0)
    }

    // Anger cools: a stretch without stumbling takes one croqueta's worth off every few seconds.

    private fun angry(furniture: List<Furniture> = emptyList(), shield: Boolean = false) =
        bare(furniture = furniture).copy(angerEaten = 10, gap = C.MAX_GAP, shield = shield)

    @Test
    fun everyFiveSecondsWithoutStumblingAngerDropsByOneCroquetasWorth() {
        assertEquals(10, run(angry(), C.ANGER_COOL_EVERY - 0.1).angerEaten)
        assertEquals(9, run(angry(), C.ANGER_COOL_EVERY + 0.1).angerEaten)
        assertEquals(8, run(angry(), 2 * C.ANGER_COOL_EVERY + 0.1).angerEaten)
        assertEquals(10 * C.ANGER_PER_CROQUETA - C.ANGER_PER_CROQUETA, run(angry(), 5.1).anger, 1e-9)
    }

    @Test
    fun angerNeverGoesBelowZeroAndCoolingBanksNothing() {
        val calm = run(angry().copy(angerEaten = 1), 30.0)
        assertEquals(0, calm.angerEaten)
        assertEquals(0.0, calm.anger)
        val after = run(calm.copy(croquetas = listOf(Croqueta(calm.distance + 8, C.LOW_Y))), 0.5)
        assertEquals(1, after.angerEaten, "the next croqueta angers her in full")
    }

    @Test
    fun aStumbleRestartsTheCooling() {
        val chair = listOf(Furniture(FurnitureKind.CHAIR, 125.0))
        val tripped = run(angry(chair), 5.1)
        assertTrue(tripped.furniture.single().bumped)
        assertEquals(10, tripped.angerEaten, "the stumble at about 4 s pushed the first drop later")
        assertEquals(9, run(angry(chair), 9.5).angerEaten)
    }

    @Test
    fun aTripTheSandwichBlocksDoesNotRestartTheCooling() {
        val chair = listOf(Furniture(FurnitureKind.CHAIR, 125.0))
        val w = run(angry(chair, shield = true), 5.1)
        assertTrue(w.furniture.single().bumped)
        assertEquals(9, w.angerEaten)
    }

    @Test
    fun aPowerUpFloatsAtAVariedPlaceAndHeightInsideItsChunk() {
        val seen = mutableSetOf<Double>()
        val offsets = mutableListOf<Double>()
        for (seed in 1L..300L) {
            for (index in C.POWERS_FROM_CHUNK..40) {
                val built = House.build(seed, index, 100.0)
                for (p in built.powerUps) {
                    assertTrue(p.x >= built.chunk.start && p.x + C.POWER_W <= built.chunk.end, "inside the chunk")
                    assertTrue(p.y in C.POWER_HEIGHTS, "height ${p.y}")
                    seen += p.y
                    offsets += p.x - built.chunk.start
                }
            }
        }
        assertEquals(C.POWER_HEIGHTS.toSet(), seen, "every height comes up")
        assertTrue(offsets.max() - offsets.min() > 15, "the place varies along the chunk")
    }
}
