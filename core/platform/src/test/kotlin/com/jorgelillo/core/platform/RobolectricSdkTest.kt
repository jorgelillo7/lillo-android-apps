package com.jorgelillo.core.platform

import android.os.Build
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlin.test.assertEquals
import org.junit.Test
import org.junit.runner.RunWith

/** A test class with no `@Config(sdk)` runs on the level jorgelillo.android.robolectric sets. */
@RunWith(AndroidJUnit4::class)
class RobolectricSdkTest {
    @Test
    fun testsRunOnTheCatalogsRobolectricSdk() {
        assertEquals(ROBOLECTRIC_SDK, Build.VERSION.SDK_INT)
    }

    private companion object {
        const val ROBOLECTRIC_SDK = 36
    }
}
