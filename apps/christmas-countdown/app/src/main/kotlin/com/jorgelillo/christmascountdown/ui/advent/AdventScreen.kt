package com.jorgelillo.christmascountdown.ui.advent

import android.widget.Toast
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.AdventCalendar
import com.jorgelillo.christmascountdown.domain.AdventDoor
import com.jorgelillo.christmascountdown.ui.about.PLAY_STORE_URL
import com.jorgelillo.christmascountdown.ui.theme.ChristmasColors
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLook
import com.jorgelillo.core.designsystem.LilloIllustration
import com.jorgelillo.core.designsystem.LilloScreenHeader
import com.jorgelillo.core.designsystem.TestTagsAsResourceIds
import com.jorgelillo.core.designsystem.isShortScreen
import com.jorgelillo.core.designsystem.isWideScreen
import com.jorgelillo.core.designsystem.rememberLinkOpener
import com.jorgelillo.core.platform.shareText

private enum class DoorState { Locked, Openable, Opened, Done }

@Composable
internal fun AdventScreen(
    state: AdventUiState,
    canOpen: (Int) -> Boolean,
    onOpen: (Int) -> Unit,
    onDone: (door: Int, done: Boolean) -> Unit,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    val resources = LocalResources.current
    var shownDoor by rememberSaveable { mutableStateOf<Int?>(null) }
    // Phones upright: 4 columns. Landscape, handhelds and wide screens (tablets): 8, all 24 doors in
    // three rows; medium widths (tablets upright, foldables): 6.
    val width = with(LocalDensity.current) { LocalWindowInfo.current.containerSize.width.toDp() }
    val columns = when {
        isShortScreen() || isWideScreen() -> 8
        width >= 600.dp -> 6
        else -> 4
    }

    LazyVerticalGrid(
        columns = GridCells.Fixed(columns),
        modifier = modifier.fillMaxSize(),
        contentPadding = PaddingValues(16.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        item(span = { GridItemSpan(maxLineSpan) }) {
            LilloScreenHeader(
                title = stringResource(R.string.advent_title),
                subtitle = when {
                    !state.isSeason -> stringResource(R.string.advent_subtitle_locked)

                    state.donePlans.isEmpty() -> stringResource(R.string.advent_subtitle_season)

                    else -> pluralStringResource(
                        R.plurals.advent_subtitle_done,
                        state.donePlans.size,
                        state.donePlans.size,
                        AdventCalendar.DOORS
                    )
                },
                illustration = { size -> LilloIllustration(R.drawable.art_advent, size) },
                modifier = Modifier.padding(horizontal = 4.dp)
            )
        }
        items(state.doorOrder, key = { it }) { door ->
            val doorState = when {
                door in state.donePlans -> DoorState.Done
                door in state.openedDoors -> DoorState.Opened
                canOpen(door) -> DoorState.Openable
                else -> DoorState.Locked
            }
            Door(door, doorState) {
                if (doorState == DoorState.Locked) {
                    Toast.makeText(
                        context,
                        resources.getString(R.string.advent_door_locked, door),
                        Toast.LENGTH_SHORT
                    ).show()
                } else {
                    onOpen(door)
                    shownDoor = door
                }
            }
        }
    }

    shownDoor?.let { door ->
        val content = state.plan[door] ?: return@let
        val openLink = rememberLinkOpener()
        AlertDialog(
            onDismissRequest = { shownDoor = null },
            modifier = TestTagsAsResourceIds,
            confirmButton = {
                TextButton(onClick = { shownDoor = null }, modifier = Modifier.testTag("advent_close")) {
                    Text(stringResource(R.string.advent_close))
                }
            },
            dismissButton = {
                TextButton(
                    onClick = {
                        context.shareText(
                            resources.getString(
                                R.string.advent_share_text,
                                door,
                                resources.doorText(content),
                                PLAY_STORE_URL
                            )
                        )
                    },
                    modifier = Modifier.testTag("advent_share")
                ) { Text(stringResource(R.string.advent_share)) }
            },
            icon = { Text(if (content is AdventDoor.Song) "🎶" else "🎁", fontSize = 40.sp) },
            title = { Text(stringResource(R.string.advent_door, door)) },
            text = {
                // Scrolls so its buttons stay reachable on a landscape phone.
                Column(
                    Modifier.fillMaxWidth().verticalScroll(rememberScrollState()),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    when (content) {
                        is AdventDoor.Activity -> Text(
                            stringResource(content.activity.text()),
                            textAlign = TextAlign.Center
                        )

                        is AdventDoor.Song -> {
                            Text(
                                stringResource(R.string.advent_song_title),
                                style = MaterialTheme.typography.titleMedium
                            )
                            Text(
                                stringResource(R.string.advent_song_text, content.song.title, content.song.artist),
                                textAlign = TextAlign.Center,
                                modifier = Modifier.padding(top = 8.dp)
                            )
                            Button(
                                onClick = { openLink(content.song.url) },
                                modifier = Modifier.padding(top = 12.dp).testTag("advent_play")
                            ) { Text("▶ " + stringResource(R.string.advent_song_play)) }
                        }
                    }
                    val done = door in state.donePlans
                    FilterChip(
                        selected = done,
                        onClick = { onDone(door, !done) },
                        label = { Text(stringResource(if (done) R.string.advent_done else R.string.advent_mark_done)) },
                        leadingIcon = { Text(if (done) "⭐" else "☆", Modifier.clearAndSetSemantics { }) },
                        modifier = Modifier.padding(top = 12.dp).testTag("advent_done")
                    )
                }
            }
        )
    }
}

@Composable
private fun Door(number: Int, state: DoorState, onClick: () -> Unit) {
    val description = stringResource(
        when (state) {
            DoorState.Opened -> R.string.advent_door_opened
            DoorState.Done -> R.string.advent_door_done
            DoorState.Openable -> R.string.advent_door_openable
            DoorState.Locked -> R.string.advent_door_locked
        },
        number
    )
    val shape = MaterialTheme.shapes.small
    val look = ChristmasLook.current
    val background = Brush.linearGradient(
        when (state) {
            DoorState.Openable -> ChristmasColors.DoorOpenable
            DoorState.Opened, DoorState.Done -> look.doorOpened
            DoorState.Locked -> look.doorLocked
        }
    )
    val borderColor = when (state) {
        DoorState.Openable -> ChristmasColors.Gold
        DoorState.Opened -> look.doorOpenedBorder
        DoorState.Done -> ChristmasColors.Gold
        DoorState.Locked -> look.doorLockedBorder
    }
    Box(
        modifier = Modifier
            .aspectRatio(if (isShortScreen()) 1.2f else 0.85f)
            .clip(shape)
            .background(background)
            .border(1.dp, borderColor, shape)
            .clickable(onClick = onClick)
            .semantics { contentDescription = description },
        contentAlignment = Alignment.Center
    ) {
        // Every door keeps its day number; the corner says the state (lock or gift).
        Text(
            text = number.toString(),
            style = MaterialTheme.typography.headlineMedium,
            color = when (state) {
                DoorState.Locked -> look.doorLockedText
                DoorState.Opened, DoorState.Done -> look.doorOpenedText
                DoorState.Openable -> Color.White
            }
        )
        when (state) {
            DoorState.Locked -> Icon(
                imageVector = Icons.Filled.Lock,
                contentDescription = null,
                tint = look.doorLockIcon,
                modifier = Modifier.align(Alignment.TopEnd).padding(6.dp).size(12.dp)
            )

            DoorState.Opened, DoorState.Done -> Text(
                text = if (state == DoorState.Done) "⭐" else "🎁",
                // Sized like the lock: a corner mark, not text that grows into the number.
                fontSize = with(LocalDensity.current) { 14.dp.toSp() },
                modifier = Modifier.align(Alignment.TopEnd).padding(4.dp).clearAndSetSemantics { }
            )

            DoorState.Openable -> Unit
        }
    }
}
