package com.jorgelillo.christmascountdown.ui.countdown

import androidx.annotation.DrawableRes
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.CountdownState
import com.jorgelillo.christmascountdown.domain.TimeLeft
import com.jorgelillo.christmascountdown.ui.GlassCard
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloColors
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloSectionTitle
import com.jorgelillo.core.designsystem.LilloTheme
import com.jorgelillo.core.designsystem.idleFloat
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.isWideScreen
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle

@Composable
internal fun CountdownScreen(
    state: CountdownUiState,
    onSleepsModeChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier,
    reminderPrompt: (@Composable () -> Unit)? = null
) {
    val short = isShortScreen()
    // A tablet sideways is not short, but the picture would push the Time/Sleeps switch below the fold.
    val art = !short && !isWideScreen()
    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 16.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        when (val countdown = state.countdown) {
            CountdownState.ChristmasDay -> ChristmasDayContent(art = art)

            is CountdownState.Counting -> {
                val hero = @Composable {
                    AnimatedContent(
                        targetState = state.sleepsMode,
                        transitionSpec = { fadeIn() togetherWith fadeOut() },
                        label = "countdown-mode"
                    ) { sleepsMode ->
                        // The picture only where the screen has room for it above the number.
                        if (sleepsMode) {
                            SleepsContent(countdown.sleeps, art = art)
                        } else {
                            TimeContent(countdown.timeLeft, art = art)
                        }
                    }
                }
                val details = @Composable {
                    Text(
                        text = countdown.target.formatted(),
                        style = MaterialTheme.typography.titleMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(Modifier.height(if (short) 16.dp else 28.dp))
                    ModeSelector(sleepsMode = state.sleepsMode, onChange = onSleepsModeChange)
                    if (reminderPrompt != null) {
                        Spacer(Modifier.height(if (short) 16.dp else 28.dp))
                        reminderPrompt()
                    }
                }
                if (short) {
                    // Landscape and handhelds: the countdown on the left, date and mode beside it.
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(24.dp)
                    ) {
                        Box(Modifier.weight(1f), contentAlignment = Alignment.Center) { hero() }
                        Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally) { details() }
                    }
                } else {
                    hero()
                    Spacer(Modifier.height(20.dp))
                    details()
                }
            }
        }
    }
}

@Composable
private fun TimeContent(timeLeft: TimeLeft, art: Boolean) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        if (art) HeroArt(R.drawable.art_tree, 168.dp)
        SectionLabel(stringResource(R.string.countdown_title))
        HeroNumber(timeLeft.days.toString())
        Text(
            text = pluralStringResource(R.plurals.unit_days, timeLeft.days.toInt()),
            style = MaterialTheme.typography.titleLarge,
            color = LilloColors.current.accentText
        )
        Spacer(Modifier.height(24.dp))
        Row(
            modifier = Modifier.fillMaxWidth().widthIn(max = 420.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            TimeUnitCard(timeLeft.hours, stringResource(R.string.unit_hours), Modifier.weight(1f))
            TimeUnitCard(timeLeft.minutes, stringResource(R.string.unit_minutes), Modifier.weight(1f))
            TimeUnitCard(timeLeft.seconds, stringResource(R.string.unit_seconds), Modifier.weight(1f))
        }
    }
}

@Composable
private fun SleepsContent(sleeps: Long, art: Boolean) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        if (art) HeroArt(R.drawable.art_sleeps, 140.dp)
        SectionLabel(stringResource(R.string.sleeps_title))
        HeroNumber(sleeps.toString())
        Text(
            text = pluralStringResource(R.plurals.sleeps_left, sleeps.toInt(), sleeps),
            style = MaterialTheme.typography.titleLarge,
            color = LilloColors.current.accentText
        )
        // A row of moons, one per night, for the last two weeks. Silent: the number already says it.
        if (sleeps in 1..14) {
            Spacer(Modifier.height(24.dp))
            Text(
                text = "🌙".repeat(sleeps.toInt()),
                fontSize = 22.sp,
                textAlign = TextAlign.Center,
                modifier = Modifier.clearAndSetSemantics { }
            )
        } else if (!art) {
            Spacer(Modifier.height(24.dp))
            Text(text = "🌙 🎄 🎁", fontSize = 28.sp, modifier = Modifier.clearAndSetSemantics { })
        }
    }
}

@Composable
private fun ChristmasDayContent(art: Boolean) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        if (art) {
            LilloIllustration(R.drawable.art_tree, 200.dp, Modifier.idleFloat())
        } else {
            Text(text = "🎄", fontSize = 96.sp)
        }
        Spacer(Modifier.height(16.dp))
        Text(
            text = stringResource(R.string.christmas_day_title),
            style = MaterialTheme.typography.displayMedium,
            color = LilloColors.current.accentText,
            textAlign = TextAlign.Center
        )
        Spacer(Modifier.height(12.dp))
        Text(
            text = stringResource(R.string.christmas_day_body),
            style = MaterialTheme.typography.bodyLarge,
            textAlign = TextAlign.Center
        )
    }
}

/** The drawn picture above the countdown's number, bobbing gently. */
@Composable
private fun HeroArt(@DrawableRes id: Int, size: Dp) {
    LilloIllustration(id, size, Modifier.padding(bottom = 12.dp).idleFloat())
}

@Composable
private fun SectionLabel(text: String) =
    LilloSectionTitle(text, uppercase = true, style = MaterialTheme.typography.labelSmall)

@Composable
private fun HeroNumber(value: String) {
    Text(
        text = value,
        style = MaterialTheme.typography.displayLarge.copy(fontSize = 120.sp, lineHeight = 124.sp),
        color = MaterialTheme.colorScheme.onSurface
    )
}

/** [style]'s size, or as much less as its line needs. */
private fun shrinking(style: TextStyle) =
    TextAutoSize.StepBased(minFontSize = 5.sp, maxFontSize = style.fontSize, stepSize = 0.5.sp)

@Composable
private fun TimeUnitCard(value: Int, label: String, modifier: Modifier = Modifier) {
    GlassCard(modifier = modifier) {
        Column(
            modifier = Modifier.fillMaxWidth().padding(vertical = 16.dp, horizontal = 4.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // Three cards share a small screen: with the largest text both lines shrink to stay whole.
            Text(
                text = "%02d".format(value),
                style = MaterialTheme.typography.displaySmall,
                maxLines = 1,
                softWrap = false,
                autoSize = shrinking(MaterialTheme.typography.displaySmall)
            )
            Text(
                text = label.uppercase(),
                style = MaterialTheme.typography.labelSmall,
                maxLines = 1,
                softWrap = false,
                autoSize = shrinking(MaterialTheme.typography.labelSmall),
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
private fun ModeSelector(sleepsMode: Boolean, onChange: (Boolean) -> Unit) {
    val options = listOf(stringResource(R.string.mode_time), stringResource(R.string.mode_sleeps))
    SingleChoiceSegmentedButtonRow(modifier = Modifier.widthIn(max = 320.dp).fillMaxWidth()) {
        options.forEachIndexed { index, label ->
            SegmentedButton(
                selected = sleepsMode == (index == 1),
                onClick = { onChange(index == 1) },
                shape = SegmentedButtonDefaults.itemShape(index, options.size),
                colors = SegmentedButtonDefaults.colors(
                    activeContainerColor = LilloColors.current.brand,
                    activeContentColor = LilloColors.current.onBrand,
                    inactiveContainerColor = androidx.compose.ui.graphics.Color.Transparent
                )
            ) { Text(label) }
        }
    }
}

@Composable
private fun LocalDate.formatted(): String {
    val formatter = remember { DateTimeFormatter.ofLocalizedDate(FormatStyle.FULL) }
    return format(formatter).replaceFirstChar { it.uppercase() }
}

@Preview
@Composable
private fun CountdownScreenPreview() {
    LilloTheme(ChristmasLight) {
        CountdownScreen(
            state = CountdownUiState(CountdownState.Counting(TimeLeft(83, 5, 42, 7), 84, LocalDate.of(2026, 12, 25))),
            onSleepsModeChange = {}
        )
    }
}
