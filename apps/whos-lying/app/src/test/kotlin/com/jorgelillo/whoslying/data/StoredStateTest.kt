package com.jorgelillo.whoslying.data

import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.whoslying.domain.Entry
import com.jorgelillo.whoslying.domain.GameMode
import com.jorgelillo.whoslying.domain.GameSettings
import com.jorgelillo.whoslying.domain.PlayerStats
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlinx.serialization.json.Json
import org.junit.Test

/** What users already have on their phones must keep reading after any change to the model. */
class StoredStateTest {
    @Test
    fun theStateTheReleasedAppWritesStillReads() {
        val stored = """
            {
                "players": [
                    "Ana",
                    "Bea",
                    "Carlos"
                ],
                "settings": {
                    "mode": "BLIND",
                    "impostors": 2,
                    "chaos": true,
                    "packIds": [
                        "food"
                    ],
                    "discussionSeconds": 120
                },
                "customPacks": [
                    {
                        "id": "mine-1",
                        "name": "Office",
                        "emoji": "🏢",
                        "entries": [
                            {
                                "word": "Stapler",
                                "decoys": [
                                    "Clip"
                                ]
                            },
                            {
                                "word": "Printer"
                            }
                        ],
                        "custom": true
                    }
                ],
                "recentWords": [
                    "Pan"
                ],
                "scores": {
                    "Ana": 3
                },
                "roundsPlayed": 2,
                "welcomeSeen": true
            }
        """.trimIndent()

        val saved = JsonStore.decodeStored(SavedState.serializer(), stored)

        assertEquals(listOf("Ana", "Bea", "Carlos"), saved.players)
        assertEquals(GameMode.CHAOS, saved.settings.mode, "the old chaos switch is now the Chaos mode")
        assertEquals(2, saved.settings.impostors)
        assertEquals(setOf("food"), saved.settings.packIds)
        assertEquals(120, saved.settings.discussionSeconds)
        val pack = saved.customPacks.single()
        assertEquals("Office", pack.name)
        assertEquals(listOf(Entry("Stapler", listOf("Clip")), Entry("Printer")), pack.entries)
        assertEquals(mapOf("Ana" to 3), saved.scores)
        assertEquals(2, saved.roundsPlayed)
        assertTrue(saved.welcomeSeen)
        assertEquals(emptyMap(), saved.stats, "no stats before the version that keeps them")
    }

    /** The stats as the app writes them: a renamed field would lose them silently. */
    @Test
    fun thePlayersStatsStillRead() {
        val stored = """{"stats": {"Ana": {"impostor": 3, "impostorWins": 2, "caught": 1, "civilian": 5,
            "civilianWins": 4, "journalist": 2, "journalistWins": 1}, "Bea": {}}}"""
        assertEquals(
            mapOf("Ana" to PlayerStats(3, 2, 1, 5, 4, 2, 1), "Bea" to PlayerStats()),
            JsonStore.decodeStored(SavedState.serializer(), stored).stats
        )
    }

    /** The settings as the current app writes them, field by field: a rename would lose them silently. */
    @Test
    fun theSettingsTheCurrentAppWritesStillRead() {
        val stored = """
            {
                "settings": {
                    "mode": "MYSTERIOUS",
                    "impostors": 0,
                    "impostorHint": false,
                    "impostorLastGuess": true,
                    "journalists": 2,
                    "packIds": ["food", "custom-1"],
                    "discussionSeconds": 300,
                    "drawing": true,
                    "rounds": 5
                }
            }
        """.trimIndent()

        assertEquals(
            GameSettings(
                mode = GameMode.MYSTERIOUS,
                impostors = 0,
                impostorHint = false,
                impostorLastGuess = true,
                journalists = 2,
                packIds = setOf("food", "custom-1"),
                discussionSeconds = 300,
                drawing = true,
                rounds = 5
            ),
            JsonStore.decodeStored(SavedState.serializer(), stored).settings
        )
    }

    @Test
    fun theModesOfEarlierVersionsMapOntoTheNewOnes() {
        fun read(settings: String) =
            JsonStore.decodeStored(SavedState.serializer(), """{"settings": $settings}""").settings

        assertEquals(GameSettings(GameMode.MYSTERIOUS), read("""{"mode": "CLASSIC"}"""))
        assertEquals(
            GameSettings(GameMode.ORIGINAL, impostorHint = false),
            read("""{"mode": "BLIND", "categoryHint": true}""")
        )
        assertEquals(GameSettings(GameMode.MYSTERIOUS, journalists = 1), read("""{"mode": "DRIFTER"}"""))
        assertEquals(GameSettings(GameMode.CHAOS), read("""{"mode": "CLASSIC", "chaos": true}"""))
        assertEquals(GameSettings(), read("""{"mode": "SOMETHING_NEWER"}"""))
    }

    @Test
    fun theNewSettingsReadBackAsWritten() {
        for (settings in listOf(
            GameSettings(GameMode.MYSTERIOUS, impostors = 0, impostorHint = false, journalists = 2, rounds = 5),
            GameSettings(GameMode.ORIGINAL, impostorLastGuess = true)
        )) {
            val json = Json.encodeToString(SavedState.serializer(), SavedState(settings = settings))
            // Compact JSON: a key reads `"chaos":`, with no space.
            assertFalse("CLASSIC" in json || "\"chaos\":" in json, json)
            assertEquals(settings, JsonStore.decodeStored(SavedState.serializer(), json).settings)
        }
    }
}
