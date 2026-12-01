package com.jorgelillo.slipper.domain

/**
 * Every number that shapes how the run feels, in one place: tune them on a phone. Units are
 * logical (y grows upwards from the floor at 0; x is the distance along the house), seconds and
 * units per second.
 */
object GameConfig {
    /**
     * Bumped whenever a change alters runs (numbers here, the house, the rules): a challenge link
     * made with another version would replay a different run.
     */
    const val VERSION = 3

    /** Fixed simulation step: the same inputs give the same run on every phone (challenge links). */
    const val STEP = 1.0 / 120

    // The kid runs on his own; the camera follows him.
    const val KID_W = 7.0
    const val KID_H = 11.0
    const val RUN_SPEED = 30.0
    const val RUN_SPEED_GAIN = 0.4
    const val MAX_RUN_SPEED = 52.0

    // Jump: tap for a short hop, hold for a higher one (lower gravity while held and rising).
    const val JUMP_SPEED = 70.0
    const val GRAVITY = 235.0
    const val HOLD_GRAVITY = 110.0
    const val MAX_HOLD = 0.22

    /** A tap this long before landing still jumps; a jump this long after leaving a ledge still works. */
    const val JUMP_BUFFER = 0.10
    const val COYOTE_TIME = 0.08

    /** Hit boxes are this much smaller than the drawings on each side: near misses feel fair. */
    const val FORGIVENESS = 0.8

    /** Running into furniture: this long at a fraction of the speed, and she closes in. */
    const val STUMBLE_TIME = 0.35
    const val STUMBLE_SPEED = 0.6

    // The chase: the grandma runs behind at a distance (the gap). It closes when you stumble or a
    // slipper hits you, opens slowly while you run clean, and she catches you at CATCH_GAP.
    const val START_GAP = 18.0
    const val MAX_GAP = 26.0
    const val CATCH_GAP = 2.0
    const val GRANDMA_PACE = 0.93
    const val HIT_LOSS = 2.0

    /** Each croqueta eaten makes her this much angrier: faster slippers, and she runs harder. */
    const val ANGER_PER_CROQUETA = 0.04
    const val ANGER_PACE = 0.12
    const val MAX_PACE = 1.02

    /** Every this many seconds without a stumble she calms down by one croqueta's worth of anger. */
    const val ANGER_COOL_EVERY = 5.0

    // Slippers leave her hand and fly forwards, faster than the kid runs.
    const val SLIPPER_W = 7.0
    const val SLIPPER_H = 3.0
    const val LOW_Y = 0.5
    const val HIGH_Y = 12.5
    const val SLIPPER_SPEED = 55.0
    const val MAX_SLIPPER_SPEED = 95.0
    const val FIRST_THROW = 2.5

    /**
     * The first run ever teaches the two throws before the usual schedule: a low slipper, then a
     * high one, each at this share of the usual speed and this many seconds apart.
     */
    const val LESSON_PACE = 0.45
    const val LESSON_GAP = 3.0
    const val LESSON_THROWS = 2

    /** She raises the slipper this long before it leaves her hand: the player's warning. */
    const val WIND_UP = 0.45
    const val THROW_GAP_START = 2.2
    const val THROW_GAP_MIN = 0.8
    const val THROW_GAP_SHRINK = 0.03
    const val THROW_JITTER = 0.8

    /** No high slippers in the first seconds: the first lesson is "jump". */
    const val HIGH_FROM = 6.0
    const val HIGH_SHARE = 0.35

    /** From here on, some throws come in pairs: one low, one high, close together. */
    const val DOUBLE_FROM = 20.0
    const val DOUBLE_SHARE = 0.25
    const val DOUBLE_GAP = 0.5

    /** A slipper that flies past this close (vertically) is a near miss: points, and she loses ground. */
    const val NEAR_MISS = 3.0
    const val NEAR_MISS_POINTS = 5
    const val NEAR_MISS_GAIN = 1.0

    // The cat walks towards the kid; the toy brick is a small piece of furniture.
    const val CAT_W = 6.0
    const val CAT_H = 4.0
    const val CAT_SPEED = 8.0
    const val CATS_FROM_CHUNK = 6

    // Power-ups float in the air (jump for them) from a few chunks in.
    const val POWER_W = 4.0
    const val POWER_H = 4.0
    const val POWER_MARGIN = 4.0

    /** The heights a power-up floats at (heights the house already uses): low hop to held jump. */
    val POWER_HEIGHTS = listOf(9.0, 12.0, 15.0)
    const val POWERS_FROM_CHUNK = 4
    const val POWER_SHARE = 0.18
    const val SKATES_TIME = 4.0
    const val SKATES_SPEED = 1.35

    /** Which power-up a chunk gets: the sandwich and the skates take these shares, the tupper the rest. */
    const val SANDWICH_SHARE = 0.35
    const val SKATES_SHARE = 0.30
    const val TUPPER_SHARE = 0.35

    /** The tupper ("for later"): croquetas inside this box around the kid fly to him, and do not anger her. */
    const val TUPPER_TIME = 6.0
    const val TUPPER_REACH_W = 28.0
    const val TUPPER_REACH_H = 20.0

    /**
     * The TV remote ("the soap opera is starting!"), only in the living room from this chunk on:
     * for [REMOTE_TIME] she runs at [REMOTE_PACE] of his speed, throws nothing, and may fall
     * [REMOTE_EXTRA_GAP] further behind. Where it appears, it takes [REMOTE_SHARE] of the power-ups
     * and the sandwich drops to [SANDWICH_SHARE_WITH_REMOTE]; skates and tupper keep their ratio.
     */
    const val REMOTE_FROM_CHUNK = 10
    const val REMOTE_TIME = 3.5
    const val REMOTE_PACE = 0.5
    const val REMOTE_EXTRA_GAP = 6.0
    const val REMOTE_SHARE = 0.15
    const val SANDWICH_SHARE_WITH_REMOTE = 0.25

    /**
     * The golden croqueta: from this chunk on, [GOLDEN_SHARE] of the chunks hold one, high up
     * ([GOLDEN_Y]) or on a table. It is worth [GOLDEN_POINTS] and counts as [GOLDEN_COUNTS_AS] croquetas;
     * every [GOLDEN_PER_RECIPE] unlock a recipe. The run of the day always has one at [DAILY_GOLDEN_CHUNK].
     */
    const val GOLDEN_FROM_CHUNK = 8
    const val GOLDEN_SHARE = 0.06

    // Above a tap jump (its box tops out near 21) and under a held one (near 28): the gold asks for a held jump.
    const val GOLDEN_Y = 24.0
    const val GOLDEN_POINTS = 100
    const val GOLDEN_COUNTS_AS = 5
    const val GOLDEN_PER_RECIPE = 3
    const val DAILY_GOLDEN_CHUNK = 15

    // The house, built ahead of the kid in chunks; how far ahead and behind it is kept.
    const val BUILD_AHEAD = 140.0
    const val KEEP_BEHIND = 60.0
    const val CROQUETA_W = 4.0
    const val CROQUETA_H = 3.0

    // Score: distance run plus croquetas.
    const val POINTS_PER_UNIT = 0.3
    const val POINTS_PER_CROQUETA = 10

    /** Croquetas within this long of each other build a combo: 10, 20, 30… points, up to MAX_COMBO times. */
    const val COMBO_WINDOW = 1.6
    const val MAX_COMBO = 5

    /** Events are kept this long for the drawing and the sounds. */
    const val EVENT_LIFE = 1.2
}
