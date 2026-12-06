package com.jorgelillo.core.designsystem

import android.os.Build

/**
 * The first thing a person would read in [name], upper-cased: a whole emoji (even one built from
 * several code points), an accented letter, or "?" for a blank name.
 */
fun avatarInitial(name: String): String {
    val clean = name.trim()
    if (clean.isEmpty()) return "?"
    val end = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
        android.icu.text.BreakIterator.getCharacterInstance().apply { setText(clean) }.next()
    } else {
        java.text.BreakIterator.getCharacterInstance().apply { setText(clean) }.next()
    }
    return clean.substring(0, end).uppercase()
}
