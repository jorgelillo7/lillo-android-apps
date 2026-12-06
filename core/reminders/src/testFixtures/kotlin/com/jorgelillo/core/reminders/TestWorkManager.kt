// Test code: it runs on the JVM, where java.time is there whatever the app's minSdk.
@file:SuppressLint("NewApi")

package com.jorgelillo.core.reminders

import android.annotation.SuppressLint
import android.content.Context
import androidx.work.Clock
import androidx.work.Configuration
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.testing.SynchronousExecutor
import androidx.work.testing.WorkManagerTestInitHelper
import java.time.LocalDateTime
import java.time.ZoneId
import java.util.concurrent.TimeUnit

/**
 * WorkManager for a test, on its own clock starting at [start] and moved by hand ([passMinutes]):
 * a job becomes due without running. Create it before scheduling anything.
 */
class TestWorkManager(private val context: Context, start: LocalDateTime) {
    private var clockMillis = start.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli()

    init {
        val config = Configuration.Builder()
            .setExecutor(SynchronousExecutor())
            .setClock(Clock { clockMillis })
            .build()
        WorkManagerTestInitHelper.initializeTestWorkManager(context, config)
    }

    fun passMinutes(minutes: Long) {
        clockMillis += TimeUnit.MINUTES.toMillis(minutes)
    }

    /** Every job of the unique work [name], whatever its state. */
    fun jobs(name: String): List<WorkInfo> = WorkManager.getInstance(context).getWorkInfosForUniqueWork(name).get()

    /** The jobs of [name] still waiting to run. */
    fun pending(name: String): List<WorkInfo> = jobs(name).filter { it.state == WorkInfo.State.ENQUEUED }
}
