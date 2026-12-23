package com.jorgelillo.christmascountdown.ui

import android.app.Application
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.jorgelillo.christmascountdown.R
import com.jorgelillo.christmascountdown.domain.AdventCalendar
import com.jorgelillo.christmascountdown.domain.AdventPlan
import com.jorgelillo.christmascountdown.ui.advent.AdventScreen
import com.jorgelillo.christmascountdown.ui.advent.AdventUiState
import com.jorgelillo.christmascountdown.ui.theme.ChristmasLight
import com.jorgelillo.core.designsystem.LilloTheme
import java.time.LocalDate
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config

/** What each advent door tells, beyond what its picture shows. */
@RunWith(AndroidJUnit4::class)
@Config(application = Application::class)
class AdventDoorsTest {
    @get:Rule
    val compose = createComposeRule()

    private val context = ApplicationProvider.getApplicationContext<Application>()

    private fun assertDoor(description: Int, door: Int) {
        val label = context.getString(description, door)
        compose.onNode(hasContentDescription(label) and hasText(door.toString())).assertIsDisplayed()
    }

    @Test
    fun everyDoorShowsItsDayNumberInEveryState() {
        compose.setContent {
            LilloTheme(ChristmasLight) {
                AdventScreen(
                    AdventUiState(
                        unlockedDoors = AdventCalendar.unlockedDoors(LocalDate.of(2026, 12, 3)),
                        doorOrder = listOf(1, 2, 3, 4),
                        plan = AdventPlan.forYear(2026),
                        openedDoors = setOf(1, 2),
                        donePlans = setOf(2)
                    ),
                    canOpen = { it <= 3 },
                    onOpen = {},
                    onDone = { _, _ -> }
                )
            }
        }
        assertDoor(R.string.advent_door_opened, 1)
        assertDoor(R.string.advent_door_done, 2)
        compose.onNodeWithText("1 of 24 plans done ⭐").assertIsDisplayed()
        assertDoor(R.string.advent_door_openable, 3)
        assertDoor(R.string.advent_door_locked, 4)
    }
}
