package com.jorgelillo.slipper.domain

import com.jorgelillo.slipper.domain.GameConfig as C
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** The first run ever teaches the two throws with two slow slippers before the usual schedule. */
class LessonTest {
    /** Every slipper thrown in the first [seconds] of a run, in order, with no input. */
    private fun thrown(start: World, seconds: Double): List<Slipper> {
        var w = start
        val seen = mutableListOf<Slipper>()
        while (w.time < seconds && !w.over) {
            val next = Engine.step(w, Input.NONE)
            if (next.throws > w.throws) next.slippers.lastOrNull()?.let { if (it.spin == 0.0) seen += it }
            w = next
        }
        return seen
    }

    @Test
    fun theFirstRunThrowsASlowLowSlipperThenASlowHighOne() {
        val slippers = thrown(Engine.start(7, lesson = true), 7.0)
        val (first, second) = slippers
        assertEquals(SlipperKind.LOW, first.kind)
        assertEquals(SlipperKind.HIGH, second.kind)
        assertTrue(first.lesson && second.lesson, "both are lesson throws")
        assertTrue(slippers.drop(2).none { it.lesson }, "then the lesson is over")
        val usual = thrown(Engine.start(7), 3.0).first()
        assertTrue(first.speed < usual.speed - C.SLIPPER_SPEED * 0.4, "slower than a usual throw")
    }

    @Test
    fun theLessonThrowsComeTheirGapApartAndThenTheRunGoesOn() {
        var w = Engine.start(7, lesson = true)
        val times = mutableListOf<Double>()
        while (w.throws < 3) {
            val next = Engine.step(w, Input.NONE)
            if (next.throws > w.throws) times += next.time
            w = next
        }
        assertEquals(C.FIRST_THROW, times[0], 0.01)
        assertEquals(C.FIRST_THROW + C.LESSON_GAP, times[1], 0.01)
        assertEquals(C.FIRST_THROW + 2 * C.LESSON_GAP, times[2], 0.01)
    }

    @Test
    fun withoutTheLessonNoThrowIsALesson() {
        assertTrue(thrown(Engine.start(7), 20.0).none { it.lesson })
    }
}
