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
}
