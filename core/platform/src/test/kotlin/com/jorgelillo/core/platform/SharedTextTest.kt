package com.jorgelillo.core.platform

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlin.test.assertEquals
import kotlin.test.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric

@RunWith(AndroidJUnit4::class)
class SharedTextTest {
    @Test
    fun anOpenedLink() {
        val link = "https://jorgelillo7.github.io/t/#abc"
        assertEquals(link, Intent(Intent.ACTION_VIEW, Uri.parse(link)).sharedText())
    }

    @Test
    fun textSharedToTheApp() {
        val intent = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, "a pack")
        assertEquals("a pack", intent.sharedText())
    }

    @Test
    fun aLinkIsNotTakenAgainWhenTheAppIsReopenedFromRecents() {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://jorgelillo7.github.io/t/#abc"))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY)
        assertNull(intent.sharedText())
        assertEquals("https://jorgelillo7.github.io/t/#abc", intent.sharedText(againFromRecents = true))
    }

    /** The link that launched the app and each one that comes later, once: turning the phone brings none back. */
    @Test
    fun anActivityTakesEachLinkOnce() {
        fun link(code: String) = Intent(Intent.ACTION_VIEW, Uri.parse("https://jorgelillo7.github.io/t/#$code"))
        val taken = mutableListOf<String>()
        val controller = Robolectric.buildActivity(ComponentActivity::class.java, link("a"))
        controller.get().onSharedText(savedInstanceState = null) { taken += it.substringAfter('#') }
        controller.setup()
        assertEquals(listOf("a"), taken)
        controller.newIntent(link("b"))
        controller.newIntent(Intent(Intent.ACTION_MAIN))
        assertEquals(listOf("a", "b"), taken)

        val recreated = Robolectric.buildActivity(ComponentActivity::class.java, link("b"))
        recreated.get().onSharedText(savedInstanceState = Bundle()) { taken += "again" }
        recreated.setup()
        assertEquals(listOf("a", "b"), taken)
    }

    @Test
    fun aPlainLaunchHasNothing() {
        assertNull(Intent(Intent.ACTION_MAIN).sharedText())
        assertNull((null as Intent?).sharedText())
    }
}
