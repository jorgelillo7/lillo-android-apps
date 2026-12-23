package com.jorgelillo.christmascountdown.reminders

/**
 * Tells a permission question nobody saw from one that was answered or swiped away. Once refused for
 * good, Android answers "no" by itself with nothing on screen, and the app looks dead unless it leads to
 * the settings; but it reports a first question swiped away in the very same terms.
 */
internal class PermissionQuestion {
    private var couldAskAgain = false
    private var askedAtMillis = 0L
    private var unanswered = false

    /** The question is about to be asked. [canAskAgain]: Android's `shouldShowRequestPermissionRationale`. */
    fun asked(canAskAgain: Boolean, atMillis: Long) {
        couldAskAgain = canAskAgain
        askedAtMillis = atMillis
    }

    /**
     * Whether the answer came with no question on screen: too soon for a person, or, on a slow phone, the
     * second time in a row that Android says neither "granted" nor "refused, you may ask again".
     */
    fun wasNotShown(granted: Boolean, canAskAgain: Boolean, atMillis: Long): Boolean {
        val silent = !granted && !couldAskAgain && !canAskAgain
        val notShown = silent && (unanswered || atMillis - askedAtMillis < FASTEST_ANSWER_MILLIS)
        unanswered = silent
        return notShown
    }

    private companion object {
        const val FASTEST_ANSWER_MILLIS = 400L
    }
}
