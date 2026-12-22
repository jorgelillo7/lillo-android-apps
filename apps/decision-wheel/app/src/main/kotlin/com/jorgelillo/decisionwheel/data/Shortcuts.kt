package com.jorgelillo.decisionwheel.data

import android.content.Context
import android.content.Intent
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import com.jorgelillo.decisionwheel.MainActivity
import com.jorgelillo.decisionwheel.R
import com.jorgelillo.decisionwheel.domain.Wheel
import java.text.BreakIterator

/** Long-press on the app icon: favourite and recent wheels, straight to spinning. */
object Shortcuts {
    const val EXTRA_WHEEL_ID = "wheel_id"

    fun update(context: Context, wheels: List<Wheel>) {
        // Best effort: some launchers limit or refuse dynamic shortcuts, and no wheel's name may stop the app.
        val shortcuts = wheels.mapIndexedNotNull { rank, wheel -> shortcut(context, wheel, rank) }
        runCatching { ShortcutManagerCompat.setDynamicShortcuts(context, shortcuts) }
    }

    /** A deleted wheel's shortcut, if the user pinned it, turns grey and says why instead of opening the home. */
    fun disable(context: Context, wheelId: String) {
        val message = context.getString(R.string.shortcut_deleted)
        runCatching { ShortcutManagerCompat.disableShortcuts(context, listOf("wheel-$wheelId"), message) }
    }

    /** Undoes [disable] for example wheels that come back with the id they had. */
    fun enable(context: Context, wheels: List<Wheel>) {
        val shortcuts = wheels.mapNotNull { shortcut(context, it, rank = 0) }
        runCatching { ShortcutManagerCompat.enableShortcuts(context, shortcuts) }
    }

    private fun shortcut(context: Context, wheel: Wheel, rank: Int): ShortcutInfoCompat? {
        val intent = Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .putExtra(EXTRA_WHEEL_ID, wheel.id)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        return runCatching {
            ShortcutInfoCompat.Builder(context, "wheel-${wheel.id}")
                .setShortLabel(shortLabel(wheel.name))
                .setLongLabel(wheel.name)
                .setIcon(IconCompat.createWithResource(context, R.mipmap.ic_launcher))
                .setIntent(intent)
                .setRank(rank)
                .build()
        }.getOrNull()
    }

    /** Tells the launcher a wheel was opened, so it can rank its shortcut. */
    fun reportUsed(context: Context, wheelId: String) {
        runCatching { ShortcutManagerCompat.reportShortcutUsed(context, "wheel-$wheelId") }
    }

    /** [name] cut to the launcher's short-label length, never through a character. */
    internal fun shortLabel(name: String): String {
        if (name.length <= SHORT_LABEL_MAX) return name
        val characters = BreakIterator.getCharacterInstance().apply { setText(name) }
        val end = characters.preceding(SHORT_LABEL_MAX + 1)
        if (end > 0) return name.substring(0, end)
        // One character longer than the label (a letter under a pile of accents): cut it, never a surrogate pair.
        val cut = if (name[SHORT_LABEL_MAX - 1].isHighSurrogate()) SHORT_LABEL_MAX - 1 else SHORT_LABEL_MAX
        return name.substring(0, cut)
    }

    private const val SHORT_LABEL_MAX = 25
}
