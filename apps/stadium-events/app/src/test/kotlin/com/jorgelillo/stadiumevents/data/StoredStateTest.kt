package com.jorgelillo.stadiumevents.data

import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.stadiumevents.domain.AppState
import com.jorgelillo.stadiumevents.domain.EventFeed
import com.jorgelillo.stadiumevents.domain.Kind
import com.jorgelillo.stadiumevents.domain.Level
import com.jorgelillo.stadiumevents.domain.StadiumEvent
import java.time.LocalDate
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.serialization.json.Json
import org.junit.Test

/** What users already have on their phones must keep reading after any change to the model. */
class StoredStateTest {
    @Test
    fun theStateTheReleasedAppWritesStillReads() {
        val stored = """
            {
                "feed": {
                    "version": 1,
                    "events": [
                        {
                            "id": "espana-vs-inglaterra",
                            "title": "España vs Inglaterra",
                            "kind": "match",
                            "level": "max",
                            "days": ["2026-11-15"],
                            "time": "20:45",
                            "competition": "UEFA Nations League"
                        }
                    ]
                },
                "fetchedAt": 1795000000000,
                "notificationsAsked": true
            }
        """.trimIndent()

        val event = StadiumEvent(
            "espana-vs-inglaterra",
            "España vs Inglaterra",
            Kind.MATCH,
            Level.MAX,
            listOf("2026-11-15"),
            time = "20:45",
            competition = "UEFA Nations League"
        )
        assertEquals(
            AppState(EventFeed(events = listOf(event)), fetchedAt = 1_795_000_000_000L, notificationsAsked = true),
            JsonStore.decodeStored(AppState.serializer(), stored)
        )
    }

    /** Every field the current app writes, by name, each away from its default: a renamed field would drop the user's copy. */
    @Test
    fun theStateTheCurrentAppWritesStillReads() {
        val stored = """
            {
                "feed": {
                    "version": 2,
                    "events": [
                        {
                            "id": "atletico-vs-racing",
                            "title": "Atlético de Madrid vs Racing",
                            "kind": "match",
                            "level": "max",
                            "days": ["2027-01-09", "2027-01-10"],
                            "either": true,
                            "time": "18:30",
                            "competition": "LaLiga",
                            "url": "https://www.riyadhairmetropolitano.com/eventos/atletico-vs-racing"
                        }
                    ]
                },
                "fetchedAt": 1795000000000,
                "notificationsAsked": true,
                "remindedFor": "2027-01-09"
            }
        """.trimIndent()

        val event = StadiumEvent(
            "atletico-vs-racing",
            "Atlético de Madrid vs Racing",
            Kind.MATCH,
            Level.MAX,
            listOf("2027-01-09", "2027-01-10"),
            either = true,
            time = "18:30",
            competition = "LaLiga",
            url = "https://www.riyadhairmetropolitano.com/eventos/atletico-vs-racing"
        )
        assertEquals(
            AppState(
                EventFeed(version = 2, events = listOf(event)),
                fetchedAt = 1_795_000_000_000L,
                notificationsAsked = true,
                remindedFor = LocalDate.of(2027, 1, 9)
            ),
            JsonStore.decodeStored(AppState.serializer(), stored)
        )
    }

    @Test
    fun theDayLastRemindedIsWrittenAsAnIsoDate() {
        val written = Json.encodeToString(AppState.serializer(), AppState(remindedFor = LocalDate.of(2026, 11, 15)))
        assertTrue("\"remindedFor\":\"2026-11-15\"" in written, written)
    }

    @Test
    fun theDayLastRemindedIsStoredAsADate() {
        val stored = """{"notificationsAsked": true, "remindedFor": "2026-11-15"}"""
        assertEquals(LocalDate.of(2026, 11, 15), JsonStore.decodeStored(AppState.serializer(), stored).remindedFor)
    }
}
