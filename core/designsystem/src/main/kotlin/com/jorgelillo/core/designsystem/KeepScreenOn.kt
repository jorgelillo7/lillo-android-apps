package com.jorgelillo.core.designsystem

import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.ui.platform.LocalView

/**
 * Keeps the phone from going to sleep while [on] (a game played with the phone on the table). Call
 * it once per window, above the navigation: two screens overlap while one slides over the other, and
 * the one leaving would let the phone sleep.
 */
@Composable
fun KeepScreenOn(on: Boolean) {
    val view = LocalView.current
    DisposableEffect(view, on) {
        view.keepScreenOn = on
        onDispose { view.keepScreenOn = false }
    }
}
