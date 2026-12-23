package com.jorgelillo.decisionwheel.data

import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.decisionwheel.domain.AppState
import com.jorgelillo.decisionwheel.domain.Decision
import kotlin.test.assertEquals
import org.junit.Test

/** What users already have on their phones must keep reading after any change to the model. */
class StoredStateTest {
    @Test
    fun theStateTheReleasedAppWritesStillReads() {
        val stored = """
            {
                "wheels": [
                    {
                        "id": "w1",
                        "name": "Lunch",
                        "options": [
                            "Pizza",
                            "Sushi",
                            "Tacos"
                        ],
                        "favorite": true
                    },
                    {
                        "id": "w2",
                        "name": "Friday",
                        "options": [
                            "Cinema",
                            "Bowling"
                        ]
                    }
                ],
                "history": [
                    {
                        "wheelId": "w1",
                        "option": "Pizza",
                        "atEpochMillis": 1760000000000
                    }
                ],
                "avoidRepeats": false,
                "soundOn": false
            }
        """.trimIndent()

        val state = JsonStore.decodeStored(AppState.serializer(), stored)

        assertEquals(listOf("Lunch", "Friday"), state.wheels.map { it.name })
        assertEquals(listOf(true, false), state.wheels.map { it.favorite })
        assertEquals(listOf("Pizza", "Sushi", "Tacos"), state.wheel("w1")!!.options)
        assertEquals(listOf(Decision("w1", "Pizza", 1_760_000_000_000)), state.history)
        assertEquals(listOf(emptyMap(), emptyMap()), state.wheels.map { it.chances }, "one chance each")
        assertEquals(false, state.avoidRepeats)
        assertEquals(false, state.soundOn)
    }

    @Test
    fun theChancesOfAnOptionStillRead() {
        val stored = """{"wheels":[{"id":"a","name":"A","options":["1","2"],"chances":{"2":3}}]}"""
        assertEquals(mapOf("2" to 3), JsonStore.decodeStored(AppState.serializer(), stored).wheels.single().chances)
    }

    @Test
    fun stateSavedByVersion1StillLoads() {
        // 1.0 saved wheels without the favorite field.
        val v1 = """{"wheels":[{"id":"a","name":"A","options":["1","2"]}],"history":[]}"""
        val state = JsonStore.decodeStored(AppState.serializer(), v1)
        assertEquals(false, state.wheels.single().favorite)
    }
}
