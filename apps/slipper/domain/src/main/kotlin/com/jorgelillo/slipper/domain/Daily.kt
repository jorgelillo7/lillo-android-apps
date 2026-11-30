package com.jorgelillo.slipper.domain

/**
 * The run of the day: everyone gets the same house and the same slippers on the same day (the
 * engine is deterministic), so "today's best" can be compared in the group chat.
 */
object Daily {
    private const val SALT = 20_241_224L
    private const val STRIDE = 1_000_003L

    fun seed(epochDay: Long): Long = epochDay * STRIDE + SALT

    /** A run of the day's seed: known from the seed alone, so a challenge made from it replays the same run. */
    fun isDaily(seed: Long): Boolean = Math.floorMod(seed, STRIDE) == SALT % STRIDE
}

/**
 * What the grandma throws: cosmetic, unlocked by croquetas eaten over all runs (never with money).
 * [unlockAt] croquetas in total.
 */
enum class SlipperSkin(val unlockAt: Int) {
    CLASSIC(0),
    CHECKED(150),
    FLIP_FLOP(400),
    BUNNY(800);

    fun unlocked(croquetas: Int): Boolean = croquetas >= unlockAt

    companion object {
        /** The next one still locked, to show how far it is. */
        fun next(croquetas: Int): SlipperSkin? = entries.firstOrNull { !it.unlocked(croquetas) }
    }
}

/** The recipes a golden croqueta collection unlocks, in the order they come. */
enum class Recipe {
    CROQUETAS,
    TORTILLA,
    COCIDO,
    TORRIJAS,
    FLAN,
    LENTEJAS,
    ROSQUILLAS,
    ARROZ_CON_LECHE,
    GAZPACHO,
    SALMOREJO,
    PAELLA,
    MIGAS;

    companion object {
        /** How many recipes [golden] golden croquetas have unlocked (every [GameConfig.GOLDEN_PER_RECIPE]). */
        fun unlockedBy(golden: Int): Int = (golden / GameConfig.GOLDEN_PER_RECIPE).coerceIn(0, entries.size)
    }
}

/** What the kid wears: cosmetic, one outfit for every [RECIPES_PER_OUTFIT] recipes. [unlockAt] recipes. */
enum class KidSkin(val unlockAt: Int) {
    CLASSIC(0),
    PAJAMAS(RECIPES_PER_OUTFIT),
    TRACKSUIT(RECIPES_PER_OUTFIT * 2),
    CARNIVAL(RECIPES_PER_OUTFIT * 3);

    fun unlocked(recipes: Int): Boolean = recipes >= unlockAt
}

private const val RECIPES_PER_OUTFIT = 4
