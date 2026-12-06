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
        // A single character longer than the label still leaves a label: the launcher refuses an empty one.
        assertEquals(25, Shortcuts.shortLabel("e" + "\u0301".repeat(30) + "x").length)
        // The same, with a two-unit combining mark across the cut: it stops before the pair.
        assertEquals(24, Shortcuts.shortLabel("e" + "\u0301".repeat(23) + "\uD834\uDD67".repeat(3) + "x").length)
    }
}
