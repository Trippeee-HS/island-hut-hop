# Pływający joystick: pojawia się tam, gdzie dotkniesz dolnej części ekranu.
# Na komputerze działa też myszką (emulacja dotyku) i klawiszami WASD / strzałkami.
extends Control

const RADIUS := 110.0

var vector := Vector2.ZERO
var enabled := true
var blockers := []   # przyciski/panele, na których dotyk nie uruchamia joysticka
var _touch := -1
var _fingers := {}       # wszystkie palce na ekranie (do gestu szczypania)
var _pinch_dist := 0.0
var _zoom_delta := 1.0   # mnożnik przybliżenia zebrany od ostatniego odczytu
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if not enabled:
		if _touch != -1:
			_touch = -1
			vector = Vector2.ZERO
			queue_redraw()
		_fingers.clear()
		_pinch_dist = 0.0
		return
	# kółko myszy / gest na gładziku (komputer)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_delta *= 0.9
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_delta *= 1.1
	if event is InputEventMagnifyGesture:
		_zoom_delta /= maxf(event.factor, 0.01)
	# szczypanie dwoma palcami
	if event is InputEventScreenTouch:
		if event.pressed and not _blocked(event.position):
			_fingers[event.index] = event.position
		elif not event.pressed:
			_fingers.erase(event.index)
		if _fingers.size() >= 2:
			if _touch != -1:      # drugi palec: zatrzymaj joystick, zaczyna się szczypanie
				_touch = -1
				vector = Vector2.ZERO
				queue_redraw()
			_pinch_dist = _finger_spread()
			return
		_pinch_dist = 0.0
	elif event is InputEventScreenDrag and _fingers.has(event.index):
		_fingers[event.index] = event.position
		if _fingers.size() >= 2 and _pinch_dist > 0.0:
			var nd := _finger_spread()
			if nd > 1.0:
				_zoom_delta *= _pinch_dist / nd
				_pinch_dist = nd
			return
	if event is InputEventScreenTouch:
		var rect := get_viewport_rect()
		if event.pressed and _touch == -1 and _fingers.size() == 1 and event.position.y > rect.size.y * 0.3 and not _blocked(event.position):
			_touch = event.index
			_origin = event.position
			_knob = _origin
			queue_redraw()
		elif not event.pressed and event.index == _touch:
			_touch = -1
			vector = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == _touch:
		var d: Vector2 = event.position - _origin
		if d.length() > RADIUS:
			d = d.normalized() * RADIUS
		_knob = _origin + d
		vector = d / RADIUS
		queue_redraw()


func _finger_spread() -> float:
	var pts := _fingers.values()
	return (pts[0] as Vector2).distance_to(pts[1])


# Zwraca zebrany mnożnik przybliżenia i zeruje go.
func take_zoom() -> float:
	var z := _zoom_delta
	_zoom_delta = 1.0
	return z


func _blocked(pos: Vector2) -> bool:
	for c in blockers:
		if c.is_visible_in_tree() and c.get_global_rect().has_point(pos):
			return true
	return false


func get_direction() -> Vector2:
	if not enabled:
		return Vector2.ZERO
	var keys := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_key_pressed(KEY_A): keys.x -= 1
	if Input.is_key_pressed(KEY_D): keys.x += 1
	if Input.is_key_pressed(KEY_W): keys.y -= 1
	if Input.is_key_pressed(KEY_S): keys.y += 1
	if keys.length() > 0.1:
		return keys.limit_length(1.0)
	return vector


func _draw() -> void:
	if _touch == -1:
		return
	draw_circle(_origin, RADIUS, Color(1, 1, 1, 0.15))
	draw_arc(_origin, RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 4.0)
	draw_circle(_knob, 46.0, Color(1, 1, 1, 0.65))
