## Keeps a container's children clear of display cutouts and system bars, on every resize.
class_name LilloSafeArea
extends RefCounted

const MINIMUM := 16
## `--shot-cutout=<units>`: the camera's room at the top of an off-screen shot, instead of what the
## Mac's own menu bar takes, which would be scaled up to a foldable's size.
const SHOT_CUTOUT := "--shot-cutout"


## Sets `root`'s margins now and whenever the window changes size or turns.
static func attach(root: MarginContainer) -> void:
	fit(root)
	var viewport := root.get_viewport()
	var refit := func() -> void: fit(root)
	viewport.size_changed.connect(refit)
	# A root that leaves the tree stops listening, so a freed one is never refitted.
	root.tree_exiting.connect(func() -> void:
		if viewport.size_changed.is_connected(refit):
			viewport.size_changed.disconnect(refit), CONNECT_ONE_SHOT)


static func fit(root: MarginContainer) -> void:
	var window := DisplayServer.window_get_size()
	var safe := DisplayServer.get_display_safe_area()
	var scale := root.get_viewport().get_visible_rect().size.x / maxf(1.0, float(window.x))
	var margins := {"margin_left": MINIMUM, "margin_top": MINIMUM, "margin_right": MINIMUM, "margin_bottom": MINIMUM}
	if LilloArgs.has(SHOT_CUTOUT):
		margins.margin_top = maxi(MINIMUM, int(LilloArgs.value(SHOT_CUTOUT)))
	elif safe.size.x > 0:
		margins = {
			"margin_left": maxi(MINIMUM, int(safe.position.x * scale)),
			"margin_top": maxi(MINIMUM, int(safe.position.y * scale)),
			"margin_right": maxi(MINIMUM, int((window.x - safe.end.x) * scale)),
			"margin_bottom": maxi(MINIMUM, int((window.y - safe.end.y) * scale)),
		}
	for key in margins:
		root.add_theme_constant_override(key, margins[key])
