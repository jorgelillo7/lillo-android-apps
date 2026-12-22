## Keeps a card on the screen when it needs more height than there is: a short upright screen, a
## foldable, a phone sideways.
class_name LilloFit
extends RefCounted


## Hangs `content` `top` units down `parent`, which is as tall as the screen. Content too tall to
## stand there moves up, and once it fills the height it shrinks, `margin` units clear of both
## edges. It follows a turn of the phone and a change of the content. Returns the holder that
## carries it, so `content` keeps its own scale (LilloFx.pop_in).
static func hang(parent: Control, content: Control, top: float, margin := 10.0) -> Control:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)
	holder.add_child(content)
	content.offset_top = top
	# The deferred call can outlive the card: it holds ids and looks the nodes up.
	var ids := [holder.get_instance_id(), content.get_instance_id()]
	var fit := func() -> void:
		var box := instance_from_id(ids[0]) as Control
		var card := instance_from_id(ids[1]) as Control
		if box and card:
			_fit(box, card, top, margin)
	holder.resized.connect(func() -> void: fit.call_deferred())
	content.minimum_size_changed.connect(func() -> void: fit.call_deferred())
	fit.call_deferred()
	return holder


## Keeps `card`, centred by `centre` over its whole parent, on the screen: `centre` shrinks about its
## middle when the card is taller or wider than the parent, `margin` units clear of the edges.
static func centre(centre: CenterContainer, card: Control, margin := 10.0) -> void:
	# A container never gets smaller than its content: it must outgrow the screen evenly.
	centre.grow_horizontal = Control.GROW_DIRECTION_BOTH
	centre.grow_vertical = Control.GROW_DIRECTION_BOTH
	var ids := [centre.get_instance_id(), card.get_instance_id()]
	var fit := func() -> void:
		var box := instance_from_id(ids[0]) as Control
		var content := instance_from_id(ids[1]) as Control
		if box == null or content == null or box.get_parent_control() == null:
			return
		var room := box.get_parent_control().size - Vector2.ONE * 2.0 * margin
		var need := content.get_combined_minimum_size().max(Vector2.ONE)
		box.pivot_offset = box.size * 0.5
		box.scale = Vector2.ONE * clampf(minf(room.x / need.x, room.y / need.y), 0.1, 1.0)
	centre.resized.connect(func() -> void: fit.call_deferred())
	card.minimum_size_changed.connect(func() -> void: fit.call_deferred())
	fit.call_deferred()


static func _fit(holder: Control, content: Control, top: float, margin: float) -> void:
	var need := maxf(content.get_combined_minimum_size().y, 1.0)
	var k := clampf((holder.size.y - 2.0 * margin) / need, 0.1, 1.0)
	holder.pivot_offset = Vector2(holder.size.x / 2.0, 0.0)
	holder.scale = Vector2.ONE * k
	content.offset_top = maxf(margin, minf(top, holder.size.y - margin - need * k)) / k
