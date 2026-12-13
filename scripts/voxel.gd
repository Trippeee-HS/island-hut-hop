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


static func mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.9
		if color.a < 0.999:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
		_mats[key] = m
	return _mats[key]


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


static func box_mesh(size: Vector3) -> BoxMesh:
	var key := str(size)
	if not _meshes.has(key):
		var bm := BoxMesh.new()
		bm.size = size
		_meshes[key] = bm
	return _meshes[key]


static func cube(color: Color, pos: Vector3, size := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = box_mesh(size)
	mi.material_override = mat(color)
	mi.position = pos
	return mi
