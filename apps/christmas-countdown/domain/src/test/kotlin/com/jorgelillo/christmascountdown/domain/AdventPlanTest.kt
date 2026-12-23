package com.jorgelillo.christmascountdown.domain

import java.security.MessageDigest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

class AdventPlanTest {

    private val years = AdventPlan.FIRST_YEAR..AdventPlan.FIRST_YEAR + 12

    @Test
    fun everyDoorHasSomethingAndNothingRepeatsInAYear() {
        for (year in years) {
            val plan = AdventPlan.forYear(year)
            assertEquals((1..24).toSet(), plan.keys, "year $year")
            assertEquals(plan.size, plan.values.toSet().size, "repeat in $year")
        }
    }

    @Test
    fun christmasEveIsAlwaysDoor24() {
        for (year in years) {
            assertEquals(
                AdventDoor.Activity(AdventActivity.CHRISTMAS_EVE),
                AdventPlan.forYear(year)[24]
            )
        }
    }

    @Test
    fun activitiesStayInTheirBlockAndSongsBetweenThe8thAndThe23rd() {
        for (year in years) {
            val plan = AdventPlan.forYear(year)
            val songDays = plan.filterValues { it is AdventDoor.Song }.keys
            assertTrue(songDays.size in 2..3, "year $year: ${songDays.size} songs")
            assertTrue(songDays.all { it in 8..23 })
            plan.forEach { (day, door) ->
                if (door is AdventDoor.Activity &&
                    day != 24
                ) {
                    assertTrue(day in door.activity.block!!.days, "$year: $door on $day")
                }
            }
        }
    }

    @Test
    fun theCalendarChangesEveryYearAndEverythingComesRound() {
        assertNotEquals(AdventPlan.forYear(2026), AdventPlan.forYear(2027))
        // After three Decembers every activity has been out at least once…
        val firstThree = (2026..2028).flatMap { AdventPlan.forYear(it).values }.toSet()
        AdventActivity.entries.forEach { assertTrue(AdventDoor.Activity(it) in firstThree, "$it never came out") }
        // …and the least-used rule keeps uses within one of each other in every block.
        val uses = years.flatMap { AdventPlan.forYear(it).values }.filterIsInstance<AdventDoor.Activity>()
            .groupingBy { it.activity }.eachCount()
        for (block in AdventBlock.entries) {
            val counts = AdventActivity.entries.filter { it.block == block }.map { uses[it] ?: 0 }
            assertTrue(counts.max() - counts.min() <= 1, "$block uneven: $counts")
        }
    }

    @Test
    fun the2026CalendarNeverChanges() {
        // Snapshot: users see this calendar from December 2026, and later years are computed from it.
        val actual = (1..24).joinToString(",") { day ->
            when (val door = AdventPlan.forYear(2026).getValue(day)) {
                is AdventDoor.Activity -> door.activity.name
                is AdventDoor.Song -> "♪" + door.song.name
            }
        }
        assertEquals(EXPECTED_2026, actual)
    }

    /** What every phone shows from 2026 to 2040. A new entry changes it from its first year on, and only then is it taken again. */
    @Test
    fun thePoolOfTodayGivesTheSameCalendarsAsEver() {
        val calendars = (2026..2040).joinToString("\n") { year -> listing(AdventPlan.forYear(year)) }
        val digest = MessageDigest.getInstance("SHA-256").digest(calendars.toByteArray())
        assertEquals(CALENDARS_2026_TO_2040, digest.joinToString("") { "%02x".format(it) })
    }

    /** An entry that joins in 2029 changes no calendar before it, and then comes out like any other. */
    @Test
    fun aLaterEntryLeavesTheYearsBeforeItAlone() {
        fun calendar(year: Int, joins: Int) = AdventPlan.forYear(
            year,
            { if (it == AdventActivity.COOKIES) joins else AdventPlan.FIRST_YEAR },
            { if (it == AdventSong.LAST_CHRISTMAS) joins else AdventPlan.FIRST_YEAR }
        )
        val cookies = AdventDoor.Activity(AdventActivity.COOKIES)
        for (year in 2026..2028) {
            assertEquals(calendar(year, joins = 9999), calendar(year, joins = 2029), "$year")
            assertTrue(cookies !in calendar(year, joins = 2029).values)
        }
        // With the pool of 2029 on: as often as the others, not every year until it catches up.
        val uses = (2029..2040).count { cookies in calendar(it, joins = 2029).values }
        val others = AdventActivity.entries.filter { it.block == AdventBlock.AT_HOME && it != AdventActivity.COOKIES }
            .map { other -> (2029..2040).count { AdventDoor.Activity(other) in calendar(it, joins = 2029).values } }
        assertTrue(uses in others.min() - 1..others.max() + 1, "$uses against $others")
    }

    private fun listing(plan: Map<Int, AdventDoor>) = (1..24).joinToString(",") { day ->
        when (val door = plan.getValue(day)) {
            is AdventDoor.Activity -> door.activity.name
            is AdventDoor.Song -> "♪" + door.song.name
        }
    }

    @Test
    fun aYearsPlanIsStable() {
        assertEquals(AdventPlan.forYear(2026), AdventPlan.forYear(2026))
        assertEquals(AdventPlan.forYear(2020), AdventPlan.forYear(2026)) // before the first year: the first year
    }

    private companion object {
        const val CALENDARS_2026_TO_2040 = "b9753cd9660a5f6e7095b408039d31860f8782524711f9ef5827c043da94bfcc"

        const val EXPECTED_2026 = "PAPER_CHAIN,TABLE_WREATH,STOCKING,TREE_ORNAMENT,WINDOW_LIGHTS,NATIVITY_OR_TREE," +
            "GLITTER_PINECONES,SNOW_GLOBE,CHRISTMAS_CARDS,POLVORONES,JAR_LANTERN,CHOCOLATE_CHURROS,FAMILY_STORY," +
            "TREE_PIZZA,MOVIE_NIGHT,SOCK_SNOWMAN,♪CAMPANA_SOBRE_CAMPANA,♪JINGLE_BELL_ROCK,CHRISTMAS_MARKET," +
            "♪BURRITO_SABANERO,DONATE,ICE_SKATING,CAROL_KARAOKE,CHRISTMAS_EVE"
    }
}
