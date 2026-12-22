package com.jorgelillo.christmascountdown.ui

import android.Manifest
import android.content.Context
import android.os.Build
import androidx.activity.compose.LocalActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CenterAlignedTopAppBar
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.LifecycleResumeEffect
import androidx.lifecycle.compose.LifecycleStartEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.jorgelillo.christmascountdown.ChristmasCountdownApplication
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.CountdownState
import com.jorgelillo.christmascountdown.ui.about.AboutSheet
import com.jorgelillo.christmascountdown.ui.about.PLAY_STORE_URL
import com.jorgelillo.christmascountdown.ui.advent.AdventScreen
import com.jorgelillo.christmascountdown.ui.advent.AdventViewModel
import com.jorgelillo.christmascountdown.ui.components.Snowfall
import com.jorgelillo.christmascountdown.ui.countdown.CountdownScreen
import com.jorgelillo.christmascountdown.ui.countdown.CountdownViewModel
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLook
import com.jorgelillo.core.designsystem.LilloColors
import com.jorgelillo.core.platform.shareText
import com.jorgelillo.core.reminders.LilloNotifications
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch

private enum class Tab(val label: Int, val tag: String) {
    Countdown(R.string.tab_countdown, "tab_countdown"),
    Advent(R.string.tab_advent, "tab_advent")
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ChristmasApp(app: ChristmasCountdownApplication, openAdvent: Boolean = false) {
    val countdownViewModel: CountdownViewModel = viewModel(factory = CountdownViewModel.factory(app))
    val adventViewModel: AdventViewModel = viewModel(factory = AdventViewModel.factory(app))
    val countdown by countdownViewModel.uiState.collectAsStateWithLifecycle()
    val advent by adventViewModel.uiState.collectAsStateWithLifecycle()
    val context = LocalContext.current

    var tab by rememberSaveable { mutableIntStateOf(if (openAdvent) Tab.Advent.ordinal else Tab.Countdown.ordinal) }
    // "Shall we remind you?": Android 13+ needs the permission; asked in context, once.
    var canNotify by remember { mutableStateOf(LilloNotifications.canNotify(context)) }
    // Granted (or revoked) in system settings while away: check again on the way back.
    LifecycleResumeEffect(Unit) {
        canNotify = LilloNotifications.canNotify(context)
        adventViewModel.checkToday()
        onPauseOrDispose { }
    }
    // The nights left change at midnight: a new door opens with the app on screen too.
    LaunchedEffect((countdown.countdown as? CountdownState.Counting)?.sleeps) { adventViewModel.checkToday() }
    val promptDismissed by app.settings.reminderPromptDismissed.collectAsStateWithLifecycle(initialValue = true)
    val scope = rememberCoroutineScope()
    val askPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        canNotify = granted
        scope.launch { app.settings.dismissReminderPrompt() }
    }
    val askReminders = !canNotify && !promptDismissed && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU
    val reminderPrompt: (@Composable () -> Unit)? = if (askReminders) {
        {
            ReminderPrompt(
                onYes = { askPermission.launch(Manifest.permission.POST_NOTIFICATIONS) },
                onNo = { scope.launch { app.settings.dismissReminderPrompt() } }
            )
        }
    } else {
        null
    }
    var showAbout by rememberSaveable { mutableStateOf(false) }

    // Carols only play while the app is visible; turning the phone is not leaving it.
    val activity = LocalActivity.current
    LifecycleStartEffect(Unit) {
        val leftOn = scope.launch { if (app.settings.musicEnabled.first()) app.musicPlayer.playIfQuiet() }
        onStopOrDispose {
            leftOn.cancel()
            if (activity?.isChangingConfigurations != true) app.musicPlayer.stop()
        }
    }
    // What is heard, not what is stored: with the carols held back by other music, one tap starts them.
    val carolsOn by app.musicPlayer.isOn.collectAsStateWithLifecycle()
    val toggleCarols = {
        val turnOn = !carolsOn
        if (turnOn) app.musicPlayer.play() else app.musicPlayer.stop()
        countdownViewModel.setMusicEnabled(turnOn)
    }

    val brand = LilloColors.current.brand
    GradientBackground {
        Snowfall(Modifier.fillMaxSize())
        Scaffold(
            containerColor = Color.Transparent,
            topBar = {
                CenterAlignedTopAppBar(
                    title = { Text(stringResource(R.string.app_name), style = MaterialTheme.typography.titleLarge) },
                    colors = TopAppBarDefaults.topAppBarColors(containerColor = Color.Transparent),
                    navigationIcon = {
                        IconButton(onClick = toggleCarols) {
                            Icon(
                                painter = painterResource(
                                    if (carolsOn) R.drawable.ic_music_note else R.drawable.ic_music_off
                                ),
                                contentDescription = stringResource(
                                    if (carolsOn) R.string.action_music_off else R.string.action_music_on
                                ),
                                tint = if (carolsOn) {
                                    brand
                                } else {
                                    MaterialTheme.colorScheme.onSurface
                                }
                            )
                        }
                    },
                    actions = {
                        IconButton(onClick = { context.shareCountdown(countdown.countdown, countdown.sleepsMode) }) {
                            Icon(Icons.Filled.Share, contentDescription = stringResource(R.string.action_share))
                        }
                        IconButton(onClick = { showAbout = true }, modifier = Modifier.testTag("about")) {
                            Icon(Icons.Filled.Info, contentDescription = stringResource(R.string.action_about))
                        }
                    }
                )
            },
            bottomBar = {
                NavigationBar(containerColor = ChristmasLook.current.navigationBar) {
                    Tab.entries.forEach { item ->
                        NavigationBarItem(
                            selected = tab == item.ordinal,
                            onClick = { tab = item.ordinal },
                            modifier = Modifier.testTag(item.tag),
                            icon = {
                                Icon(
                                    imageVector =
                                        if (item == Tab.Countdown) Icons.Filled.Star else Icons.Filled.DateRange,
                                    contentDescription = null
                                )
                            },
                            label = { Text(stringResource(item.label)) },
                            colors = NavigationBarItemDefaults.colors(
                                selectedIconColor = LilloColors.current.onBrand,
                                selectedTextColor = LilloColors.current.accentText,
                                indicatorColor = brand
                            )
                        )
                    }
                }
            }
        ) { padding ->
            when (Tab.entries[tab]) {
                Tab.Countdown -> CountdownScreen(
                    state = countdown,
                    onSleepsModeChange = countdownViewModel::setSleepsMode,
                    reminderPrompt = reminderPrompt,
                    modifier = Modifier.padding(padding)
                )

                Tab.Advent -> AdventScreen(
                    state = advent,
                    canOpen = adventViewModel::canOpen,
                    onOpen = adventViewModel::open,
                    modifier = Modifier.padding(padding)
                )
            }
        }
    }

    if (showAbout) AboutSheet(onDismiss = { showAbout = false })
}

private fun Context.shareCountdown(state: CountdownState, sleepsMode: Boolean) {
    shareText("${shareMessage(resources, state, sleepsMode)}\n$PLAY_STORE_URL", getString(R.string.share_chooser))
}

@Composable
private fun ReminderPrompt(onYes: () -> Unit, onNo: () -> Unit) {
    GlassCard(Modifier.fillMaxWidth()) {
        Column(Modifier.padding(18.dp)) {
            Text(stringResource(R.string.reminder_prompt_title), style = MaterialTheme.typography.titleMedium)
            Text(
                stringResource(R.string.reminder_prompt_text),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(top = 4.dp, bottom = 10.dp)
            )
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(
                    onClick = onYes,
                    colors = ButtonDefaults.buttonColors(
                        containerColor = LilloColors.current.brand,
                        contentColor = LilloColors.current.onBrand
                    ),
                    modifier = Modifier.testTag("reminders_yes")
                ) { Text(stringResource(R.string.reminder_prompt_yes)) }
                TextButton(
                    onClick = onNo,
                    modifier = Modifier.testTag("reminders_no")
                ) { Text(stringResource(R.string.reminder_prompt_no)) }
            }
        }
    }
}
