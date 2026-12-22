package com.jorgelillo.slipper.ui

import androidx.lifecycle.viewModelScope
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import app.cash.turbine.test
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.core.testing.MainDispatcherRule
import com.jorgelillo.core.testing.awaitMatching
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.domain.Challenge
import com.jorgelillo.slipper.domain.Challenges
import com.jorgelillo.slipper.domain.Daily
import com.jorgelillo.slipper.domain.Engine
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.SlipperSkin
import java.util.UUID
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.test.runTest
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** The ViewModel against a real store (DataStore on Robolectric): best score, totals, challenges. */
@RunWith(AndroidJUnit4::class)
class SlipperViewModelTest {
    @get:Rule
    val main = MainDispatcherRule()

    // One DataStore per file and process: every test gets its own file.
    private var day = 20_000L

    private fun viewModel(seed: Long = 7) = SlipperViewModel(
        JsonStore(ApplicationProvider.getApplicationContext(), "test-${UUID.randomUUID()}", Saved.serializer()) {
            Saved()
        },
        newRandomSeed = { seed },
        clock = { day }
    ).also { main.cancelAtEnd(it.viewModelScope) }

    @Test
    fun aRunKeepsTheBestScoreAndAddsUpTotals() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.finish(score = 500, croquetas = 3, daily = false, day = day)
            awaitMatching { it.runs == 1 }
            vm.finish(score = 200, croquetas = 2, daily = false, day = day)
            assertEquals(Saved(best = 500, runs = 2, croquetas = 5), awaitMatching { it.runs == 2 })
        }
    }

    /** Left from the pause: as if it had ended, but a lesson is no run yet and an unmoved run is nothing. */
    @Test
    fun aLeftLessonIsNoRunYetAndAnUnmovedRunLeavesNoTrace() = runTest {
        val vm = viewModel()
        val left = Engine.start(1).copy(time = 9.0, distance = 90.0, eaten = 7, golden = 3)
        vm.saved.filterNotNull().test {
            assertNull(vm.leave(Engine.start(1), daily = false, day, lesson = false))
            assertEquals(1, vm.leave(left, daily = false, day, lesson = true)?.recipesAfter)
            val afterLesson = awaitMatching { it.croquetas > 0 }
            assertEquals(Saved(best = left.score, runs = 0, croquetas = 7, golden = 3, recipes = 1), afterLesson)
            assertTrue(vm.lessonNext(), "taught again")

            vm.leave(left, daily = true, day, lesson = false)
            val afterDaily = awaitMatching { it.runs == 1 }
            assertEquals(left.score, afterDaily.dailyBest(day))
            assertFalse(vm.lessonNext())
        }
    }

    @Test
    fun theRunOfTheDayIsTheSameAllDayAndKeepsTodaysBest() = runTest {
        val vm = viewModel()
        assertEquals(Daily.seed(vm.today()), Daily.seed(vm.today()))
        vm.saved.filterNotNull().test {
            vm.finish(score = 300, croquetas = 1, daily = true, day = day)
            vm.finish(score = 200, croquetas = 1, daily = true, day = day)
            val saved = awaitMatching { it.runs == 2 }
            assertEquals(300, saved.dailyBest(day))
            day++
            assertEquals(0, saved.dailyBest(day), "a new day starts at zero")
        }
        val tomorrow = Daily.seed(vm.today())
        day--
        assertTrue(Daily.seed(vm.today()) != tomorrow)
    }

    @Test
    fun croquetasUnlockSkinsAndOnlyUnlockedOnesCanBeChosen() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.chooseSkin(SlipperSkin.CHECKED) // locked: ignored
            assertEquals(
                SlipperSkin.CHECKED,
                vm.finish(score = 100, croquetas = SlipperSkin.CHECKED.unlockAt, daily = false, day = day).skin
            )
            awaitMatching { it.croquetas == SlipperSkin.CHECKED.unlockAt }
            vm.chooseSkin(SlipperSkin.CHECKED)
            assertEquals(SlipperSkin.CHECKED, awaitMatching { it.skin == SlipperSkin.CHECKED }.skin)
        }
    }

    @Test
    fun goldenCroquetasUnlockRecipesAndEveryFourRecipesAnOutfit() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            val first = vm.finish(score = 100, croquetas = 5, daily = false, day = day, golden = 2)
            assertEquals(0, first.recipesAfter, "two golden croquetas are not yet a recipe")
            awaitMatching { it.golden == 2 }
            val second = vm.finish(score = 100, croquetas = 5, daily = false, day = day, golden = 1)
            assertEquals(0 to 1, second.recipesBefore to second.recipesAfter)
            assertNull(second.outfit)
            assertEquals(
                Saved(best = 100, runs = 2, croquetas = 10, golden = 3, recipes = 1),
                awaitMatching {
                    it.runs ==
                        2
                }
            )
            // Nine more golden croquetas: three more recipes, the fourth of the book opens the first outfit.
            val third = vm.finish(score = 100, croquetas = 45, daily = false, day = day, golden = 9)
            assertEquals(1 to 4, third.recipesBefore to third.recipesAfter)
            assertEquals(KidSkin.PAJAMAS, third.outfit)
            assertEquals(4, awaitMatching { it.runs == 3 }.recipes)
        }
    }

    @Test
    fun onlyAnUnlockedOutfitCanBeChosen() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.chooseKidSkin(KidSkin.PAJAMAS) // locked: ignored
            vm.finish(score = 100, croquetas = 60, daily = false, day = day, golden = 12)
            awaitMatching { it.recipes == 4 }
            vm.chooseKidSkin(KidSkin.PAJAMAS)
            assertEquals(KidSkin.PAJAMAS, awaitMatching { it.kidSkin == KidSkin.PAJAMAS }.kidSkin)
            vm.chooseKidSkin(KidSkin.CARNIVAL) // still locked
            vm.toggleSound()
            assertEquals(KidSkin.PAJAMAS, awaitMatching { it.muted }.kidSkin)
        }
    }

    @Test
    fun aLockedSlipperOrOutfitChosenIsIgnored() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.chooseSkin(SlipperSkin.BUNNY)
            vm.chooseKidSkin(KidSkin.CARNIVAL)
            vm.toggleSound()
            val saved = awaitMatching { it.muted }
            assertEquals(SlipperSkin.CLASSIC, saved.skin)
            assertEquals(KidSkin.CLASSIC, saved.kidSkin)
        }
    }

    @Test
    fun theSoundToggles() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.toggleSound()
            assertTrue(awaitMatching { it.muted }.muted)
        }
    }

    @Test
    fun aChallengeLinkSetsTheSeedUntilDismissed() = runTest {
        val vm = viewModel(seed = 7)
        assertEquals(7, vm.nextSeed())
        vm.importText("¿Me ganas? " + Challenges.link(Challenge(seed = 99, score = 1240)))
        assertEquals(Challenge(99, 1240), vm.challenge.value)
        assertEquals(99, vm.nextSeed())
        vm.dismissChallenge()
        assertNull(vm.challenge.value)
        assertEquals(7, vm.nextSeed())
    }

    @Test
    fun anImportedChallengeIsAnnouncedOnceWhileItStays() = runTest {
        val vm = viewModel()
        assertFalse(vm.challengeArrived.value)
        vm.importText(Challenges.link(Challenge(seed = 99, score = 1240)))
        assertTrue(vm.challengeArrived.value)
        vm.challengeShown()
        assertFalse(vm.challengeArrived.value)
        assertEquals(Challenge(99, 1240), vm.challenge.value, "the challenge itself stays")
        vm.importText("see you at 8")
        assertFalse(vm.challengeArrived.value, "text without a challenge announces nothing")
    }

    @Test
    fun textWithoutAChallengeIsReported() = runTest {
        val vm = viewModel()
        vm.importText("see you at 8")
        assertTrue(vm.invalidLink.value)
        assertNull(vm.challenge.value)
        vm.dismissInvalidLink()
        assertFalse(vm.invalidLink.value)
    }

    @Test
    fun theChallengeLinkCarriesSeedAndScore() {
        val link = viewModel().challengeLink(seed = 5, score = 321)
        assertEquals(Challenge(5, 321), Challenges.fromText(link))
    }

    @Test
    fun onlyTheFirstRunEverIsALessonAndNeverAChallenge() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            awaitMatching { it.runs == 0 }
            assertTrue(vm.lessonNext(), "the first run teaches")
            vm.importText(Challenges.link(Challenge(5, 321)))
            assertFalse(vm.lessonNext(), "a friend's challenge replays its seed as it is")
            vm.dismissChallenge()
            vm.finish(score = 100, croquetas = 0, daily = false, day = day)
            awaitMatching { it.runs == 1 }
            assertFalse(vm.lessonNext(), "only once")
        }
    }

    @Test
    fun aPowerUpIsExplainedOnce() = runTest {
        val vm = viewModel()
        vm.saved.filterNotNull().test {
            vm.markPowerSeen(PowerKind.TUPPER)
            assertEquals(setOf(PowerKind.TUPPER), awaitMatching { it.powersSeen.isNotEmpty() }.powersSeen)
            vm.markPowerSeen(PowerKind.SKATES)
            assertEquals(
                setOf(PowerKind.TUPPER, PowerKind.SKATES),
                awaitMatching {
                    it.powersSeen.size == 2
                }.powersSeen
            )
        }
    }
}
