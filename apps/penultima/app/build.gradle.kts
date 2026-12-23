plugins {
    alias(libs.plugins.jorgelillo.android.application)
    alias(libs.plugins.jorgelillo.android.compose)
    alias(libs.plugins.jorgelillo.android.screenshots)
}

android {
    namespace = "com.jorgelillo.penultima"

    defaultConfig {
        applicationId = "com.jorgelillo.penultima"
        versionCode = 1
        versionName = "1.0"
    }

    // Release signing and R8: the jorgelillo.android.application convention plugin.
}

dependencies {
    implementation(projects.core.designsystem)

    implementation(libs.android.browser.helper)
    implementation(libs.androidx.browser)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.core.ktx)
}
