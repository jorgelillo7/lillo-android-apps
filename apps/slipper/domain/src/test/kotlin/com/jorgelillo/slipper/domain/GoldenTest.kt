package com.jorgelillo.slipper.domain

import com.jorgelillo.slipper.domain.GameConfig as C
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** The golden croqueta, the recipes it unlocks and the outfits the recipes unlock. */
class GoldenTest {
    private fun bare(croquetas: List<Croqueta>) = World(
        seed = 1,
        chunks = listOf(Chunk(0, -100.0, 1e9, Room.KITCHEN)),
        croquetas = croquetas,
        nextThrow = 1e9
    )

    private fun run(w: World, seconds: Double): World {
        var world = w
        repeat((seconds / C.STEP).toInt()) { world = Engine.step(world, Input.NONE) }
        return world
    }

    private fun goldenIn(seed: Long, index: Int) = House.build(seed, index, 0.0).croquetas.filter { it.golden }

    @Test
    fun aGoldenCroquetaIsWorth100AndCountsAsFiveWithoutTouchingTheCombo() {
        val w = run(bare(listOf(Croqueta(8.0, C.LOW_Y, golden = true))), 0.5)
        assertEquals(C.GOLDEN_COUNTS_AS, w.eaten)
        assertEquals(1, w.golden)
        assertEquals(C.GOLDEN_POINTS, w.bonus)
        assertEquals(0, w.combo, "the combo is for ordinary croquetas")
        assertEquals(C.GOLDEN_COUNTS_AS, w.angerEaten, "it is still a croqueta off her plate")
        assertEquals(C.GOLDEN_POINTS, w.events.single { it.kind == EventKind.GOLDEN }.value)
    }

    @Test
    fun aGoldenCroquetaInTheMiddleOfAChainLeavesTheChainGoing() {
        val w = run(
            bare(listOf(Croqueta(8.0, C.LOW_Y), Croqueta(14.0, C.LOW_Y, golden = true), Croqueta(20.0, C.LOW_Y))),
            0.9
        )
        assertEquals(2, w.combo)
        assertEquals(C.POINTS_PER_CROQUETA + C.GOLDEN_POINTS + 2 * C.POINTS_PER_CROQUETA, w.bonus)
    }

    @Test
    fun noGoldenCroquetaBeforeItsFirstChunk() {
        for (seed in 1L..1500L) {
            for (index in 0 until C.GOLDEN_FROM_CHUNK) {
                assertTrue(goldenIn(seed, index).isEmpty(), "seed $seed chunk $index")
            }
        }
    }

    @Test
    fun aGoldenCroquetaComesInAboutSixPercentOfTheChunksFromChunkEight() {
        val chunks = (1L..1500L).flatMap { seed -> (C.GOLDEN_FROM_CHUNK..40).map { seed to it } }
        val withGolden = chunks.count { (seed, index) -> goldenIn(seed, index).isNotEmpty() }
        assertEquals(C.GOLDEN_SHARE, withGolden.toDouble() / chunks.size, 0.01)
    }

    @Test
    fun theGoldenDrawComesFromItsOwnStreamOnly() {
        // Whether a chunk holds one is exactly the fifth stream's first draw: nothing else (the
        // house, the throws, the power-ups) takes part, so none of them can move because of it.
        for (seed in 1L..300L) {
            for (index in C.GOLDEN_FROM_CHUNK..40) {
                val expected = Streams.random(seed, Streams.GOLDEN, index).nextDouble() < C.GOLDEN_SHARE
                assertEquals(expected, goldenIn(seed, index).isNotEmpty(), "seed $seed chunk $index")
            }
        }
        assertEquals(5, Streams.GOLDEN)
    }

    @Test
    fun theGoldenCroquetaHangsHighOrSitsOnATableAndInsideItsChunk() {
        var onTable = 0
        var high = 0
        for (seed in 1L..1500L) {
            for (index in C.GOLDEN_FROM_CHUNK..40) {
                val built = House.build(seed, index, 100.0)
                val golden = built.croquetas.filter { it.golden }.ifEmpty { continue }.single()
                assertTrue(golden.x >= built.chunk.start, "inside the chunk")
                assertTrue(golden.x + C.CROQUETA_W <= built.chunk.end, "inside the chunk")
                val table = built.furniture.firstOrNull { it.kind == FurnitureKind.TABLE }
                if (table != null) {
                    assertEquals(FurnitureKind.TABLE.h + 0.5, golden.y, 1e-9)
                    assertTrue(golden.x >= table.x && golden.x + C.CROQUETA_W <= table.x + FurnitureKind.TABLE.w)
                    onTable++
                } else {
                    assertEquals(C.GOLDEN_Y, golden.y, 1e-9)
                    high++
                }
            }
        }
        assertTrue(onTable > 0 && high > 0, "both placements come up: $onTable on a table, $high high")
    }

    @Test
    fun theRunOfTheDayAlwaysHasExactlyOneGoldenCroquetaAtChunk15() {
        for (day in 20_000L..20_400L) {
            val seed = Daily.seed(day)
            assertTrue(Daily.isDaily(seed))
            assertEquals(1, goldenIn(seed, C.DAILY_GOLDEN_CHUNK).size, "day $day")
        }
        val others = (1L..400L).count { goldenIn(it, C.DAILY_GOLDEN_CHUNK).isNotEmpty() }
        assertTrue(others < 60, "an ordinary seed only has one at the usual rate ($others of 400)")
        assertFalse((1L..2000L).any { Daily.isDaily(it) })
    }

    @Test
    fun threeGoldenCroquetasUnlockARecipeUpToTwelve() {
        assertEquals(12, Recipe.entries.size)
        assertEquals(0, Recipe.unlockedBy(0))
        assertEquals(0, Recipe.unlockedBy(C.GOLDEN_PER_RECIPE - 1))
        assertEquals(1, Recipe.unlockedBy(C.GOLDEN_PER_RECIPE))
        assertEquals(4, Recipe.unlockedBy(13))
        assertEquals(12, Recipe.unlockedBy(C.GOLDEN_PER_RECIPE * 12))
        assertEquals(12, Recipe.unlockedBy(1_000), "there are only twelve")
    }

    @Test
    fun everyFourRecipesUnlockAnOutfit() {
        assertEquals(listOf(true, false, false, false), KidSkin.entries.map { it.unlocked(0) })
        assertEquals(listOf(true, false, false, false), KidSkin.entries.map { it.unlocked(3) })
        assertEquals(listOf(true, true, false, false), KidSkin.entries.map { it.unlocked(4) })
        assertEquals(listOf(true, true, true, false), KidSkin.entries.map { it.unlocked(8) })
        assertEquals(listOf(true, true, true, true), KidSkin.entries.map { it.unlocked(12) })
    }
}
