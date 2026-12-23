package com.jorgelillo.slipper.data

import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.SlipperSkin
import kotlin.test.assertEquals
import org.junit.Test

/** What users already have on their phones must keep reading after any change to the model. */
class StoredStateTest {
    @Test
    fun theSaveTheReleasedAppWritesStillReads() {
        val stored = """
            {
                "best": 1240,
                "runs": 31,
                "croquetas": 455,
                "dailyDay": 20400,
                "dailyBest": 860,
                "skin": "CHECKED",
                "muted": true
            }
        """.trimIndent()

        assertEquals(
            Saved(
                best = 1240,
                runs = 31,
                croquetas = 455,
                dailyDay = 20_400,
                dailyBest = 860,
                skin = SlipperSkin.CHECKED,
                muted = true
            ),
            JsonStore.decodeStored(Saved.serializer(), stored)
        )
    }

    @Test
    fun theGoldenCroquetasRecipesAndOutfitReadBackToo() {
        val stored = """{"golden": 7, "recipes": 2, "kidSkin": "PAJAMAS"}"""

        assertEquals(
            Saved(golden = 7, recipes = 2, kidSkin = KidSkin.PAJAMAS),
            JsonStore.decodeStored(Saved.serializer(), stored)
        )
    }

    @Test
    fun theStreakAndTheErrandsReadBackToo() {
        val stored = """{"dailyDay": 20800, "dailyStreak": 4, "errandsDay": 20800, "errandsDone": [0, 2]}"""

        assertEquals(
            Saved(dailyDay = 20_800, dailyStreak = 4, errandsDay = 20_800, errandsDone = setOf(0, 2)),
            JsonStore.decodeStored(Saved.serializer(), stored)
        )
    }

    @Test
    fun thePowerUpsAlreadyExplainedReadBackToo() {
        val stored = """{"runs": 4, "powersSeen": ["SANDWICH", "TUPPER"]}"""

        assertEquals(
            Saved(runs = 4, powersSeen = setOf(PowerKind.SANDWICH, PowerKind.TUPPER)),
            JsonStore.decodeStored(Saved.serializer(), stored)
        )
    }
}
