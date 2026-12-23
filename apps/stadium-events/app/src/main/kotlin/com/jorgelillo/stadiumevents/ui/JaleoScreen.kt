package com.jorgelillo.stadiumevents.ui

import androidx.annotation.StringRes
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Info
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.core.designsystem.LilloBigButton
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloPage
import com.jorgelillo.core.designsystem.LilloSecondaryButton
import com.jorgelillo.core.designsystem.LilloSectionTitle
import com.jorgelillo.core.designsystem.LilloSheet
import com.jorgelillo.core.designsystem.LilloWidgetCard
import com.jorgelillo.core.designsystem.accentEdge
import com.jorgelillo.core.designsystem.rememberLinkOpener
import com.jorgelillo.core.platform.WidgetOffer
import com.jorgelillo.stadiumevents.R
import com.jorgelillo.stadiumevents.domain.Day
import com.jorgelillo.stadiumevents.domain.Level
import com.jorgelillo.stadiumevents.domain.UpcomingDay
import com.jorgelillo.stadiumevents.ui.theme.JaleoPalette

/**
 * The whole app: one answer for tomorrow (and for today on an event day), the next busy days, and
 * where the data comes from. Big text on purpose: it is for people who never look at event calendars.
 */
@Composable
internal fun JaleoScreen(
    state: JaleoUiState?,
    palette: JaleoPalette,
    onAbout: () -> Unit,
    onRetry: () -> Unit,
    /** The home-screen widget card, offered until one is placed. */
    widget: WidgetOffer = WidgetOffer(placed = true, pinnable = false),
    onAddWidget: () -> Unit = {},
    /** Notifications can't be shown: the calm card says so instead of promising a reminder. */
    remindersOff: Boolean = false,
    onTurnOnReminders: () -> Unit = {},
    /** Sends a message about an event to someone. */
    onShare: (String) -> Unit = {}
) {
    val resources = LocalResources.current
    val texts = remember(resources, resources.configuration) { JaleoTexts(resources) }
    LilloPage(
        title = null,
        onBack = null,
        background = SolidColor(palette.background),
        contentColor = palette.text,
        readable = true,
        actions = {
            IconButton(onClick = onAbout, modifier = Modifier.testTag("about")) {
                Icon(Icons.Outlined.Info, contentDescription = stringResource(R.string.action_about))
            }
        }
    ) {
        Column(
            Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Column {
                Text(
                    stringResource(
                        if (state?.todayAnswer is Day.Busy) R.string.question_today else R.string.question
                    ),
                    fontSize = 32.sp,
                    lineHeight = 38.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier.semantics { heading() }
                )
                Text(stringResource(R.string.place), fontSize = 18.sp, color = palette.secondaryText)
            }
            when {
                state == null -> Unit

                state.fetchedAt == null -> LoadingCard(state.offline, state.refreshing, palette, onRetry)

                else -> {
                    if (state.todayAnswer is Day.Busy) {
                        AnswerCard(state.todayAnswer, texts.todayLabel(state.today), texts, palette, tag = "today")
                    }
                    AnswerCard(
                        state.tomorrow,
                        texts.tomorrowLabel(state.tomorrow.date),
                        texts,
                        palette,
                        tag = "answer",
                        remindersOff = remindersOff,
                        onTurnOnReminders = onTurnOnReminders,
                        checked = state.fetchedAt.takeIf {
                            state.stale
                        }?.let { texts.checkedDay(it, state.today, state.zone) },
                        refreshing = state.refreshing,
                        onRetry = onRetry
                    )
                    Upcoming(state.upcoming, texts, palette, onShare)
                    if (!widget.placed) {
                        LilloWidgetCard(
                            stringResource(R.string.app_name),
                            widget.pinnable,
                            onAddWidget,
                            titleStyle = TextStyle(fontSize = 21.sp, fontWeight = FontWeight.Bold, lineHeight = 27.sp),
                            bodyStyle = TextStyle(fontSize = 18.sp, lineHeight = 24.sp)
                        )
                    }
                    Footer(state, texts, palette, onRetry)
                }
            }
        }
    }
}

@Composable
private fun Card(colour: Color, tag: String, content: @Composable () -> Unit) = Box(
    Modifier.fillMaxWidth().clip(RoundedCornerShape(28.dp)).background(colour).padding(24.dp).testTag(tag)
) { content() }

@Composable
private fun AnswerCard(
    day: Day,
    label: String,
    texts: JaleoTexts,
    palette: JaleoPalette,
    tag: String,
    remindersOff: Boolean = false,
    onTurnOnReminders: () -> Unit = {},
    /** The day of the last check, when it is too long ago to say "quiet" flatly. */
    checked: String? = null,
    refreshing: Boolean = false,
    onRetry: () -> Unit = {}
) {
    val colour = when (day) {
        is Day.Calm -> palette.calm
        is Day.Busy -> if (day.event.level == Level.MAX) palette.max else palette.busy
    }
    val art = when (day) {
        is Day.Calm -> R.drawable.art_calm
        is Day.Busy -> if (day.event.level == Level.MAX) R.drawable.art_max else R.drawable.art_busy
    }
    Card(colour, tag = tag) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            // The picture sits beside the day, never over the answer, which keeps the full width.
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    label,
                    fontSize = 20.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = palette.onCard,
                    modifier = Modifier.weight(1f)
                )
                LilloIllustration(art, 64.dp, Modifier.padding(start = 12.dp))
            }
            val answer = when (day) {
                is Day.Calm -> if (checked == null) R.string.answer_calm else R.string.answer_calm_stale
                is Day.Busy -> if (day.maybe) R.string.answer_maybe else R.string.answer_busy
            }
            Text(
                stringResource(answer),
                fontSize = 40.sp,
                lineHeight = 46.sp,
                fontWeight = FontWeight.Bold,
                color = palette.onCard
            )
            when (day) {
                is Day.Busy -> {
                    Text(
                        texts.what(day.event),
                        fontSize = 28.sp,
                        fontWeight = FontWeight.Bold,
                        color = palette.onCard
                    )
                    Text(texts.title(day.event), fontSize = 22.sp, color = palette.onCard)
                    Spacer(Modifier.height(4.dp))
                    Text(texts.hint(day), fontSize = 19.sp, lineHeight = 26.sp, color = palette.onCard)
                }

                is Day.Calm -> {
                    if (checked == null) {
                        Text(stringResource(R.string.calm_line), fontSize = 22.sp, color = palette.onCard)
                    } else {
                        Text(
                            stringResource(R.string.calm_stale, checked),
                            fontSize = 19.sp,
                            lineHeight = 26.sp,
                            fontWeight = FontWeight.Bold,
                            color = palette.onCard,
                            modifier = Modifier.testTag("stale")
                        )
                        CardButton(R.string.retry, onRetry, palette, "check_again", enabled = !refreshing)
                    }
                    Text(
                        stringResource(if (remindersOff) R.string.reminders_off else R.string.calm_reminder),
                        fontSize = 19.sp,
                        lineHeight = 26.sp,
                        color = palette.onCard
                    )
                    if (remindersOff) {
                        CardButton(R.string.reminders_turn_on, onTurnOnReminders, palette, "reminders_on")
                    }
                }
            }
        }
    }
}

/** A button on the calm card: the card's own two colours, the other way round. */
@Composable
private fun CardButton(
    @StringRes text: Int,
    onClick: () -> Unit,
    palette: JaleoPalette,
    tag: String,
    enabled: Boolean = true
) = Button(
    onClick = onClick,
    enabled = enabled,
    colors = ButtonDefaults.buttonColors(containerColor = palette.onCard, contentColor = palette.calm),
    modifier = Modifier.testTag(tag)
) {
    Text(stringResource(text), fontSize = 19.sp)
}

/** The next busy days; a tap on one offers to tell someone and, when there is one, its official page. */
@Composable
private fun Upcoming(days: List<UpcomingDay>, texts: JaleoTexts, palette: JaleoPalette, onShare: (String) -> Unit) =
    Column(
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        var open by rememberSaveable { mutableStateOf<String?>(null) }
        LilloSectionTitle(
            stringResource(R.string.upcoming_title),
            modifier = Modifier.padding(top = 8.dp).semantics { heading() },
            color = palette.text,
            style = TextStyle(fontSize = 24.sp),
            fontWeight = FontWeight.Bold
        )
        if (days.isEmpty()) {
            Text(stringResource(R.string.upcoming_none), fontSize = 19.sp, color = palette.secondaryText)
        }
        days.forEach { day ->
            Column(
                Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(20.dp))
                    .background(palette.surface)
                    .clickable(onClickLabel = stringResource(R.string.upcoming_open)) { open = day.event.id }
                    .accentEdge(if (day.event.level == Level.MAX) palette.max else palette.busy, width = 10.dp)
                    .padding(start = 28.dp, end = 18.dp, top = 14.dp, bottom = 14.dp)
                    .testTag("upcoming_${day.event.id}")
            ) {
                Text(texts.upcomingWhen(day), fontSize = 21.sp, fontWeight = FontWeight.Bold)
                Text(texts.upcomingWhat(day), fontSize = 18.sp, lineHeight = 24.sp, color = palette.secondaryText)
            }
        }
        days.firstOrNull { it.event.id == open }?.let { day ->
            EventSheet(day, texts, palette, onShare, onDismiss = { open = null })
        }
    }

/** What there is on [day], a message about it to send, and the stadium's or the club's page. */
@Composable
private fun EventSheet(
    day: UpcomingDay,
    texts: JaleoTexts,
    palette: JaleoPalette,
    onShare: (String) -> Unit,
    onDismiss: () -> Unit
) = LilloSheet(onDismiss, palette.surface) {
    val openLink = rememberLinkOpener()
    Text(
        texts.upcomingWhen(day),
        fontSize = 26.sp,
        lineHeight = 32.sp,
        fontWeight = FontWeight.Bold,
        color = palette.text
    )
    Text(
        texts.details(day),
        fontSize = 19.sp,
        lineHeight = 26.sp,
        color = palette.text
    )
    LilloBigButton(
        stringResource(R.string.share_event),
        {
            onDismiss()
            onShare(texts.message(day))
        },
        modifier = Modifier.testTag("share_event")
    )
    day.event.officialPage?.let { page ->
        LilloSecondaryButton(
            stringResource(R.string.official_page),
            {
                onDismiss()
                openLink(page)
            },
            Modifier.testTag("official_page"),
            contentColor = palette.text
        )
    }
}

@Composable
private fun LoadingCard(offline: Boolean, refreshing: Boolean, palette: JaleoPalette, onRetry: () -> Unit) =
    Card(palette.surface, tag = "loading") {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(
                    stringResource(if (offline && !refreshing) R.string.offline else R.string.loading),
                    fontSize = 22.sp,
                    fontWeight = FontWeight.SemiBold
                )
                if (offline) RetryButton(onRetry, enabled = !refreshing)
            }
            if (offline) LilloIllustration(R.drawable.art_offline, 72.dp, Modifier.padding(start = 12.dp))
        }
    }

@Composable
private fun Footer(state: JaleoUiState, texts: JaleoTexts, palette: JaleoPalette, onRetry: () -> Unit) {
    Column(Modifier.padding(top = 8.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Text(stringResource(R.string.sources), fontSize = 15.sp, lineHeight = 21.sp, color = palette.secondaryText)
        state.fetchedAt?.let {
            Text(texts.checkedAt(it, state.today, state.zone), fontSize = 15.sp, color = palette.secondaryText)
        }
        if (state.offline) {
            // While "Try again" is downloading, it says so: a button that seems to do nothing reads as broken.
            Text(
                stringResource(if (state.refreshing) R.string.loading else R.string.offline),
                fontSize = 15.sp,
                color = palette.secondaryText
            )
            RetryButton(onRetry, enabled = !state.refreshing)
        }
    }
}

@Composable
private fun RetryButton(onRetry: () -> Unit, enabled: Boolean) =
    TextButton(onClick = onRetry, enabled = enabled, modifier = Modifier.testTag("retry")) {
        Text(stringResource(R.string.retry), fontSize = 18.sp)
    }
