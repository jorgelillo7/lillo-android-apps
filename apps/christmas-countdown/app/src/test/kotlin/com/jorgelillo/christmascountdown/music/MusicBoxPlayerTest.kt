package com.jorgelillo.christmascountdown.music

import android.app.Application
import androidx.test.ext.junit.runners.AndroidJUnit4
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.test.assertEquals
import kotlin.test.assertTrue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class MusicBoxPlayerTest {

    @Test
    fun aStoppedCarolStillRenderingNeverRunsAlongsideTheNextOne() {
        val scope = CoroutineScope(SupervisorJob())
        val inside = AtomicInteger()
        val mostInside = AtomicInteger()
        val calls = AtomicInteger()
        val firstEntered = CountDownLatch(1)
        val releaseFirst = CountDownLatch(1)
        val secondEntered = CountDownLatch(1)
        val player = MusicBoxPlayer(scope) {
            val call = calls.incrementAndGet()
            mostInside.accumulateAndGet(inside.incrementAndGet(), ::maxOf)
            if (call == 1) {
                firstEntered.countDown()
                releaseFirst.await(5, TimeUnit.SECONDS)
            } else {
                secondEntered.countDown()
            }
            inside.decrementAndGet()
            ShortArray(100)
        }
        try {
            player.play()
            assertTrue(firstEntered.await(5, TimeUnit.SECONDS), "the first carol starts rendering")

            // A rotation: the screen stops and starts the player while the first carol renders.
            player.stop()
            player.play()
            Thread.sleep(300)
            assertEquals(1, calls.get(), "the next job waits for the stopped one")

            releaseFirst.countDown()
            assertTrue(secondEntered.await(5, TimeUnit.SECONDS), "the next carol renders afterwards")
            assertEquals(1, mostInside.get(), "never two renders at once")
        } finally {
            releaseFirst.countDown()
            player.stop()
            scope.cancel()
        }
    }
}
