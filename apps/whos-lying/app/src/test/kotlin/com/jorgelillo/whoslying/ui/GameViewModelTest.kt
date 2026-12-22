package com.jorgelillo.whoslying.ui

import androidx.compose.ui.geometry.Offset
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.viewModelScope
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import app.cash.turbine.test
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.core.testing.MainDispatcherRule
import com.jorgelillo.core.testing.awaitMatching
import com.jorgelillo.whoslying.data.SavedState
import com.jorgelillo.whoslying.data.StateRepository
import com.jorgelillo.whoslying.domain.GameMode
import com.jorgelillo.whoslying.domain.GuessMatch
import com.jorgelillo.whoslying.domain.Match
import com.jorgelillo.whoslying.domain.Outcome
import com.jorgelillo.whoslying.domain.PackShare
import com.jorgelillo.whoslying.domain.PlayerStats
import com.jorgelillo.whoslying.domain.Role
import com.jorgelillo.whoslying.domain.Rules
import com.jorgelillo.whoslying.domain.Scoring
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.domain.WordPacks
import com.jorgelillo.whoslying.domain.WordPicker
import java.time.LocalDate
import java.util.UUID
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.test.runTest
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/**
 * The ViewModel against a real store (DataStore on Robolectric): what each action saves, and that a
 * finished game is scored exactly once. The game rules themselves are tested in :domain.
 */
@RunWith(AndroidJUnit4::class)
class GameViewModelTest {
    @get:Rule
    val main = MainDispatcherRule()

    // One DataStore per file and process: every test gets its own file.
    private fun store(): StateRepository =
        JsonStore(ApplicationProvider.getApplicationContext(), "test-${UUID.randomUUID()}", SavedState.serializer()) {
            SavedState()
        }

    /** Out of every season unless a test picks the day: the packs on offer do not follow the real clock. */
    private fun viewModel(
        store: StateRepository = store(),
        savedState: SavedStateHandle = SavedStateHandle(),
        today: LocalDate = LocalDate.of(2027, 3, 1)
    ) = GameViewModel(store, language = "en", savedState, today).also { main.cancelAtEnd(it.viewModelScope) }

    /** What Android hands a new process after it stopped the app: the saved state's contents, copied. */
    private fun SavedStateHandle.afterProcessDeath() = SavedStateHandle(keys().associateWith { get<Any>(it) })

    private fun GameViewModel.addPlayers(vararg names: String) = names.forEach(::addPlayer)

    @Test
    fun addPlayerTrimsAndSkipsBlanksAndDuplicates() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("  Ana ", "", "ana", "Bea")
            assertEquals(listOf("Ana", "Bea"), awaitMatching { it.players.size == 2 }.players)
            vm.removePlayer("Ana")
            assertEquals(listOf("Bea"), awaitMatching { it.players.size == 1 }.players)
        }
    }

    @Test
    fun updateSettingsKeepsImpostorsWithinWhatThePlayersAllow() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani", "Eva", "Fran", "Gus")
            awaitMatching { it.players.size == 7 }
            vm.updateSettings { it.copy(impostors = 5) }
            // Seven players leave room for three impostors (at most half the group).
            assertEquals(3, awaitMatching { it.settings.impostors != 1 }.settings.impostors)
        }
    }

    @Test
    fun renamingAPlayerKeepsTheirPlaceAndPoints() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos")
            awaitMatching { it.players.size == 3 }
            vm.renamePlayer("Bea", "bea")
            assertEquals(listOf("Ana", "bea", "Carlos"), awaitMatching { "bea" in it.players }.players)
            vm.renamePlayer("bea", "  ANA ")
            vm.renamePlayer("bea", " ")
            vm.renamePlayer("bea", " Beatriz ")
            assertEquals(listOf("Ana", "Beatriz", "Carlos"), awaitMatching { "Beatriz" in it.players }.players)
        }
    }

    @Test
    fun aRenamedPlayerKeepsTheirScore() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos")
            awaitMatching { it.players.size == 3 }
            assertTrue(vm.startGame())
            val impostor = vm.game.value!!.cards.single { it.role == Role.IMPOSTOR }.player
            vm.eliminate(impostor)
            val civilian = awaitMatching { it.scores.isNotEmpty() }.scores.keys.first()
            vm.renamePlayer(civilian, "Zoe")
            val renamed = awaitMatching { "Zoe" in it.players }
            assertEquals(Scoring.CIVILIAN_WIN, renamed.scores["Zoe"])
            assertTrue(civilian !in renamed.scores)
        }
    }

    @Test
    fun theGroupSizeSetsRoundsAndDiscussionTime() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos")
            val three = awaitMatching { it.players.size == 3 }.settings
            assertEquals(Match.recommendedRounds(3) to 180, three.rounds to three.discussionSeconds)
            vm.updateSettings { it.copy(rounds = 3) }
            awaitMatching { it.settings.rounds == 3 }
            vm.addPlayers("Dani", "Eva", "Fran", "Gus", "Hugo", "Inés")
            val nine = awaitMatching { it.players.size == 9 }.settings
            assertEquals(5 to 540, nine.rounds to nine.discussionSeconds, "a new group size sets them again")
        }
    }

    @Test
    fun aChaosGameScoresNothingAndUsesNoRound() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos")
            awaitMatching { it.players.size == 3 }
            vm.updateSettings { it.copy(mode = GameMode.CHAOS) }
            awaitMatching { it.settings.mode == GameMode.CHAOS }
            assertTrue(vm.startGame())
            val game = vm.game.value!!
            val target = game.cards.firstOrNull {
                it.role == Role.IMPOSTOR &&
                    game.cards.count { c -> c.role == Role.IMPOSTOR } == 1
            }
            vm.eliminate(target?.player ?: game.cards.first().player)
            vm.revealAll()
            assertTrue(vm.game.value!!.isOver)
            assertTrue(vm.lastPoints.value.isEmpty())
            val after = vm.saved.value!!
            assertEquals(0, after.roundsPlayed)
            assertTrue(after.scores.isEmpty())
            cancelAndIgnoreRemainingEvents()
        }
    }

    @Test
    fun choosingPacksKeepsASubsetAndEveryPackMeansAll() = runTest {
        val vm = viewModel()
        val only = vm.builtInPacks.first().id
        vm.saved.filterNotNull().test {
            vm.choosePacks(setOf(only, "gone"))
            assertEquals(setOf(only), awaitMatching { it.settings.packIds == setOf(only) }.settings.packIds)
            vm.choosePacks(vm.builtInPacks.map { it.id }.toSet())
            assertTrue(awaitMatching { it.settings.packIds.isEmpty() }.settings.packIds.isEmpty())
        }
    }

    @Test
    fun theChristmasPackIsOfferedFirstOnlyInItsSeason() = runTest {
        val december = viewModel(today = LocalDate.of(2026, 12, 20))
        assertEquals(listOf("christmas"), december.seasonalPacks.map { it.id })
        assertEquals("christmas", december.builtInPacks.first().id)
        assertEquals(WordPacks.builtIn("en").size + 1, december.builtInPacks.size)

        val store = store()
        val january = viewModel(store, today = LocalDate.of(2027, 1, 7))
        assertTrue(january.seasonalPacks.isEmpty())
        assertEquals(WordPacks.builtIn("en"), january.builtInPacks)
        // A choice made in season of only the Christmas pack plays every pack once it is gone.
        val inSeason = viewModel(store, today = LocalDate.of(2026, 12, 20))
        inSeason.choosePacks(setOf("christmas"))
        january.saved.filterNotNull().test {
            val state = awaitMatching { it.settings.packIds == setOf("christmas") }
            assertEquals(january.builtInPacks, january.selectedPacks(state))
            assertEquals(listOf("christmas"), inSeason.selectedPacks(state).map { it.id })
        }
    }

    @Test
    fun aGameNeedsEnoughPlayers() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea")
            awaitMatching { it.players.size == 2 }
            assertFalse(vm.startGame())
            assertNull(vm.game.value)
        }
    }

    @Test
    fun startingAGameDealsAndRemembersTheWord() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            vm.game.test {
                assertNull(awaitItem())
                assertTrue(vm.startGame())
                val game = assertNotNull(awaitItem())
                assertEquals(1, game.cards.count { it.role == Role.IMPOSTOR })
            }
            val word = vm.game.value!!.civilianWord
            assertEquals(listOf(word), awaitMatching { it.recentWords.isNotEmpty() }.recentWords)
        }
    }

    @Test
    fun catchingTheImpostorScoresTheGameOnce() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            vm.startGame()
            val impostor = vm.game.value!!.cards.first { it.role == Role.IMPOSTOR }.player

            vm.eliminate(impostor)
            assertEquals(Outcome.CiviliansWin, vm.game.value!!.outcome)
            assertEquals(impostor, vm.lastElimination.value?.player)
            val scored = awaitMatching { it.roundsPlayed == 1 }
            // The three civilians score.
            assertEquals(3, scored.scores.size)
            assertEquals(vm.lastPoints.value, scored.scores)

            // Revealing a finished game must not add the same points again; once a later write is
            // saved, a second scoring would have been too.
            vm.revealAll()
            vm.addPlayer("Eva")
            val later = awaitMatching { it.players.size == 5 }
            assertEquals(1, later.roundsPlayed)
            assertEquals(scored.scores, later.scores)

            vm.dismissElimination()
            assertNull(vm.lastElimination.value)
            vm.resetScores()
            val reset = awaitMatching { it.roundsPlayed == 0 }
            assertTrue(reset.scores.isEmpty())
        }
    }

    @Test
    fun anImpostorWhoNamesTheWordScoresAlone() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            vm.updateSettings { it.copy(impostorLastGuess = true) }
            awaitMatching { it.settings.impostorLastGuess }
            vm.startGame()
            val game = vm.game.value!!
            val impostor = game.cards.first { it.role == Role.IMPOSTOR }.player

            vm.eliminate(impostor)
            assertEquals(impostor, vm.game.value!!.pendingGuess)
            assertNull(vm.game.value!!.outcome)
            assertEquals(GuessMatch.RIGHT, vm.guess(game.civilianWord.lowercase()))
            assertEquals(Outcome.ImpostorGuessed, vm.game.value!!.outcome)
            val scored = awaitMatching { it.roundsPlayed == 1 }
            assertEquals(mapOf(impostor to Scoring.INFILTRATOR_WIN), scored.scores)
        }
    }

    /** A guess the app does not take decides nothing until the group says so; then it scores and counts once. */
    @Test
    fun theGroupDecidesOnAGuessTheAppDidNotTake() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            vm.updateSettings { it.copy(impostorLastGuess = true) }
            awaitMatching { it.settings.impostorLastGuess }
            vm.startGame()
            val impostor = vm.game.value!!.cards.first { it.role == Role.IMPOSTOR }.player
            assertFalse(vm.settleGuess(right = true), "nobody is guessing yet")

            vm.eliminate(impostor)
            assertEquals(GuessMatch.WRONG, vm.guess("something else"))
            assertEquals(impostor, vm.game.value!!.pendingGuess, "waiting for the group")
            assertTrue(vm.settleGuess(right = true))
            assertFalse(vm.settleGuess(right = false), "a second tap")
            assertEquals(Outcome.ImpostorGuessed, vm.game.value!!.outcome)

            val scored = awaitMatching { it.roundsPlayed == 1 }
            assertEquals(mapOf(impostor to Scoring.INFILTRATOR_WIN), scored.scores)
            assertEquals(PlayerStats(impostor = 1, impostorWins = 1, caught = 1), scored.stats[impostor])

            // The stats follow a renamed player and outlive the match.
            vm.renamePlayer(impostor, "Zoe")
            vm.resetScores()
            val later = awaitMatching { it.roundsPlayed == 0 && "Zoe" in it.players }
            assertEquals(1, later.stats["Zoe"]?.impostorWins)
            assertNull(later.stats[impostor])

            // Back under a name with a record of its own: both are one player's.
            vm.startGame()
            val again = vm.game.value!!.cards.first { it.role == Role.IMPOSTOR }.player
            vm.eliminate(again)
            vm.settleGuess(right = false)
            awaitMatching { it.stats.values.sumOf { s -> s.impostor } == 2 }
            val before = vm.saved.value!!.stats
            val gone = vm.saved.value!!.players.first { it != "Zoe" }
            vm.removePlayer("Zoe")
            awaitMatching { "Zoe" !in it.players }
            vm.renamePlayer(gone, "Zoe")
            val merged = awaitMatching { "Zoe" in it.players }
            assertEquals(before.getValue("Zoe") + before.getValue(gone), merged.stats["Zoe"])
            assertNull(merged.stats[gone])
            vm.clearStats()
            awaitMatching { it.stats.isEmpty() }
        }
    }

    @Test
    fun aGameEndedEarlyIsNotARound() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            vm.startGame()
            awaitMatching { it.recentWords.isNotEmpty() }

            vm.revealAll()
            assertEquals(Outcome.EndedEarly, vm.game.value!!.outcome)
            vm.addPlayer("Eva") // once this later write is saved, any scoring would have been too
            val state = awaitMatching { it.players.size == 5 }
            assertEquals(0, state.roundsPlayed)
            assertTrue(state.scores.isEmpty())
        }
    }

    @Test
    fun aRoundInProgressComesBackAfterAndroidStopsTheApp() = runTest {
        val store = store()
        val savedState = SavedStateHandle()
        val before = viewModel(store, savedState)
        before.saved.filterNotNull().test {
            before.addPlayers("Ana", "Bea", "Carlos", "Dani", "Eva")
            awaitMatching { it.players.size == 5 }
            cancelAndIgnoreRemainingEvents()
        }
        assertTrue(before.startGame())
        val civilian = before.game.value!!.cards.first { it.role == Role.CIVILIAN }.player
        before.eliminate(civilian)
        before.forceVote()
        val game = before.game.value!!

        val after = viewModel(store, savedState.afterProcessDeath())

        val restored = assertNotNull(after.game.value)
        assertEquals(game.cards, restored.cards)
        assertEquals(game.civilianWord, restored.civilianWord)
        assertEquals(game.alive, restored.alive)
        assertNull(restored.outcome)
        assertEquals(civilian, after.lastElimination.value?.player)
        assertTrue(after.voteForced.value)
        // The restored round plays on: voting out the impostor wins it.
        after.eliminate(restored.cards.single { it.role == Role.IMPOSTOR }.player)
        assertEquals(Outcome.CiviliansWin, after.game.value!!.outcome)
    }

    @Test
    fun aFinishedGameBroughtBackIsNotScoredAgain() = runTest {
        val store = store()
        val savedState = SavedStateHandle()
        val before = viewModel(store, savedState)
        before.saved.filterNotNull().test {
            before.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            before.startGame()
            before.eliminate(before.game.value!!.cards.first { it.role == Role.IMPOSTOR }.player)
            val scored = awaitMatching { it.roundsPlayed == 1 }

            val after = viewModel(store, savedState.afterProcessDeath())
            assertEquals(before.lastPoints.value, after.lastPoints.value)
            after.revealAll()
            after.addPlayer("Fran") // once this later write is saved, a second scoring would have been too
            val later = awaitMatching { it.players.size == 5 }
            assertEquals(1, later.roundsPlayed)
            assertEquals(scored.scores, later.scores)
        }
    }

    @Test
    fun noGameIsKeptBeforeTheFirstOne() {
        val savedState = SavedStateHandle()
        viewModel(savedState = savedState)
        assertNull(viewModel(savedState = savedState.afterProcessDeath()).game.value)
    }

    /** Plays one game of the group to its end by voting out every impostor. */
    private fun GameViewModel.winARound() {
        assertTrue(startGame())
        game.value!!.cards.filter { it.role == Role.IMPOSTOR }.forEach { eliminate(it.player) }
        assertTrue(game.value!!.isOver)
    }

    @Test
    fun aGroupChangeMidMatchKeepsTheMatchGoing() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            repeat(3) { round ->
                vm.winARound()
                awaitMatching { it.roundsPlayed == round + 1 }
            }
            val scores = vm.saved.value!!.scores
            // Thirteen players are recommended 3 rounds, but a match in progress keeps the length chosen.
            vm.addPlayers("Eva", "Fran", "Gus", "Hugo", "Inés", "Juan", "Kike", "Lola", "Mar")
            val grown = awaitMatching { it.players.size == 13 }.settings
            assertEquals(10 to Rules.recommendedTimer(13), grown.rounds to grown.discussionSeconds)
            // Picking 3 rounds in setup does not end it either.
            vm.updateSettings { it.copy(rounds = 3, discussionSeconds = 60) }
            assertEquals(5, awaitMatching { it.settings.discussionSeconds == 60 }.settings.rounds)
            // The next start keeps the scores: the match goes on.
            assertTrue(vm.startGame())
            val next = awaitMatching { it.recentWords.size == 4 }
            assertEquals(3 to scores, next.roundsPlayed to next.scores)
        }
    }

    /** A second tap on Confirm vote or Guess, landing before the screen leaves, is ignored. */
    @Test
    fun aSecondVoteOrGuessIsIgnored() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani")
            awaitMatching { it.players.size == 4 }
            vm.updateSettings { it.copy(impostorLastGuess = true) }
            awaitMatching { it.settings.impostorLastGuess }
            cancelAndIgnoreRemainingEvents()
        }
        assertTrue(vm.startGame())
        val game = vm.game.value!!
        val impostor = game.cards.single { it.role == Role.IMPOSTOR }.player
        val civilian = game.cards.first { it.role == Role.CIVILIAN }.player
        vm.eliminate(impostor)
        vm.eliminate(impostor) // the guess is pending: no vote
        vm.eliminate(civilian)
        assertEquals(impostor, vm.game.value!!.pendingGuess)
        assertEquals(GuessMatch.RIGHT, vm.guess(game.civilianWord))
        assertEquals(GuessMatch.RIGHT, vm.guess("wrong"), "the game already ended on the right guess")
        vm.eliminate(civilian)
        assertEquals(Outcome.ImpostorGuessed, vm.game.value!!.outcome)
        assertEquals(3, vm.game.value!!.alive.size)
    }

    @Test
    fun ownPacksAreSavedCopiedAndDeleted() = runTest {
        val vm = viewModel()
        val builtIn = vm.builtInPacks.first()
        val own = WordPack(vm.newPackId(), "Class", "🏫", WordPacks.parseEntries("Desk\nChalk\nBell"))
        val copy = builtIn.copy(id = vm.newPackId(), name = "My ${builtIn.name}", custom = true)
        vm.saved.filterNotNull().test {
            vm.savePack(own)
            vm.savePack(copy)
            val saved = awaitMatching { it.customPacks.size == 2 }
            assertEquals(listOf(own.id, copy.id), saved.customPacks.map { it.id })
            assertTrue(saved.customPacks.all { it.custom })
            assertEquals(vm.builtInPacks.size + 2, vm.allPacks(saved).size, "a copy leaves the built-in pack")

            vm.savePack(own.copy(name = "Class 3B"))
            assertEquals(
                "Class 3B",
                awaitMatching {
                    it.customPacks.any { p -> p.name == "Class 3B" }
                }.customPacks[1].name
            )

            // Deleting a chosen pack drops it from the choice too.
            vm.choosePacks(setOf(own.id, builtIn.id))
            awaitMatching { it.settings.packIds.size == 2 }
            vm.deletePack(own.id)
            val after = awaitMatching { it.customPacks.size == 1 }
            assertEquals(listOf(copy.id), after.customPacks.map { it.id })
            assertEquals(setOf(builtIn.id), after.settings.packIds)
        }
    }

    /** Drawing mode: the canvas is kept across the rounds of a game and cleared by a new game. */
    @Test
    fun theDrawingIsKeptAcrossRoundsAndClearedByANewGame() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.addPlayers("Ana", "Bea", "Carlos", "Dani", "Eva")
            awaitMatching { it.players.size == 5 }
            vm.updateSettings { it.copy(drawing = true) }
            awaitMatching { it.settings.drawing }
            cancelAndIgnoreRemainingEvents()
        }
        assertTrue(vm.startGame())
        val stroke = DrawStroke(InkColors.first()).apply { points += Offset(0.1f, 0.2f) }
        vm.strokes += stroke
        vm.eliminate(vm.game.value!!.cards.first { it.role == Role.CIVILIAN }.player)
        vm.dismissElimination()
        assertEquals(listOf(stroke), vm.strokes.toList(), "kept for the next round of discussion")
        assertTrue(vm.startGame())
        assertTrue(vm.strokes.isEmpty())
    }

    /** The picker remembers up to WordPicker.RECENT_MEMORY played words, newest first. */
    @Test
    fun playedWordsAreRememberedUpToTheLimit() = runTest {
        val store = store()
        val old = (1..WordPicker.RECENT_MEMORY).map { "old-$it" }
        store.update { it.copy(players = listOf("Ana", "Bea", "Carlos"), recentWords = old) }
        val vm = viewModel(store)
        vm.saved.filterNotNull().test {
            awaitMatching { it.players.size == 3 }
            assertTrue(vm.startGame())
            val word = vm.game.value!!.civilianWord
            val recent = awaitMatching { it.recentWords.first() == word }.recentWords
            assertEquals(WordPicker.RECENT_MEMORY, recent.size)
            assertEquals(listOf(word) + old.dropLast(1), recent)
        }
    }

    /** Links arrive unasked: the same pack twice is saved once; at the cap the import says so, not "not a pack". */
    @Test
    fun importsSkipARepeatAndStopAtTheCap() = runTest {
        val pack = WordPack("custom-x", "Class", "🏫", WordPacks.parseEntries("Desk\nChalk\nBell"))
        val link = PackShare.link(pack)
        val store = store()
        val vm = viewModel(store)
        vm.saved.filterNotNull().test {
            awaitItem()
            val first = assertIs<PackImport.Saved>(vm.importPack(link)).pack
            awaitMatching { it.customPacks.size == 1 }
            val again = assertIs<PackImport.Saved>(vm.importPack(link))
            assertEquals(first.id, again.pack.id, "the saved one, not a second copy")
            vm.markWelcomeSeen() // once this later write is saved, a second copy would have been too
            assertEquals(1, awaitMatching { it.welcomeSeen }.customPacks.size)

            val full = (1 until GameViewModel.MAX_CUSTOM_PACKS).map { pack.copy(id = "custom-$it", name = "Pack $it") }
            store.update { it.copy(customPacks = it.customPacks + full) }
            awaitMatching { it.customPacks.size == GameViewModel.MAX_CUSTOM_PACKS }
            assertEquals(PackImport.Full, vm.importPack(PackShare.link(pack.copy(name = "One more"))))
            vm.markWelcomeSeen()
            vm.addPlayer("Ana")
            assertEquals(GameViewModel.MAX_CUSTOM_PACKS, awaitMatching { it.players.isNotEmpty() }.customPacks.size)
        }
    }

    @Test
    fun importPackIgnoresTextWithoutAPack() = runTest {
        assertEquals(PackImport.NotAPack, viewModel().importPack("see you at 8"))
    }
}
