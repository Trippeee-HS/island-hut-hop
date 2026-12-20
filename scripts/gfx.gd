# Grafika: wspólny shader klocków, niebo i oświetlenie, efekt miniatury (tilt-shift),
# cykl dnia i nocy oraz pogoda. Jakość „ładna” / „szybka” wybiera się w ustawieniach.
extends RefCounted

# Shader klocków. Jeden kod dla wszystkiego, co jest z kostek:
# - miękkie przyciemnienie u podstawy obiektów i na dolnych ścianach (udaje ambient occlusion),
# - kołysanie na wietrze: liście (półprzezroczyste korony wysoko) i drobne dekoracje (trawa, trzcina),
# - cienie chmur przesuwające się po wyspie,
# - nocą jasne, ciepłe kolory (okna, żar, lampy, złoto) lekko świecą.
const VOXEL_SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx%s;
uniform vec4 albedo : source_color = vec4(1.0);
uniform bool use_vcol = false;
uniform bool vmul = false;     // modele: kolor wierzchołków × kolor materiału
uniform int mode = 0;          // 0 obiekt, 1 teren, 2 dekoracja (kołysze się cała od dołu), 3 model drzewa
uniform float glow_amt = 0.0;  // nocne świecenie (okna, żar, lampy)
// tekstury detalu: 0 trawa, 1 ziemia, 2 kamień, 3 piasek, 4 drewno, 5 liście, 6 śnieg, 7 cegła
uniform sampler2DArray detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_on = 0.0;
global uniform float edge_amt;
global uniform float g_clouds;
global uniform float g_wind;
global uniform float g_night;
varying vec3 wpos;
varying float base_h;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Który wzór pasuje do koloru klocka (zwraca warstwę i siłę).
vec2 pick_layer(vec3 q, bool ground) {
	float mx = max(q.r, max(q.g, q.b));
	float mn = min(q.r, min(q.g, q.b));
	float ch = mx - mn;
	float sat = ch / max(mx, 0.001);
	if (sat < 0.14 || ch < 0.06) {
		return mx > 0.82 ? vec2(6.0, 0.7) : vec2(2.0, 0.85);
	}
	float h;
	if (mx == q.r) h = mod((q.g - q.b) / ch, 6.0);
	else if (mx == q.g) h = (q.b - q.r) / ch + 2.0;
	else h = (q.r - q.g) / ch + 4.0;
	h *= 60.0;
	if (sat > 0.62 && mx > 0.9) return vec2(6.0, 0.25);          // jaskrawe: złoto, postać, kwiaty
	if (h >= 65.0 && h < 175.0) return ground ? vec2(0.0, 0.6) : vec2(5.0, 0.9);
	if (h >= 175.0 && h < 265.0) return mx > 0.72 ? vec2(6.0, 0.7) : vec2(2.0, 0.55);
	if (h >= 36.0 && h < 65.0 && mx > 0.72 && sat < 0.55) return vec2(3.0, 0.9);
	if (h >= 14.0 && h < 65.0) return ground ? vec2(1.0, 0.9) : vec2(4.0, 0.85);
	if ((h < 14.0 || h > 330.0) && sat > 0.35) return vec2(7.0, 0.8);
	return vec2(2.0, 0.35);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float sway = 0.0;
	if (mode == 2) {
		// trawa, trzcina: górne wierzchołki chodzą na boki
		sway = clamp(VERTEX.y + 0.5, 0.0, 1.0) * 0.06;
	} else if (mode == 3) {
		// drzewo z modelu: im wyżej, tym mocniej się kołysze
		sway = clamp((VERTEX.y - 1.4) / 3.0, 0.0, 1.0) * 0.08;
	} else if (mode == 0 && albedo.a > 0.7 && albedo.a < 0.95) {
		// korony drzew: tym mocniej, im wyżej
		sway = clamp((w.y - 1.2) / 3.0, 0.0, 1.0) * 0.07;
	}
	if (sway > 0.0) {
		float ph = TIME * 1.7 + origin.x * 0.31 + origin.z * 0.23;
		vec3 off = vec3(sin(ph), 0.0, cos(ph * 0.8)) * sway * g_wind;
		VERTEX += (inverse(mat3(MODEL_MATRIX)) * off);
	}
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	base_h = origin.y;
}

void fragment() {
	vec3 c = use_vcol ? COLOR.rgb * (vmul ? albedo.rgb : vec3(1.0)) : albedo.rgb;
	float ao = 1.0;
	if (!use_vcol) {
		ao *= COLOR.r;   // cieniowanie w zakamarkach zapisane w wierzchołkach klocka
	}
	if (mode == 0 || mode == 3) {
		// ciemniej przy ziemi i na ścianach od spodu
		ao *= mix(0.68, 1.0, clamp((wpos.y + 0.1) / 1.3, 0.0, 1.0));
	}
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	// tekstura w przestrzeni świata: 1 powtórzenie na metr (jak klocek terenu)
	if (tex_on > 0.5 && mode != 2 && glow_amt < 0.01) {
		vec3 an = abs(wn);
		vec3 p = wpos + (mode == 1 ? vec3(0.5, 0.0, 0.5) : vec3(0.0));
		bool top = an.y > max(an.x, an.z);
		vec2 uv = top ? p.xz : (an.x > an.z ? vec2(p.z, -p.y) : vec2(p.x, -p.y));
		// teren: każdy klocek ma wzór przesunięty losowo (bez powtarzającej się kratki)
		if (mode == 1) {
			vec2 cell = floor(p.xz);
			uv += vec2(hash(cell), hash(cell + vec2(17.3, 5.1)));
		}
		vec2 lay = pick_layer(c, mode == 1);
		if (mode == 1 && !top && lay.x == 0.0) {
			// bok klocka trawy: zielona grzywka u góry, niżej ziemia
			float fy = fract(p.y);
			float edge = 0.74 + (texture(detail, vec3(uv * vec2(1.0, 0.0) + vec2(0.0, 0.3), 0.0)).g - 0.5) * 0.25;
			if (fy < edge) {
				c = vec3(0.55, 0.42, 0.28);
				lay = vec2(1.0, 0.9);
			} else {
				lay = vec2(0.0, 0.6);
			}
		}
		vec3 t = texture(detail, vec3(uv, lay.x)).rgb;
		// z daleka detal słabnie (nie migocze przy ruchu kamery)
		float dist = length(wpos - CAMERA_POSITION_WORLD);
		float near_k = 1.0 - smoothstep(9.0, 24.0, dist);
		c *= mix(vec3(1.0), t * 2.0, lay.y * mix(0.3, 1.0, near_k));
	}
	ao *= mix(0.78, 1.0, clamp(wn.y * 0.5 + 0.5, 0.0, 1.0));
	// obwódka krawędzi klocka (stała szerokość w pikselach): klocki budynków i postaci są czytelniejsze
	if (mode == 0 && edge_amt > 0.0) {
		vec2 f = fract(UV * vec2(3.0, 2.0));
		vec2 d = min(f, 1.0 - f) / max(fwidth(f), vec2(0.0001));
		float e = 1.0 - smoothstep(0.6, 1.9, min(d.x, d.y));
		ao *= mix(1.0, 0.80, e * edge_amt);
	}
	// cienie chmur
	vec2 cp = wpos.xz * 0.045 + vec2(TIME * 0.018, TIME * 0.011);
	float n = noise(cp) * 0.65 + noise(cp * 2.3) * 0.35;
	float cs = mix(1.0, 0.70, smoothstep(0.50, 0.70, n) * g_clouds);
	ALBEDO = c * ao * cs;
	ROUGHNESS = 0.9;
	SPECULAR = 0.45;
	EMISSION = c * glow_amt * g_night * 1.4;
	%s
}
"""



static var _shaders := {}
static var _mats := {}
static var high := true          # jakość „ładna”


static var _globals_done := false


static func init_globals() -> void:
	if not _globals_done:
		_globals_done = true
		for n in ["g_clouds", "g_wind", "g_night", "edge_amt"]:
			RenderingServer.global_shader_parameter_add(n, RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	apply_quality(high)


static func apply_quality(is_high: bool) -> void:
	high = is_high
	RenderingServer.global_shader_parameter_set("g_clouds", 1.0 if high else 0.0)
	RenderingServer.global_shader_parameter_set("g_wind", 1.0 if high else 0.0)
	RenderingServer.global_shader_parameter_set("edge_amt", 0.0)


static func _shader(transparent: bool) -> Shader:
	if not _shaders.has(transparent):
		var sh := Shader.new()
		sh.code = VOXEL_SHADER % [", depth_draw_always" if transparent else "", "ALPHA = albedo.a * (use_vcol ? COLOR.a : 1.0);" if transparent else ""]
		_shaders[transparent] = sh
	return _shaders[transparent]


# Tekstury detalu (pliki w res://textures) jako jedna tablica warstw.
const TEX_NAMES := ["grass", "dirt", "stone", "sand", "wood", "leaves", "snow", "brick"]
static var _tex_array: Texture2DArray


static func detail_textures() -> Texture2DArray:
	if _tex_array == null:
		var imgs: Array[Image] = []
		for n in TEX_NAMES:
			var tex: Texture2D = load("res://textures/%s.png" % n)
			var img := tex.get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			img.generate_mipmaps()
			imgs.append(img)
		_tex_array = Texture2DArray.new()
		_tex_array.create_from_images(imgs)
	return _tex_array


static func _set_tex(m: ShaderMaterial) -> void:
	m.set_shader_parameter("detail", detail_textures())
	m.set_shader_parameter("tex_on", 1.0)


# Materiał pojedynczego klocka danego koloru (współdzielony).
static func voxel_mat(color: Color, tex := true) -> ShaderMaterial:
	var key := color.to_html() + ("" if tex else "p")
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = _shader(color.a < 0.999)
		m.set_shader_parameter("albedo", color)
		if tex:
			_set_tex(m)
		# ciepłe, jasne kolory nocą świecą: okna, żar, lampy, złoto
		if color.r > 0.94 and color.g > 0.5 and color.b < 0.62 and color.a > 0.99:
			m.set_shader_parameter("glow_amt", 0.9)
		_mats[key] = m
	return _mats[key]


# Materiał modelu z Blendera (kolory w wierzchołkach, opcjonalnie przemnożone przez kolor).
static func model_mat(tint := Color.WHITE, tree := false, transparent := false) -> ShaderMaterial:
	var key := "model_%s_%s_%s" % [tint.to_html(), tree, transparent]
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = _shader(transparent)
		m.set_shader_parameter("albedo", Color(tint.r, tint.g, tint.b, 1.0))
		m.set_shader_parameter("use_vcol", true)
		m.set_shader_parameter("vmul", true)
		m.set_shader_parameter("mode", 3 if tree else 0)
		_set_tex(m)
		_mats[key] = m
	return _mats[key]


# Materiał dla MultiMesh (teren albo dekoracje) z kolorem z instancji.
static func multimesh_mat(decor: bool) -> ShaderMaterial:
	var key := "mm_decor" if decor else "mm_ground"
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = _shader(false)
		m.set_shader_parameter("use_vcol", true)
		m.set_shader_parameter("mode", 2 if decor else 1)
		_set_tex(m)
		_mats[key] = m
	return _mats[key]


# ---------- Niebo, światło, kolory ----------

static func setup_environment(env: Environment, cfg: Dictionary) -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	var top: Color = cfg.get("sky", Color(0.25, 0.52, 0.85))
	sky_mat.sky_top_color = top
	sky_mat.sky_horizon_color = top.lerp(Color(0.85, 0.92, 1.0), 0.6)
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color(0.05, 0.30, 0.55)
	sky_mat.sun_angle_max = 25.0
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.05
	env.glow_enabled = high
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.95
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT


# Efekt miniatury: głębia ostrości kamery – ostro w odległości postaci, dalej i bliżej lekko rozmyte.
# Patrząc z góry pod kątem, rozmywa się góra i dół ekranu (wygląd makiety). Tryb zgodności (OpenGL)
# głębi nie obsługuje i po prostu jej nie pokazuje.
static func make_miniature(we: WorldEnvironment) -> CameraAttributesPractical:
	var ca := CameraAttributesPractical.new()
	ca.dof_blur_amount = 0.09
	ca.dof_blur_far_enabled = high
	ca.dof_blur_near_enabled = high
	we.camera_attributes = ca
	return ca


# Ustawia ostrość na postaci (wywoływane co klatkę).
static func focus_miniature(ca: CameraAttributesPractical, cam_dist: float) -> void:
	if ca == null:
		return
	ca.dof_blur_far_enabled = high
	ca.dof_blur_near_enabled = high
	ca.dof_blur_far_distance = cam_dist + 5.0
	ca.dof_blur_far_transition = 9.0
	ca.dof_blur_near_distance = maxf(cam_dist - 7.0, 1.0)
	ca.dof_blur_near_transition = 4.0


# ---------- Dzień i noc ----------
# Pełna doba trwa DAY_LEN sekund. Faza 0 = świt, 0,5 = środek dnia, ~0,75 = zachód, noc do 0,95.

const DAY_LEN := 540.0
const KEYS := [
	# faza, kolor słońca, energia słońca, kolor otoczenia, energia otoczenia, góra nieba, noc (0..1)
	[0.00, Color(1.0, 0.70, 0.50), 0.55, Color(0.95, 0.80, 0.80), 0.45, Color(0.55, 0.55, 0.80), 0.3],
	[0.10, Color(1.0, 0.92, 0.80), 0.90, Color(1.0, 0.96, 0.92), 0.42, Color(0.32, 0.58, 0.90), 0.0],
	[0.55, Color(1.0, 0.98, 0.94), 1.00, Color(1.0, 1.0, 1.0), 0.40, Color(0.25, 0.52, 0.88), 0.0],
	[0.70, Color(1.0, 0.62, 0.38), 0.75, Color(1.0, 0.78, 0.68), 0.45, Color(0.50, 0.40, 0.65), 0.2],
	[0.78, Color(0.55, 0.62, 1.0), 0.38, Color(0.50, 0.58, 0.90), 0.58, Color(0.08, 0.12, 0.30), 1.0],
	[0.93, Color(0.55, 0.62, 1.0), 0.38, Color(0.50, 0.58, 0.90), 0.58, Color(0.08, 0.12, 0.30), 1.0],
	[1.00, Color(1.0, 0.70, 0.50), 0.55, Color(0.95, 0.80, 0.80), 0.45, Color(0.55, 0.55, 0.80), 0.3],
]


# Wartości oświetlenia dla fazy doby (interpolacja między kluczami).
static func day_values(phase: float) -> Array:
	phase = fposmod(phase, 1.0)
	for i in KEYS.size() - 1:
		var a: Array = KEYS[i]
		var b: Array = KEYS[i + 1]
		if phase >= a[0] and phase <= b[0]:
			var t: float = (phase - a[0]) / maxf(b[0] - a[0], 0.0001)
			t = t * t * (3.0 - 2.0 * t)
			return [a[1].lerp(b[1], t), lerpf(a[2], b[2], t), a[3].lerp(b[3], t), lerpf(a[4], b[4], t), a[5].lerp(b[5], t), lerpf(a[6], b[6], t)]
	return [KEYS[2][1], KEYS[2][2], KEYS[2][3], KEYS[2][4], KEYS[2][5], 0.0]
