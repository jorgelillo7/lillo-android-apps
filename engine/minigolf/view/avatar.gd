## A player's face, drawn: caricature types of a Spanish summer (the grandma with her bun, the
## lifeguard, the waiter, the cyclist…), each a skin, a hair and one thing to tell it apart.
class_name MinigolfAvatar
extends Control

## [skin, hair or hat colour, what it wears]
const KINDS := [
	["#F2C9A0", "#E8E8EE", "bun"], ["#E0A97E", "#FF6F59", "visor"], ["#C98E66", "#2B2540", "moustache"],
	["#F5D3B5", "#FFD23F", "cap"], ["#8D5A3C", "#2B2540", "curls"], ["#F2C9A0", "#22B8A7", "sunglasses"],
	["#E0A97E", "#8B6FE8", "beret"], ["#B57A55", "#FFFFFF", "chef"], ["#F5D3B5", "#C9483A", "pigtails"],
	["#C98E66", "#5BC0FF", "headband"], ["#F2C9A0", "#7A4E3A", "beard"], ["#8D5A3C", "#FF8A3D", "sunhat"],
]

var kind := 0
var ink := Color("#2B2540")


func _init(index: int, side := 64.0) -> void:
	kind = clampi(index, 0, KINDS.size() - 1)
	custom_minimum_size = Vector2(side, side)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var k := minf(size.x, size.y) / 100.0
	var c := size / 2.0
	var skin := Color(KINDS[kind][0])
	var hair := Color(KINDS[kind][1])
	var thing: String = KINDS[kind][2]
	draw_circle(c, 48 * k, ink)
	draw_circle(c, 44 * k, Color("#FFF8EC"))
	match thing:
		"bun":
			draw_circle(c + Vector2(0, -36) * k, 13 * k, ink)
			draw_circle(c + Vector2(0, -36) * k, 10 * k, hair)
		"pigtails":
			for s in [-1, 1]:
				draw_circle(c + Vector2(30 * s, -8) * k, 11 * k, ink)
				draw_circle(c + Vector2(30 * s, -8) * k, 8 * k, hair)
		"curls":
			for i in 7:
				var a := PI + PI * i / 6.0
				draw_circle(c + Vector2(cos(a) * 25, sin(a) * 22 - 8) * k, 10 * k, hair)
	draw_circle(c + Vector2(0, 4) * k, 30 * k, ink)
	draw_circle(c + Vector2(0, 4) * k, 27 * k, skin)
	var top := c + Vector2(0, -8) * k
	match thing:
		"bun", "pigtails", "headband", "beard", "moustache":
			draw_arc(top + Vector2(0, 4) * k, 26 * k, PI + 0.3, TAU - 0.3, 16, hair, 10 * k)
		"cap", "visor":
			draw_arc(top + Vector2(0, 2) * k, 25 * k, PI, TAU, 16, hair, 14 * k)
			draw_rect(Rect2(top + Vector2(-2, -4) * k, Vector2(34, 7) * k), hair)
		"beret":
			draw_circle(top + Vector2(0, -12) * k, 20 * k, hair)
			draw_rect(Rect2(top + Vector2(-26, -10) * k, Vector2(52, 8) * k), hair)
		"chef":
			draw_rect(Rect2(top + Vector2(-20, -30) * k, Vector2(40, 26) * k), hair)
			draw_circle(top + Vector2(-12, -30) * k, 12 * k, hair)
			draw_circle(top + Vector2(12, -30) * k, 12 * k, hair)
		"sunhat":
			draw_rect(Rect2(top + Vector2(-38, -6) * k, Vector2(76, 8) * k), hair)
			draw_circle(top + Vector2(0, -10) * k, 18 * k, hair)
	if thing == "headband":
		draw_line(top + Vector2(-26, -6) * k, top + Vector2(26, -6) * k, hair, 6 * k)
	var eyes := c + Vector2(0, 2) * k
	if thing == "sunglasses":
		draw_rect(Rect2(eyes + Vector2(-20, -6) * k, Vector2(17, 11) * k), ink)
		draw_rect(Rect2(eyes + Vector2(3, -6) * k, Vector2(17, 11) * k), ink)
		draw_line(eyes + Vector2(-4, -2) * k, eyes + Vector2(4, -2) * k, ink, 3 * k)
	else:
		draw_circle(eyes + Vector2(-10, 0) * k, 4.5 * k, ink)
		draw_circle(eyes + Vector2(10, 0) * k, 4.5 * k, ink)
		draw_circle(eyes + Vector2(-9, -1.5) * k, 1.5 * k, Color.WHITE)
		draw_circle(eyes + Vector2(11, -1.5) * k, 1.5 * k, Color.WHITE)
	draw_circle(eyes + Vector2(-17, 9) * k, 5 * k, Color(1.0, 0.45, 0.45, 0.35))
	draw_circle(eyes + Vector2(17, 9) * k, 5 * k, Color(1.0, 0.45, 0.45, 0.35))
	draw_arc(eyes + Vector2(0, 8) * k, 9 * k, 0.3, PI - 0.3, 10, ink, 3 * k)
	if thing == "moustache":
		draw_line(eyes + Vector2(-11, 10) * k, eyes + Vector2(11, 10) * k, ink, 5 * k)
	elif thing == "beard":
		draw_arc(eyes + Vector2(0, 8) * k, 21 * k, 0.2, PI - 0.2, 14, hair, 9 * k)
