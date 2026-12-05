@tool
extends EditorExportPlugin
## Lets a result or challenge link open the game: the main activity answers puttdash://g/<code>
## (the /g/ page's "Open in the game" button) and, as a verified App Link, the shared
## https://jorgelillo7.github.io/g/#<code> itself. Manifest snippets need Godot's Gradle build, which
## scripts/engine-export.sh uses for a game with this plugin.

const SCHEME := "puttdash"
const HOST := "g"
## The verified App Link: jorgelillo7.github.io/.well-known/assetlinks.json lists the app signing key.
const WEB_HOST := "jorgelillo7.github.io"
const WEB_PATH := "/g/"


func _get_name() -> String:
	return "PuttDashAndroid"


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
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="https" android:host="%s" android:pathPrefix="%s" />
            </intent-filter>
""" % [SCHEME, HOST, WEB_HOST, WEB_PATH]
