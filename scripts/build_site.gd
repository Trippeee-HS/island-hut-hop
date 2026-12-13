# Plac budowy wielkiego projektu (na wyspie 1: szałas).
# Projekt ma etapy. Każdy etap kosztuje surowce, a klocki pojawiają się
# jeden po drugim w miarę dostarczania surowców.
extends Node3D

signal stage_completed(index: int)
signal project_completed
signal block_placed(pos: Vector3)
signal build_finished   # ostatni klocek całej budowli wylądował (czas na efekt ukończenia)

const Vox = preload("res://scripts/voxel.gd")

const ITEM_NAMES := {"drewno": "Drewno", "liscie": "Liście", "kamien": "Kamień"}

var project_name := "Szałas"
var stages := []          # [{name, cost: {item: n}, blocks: [{pos, color}]}]
var stage := 0            # aktualny etap
var delivered := {}       # ile dostarczono w aktualnym etapie
var half_size := 2.5      # połowa szerokości podstawy (do kolizji)

var _label: Label3D
var _nodes := []          # klocki aktualnego etapu (najpierw jako "duchy")
var _shown := 0
var _queue := []          # klocki czekające na pojawienie się (po jednym, każdy z dźwiękiem)
var _queue_cd := 0.0
var _announce := false


func _ready() -> void:
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = 56
	_label.pixel_size = 0.011
	_label.outline_size = 14
	_label.position = Vector3(0, 7.2, 0)
	_label.visible = false   # cel pokazuje karta w interfejsie
	add_child(_label)
	_define_shack()


# ---------- Definicja szałasu ----------

func _define_shack() -> void:
	var plank := Color(0.78, 0.58, 0.36)
	var plank2 := Color(0.72, 0.52, 0.31)
	var log1 := Color(0.55, 0.36, 0.20)
	var log2 := Color(0.48, 0.31, 0.17)
	var stone := Color(0.60, 0.60, 0.62)
	var leaf1 := Color(0.36, 0.62, 0.24)
	var leaf2 := Color(0.30, 0.54, 0.20)

	# Etap 1: podłoga 5x5
	var floor_blocks := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			floor_blocks.append({"pos": Vector3(x, 0.5, z), "color": plank if (x + z) % 2 == 0 else plank2})
	floor_blocks.sort_custom(func(a, b): return a.pos.x + a.pos.z < b.pos.x + b.pos.z)

	# Etap 2: ściany (kamienne narożniki, drewniane bale, wejście od przodu)
	var wall_blocks := []
	for y in [1.5, 2.5]:
		for x in range(-2, 3):
			for z in range(-2, 3):
				if abs(x) != 2 and abs(z) != 2:
					continue
				if x == 0 and z == 2:
					continue  # drzwi
				var corner: bool = abs(x) == 2 and abs(z) == 2
				var c: Color = stone if corner else (log1 if int(y) % 2 == 1 else log2)
				wall_blocks.append({"pos": Vector3(x, y, z), "color": c})
	wall_blocks.sort_custom(func(a, b):
		if a.pos.y != b.pos.y:
			return a.pos.y < b.pos.y
		return atan2(a.pos.z, a.pos.x) < atan2(b.pos.z, b.pos.x))

	# Etap 3: dach z liści, schodkowa piramida z drewnianym szczytem
	var roof_blocks := []
	var layers := [[3, 3.5], [2, 4.5], [1, 5.5]]
	for layer in layers:
		var r: int = layer[0]
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				roof_blocks.append({"pos": Vector3(x, layer[1], z), "color": leaf1 if (x * 3 + z) % 2 == 0 else leaf2})
	roof_blocks.append({"pos": Vector3(0, 6.5, 0), "color": log1})
	roof_blocks.sort_custom(func(a, b):
		if a.pos.y != b.pos.y:
			return a.pos.y < b.pos.y
		return Vector2(a.pos.x, a.pos.z).length() > Vector2(b.pos.x, b.pos.z).length())

	stages = [
		{"name": "Podłoga", "cost": {"drewno": 10}, "blocks": floor_blocks},
		{"name": "Ściany", "cost": {"drewno": 15, "kamien": 8}, "blocks": wall_blocks},
		{"name": "Dach", "cost": {"liscie": 12, "drewno": 6}, "blocks": roof_blocks},
	]


# ---------- Logika ----------

func is_complete() -> bool:
	return stage >= stages.size()


func remaining() -> Dictionary:
	var out := {}
	if is_complete():
		return out
	for item in stages[stage].cost:
		var left: int = stages[stage].cost[item] - int(delivered.get(item, 0))
		if left > 0:
			out[item] = left
	return out


# Przenosi 1 sztukę potrzebnego surowca z plecaka. Zwraca nazwę surowca albo "".
func deliver_one(inventory: Dictionary) -> String:
	if is_complete():
		return ""
	var need := remaining()
	for item in need:
		if int(inventory.get(item, 0)) > 0:
			inventory[item] -= 1
			delivered[item] = int(delivered.get(item, 0)) + 1
			_reveal(true)
			if remaining().is_empty():
				_finish_stage()
			_update_label()
			return item
	return ""


func _progress() -> float:
	var total := 0
	var done := 0
	for item in stages[stage].cost:
		total += int(stages[stage].cost[item])
		done += min(int(delivered.get(item, 0)), int(stages[stage].cost[item]))
	return float(done) / float(max(total, 1))


func _reveal(animate: bool) -> void:
	var target := int(floor(_nodes.size() * _progress()))
	while _shown < target:
		var mi: MeshInstance3D = _nodes[_shown]
		var info: Dictionary = stages[stage].blocks[_shown]
		if animate:
			_queue.append([mi, info])
		else:
			mi.material_override = Vox.mat(info.color)
		_shown += 1


# Klocki pojawiają się pojedynczo, w równym rytmie; każdy po wylądowaniu daje sygnał (dźwięk, pył).
func _process(delta: float) -> void:
	if _queue.is_empty():
		return
	_queue_cd -= delta
	if _queue_cd > 0.0:
		return
	_queue_cd = clampf(0.16 - _queue.size() * 0.012, 0.06, 0.16)
	var entry: Array = _queue.pop_front()
	if _queue.is_empty() and _announce:
		_announce = false
		var done := create_tween()
		done.tween_interval(0.4)
		done.tween_callback(func(): build_finished.emit())
	var mi: MeshInstance3D = entry[0]
	var info: Dictionary = entry[1]
	if not is_instance_valid(mi):
		return
	mi.material_override = Vox.mat(info.color)
	mi.position = info.pos + Vector3(0, 1.0, 0)
	mi.scale = Vector3(0.3, 0.3, 0.3)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(mi, "position", info.pos, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(mi, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func():
		block_placed.emit(info.pos)
		var squash := create_tween()
		mi.scale = Vector3(1.12, 0.85, 1.12)
		squash.tween_property(mi, "scale", Vector3.ONE, 0.12))


func _finish_stage() -> void:
	var finished := stage
	stage += 1
	delivered = {}
	_nodes = []
	_shown = 0
	stage_completed.emit(finished)
	if is_complete():
		_announce = true
		if _queue.is_empty():
			_announce = false
			build_finished.emit()
		project_completed.emit()
	else:
		_spawn_ghosts()


func _spawn_ghosts() -> void:
	_nodes = []
	_shown = 0
	for info in stages[stage].blocks:
		var mi := Vox.cube(Color.WHITE, info.pos)
		mi.material_override = Vox.ghost_mat()
		add_child(mi)
		_nodes.append(mi)


# Odtwarza stan z zapisu (bez animacji).
func restore(p_stage: int, p_delivered: Dictionary) -> void:
	for child in get_children():
		if child is MeshInstance3D:
			child.queue_free()
	stage = clampi(p_stage, 0, stages.size())
	delivered = p_delivered.duplicate()
	for i in range(stage):
		for info in stages[i].blocks:
			add_child(Vox.cube(info.color, info.pos))
	if not is_complete():
		_spawn_ghosts()
		_reveal(false)
	_update_label()


func _update_label() -> void:
	# Napis wisi tuż nad tym, co już stoi, żeby nie wchodził na górny pasek.
	_label.position.y = [2.6, 4.4, 7.4, 7.4][clampi(stage, 0, 3)]
	if is_complete():
		_label.text = "%s ukończony!" % project_name
		_label.modulate = Color(1.0, 0.9, 0.4)
		return
	var lines := ["%s · Etap %d/%d: %s" % [project_name, stage + 1, stages.size(), stages[stage].name]]
	var parts := []
	for item in stages[stage].cost:
		parts.append("%s %d/%d" % [ITEM_NAMES[item], int(delivered.get(item, 0)), stages[stage].cost[item]])
	lines.append("  ".join(parts))
	_label.text = "\n".join(lines)
	_label.modulate = Color.WHITE
