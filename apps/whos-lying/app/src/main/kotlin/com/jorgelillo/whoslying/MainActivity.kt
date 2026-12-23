package com.jorgelillo.whoslying

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.compose.runtime.mutableStateOf
import com.jorgelillo.core.designsystem.installLilloWindow
import com.jorgelillo.core.designsystem.setLilloContent
import com.jorgelillo.core.designsystem.startsDark
import com.jorgelillo.core.platform.onSharedText
import com.jorgelillo.whoslying.ui.WhosLyingApp
import com.jorgelillo.whoslying.ui.theme.NeonDark
import com.jorgelillo.whoslying.ui.theme.NeonLight

class MainActivity : ComponentActivity() {

    /** A pack link opened from a chat or the website, or text shared to the app; handled once. */
    private val incoming = mutableStateOf<String?>(null)

    override fun onCreate(savedInstanceState: Bundle?) {
        installLilloWindow(darkDesign = startsDark())
        super.onCreate(savedInstanceState)
        onSharedText(savedInstanceState) { incoming.value = it }
        val app = application as WhosLyingApplication
        setLilloContent(NeonLight, NeonDark) {
            WhosLyingApp(app, incomingText = incoming.value, onConsumeIncoming = { incoming.value = null })
        }
    }
}
