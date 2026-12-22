package com.jorgelillo.slipper

import android.content.Intent
import android.net.Uri
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.github.takahirom.roborazzi.RobolectricDeviceQualifiers
import com.jorgelillo.core.screenshottesting.advanceUntilShown
import com.jorgelillo.slipper.domain.Challenge
import com.jorgelillo.slipper.domain.Challenges
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** The game closed with a friend's challenge waiting, and reopened from Recents. */
@RunWith(AndroidJUnit4::class)
@Config(qualifiers = RobolectricDeviceQualifiers.Pixel7)
class ChallengeFromRecentsTest {
    @get:Rule
    val compose = createEmptyComposeRule()

    @Test
    fun theChallengeIsStillThereWhenTheGameIsReopenedFromRecents() {
        val link = Uri.parse(Challenges.link(Challenge(seed = 42, score = 900)))
        val intent = Intent(Intent.ACTION_VIEW, link)
            .setClass(ApplicationProvider.getApplicationContext(), MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY)
        ActivityScenario.launch<MainActivity>(intent).use {
            compose.mainClock.autoAdvance = false
            compose.advanceUntilShown("challenge_banner", 60_000, 100)
        }
    }
}
