package com.jorgelillo.core.platform

import android.app.Activity
import android.content.Intent
import androidx.core.content.IntentCompat
import androidx.core.graphics.createBitmap
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertNotNull
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.Shadows

@RunWith(AndroidJUnit4::class)
class ShareImageTest {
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
}
