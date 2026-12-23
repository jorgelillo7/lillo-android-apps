package com.jorgelillo.tournaments

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.viewModels
import com.jorgelillo.core.designsystem.installLilloWindow
import com.jorgelillo.core.designsystem.setLilloContent
import com.jorgelillo.core.designsystem.startsDark
import com.jorgelillo.core.platform.onSharedText
import com.jorgelillo.tournaments.ui.TournamentsApp
import com.jorgelillo.tournaments.ui.TournamentsViewModel
import com.jorgelillo.tournaments.ui.theme.ArenaDark
import com.jorgelillo.tournaments.ui.theme.ArenaLight

class MainActivity : ComponentActivity() {

    private val vm: TournamentsViewModel by viewModels {
        TournamentsViewModel.factory((application as TournamentsApplication).repository)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        installLilloWindow(darkDesign = startsDark())
        super.onCreate(savedInstanceState)
        // A tournament link opened from the browser or a chat, or text shared to the app.
        onSharedText(savedInstanceState, take = vm::importText)
        setLilloContent(ArenaLight, ArenaDark) {
            TournamentsApp(vm)
        }
    }
}
