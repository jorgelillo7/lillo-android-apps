package com.jorgelillo.slipper

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.viewModels
import com.jorgelillo.core.designsystem.installLilloWindow
import com.jorgelillo.core.designsystem.setLilloContent
import com.jorgelillo.core.designsystem.startsDark
import com.jorgelillo.core.platform.onSharedText
import com.jorgelillo.slipper.ui.SlipperApp
import com.jorgelillo.slipper.ui.SlipperViewModel
import com.jorgelillo.slipper.ui.theme.KitchenDark
import com.jorgelillo.slipper.ui.theme.KitchenLight

class MainActivity : ComponentActivity() {

    private val vm: SlipperViewModel by viewModels {
        val app = application as SlipperApplication
        SlipperViewModel.factory(app.store, app::today)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        installLilloWindow(darkDesign = startsDark())
        super.onCreate(savedInstanceState)
        // A challenge link opened from the browser or a chat, or text shared to the app. A challenge is not
        // stored, so the app reopened from Recents takes it from its link again.
        onSharedText(savedInstanceState, againFromRecents = true, take = vm::importText)
        setLilloContent(KitchenLight, KitchenDark) {
            SlipperApp(vm, demo = BuildConfig.DEBUG && intent.getBooleanExtra(EXTRA_DEMO, false))
        }
    }

    companion object {
        /** Debug builds: `--ez demo true` plays the fixed demo runs the store screenshots are taken from. */
        const val EXTRA_DEMO = "demo"
    }
}
