package com.jorgelillo.christmascountdown.ui

import android.Manifest
import android.os.Build
import android.os.SystemClock
import androidx.activity.compose.LocalActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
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
import androidx.compose.material3.NavigationRail
import androidx.compose.material3.NavigationRailItem
import androidx.compose.material3.NavigationRailItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.ScaffoldDefaults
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
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.app.ActivityCompat
import androidx.lifecycle.compose.LifecycleResumeEffect
import androidx.lifecycle.compose.LifecycleStartEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.jorgelillo.christmascountdown.ChristmasCountdownApplication
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.CountdownState
import com.jorgelillo.christmascountdown.reminders.PermissionQuestion
import com.jorgelillo.christmascountdown.ui.about.AboutSheet
import com.jorgelillo.christmascountdown.ui.about.PLAY_STORE_URL
import com.jorgelillo.christmascountdown.ui.advent.AdventScreen
import com.jorgelillo.christmascountdown.ui.advent.AdventViewModel
import com.jorgelillo.christmascountdown.ui.components.Snowfall
import com.jorgelillo.christmascountdown.ui.countdown.CountdownScreen
import com.jorgelillo.christmascountdown.ui.countdown.CountdownViewModel
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLook
import com.jorgelillo.core.designsystem.LilloColors
import com.jorgelillo.core.designsystem.isShortScreen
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
    var remindersOn by remember { mutableStateOf(LilloNotifications.areOn(context)) }
    // Granted (or revoked) in system settings while away: check again on the way back.
    LifecycleResumeEffect(Unit) {
        canNotify = LilloNotifications.canNotify(context)
        remindersOn = LilloNotifications.areOn(context)
        adventViewModel.checkToday()
        onPauseOrDispose { }
    }
    // The nights left change at midnight: a new door opens with the app on screen too.
    LaunchedEffect((countdown.countdown as? CountdownState.Counting)?.sleeps) { adventViewModel.checkToday() }
    val promptDismissed by app.settings.reminderPromptDismissed.collectAsStateWithLifecycle(initialValue = true)
    val scope = rememberCoroutineScope()
    val askPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        canNotify = granted
        remindersOn = LilloNotifications.areOn(context)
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
    val turnOnReminders = rememberRemindersSwitch(remindersOn, onAnswer = {
        canNotify = LilloNotifications.canNotify(context)
        remindersOn = LilloNotifications.areOn(context)
        scope.launch { app.settings.dismissReminderPrompt() }
    })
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

    val cardText = rememberTextMeasurer()
    val resources = LocalResources.current
    val share: () -> Unit = {
        val state = countdown.countdown
        val message = "${shareMessage(resources, state, countdown.sleepsMode)}\n$PLAY_STORE_URL"
        val card = shareCardTexts(resources, state, countdown.sleepsMode)
        scope.launch { context.shareCountdownCard(card, cardText, message) }
    }
    val carols = @Composable { CarolsButton(carolsOn, toggleCarols) }
    val shareAndAbout = @Composable {
        ShareButton(share)
        AboutButton { showAbout = true }
    }
    // A phone sideways: a rail at the side instead of two bars, which left half the height.
    val short = isShortScreen()
    GradientBackground {
        Snowfall(Modifier.fillMaxSize())
        Scaffold(
            containerColor = Color.Transparent,
            contentWindowInsets = if (short) {
                WindowInsets.safeDrawing.only(WindowInsetsSides.Vertical + WindowInsetsSides.End)
            } else {
                ScaffoldDefaults.contentWindowInsets
            },
            topBar = {
                if (!short) {
                    CenterAlignedTopAppBar(
                        title = {
                            Text(stringResource(R.string.app_name), style = MaterialTheme.typography.titleLarge)
                        },
                        colors = TopAppBarDefaults.topAppBarColors(containerColor = Color.Transparent),
                        navigationIcon = { carols() },
                        actions = { shareAndAbout() }
                    )
                }
            },
            bottomBar = { if (!short) TabBar(selected = tab, onSelect = { tab = it }) }
        ) { padding ->
            Row(Modifier.fillMaxSize()) {
                if (short) {
                    TabRail(selected = tab, onSelect = { tab = it }) {
                        carols()
                        shareAndAbout()
                    }
                }
                // One place in the code for both layouts: a door left open is still open once the phone is turned.
                val modifier = Modifier.weight(1f).padding(padding)
                when (Tab.entries[tab]) {
                    Tab.Countdown -> CountdownScreen(
                        state = countdown,
                        onSleepsModeChange = countdownViewModel::setSleepsMode,
                        reminderPrompt = reminderPrompt,
                        modifier = modifier
                    )

                    Tab.Advent -> AdventScreen(
                        state = advent,
                        canOpen = adventViewModel::canOpen,
                        onOpen = adventViewModel::open,
                        onDone = adventViewModel::setDone,
                        modifier = modifier
                    )
                }
            }
        }
    }

    if (showAbout) AboutSheet(remindersOn, onReminders = turnOnReminders, onDismiss = { showAbout = false })
}

/**
 * What a tap on About's reminders row does: asks for the permission when that is all that is missing,
 * and opens the system's settings otherwise, also when Android no longer shows its question
 * ([PermissionQuestion]). [onAnswer] runs after the question.
 */
@Composable
private fun rememberRemindersSwitch(on: Boolean, onAnswer: () -> Unit): () -> Unit {
    val context = LocalContext.current
    val activity = LocalActivity.current
    val question = remember { PermissionQuestion() }
    fun canAskAgain() = activity != null &&
        ActivityCompat.shouldShowRequestPermissionRationale(activity, NOTIFICATIONS_PERMISSION)
    val ask = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (question.wasNotShown(granted, canAskAgain(), SystemClock.elapsedRealtime())) {
            context.startActivity(LilloNotifications.settings(context))
        }
        onAnswer()
    }
    return {
        if (on || LilloNotifications.canNotify(context)) {
            context.startActivity(LilloNotifications.settings(context))
        } else {
            question.asked(canAskAgain(), SystemClock.elapsedRealtime())
            ask.launch(NOTIFICATIONS_PERMISSION)
        }
    }
}

/** `Manifest.permission.POST_NOTIFICATIONS`, whose constant needs Android 13: only asked for from there on. */
private const val NOTIFICATIONS_PERMISSION = "android.permission.POST_NOTIFICATIONS"

@Composable
private fun CarolsButton(on: Boolean, onClick: () -> Unit) {
    IconButton(onClick = onClick) {
        Icon(
            painter = painterResource(if (on) R.drawable.ic_music_note else R.drawable.ic_music_off),
            contentDescription = stringResource(if (on) R.string.action_music_off else R.string.action_music_on),
            tint = if (on) LilloColors.current.brand else MaterialTheme.colorScheme.onSurface
        )
    }
}

@Composable
private fun ShareButton(onClick: () -> Unit) {
    IconButton(onClick = onClick, modifier = Modifier.testTag("share")) {
        Icon(Icons.Filled.Share, contentDescription = stringResource(R.string.action_share))
    }
}

@Composable
private fun AboutButton(onClick: () -> Unit) {
    IconButton(onClick = onClick, modifier = Modifier.testTag("about")) {
        Icon(Icons.Filled.Info, contentDescription = stringResource(R.string.action_about))
    }
}

@Composable
private fun TabIcon(tab: Tab) =
    Icon(if (tab == Tab.Countdown) Icons.Filled.Star else Icons.Filled.DateRange, contentDescription = null)

@Composable
private fun TabBar(selected: Int, onSelect: (Int) -> Unit) {
    NavigationBar(containerColor = ChristmasLook.current.navigationBar) {
        Tab.entries.forEach { item ->
            NavigationBarItem(
                selected = selected == item.ordinal,
                onClick = { onSelect(item.ordinal) },
                modifier = Modifier.testTag(item.tag),
                icon = { TabIcon(item) },
                label = { Text(stringResource(item.label)) },
                colors = NavigationBarItemDefaults.colors(
                    selectedIconColor = LilloColors.current.onBrand,
                    selectedTextColor = LilloColors.current.accentText,
                    indicatorColor = LilloColors.current.brand
                )
            )
        }
    }
}

/** [TabBar] for a phone sideways, with the title bar's [actions] under the tabs. */
@Composable
private fun TabRail(selected: Int, onSelect: (Int) -> Unit, actions: @Composable () -> Unit) {
    NavigationRail(containerColor = ChristmasLook.current.navigationBar) {
        Column(Modifier.verticalScroll(rememberScrollState()), horizontalAlignment = Alignment.CenterHorizontally) {
            Tab.entries.forEach { item ->
                NavigationRailItem(
                    selected = selected == item.ordinal,
                    onClick = { onSelect(item.ordinal) },
                    modifier = Modifier.testTag(item.tag),
                    icon = { TabIcon(item) },
                    label = {
                        // The rail stays as narrow with the largest text: the countdown needs the width.
                        Text(
                            stringResource(item.label),
                            Modifier.width(72.dp),
                            textAlign = TextAlign.Center,
                            letterSpacing = 0.sp,
                            maxLines = 1,
                            softWrap = false,
                            autoSize = TextAutoSize.StepBased(
                                minFontSize = 5.sp,
                                maxFontSize = MaterialTheme.typography.labelMedium.fontSize,
                                stepSize = 0.5.sp
                            )
                        )
                    },
                    colors = NavigationRailItemDefaults.colors(
                        selectedIconColor = LilloColors.current.onBrand,
                        selectedTextColor = LilloColors.current.accentText,
                        indicatorColor = LilloColors.current.brand
                    )
                )
            }
            actions()
        }
    }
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
            // The second button goes under the first where both do not fit.
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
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
