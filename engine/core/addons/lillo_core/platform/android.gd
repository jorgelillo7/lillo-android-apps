## What a game asks of Android through Godot's AndroidRuntime and JavaClassWrapper, with no plugin:
## the link it was opened (or brought back) with, and sharing text through the share sheet. Off
## Android every call answers as if there were nothing to do, so callers keep their plain path (the
## clipboard, no link).
class_name LilloAndroid
extends RefCounted

static func _activity() -> Object:
	if not Engine.has_singleton("AndroidRuntime"):
		return null
	return Engine.get_singleton("AndroidRuntime").getActivity()


## The link the game was opened or brought back with (e.g. puttdash://g/PD1…), or "".
static func opened_link() -> String:
	var activity := _activity()
	if activity == null:
		return ""
	var intent = activity.getIntent()
	if intent == null:
		return ""
	var data = intent.getDataString()
	return str(data) if data != null else ""


## The opened link, then forgotten: call it at start and on every resume, and each opening is
## acted on once, while tapping the same link again opens it again.
static func new_link() -> String:
	var link := opened_link()
	if link != "":
		var activity := _activity()
		var blank = JavaClassWrapper.wrap("android.content.Intent").parseUri("intent:#Intent;end", 0)
		if blank != null:
			activity.setIntent(blank)
	return link


## Opens the share sheet with `text`. False off Android or when it could not.
static func share_text(text: String, title: String) -> bool:
	var activity := _activity()
	if activity == null:
		return false
	var intents := JavaClassWrapper.wrap("android.content.Intent")
	var send = intents.parseUri("intent:#Intent;action=android.intent.action.SEND;type=text/plain;end", 0)
	if send == null:
		return false
	send.putExtra("android.intent.extra.TEXT", text)
	activity.startActivity(intents.createChooser(send, title))
	return true

