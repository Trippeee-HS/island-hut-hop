# Pomocnik do tworzenia kolorowych klocków (voxeli).
# Materiały i siatki są współdzielone, żeby gra działała szybko na telefonie.
extends RefCounted

# Sylwetka postaci widoczna przez przeszkody (budynki, drzewa).
# Rysuje się tylko tam, gdzie postać jest zasłonięta.
const XRAY_SHADER := """
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0, 0.85, 0.25, 0.65);
uniform bool gl_compat = false;
uniform float occluder_gap = 0.6;
void fragment() {
	float d = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec3 ndc = gl_compat ? vec3(SCREEN_UV, d) * 2.0 - 1.0 : vec3(SCREEN_UV * 2.0 - 1.0, d);
	vec4 v = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	v.xyz /= v.w;
	// Zarys tylko wtedy, gdy przeszkoda jest wyraźnie przed postacią (min. ~0,6 m).
	// Własne części postaci (ręka przed tułowiem, plecak) są bliżej niż to i nie zapalają zarysu.
	if (v.z < VERTEX.z + occluder_gap) {
		discard;
	}
	ALBEDO = tint.rgb;
	ALPHA = tint.a;
}
"""

static var _mats := {}
static var _flat := {}
static var _meshes := {}
static var _ghost: StandardMaterial3D
static var _xray: ShaderMaterial


const Gfx = preload("res://scripts/gfx.gd")


# Materiał klocka: wspólny shader z grafiki (miękkie cienie, wiatr, chmury, nocne światła).
# textured = false: bez tekstur (postacie, robot) – tylko gładki kolor z obwódką krawędzi.
static var textured := true


static func mat(color: Color) -> Material:
	return Gfx.voxel_mat(color, textured)


# Płaski kolor bez cieni, zawsze na wierzchu (paski postępu).
static func flat_mat(color: Color, priority := 0) -> StandardMaterial3D:
	var key := color.to_html() + str(priority)
	if not _flat.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.no_depth_test = true
		m.render_priority = priority
		_flat[key] = m
	return _flat[key]


static func ghost_mat() -> StandardMaterial3D:
	if _ghost == null:
		_ghost = StandardMaterial3D.new()
		# niebieska poświata planowanych klocków (widoczna też na śniegu); alfa pulsuje w main.gd
		_ghost.albedo_color = Color(0.35, 0.72, 1.0, 0.38)
		_ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ghost.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _ghost


static func xray_mat() -> ShaderMaterial:
	if _xray == null:
		var sh := Shader.new()
		sh.code = XRAY_SHADER
		_xray = ShaderMaterial.new()
		_xray.shader = sh
		# Renderer OpenGL (Compatibility) nie ma RenderingDevice i inaczej zapisuje głębię.
		_xray.set_shader_parameter("gl_compat", RenderingServer.get_rendering_device() == null)
	return _xray


static var _xray_flat: StandardMaterial3D


# Płaski żółty zarys rysowany przez wszystko (bez testu głębi).
static func xray_flat_mat() -> StandardMaterial3D:
	if _xray_flat == null:
		_xray_flat = StandardMaterial3D.new()
		_xray_flat.albedo_color = Color(1.0, 0.85, 0.25, 0.6)
		_xray_flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_xray_flat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_xray_flat.no_depth_test = true
		_xray_flat.render_priority = 5
	return _xray_flat


static func box_mesh(size: Vector3) -> Mesh:
	var key := str(size)
	if not _meshes.has(key):
		if size.x < 0.06 or size.y < 0.06 or size.z < 0.06:
			# bardzo cienkie detale (oczy, paski) zostają ostrymi klockami
			var bm := BoxMesh.new()
			bm.size = size
			_meshes[key] = bm
		else:
			_meshes[key] = rounded_box(size)
	return _meshes[key]


# Klocek z zaokrąglonymi (fazowanymi) krawędziami: krawędzie łapią światło, wygląd „zabawkowy”.
# ao: opcjonalna funkcja (pozycja wierzchołka, normalna) -> jasność 0..1 zapisywana w kolorze wierzchołka.
static func rounded_box(size: Vector3, ao := Callable()) -> ArrayMesh:
	var h := size * 0.5
	var r: float = clampf(minf(size.x, minf(size.y, size.z)) * 0.2, 0.012, 0.1)
	var inner := h - Vector3(r, r, r)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for axis in 3:
		for sgn in [-1.0, 1.0]:
			var ua: int = (axis + 1) % 3
			var va: int = (axis + 2) % 3
			var cu: Array = [-h[ua], -inner[ua], inner[ua], h[ua]]
			var cv: Array = [-h[va], -inner[va], inner[va], h[va]]
			var base := verts.size()
			for j in 4:
				for i in 4:
					var g := Vector3()
					g[axis] = h[axis] * sgn
					g[ua] = cu[i]
					g[va] = cv[j]
					var inn := g.clamp(-inner, inner)
					var d := g - inn
					var n := d.normalized() if d.length() > 0.00001 else Vector3()
					if n == Vector3():
						n[axis] = sgn
					var pos := inn + n * r
					verts.append(pos)
					norms.append(n)
					uvs.append(Vector2(i / 3.0, j / 3.0))
					var b: float = ao.call(pos, n) if ao.is_valid() else 1.0
					cols.append(Color(b, b, b, 1.0))
			for j in 3:
				for i in 3:
					var a0 := base + j * 4 + i
					var a1 := a0 + 1
					var a2 := a0 + 4
					var a3 := a0 + 5
					for tri in [[a0, a1, a3], [a0, a3, a2]]:
						var p0: Vector3 = verts[tri[0]]
						var p1: Vector3 = verts[tri[1]]
						var p2: Vector3 = verts[tri[2]]
						var fn := (p1 - p0).cross(p2 - p0)
						var avg: Vector3 = norms[tri[0]] + norms[tri[1]] + norms[tri[2]]
						# Godot: przednia ściana ma kolejność zgodną z ruchem wskazówek zegara
						if fn.dot(avg) > 0.0:
							idx.append_array([tri[0], tri[2], tri[1]])
						else:
							idx.append_array([tri[0], tri[1], tri[2]])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# Klocek 1x1x1 budynku z cieniowaniem od sąsiednich klocków (jak „miękkie światło” w grach klockowych).
# mask: 27 bitów zajętości sąsiedztwa 3x3x3 (bit (x+1) + (y+1)*3 + (z+1)*9).
static var _ao_meshes := {}


static func block_ao_mesh(mask: int) -> ArrayMesh:
	if not _ao_meshes.has(mask):
		var f := func(pos: Vector3, n: Vector3) -> float:
			# kierunek ściany: dominująca oś normalnej
			var an := n.abs()
			var axis := 0 if an.x >= an.y and an.x >= an.z else (1 if an.y >= an.z else 2)
			var face := Vector3i()
			face[axis] = 1 if n[axis] > 0.0 else -1
			var ua := (axis + 1) % 3
			var va := (axis + 2) % 3
			var su := 1 if pos[ua] > 0.0 else -1
			var sv := 1 if pos[va] > 0.0 else -1
			var occ := func(o: Vector3i) -> int:
				return (mask >> ((o.x + 1) + (o.y + 1) * 3 + (o.z + 1) * 9)) & 1
			var ou := Vector3i(); ou[ua] = su
			var ov := Vector3i(); ov[va] = sv
			var s1: int = occ.call(face + ou)
			var s2: int = occ.call(face + ov)
			var c: int = occ.call(face + ou + ov)
			var level: int = 0 if (s1 == 1 and s2 == 1) else 3 - (s1 + s2 + c)
			return [0.58, 0.72, 0.86, 1.0][level]
		_ao_meshes[mask] = rounded_box(Vector3.ONE, f)
	return _ao_meshes[mask]


static func cube(color: Color, pos: Vector3, size := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = box_mesh(size)
	mi.material_override = mat(color)
	mi.position = pos
	return mi
