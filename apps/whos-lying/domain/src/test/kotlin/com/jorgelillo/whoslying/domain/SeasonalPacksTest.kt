package com.jorgelillo.whoslying.domain

import java.time.LocalDate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class SeasonalPacksTest {

    private fun offered(date: String, language: String = "es") =
        SeasonalPacks.inSeason(language, LocalDate.parse(date)).map { it.id }

    @Test
    fun theChristmasPackIsOfferedFromDecemberToEpiphany() {
        for (language in listOf("es", "en")) {
            for (day in listOf("2026-12-01", "2026-12-24", "2027-01-01", "2027-01-06", "2028-12-31")) {
                assertEquals(listOf("christmas"), offered(day, language), "$language $day")
            }
            for (day in listOf("2026-11-30", "2027-01-07", "2027-07-15", "2028-02-29")) {
                assertEquals(emptyList(), offered(day, language), "$language $day")
            }
        }
        assertEquals(SeasonalPacks.CHRISTMAS, SeasonalPacks.seasonOf("christmas"))
        assertNull(SeasonalPacks.seasonOf("food"))
    }

    @Test
    fun aSeasonWithinOneYearHasBothEnds() {
        val summer = Season(java.time.MonthDay.of(6, 21), java.time.MonthDay.of(9, 22))
        assertTrue(LocalDate.parse("2027-06-21") in summer)
        assertTrue(LocalDate.parse("2027-09-22") in summer)
        assertFalse(LocalDate.parse("2027-09-23") in summer)
        assertFalse(LocalDate.parse("2027-01-01") in summer)
    }

    @Test
    fun seasonalPacksAreWellFormedAndRepeatNoBuiltInWord() {
        for (language in listOf("es", "en")) {
            val seasonal = SeasonalPacks.all(language).map { it.pack }
            val builtIn = WordPacks.builtIn(language)
            assertTrue(seasonal.isNotEmpty())
            assertTrue(seasonal.none { pack -> builtIn.any { it.id == pack.id } }, "ids clash in $language")
            for (p in seasonal) {
                assertFalse(p.custom)
                assertTrue(SeasonalPacks.isSeasonal(p))
                assertTrue(p.entries.size >= 30, "${p.name} has ${p.entries.size} words")
                p.entries.forEach { e ->
                    assertEquals(2, e.decoys.size, "similar words for ${e.word}")
                    e.decoys.forEach { assertNotEquals(Rules.normalize(e.word), Rules.normalize(it)) }
                }
            }
            val words = (builtIn + seasonal).flatMap { p -> p.entries.map { Rules.normalize(it.word) } }
            assertEquals(
                emptyMap(),
                words.groupingBy {
                    it
                }.eachCount().filterValues { it > 1 },
                "repeated in $language"
            )
        }
        assertEquals(
            SeasonalPacks.all("es").map { it.pack.id to it.season },
            SeasonalPacks.all("en").map { it.pack.id to it.season }
        )
        assertFalse(SeasonalPacks.isSeasonal(SeasonalPacks.all("en").first().pack.copy(custom = true)))
    }
}
