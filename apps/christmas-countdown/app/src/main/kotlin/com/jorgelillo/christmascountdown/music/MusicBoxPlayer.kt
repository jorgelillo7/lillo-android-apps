package com.jorgelillo.christmascountdown.music

import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.os.Build
import androidx.annotation.RequiresApi
import com.jorgelillo.christmascountdown.domain.Carols
import com.jorgelillo.christmascountdown.domain.Melody
import com.jorgelillo.christmascountdown.domain.MusicBoxSynth
import com.jorgelillo.christmascountdown.domain.ShuffledPlaylist
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

/**
 * Plays the carols one after another in shuffled order, forever. Each carol is synthesised on
 * the device the first time it comes up (no audio files in the APK) and streamed in small chunks.
 * [render] synthesises one carol; tests replace it.
 *
 * It plays only while it has the phone's audio focus: other music stops when the carols start, they
 * fall silent during a call and come back after it, and stop for good when another app plays.
 * Call it from the main thread, where the focus changes arrive too.
 */
class MusicBoxPlayer(
    private val scope: CoroutineScope,
    private val audioManager: AudioManager,
    private val render: (Melody) -> ShortArray = {
        MusicBoxSynth.render(it, MusicBoxSynth.DEFAULT_SAMPLE_RATE, loop = false)
    }
) {

    private val sampleRate = MusicBoxSynth.DEFAULT_SAMPLE_RATE

    // One thread: a stopped job may still be inside render (it cannot be cancelled), and the next
    // job must not touch the rendered cache or the playlist at the same time.
    private val playerThread = Dispatchers.Default.limitedParallelism(1)
    private val chunkSize = sampleRate / 10
    private val playlist = ShuffledPlaylist(Carols.all)
    private val rendered = mutableMapOf<Melody, ShortArray>()
    private val gap = ShortArray(sampleRate) // one second of silence between carols
    private var job: Job? = null

    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()
    private val hasFocus = MutableStateFlow(false)

    /** Whether the carols are on: playing, or silent for a call they will come back from. */
    val isOn: StateFlow<Boolean> = hasFocus.asStateFlow()
    private val onFocusChange = AudioManager.OnAudioFocusChangeListener { change ->
        when (change) {
            AudioManager.AUDIOFOCUS_GAIN -> if (hasFocus.value) start()
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> silence()
            AudioManager.AUDIOFOCUS_LOSS -> stop()
        }
    }

    /** Only from Android 8; older versions take the listener alone. */
    private val focusRequest = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) buildFocusRequest() else null

    @RequiresApi(Build.VERSION_CODES.O)
    private fun buildFocusRequest() = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
        .setAudioAttributes(attributes)
        .setOnAudioFocusChangeListener(onFocusChange)
        .build()

    /** The user asked for the carols: whatever else is playing stops. */
    fun play() {
        if (hasFocus.value) return
        hasFocus.value = requestFocus()
        if (hasFocus.value) start()
    }

    /** The carols start on their own, as the app opens: never over somebody else's music. */
    fun playIfQuiet() {
        if (!audioManager.isMusicActive) play()
    }

    fun stop() {
        silence()
        if (hasFocus.value) abandonFocus()
        hasFocus.value = false
    }

    private fun requestFocus(): Boolean {
        val answer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            audioManager.requestAudioFocus(checkNotNull(focusRequest))
        } else {
            @Suppress("DEPRECATION")
            audioManager.requestAudioFocus(onFocusChange, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN)
        }
        return answer == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    private fun abandonFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            audioManager.abandonAudioFocusRequest(checkNotNull(focusRequest))
        } else {
            @Suppress("DEPRECATION")
            audioManager.abandonAudioFocus(onFocusChange)
        }
    }

    private fun start() {
        if (job?.isActive == true) return
        job = scope.launch(playerThread) {
            val track = createTrack()
            try {
                track.play()
                while (isActive) {
                    val carol = playlist.next()
                    val pcm = rendered.getOrPut(carol) { render(carol) }
                    stream(track, pcm)
                    stream(track, gap)
                }
            } finally {
                track.pause()
                track.flush()
                track.release()
            }
        }
    }

    private fun silence() {
        job?.cancel()
        job = null
    }

    /** Writes [pcm] in small chunks so stop() takes effect within ~100 ms. */
    private fun CoroutineScope.stream(track: AudioTrack, pcm: ShortArray) {
        var position = 0
        while (isActive && position < pcm.size) {
            val count = minOf(chunkSize, pcm.size - position)
            track.write(pcm, position, count)
            position += count
        }
    }

    private fun createTrack(): AudioTrack {
        val minBuffer = AudioTrack.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        return AudioTrack.Builder()
            .setAudioAttributes(attributes)
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(sampleRate)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()
            )
            .setTransferMode(AudioTrack.MODE_STREAM)
            .setBufferSizeInBytes(maxOf(minBuffer, chunkSize * 2 * 2))
            .build()
            .apply { setVolume(0.6f) }
    }
}
