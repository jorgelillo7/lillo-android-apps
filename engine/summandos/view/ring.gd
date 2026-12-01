## A countdown ring: a dark disc with an arc in `colour` showing the `share` (0 to 1) of the time left.
class_name SummandosRing
extends Control

var share := 1.0
var colour: Color
var back: Color


func _init(arc: Color, disc: Color) -> void:
	colour = arc
	back = disc
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var centre := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	draw_circle(centre, radius, Color(back, 0.75))
	draw_arc(centre, radius - 8.0, 0.0, TAU, 48, Color(colour, 0.25), 8.0, true)
	if share > 0.0:
		draw_arc(centre, radius - 8.0, -PI * 0.5, -PI * 0.5 + TAU * share, 48, colour, 8.0, true)
