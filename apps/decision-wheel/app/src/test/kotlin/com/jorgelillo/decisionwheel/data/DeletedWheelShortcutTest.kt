package com.jorgelillo.decisionwheel.data

import android.app.Application
import android.content.pm.ShortcutManager
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.decisionwheel.domain.Wheel
import kotlin.test.assertFailsWith
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/**
 * A pinned shortcut outlives the app's own list, so it is turned off with its wheel. Robolectric has no
 * launcher, but it refuses to pin a shortcut that is turned off.
 */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class DeletedWheelShortcutTest {
    private val context = ApplicationProvider.getApplicationContext<Application>()
    private val manager = context.getSystemService(ShortcutManager::class.java)
    private val dinner = Wheel("preset-dinner", "Dinner", listOf("Pizza", "Sushi"))

    @Test
    fun aDeletedWheelsShortcutIsTurnedOffAndComesBackWithTheWheel() {
        Shortcuts.update(context, listOf(dinner))
        val pinned = manager.dynamicShortcuts.single()
        manager.requestPinShortcut(pinned, null)

        Shortcuts.disable(context, dinner.id)
        assertFailsWith<IllegalArgumentException>("turned off") { manager.requestPinShortcut(pinned, null) }

        Shortcuts.enable(context, listOf(dinner))
        manager.requestPinShortcut(pinned, null)
    }
}
