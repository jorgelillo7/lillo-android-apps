package com.jorgelillo.decisionwheel.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.toRoute
import com.jorgelillo.core.platform.shareText
import com.jorgelillo.decisionwheel.DecisionWheelApplication
import com.jorgelillo.decisionwheel.R
import com.jorgelillo.decisionwheel.data.Presets
import com.jorgelillo.decisionwheel.data.Shortcuts
import com.jorgelillo.decisionwheel.domain.Wheel
import com.jorgelillo.decisionwheel.ui.about.AboutSheet
import com.jorgelillo.decisionwheel.ui.about.PLAY_STORE_URL
import com.jorgelillo.decisionwheel.ui.edit.EditScreen
import com.jorgelillo.decisionwheel.ui.home.HomeScreen
import com.jorgelillo.decisionwheel.ui.wheel.WheelScreen
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext
import kotlinx.serialization.Serializable

// Destinations, as type-safe routes (Navigation Compose + kotlinx.serialization). Internal, not
// private: the serializer of a private object can't be reached by reflection on the JVM (tests).
@Serializable
internal data object Home

@Serializable
internal data class WheelRoute(val id: String)

/** [id] null: a new wheel. */
@Serializable
internal data class EditRoute(val id: String? = null)
private const val MISSING_WHEEL_GRACE_MILLIS = 600L

@Composable
internal fun DecisionWheelApp(app: DecisionWheelApplication, openWheelId: String? = null) {
    val viewModel: WheelsViewModel = viewModel(factory = WheelsViewModel.factory(app.repository))
    val state by viewModel.state.collectAsStateWithLifecycle()
    val current = state ?: return // first disk read in progress (a few ms)
    val nav = rememberNavController()
    var showAbout by rememberSaveable { mutableStateOf(false) }
    val context = LocalContext.current
    val resources = LocalResources.current

    // Launcher shortcuts follow favourites and recent use.
    val shortcuts = current.shortcutWheels()
    LaunchedEffect(shortcuts) { Shortcuts.update(context, shortcuts) }
    // Opened from a shortcut: straight to that wheel (once, not after rotation).
    var openedShortcut by rememberSaveable { mutableStateOf(false) }
    LaunchedEffect(openWheelId) {
        if (openWheelId != null && !openedShortcut && current.wheel(openWheelId) != null) {
            openedShortcut = true
            nav.navigate(WheelRoute(openWheelId))
        }
    }

    NavHost(nav, startDestination = Home) {
        composable<Home> {
            HomeScreen(
                state = current,
                onOpen = { nav.navigate(WheelRoute(it.id)) },
                onNew = { nav.navigate(EditRoute()) },
                onAvoidRepeats = viewModel::setAvoidRepeats,
                onSound = viewModel::setSound,
                onAbout = { showAbout = true },
                onToggleFavorite = { viewModel.toggleFavorite(it.id) },
                onRestorePresets = {
                    val presets = Presets.seed(context)
                    viewModel.restorePresets(presets)
                    Shortcuts.enable(context, presets)
                }
            )
        }
        composable<WheelRoute> { entry ->
            val wheel = current.wheel(entry.toRoute<WheelRoute>().id)
            if (wheel == null) {
                // Deleted (or a shortcut to a wheel that is gone): wait briefly, then leave.
                LaunchedEffect(Unit) {
                    delay(MISSING_WHEEL_GRACE_MILLIS)
                    nav.popBackStack()
                }
                return@composable
            }
            LaunchedEffect(wheel.id) { Shortcuts.reportUsed(context, wheel.id) }
            // The tick is written to disk and loaded by SoundPool before the first spin, not during it.
            LaunchedEffect(Unit) { withContext(Dispatchers.IO) { app.tickPlayer } }
            WheelScreen(
                wheel = wheel,
                state = current,
                onBack = { nav.popBackStack() },
                onEdit = { nav.navigate(EditRoute(wheel.id)) },
                onAccept = { viewModel.accept(wheel.id, it) },
                onShare = { option ->
                    context.shareText(
                        resources.getString(R.string.decision_share, wheel.name, option, PLAY_STORE_URL)
                    )
                },
                onClearHistory = { viewModel.clearHistory(wheel.id) },
                onTick = { app.tickPlayer.tick() },
                onToggleFavorite = { viewModel.toggleFavorite(wheel.id) }
            )
        }
        composable<EditRoute> { entry ->
            val id = entry.toRoute<EditRoute>().id
            val isNew = id == null
            val initial = remember(id) {
                if (id ==
                    null
                ) {
                    Wheel(viewModel.newWheelId(), "", emptyList())
                } else {
                    current.wheel(id)
                }
            }
            if (initial == null) {
                LaunchedEffect(Unit) { nav.popBackStack() }
                return@composable
            }
            var saving by remember { mutableStateOf(false) }
            EditScreen(
                initial = initial,
                isNew = isNew,
                onSave = { wheel ->
                    if (saving) return@EditScreen // a second tap while the first save lands
                    saving = true
                    viewModel.save(wheel) {
                        nav.popBackStack()
                        if (isNew) nav.navigate(WheelRoute(wheel.id))
                    }
                },
                onDelete = {
                    viewModel.delete(initial.id)
                    Shortcuts.disable(context, initial.id)
                    nav.popBackStack<Home>(inclusive = false)
                },
                onBack = { nav.popBackStack() }
            )
        }
    }

    if (showAbout) AboutSheet(onDismiss = { showAbout = false })
}
