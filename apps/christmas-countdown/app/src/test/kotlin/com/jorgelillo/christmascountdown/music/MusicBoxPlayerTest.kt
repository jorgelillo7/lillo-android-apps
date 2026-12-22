package com.jorgelillo.christmascountdown.music

import android.app.Application
import android.media.AudioManager
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.job
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class MusicBoxPlayerTest {
    private val audio = ApplicationProvider.getApplicationContext<Application>()
        .getSystemService(AudioManager::class.java)

    /** A player whose carols are a moment of silence, counting how many it has started in [rendered]. */
    private fun quietPlayer(scope: CoroutineScope, rendered: Semaphore) = MusicBoxPlayer(scope, audio) {
        rendered.release()
        ShortArray(100)
    }

    private fun focusChanges(change: Int) = shadowOf(audio).lastAudioFocusRequest.listener.onAudioFocusChange(change)

    @Test
    fun theCarolsFallSilentDuringACallComeBackAfterItAndStopForAnotherPlayer() {
        val scope = CoroutineScope(SupervisorJob())
        val job = scope.coroutineContext.job
        val rendered = Semaphore(0)
        val player = quietPlayer(scope, rendered)
        try {
            player.play()
            assertTrue(rendered.tryAcquire(5, TimeUnit.SECONDS), "the carols start")
            assertEquals(1, job.children.count { it.isActive })

            focusChanges(AudioManager.AUDIOFOCUS_LOSS_TRANSIENT)
            assertEquals(0, job.children.count { it.isActive }, "silent during the call")
            focusChanges(AudioManager.AUDIOFOCUS_GAIN)
            assertEquals(1, job.children.count { it.isActive }, "back after the call")

            focusChanges(AudioManager.AUDIOFOCUS_LOSS)
            assertEquals(0, job.children.count { it.isActive }, "another app plays now")
            assertNotNull(shadowOf(audio).lastAbandonedAudioFocusRequest)
            focusChanges(AudioManager.AUDIOFOCUS_GAIN)
            assertEquals(0, job.children.count { it.isActive }, "they do not start again on their own")
        } finally {
            player.stop()
            scope.cancel()
        }
    }

    @Test
    fun theCarolsDoNotStartWhileACallHoldsTheSpeaker() {
        val scope = CoroutineScope(SupervisorJob())
        shadowOf(audio).setNextFocusRequestResponse(AudioManager.AUDIOFOCUS_REQUEST_FAILED)
        val player = quietPlayer(scope, Semaphore(0))
        try {
            player.play()
            assertEquals(0, scope.coroutineContext.job.children.count { it.isActive })
            assertFalse(player.isOn.value)

            shadowOf(audio).setNextFocusRequestResponse(AudioManager.AUDIOFOCUS_REQUEST_GRANTED)
            player.play()
            assertTrue(player.isOn.value, "asked for again after the call, they start")
        } finally {
            player.stop()
            scope.cancel()
        }
    }

    @Test
    fun theCarolsStartOnTheirOwnOnlyWhenNothingElsePlays() {
        val scope = CoroutineScope(SupervisorJob())
        val player = quietPlayer(scope, Semaphore(0))
        try {
            shadowOf(audio).setIsMusicActive(true)
            player.playIfQuiet()
            assertFalse(player.isOn.value)
            assertNull(shadowOf(audio).lastAudioFocusRequest, "the other music is not touched")

            player.play()
            assertTrue(player.isOn.value, "asked for, they take the speaker")
            player.stop()

            shadowOf(audio).setIsMusicActive(false)
            player.playIfQuiet()
            assertTrue(player.isOn.value)
        } finally {
            player.stop()
            scope.cancel()
        }
    }

    @Test
    fun aStoppedCarolStillRenderingNeverRunsAlongsideTheNextOne() {
        val scope = CoroutineScope(SupervisorJob())
        val inside = AtomicInteger()
        val mostInside = AtomicInteger()
        val calls = AtomicInteger()
        val firstEntered = CountDownLatch(1)
        val releaseFirst = CountDownLatch(1)
        val secondEntered = CountDownLatch(1)
        val player = MusicBoxPlayer(scope, audio) {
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
