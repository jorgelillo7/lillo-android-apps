@tool
extends EditorExportPlugin
## Lets a result or challenge link open the game: one activity alias of Godot's activity answers
## puttdash://g/<code> (the /g/ page's "Open in the game" button) and, as a verified App Link, the
## shared https://jorgelillo7.github.io/g/#<code> itself. Manifest snippets need Godot's Gradle
## build, which scripts/engine-export.sh uses for a game with this plugin.
##
## The filters go on an alias of their own, never through _get_android_manifest_activity_element_contents:
## Godot copies those contents onto both GodotApp and its GodotAppLauncher alias, and two matching
## components put Android's "Open with" chooser in front of the link.

const SCHEME := "puttdash"
const HOST := "g"
## The verified App Link: jorgelillo7.github.io/.well-known/assetlinks.json lists the app signing key.
const WEB_HOST := "jorgelillo7.github.io"
const WEB_PATH := "/g/"
const LINK_ALIAS := "com.godot.game.GodotAppLink"


func _get_name() -> String:
	return "PuttDashAndroid"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid


func _get_android_manifest_application_element_contents(platform: EditorExportPlatform, debug: bool) -> String:
	return link_alias()


## The alias that answers both links. Godot writes it before its own activity tag; AGP's manifest
## merger moves each activity-alias right after its target, as Android needs, so its
## targetActivity must stay the full class name. scripts/check_link_targets.py checks both on every
## export.
static func link_alias() -> String:
	return """
        <activity-alias
            android:name="%s"
            android:targetActivity="com.godot.game.GodotApp"
            android:exported="true">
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
        </activity-alias>
""" % [LINK_ALIAS, SCHEME, HOST, WEB_HOST, WEB_PATH]
