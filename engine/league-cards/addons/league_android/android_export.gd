@tool
extends EditorExportPlugin
## Lets a jornada link open the game: the main activity answers granlloron://jornada/<code> (the
## /j/ web page's "ABRIR EN EL JUEGO" button). Manifest snippets need Godot's Gradle build, which
## scripts/engine-export.sh uses for a game with this plugin.

const SCHEME := "granlloron"
const HOST := "jornada"


func _get_name() -> String:
	return "LeagueAndroid"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid


func _get_android_manifest_activity_element_contents(platform: EditorExportPlatform, debug: bool) -> String:
	return """
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="%s" android:host="%s" />
            </intent-filter>
""" % [SCHEME, HOST]
