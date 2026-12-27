## The card with the name of the place just entered: it slides in at the top, stays a moment and
## goes. It takes no touch, waits until nothing else is up, goes at once when something comes up,
## and never lies over the player.
class_name LillomonPlaceBanner
extends Control

const NAME_SIZE := 44
const NAME_LEAST := 28
const TOWN_SIZE := 26
const COUNT_SIZE := 22
## The widest a card is, its inner margins, and the coloured band down its left side.
const WIDEST := 760.0
const PADDING := Vector2(28, 14)
const BAND := 12.0
## A strip of the screen thinner than this holds no card.
const THINNEST := 230.0
const GAP := 12.0
const SLIDE_SECONDS := 0.28
const STAY_SECONDS := 2.5

## True while a fight, a talk, a sheet or a change of place has the screen.
var blocked := func() -> bool: return false
## The screen clear of cutouts, the player on it, and what else must be left clear.
var free_screen := func() -> Rect2: return Rect2(Vector2.ZERO, size)
var player := func() -> Rect2: return Rect2()
var kept_clear := func() -> Array: return []

var _card := Panel.new()
var _name := LillomonWidgets.text("", NAME_SIZE, LillomonPalette.INK, true)
var _town := LillomonWidgets.text("", TOWN_SIZE, LillomonPalette.ACCENT, true)
var _count := LillomonWidgets.text("", COUNT_SIZE, LillomonPalette.MUTED, true)
var _waits := false
var _time := 0.0
var _seat := Rect2()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_theme_stylebox_override("panel", LillomonWidgets.page(0))
	add_child(_card)
	var band := ColorRect.new()
	band.color = LillomonPalette.ACCENT
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	band.offset_left = 4.0
	band.offset_right = 4.0 + BAND
	band.offset_top = 4.0
	band.offset_bottom = -4.0
	_card.add_child(band)
	for label: Label in [_name, _town, _count]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_card.add_child(label)
	get_viewport().size_changed.connect(_seat_again, CONNECT_DEFERRED)


## Shows `place` as soon as nothing else is up, with `town` and `count` under it, either of them "".
func say(place: String, town := "", count := "") -> void:
	drop()
	_name.text = place
	_town.text = town
	_count.text = count
	_waits = true


## Takes the card away at once, or forgets the one that waits.
func drop() -> void:
	_waits = false
	visible = false


## The lines of the card, shown or waiting.
func lines() -> Array:
	return [_name, _town, _count].map(func(l: Label) -> String: return l.text).filter(func(t: String) -> bool: return t != "")


func waiting() -> bool:
	return _waits


## The card where it stands once it is in.
func seat() -> Rect2:
	return _seat


func _process(delta: float) -> void:
	if _waits and not blocked.call():
		_seat = seat_in(free_screen.call(), player.call(), kept_clear.call(), _measure)
		if not _seat.has_area():
			return
		_waits = false
		_time = 0.0
		visible = true
		_lay()
	elif not visible:
		return
	elif blocked.call():
		drop()
		return
	else:
		_time += delta
		# The small map takes its size a frame after its place is entered.
		if kept_clear.call().any(func(thing: Rect2) -> bool: return thing.intersects(_seat)):
			_seat_again()
	if _seat.intersects(player.call()):
		drop()
		return
	var leaving := _time - SLIDE_SECONDS - STAY_SECONDS
	if leaving >= SLIDE_SECONDS:
		drop()
		return
	var shown := ease(clampf(_time / SLIDE_SECONDS, 0.0, 1.0), 0.3) if leaving < 0.0 else 1.0 - ease(leaving / SLIDE_SECONDS, 3.0)
	# From under the player it only fades: sliding in would cross them.
	var above: bool = _seat.end.y <= (player.call() as Rect2).position.y or _seat.position.y < size.y / 4.0
	_card.position = _seat.position - Vector2(0, (1.0 - shown) * (_seat.end.y + 12.0) if above else 0.0)
	_card.modulate.a = shown


func _seat_again() -> void:
	if visible:
		_seat = seat_in(free_screen.call(), player.call(), kept_clear.call(), _measure)
		if _seat.has_area():
			_lay()
		else:
			drop()


## Where a card goes on `screen` (what the cutouts leave) without touching `player` nor any of
## `clear`, with `measure` its size for the most width given: at the top in the middle, at the top
## of what is left on either side of what is in the way, or under the player. No area when nowhere.
static func seat_in(screen: Rect2, player: Rect2, clear: Array, measure: Callable) -> Rect2:
	var avoid := clear.duplicate()
	avoid.append(player)
	var strips := [[screen.position.x, screen.end.x, screen.position.y]]
	for thing: Rect2 in avoid:
		if thing.has_area():
			strips.append([screen.position.x, thing.position.x - GAP, screen.position.y])
			strips.append([thing.end.x + GAP, screen.end.x, screen.position.y])
			strips.append([screen.position.x, screen.end.x, thing.end.y + GAP])
	for strip: Array in strips:
		var wide := minf(strip[1] - strip[0], WIDEST)
		if wide < THINNEST:
			continue
		var card: Vector2 = measure.call(wide)
		var at := Rect2(Vector2(roundf((strip[0] + strip[1] - card.x) / 2.0), strip[2]), card)
		if card.x <= wide and screen.encloses(at) and not avoid.any(func(thing: Rect2) -> bool: return thing.has_area() and at.intersects(thing)):
			return at
	return Rect2()


## The card's size when it may be `wide` across. The name's letters shrink until its longest word fits.
func _measure(wide: float) -> Vector2:
	var inner := wide - PADDING.x * 2.0 - BAND
	var letters := NAME_SIZE
	while letters > NAME_LEAST:
		_name.add_theme_font_size_override("font_size", letters)
		if Array(_name.text.split(" ")).all(func(word: String) -> bool: return _name.get_theme_font("font").get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x <= inner):
			break
		letters -= 4
	_name.add_theme_font_size_override("font_size", letters)
	var card := Vector2.ZERO
	for label: Label in [_name, _town, _count]:
		if label.text != "":
			var said := LillomonWidgets.written(label, inner)
			card = Vector2(maxf(card.x, said.x + 4.0), card.y + said.y)
	return (card + PADDING * 2.0 + Vector2(BAND, 0)).ceil()


func _lay() -> void:
	_card.size = _seat.size
	var inner := _seat.size.x - PADDING.x * 2.0 - BAND
	var y := PADDING.y
	for label: Label in [_name, _town, _count]:
		label.visible = label.text != ""
		if label.visible:
			var high := LillomonWidgets.written(label, inner).y
			label.position = Vector2(PADDING.x + BAND, y)
			label.size = Vector2(inner, high)
			y += high
