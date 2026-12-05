import com.android.build.api.dsl.CommonExtension
import com.android.build.api.variant.AndroidComponentsExtension
import com.android.build.api.variant.HasHostTests
import com.android.build.api.variant.HostTestBuilder
import com.jorgelillo.buildlogic.intVersion
import com.jorgelillo.buildlogic.libs
import org.gradle.api.DefaultTask
import org.gradle.api.Plugin
import org.gradle.api.Project
import org.gradle.api.file.DirectoryProperty
import org.gradle.api.provider.Property
import org.gradle.api.tasks.Input
import org.gradle.api.tasks.OutputDirectory
import org.gradle.api.tasks.TaskAction
import org.gradle.api.tasks.testing.Test
import org.gradle.kotlin.dsl.dependencies
import org.gradle.kotlin.dsl.register

/**
 * Unit tests that need Android classes (Context, DataStore, ICU, Intent) run on the JVM with
 * Robolectric: `@RunWith(AndroidJUnit4::class)` in `src/test`, no emulator. They run on the catalog's
 * `robolectricSdk` through a generated `robolectric.properties`; a test names another level only
 * when it checks that level's behaviour (`@Config(sdk = [25])`).
 */
class AndroidRobolectricConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        pluginManager.withPlugin("com.android.base") {
            extensions.getByType(CommonExtension::class.java).testOptions.unitTests.isIncludeAndroidResources = true
            val config = tasks.register<RobolectricConfigTask>("generateRobolectricConfig") {
                sdk.set(libs.intVersion("robolectricSdk"))
                outputDir.set(layout.buildDirectory.dir("generated/robolectric"))
            }
            extensions.getByType(AndroidComponentsExtension::class.java).onVariants { variant ->
                (variant as? HasHostTests)?.hostTests?.get(HostTestBuilder.UNIT_TEST_TYPE)
                    ?.sources?.resources?.addGeneratedSourceDirectory(config, RobolectricConfigTask::outputDir)
            }
        }
        // Robolectric reaches into FileDescriptor (SDK 36 shared memory); recent JDKs need it opened.
        tasks.withType(Test::class.java).configureEach {
            jvmArgs(
                "--add-opens=java.base/java.io=ALL-UNNAMED",
                "--add-exports=java.base/jdk.internal.access=ALL-UNNAMED"
            )
        }
        dependencies {
            add("testImplementation", libs.findLibrary("junit").get())
            add("testImplementation", libs.findLibrary("kotlin-test").get())
            add("testImplementation", libs.findLibrary("robolectric").get())
            add("testImplementation", libs.findLibrary("androidx-test-ext-junit").get())
            add("testImplementation", libs.findLibrary("kotlinx-coroutines-test").get())
            add("testImplementation", libs.findLibrary("turbine").get())
            // MainDispatcherRule and Turbine helpers shared by every app's ViewModel tests.
            add("testImplementation", project(":core:testing"))
        }
    }
}

/** Writes `robolectric.properties` at the root of the test classpath: the default for every test class. */
abstract class RobolectricConfigTask : DefaultTask() {
    @get:Input
    abstract val sdk: Property<Int>

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @TaskAction
    fun write() {
        outputDir.get().file("robolectric.properties").asFile.writeText("sdk=${sdk.get()}\n")
    }
}
