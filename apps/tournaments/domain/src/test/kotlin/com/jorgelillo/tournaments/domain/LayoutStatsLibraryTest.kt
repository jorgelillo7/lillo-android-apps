package com.jorgelillo.tournaments.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class LayoutStatsLibraryTest {

    private fun played(names: List<String>, id: String = "t", game: String = "Magic", seed: Int = 1): Tournament {
        var t = Tournaments.create(id, "Cup", 0, names, Format.ELIMINATION, game = game, random = Random(seed))
        while (Tournaments.pending(t).isNotEmpty()) t = Tournaments.record(t, Tournaments.pending(t).first(), 2, 1)
        return t
    }

    @Test
    fun twoSidedLayoutForEightPlayers() {
        val grid = BracketLayout.of(3)
        assertEquals(5, grid.columns)
        assertEquals(2, grid.rows)
        assertEquals(BracketLayout.Side.LEFT, grid.cell(1, 1)!!.side)
        assertEquals(BracketLayout.Side.RIGHT, grid.cell(1, 2)!!.side)
        assertEquals(4, grid.cell(1, 3)!!.column)
        assertEquals(0.5f, grid.cell(2, 0)!!.y)
        assertEquals(3, grid.cell(2, 1)!!.column)
        assertEquals(2, grid.cell(3, 0)!!.column)
        assertEquals(BracketLayout.Side.CENTER, grid.cell(3, 0)!!.side)
        assertEquals(7, grid.cells.size)
    }

    @Test
    fun aFinalAloneIsCentred() {
        assertEquals(1, BracketLayout.of(1).columns)
    }

    @Test
    fun championPathEndsAtTheFinal() {
        val t = played((1..8).map { "P$it" })
        val path = BracketLayout.pathOf(t, t.champion!!).sortedBy { it.round }
        assertEquals(3, path.size)
        assertEquals(listOf(1, 2, 3), path.map { it.round })
        assertEquals(t.round(Stage.ELIMINATION, t.eliminationRounds).single(), path.last())
    }

    @Test
    fun statsMatchPlayersByName() {
        val a = played(listOf("Pepe", "Luis", "Ana", "Marta"), id = "a")
        val b = played(listOf(" pepe ", "luis", "Ana"), id = "b", game = "Pokémon", seed = 7)
        val all = Stats.of(listOf(a, b))
        assertEquals(4, all.size)
        assertEquals(2, all.single { it.name.equals("pepe", true) }.tournaments)
        assertEquals(2, all.sumOf { it.titles })
        assertEquals(1, Stats.of(listOf(a, b), game = "pokémon").sumOf { it.titles })
        assertTrue(all.first().titles >= 1)
    }

    /** Titles first, then finals, then match win rate; each column counted per player. */
    @Test
    fun theHallOfFameRanksByTitlesThenFinalsThenWinRate() {
        fun players(vararg names: String) = names.mapIndexed { i, n -> Player(i + 1, n) }
        fun m(stage: Stage, round: Int, slot: Int, a: Int, b: Int, winsA: Int, winsB: Int) =
            Match(stage, round, slot, a, b, winsA, winsB)
        val e = Stage.ELIMINATION
        // X beats P and then Y in the final; Y beat Q to get there.
        val cup = Tournament(
            "cup",
            "Cup",
            epochDay = 0,
            players = players("X", "Y", "P", "Q"),
            matches = listOf(m(e, 1, 0, 1, 3, 2, 0), m(e, 1, 1, 2, 4, 2, 1), m(e, 2, 0, 1, 2, 2, 0))
        )
        // Three Swiss rounds, no cut: Lead wins all (the title), W wins two, L1 one, L2 none.
        val s = Stage.SWISS
        val league = Tournament(
            "league",
            "League",
            epochDay = 0,
            format = Format.SWISS,
            swissRounds = 3,
            players = players("Lead", "W", "L1", "L2"),
            matches = listOf(
                m(s, 1, 0, 1, 2, 2, 0),
                m(s, 1, 1, 3, 4, 2, 0),
                m(s, 2, 0, 2, 3, 2, 0),
                m(s, 2, 1, 1, 4, 2, 0),
                m(s, 3, 0, 2, 4, 2, 0),
                m(s, 3, 1, 1, 3, 2, 0)
            )
        )
        val rows = Stats.of(listOf(cup, league))
        fun row(name: String) = rows.single { it.name == name }

        assertEquals(1, row("X").titles)
        assertEquals(1, row("Lead").titles)
        assertEquals(1, row("X").finals)
        assertEquals(1, row("Y").finals)
        assertEquals(0, row("Lead").finals)
        assertEquals(0.5, row("Y").winRate)
        assertEquals(2.0 / 3, row("W").winRate)
        // X before Lead: same titles, more finals. Lead before Y: a title beats a final.
        // Y before W: a final beats a better win rate. W before L1: the win rate decides.
        assertEquals(listOf("X", "Lead", "Y", "W", "L1"), rows.take(5).map { it.name })
        assertEquals(setOf("P", "Q", "L2"), rows.drop(5).map { it.name }.toSet())
    }

    @Test
    fun csvQuotesCommas() {
        var t = Tournaments.create("t", "Cup, 2026", 0, listOf("Pepe", "Luis"), Format.ELIMINATION)
        t = Tournaments.record(t, t.matches.single(), 2, 0, "20 vidas a 0, \"fácil\"")
        val lines = Stats.csv(t) { "Final" }.lines()
        assertTrue(lines[1].startsWith("\"Cup, 2026\""))
        assertTrue(lines[1].endsWith("\"20 vidas a 0, \"\"fácil\"\"\""))
    }

    @Test
    fun importKeepsTheNewestCopy() {
        val t = Tournaments.create("t", "Cup", 0, listOf("Pepe", "Luis"), Format.ELIMINATION)
        val played = Tournaments.record(t, t.matches.single(), 2, 0)
        val (lib, added) = Library().import(t)
        assertEquals(Library.ImportResult.ADDED, added)
        val (updated, result) = lib.import(played)
        assertEquals(Library.ImportResult.UPDATED, result)
        assertEquals(Library.ImportResult.NEWER_HERE, updated.import(t).second)
        assertEquals(Library.ImportResult.ALREADY_UP_TO_DATE, updated.import(played).second)
        assertEquals(listOf("Pepe", "Luis"), updated.knownNames.sorted().reversed())
    }

    @Test
    fun theHomeListsTournamentsInProgressFirstThenTheMostRecent() {
        val finished = played(listOf("A", "B"), id = "finished").copy(epochDay = 30)
        val older = Tournaments.create("older", "Cup", 10, listOf("A", "B"), Format.ELIMINATION)
        val newer = Tournaments.create("newer", "Cup", 20, listOf("A", "B"), Format.ELIMINATION)
        val lib = Library(listOf(finished, older, newer))
        assertEquals(listOf("newer", "older", "finished"), lib.sorted.map { it.id })
    }

    @Test
    fun namesAndGamesUsedBeforeComeMostFrequentFirst() {
        fun t(id: String, game: String, vararg names: String) =
            Tournament(id, "Cup", game, epochDay = 0, players = names.mapIndexed { i, n -> Player(i + 1, n) })
        val lib = Library(
            listOf(t("1", "Magic", "Ann", "Bob"), t("2", "magic", "ANN", "Cat"), t("3", "Chess"), t("4", ""))
        )
        assertEquals(listOf("ANN", "Bob", "Cat"), lib.knownNames)
        assertEquals(listOf("magic", "Chess"), lib.knownGames)
    }

    /**
     * Only a newer copy of a tournament already here replaces something, so only that one is
     * asked about: a phone's own results could be in the copy it would overwrite.
     */
    @Test
    fun onlyANewerCopyReplacesWhatIsHere() {
        val t = Tournaments.create("t", "Cup", 0, listOf("Pepe", "Luis"), Format.ELIMINATION)
        val played = Tournaments.record(t, t.matches.single(), 2, 0)
        val lib = Library().save(t)
        assertEquals(t, lib.replacedBy(played))
        assertEquals(null, lib.replacedBy(t))
        assertEquals(null, lib.save(played).replacedBy(t))
        assertEquals(null, Library().replacedBy(played))
        assertEquals(0, t.playedMatches)
        assertEquals(1, played.playedMatches)
    }

    /**
     * Two phones each enter a different result on the same copy: both reach the same revision.
     * The other phone's copy is not "older": it is offered for replacing, and replacing stores it.
     */
    @Test
    fun aCopyAtTheSameRevisionWithOtherResultsIsOfferedForReplacing() {
        val t = Tournaments.create("t", "Cup", 0, listOf("A", "B", "C", "D"), Format.ELIMINATION, random = Random(1))
        val (first, second) = t.round(Stage.ELIMINATION, 1)
        val here = Tournaments.record(t, first, 2, 0)
        val there = Tournaments.record(t, second, 0, 2)
        assertEquals(here.revision, there.revision)
        val lib = Library().save(here)
        assertEquals(here, lib.replacedBy(there))
        val (replaced, result) = lib.replace(there)
        assertEquals(Library.ImportResult.UPDATED, result)
        assertEquals(there, replaced.tournament("t"))
        assertEquals(null, replaced.replacedBy(there))
    }

    /** A name, game or comment from a link that starts like a formula is written as text, not run by the spreadsheet. */
    @Test
    fun csvWritesFormulaLikeTextsAsText() {
        val names = listOf("=HYPERLINK(\"https://example.invalid\",\"Pepe\")", "@Luis")
        val created = Tournaments.create("t", "=1+1", 0, names, Format.ELIMINATION, game = "+Magic", random = Random(1))
        val t = Tournaments.record(created, created.matches.single(), 2, 0, "-gg")
        val row = Stats.csv(t) { "Final" }.lines()[1]
        assertTrue(row.startsWith("'=1+1,'+Magic,0,Final,1,"), row)
        assertTrue("\"'=HYPERLINK(" in row, row)
        assertTrue(",'@Luis," in row, row)
        assertTrue(row.endsWith(",'-gg"), row)
    }
}
