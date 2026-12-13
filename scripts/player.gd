# Postać gracza zbudowana z klocków. Przód postaci to oś +Z.
extends Node3D

const Vox = preload("res://scripts/voxel.gd")
# Kolory główki narzędzia: kamień, miedź, żelazo, stal, kryształ
const TOOL_COLORS := [Color(0.62, 0.62, 0.64), Color(0.80, 0.50, 0.28), Color(0.78, 0.78, 0.82), Color(0.55, 0.65, 0.85), Color(0.45, 0.95, 1.0)]

var working := false
var swimming := false
var _model: Node3D
var _arm: Node3D
var _arm_l: Node3D
var _tool_head: MeshInstance3D
var _backpack: MeshInstance3D
var _legs := []
var _t := 0.0


func _ready() -> void:
	_model = Node3D.new()
	add_child(_model)
	var skin := Color(1.0, 0.82, 0.65)
	var shirt := Color(0.86, 0.32, 0.26)
	var pants := Color(0.25, 0.35, 0.62)
	var hair := Color(0.35, 0.22, 0.12)

	for sx in [-0.14, 0.14]:
		var leg := Node3D.new()
		leg.position = Vector3(sx, 0.55, 0)
		leg.add_child(Vox.cube(pants, Vector3(0, -0.27, 0), Vector3(0.24, 0.55, 0.26)))
		_model.add_child(leg)
		_legs.append(leg)

	_model.add_child(Vox.cube(shirt, Vector3(0, 0.86, 0), Vector3(0.56, 0.6, 0.34)))
	_model.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
	_model.add_child(Vox.cube(hair, Vector3(0, 1.69, -0.02), Vector3(0.52, 0.12, 0.52)))
	for ex in [-0.1, 0.1]:
		_model.add_child(Vox.cube(Color(0.1, 0.1, 0.1), Vector3(ex, 1.46, 0.245), Vector3(0.08, 0.1, 0.02)))

	_arm_l = Node3D.new()
	_arm_l.position = Vector3(-0.37, 1.1, 0)
	_arm_l.add_child(Vox.cube(shirt, Vector3(0, -0.23, 0), Vector3(0.18, 0.5, 0.22)))
	_model.add_child(_arm_l)

	# Prawa ręka z narzędziem (obraca się przy pracy)
	_arm = Node3D.new()
	_arm.position = Vector3(0.37, 1.1, 0)
	_arm.add_child(Vox.cube(shirt, Vector3(0, -0.23, 0), Vector3(0.18, 0.5, 0.22)))
	_arm.add_child(Vox.cube(Color(0.5, 0.33, 0.18), Vector3(0, -0.45, 0.25), Vector3(0.08, 0.08, 0.5)))
	_tool_head = Vox.cube(TOOL_COLORS[0], Vector3(0, -0.38, 0.48), Vector3(0.1, 0.24, 0.1))
	_arm.add_child(_tool_head)
	_model.add_child(_arm)

	_backpack = Vox.cube(Color(0.55, 0.40, 0.22), Vector3.ZERO)
	_model.add_child(_backpack)
	set_bag_level(0)
	_apply_xray(self)


# Każdy klocek postaci dostaje nakładkę-sylwetkę widoczną przez przeszkody.
func _apply_xray(node: Node) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			child.material_overlay = Vox.xray_mat()
		_apply_xray(child)


func set_bag_level(level: int) -> void:
	var size := Vector3(0.40 + 0.05 * level, 0.42 + 0.07 * level, 0.16 + 0.05 * level)
	_backpack.mesh = Vox.box_mesh(size)
	_backpack.position = Vector3(0, 0.95 + 0.02 * level, -0.17 - size.z / 2.0)


func set_tool_level(level: int) -> void:
	_tool_head.material_override = Vox.mat(TOOL_COLORS[clampi(level, 0, TOOL_COLORS.size() - 1)])


# Krótkie podskoczenie (np. po ulepszeniu).
func bounce() -> void:
	var tw := create_tween()
	tw.tween_property(_model, "scale", Vector3(1.15, 0.85, 1.15), 0.08)
	tw.tween_property(_model, "scale", Vector3(0.9, 1.15, 0.9), 0.1)
	tw.tween_property(_model, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK)


# Plecak "łapie" surowiec.
func bag_bump() -> void:
	var tw := create_tween()
	_backpack.scale = Vector3(1.25, 1.25, 1.25)
	tw.tween_property(_backpack, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func face_dir(dir: Vector3, weight := 0.25) -> void:
	if dir.length() < 0.01:
		return
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), weight)


func face_point(p: Vector3) -> void:
	face_dir(p - global_position, 0.35)


func animate(delta: float, moving: bool) -> void:
	_t += delta
	if swimming:
		# Pływanie: obie ręce zagarniają wodę, postać lekko się kołysze
		var s := _t * (7.0 if moving else 3.0)
		_arm.rotation.x = -1.2 + sin(s) * 1.0
		_arm_l.rotation.x = -1.2 + sin(s + PI) * 1.0
		_legs[0].rotation.x = sin(s * 2.0) * 0.4
		_legs[1].rotation.x = -sin(s * 2.0) * 0.4
		_model.position.y = sin(_t * 2.5) * 0.05
		return
	var swing := sin(_t * 12.0) * 0.6 if moving else 0.0
	_legs[0].rotation.x = swing
	_legs[1].rotation.x = -swing
	_arm_l.rotation.x = lerpf(_arm_l.rotation.x, swing * 0.6, 0.3)
	if working:
		_arm.rotation.x = -absf(sin(_t * 9.0)) * 1.8
	else:
		_arm.rotation.x = lerpf(_arm.rotation.x, -swing * 0.6, 0.3)
	_model.position.y = absf(sin(_t * 12.0)) * 0.06 if moving else 0.0
