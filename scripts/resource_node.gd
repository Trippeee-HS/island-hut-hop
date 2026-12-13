# Źródło surowca: drzewo, krzak albo skała.
# Każde uderzenie daje 1 sztukę surowca. Wyczerpane źródło zostawia pieniek
# i odrasta, a pasek nad nim pokazuje postęp odrastania.
extends Node3D

const Vox = preload("res://scripts/voxel.gd")
const BAR_W := 1.1
const COLOR_HP := Color(1.0, 0.72, 0.2)
const COLOR_REGROW := Color(0.35, 0.9, 0.4)

var item := "drewno"
var max_hp := 4
var hp := 4
var respawn_time := 25.0
var radius := 0.8
var bar_height := 1.6
var yield_amount := 1        # ile surowca daje jedno uderzenie (wielki dąb: 4)
var hits_per_unit := 1      # ile uderzeń na jedną sztukę (granit: 2)
var _sub := 0
var locked := false        # złoże czeka na kopalnię (niewidoczne, nie da się zbierać)
var slow := 1.0              # mnożnik czasu uderzenia (wielki dąb: wolniej)
var canopy := Vector2(3.5, 1.35)   # korona drzewa: wysokość środka i promień (do sprawdzania zasłaniania)

var _visual: Node3D
var _stump: MeshInstance3D
var _bar: Node3D
var _bar_fill: MeshInstance3D
var _timer := 0.0
var _tween: Tween


func setup(p_item: String, p_hp: int, visual: Node3D, p_radius: float, stump_color: Color, p_bar_height: float) -> void:
	item = p_item
	max_hp = p_hp
	hp = p_hp
	radius = p_radius
	bar_height = p_bar_height
	_visual = visual
	add_child(_visual)
	_stump = Vox.cube(stump_color, Vector3(0, 0.12, 0), Vector3(0.55, 0.24, 0.55))
	_stump.visible = false
	add_child(_stump)


# Pasek zawsze zwrócony do kamery (kamera się nie obraca, wystarczy raz).
func init_bar(camera_basis: Basis) -> void:
	_bar = Node3D.new()
	_bar.top_level = true
	add_child(_bar)
	_bar.global_transform = Transform3D(camera_basis, global_position + Vector3(0, bar_height, 0))
	var bg := Vox.cube(Color.BLACK, Vector3.ZERO, Vector3(BAR_W + 0.1, 0.22, 0.01))
	bg.material_override = Vox.flat_mat(Color(0, 0, 0, 0.6), 10)
	_bar.add_child(bg)
	_bar_fill = Vox.cube(Color.WHITE, Vector3.ZERO, Vector3(BAR_W, 0.13, 0.01))
	_bar.add_child(_bar_fill)
	_bar.visible = false


func is_available() -> bool:
	return hp > 0 and not locked


# Złoże zakryte do czasu zbudowania kopalni.
func set_locked(v: bool) -> void:
	locked = v
	visible = not v


func hit() -> String:
	if hp <= 0:
		return ""
	# twardy surowiec (granit): kilka uderzeń na jedną sztukę
	_sub += 1
	if _sub < hits_per_unit:
		_restart_tween()
		_visual.scale = Vector3(1.06, 0.95, 1.06)
		_visual.rotation.z = randf_range(-0.06, 0.06)
		_tween.tween_property(_visual, "scale", Vector3.ONE, 0.15)
		_tween.parallel().tween_property(_visual, "rotation", Vector3.ZERO, 0.2)
		return ""
	_sub = 0
	hp -= 1
	_restart_tween()
	if hp > 0:
		# potrząśnięcie przy uderzeniu
		_visual.scale = Vector3(1.14, 0.88, 1.14)
		_visual.rotation.z = randf_range(-0.14, 0.14)
		_visual.rotation.x = randf_range(-0.08, 0.08)
		_tween.set_parallel(true)
		_tween.tween_property(_visual, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.tween_property(_visual, "rotation", Vector3.ZERO, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		_set_bar(float(hp) / max_hp, COLOR_HP)
	else:
		_tween.tween_property(_visual, "scale", Vector3(0.01, 0.01, 0.01), 0.25)
		_tween.tween_callback(func(): _visual.visible = false)
		_stump.visible = true
		_timer = respawn_time
		_set_bar(0.0, COLOR_REGROW)
	return item


func _process(delta: float) -> void:
	if hp > 0:
		return
	_timer -= delta
	_set_bar(1.0 - _timer / respawn_time, COLOR_REGROW)
	if _timer <= 0.0:
		hp = max_hp
		_stump.visible = false
		if _bar:
			_bar.visible = false
		_restart_tween()
		_visual.visible = true
		_visual.scale = Vector3(0.01, 0.01, 0.01)
		_tween.tween_property(_visual, "scale", Vector3.ONE, 0.45) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_bar(p: float, color: Color) -> void:
	if _bar == null:
		return
	p = clampf(p, 0.0, 1.0)
	_bar.visible = true
	_bar_fill.scale.x = maxf(p, 0.001)
	_bar_fill.position.x = -BAR_W * (1.0 - p) * 0.5
	_bar_fill.material_override = Vox.flat_mat(color, 11)


func _restart_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
