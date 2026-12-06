import com.android.build.api.dsl.ApplicationExtension
import com.jorgelillo.buildlogic.compileSdk
import com.jorgelillo.buildlogic.configurePlayPublisher
import com.jorgelillo.buildlogic.intVersion
import com.jorgelillo.buildlogic.libs
import org.gradle.api.GradleException
import org.gradle.api.Plugin
import org.gradle.api.Project
import org.gradle.kotlin.dsl.configure

/**
 * An engine game's `engine/<game>/play/` module: its Google Play side only (listing, graphics and
 * release notes in `src/main/play/`); Godot builds the app and this module compiles nothing. The
 * package, version code and version name come from the game's `../export_presets.cfg`, so the
 * listing and the bundle agree.
 */
class EnginePlayConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        pluginManager.apply("com.android.application")
        pluginManager.apply("com.github.triplet.play")
        val presets = file("../export_presets.cfg")
        val lines = presets.readLines()
        fun preset(key: String) = lines.firstOrNull { it.startsWith("$key=") }?.substringAfter('=')?.trim('"')
            ?: throw GradleException("$presets has no $key")
        extensions.configure<ApplicationExtension> {
            namespace = preset("package/unique_name")
            compileSdk = libs.compileSdk().first
            defaultConfig {
                applicationId = preset("package/unique_name")
                minSdk = libs.intVersion("appMinSdk")
                versionCode = preset("version/code").toInt()
                versionName = preset("version/name")
            }
        }
        configurePlayPublisher()
    }
}
