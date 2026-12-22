package com.jorgelillo.decisionwheel.domain

/** The options of a wheel as they are typed, pasted and changed in the editor. */
object OptionList {
    private val SEPARATORS = Regex("[\\n\\r;]+|,(?!\\d)|(?<!\\d),")
    private val BULLET = Regex("^[-*•·]\\s+")

    /**
     * The options in a typed or pasted text: one per line or between commas or semicolons, trimmed and
     * without list bullets. The comma of a number ("1,5 km") does not split it.
     */
    fun parse(text: String): List<String> =
        text.split(SEPARATORS).map { it.trim().replace(BULLET, "") }.filter { it.isNotEmpty() }.distinct()

    /** [options] with [old] changed to [new] in its place; as it was when [new] is blank or already there. */
    fun rename(options: List<String>, old: String, new: String): List<String> {
        val clean = new.trim()
        return if (clean.isEmpty() || clean in options) options else options.map { if (it == old) clean else it }
    }
}
