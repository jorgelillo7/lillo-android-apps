package com.jorgelillo.core.screenshottesting

import androidx.compose.ui.test.ComposeTimeoutException
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.isRoot
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.printToString

/**
 * Waits up to [timeoutMillis] for exactly one node tagged [tag] and taps it, as the smoke tests tap
 * on the emulator. On timeout it fails with the tag and the whole screen's tree: a bare timeout
 * tells nothing on CI.
 */
@OptIn(ExperimentalTestApi::class)
fun ComposeTestRule.tapTag(tag: String, timeoutMillis: Long) {
    try {
        waitUntilExactlyOneExists(hasTestTag(tag), timeoutMillis)
    } catch (e: ComposeTimeoutException) {
        val screen = onAllNodes(isRoot(), useUnmergedTree = true).printToString(maxDepth = Int.MAX_VALUE)
        throw AssertionError("'$tag' never showed up. On screen:\n$screen", e)
    }
    onNodeWithTag(tag).performClick()
}

/** Whether a node tagged [tag] is in the tree now. */
fun ComposeTestRule.shown(tag: String): Boolean = onAllNodes(hasTestTag(tag)).fetchSemanticsNodes().isNotEmpty()

/**
 * With the clock frozen (`mainClock.autoAdvance = false`), moves it [stepMillis] at a time until
 * [tag] is shown; whatever runs on the clock (a game loop, a countdown) plays meanwhile.
 */
fun ComposeTestRule.advanceUntilShown(tag: String, timeoutMillis: Long, stepMillis: Long) {
    waitUntil(timeoutMillis) {
        mainClock.advanceTimeBy(stepMillis)
        shown(tag)
    }
}
