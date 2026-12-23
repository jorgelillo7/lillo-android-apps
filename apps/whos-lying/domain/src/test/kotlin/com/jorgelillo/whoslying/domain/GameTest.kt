package com.jorgelillo.whoslying.domain

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class GameTest {

    private val players = listOf("Ana", "Bea", "Carlos", "Dani", "Eva")
    private val pack =
        WordPack("p", "Lugares", "🗺️", listOf(Entry("Playa", listOf("Piscina")), Entry("Cine", listOf("Teatro"))))

    private fun deal(settings: GameSettings, seed: Int = 1, who: List<String> = players) =
        Game.deal(who, settings, pack, pack.entries.first(), Random(seed))

    private val mysterious = GameSettings(GameMode.MYSTERIOUS)
    private val withJournalist = GameSettings(GameMode.MYSTERIOUS, journalists = 1)

    @Test
    fun originalTellsEveryoneTheirRoleAndTheHintIsTheSimilarWord() {
        for (hint in listOf(true, false)) {
            val game = deal(GameSettings(GameMode.ORIGINAL, impostors = 2, impostorHint = hint))
            val impostors = game.cards.filter { it.role == Role.IMPOSTOR }
            assertEquals(2, impostors.size)
            assertTrue(impostors.all { it.word == null && it.knowsRole }, "hint=$hint")
            assertTrue(impostors.all { it.hint == if (hint) "Piscina" else null }, "hint=$hint")
            assertTrue(game.cards.filter { it.role == Role.CIVILIAN }.all { it.word == "Playa" && it.knowsRole })
        }
    }

    @Test
    fun mysteriousImpostorGetsTheSimilarWordAndDoesNotKnow() {
        val game = deal(mysterious)
        val impostor = game.cards.single { it.role == Role.IMPOSTOR }
        assertEquals("Piscina", impostor.word)
        assertFalse(impostor.knowsRole)
        assertTrue(game.cards.filter { it.role == Role.CIVILIAN }.all { it.word == "Playa" && !it.knowsRole })
    }

    @Test
    fun drawingImpostorsGetNoWordInAnyMode() {
        for (mode in GameMode.entries) {
            val game = deal(GameSettings(mode, drawing = true), seed = 2)
            val impostor = game.cards.first { it.role == Role.IMPOSTOR }
            assertNull(impostor.word, "$mode")
            assertTrue(impostor.knowsRole, "$mode")
        }
    }

    @Test
    fun journalistsGetNoWordKnowItAndNeverStart() {
        repeat(30) { seed ->
            val game = deal(GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 2), seed)
            val journalists = game.cards.filter { it.role == Role.JOURNALIST }
            assertEquals(2, journalists.size)
            assertTrue(journalists.all { it.word == null && it.hint == null && it.knowsRole })
            assertEquals(0, game.cards.count { it.role == Role.IMPOSTOR })
            assertNotEquals(Role.JOURNALIST, game.cardOf(game.starter).role)
        }
    }

    @Test
    fun civiliansWinWhenEveryInfiltratorIsOut() {
        val dealt = deal(mysterious)
        val game = dealt.eliminate(dealt.cards.single { it.role == Role.IMPOSTOR }.player)
        assertEquals(Outcome.CiviliansWin, game.outcome)
        assertNull(dealt.outcome, "a move never changes the state it started from")
    }

    @Test
    fun impostorsWinWhenOneCivilianIsLeft() {
        val dealt = deal(mysterious, who = listOf("Ana", "Bea", "Carlos"))
        val game = dealt.eliminate(dealt.cards.first { it.role == Role.CIVILIAN }.player)
        assertEquals(Outcome.InfiltratorsWin(setOf(Role.IMPOSTOR)), game.outcome)
    }

    @Test
    fun eliminatedJournalistGuessesWithAccentsAndCaseIgnored() {
        val game = Game.deal(players, withJournalist, pack, Entry("Café", listOf("Té")), Random(3))
        val journalist = game.cards.single { it.role == Role.JOURNALIST }.player
        val out = game.eliminate(journalist)
        assertTrue(out.lastElimination!!.mustGuess)
        val guessed = out.guess("  cafe ")
        assertTrue(guessed.wordGuessed)
        assertEquals(Outcome.JournalistGuessed, guessed.outcome)
    }

    @Test
    fun aGuessIsRightWhateverItsSpacesAccentsOrArticle() {
        assertEquals(GuessMatch.RIGHT, Rules.match("hot-chocolate", "Hot chocolate"))
        assertEquals(GuessMatch.RIGHT, Rules.match("Hotchocolate", "Hot chocolate"))
        assertEquals(GuessMatch.RIGHT, Rules.match("el turron", "Turrón"))
        assertEquals(GuessMatch.RIGHT, Rules.match("¡Whats up!", "What's up"))
        assertEquals(GuessMatch.RIGHT, Rules.match("formula 1", "Fórmula 1"))
    }

    @Test
    fun oneLetterAwayIsForTheGroupToDecide() {
        listOf("chocolat", "chocolatee", "chocolote", "chcoolate").forEach {
            assertEquals(GuessMatch.NEARLY, Rules.match(it, "Chocolate"), it)
        }
        // Real words, for all the app knows a slip of the finger.
        listOf("Plaza" to "Playa", "Noche" to "Coche", "Bolsa" to "Bolso").forEach { (guess, word) ->
            assertEquals(GuessMatch.NEARLY, Rules.match(guess, word), guess)
        }
        assertEquals(GuessMatch.WRONG, Rules.match("chocolt", "Chocolate"), "two typos")
        assertEquals(GuessMatch.WRONG, Rules.match("Pato", "Gato"), "too short to tell")
        assertEquals(GuessMatch.WRONG, Rules.match("la cebra", "Cabra", listOf("Cebra")), "another word of the packs")
        assertEquals(GuessMatch.WRONG, Rules.match("", "Cabra"))
    }

    @Test
    fun aDigitIsNeverATypo() {
        assertEquals(GuessMatch.WRONG, Rules.match("Fórmula 2", "Fórmula 1"))
        assertEquals(GuessMatch.WRONG, Rules.match("Fórmula", "Fórmula 1"))
        assertEquals(GuessMatch.WRONG, Rules.match("Area 15", "Área 51"))
        assertEquals(GuessMatch.NEARLY, Rules.match("Formla 1", "Fórmula 1"))
    }

    @Test
    fun aWordWithSymbolsIsComparedAsWritten() {
        assertEquals(GuessMatch.WRONG, Rules.match("🍔", "🍕"))
        assertEquals(GuessMatch.RIGHT, Rules.match(" 🍕 ", "🍕"))
        assertEquals(GuessMatch.WRONG, Rules.match("C", "C++"))
        assertEquals(GuessMatch.RIGHT, Rules.match("c++", "C++"))
        assertEquals(GuessMatch.WRONG, Rules.match("Disney", "Disney+"))
        assertEquals(GuessMatch.WRONG, Rules.match("-", "!"))
    }

    @Test
    fun theSimilarWordIsNeverANearlyRightGuess() {
        val game = Game.deal(players, withJournalist, pack, Entry("Gorra", listOf("Gorro")), Random(3))
        val out = game.eliminate(game.cards.single { it.role == Role.JOURNALIST }.player)
        assertEquals(GuessMatch.WRONG, out.match("Gorro"))
        assertEquals(GuessMatch.NEARLY, out.match("Gora"))
        assertFalse(out.guess("Gora").wordGuessed, "nothing but the word wins on its own")
    }

    @Test
    fun theGroupCanTakeAGuessTheAppDidNot() {
        val dealt = deal(lastGuess)
        val impostor = dealt.cards.single { it.role == Role.IMPOSTOR }.player
        val out = dealt.eliminate(impostor)
        assertEquals(Outcome.ImpostorGuessed, out.settleGuess(right = true).outcome)
        assertEquals(Outcome.CiviliansWin, out.settleGuess(right = false).outcome)
    }

    @Test
    fun wrongJournalistGuessKeepsTheGameGoing() {
        val dealt = deal(withJournalist)
        val game = dealt.eliminate(dealt.cards.single { it.role == Role.JOURNALIST }.player).guess("Montaña")
        assertFalse(game.wordGuessed)
        assertNull(game.outcome)
        assertNull(game.pendingGuess, "the next vote can go ahead")
        assertEquals(4, game.alive.size)
    }

    private val lastGuess = GameSettings(GameMode.ORIGINAL, impostorLastGuess = true)

    @Test
    fun aVotedOutImpostorWinsAloneByNamingTheWord() {
        val dealt = deal(lastGuess.copy(impostors = 2))
        val (first, second) = dealt.cards.filter { it.role == Role.IMPOSTOR }.map { it.player }
        // A civilian goes out first: the rule must still hold on the next vote.
        val afterCivilian = dealt.eliminate(dealt.cards.first { it.role == Role.CIVILIAN }.player)
        assertNull(afterCivilian.pendingGuess)
        val out = afterCivilian.eliminate(first)
        assertEquals(first, out.pendingGuess)
        assertTrue(out.lastElimination!!.mustGuess)
        assertFailsWith<IllegalStateException>("no vote while a guess is pending") { out.eliminate(second) }
        val guessed = out.guess(" PLAYA ")
        assertEquals(Outcome.ImpostorGuessed, guessed.outcome)
        assertTrue(guessed.wordGuessed)
        assertEquals(mapOf(first to Scoring.INFILTRATOR_WIN), Scoring.points(guessed))
        assertTrue(Match.counts(guessed.outcome))
    }

    @Test
    fun aWrongLastGuessByTheOnlyImpostorHandsTheWinToTheCivilians() {
        val dealt = deal(lastGuess)
        val out = dealt.eliminate(dealt.cards.single { it.role == Role.IMPOSTOR }.player)
        assertNull(out.outcome, "the guess comes before the civilians win")
        val game = out.guess("Piscina")
        assertFalse(game.wordGuessed)
        assertEquals(Outcome.CiviliansWin, game.outcome)
    }

    @Test
    fun theLastGuessIsOffByDefaultAndOnlyInOriginal() {
        val settings = listOf(
            GameSettings(GameMode.ORIGINAL),
            GameSettings(GameMode.MYSTERIOUS, impostorLastGuess = true),
            GameSettings(GameMode.CHAOS, impostorLastGuess = true)
        )
        for (s in settings) {
            repeat(10) { seed ->
                val dealt = deal(s, seed)
                val game = dealt.eliminate(dealt.cards.first { it.role == Role.IMPOSTOR }.player)
                assertNull(game.pendingGuess, "$s seed $seed")
            }
        }
        assertFalse(GameSettings().impostorLastGuess)
    }

    @Test
    fun impostorsAndJournalistsAreAtMostHalfTheGroup() {
        assertEquals(1, Rules.maxInfiltrators(3))
        assertEquals(2, Rules.maxInfiltrators(4))
        assertEquals(7, Rules.maxInfiltrators(15), "an odd group rounds down")
        assertEquals(12, Rules.maxInfiltrators(24))
        assertTrue(Rules.canStart(15, GameSettings(GameMode.MYSTERIOUS, impostors = 4, journalists = 3)))
        assertFalse(Rules.canStart(15, GameSettings(GameMode.MYSTERIOUS, impostors = 4, journalists = 4)))
        assertTrue(Rules.canStart(4, GameSettings(impostors = 2)))
        assertFalse(Rules.canStart(5, GameSettings(impostors = 3)))
        assertTrue(Rules.canStart(3, GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 1)))
        assertFalse(Rules.canStart(3, GameSettings(GameMode.MYSTERIOUS, impostors = 1, journalists = 1)))
        assertFalse(Rules.canStart(5, GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 0)))
        assertFalse(Rules.canStart(2, GameSettings()))
        assertEquals(
            GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 12),
            Rules.fit(GameSettings(GameMode.MYSTERIOUS, impostors = 4, journalists = 20), 24)
        )
        assertEquals(
            GameSettings(GameMode.MYSTERIOUS, impostors = 1, journalists = 0),
            Rules.fit(GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 0), 6)
        )
        assertEquals(GameSettings(impostors = 2), Rules.fit(GameSettings(impostors = 5, journalists = 1), 4))
    }

    @Test
    fun chaosDealsUpToTheCapAndSometimesPastItUpToEveryone() {
        val games = (0 until 400).map { seed -> deal(GameSettings(GameMode.CHAOS, impostors = 2), seed) }
        val counts = games.map { game -> game.cards.count { it.role == Role.IMPOSTOR } }
        val cap = Rules.maxInfiltrators(players.size)
        assertTrue(counts.count { it <= cap } in 200..280, "within the cap 3 in 5: ${counts.count { it <= cap }}")
        assertTrue(
            counts.count {
                it == players.size
            } in 50..110,
            "all in 1 in 5: ${counts.count { it == players.size }}"
        )
        assertTrue((1..players.size).all { it in counts }, "counts seen: ${counts.toSet()}")
        assertTrue(games.all { game -> game.cards.all { it.knowsRole } && !game.scored })
        val impostorsOf = { past: Boolean ->
            games.filter { game -> game.cards.any { it.role == Role.CIVILIAN } }
                .filter { game -> (game.cards.count { it.role == Role.IMPOSTOR } > cap) == past }
                .flatMap { game -> game.cards.filter { it.role == Role.IMPOSTOR } }
        }
        assertTrue(impostorsOf(true).any { it.hint == null } && impostorsOf(true).any { it.hint == "Piscina" })
        assertTrue(impostorsOf(false).all { it.hint == "Piscina" }, "no chaos: every impostor gets the hint")
        val allImpostors = games.first { game -> game.cards.all { it.role == Role.IMPOSTOR } }
        assertTrue(
            games.filter { game -> game.cards.all { it.role == Role.IMPOSTOR } }.all { game ->
                game.cards.all {
                    it.hint ==
                        null
                }
            },
            "all in: nobody gets a hint"
        )
        val oneOut = allImpostors.eliminate(players.first())
        assertNull(oneOut.outcome)
        assertIs<Outcome.NoCivilians>(oneOut.reveal().outcome)

        val all24 = (0 until 600).any { seed ->
            Game.deal((1..24).map { "P$it" }, GameSettings(GameMode.CHAOS), pack, pack.entries.first(), Random(seed))
                .cards.all { it.role == Role.IMPOSTOR }
        }
        assertTrue(all24, "24 players can all be impostors")
    }

    @Test
    fun endingEarlyIsNotANoCiviliansGame() {
        val dealt = deal(withJournalist)
        val game = dealt.eliminate(dealt.cards.single { it.role == Role.IMPOSTOR }.player)
        assertNull(game.outcome)
        assertEquals(Outcome.EndedEarly, game.reveal().outcome)
    }

    @Test
    fun winnersScoreWhetherEliminatedOrNot() {
        val classic = deal(mysterious)
        val civilians = classic.cards.filter { it.role == Role.CIVILIAN }.map { it.player }
        val civiliansWin = classic.eliminate(classic.cards.single { it.role == Role.IMPOSTOR }.player)
        assertEquals(civilians.associateWith { Scoring.CIVILIAN_WIN }, Scoring.points(civiliansWin))

        val three = deal(mysterious, who = listOf("Ana", "Bea", "Carlos"))
        val impostorsWin = three.eliminate(three.cards.first { it.role == Role.CIVILIAN }.player)
        val impostor = impostorsWin.cards.single { it.role == Role.IMPOSTOR }.player
        assertEquals(mapOf(impostor to Scoring.INFILTRATOR_WIN), Scoring.points(impostorsWin))

        val journalistGame = Game.deal(
            players,
            GameSettings(GameMode.MYSTERIOUS, impostors = 0, journalists = 2),
            pack,
            Entry("Café", listOf("Té")),
            Random(3)
        )
        val journalist = journalistGame.cards.first { it.role == Role.JOURNALIST }.player
        val guessed = journalistGame.eliminate(journalist).guess("café")
        assertEquals(mapOf(journalist to Scoring.INFILTRATOR_WIN), Scoring.points(guessed), "only the one who guessed")

        val chaos = (0 until 50).map { deal(GameSettings(GameMode.CHAOS), it) }.first { game ->
            game.cards.count { it.role == Role.IMPOSTOR } == 1
        }
        assertTrue(Scoring.points(chaos.eliminate(chaos.cards.single { it.role == Role.IMPOSTOR }.player)).isEmpty())

        val ended = deal(mysterious).reveal()
        assertTrue(Scoring.points(ended).isEmpty())
    }

    @Test
    fun matchEndsAfterTheChosenRoundsAndTiesShareTheWin() {
        assertFalse(Match.isOver(9, 10))
        assertTrue(Match.isOver(10, 10))
        assertFalse(Match.isOver(99, 0))
        assertEquals(3, Match.remaining(7, 10))
        assertFalse(Match.counts(Outcome.EndedEarly))
        assertTrue(Match.counts(Outcome.NoCivilians))
        assertEquals(listOf("Ana", "Bea"), Match.leaders(mapOf("Bea" to 20, "Ana" to 20, "Carlos" to 5)))
        assertTrue(Match.leaders(mapOf("Ana" to 0)).isEmpty())
        assertEquals(10, Match.recommendedRounds(4))
        assertEquals(5, Match.recommendedRounds(10))
        assertTrue(Match.recommendedRounds(24) in Match.ROUND_OPTIONS)
        assertEquals(240, Rules.recommendedTimer(4))
        assertTrue((3..24).all { Rules.recommendedTimer(it) in Rules.TIMER_OPTIONS })
    }

    @Test
    fun aSettingsChangeNeverEndsAMatchInProgress() {
        // 7 of 10 played: a sixth player's 7 recommended rounds, or a pick of 5, would end it.
        assertEquals(10, Match.keepGoing(requested = 7, current = 10, played = 7))
        assertEquals(10, Match.keepGoing(requested = 5, current = 10, played = 7))
        assertEquals(0, Match.keepGoing(requested = 5, current = 0, played = 12), "past every option: no limit")
        // A length still ahead of the match, no limit, no match yet, or a match already over: as asked.
        assertEquals(10, Match.keepGoing(requested = 10, current = 7, played = 5))
        assertEquals(0, Match.keepGoing(requested = 0, current = 10, played = 7))
        assertEquals(3, Match.keepGoing(requested = 3, current = 10, played = 0))
        assertEquals(3, Match.keepGoing(requested = 3, current = 5, played = 5))
    }

    @Test
    fun aMatchInProgressOffersOnlyTheLengthsItHasNotReached() {
        val offered = { current: Int, played: Int -> Match.ROUND_OPTIONS.filter { Match.canPick(it, current, played) } }
        assertEquals(listOf(7, 10, 0), offered(10, 6))
        assertEquals(listOf(10, 0), offered(10, 7))
        assertEquals(listOf(0), offered(0, 12), "past every option: no limit")
        assertEquals(Match.ROUND_OPTIONS, offered(10, 0), "no match yet")
        assertEquals(Match.ROUND_OPTIONS, offered(10, 10), "a match already over: the next one is free")
    }

    @Test
    fun aMatchIsInProgressFromItsFirstRoundUntilItIsOver() {
        assertFalse(Match.inProgress(played = 0, rounds = 10))
        assertTrue(Match.inProgress(played = 6, rounds = 10))
        assertFalse(Match.inProgress(played = 10, rounds = 10))
        assertTrue(Match.inProgress(played = 40, rounds = 0), "no limit never ends")
    }

    @Test
    fun theDealtSimilarWordIsKeptWhenNoCardShowsIt() {
        val settings = listOf(
            GameSettings(GameMode.ORIGINAL, impostorHint = false),
            GameSettings(GameMode.MYSTERIOUS, drawing = true),
            GameSettings(GameMode.ORIGINAL)
        )
        for (setting in settings) {
            val game = deal(setting)
            assertEquals("Piscina", game.similarWord, "$setting")
            // It survives the moves of the game.
            val civilian = game.cards.first { it.role == Role.CIVILIAN }.player
            assertEquals("Piscina", game.eliminate(civilian).reveal().similarWord, "$setting")
        }
        val noSimilar = WordPack("q", "Solo", "1", listOf(Entry("Playa")))
        assertNull(Game.deal(players, mysterious, noSimilar, noSimilar.entries.first(), Random(1)).similarWord)
    }

    @Test
    fun pickerAvoidsRecentWords() {
        val (_, entry) = WordPicker.pick(listOf(pack), recent = listOf("Playa"), random = Random(1))
        assertEquals("Cine", entry.word)
    }

    @Test
    fun noWordRepeatsUntilAlmostAllWerePlayed() {
        val big = WordPack("big", "Big", "🔢", (1..100).map { Entry("w$it", listOf("d$it")) })
        val recent = mutableListOf<String>()
        repeat(90) { round ->
            val (_, entry) = WordPicker.pick(listOf(big), recent, Random(round))
            assertFalse(entry.word in recent, "repeated ${entry.word} after $round games")
            recent.add(0, entry.word)
        }
        assertEquals(10 to 100, WordPicker.unplayed(listOf(big), recent))
        // From here on, the oldest words come back first, never the ones just played.
        repeat(50) { round ->
            val (_, entry) = WordPicker.pick(listOf(big), recent, Random(1_000 + round))
            assertFalse(entry.word in recent.take(89), "${entry.word} came back too soon")
            recent.remove(entry.word)
            recent.add(0, entry.word)
        }
    }

    @Test
    fun impostorGetsOneOfSeveralSimilarWords() {
        val entry = Entry("Playa", listOf("Piscina", "Lago", "Río"))
        val decoys = (0 until 60).map { seed ->
            Game.deal(players, mysterious, pack, entry, Random(seed)).cards.single {
                it.role ==
                    Role.IMPOSTOR
            }.word
        }.toSet()
        assertEquals(setOf("Piscina", "Lago", "Río"), decoys)
    }

    @Test
    fun parsesSeveralSimilarWordsPerLine() {
        val entries = WordPacks.parseEntries("Playa / Piscina / lago / Playa\n\n  Cine  \nplaya / Mar")
        assertEquals(listOf(Entry("Playa", listOf("Piscina", "lago")), Entry("Cine")), entries)
        assertEquals("Playa / Piscina / lago", WordPacks.toLine(entries.first()))
    }

    @Test
    fun builtInPacksAreWellFormed() {
        for (language in listOf("es", "en")) {
            val packs = WordPacks.builtIn(language)
            assertEquals(21, packs.size)
            assertEquals(packs.size, packs.map { it.id }.toSet().size)
            for (p in packs) {
                assertTrue(p.entries.size >= 30, "${p.name} has ${p.entries.size} words")
                p.entries.forEach { e ->
                    assertEquals(2, e.decoys.size, "similar words for ${e.word}")
                    e.decoys.forEach { assertNotEquals(Rules.normalize(e.word), Rules.normalize(it)) }
                }
            }
            // A word is played once per language, whatever pack it comes from.
            val words = packs.flatMap { p -> p.entries.map { Rules.normalize(it.word) } }
            assertEquals(
                words.groupingBy {
                    it
                }.eachCount().filterValues { it > 1 },
                emptyMap(),
                "repeated words in $language"
            )
        }
        // Both languages offer the same packs, in the same order.
        assertEquals(WordPacks.builtIn("es").map { it.id }, WordPacks.builtIn("en").map { it.id })
    }
}
