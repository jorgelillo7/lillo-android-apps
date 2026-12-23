package com.jorgelillo.slipper.data

import android.content.Context
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.slipper.domain.Errands
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.domain.RunFacts
import com.jorgelillo.slipper.domain.SlipperSkin
import kotlinx.serialization.Serializable

/**
 * What the phone remembers: the best score and a few totals, today's best in the run of the day
 * ([dailyDay] as epoch day), the slipper skin and the kid's outfit chosen, the golden croquetas
 * found and the recipes they unlocked, whether the sound is off, and the power-ups already
 * explained ([powersSeen]: each is explained once, the first time it is picked up). [dailyStreak]:
 * days in a row with the run of the day played, up to [dailyDay]; 0 in a save from before it was
 * counted. [errandsDone]: which of [errandsDay]'s errands are done, by position.
 */
@Serializable
data class Saved(
    val best: Int = 0,
    val runs: Int = 0,
    val croquetas: Int = 0,
    val dailyDay: Long = -1,
    val dailyBest: Int = 0,
    val skin: SlipperSkin = SlipperSkin.CLASSIC,
    val muted: Boolean = false,
    val golden: Int = 0,
    val recipes: Int = 0,
    val kidSkin: KidSkin = KidSkin.CLASSIC,
    val powersSeen: Set<PowerKind> = emptySet(),
    val dailyStreak: Int = 0,
    val errandsDay: Long = -1,
    val errandsDone: Set<Int> = emptySet()
) {
    /** The day whose run of the day is played on [today]: the last one's still, when the date was [setBack]. */
    fun dailyFor(today: Long): Long = if (setBack(today, dailyDay)) dailyDay else today

    /** The best of today's run of the day ([dailyFor]), 0 if not played yet. */
    fun dailyBest(today: Long): Int = if (dailyPlayed(today)) dailyBest else 0

    /** Whether today's run of the day ([dailyFor]) has been played. */
    fun dailyPlayed(today: Long): Boolean = dailyDay == dailyFor(today)

    /** Days in a row with the run of the day played: still alive the day after the last one, before playing. */
    fun streak(today: Long): Int = if (dailyFor(today) - dailyDay in 0..1) maxOf(1, dailyStreak) else 0

    /** The streak once the run of the day is played on [day]. */
    fun streakPlaying(day: Long): Int = when (dailyFor(day)) {
        dailyDay -> maxOf(1, dailyStreak)
        dailyDay + 1 -> maxOf(1, dailyStreak) + 1
        else -> 1
    }

    /** After [day]'s run of the day ([dailyFor]) with [score]: its best and the streak. */
    fun withDaily(day: Long, score: Int): Saved =
        copy(dailyDay = dailyFor(day), dailyBest = maxOf(dailyBest(day), score), dailyStreak = streakPlaying(day))

    /** The day whose errands count on [today]: the last one's still, when the date was [setBack]. */
    fun errandsFor(today: Long): Long = if (setBack(today, errandsDay)) errandsDay else today

    /** Which of the errands of [today] ([errandsFor]) are done. */
    fun errandsDone(today: Long): Set<Int> = if (errandsDay == errandsFor(today)) errandsDone else emptySet()

    /** Which of [day]'s errands [run] does for the first time. None in the first run, which only teaches. */
    fun errandsDoneBy(run: RunFacts, day: Long): Set<Int> =
        if (runs == 0) emptySet() else Errands.newlyDone(errandsFor(day), run, errandsDone(day))

    /** The recipes in the book, in the order they were unlocked. */
    val book: List<Recipe> get() = Recipe.entries.take(recipes)
}

/**
 * [day] is a day or two before [last], the last one played: the traveller flew west or the clock was
 * corrected, so it is not a new day. Further back, the clock had been ahead: it counts as any day.
 */
private fun setBack(day: Long, last: Long): Boolean = last - day in 1..2

typealias SavedStore = JsonStore<Saved>

fun savedStore(context: Context): SavedStore = JsonStore(context, "slipper", Saved.serializer()) { Saved() }
