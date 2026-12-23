package com.jorgelillo.christmascountdown.reminders

import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class PermissionQuestionTest {
    private val question = PermissionQuestion()
    private var now = 1_000_000L

    /** Asks and answers after [millis]; true when the settings are the only way left. */
    private fun ask(millis: Long, granted: Boolean = false, before: Boolean = false, after: Boolean = false): Boolean {
        question.asked(before, now)
        now += millis
        return question.wasNotShown(granted, after, now)
    }

    @Test
    fun aQuestionSwipedAwayIsNotARefusal() {
        assertFalse(ask(millis = 1_500))
    }

    @Test
    fun aQuestionAndroidNoLongerShowsLeadsToTheSettings() {
        assertTrue(ask(millis = 120))
    }

    @Test
    fun onASlowPhoneTheSecondSilenceLeadsToTheSettings() {
        assertFalse(ask(millis = 900))
        assertTrue(ask(millis = 900))
    }

    @Test
    fun anAnswerIsNeverASilence() {
        assertFalse(ask(millis = 200, granted = true))
        assertFalse(ask(millis = 200, after = true), "refused once: it can be asked again")
        assertFalse(ask(millis = 200, before = true), "refused for good just now")
        assertTrue(ask(millis = 120), "and the next time there is no question")
    }
}
