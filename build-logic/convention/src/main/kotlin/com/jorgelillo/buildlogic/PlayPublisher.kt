package com.jorgelillo.buildlogic

import com.github.triplet.gradle.play.PlayPublisherExtension
import java.io.File
import org.gradle.api.Project
import org.gradle.kotlin.dsl.configure

/**
 * Gradle Play Publisher for every app and engine game: bundles, internal testing by default, and
 * one service account read from the Gradle property `play.credentials`, else
 * `~/.config/lillo-android-apps/play-service-account.json`, else Application Default Credentials
 * when `GOOGLE_APPLICATION_CREDENTIALS` is set (the Release workflow, through Workload Identity
 * Federation), else `ANDROID_PUBLISHER_CREDENTIALS`.
 */
internal fun Project.configurePlayPublisher() {
    extensions.configure<PlayPublisherExtension> {
        defaultToAppBundles.set(true)
        track.set("internal")
        val credentials = providers.gradleProperty("play.credentials").orNull?.let(::File)
            ?: File(System.getProperty("user.home"), ".config/lillo-android-apps/play-service-account.json")
        if (credentials.isFile) {
            serviceAccountCredentials.set(credentials)
        } else if (providers.environmentVariable("GOOGLE_APPLICATION_CREDENTIALS").isPresent) {
            useApplicationDefaultCredentials.set(true)
        }
    }
}
