# Postać gracza zbudowana z klocków. Przód postaci to oś +Z.
extends Node3D

const Vox = preload("res://scripts/voxel.gd")
const Gfx = preload("res://scripts/gfx.gd")
# Kolor metalu narzędzi wg poziomu: kamień, miedź, żelazo, stal, kryształ
const TOOL_COLORS := [Color(0.62, 0.62, 0.64), Color(0.80, 0.50, 0.28), Color(0.78, 0.78, 0.82), Color(0.55, 0.65, 0.85), Color(0.45, 0.95, 1.0)]
# Zamach dla każdego narzędzia: kąt ręki w uderzeniu i w pełnym zamachu
const SWING := {"axe": [-0.45, -2.6], "pickaxe": [-0.35, -2.8], "knife": [-0.8, -1.7], "shovel": [-0.6, -2.0]}

var working := false
var swimming := false
var work_mode := "strike"   # "strike" (uderzanie narzędziem) albo "throw" (oddawanie na budowę)
var work_phase := 0.0       # 0 = moment uderzenia, 1 = tuż przed kolejnym (ustawiane przez grę)
var tool_kind := "axe"

var _model: Node3D
var _arm: Node3D
var _arm_l: Node3D
var _tools := {}
var _metal := []
var _backpack: MeshInstance3D
var _legs := []
var _t := 0.0


func _ready() -> void:
	Vox.textured = false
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
		# buty z jaśniejszą podeszwą
		leg.add_child(Vox.cube(Color(0.36, 0.22, 0.12), Vector3(0, -0.47, 0.03), Vector3(0.26, 0.16, 0.32)))
		leg.add_child(Vox.cube(Color(0.20, 0.13, 0.08), Vector3(0, -0.54, 0.03), Vector3(0.27, 0.03, 0.33)))
		_model.add_child(leg)
		_legs.append(leg)

	_model.add_child(Vox.cube(shirt, Vector3(0, 0.86, 0), Vector3(0.56, 0.6, 0.34)))
	_model.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
	_model.add_child(Vox.cube(hair, Vector3(0, 1.69, -0.02), Vector3(0.52, 0.12, 0.52)))
	# włosy z tyłu i po bokach, grzywka
	_model.add_child(Vox.cube(hair, Vector3(0, 1.5, -0.235), Vector3(0.5, 0.36, 0.06)))
	for sx in [-0.245, 0.245]:
		_model.add_child(Vox.cube(hair, Vector3(sx, 1.56, -0.06), Vector3(0.04, 0.24, 0.36)))
	_model.add_child(Vox.cube(hair, Vector3(-0.1, 1.6, 0.235), Vector3(0.3, 0.08, 0.04)))
	# oczy: białko i źrenica, brwi, nos, usta, rumieńce
	for ex in [-0.1, 0.1]:
		_model.add_child(Vox.cube(Color(0.98, 0.98, 0.98), Vector3(ex, 1.46, 0.243), Vector3(0.11, 0.1, 0.02)))
		_model.add_child(Vox.cube(Color(0.12, 0.10, 0.10), Vector3(ex + 0.015, 1.455, 0.25), Vector3(0.06, 0.08, 0.02)))
		_model.add_child(Vox.cube(hair, Vector3(ex, 1.53, 0.245), Vector3(0.12, 0.03, 0.02)))
		_model.add_child(Vox.cube(Color(1.0, 0.62, 0.55), Vector3(ex * 1.6, 1.36, 0.243), Vector3(0.07, 0.04, 0.02)))
	_model.add_child(Vox.cube(skin.darkened(0.06), Vector3(0, 1.39, 0.255), Vector3(0.06, 0.08, 0.04)))
	_model.add_child(Vox.cube(Color(0.55, 0.25, 0.22), Vector3(0, 1.31, 0.243), Vector3(0.12, 0.03, 0.02)))
	# kołnierz, pasek z klamrą, kieszeń, szelki plecaka
	_model.add_child(Vox.cube(shirt.lightened(0.15), Vector3(0, 1.15, 0.0), Vector3(0.5, 0.05, 0.36)))
	_model.add_child(Vox.cube(Color(0.30, 0.20, 0.12), Vector3(0, 0.6, 0.0), Vector3(0.58, 0.07, 0.36)))
	_model.add_child(Vox.cube(Color(0.95, 0.80, 0.30), Vector3(0, 0.6, 0.185), Vector3(0.09, 0.07, 0.02)))
	_model.add_child(Vox.cube(shirt.darkened(0.15), Vector3(0.12, 0.98, 0.175), Vector3(0.12, 0.1, 0.02)))
	for sx in [-0.17, 0.17]:
		_model.add_child(Vox.cube(Color(0.45, 0.32, 0.18), Vector3(sx, 0.9, 0.175), Vector3(0.06, 0.5, 0.02)))

	_arm_l = Node3D.new()
	_arm_l.position = Vector3(-0.37, 1.1, 0)
	_arm_l.add_child(Vox.cube(shirt, Vector3(0, -0.2, 0), Vector3(0.18, 0.42, 0.22)))
	_arm_l.add_child(Vox.cube(skin, Vector3(0, -0.47, 0), Vector3(0.16, 0.14, 0.18)))
	_model.add_child(_arm_l)

	# Prawa ręka z narzędziem
	_arm = Node3D.new()
	_arm.position = Vector3(0.37, 1.1, 0)
	_arm.add_child(Vox.cube(shirt, Vector3(0, -0.2, 0), Vector3(0.18, 0.42, 0.22)))
	_arm.add_child(Vox.cube(skin, Vector3(0, -0.47, 0), Vector3(0.16, 0.14, 0.18)))
	_model.add_child(_arm)
	_build_tools()
	use_tool("axe")

	_backpack = Vox.cube(Color(0.55, 0.40, 0.22), Vector3.ZERO)
	_model.add_child(_backpack)
	set_bag_level(0)
	Vox.textured = true


var _xray_on := false


# Żółty zarys widoczny przez przeszkody. Gra włącza go tylko wtedy, gdy postać
# jest naprawdę zasłonięta (sprawdzanie geometrii w main.gd), więc odkryta
# postać zawsze ma swoje normalne kolory.
func set_xray(on: bool) -> void:
	if on == _xray_on:
		return
	_xray_on = on
	_set_overlay(self, Vox.xray_flat_mat() if on else null)


func _set_overlay(node: Node, m: Material) -> void:
	for child in node.get_children():
		if child is MeshInstance3D:
			child.material_overlay = m
		_set_overlay(child, m)


# Siekiera (drewno), kilof (kamień) i nóż (liście, wodorosty). Trzonek wzdłuż +Z od dłoni.
func _build_tools() -> void:
	var wood := Color(0.5, 0.33, 0.18)
	var metal := TOOL_COLORS[0]
	var axe := Node3D.new()
	axe.add_child(Vox.cube(wood, Vector3(0, 0, 0.25), Vector3(0.07, 0.07, 0.62)))
	var axe_head := Vox.cube(metal, Vector3(0, 0.09, 0.5), Vector3(0.06, 0.28, 0.2))
	axe.add_child(axe_head)
	axe.add_child(Vox.cube(metal.lightened(0.3), Vector3(0, 0.22, 0.5), Vector3(0.065, 0.04, 0.22)))
	var pick := Node3D.new()
	pick.add_child(Vox.cube(wood, Vector3(0, 0, 0.25), Vector3(0.07, 0.07, 0.62)))
	var pick_head := Vox.cube(metal, Vector3(0, 0, 0.54), Vector3(0.08, 0.5, 0.1))
	pick.add_child(pick_head)
	var tip1 := Vox.cube(metal, Vector3(0, 0.27, 0.49), Vector3(0.06, 0.1, 0.08))
	var tip2 := Vox.cube(metal, Vector3(0, -0.27, 0.49), Vector3(0.06, 0.1, 0.08))
	pick.add_child(tip1)
	pick.add_child(tip2)
	var knife := Node3D.new()
	knife.add_child(Vox.cube(Color(0.3, 0.2, 0.12), Vector3(0, 0, 0.06), Vector3(0.07, 0.07, 0.2)))
	knife.add_child(Vox.cube(Color(0.25, 0.25, 0.28), Vector3(0, 0, 0.17), Vector3(0.12, 0.1, 0.03)))
	var blade := Vox.cube(metal, Vector3(0, 0.01, 0.36), Vector3(0.03, 0.09, 0.36))
	knife.add_child(blade)
	var shovel := Node3D.new()
	shovel.add_child(Vox.cube(wood, Vector3(0, 0, 0.3), Vector3(0.07, 0.07, 0.7)))
	var spade := Vox.cube(metal, Vector3(0, 0, 0.75), Vector3(0.24, 0.04, 0.26))
	shovel.add_child(spade)
	_metal = [axe_head, pick_head, tip1, tip2, blade, spade]
	for pair in [["axe", axe], ["pickaxe", pick], ["knife", knife], ["shovel", shovel]]:
		pair[1].position = Vector3(0, -0.45, 0.02)
		pair[1].visible = false
		_arm.add_child(pair[1])
		_tools[pair[0]] = pair[1]


func use_tool(kind: String) -> void:
	if not _tools.has(kind):
		return
	tool_kind = kind
	for k in _tools:
		_tools[k].visible = k == kind




func set_bag_level(level: int) -> void:
	var size := Vector3(0.40 + 0.05 * level, 0.42 + 0.07 * level, 0.16 + 0.05 * level)
	_backpack.mesh = Vox.box_mesh(size)
	_backpack.position = Vector3(0, 0.95 + 0.02 * level, -0.17 - size.z / 2.0)


func set_tool_level(level: int) -> void:
	var m := Gfx.voxel_mat(TOOL_COLORS[clampi(level, 0, TOOL_COLORS.size() - 1)], false)
	for part in _metal:
		part.material_override = m


func bounce() -> void:
	var tw := create_tween()
	tw.tween_property(_model, "scale", Vector3(1.15, 0.85, 1.15), 0.08)
	tw.tween_property(_model, "scale", Vector3(0.9, 1.15, 0.9), 0.1)
	tw.tween_property(_model, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK)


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


# Kąt ręki zsynchronizowany z uderzeniami: w fazie 0 narzędzie trafia w cel,
# potem ręka się cofa, unosi do zamachu i szybko opada dokładnie na kolejne uderzenie.
func _strike_angle(p: float) -> float:
	var s: Array = SWING[tool_kind]
	var hit: float = s[0]
	var up: float = s[1]
	if p < 0.12:
		return lerpf(hit + 0.15, hit - 0.1, p / 0.12)          # odbicie po trafieniu
	if p < 0.8:
		var k := smoothstep(0.12, 0.8, p)
		return lerpf(hit - 0.1, up, k)                         # powolny zamach
	var d := (p - 0.8) / 0.2
	return lerpf(up, hit, d * d)                               # szybkie uderzenie


func animate(delta: float, moving: bool) -> void:
	_t += delta
	var strike := working and work_mode == "strike"
	if swimming:
		var s := _t * (7.0 if moving else 3.0)
		_arm_l.rotation.x = -1.2 + sin(s + PI) * 1.0
		_arm.rotation.x = _strike_angle(work_phase) if strike else -1.2 + sin(s) * 1.0
		_legs[0].rotation.x = sin(s * 2.0) * 0.4
		_legs[1].rotation.x = -sin(s * 2.0) * 0.4
		_model.position.y = sin(_t * 2.5) * 0.05
		_model.rotation.x = 0.0
		return
	var swing := sin(_t * 12.0) * 0.6 if moving else 0.0
	_legs[0].rotation.x = swing
	_legs[1].rotation.x = -swing
	_arm_l.rotation.x = lerpf(_arm_l.rotation.x, swing * 0.6, 0.3)
	if strike and tool_kind == "knife":
		# cięcie nożem: ręka wyciągnięta przed siebie, piłuje na boki
		_arm.rotation.x = lerpf(_arm.rotation.x, -1.25 + sin(work_phase * TAU * 2.0) * 0.15, 0.5)
		_arm.rotation.z = sin(work_phase * TAU * 2.0) * 0.55
		_model.rotation.x = lerpf(_model.rotation.x, 0.08, 0.3)
	elif strike:
		_arm.rotation.z = lerpf(_arm.rotation.z, 0.0, 0.4)
		_arm.rotation.x = _strike_angle(work_phase)
		# całe ciało lekko pochyla się przy uderzeniu
		_model.rotation.x = lerpf(_model.rotation.x, 0.12 if work_phase > 0.85 or work_phase < 0.1 else -0.04, 0.35)
	elif working:
		_arm.rotation.z = lerpf(_arm.rotation.z, 0.0, 0.4)
		_arm.rotation.x = -absf(sin(_t * 6.0)) * 1.4   # oddawanie surowców
		_model.rotation.x = lerpf(_model.rotation.x, 0.0, 0.3)
	else:
		_arm.rotation.z = lerpf(_arm.rotation.z, 0.0, 0.4)
		_arm.rotation.x = lerpf(_arm.rotation.x, -swing * 0.6, 0.3)
		_model.rotation.x = lerpf(_model.rotation.x, 0.0, 0.3)
	_model.position.y = absf(sin(_t * 12.0)) * 0.06 if moving else 0.0
