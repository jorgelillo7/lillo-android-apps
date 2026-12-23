package com.jorgelillo.slipper.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.jorgelillo.core.platform.LilloToday
import com.jorgelillo.slipper.data.Saved
import com.jorgelillo.slipper.data.SavedStore
import com.jorgelillo.slipper.domain.Challenge
import com.jorgelillo.slipper.domain.Challenges
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.domain.RunFacts
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.domain.World
import java.time.LocalDate
import kotlin.random.Random
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

/**
 * What one run unlocked: a [skin] (slipper), the recipes between [recipesBefore] and [recipesAfter],
 * a kid [outfit], and which of [errandsDay]'s [errands] it did (by position).
 */
data class RunUnlocks(
    val skin: SlipperSkin?,
    val recipesBefore: Int,
    val recipesAfter: Int,
    val outfit: KidSkin?,
    val errands: Set<Int> = emptySet(),
    val errandsDay: Long = -1
)

/** The best score on disk, the challenge being played, and what a finished run changes. */
class SlipperViewModel(
    private val store: SavedStore,
    private val newRandomSeed: () -> Long = { Random.nextLong() },
    private val clock: () -> Long = { LocalDate.now().toEpochDay() }
) : ViewModel() {

    /** Null until the first read from disk. */
    val saved: StateFlow<Saved?> = store.state.stateIn(viewModelScope, SharingStarted.Eagerly, null)

    private val _challenge = MutableStateFlow<Challenge?>(null)

    /** A friend's challenge from a link: runs replay its seed until it is dismissed. */
    val challenge: StateFlow<Challenge?> = _challenge.asStateFlow()

    private val _invalidLink = MutableStateFlow(false)

    /** Text was shared to the app but held no challenge. */
    val invalidLink: StateFlow<Boolean> = _invalidLink.asStateFlow()

    private val _challengeArrived = MutableStateFlow(false)

    /** A link was just imported and not yet shown: the screen goes to the home once, then calls [challengeShown]. */
    val challengeArrived: StateFlow<Boolean> = _challengeArrived.asStateFlow()

    fun importText(text: String) {
        val challenge = Challenges.fromText(text)
        if (challenge == null) {
            _invalidLink.value = true
        } else {
            _challenge.value = challenge
            _challengeArrived.value = true
        }
    }

    fun challengeShown() {
        _challengeArrived.value = false
    }

    fun dismissChallenge() {
        _challenge.value = null
    }

    fun dismissInvalidLink() {
        _invalidLink.value = false
    }

    /** The challenge's seed (same slippers as the friend), or a new random run. */
    fun nextSeed(): Long = challenge.value?.seed ?: newRandomSeed()

    /** Today, as epoch day. */
    fun today(): Long = clock()

    private val day = LilloToday { LocalDate.ofEpochDay(clock()) }

    /** Today for the home on screen: it moves on when [checkToday] finds another day. */
    val shownDay: StateFlow<LocalDate> = day.date

    /** Back in the app, or midnight with it open. */
    fun checkToday() = day.check()

    /**
     * Records a run left from the pause at [world], as if it had ended there; returns what it unlocked.
     * A run that never moved (opened again after the system closed the app) leaves no trace: null. A
     * [lesson] left before its end keeps all but the count of runs, so the next one teaches again.
     */
    fun leave(world: World, daily: Boolean, day: Long, lesson: Boolean): RunUnlocks? =
        if (world.time <= 0) null else record(RunFacts.of(world), daily, day, runs = if (lesson) 0 else 1)

    /** Records a finished [run], a run of the day under the [day] it was started on; returns what it unlocked. */
    fun finish(run: RunFacts, daily: Boolean, day: Long): RunUnlocks = record(run, daily, day, runs = 1)

    private fun record(run: RunFacts, daily: Boolean, day: Long, runs: Int): RunUnlocks {
        val before = saved.value ?: Saved()
        val skin = SlipperSkin.entries.firstOrNull {
            !it.unlocked(before.croquetas) && it.unlocked(before.croquetas + run.eaten)
        }
        val errands = before.errandsDoneBy(run, day)
        val recipesNow = Recipe.unlockedBy(before.golden + run.golden + errands.size)
        val outfit = KidSkin.entries.firstOrNull { !it.unlocked(before.recipes) && it.unlocked(recipesNow) }
        viewModelScope.launch {
            store.update {
                val done = it.errandsDoneBy(run, day)
                val golden = it.golden + run.golden + done.size
                (if (daily) it.withDaily(day, run.score) else it).copy(
                    best = maxOf(it.best, run.score),
                    runs = it.runs + runs,
                    croquetas = it.croquetas + run.eaten,
                    golden = golden,
                    recipes = Recipe.unlockedBy(golden),
                    errandsDay = it.errandsFor(day),
                    errandsDone = it.errandsDone(day) + done
                )
            }
        }
        return RunUnlocks(skin, before.recipes, recipesNow, outfit, errands, before.errandsFor(day))
    }

    fun chooseKidSkin(skin: KidSkin) {
        viewModelScope.launch { store.update { if (skin.unlocked(it.recipes)) it.copy(kidSkin = skin) else it } }
    }

    fun chooseSkin(skin: SlipperSkin) {
        viewModelScope.launch { store.update { if (skin.unlocked(it.croquetas)) it.copy(skin = skin) else it } }
    }

    /** [kind] was explained in a run: it is not explained again. */
    fun markPowerSeen(kind: PowerKind) {
        viewModelScope.launch { store.update { it.copy(powersSeen = it.powersSeen + kind) } }
    }

    /** The first run ever teaches the throws, unless it replays a friend's challenge. */
    fun lessonNext(): Boolean = (saved.value?.runs ?: 0) == 0 && challenge.value == null

    fun toggleSound() {
        viewModelScope.launch { store.update { it.copy(muted = !it.muted) } }
    }

    fun challengeLink(seed: Long, score: Int): String = Challenges.link(Challenge(seed, score))

    companion object {
        fun factory(store: SavedStore, clock: () -> Long): ViewModelProvider.Factory = viewModelFactory {
            initializer { SlipperViewModel(store, clock = clock) }
        }
    }
}
