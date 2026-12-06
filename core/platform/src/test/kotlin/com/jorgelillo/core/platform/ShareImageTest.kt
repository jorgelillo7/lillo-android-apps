package com.jorgelillo.core.platform

import android.app.Activity
import android.content.Intent
import androidx.core.content.FileProvider
import androidx.core.content.IntentCompat
import androidx.core.graphics.createBitmap
import androidx.test.ext.junit.runners.AndroidJUnit4
import java.io.File
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertNotNull
import kotlin.test.assertTrue
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.Shadows

@RunWith(AndroidJUnit4::class)
class ShareImageTest {
    /** FileProvider keeps the cache folder of the first test that used it: each test has its own. */
    @Before
    fun forgetTheProvidersFolders() {
        val cache = FileProvider::class.java.getDeclaredField("sCache").apply { isAccessible = true }
        (cache.get(null) as MutableMap<*, *>).clear()
    }

    /**
     * A big picture takes seconds to draw and encode: on the caller's thread (the main one, from a
     * button) the screen would freeze, so drawing and the PNG are the work that moves off it.
     */
    @Test
    fun aSlowPictureIsDrawnAndEncodedOffTheCallingThread() = runBlocking {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val caller = Thread.currentThread()
        var drawnOn: Thread? = null

        activity.shareImage("slow.png", subject = "A cup") {
            drawnOn = Thread.currentThread()
            createBitmap(8, 8)
        }

        assertNotNull(drawnOn)
        assertNotEquals(caller, drawnOn, "drawn off the calling thread")
        val chooser = Shadows.shadowOf(activity).nextStartedActivity
        val send = IntentCompat.getParcelableExtra(chooser, Intent.EXTRA_INTENT, Intent::class.java)!!
        assertEquals("image/png", send.type)
        assertEquals("A cup", send.getStringExtra(Intent.EXTRA_SUBJECT))
        val png = activity.sharedCacheFile("slow.png").readBytes()
        assertEquals(listOf(0x89.toByte(), 'P'.code.toByte(), 'N'.code.toByte(), 'G'.code.toByte()), png.take(4))
    }

    /**
     * The PNG of a big picture is as slow to encode as it is to draw: it must be finished while the
     * calling thread is held, so the encoding cannot be work the caller does after the draw.
     */
    @Test
    fun theEncodingFinishesWhileTheCallingThreadIsHeld() = runBlocking {
        val activity = Robolectric.buildActivity(Activity::class.java).setup().get()
        val file = activity.sharedCacheFile("held.png")
        file.delete()

        val share = launch(start = CoroutineStart.UNDISPATCHED) {
            activity.shareImage("held.png", subject = "A cup") { createBitmap(8, 8) }
        }

        val deadline = System.nanoTime() + 5_000_000_000L
        while (!file.isEncoded() && System.nanoTime() < deadline) Thread.sleep(10)
        val encodedWhileHeld = file.isEncoded()
        share.join()
        assertTrue(encodedWhileHeld, "encoded off the calling thread, which was blocked")
    }

    private fun File.isEncoded() =
        exists() && readBytes().let { it.size > 12 && String(it, Charsets.ISO_8859_1).contains("IEND") }
}
