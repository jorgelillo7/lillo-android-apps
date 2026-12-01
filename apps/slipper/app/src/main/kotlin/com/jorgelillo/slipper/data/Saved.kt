package com.jorgelillo.slipper.data

import android.content.Context
import com.jorgelillo.core.platform.JsonStore
import com.jorgelillo.slipper.domain.KidSkin
import com.jorgelillo.slipper.domain.PowerKind
import com.jorgelillo.slipper.domain.Recipe
import com.jorgelillo.slipper.domain.SlipperSkin
import kotlinx.serialization.Serializable

/**
 * What the phone remembers: the best score and a few totals, today's best in the run of the day
 * ([dailyDay] as epoch day), the slipper skin and the kid's outfit chosen, the golden croquetas
 * found and the recipes they unlocked, whether the sound is off, and the power-ups already
 * explained ([powersSeen]: each is explained once, the first time it is picked up).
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
    val powersSeen: Set<PowerKind> = emptySet()
) {
    /** Today's best in the run of the day, 0 if not played yet today. */
    fun dailyBest(today: Long): Int = if (dailyDay == today) dailyBest else 0

    /** The recipes in the book, in the order they were unlocked. */
    val book: List<Recipe> get() = Recipe.entries.take(recipes)
}

typealias SavedStore = JsonStore<Saved>

fun savedStore(context: Context): SavedStore = JsonStore(context, "slipper", Saved.serializer()) { Saved() }
