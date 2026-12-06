package com.jorgelillo.decisionwheel.data

import kotlin.test.assertEquals
import org.junit.Test

class ShortcutsTest {
    @Test
    fun aLongNameIsCutWithoutSplittingACharacter() {
        // The pizza emoji is two UTF-16 units, at positions 25 and 26: cutting at 25 would split it.
        assertEquals("a".repeat(24), Shortcuts.shortLabel("a".repeat(24) + "🍕 night"))
        assertEquals("b".repeat(25), Shortcuts.shortLabel("b".repeat(30)))
        assertEquals("Lunch", Shortcuts.shortLabel("Lunch"))
    }
}
