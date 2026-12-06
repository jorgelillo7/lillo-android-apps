package com.jorgelillo.christmascountdown.reminders

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import com.jorgelillo.christmascountdown.ChristmasCountdownApplication
import com.jorgelillo.christmascountdown.domain.ReminderSlot
import com.jorgelillo.christmascountdown.domain.Reminders
import java.time.LocalDate
import kotlinx.coroutines.flow.first

/** Shows the reminder planned for its date and slot, if it still applies, then plans the next one. */
class ReminderWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        val date = inputData.getString(ReminderScheduler.KEY_DATE)?.let(LocalDate::parse)
        val slot = inputData.getString(ReminderScheduler.KEY_SLOT)?.let { name ->
            ReminderSlot.entries.firstOrNull {
                it.name ==
                    name
            }
        }
        val app = applicationContext as ChristmasCountdownApplication
        val now = app.now()
        try {
            // Ran late (phone off all day): a reminder for another day is no use any more.
            if (date != null && slot != null && date == now.toLocalDate()) {
                val settings = app.settings
                val opened = date.dayOfMonth in settings.openedDoors(date.year).first()
                Reminders.due(date, slot, doorOpenedToday = opened)?.let {
                    SeasonNotifications.show(applicationContext, it, date)
                }
            }
        } finally {
            // Whatever happened to this one, the chain goes on (else it waits for the app to open).
            ReminderScheduler.scheduleNext(applicationContext, now.toLocalDateTime())
        }
        return Result.success()
    }
}
