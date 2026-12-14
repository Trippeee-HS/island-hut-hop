# Pomocnik AI: mały robot, który sam zbiera surowce i znosi je do skrzynki.
# Odblokowuje się w ulepszeniach (od wyspy 2). Kolejne poziomy przyspieszają zbieranie.
extends Node3D

const Vox = preload("res://scripts/voxel.gd")
const SPEED := 1.6           # od 0.11 wolniej
const CARRY_MAX := 3        # od Młynarza (wyspa 5): 6

var main: Node
var state := "idle"          # idle, to_res, gather, to_chest, wait
var target: Node3D = null
var carry := {}              # surowiec -> ilość niesiona do skrzynki
var _cd := 0.0
var _t := 0.0
var _wait := 0.0
var _detour := 0.0          # czas obchodzenia przeszkody
var _detour_dir := Vector2.ZERO
var _stuck_t := 0.0
var _best_dist := INF
var _last_goal := Vector2.INF
var _path := []              # punkty drogi z main.find_path
var _repath := 0.0
var _body: Node3D
var _arm: Node3D
var _carry_cube: MeshInstance3D


func _ready() -> void:
	Vox.textured = false
	_body = Node3D.new()
	add_child(_body)
	var shell := Color(0.78, 0.84, 0.90)
	var dark := Color(0.25, 0.28, 0.33)
	var glow := Color(0.35, 0.95, 1.0)
	_body.add_child(Vox.cube(dark, Vector3(-0.16, 0.12, 0), Vector3(0.18, 0.24, 0.42)))     # gąsienice
	_body.add_child(Vox.cube(dark, Vector3(0.16, 0.12, 0), Vector3(0.18, 0.24, 0.42)))
	_body.add_child(Vox.cube(shell, Vector3(0, 0.52, 0), Vector3(0.56, 0.52, 0.44)))        # tułów
	_body.add_child(Vox.cube(Color(0.95, 0.65, 0.2), Vector3(0, 0.55, 0.23), Vector3(0.2, 0.2, 0.02)))   # panel
	_body.add_child(Vox.cube(shell, Vector3(0, 1.02, 0), Vector3(0.46, 0.38, 0.40)))        # głowa
	_body.add_child(Vox.cube(Color(0.08, 0.1, 0.14), Vector3(0, 1.03, 0.205), Vector3(0.36, 0.16, 0.02)))  # wizjer
	for ex in [-0.09, 0.09]:
		var eye := Vox.cube(glow, Vector3(ex, 1.03, 0.215), Vector3(0.07, 0.07, 0.02))
		eye.material_override = Vox.flat_mat(glow)
		_body.add_child(eye)
	_body.add_child(Vox.cube(dark, Vector3(0, 1.3, 0), Vector3(0.04, 0.2, 0.04)))           # antena
	_body.add_child(Vox.cube(Color(1.0, 0.3, 0.3), Vector3(0, 1.43, 0), Vector3(0.09, 0.09, 0.09)))
	_arm = Node3D.new()
	_arm.position = Vector3(0.33, 0.7, 0)
	_arm.add_child(Vox.cube(shell, Vector3(0, -0.15, 0.05), Vector3(0.1, 0.32, 0.1)))
	_arm.add_child(Vox.cube(dark, Vector3(0, -0.33, 0.12), Vector3(0.12, 0.08, 0.16)))
	_body.add_child(_arm)
	_carry_cube = Vox.cube(Color.WHITE, Vector3(0, 1.65, 0), Vector3(0.28, 0.28, 0.28))
	_carry_cube.visible = false
	_body.add_child(_carry_cube)
	var tag := Label3D.new()
	tag.text = "Pomocnik"
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 34
	tag.pixel_size = 0.013
	tag.outline_size = 18
	tag.outline_modulate = Color(0.04, 0.06, 0.10, 0.95)
	tag.position = Vector3(0, 1.95, 0)
	add_child(tag)
	Vox.textured = true


func carry_max() -> int:
	return CARRY_MAX * 2 if int(main.stats.get("miller", 0)) > 0 else CARRY_MAX


func _carried() -> int:
	var n := 0
	for k in carry:
		n += int(carry[k])
	return n


func _process(delta: float) -> void:
	if main == null or main.in_title or main._traveling:
		return
	_t += delta
	_body.position.y = absf(sin(_t * 6.0)) * 0.04 if state in ["to_res", "to_chest"] else 0.0
	_arm.rotation.x = lerpf(_arm.rotation.x, 0.0, 0.2)
	match state:
		"idle":
			if main.chest_free_space() <= 0:
				state = "wait"
				_wait = 3.0
				return
			target = main.helper_pick_resource(global_position)
			if target:
				state = "to_res"
			else:
				state = "wait"
				_wait = 2.0
		"wait":
			_wait -= delta
			if _wait <= 0.0:
				state = "to_chest" if _carried() > 0 else "idle"
		"to_res":
			if not is_instance_valid(target) or not target.is_available():
				state = "to_chest" if _carried() > 0 else "idle"
				return
			if _walk_to(target.position, target.radius + 0.75, delta):
				state = "gather"
				_cd = main.stat("pomocnik") * target.slow
		"gather":
			if not is_instance_valid(target) or not target.is_available():
				state = "to_chest" if _carried() > 0 else "idle"
				return
			_face(target.position)
			var interval: float = main.stat("pomocnik") * target.slow
			_cd -= delta
			var p := clampf(1.0 - _cd / interval, 0.0, 1.0)
			_arm.rotation.x = -1.6 * smoothstep(0.2, 0.9, p) if p < 0.9 else lerpf(-1.6, 0.2, (p - 0.9) / 0.1)
			if _cd <= 0.0:
				_cd = interval
				var got: String = target.hit()
				if got != "":
					var amount: int = mini(target.yield_amount, carry_max() - _carried())
					carry[got] = int(carry.get(got, 0)) + maxi(amount, 1)
					main.helper_hit_fx(target, got, global_position)
					_update_carry_cube(got)
				if _carried() >= carry_max() or not target.is_available():
					state = "to_chest"
		"to_chest":
			if _walk_to(main.chest_pos, 1.2, delta):
				main.chest_add(carry)
				carry = {}
				_carry_cube.visible = false
				state = "wait"          # krótki odpoczynek przy skrzynce
				_wait = 1.5


func _update_carry_cube(item: String) -> void:
	_carry_cube.visible = true
	_carry_cube.material_override = Vox.mat(main.ITEM_COLORS[item])
	_carry_cube.scale = Vector3.ONE * (0.8 + 0.15 * _carried())


func _face(p: Vector3) -> void:
	var d := p - global_position
	if Vector2(d.x, d.z).length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 0.2)


# Idzie do celu drogą wyznaczoną po siatce wyspy (omija wodę, budowle, drzewa, przechodzi mostkiem).
# Zwraca true po dotarciu.
func _walk_to(goal: Vector3, stop: float, delta: float) -> bool:
	var pos := Vector2(position.x, position.z)
	var g2 := Vector2(goal.x, goal.z)
	if pos.distance_to(g2) <= stop:
		_path = []
		return true
	_repath -= delta
	if g2.distance_to(_last_goal) > 0.5 or _repath <= 0.0:
		_last_goal = g2
		_repath = 3.0
		_path = main.find_path(position, goal)
		if not _path.is_empty() and _path[-1].distance_to(g2) < 0.6 and _path.size() > 1:
			_path.pop_back()   # sama komórka celu
		_best_dist = INF
		_stuck_t = 0.0
	# następny punkt drogi; komórka celu (np. drzewo) jest przeszkodą, więc idziemy tylko do jej sąsiada
	while not _path.is_empty() and pos.distance_to(_path[0]) < 0.45:
		_path.pop_front()
	var wp := g2
	if not _path.is_empty():
		wp = _path[0]
		if _path.size() == 1 and _path[0].distance_to(g2) < 0.6:
			wp = g2
	var to := wp - pos
	if to.length() < 0.01:
		return false
	var fwd := to.normalized()
	var dir := fwd
	if _detour > 0.0:
		_detour -= delta
		dir = (_detour_dir * 0.7 + fwd * 0.3).normalized()
	var np := _try_step(pos, dir, delta)
	if _detour <= 0.0 and (np - pos).dot(fwd) < SPEED * delta * 0.3:
		# przeszkoda, której nie ma na siatce (np. odrośnięte drzewo): krótko bokiem
		var side := Vector2(-fwd.y, fwd.x)
		var a1 := _try_step(pos, side, 0.4)
		var a2 := _try_step(pos, -side, 0.4)
		_detour_dir = side if a1.distance_to(pos) >= a2.distance_to(pos) else -side
		_detour = 0.5
		np = _try_step(pos, (_detour_dir * 0.7 + fwd * 0.3).normalized(), delta)
	# długo bez postępu: wyznacz drogę od nowa
	var dist := pos.distance_to(g2)
	if dist < _best_dist - 0.3:
		_best_dist = dist
		_stuck_t = 0.0
	else:
		_stuck_t += delta
		if _stuck_t > 4.0:
			_stuck_t = 0.0
			_best_dist = dist
			_repath = 0.0
	position = Vector3(np.x, 0, np.y)
	if np.distance_to(pos) > 0.001:
		_face(Vector3(np.x + (np.x - pos.x) * 10.0, 0, np.y + (np.y - pos.y) * 10.0))
	return false


func _try_step(pos: Vector2, dir: Vector2, dt: float) -> Vector2:
	var np: Vector2 = main.push_out_point(pos + dir * SPEED * dt, 0.15, target)
	if not main.is_land(Vector3(np.x, 0, np.y)):
		return pos
	return np
