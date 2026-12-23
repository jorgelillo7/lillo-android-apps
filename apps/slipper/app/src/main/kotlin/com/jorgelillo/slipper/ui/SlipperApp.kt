package com.jorgelillo.slipper.ui

import android.content.res.Resources
import android.widget.Toast
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.lifecycle.compose.LifecycleResumeEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.toRoute
import com.jorgelillo.core.platform.shareText
import com.jorgelillo.slipper.R
import com.jorgelillo.slipper.domain.Daily
import com.jorgelillo.slipper.domain.Demo
import com.jorgelillo.slipper.domain.Errands
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.domain.RunFacts
import com.jorgelillo.slipper.domain.SlipperSkin
import com.jorgelillo.slipper.ui.book.RecetarioScreen
import com.jorgelillo.slipper.ui.book.label as recipeLabel
import com.jorgelillo.slipper.ui.game.GameScreen
import com.jorgelillo.slipper.ui.game.rememberSounds
import com.jorgelillo.slipper.ui.home.AboutSheet
import com.jorgelillo.slipper.ui.home.HomeScreen
import com.jorgelillo.slipper.ui.home.errandText
import com.jorgelillo.slipper.ui.home.label
import com.jorgelillo.slipper.ui.over.GameOverScreen
import com.jorgelillo.slipper.ui.over.RunResult
import java.time.Duration
import java.time.LocalDateTime
import kotlinx.coroutines.delay
import kotlinx.serialization.Serializable

// Destinations, as type-safe routes (Navigation Compose + kotlinx.serialization). Internal, not
// private: the serializer of a private object can't be reached by reflection on the JVM (tests).
@Serializable
internal data object Home

@Serializable
internal data object Recetario

@Serializable
internal data class Run(
    val seed: Long,
    val daily: Boolean = false,
    val lesson: Boolean = false,
    /**
     * The day a run of the day was started (epoch day): the day it counts for if it ends after midnight.
     * Null in a route saved before it existed, which then reads as today.
     */
    val day: Long? = null
)

@Serializable
internal data class Result(
    val seed: Long,
    val score: Int,
    val previousBest: Int,
    val daily: Boolean = false,
    /** The day the run of the day was started (epoch day). */
    val day: Long? = null,
    val croquetas: Int = 0,
    val nearMisses: Int = 0,
    /** The skin this run unlocked, by name. */
    val unlocked: String? = null,
    val golden: Int = 0,
    /** The recipes in the book before and after this run. */
    val recipesBefore: Int = 0,
    val recipesAfter: Int = 0,
    /** The outfit this run unlocked, by name. */
    val outfit: String? = null,
    /** The first run's lesson: its slippers differ from the seed's, so it can't be a challenge. */
    val lesson: Boolean = false,
    /** Which of [errandsDay]'s errands this run did, by position. */
    val errands: List<Int> = emptyList(),
    val errandsDay: Long = -1,
    /** Days in a row with the run of the day played, this one included. */
    val streak: Int = 0
)

/** Until just past the next midnight, in milliseconds. */
private fun untilMidnight(now: LocalDateTime = LocalDateTime.now()): Long =
    Duration.between(now, now.toLocalDate().plusDays(1).atStartOfDay()).toMillis() + MIDNIGHT_MARGIN_MILLIS

private const val MIDNIGHT_MARGIN_MILLIS = 1_000L

/** What a run left from the pause unlocked, a line each: it has no result screen to say so. */
private fun RunUnlocks.messages(resources: Resources): List<String> = buildList {
    errands.forEach { add(resources.getString(R.string.errand_done, resources.errandText(Errands.of(errandsDay)[it]))) }
    Recipe.entries.subList(recipesBefore, recipesAfter).forEach {
        add(resources.getString(R.string.recipe_unlocked, resources.getString(it.recipeLabel)))
    }
    outfit?.let { add(resources.getString(R.string.outfit_unlocked, resources.getString(it.label))) }
    skin?.let { add(resources.getString(R.string.skin_unlocked, resources.getString(it.label))) }
}

@Composable
internal fun SlipperApp(
    vm: SlipperViewModel,
    /** Debug builds only, for the store screenshots: fixed runs played by [Demo], no lesson, no tips. */
    demo: Boolean = false
) {
    val saved by vm.saved.collectAsStateWithLifecycle()
    val challenge by vm.challenge.collectAsStateWithLifecycle()
    val invalidLink by vm.invalidLink.collectAsStateWithLifecycle()
    val challengeArrived by vm.challengeArrived.collectAsStateWithLifecycle()
    val state = saved ?: return // first disk read in progress (a few ms)
    val today by vm.shownDay.collectAsStateWithLifecycle()
    val nav = rememberNavController()
    val sounds = rememberSounds()
    var showAbout by rememberSaveable { mutableStateOf(false) }
    val context = LocalContext.current
    val resources = LocalResources.current

    // The home shows the day's run, streak and errands: a new day arrives on return or at midnight.
    LifecycleResumeEffect(Unit) {
        vm.checkToday()
        onPauseOrDispose { }
    }
    LaunchedEffect(Unit) {
        while (true) {
            delay(untilMidnight())
            vm.checkToday()
        }
    }

    LaunchedEffect(invalidLink) {
        if (invalidLink) {
            Toast.makeText(context, resources.getString(R.string.challenge_invalid), Toast.LENGTH_LONG).show()
            vm.dismissInvalidLink()
        }
    }
    // A link opened while playing goes to the home, once: turning the phone keeps the run or result on screen.
    LaunchedEffect(challengeArrived) {
        if (challengeArrived) {
            nav.popBackStack(Home, inclusive = false)
            vm.challengeShown()
        }
    }

    NavHost(nav, startDestination = Home) {
        composable<Home> {
            HomeScreen(
                saved = state,
                today = today.toEpochDay(),
                challenge = challenge?.score,
                challengeSameRun = challenge?.sameRun ?: true,
                onPlay = {
                    nav.navigate(
                        if (demo) Run(Demo.SEED) else Run(vm.nextSeed(), lesson = vm.lessonNext(), day = vm.today())
                    )
                },
                onDaily = {
                    val day = state.dailyFor(vm.today())
                    nav.navigate(
                        Run(if (demo) Daily.seed(Demo.DAILY_DAY) else Daily.seed(day), daily = true, day = day)
                    )
                },
                onDismissChallenge = vm::dismissChallenge,
                onSkin = vm::chooseSkin,
                onKidSkin = vm::chooseKidSkin,
                onRecetario = { nav.navigate(Recetario) },
                onToggleSound = vm::toggleSound,
                onAbout = { showAbout = true }
            )
        }
        composable<Run> { entry ->
            val run = entry.toRoute<Run>()
            val target = if (run.daily) null else challenge?.score
            GameScreen(
                seed = run.seed,
                target = target,
                daily = run.daily,
                skin = state.skin,
                kidSkin = state.kidSkin,
                muted = state.muted,
                sounds = sounds,
                lesson = run.lesson,
                tips = if (demo) emptySet() else PowerKind.entries.toSet() - state.powersSeen,
                onExplainPower = vm::markPowerSeen,
                pilot = demo,
                onLeave = { world ->
                    val day = run.day ?: vm.today()
                    vm.leave(world, run.daily, day, run.lesson)?.messages(resources)?.forEach {
                        Toast.makeText(context, it, Toast.LENGTH_LONG).show()
                    }
                    nav.popBackStack<Home>(inclusive = false)
                }
            ) { world ->
                val day = run.day ?: vm.today()
                val previousBest = if (run.daily) state.dailyBest(day) else state.best
                val unlocks = vm.finish(RunFacts.of(world), run.daily, day)
                nav.navigate(
                    Result(
                        run.seed,
                        world.score,
                        previousBest,
                        run.daily,
                        day,
                        world.eaten,
                        world.nearMisses,
                        unlocks.skin?.name,
                        world.golden,
                        unlocks.recipesBefore,
                        unlocks.recipesAfter,
                        unlocks.outfit?.name,
                        run.lesson,
                        unlocks.errands.sorted(),
                        unlocks.errandsDay,
                        if (run.daily) state.streakPlaying(day) else 0
                    )
                ) { popUpTo<Home>() }
            }
        }
        composable<Result> { entry ->
            val result = entry.toRoute<Result>()
            GameOverScreen(
                result = RunResult(
                    score = result.score,
                    previousBest = result.previousBest,
                    croquetas = result.croquetas,
                    nearMisses = result.nearMisses,
                    daily = result.daily,
                    unlocked = result.unlocked?.let(SlipperSkin::valueOf),
                    croquetasToNext = SlipperSkin.next(state.croquetas)?.let { it.unlockAt - state.croquetas },
                    golden = result.golden,
                    newRecipes = Recipe.entries.subList(result.recipesBefore, result.recipesAfter),
                    outfit = result.outfit?.let(KidSkin::valueOf),
                    day = result.day,
                    errands = result.errands.map { Errands.of(result.errandsDay)[it] },
                    streak = result.streak
                ),
                skin = state.skin,
                kidSkin = state.kidSkin,
                challenge = if (result.daily) null else challenge?.score,
                onRetry = {
                    val day = if (result.daily) state.dailyFor(vm.today()) else vm.today()
                    val seed = if (result.daily) Daily.seed(day) else vm.nextSeed()
                    nav.navigate(Run(seed, result.daily, day = day)) { popUpTo<Home>() }
                },
                canChallenge = !result.lesson,
                onChallengeFriend = {
                    val link = vm.challengeLink(result.seed, result.score)
                    context.shareText(resources.getString(R.string.share_challenge, formatScore(result.score), link))
                },
                pictureMessage = {
                    resources.getString(
                        if (result.daily) R.string.share_daily else R.string.share_challenge,
                        formatScore(result.score),
                        vm.challengeLink(result.seed, result.score)
                    )
                },
                onHome = { nav.popBackStack<Home>(inclusive = false) },
                onWear = vm::chooseSkin,
                onWearOutfit = vm::chooseKidSkin
            )
        }
        composable<Recetario> {
            RecetarioScreen(state, onBack = { nav.popBackStack() })
        }
    }

    if (showAbout) AboutSheet(onDismiss = { showAbout = false })
}
