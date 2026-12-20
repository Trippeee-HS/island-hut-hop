# Modele z Blendera (res://models/*.glb): drzewa, skały, krzaki, łódka.
# Skrypt, który je tworzy: tools/blender_models.py (kolory i cieniowanie otoczenia są w wierzchołkach).
extends RefCounted

const Gfx = preload("res://scripts/gfx.gd")

const VARIANTS := {
	"oak": 3, "mossy_oak": 2, "birch": 2, "spruce": 3, "spruce_snow": 2, "willow": 2,
	"bent_pine": 2, "palm": 3, "rock": 4, "granite": 3, "layered": 2, "bush": 2,
}

static var _meshes := {}


static func mesh(name: String) -> Mesh:
	if not _meshes.has(name):
		var scene: PackedScene = load("res://models/%s.glb" % name)
		var root := scene.instantiate()
		var found: Mesh = null
		for n in root.find_children("*", "MeshInstance3D", true, false):
			found = (n as MeshInstance3D).mesh
			break
		root.free()
		_meshes[name] = found
	return _meshes[name]


# Gotowy węzeł modelu. kind: nazwa bez numeru wariantu (wariant losowany), tint: mnożnik koloru.
static func make(kind: String, rng: RandomNumberGenerator, tint := Color.WHITE, tree := false) -> MeshInstance3D:
	var n: int = VARIANTS.get(kind, 1)
	var name := kind if n <= 1 else "%s_%d" % [kind, rng.randi() % n]
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(name)
	mi.material_override = Gfx.model_mat(tint, tree, tree)
	mi.rotation.y = rng.randf_range(0.0, TAU)
	return mi


static func make_named(name: String, tint := Color.WHITE, tree := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(name)
	mi.material_override = Gfx.model_mat(tint, tree, tree)
	return mi
