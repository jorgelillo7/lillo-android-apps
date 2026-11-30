extends RefCounted
## What the game asks of Android through Godot's AndroidRuntime and JavaClassWrapper: the link it
## was opened with, and sharing a picture through Android's share sheet. Off Android both answer
## as if there were nothing to do, so callers fall back to their plain path.


static func _activity() -> Object:
	if not Engine.has_singleton("AndroidRuntime"):
		return null
	return Engine.get_singleton("AndroidRuntime").getActivity()


## The link the game was opened (or brought back) with, e.g. granlloron://jornada/GL1.…, or "".
static func opened_link() -> String:
	var activity := _activity()
	if activity == null:
		return ""
	var intent = activity.getIntent()
	if intent == null:
		return ""
	var data = intent.getDataString()
	return str(data) if data != null else ""


## Shares the PNG at `path` (an absolute path the app can read) with `text` through the share
## sheet: the picture is put in the phone's gallery first, which hands out a link any app can open.
## False when it could not, so the caller can share the text alone.
static func share_image(path: String, text: String, title: String) -> bool:
	var activity := _activity()
	if activity == null:
		return false
	var media := JavaClassWrapper.wrap("android.provider.MediaStore$Images$Media")
	var link = media.insertImage(activity.getContentResolver(), path, title, text)
	if link == null or str(link) == "":
		return false
	var intents := JavaClassWrapper.wrap("android.content.Intent")
	var send = intents.parseUri("intent:#Intent;action=android.intent.action.SEND;type=image/png;end", 0)
	var uri = JavaClassWrapper.wrap("android.net.Uri").parse(str(link))
	send.putExtra("android.intent.extra.STREAM", uri)
	send.putExtra("android.intent.extra.TEXT", text)
	send.addFlags(1)  # FLAG_GRANT_READ_URI_PERMISSION
	activity.startActivity(intents.createChooser(send, title))
	return true
