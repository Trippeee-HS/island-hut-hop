# Island Hut Hop - prototyp (Faza 0): Plaża Rozbitka, szałas i łódź.
# Ten skrypt buduje scenę z kodu i prowadzi pętlę gry.
extends Node3D

const Vox = preload("res://scripts/voxel.gd")
const ResourceNode = preload("res://scripts/resource_node.gd")
const BuildSite = preload("res://scripts/build_site.gd")
const Player = preload("res://scripts/player.gd")
const Hud = preload("res://scripts/hud.gd")
const Sfx = preload("res://scripts/sfx.gd")
const Islands = preload("res://scripts/islands.gd")
const Helper = preload("res://scripts/helper.gd")
const Gfx = preload("res://scripts/gfx.gd")
const CHEST_CAP := 30              # pojemność skrzynki pomocnika

const MAX_FLAGS := {"plecak": "bag_max", "narzedzia": "tools_max", "buty": "boots_max", "pletwy": "fins_max", "pomocnik": "helper_max"}

# Osiągnięcia: każde liczy jedną statystykę do wartości "goal".
const ACHIEVEMENTS := [
	# wyspa 1: niewiele i dopiero za konkretne kroki, żeby na starcie nie było lawiny powiadomień
	{"id": "shack", "name": "Dach nad głową", "desc": "Ukończ szałas.", "stat": "shack", "goal": 1},
	{"id": "big_oak", "name": "Pogromca dębów", "desc": "Zetnij wielki dąb do pieńka.", "stat": "big_tree_down", "goal": 1},
	{"id": "big_rock", "name": "Kruszyciel głazów", "desc": "Rozbij wielki głaz.", "stat": "big_rock_down", "goal": 1},
	{"id": "diver", "name": "Pływak", "desc": "Zbierz 15 liści z wodorostów w morzu.", "stat": "got_kelp", "goal": 15},
	{"id": "captain", "name": "Kapitan", "desc": "Napraw łódź.", "stat": "boat", "goal": 1},
	# zbieranie (duże liczby, wpadają z czasem)
	{"id": "lumberjack", "name": "Drwal", "desc": "Zbierz 150 drewna.", "stat": "got_drewno", "goal": 150},
	{"id": "lumberjack2", "name": "Mistrz drwali", "desc": "Zbierz 500 drewna.", "stat": "got_drewno", "goal": 500},
	{"id": "stonemason", "name": "Kamieniarz", "desc": "Zbierz 100 kamienia.", "stat": "got_kamien", "goal": 100},
	{"id": "stonemason2", "name": "Władca skał", "desc": "Zbierz 400 kamienia.", "stat": "got_kamien", "goal": 400},
	{"id": "leaves", "name": "Zielone ręce", "desc": "Zbierz 100 liści.", "stat": "got_liscie", "goal": 100},
	{"id": "potter", "name": "Garncarz", "desc": "Wykop 60 gliny.", "stat": "got_glina", "goal": 60},
	{"id": "weaver", "name": "Tkacz", "desc": "Zbierz 60 lnu.", "stat": "got_len", "goal": 60},
	{"id": "big_oak2", "name": "Leśny olbrzym", "desc": "Zetnij 10 wielkich dębów.", "stat": "big_tree_down", "goal": 10},
	{"id": "big_rock2", "name": "Gruchotnik", "desc": "Rozbij 10 wielkich głazów.", "stat": "big_rock_down", "goal": 10},
	# wyspa 2
	{"id": "explorer", "name": "Odkrywca", "desc": "Dopłyń do Zielonej Doliny.", "stat": "visit2", "goal": 1},
	{"id": "workbench", "name": "Własny warsztat", "desc": "Zbuduj warsztat stolarski.", "stat": "workbench", "goal": 1},
	{"id": "planks", "name": "Stolarz amator", "desc": "Zrób 50 desek.", "stat": "planks", "goal": 50},
	{"id": "planks2", "name": "Tartak", "desc": "Zrób 200 desek.", "stat": "planks", "goal": 200},
	{"id": "house", "name": "Gospodarz", "desc": "Ukończ drewniany dom.", "stat": "house", "goal": 1},
	{"id": "voyager", "name": "Wilk morski", "desc": "Odbądź 5 rejsów.", "stat": "voyages", "goal": 5},
	# wyspa 3
	{"id": "forest", "name": "Leśny wędrowiec", "desc": "Dopłyń do Grzybowego Lasu.", "stat": "visit3", "goal": 1},
	{"id": "bridge", "name": "Budowniczy mostów", "desc": "Zbuduj mostek nad strumieniem.", "stat": "bridge", "goal": 1},
	{"id": "herbalist", "name": "Przyjaciel Zielarki", "desc": "Ukończ chatę zielarki.", "stat": "herb_hut", "goal": 1},
	{"id": "mushrooms", "name": "Grzybiarz", "desc": "Zbierz 60 grzybów.", "stat": "got_grzyby", "goal": 60},
	# wyspa 4
	{"id": "shipwreck", "name": "Rozbitek", "desc": "Dopłyń (jakoś) do Skalistych Wzgórz.", "stat": "visit4", "goal": 1},
	{"id": "miner", "name": "Górnik", "desc": "Wydobądź 40 rudy żelaza.", "stat": "got_ruda", "goal": 40},
	{"id": "smelter", "name": "Hutnik", "desc": "Wytop 30 sztabek żelaza.", "stat": "ingots", "goal": 30},
	{"id": "smith", "name": "Uczeń kowala", "desc": "Zbuduj kuźnię.", "stat": "smith", "goal": 1},
	# wyspa 5
	{"id": "marsh", "name": "Brodząc po kostki", "desc": "Dopłyń do Rzecznych Mokradeł.", "stat": "visit5", "goal": 1},
	{"id": "reeds", "name": "Trzcinowy król", "desc": "Zetnij 60 trzciny.", "stat": "got_trzcina", "goal": 60},
	{"id": "bricks", "name": "Ceglarz", "desc": "Wypal 40 cegieł.", "stat": "bricks", "goal": 40},
	{"id": "miller", "name": "Przyjaciel młynarza", "desc": "Zbuduj młyn wodny.", "stat": "miller", "goal": 1},
	# wyspa 6
	{"id": "lagoon", "name": "Turkusowa woda", "desc": "Dopłyń do Koralowej Laguny.", "stat": "visit6", "goal": 1},
	{"id": "pearls", "name": "Poławiacz pereł", "desc": "Wyłów 30 pereł.", "stat": "got_perly", "goal": 30},
	{"id": "shells", "name": "Kolekcjoner muszli", "desc": "Zbierz 60 muszli.", "stat": "got_muszle", "goal": 60},
	{"id": "fisher", "name": "Przyjaciel Rybaczki", "desc": "Zbuduj przystań na palach.", "stat": "fisher", "goal": 1},
	# wyspa 7
	{"id": "frost", "name": "Mroźny oddech", "desc": "Dopłyń na Mroźny Szczyt.", "stat": "visit7", "goal": 1},
	{"id": "ice", "name": "Lodołamacz", "desc": "Wyrąb 40 brył lodu.", "stat": "got_lod", "goal": 40},
	{"id": "glass", "name": "Szklarz", "desc": "Wytop 30 tafli szkła.", "stat": "glass", "goal": 30},
	{"id": "keeper", "name": "Strażnik światła", "desc": "Zapal latarnię morską.", "stat": "keeper", "goal": 1},
	# wyspa 8
	{"id": "windy", "name": "Na wietrze", "desc": "Dopłyń na Wyspę Wiatrów.", "stat": "visit8", "goal": 1},
	{"id": "feathers", "name": "Pierzasty", "desc": "Zbierz 40 piór.", "stat": "got_piora", "goal": 40},
	{"id": "weaver", "name": "Tkacz", "desc": "Utkaj 30 płócien.", "stat": "cloth", "goal": 30},
	{"id": "captain", "name": "Kapitan", "desc": "Zwoduj większą łódź.", "stat": "big_boat", "goal": 1},
	# wyspa 9
	{"id": "desert", "name": "Piaski czasu", "desc": "Dopłyń do Złotych Wydm.", "stat": "visit9", "goal": 1},
	{"id": "gold", "name": "Gorączka złota", "desc": "Wydobądź 40 grudek złota.", "stat": "got_zloto", "goal": 40},
	{"id": "gems", "name": "Jubiler", "desc": "Znajdź 10 klejnotów.", "stat": "got_klejnoty", "goal": 10},
	{"id": "merchant", "name": "Wspólnik kupca", "desc": "Zbuduj pałac kupca.", "stat": "merchant", "goal": 1},
	# wyspa 10
	{"id": "crown", "name": "Koronna podróż", "desc": "Dopłyń na Wyspę Koronną.", "stat": "visit10", "goal": 1},
	{"id": "marble", "name": "Rzeźbiarz", "desc": "Wykuj 60 bloków marmuru.", "stat": "got_marmur", "goal": 60},
	{"id": "finale", "name": "Król wysp", "desc": "Ukończ pałac królewski.", "stat": "finale", "goal": 1},
	{"id": "walker", "name": "Wędrowiec", "desc": "Przejdź 5 km.", "stat": "walked", "goal": 5000},
	# ulepszenia
	{"id": "upgrader", "name": "Złota rączka", "desc": "Kup 5 ulepszeń.", "stat": "upgrades", "goal": 5},
	{"id": "upgrader2", "name": "Majsterkowicz", "desc": "Kup 12 ulepszeń.", "stat": "upgrades", "goal": 12},
	{"id": "big_bag", "name": "Wielki plecak", "desc": "Ulepsz plecak do maksimum.", "stat": "bag_max", "goal": 1},
	{"id": "sharp", "name": "Ostre narzędzia", "desc": "Ulepsz narzędzia do maksimum.", "stat": "tools_max", "goal": 1},
	{"id": "fast_feet", "name": "Szybkie nogi", "desc": "Ulepsz buty do maksimum.", "stat": "boots_max", "goal": 1},
	{"id": "otter", "name": "Morska wydra", "desc": "Ulepsz płetwy do maksimum.", "stat": "fins_max", "goal": 1},
	# pomocnik AI
	{"id": "helper", "name": "Nie jestem sam", "desc": "Zatrudnij Pomocnika AI.", "stat": "helper", "goal": 1},
	{"id": "helper_max", "name": "Robot na pełnych obrotach", "desc": "Ulepsz Pomocnika AI do maksimum.", "stat": "helper_max", "goal": 1},
	{"id": "treasure", "name": "Skrzynia skarbów", "desc": "Wyjmij 300 surowców ze skrzynki pomocnika.", "stat": "chest_taken", "goal": 300},
]

const GAME_VERSION := "0.26"
const UPDATE_URL := "https://api.github.com/repos/Trippeee-HS/island-hut-hop/releases/latest"
var ISLAND_R := 11.0              # promień wyspy (z danych wyspy)
const DELIVER_INTERVAL := 0.45    # co ile sekund postać wkłada surowiec na budowę
const SWIM_Y := -0.85
const SWIM_SPEED_FACTOR := 0.6
const REACH := 1.5
const SITE_POS := Vector3(0, 0, -3)
const CAMERA_OFFSET := Vector3(0, 13, 9.5)
const SAVE_PATH := "user://save.json"
const SETTINGS_PATH := "user://settings.json"
const UPDATE_FILE := "user://update.apk"
const ALL_ITEMS := ["drewno", "liscie", "kamien", "glina", "len", "deski", "grzyby", "ziola", "zywica", "ruda", "wegiel", "sztabki", "trzcina", "piasek", "cegly", "koral", "muszle", "perly", "granit", "lod", "szklo", "lupek", "piora", "plotno", "piaskowiec", "zloto", "klejnoty", "marmur"]
const ITEM_NAMES := {"drewno": "Drewno", "liscie": "Liście", "kamien": "Kamień", "glina": "Glina", "len": "Len", "deski": "Deski",
	"grzyby": "Grzyby", "ziola": "Zioła", "zywica": "Żywica", "ruda": "Ruda", "wegiel": "Węgiel", "sztabki": "Sztabki",
	"trzcina": "Trzcina", "piasek": "Piasek", "cegly": "Cegły",
	"koral": "Koral", "muszle": "Muszle", "perly": "Perły",
	"granit": "Granit", "lod": "Lód", "szklo": "Szkło",
	"lupek": "Łupek", "piora": "Pióra", "plotno": "Płótno",
	"piaskowiec": "Piaskowiec", "zloto": "Złoto", "klejnoty": "Klejnoty", "marmur": "Marmur"}
const ITEM_NAMES_LOWER := {"drewno": "drewno", "liscie": "liście", "kamien": "kamień", "glina": "glinę", "len": "len", "deski": "deski",
	"grzyby": "grzyby", "ziola": "zioła", "zywica": "żywicę", "ruda": "rudę", "wegiel": "węgiel", "sztabki": "sztabki",
	"trzcina": "trzcinę", "piasek": "piasek", "cegly": "cegły",
	"koral": "koral", "muszle": "muszle", "perly": "perły",
	"granit": "granit", "lod": "lód", "szklo": "szkło",
	"lupek": "łupek", "piora": "pióra", "plotno": "płótno",
	"piaskowiec": "piaskowiec", "zloto": "złoto", "klejnoty": "klejnoty", "marmur": "marmur"}
const ITEM_COLORS := {"drewno": Color(0.55, 0.36, 0.20), "liscie": Color(0.30, 0.62, 0.25), "kamien": Color(0.6, 0.6, 0.62),
	"glina": Color(0.74, 0.46, 0.32), "len": Color(0.86, 0.82, 0.62), "deski": Color(0.80, 0.60, 0.38),
	"grzyby": Color(0.80, 0.25, 0.22), "ziola": Color(0.62, 0.42, 0.75), "zywica": Color(0.95, 0.62, 0.15),
	"ruda": Color(0.66, 0.40, 0.28), "wegiel": Color(0.16, 0.16, 0.18), "sztabki": Color(0.72, 0.74, 0.80),
	"trzcina": Color(0.78, 0.70, 0.40), "piasek": Color(0.93, 0.84, 0.55), "cegly": Color(0.72, 0.36, 0.26),
	"koral": Color(0.98, 0.45, 0.45), "muszle": Color(0.98, 0.90, 0.82), "perly": Color(0.90, 0.92, 1.0),
	"granit": Color(0.70, 0.60, 0.60), "lod": Color(0.72, 0.88, 1.0), "szklo": Color(0.62, 0.92, 0.95),
	"lupek": Color(0.38, 0.42, 0.52), "piora": Color(0.96, 0.96, 0.93), "plotno": Color(0.93, 0.88, 0.76),
	"piaskowiec": Color(0.90, 0.72, 0.46), "zloto": Color(1.0, 0.80, 0.20), "klejnoty": Color(0.30, 0.80, 0.95), "marmur": Color(0.95, 0.94, 0.92)}
const HIT_SOUNDS := {"drewno": "chop", "liscie": "leaves", "kamien": "stone", "glina": "dig", "len": "leaves",
	"grzyby": "leaves", "ziola": "leaves", "zywica": "chop", "ruda": "stone", "wegiel": "stone", "trzcina": "leaves", "piasek": "dig", "koral": "stone", "muszle": "dig", "perly": "stone", "granit": "stone", "lod": "stone", "lupek": "stone", "piora": "leaves", "piaskowiec": "stone", "zloto": "stone", "klejnoty": "stone", "marmur": "stone"}
const TOOLS := {"drewno": "axe", "liscie": "knife", "kamien": "pickaxe", "glina": "shovel", "len": "knife",
	"grzyby": "knife", "ziola": "knife", "zywica": "knife", "ruda": "pickaxe", "wegiel": "pickaxe", "trzcina": "knife", "piasek": "shovel", "koral": "pickaxe", "muszle": "knife", "perly": "knife", "granit": "pickaxe", "lod": "knife", "lupek": "pickaxe", "piora": "knife", "piaskowiec": "pickaxe", "zloto": "pickaxe", "klejnoty": "pickaxe", "marmur": "pickaxe"}
const CRAFT_INTERVAL := 0.9       # co ile sekund warsztat robi 1 deskę z 1 drewna (ze Stolarzem 2x szybciej)
# Małe projekty: naprawa łodzi (wyspa 1) i warsztat stolarski (wyspa 2).
# Surowce zanosi się w ich miejsce; wygląd zmienia się po każdym etapie.
const SMALL_PROJECTS := {
	"boat": {"name": "Łódź", "stages": [
			{"name": "Kadłub", "cost": {"drewno": 12, "kamien": 4}},
			{"name": "Maszt i żagiel", "cost": {"drewno": 6, "liscie": 10}}],
		"done": ["Łódź naprawiona!", "Wejdź na pomost i dotknij „Wypłyń!”"],
		"note": "Zanieś surowce na koniec pomostu, żeby naprawić łódź."},
	"bigboat": {"name": "Większa łódź", "stages": [
			{"name": "Kadłub", "cost": {"drewno": 28, "lupek": 8}},
			{"name": "Maszty", "cost": {"drewno": 16, "piora": 8}},
			{"name": "Wielkie żagle", "cost": {"plotno": 16, "len": 8}}],
		"done": ["Większa łódź zwodowana!", "Płynie 2× szybciej na wszystkie wyspy."],
		"note": "Zanieś surowce przed pochylnię stoczni."},
	"workbench": {"name": "Warsztat stolarski", "stages": [
			{"name": "Stół i piła", "cost": {"drewno": 10, "kamien": 6}}],
		"done": ["Warsztat gotowy!", "Stań przy nim, a z drewna zrobisz deski."],
		"note": "Zanieś surowce na miejsce warsztatu (pokazuje je strzałka)."},
}
const ZOOM_MIN := 0.55
const ZOOM_MAX := 1.6

# Ulepszenia: 10 poziomów każde, małe kroki. Koszty liczy _build_upgrades().
# Poziomy są blokowane wyspami: na wyspie 1 tylko 1–3, od wyspy 2 do 6, od 3 do 8, od 4 do 10.
const UPGRADE_DEFS := [
	{"id": "plecak", "name": "Plecak", "stat": "Miejsce na surowiec", "unit": " szt.",
		"values": [12, 13, 14, 15, 17, 19, 21, 23, 25, 27, 30],
		"bases": [{"drewno": 6, "liscie": 4}, {"len": 5, "deski": 5, "liscie": 6}, {"len": 8, "deski": 8, "glina": 6}]},
	{"id": "narzedzia", "name": "Narzędzia", "stat": "Uderzenie co", "unit": " s",
		"values": [0.90, 0.86, 0.82, 0.78, 0.75, 0.72, 0.69, 0.66, 0.63, 0.60, 0.57],
		"bases": [{"kamien": 5, "drewno": 3}, {"kamien": 7, "deski": 5, "glina": 4}, {"kamien": 10, "deski": 8, "glina": 8}]},
	{"id": "buty", "name": "Buty", "stat": "Prędkość", "unit": "",
		"values": [3.5, 3.65, 3.8, 3.95, 4.1, 4.25, 4.4, 4.55, 4.7, 4.85, 5.0],
		"bases": [{"liscie": 5, "drewno": 3}, {"len": 6, "liscie": 6}, {"len": 9, "deski": 6}]},
	{"id": "pletwy", "name": "Płetwy", "stat": "Zasięg pływania", "unit": " m",
		"values": [3.0, 3.4, 3.8, 4.2, 4.6, 5.0, 5.4, 5.8, 6.2, 6.6, 7.0],
		"bases": [{"liscie": 6, "drewno": 4}, {"len": 6, "liscie": 8}, {"len": 9, "glina": 6}]},
	# Pomocnik AI: od wyspy 2; poziom 0 = niezatrudniony
	{"id": "pomocnik", "name": "Pomocnik AI", "stat": "Zbiera co", "unit": " s", "requires_island": 2,
		"values": [0.0, 6.4, 6.0, 5.6, 5.2, 4.8, 4.4, 4.0, 3.6, 3.2, 2.8],   # od 0.11 robot jest 2x wolniejszy
		"first": {"deski": 12, "kamien": 12, "glina": 10, "len": 8},
		"bases": [{"deski": 9, "kamien": 9, "glina": 7}, {"deski": 12, "glina": 12, "len": 9}, {"deski": 15, "glina": 15, "len": 12}]},
]
# Do którego poziomu można ulepszać, zależnie od najdalszej odwiedzonej wyspy.
const LEVEL_CAPS := {1: 3, 2: 6, 3: 8, 4: 10}   # wyspy 5+ jak 4
const HELPER_CAPS := {1: 0, 2: 4, 3: 7, 4: 10}

var UPGRADES := []   # gotowe ulepszenia z kosztami (budowane w _ready)

const WATER_SHADER := """
shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear, repeat_disable;
uniform bool gl_compat = false;
uniform float island_r = 11.0;
uniform vec3 shallow : source_color = vec3(0.28, 0.86, 0.86);
uniform vec3 deep : source_color = vec3(0.04, 0.33, 0.68);
global uniform float g_night;
varying vec3 wpos;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(w.x * 0.55 + TIME * 1.3) * 0.06 + sin(w.z * 0.8 - TIME * 1.6) * 0.05;
	wpos = w;
}
void fragment() {
	float d = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec3 ndc = gl_compat ? vec3(SCREEN_UV, d) * 2.0 - 1.0 : vec3(SCREEN_UV * 2.0 - 1.0, d);
	vec4 v = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	v.xyz /= v.w;
	float thick = clamp(VERTEX.z - v.z, 0.0, 50.0);
	float dist = length(wpos.xz);
	float near_island = clamp(1.0 - (dist - island_r) / 9.0, 0.0, 1.0);
	vec3 col = mix(deep, shallow, max(near_island * 0.75, exp(-thick * 0.7)));
	float ripples = sin(wpos.x * 2.1 + mod(TIME, 628.3) * 1.7) * sin(wpos.z * 1.7 - mod(TIME, 628.3) * 1.3);
	col += vec3(0.05) * smoothstep(0.6, 1.0, ripples);
	// lekkie odbicie nieba pod kątem i łagodne błyski słońca na grzbietach fal
	// (bez losowego szumu, który na telefonach rozsypywał się w paski)
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, vec3(0.75, 0.88, 1.0), fres * 0.2);
	float tt = mod(TIME, 628.3);
	float s1 = sin(wpos.x * 1.3 + tt * 1.1) * sin(wpos.z * 1.1 - tt * 0.9);
	float s2 = sin((wpos.x - wpos.z) * 0.9 + tt * 1.7);
	float tw = pow(clamp(s1 * s2, 0.0, 1.0), 10.0);
	float wd = length(wpos - CAMERA_POSITION_WORLD);
	tw *= 1.0 - smoothstep(14.0, 30.0, wd);
	EMISSION = vec3(1.0, 0.97, 0.85) * tw * 0.6 * (1.0 - g_night);
	float foam = smoothstep(0.55, 0.0, thick) * (0.65 + 0.35 * sin(TIME * 2.5 + dist * 4.0));
	ALBEDO = mix(col, vec3(1.0), clamp(foam, 0.0, 1.0));
	ALPHA = mix(0.86, 0.97, foam);
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
}
"""

var inventory := {"drewno": 0, "liscie": 0, "kamien": 0, "glina": 0, "len": 0, "deski": 0, "grzyby": 0, "ziola": 0, "zywica": 0, "ruda": 0, "wegiel": 0, "sztabki": 0, "trzcina": 0, "piasek": 0, "cegly": 0, "koral": 0, "muszle": 0, "perly": 0, "granit": 0, "lod": 0, "szklo": 0, "lupek": 0, "piora": 0, "plotno": 0, "piaskowiec": 0, "zloto": 0, "klejnoty": 0, "marmur": 0}
var levels := {"plecak": 0, "narzedzia": 0, "buty": 0, "pletwy": 0, "pomocnik": 0}
var settings := {"sound": 0.8, "music": 0.5, "fps": 60, "zoom": 1.0, "gfx": "high"}
var boat_repaired := false
var island := 1                 # aktualna wyspa
var cfg := {}                   # dane aktualnej wyspy (islands.gd)
var _world_island := 1          # wyspa, której budowle są teraz w scenie (zapis idzie do niej, nawet w trakcie rejsu)
var island_state := {}          # stan każdej wyspy: {"1": {"site_stage", "site_delivered", "small": {...}}}
var visited := [1]
var stats := {}                 # statystyki do osiągnięć
var achievements := []          # zdobyte osiągnięcia (id)
static var arrive_island := 0   # ustawiane przed przeładowaniem sceny po rejsie
var _workbench: Node3D
var _wb_pos := Vector3.INF
var _npc: Node3D
var _craft_cd := 0.0
var _gps_site := false
var _giant_mushrooms := []
var _env: Environment
var _sun: DirectionalLight3D
var _tilt: CameraAttributesPractical
var _lantern: OmniLight3D
var _fireflies: CPUParticles3D
var _dust: CPUParticles3D
var _foam: CPUParticles3D
var _wake: CPUParticles3D
var _rock := {}                 # komórki gór (nie da się po nich chodzić)
var _locked_nodes := {}        # id budowli -> złoża odsłaniane po jej zbudowaniu (np. ruda przy kopalni)
var _wheel: Node3D              # koło młyna wodnego (obraca się)
var _astar: AStarGrid2D         # siatka do wyznaczania drogi pomocnika
const GRID_MIN := -50
const GRID_SIZE := 100
var _helper: Node3D
var _chest: Node3D
var _chest_label: Label3D
var chest_pos := Vector3.ZERO
var _chest_cd := 0.0
var zoom := 1.0
var player: Node3D
var camera: Camera3D
var hud: CanvasLayer
var joystick: Control
var site: Node3D                # aktywna budowla (aktualny cel albo ostatnia ukończona)
var sites := {}                 # wszystkie budowle wyspy: id -> BuildSite
var site_order := []            # kolejność budowli z danych wyspy
var sfx: Node
var resources := []

var _land := {}
var _sand := {}
var _path := {}
var _pier_cells := {}
var _pier_dir := Vector2(0.55, 0.83)
var _pier_end := Vector3.ZERO
var _boat: Node3D
var _boat_home := Vector3.ZERO
var _arrow: Node3D
var _traveling := false
var _rng := RandomNumberGenerator.new()
var _t := 0.0
var _action_cd := 0.0
var _deliver_cd := 0.0
var _save_cd := 0.0
var _dirty := false
var _warned := ""
var _far_warn_cd := 0.0
var _boat_warned := false
var _was_in_water := false
var _swim_sound_cd := 0.0
var _place_sound_cd := 0.0
var _shake := 0.0
var _work_target: Node3D = null
var in_title := true            # ekran startowy: kamera krąży wokół wyspy, sterowanie wyłączone
# Poziom trudności: 1 = zwykły; każdy kolejny po ukończeniu gry („Zagraj ponownie”).
var difficulty := 1
static var pending_difficulty := 1
static var skip_title := false  # po "Nowa gra" od razu do gry, bez ekranu startowego
static var intro_shown := false # animacja „by Trippeee” tylko przy pierwszym uruchomieniu
var _cam_from := Transform3D()
var _cam_blend := 1.0
var _cam_follow_basis := Basis()
var _gps := []                  # strzałki "GPS" na ziemi


func _ready() -> void:
	UPGRADES = _build_upgrades()
	_load_settings()
	Gfx.high = settings.get("gfx", "high") == "high"
	Gfx.init_globals()
	sfx = Sfx.new()
	sfx.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(sfx)
	apply_settings()

	var data := _read_save()
	difficulty = maxi(1, int(data.get("difficulty", 1))) if not data.is_empty() else pending_difficulty
	BuildSite.cost_mult = cost_mult()
	island = arrive_island if arrive_island > 0 else clampi(int(data.get("island", 1)), 1, Islands.ISLANDS.size())
	cfg = Islands.get_island(island)
	_world_island = island
	_rng.seed = int(cfg.seed)
	_pier_dir = cfg.pier_dir
	ISLAND_R = float(cfg.get("radius", 11.0))
	_make_environment()
	_make_island()
	_make_pier()
	_make_water()
	if cfg.has("workbench_pos"):
		_wb_pos = cfg.workbench_pos
		_workbench = Node3D.new()
		_workbench.position = _wb_pos
		_workbench.rotation.y = -0.4
		add_child(_workbench)
	for sd in site_defs():
		var bs := BuildSite.new()
		bs.project = sd.project
		bs.position = sd.pos
		add_child(bs)
		bs.stage_completed.connect(_on_stage_completed.bind(sd.id))
		bs.project_completed.connect(_on_project_completed.bind(sd.id))
		bs.block_placed.connect(_on_block_placed.bind(sd.id))
		bs.build_finished.connect(_on_build_finished.bind(sd.id))
		sites[sd.id] = bs
		site_order.append(sd.id)
	site = sites[site_order[0]]
	var first: Node3D = sites[site_order[0]]
	chest_pos = first.position + Vector3(-(first.half_ext.x + 1.9), 0, first.half_ext.y + 1.6)
	if cfg.has("chest_pos"):
		chest_pos = cfg.chest_pos

	player = Player.new()
	player.position = cfg.get("start_pos", Vector3(0, 0, 4))
	player.rotation.y = PI
	add_child(player)
	player.add_child(_lantern)
	# kurz spod stóp i piana przy pływaniu
	_dust = _fx_particles(Color(0.85, 0.78, 0.62, 0.7), 14, 0.6, 0.16, 0.6, Vector3(0, 0.6, 0))
	_dust.position = Vector3(0, 0.08, -0.2)
	player.add_child(_dust)
	_foam = _fx_particles(Color(0.95, 0.98, 1.0, 0.85), 22, 0.8, 0.2, 1.0, Vector3.ZERO)
	_foam.position = Vector3(0, -0.55, 0)
	_foam.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_foam.emission_ring_axis = Vector3.UP
	_foam.emission_ring_radius = 0.55
	_foam.emission_ring_inner_radius = 0.4
	_foam.emission_ring_height = 0.05
	player.add_child(_foam)

	camera = Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = 58
	add_child(camera)
	camera.position = player.position + CAMERA_OFFSET
	camera.look_at(player.position + Vector3(0, 1, 0))

	_make_resources()
	for r in resources:
		r.init_bar(camera.global_transform.basis)
	_make_decor()
	_make_arrow()

	hud = Hud.new()
	add_child(hud)
	hud.build(self)
	joystick = hud.joystick

	var had_save := FileAccess.file_exists(SAVE_PATH)
	_load_game(data)
	_apply_upgrades()
	_set_boat(small_state("boat").stage if cfg.goals.has("boat") else 2)
	if _workbench:
		_set_workbench(small_state("workbench").stage)
	_refresh_active_site()
	if island == 2 and sites["site"].is_complete():
		_spawn_npc(false)
	if _bridge_open():
		_open_bridge()
	if island == 3 and sites["hut"].is_complete():
		_spawn_npc(false)
	for sid in sites:
		_label_site(sid)
	for lid in _locked_nodes:
		if sites[lid].is_complete():
			_unlock_site(lid, false)
	for wid in sites:
		if sites[wid].project in ["boardwalk", "stilt_harbor"] and sites[wid].is_complete():
			_open_walkway(wid)
	if sites.has("harbor") and sites["harbor"].is_complete():
		_spawn_npc(false)
	if sites.has("lighthouse") and sites["lighthouse"].is_complete():
		_light_lantern()
		if sites["lighthouse"].project == "lighthouse":
			_spawn_npc(false)
	if sites.has("bridge") and sites["bridge"].project == "cable_car" and sites["bridge"].is_complete():
		_make_gondola()
	if cfg.get("snow", false):
		_make_snowfall()
	if cfg.get("windy", false):
		_make_gulls()
	if sites.has("windmill") and sites["windmill"].is_complete():
		_make_sails(false)
	if sites.has("shipyard"):
		_set_bigboat(int(small_state("bigboat").stage))
	if cfg.get("caravan", false):
		_make_caravan()
	if island == 9 and sites["palace"].is_complete():
		_make_dome_glow(false)
		_spawn_npc(false)
	if island == 10:
		if sites["hall"].is_complete():
			_spawn_npc(false)
		if sites["square"].is_complete():
			_make_fountain_jets()
		if sites["palace"].is_complete():
			_make_crown_glow()
	if small_state("bigboat").stage >= 3 if cfg.goals.has("bigboat") else false:
		_spawn_npc(false)
	if sites.has("mill") and sites["mill"].is_complete():
		_make_wheel(false)
		_spawn_npc(false)
	if sites.has("forge") and sites["forge"].is_complete():
		_spawn_npc(false)
	if cfg.get("reef", false):
		_make_reef()
	rebuild_paths()
	zoom = clampf(float(settings.zoom), ZOOM_MIN, ZOOM_MAX)
	_make_gps()
	_cam_follow_basis = camera.global_transform.basis
	hud.refresh()
	if arrive_island > 0:
		# przypłynęliśmy łodzią: postać na pomoście, bez ekranu startowego
		arrive_island = 0
		skip_title = false
		player.position = _pier_end
		player.rotation.y = atan2(-_pier_dir.x, -_pier_dir.y)
		camera.position = Vector3(player.position.x, 0, player.position.z) + CAMERA_OFFSET
		var wreck: bool = cfg.get("reef", false) and not visited.has(island) and not small_done("boat")
		_traveling = wreck    # bez podpowiedzi w trakcie rozbicia
		begin_play(false)
		if island == 2:
			stat_flag("visit2")
		if island == 3:
			stat_flag("visit3")
		if island == 4 and not wreck:
			stat_flag("visit4")
		if island == 5:
			stat_flag("visit5")
		if island == 6:
			stat_flag("visit6")
		if island == 7:
			stat_flag("visit7")
		if island == 8:
			stat_flag("visit8")
		if island == 9:
			stat_flag("visit9")
		if island == 10:
			stat_flag("visit10")
		if wreck:
			visited.append(island)
			_play_shipwreck()
		elif not visited.has(island):
			visited.append(island)
			hud.show_banner(cfg.name, "Nowa wyspa! " + goal_info().note)
			sfx.play("fanfare", 0.0, 0.7)
		save_game()
	elif skip_title:
		skip_title = false
		begin_play(false)
	elif not intro_shown:
		intro_shown = true
		hud.play_intro(func(): hud.show_title(had_save))
	else:
		hud.show_title(had_save)
	_check_for_update()


# Start rozgrywki z ekranu startowego: kamera płynnie przelatuje do postaci.
func begin_play(animate := true) -> void:
	in_title = false
	hud.hide_title()
	if difficulty > 1 and island == 1 and _end_stats().gathered == 0:
		hud.show_banner("Poziom trudności %d" % difficulty, "Budowy kosztują %d%% więcej, surowce odrastają wolniej." % roundi((cost_mult() - 1.0) * 100.0))
	if animate:
		_cam_from = camera.global_transform
		_cam_blend = 0.0
		create_tween().tween_property(self, "_cam_blend", 1.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not _traveling:
		hud.show_toast(next_hint())


func _title_camera() -> void:
	var a := _t * 0.12
	camera.global_position = Vector3(cos(a), 0, sin(a)) * ISLAND_R * 2.1 + Vector3(0, ISLAND_R * 1.36, 0)
	camera.look_at(Vector3(0, -1.0, 0))


# ---------- Świat ----------

func _make_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.36, 0.68)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.4
	if cfg.has("fog"):
		# mglisty las: mgła i chłodniejsze tło
		env.fog_enabled = true
		env.fog_light_color = cfg.get("fog_color", Color(0.70, 0.80, 0.78))
		env.fog_density = float(cfg.fog)
		env.background_color = cfg.get("sky", Color(0.10, 0.34, 0.46))
		env.ambient_light_color = Color(0.85, 0.95, 0.90)
	Gfx.setup_environment(env, cfg)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	# ostrzejsze cienie: mapa cieni obejmuje tylko to, co widać wokół postaci
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 45.0
	sun.directional_shadow_split_1 = 0.3
	sun.shadow_blur = 1.2
	sun.light_color = cfg.get("sun", Color.WHITE)
	add_child(sun)
	_sun = sun
	_env = env
	_tilt = null  # rozmycie tła wyłączone (0.22)
	# latarka postaci: zapala się o zmroku
	_lantern = OmniLight3D.new()
	_lantern.light_color = Color(1.0, 0.78, 0.45)
	_lantern.omni_range = 7.5
	_lantern.light_energy = 0.0
	_lantern.position = Vector3(0, 2.2, 0)


func _make_island() -> void:
	var cells := []
	var lily := []
	# kształt brzegu: amplituda, liczba „płatków” (zatoczek), przesunięcie
	var coast: Array = cfg.get("coast", [0.0, 3, 0.0])
	var ponds: Array = cfg.get("ponds", [])
	if cfg.has("pond"):
		ponds = [cfg.pond]
	# ścieżka z placu budowy w stronę pomostu
	var sp0: Vector3 = site_defs()[0].pos
	var path_a := Vector2(sp0.x, sp0.z + 3.5)
	var path_b: Vector2 = (cfg.pier_dir as Vector2).normalized() * (ISLAND_R - 1.0)
	var peaks: Array = cfg.get("peaks", [])
	for x in range(-49, 50):
		for z in range(-49, 50):
			var v := Vector2(x, z)
			var d := v.length() + _rng.randf_range(-0.7, 0.7) - float(coast[0]) * sin(int(coast[1]) * atan2(z, x) + float(coast[2]))
			if d > ISLAND_R:
				continue
			var ph := 0
			for pk in peaks:
				var pd: float = v.distance_to(pk[0]) + _rng.randf_range(-0.4, 0.4)
				if pd < float(pk[1]):
					ph = maxi(ph, ceili(float(pk[2]) * pow(1.0 - pd / float(pk[1]), 0.7)))
			if ph > 0:
				# góra: słupek kamiennych klocków, na szczytach śnieg
				for k in range(-1, ph):
					var c: Color = [Color(0.55, 0.55, 0.57), Color(0.48, 0.48, 0.51), Color(0.60, 0.58, 0.55)][_rng.randi() % 3]
					if cfg.has("peak_colors"):
						c = cfg.peak_colors[_rng.randi() % cfg.peak_colors.size()]
					elif k == ph - 1 and ph >= 6:
						c = Color(0.95, 0.96, 0.98)
					elif k == ph - 1 and ph <= 2:
						c = Color(0.50, 0.56, 0.32)
					cells.append([Vector3(x, -0.5 + k, z), c])
				_rock[Vector2i(x, z)] = true
				continue
			if _in_stream(Vector3(x, 0, z)):
				if cfg.stream.get("frozen", false):
					# cienki lód: równo z ziemią, z jaśniejszymi pęknięciami (nie da się po nim chodzić)
					var ir := _rng.randf()
					cells.append([Vector3(x, -0.62, z), Color(0.50, 0.70, 0.88) if ir < 0.6 else (Color(0.58, 0.77, 0.92) if ir < 0.9 else Color(0.85, 0.93, 1.0))])
				else:
					cells.append([Vector3(x, -1.7, z), Color(0.40, 0.45, 0.38)])
				continue
			if _in_lagoon(v, true):
				# laguna: płytkie, jasne dno z piasku i plamami koralowców (można pływać)
				var depth := clampf((float(cfg.lagoon[1]) - v.distance_to(cfg.lagoon[0])) / 6.0, 0.0, 1.0)
				var floor_c := Color(0.86, 0.84, 0.66).lerp(Color(0.62, 0.78, 0.70), depth)
				cells.append([Vector3(x, -1.3 - depth * 0.6, z), floor_c])
				if _rng.randf() < 0.12:
					var cc: Color = [Color(0.98, 0.45, 0.45), Color(0.98, 0.70, 0.35), Color(0.70, 0.50, 0.90), Color(0.40, 0.80, 0.75)][_rng.randi() % 4]
					lily.append(_decor(Vector3(x + _rng.randf_range(-0.3, 0.3), -1.05 - depth * 0.6, z + _rng.randf_range(-0.3, 0.3)),
						Vector3(0.3, _rng.randf_range(0.2, 0.5), 0.3), _rng.randf_range(0, TAU), cc))
				continue
			var in_pond := false
			for pd in ponds:
				if v.distance_to(pd[0]) < float(pd[1]):
					in_pond = true
			if in_pond:
				# staw: dno pod wodą, brak lądu (można w nim pływać)
				cells.append([Vector3(x, -1.6, z), Color(0.55, 0.50, 0.36)])
				if _rng.randf() < 0.3:
					lily.append(_decor(Vector3(x + _rng.randf_range(-0.3, 0.3), -0.73, z + _rng.randf_range(-0.3, 0.3)),
						Vector3(0.45, 0.04, 0.45), _rng.randf_range(0, TAU), Color(0.30, 0.65, 0.28)))
					if _rng.randf() < 0.4:
						lily.append(_decor(Vector3(x, -0.68, z), Vector3(0.15, 0.1, 0.15), 0.0, Color(1.0, 0.75, 0.85)))
				continue
			var grass := d < ISLAND_R - float(cfg.sand_band)
			if cfg.has("lagoon") and v.distance_to(cfg.lagoon[0]) < float(cfg.lagoon[1]) + 2.2:
				grass = false   # piaszczysty brzeg laguny
			var top: Color
			var side: Color
			if grass:
				top = cfg.grass[0] if _rng.randf() < 0.7 else cfg.grass[1]
				side = cfg.get("side", Color(0.55, 0.42, 0.28))
			elif cfg.has("shore"):
				top = cfg.shore[0] if _rng.randf() < 0.7 else cfg.shore[1]
				side = cfg.get("side", Color(0.82, 0.72, 0.48))
			else:
				top = Color(0.94, 0.86, 0.60) if _rng.randf() < 0.7 else Color(0.89, 0.80, 0.53)
				side = Color(0.82, 0.72, 0.48)
			if cfg.has("oasis") and v.distance_to(cfg.oasis[0]) < float(cfg.oasis[1]) + _rng.randf_range(-0.8, 0.8):
				top = Color(0.42, 0.66, 0.30) if _rng.randf() < 0.7 else Color(0.36, 0.60, 0.26)   # zielona oaza
				grass = true
			for rd in cfg.get("roads", []):
				if grass and Geometry2D.get_closest_point_to_segment(v, rd[0], rd[1]).distance_to(v) < 1.3:
					top = Color(0.66, 0.64, 0.60) if (x + z) % 2 == 0 else Color(0.58, 0.56, 0.53)   # bruk
					_path[Vector2i(x, z)] = true
			if cfg.get("path", false) and grass and Geometry2D.get_closest_point_to_segment(v, path_a, path_b).distance_to(v) < 0.75:
				top = Color(0.78, 0.74, 0.64) if _rng.randf() < 0.6 else Color(0.70, 0.66, 0.58)
				_path[Vector2i(x, z)] = true
			cells.append([Vector3(x, -0.5, z), top])
			cells.append([Vector3(x, -1.5, z), side])
			_land[Vector2i(x, z)] = true
			if not grass:
				_sand[Vector2i(x, z)] = true
	_add_multimesh(cells.map(func(c): return [Transform3D(Basis(), c[0]), c[1]]), true)
	if not lily.is_empty():
		_add_multimesh(lily, false)


# Wiele klocków jednym wywołaniem rysowania (szybko na telefonie).
func _add_multimesh(items: Array, shadows: bool, decor := false) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = BoxMesh.new()
	mm.instance_count = items.size()
	for i in items.size():
		mm.set_instance_transform(i, items[i][0])
		mm.set_instance_color(i, items[i][1])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = Gfx.multimesh_mat(decor)
	if not shadows:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _make_water() -> void:
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(170, 170)
	pm.subdivide_width = 120
	pm.subdivide_depth = 120
	water.mesh = pm
	var sh := Shader.new()
	sh.code = WATER_SHADER
	var wm := ShaderMaterial.new()
	wm.shader = sh
	wm.set_shader_parameter("gl_compat", RenderingServer.get_rendering_device() == null)
	wm.set_shader_parameter("island_r", ISLAND_R)
	water.material_override = wm
	water.position.y = -0.75
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)


# Pomost na brzegu i łódź, którą naprawia się po ukończeniu szałasu.
func _make_pier() -> void:
	_pier_dir = _pier_dir.normalized()
	var last := Vector2.ZERO
	for i in range(0, 60):
		var c := (_pier_dir * i).round()
		if _land.has(Vector2i(c)):
			last = _pier_dir * i
	var pier := Node3D.new()
	pier.position = Vector3(last.x, 0, last.y)
	pier.rotation.y = atan2(_pier_dir.x, _pier_dir.y)
	add_child(pier)
	var plank := Color(0.62, 0.44, 0.26)
	var plank2 := Color(0.54, 0.37, 0.21)
	for i in range(0, 10):
		pier.add_child(Vox.cube(plank if i % 2 == 0 else plank2, Vector3(0, -0.12, 0.25 + i * 0.5), Vector3(1.4, 0.2, 0.46)))
	for z in [1.5, 3.0, 4.6]:
		for x in [-0.62, 0.62]:
			pier.add_child(Vox.cube(Color(0.40, 0.27, 0.15), Vector3(x, -0.6, z), Vector3(0.22, 1.2, 0.22)))
	for i in range(1, 6):
		var p := last + _pier_dir * i
		for off in [Vector2.ZERO, Vector2(_pier_dir.y, -_pier_dir.x) * 0.45, Vector2(-_pier_dir.y, _pier_dir.x) * 0.45]:
			var cell := Vector2i((p + off).round())
			if not _land.has(cell):
				_pier_cells[cell] = true
	for cell in _pier_cells:
		_land[cell] = true
	_pier_end = pier.to_global(Vector3(0, 0, 4.4))
	_boat_home = pier.to_global(Vector3(1.75, -0.62, 4.0))
	_boat = Node3D.new()
	_boat.position = _boat_home
	_boat.rotation.y = pier.rotation.y
	add_child(_boat)


func _set_boat(stage: int) -> void:
	var repaired := stage >= 2
	var hull_fixed := stage >= 1
	for c in _boat.get_children():
		c.queue_free()
	var model := Node3D.new()
	_boat.add_child(model)
	var hull := Color(0.50, 0.32, 0.18)
	var hull2 := Color(0.60, 0.40, 0.22)
	model.add_child(Vox.cube(hull, Vector3(0, 0, 0), Vector3(1.2, 0.3, 2.6)))
	model.add_child(Vox.cube(hull2, Vector3(0.65, 0.3, 0), Vector3(0.2, 0.5, 2.6)))
	model.add_child(Vox.cube(hull, Vector3(0, 0.3, -1.35), Vector3(1.3, 0.5, 0.2)))
	if hull_fixed:
		model.add_child(Vox.cube(hull2, Vector3(-0.65, 0.3, 0), Vector3(0.2, 0.5, 2.6)))
		model.add_child(Vox.cube(hull, Vector3(0, 0.3, 1.4), Vector3(1.0, 0.5, 0.3)))
		model.add_child(Vox.cube(hull2, Vector3(0, 0.35, -0.4), Vector3(1.1, 0.1, 0.35)))
		model.add_child(Vox.cube(Color(0.55, 0.55, 0.58), Vector3(0.3, 0.3, -0.95), Vector3(0.3, 0.3, 0.3)))   # kotwica
	if repaired and int(stats.get("big_boat", 0)) > 0:
		# większa łódź (wyspa 8): dłuższy kadłub, kabina, dwa maszty z dużymi żaglami
		for c in model.get_children():
			c.queue_free()
		_big_boat_model(model)
		return
	if repaired:
		model.add_child(Vox.cube(Color(0.45, 0.30, 0.16), Vector3(0, 1.4, 0.3), Vector3(0.14, 2.4, 0.14)))
		model.add_child(Vox.cube(Color(0.97, 0.95, 0.88), Vector3(0.08, 1.55, -0.25), Vector3(0.04, 1.6, 1.0)))
		model.add_child(Vox.cube(Color(0.9, 0.25, 0.2), Vector3(0, 2.7, 0.45), Vector3(0.04, 0.2, 0.35)))
	if not hull_fixed:
		model.add_child(Vox.cube(hull2, Vector3(-0.65, 0.25, -0.7), Vector3(0.2, 0.4, 1.1)))
		model.rotation.z = 0.22
		model.position.y = -0.18
		for p in [Vector3(-1.6, 0.05, 0.8), Vector3(-1.1, 0.05, -1.7)]:
			var plank := Vox.cube(hull2, p, Vector3(0.25, 0.12, 0.9))
			plank.rotation.y = _rng.randf_range(-1, 1)
			_boat.add_child(plank)


func _big_boat_model(model: Node3D, stage := 3) -> void:
	var hull := Color(0.42, 0.26, 0.15)
	var hull2 := Color(0.55, 0.36, 0.20)
	var stripe := Color(0.20, 0.35, 0.60)
	if stage == 0:
		# szkielet: stępka i wręgi
		model.add_child(Vox.cube(hull, Vector3(0, 0, 0), Vector3(0.3, 0.3, 4.4)))
		for z in [-1.6, -0.8, 0.0, 0.8, 1.6]:
			model.add_child(Vox.cube(hull2, Vector3(0, 0.45, z), Vector3(1.8, 0.14, 0.14)))
			for x in [-0.9, 0.9]:
				model.add_child(Vox.cube(hull2, Vector3(x, 0.25, z), Vector3(0.14, 0.6, 0.14)))
		return
	model.add_child(Vox.cube(hull, Vector3(0, 0, 0), Vector3(1.9, 0.4, 4.4)))
	model.add_child(Vox.cube(hull2, Vector3(1.0, 0.4, 0), Vector3(0.2, 0.6, 4.4)))
	model.add_child(Vox.cube(hull2, Vector3(-1.0, 0.4, 0), Vector3(0.2, 0.6, 4.4)))
	model.add_child(Vox.cube(stripe, Vector3(1.11, 0.35, 0), Vector3(0.04, 0.14, 4.4)))
	model.add_child(Vox.cube(stripe, Vector3(-1.11, 0.35, 0), Vector3(0.04, 0.14, 4.4)))
	model.add_child(Vox.cube(hull, Vector3(0, 0.45, 2.3), Vector3(1.6, 0.6, 0.4)))     # dziób
	model.add_child(Vox.cube(hull, Vector3(0, 0.45, -2.3), Vector3(2.0, 0.6, 0.3)))    # rufa
	model.add_child(Vox.cube(hull2, Vector3(0, 0.8, -1.4), Vector3(1.4, 0.8, 1.1)))    # kabina
	model.add_child(Vox.cube(Color(0.70, 0.92, 0.98), Vector3(0.71, 0.9, -1.4), Vector3(0.04, 0.3, 0.5)))
	if stage < 2:
		return
	for mz in [0.9, -0.4]:
		model.add_child(Vox.cube(Color(0.40, 0.27, 0.15), Vector3(0, 2.0, mz), Vector3(0.16, 3.6 if mz > 0 else 3.0, 0.16)))
	if stage < 3:
		return
	model.add_child(Vox.cube(Color(0.97, 0.95, 0.88), Vector3(0.1, 2.3, 0.9), Vector3(0.05, 2.4, 1.6)))
	model.add_child(Vox.cube(Color(0.97, 0.95, 0.88), Vector3(0.1, 2.0, -0.4), Vector3(0.05, 1.8, 1.2)))
	model.add_child(Vox.cube(Color(0.9, 0.25, 0.2), Vector3(0, 3.95, 0.9), Vector3(0.04, 0.24, 0.5)))


# Większa łódź budowana na pochylni stoczni (wyspa 8).
var _bigboat: Node3D
func _bigboat_node() -> Node3D:
	if _bigboat == null:
		_bigboat = Node3D.new()
		_bigboat.position = sites["shipyard"].position + Vector3(0, 0.9, 0)
		add_child(_bigboat)
	return _bigboat


func _set_bigboat(stage: int) -> void:
	var n := _bigboat_node()
	for c in n.get_children():
		c.queue_free()
	if stage >= 3 or not sites["shipyard"].is_complete():
		return   # gotowa łódź stoi przy pomoście; przed stocznią pochylnia jest pusta
	var model := Node3D.new()
	n.add_child(model)
	_big_boat_model(model, stage)


# Warsztat stolarski (wyspa 2): przed budową kupka bali, potem stół z piłą i stosem desek.
func _set_workbench(stage: int) -> void:
	for c in _workbench.get_children():
		c.queue_free()
	var wood := Color(0.62, 0.44, 0.26)
	var dark := Color(0.45, 0.30, 0.17)
	if stage < 1:
		for i in 3:
			var log := Vox.cube(Color(0.55, 0.36, 0.20), Vector3(0, 0.22 + i * 0.32, -0.4 + i * 0.3), Vector3(1.6, 0.3, 0.3))
			_workbench.add_child(log)
		for p in [Vector3(-1, 0.3, -1), Vector3(1, 0.3, -1), Vector3(-1, 0.3, 1), Vector3(1, 0.3, 1)]:
			_workbench.add_child(Vox.cube(Color(0.95, 0.9, 0.7), p, Vector3(0.08, 0.6, 0.08)))
		return
	_workbench.add_child(Vox.cube(wood, Vector3(0, 0.85, 0), Vector3(1.8, 0.14, 0.9)))
	for p in [Vector3(-0.8, 0.4, -0.35), Vector3(0.8, 0.4, -0.35), Vector3(-0.8, 0.4, 0.35), Vector3(0.8, 0.4, 0.35)]:
		_workbench.add_child(Vox.cube(dark, p, Vector3(0.14, 0.8, 0.14)))
	_workbench.add_child(Vox.cube(Color(0.75, 0.75, 0.78), Vector3(0.2, 1.05, 0), Vector3(0.9, 0.28, 0.03)))   # piła
	_workbench.add_child(Vox.cube(dark, Vector3(-0.35, 1.05, 0), Vector3(0.22, 0.14, 0.08)))
	for i in 4:
		_workbench.add_child(Vox.cube(Color(0.80, 0.60, 0.38), Vector3(1.35, 0.1 + i * 0.13, 0.6), Vector3(0.5, 0.12, 1.2)))
	_make_tag(_workbench, Vector3(0, 2.6, 0), "Warsztat stolarski", "1 drewno = 1 deska")


# Lekki podpis nad budynkiem: nazwa i (dla budynków, które coś robią) mniejsza linijka z przepisem.
func _make_tag(parent: Node3D, pos: Vector3, title: String, sub := "") -> Node3D:
	var tag := Node3D.new()
	tag.name = "Podpis"
	tag.position = pos
	parent.add_child(tag)
	var l := Label3D.new()
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.text = title
	l.font_size = 46
	l.pixel_size = 0.016
	l.modulate = Color(1, 1, 1, 0.88)
	l.outline_size = 16
	l.outline_modulate = Color(0.04, 0.06, 0.10, 0.75)
	l.no_depth_test = true   # zawsze na wierzchu (drzewa za budynkiem go nie zasłaniają)
	l.render_priority = 120
	l.outline_render_priority = 119
	tag.add_child(l)
	if sub != "":
		var l2 := Label3D.new()
		l2.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l2.text = sub
		l2.font_size = 34
		l2.pixel_size = 0.016
		l2.modulate = Color(1.0, 0.88, 0.45, 0.95)
		l2.outline_size = 18
		l2.outline_modulate = Color(0.04, 0.06, 0.10, 0.9)
		l2.position = Vector3(0, -0.72, 0)
		l2.no_depth_test = true
		l2.render_priority = 120
		l2.outline_render_priority = 119
		tag.add_child(l2)
	return tag


# Podpisy nad ukończonymi budowlami (stacje przetwórcze dostają też przepis).
func _label_site(id: String, animate := false) -> void:
	var bs: Node3D = sites[id]
	if not bs.is_complete() or bs.has_node("Podpis"):
		return
	var sub := ""
	for st in stations():
		if st.site == id:
			sub = recipe_text(st)
	var top: float = maxf(bs.built_top, 2.0) + (1.2 if sub != "" else 0.8)
	var tag := _make_tag(bs, Vector3(0, top, 0), bs.project_name, sub)
	if animate:
		tag.scale = Vector3(0.1, 0.1, 0.1)
		create_tween().tween_property(tag, "scale", Vector3.ONE, 0.5).set_delay(1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Stolarz: mieszkaniec Zielonej Doliny po ukończeniu domu.
func _spawn_npc(animate: bool) -> void:
	if _npc:
		return
	var pos := Vector3.ZERO
	match island:
		2: pos = _wb_pos + Vector3(-1.4, 0, 1.0)
		3: pos = sites["hut"].position + Vector3(2.6, 0, 3.4)
		4: pos = sites["forge"].position + Vector3(-1.0, 0, 3.3)
		5: pos = sites["mill"].position + Vector3(-1.2, 0, 3.6)
		6: pos = sites["hut"].position + Vector3(2.8, 0, 2.8)
		7: pos = sites["lighthouse"].position + Vector3(-2.8, 0, 3.0)
		8: pos = sites["shipyard"].position + Vector3(-4.2, 0, 2.0)
		9: pos = sites["palace"].position + Vector3(-3.0, 0, sites["palace"].half_ext.y + 2.0)
		10: pos = sites["hall"].position + Vector3(2.5, 0, sites["hall"].half_ext.y + 1.8)
	_npc = npc_model(island)
	_npc.position = pos
	_npc.rotation.y = 0.8
	add_child(_npc)
	if island == 3:
		# nagroda Zielarki: surowce na tej wyspie odrastają 2× szybciej
		for r in resources:
			r.respawn_time *= 0.5
	if animate:
		_npc.scale = Vector3(0.1, 0.1, 0.1)
		create_tween().tween_property(_npc, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


const NPC_NAMES := {2: "Stolarz", 3: "Zielarka", 4: "Kowal", 5: "Młynarz", 6: "Rybaczka", 7: "Latarnik",
	8: "Żaglomistrz", 9: "Kupiec", 10: "Burmistrz"}


# Wygląd mieszkańca wyspy (numer wyspy = która postać), z podpisem nad głową.
# Kolor ubrania (rękawy) każdej postaci.
const NPC_SLEEVES := {3: Color(0.48, 0.30, 0.58), 4: Color(0.50, 0.50, 0.54), 5: Color(0.95, 0.94, 0.90), 6: Color(0.95, 0.95, 0.98),
	7: Color(0.16, 0.22, 0.40), 8: Color(0.95, 0.95, 0.95), 9: Color(0.92, 0.55, 0.15), 10: Color(0.50, 0.12, 0.25)}


func npc_model(kind: int, with_tag := true) -> Node3D:
	Vox.textured = false
	var n := Node3D.new()
	var skin := Color(0.95, 0.76, 0.6)
	var legs := Color(0.3, 0.3, 0.38)
	n.add_child(Vox.cube(legs, Vector3(-0.13, 0.28, 0), Vector3(0.22, 0.56, 0.24)))
	n.add_child(Vox.cube(legs, Vector3(0.13, 0.28, 0), Vector3(0.22, 0.56, 0.24)))
	match kind:
		3:
			# Zielarka: fioletowa suknia, zielony kaptur, koszyk z ziołami
			n.add_child(Vox.cube(Color(0.48, 0.30, 0.58), Vector3(0, 0.75, 0), Vector3(0.66, 0.9, 0.46)))
			n.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.46, 0.46, 0.46)))
			n.add_child(Vox.cube(Color(0.25, 0.48, 0.28), Vector3(0, 1.6, -0.04), Vector3(0.54, 0.3, 0.54)))
			n.add_child(Vox.cube(Color(0.25, 0.48, 0.28), Vector3(0, 1.3, -0.24), Vector3(0.54, 0.5, 0.08)))
			n.add_child(Vox.cube(Color(0.62, 0.45, 0.25), Vector3(0.42, 0.7, 0.1), Vector3(0.3, 0.22, 0.3)))
			n.add_child(Vox.cube(Color(0.62, 0.42, 0.75), Vector3(0.42, 0.86, 0.1), Vector3(0.22, 0.1, 0.22)))
		4:
			# Kowal: szara koszula, skórzany fartuch, czarna broda, młot
			n.add_child(Vox.cube(Color(0.50, 0.50, 0.54), Vector3(0, 0.86, 0), Vector3(0.64, 0.62, 0.38)))
			n.add_child(Vox.cube(Color(0.36, 0.22, 0.13), Vector3(0, 0.72, 0.2), Vector3(0.56, 0.6, 0.04)))
			n.add_child(Vox.cube(skin.darkened(0.08), Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.12, 0.10, 0.10), Vector3(0, 1.26, 0.2), Vector3(0.44, 0.26, 0.12)))
			n.add_child(Vox.cube(Color(0.12, 0.10, 0.10), Vector3(0, 1.68, -0.02), Vector3(0.5, 0.1, 0.5)))
			n.add_child(Vox.cube(Color(0.40, 0.27, 0.15), Vector3(0.42, 0.75, 0.1), Vector3(0.08, 0.6, 0.08)))
			n.add_child(Vox.cube(Color(0.40, 0.42, 0.46), Vector3(0.42, 1.08, 0.1), Vector3(0.22, 0.16, 0.3)))
		5:
			# Młynarz: biała koszula przyprószona mąką, płaska czapka, worek mąki
			n.add_child(Vox.cube(Color(0.95, 0.94, 0.90), Vector3(0, 0.86, 0), Vector3(0.62, 0.62, 0.38)))
			n.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.85, 0.82, 0.75), Vector3(0, 1.28, 0.2), Vector3(0.40, 0.16, 0.10)))
			n.add_child(Vox.cube(Color(0.88, 0.86, 0.80), Vector3(0, 1.70, 0.04), Vector3(0.56, 0.12, 0.62)))
			n.add_child(Vox.cube(Color(0.92, 0.90, 0.82), Vector3(0.44, 0.75, 0.0), Vector3(0.32, 0.46, 0.32)))
		6:
			# Rybaczka: koszula w niebieskie pasy, żółty kapelusz, wędka
			n.add_child(Vox.cube(Color(0.95, 0.95, 0.98), Vector3(0, 0.86, 0), Vector3(0.6, 0.62, 0.36)))
			for y in [0.72, 0.96]:
				n.add_child(Vox.cube(Color(0.25, 0.45, 0.80), Vector3(0, y, 0), Vector3(0.62, 0.1, 0.38)))
			n.add_child(Vox.cube(skin.darkened(0.05), Vector3(0, 1.42, 0), Vector3(0.46, 0.46, 0.46)))
			n.add_child(Vox.cube(Color(0.95, 0.80, 0.20), Vector3(0, 1.70, 0), Vector3(0.70, 0.08, 0.70)))
			n.add_child(Vox.cube(Color(0.95, 0.80, 0.20), Vector3(0, 1.80, 0), Vector3(0.40, 0.16, 0.40)))
			n.add_child(Vox.cube(Color(0.40, 0.27, 0.15), Vector3(0.40, 1.3, 0.3), Vector3(0.06, 1.6, 0.06)))
		7:
			# Latarnik: granatowy płaszcz, czapka z daszkiem, siwa broda, latarka
			n.add_child(Vox.cube(Color(0.16, 0.22, 0.40), Vector3(0, 0.8, 0), Vector3(0.66, 0.8, 0.42)))
			n.add_child(Vox.cube(Color(0.85, 0.70, 0.25), Vector3(0, 0.95, 0.22), Vector3(0.08, 0.5, 0.02)))
			n.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.88, 0.88, 0.86), Vector3(0, 1.26, 0.2), Vector3(0.44, 0.24, 0.12)))
			n.add_child(Vox.cube(Color(0.12, 0.16, 0.30), Vector3(0, 1.70, 0), Vector3(0.52, 0.16, 0.52)))
			n.add_child(Vox.cube(Color(0.10, 0.10, 0.12), Vector3(0, 1.64, 0.3), Vector3(0.46, 0.05, 0.2)))
			n.add_child(Vox.cube(Color(1.0, 0.85, 0.40), Vector3(0.44, 0.75, 0.1), Vector3(0.2, 0.26, 0.2)))
		8:
			# Żaglomistrz: koszula w paski, czerwona chusta, zwój płótna
			n.add_child(Vox.cube(Color(0.95, 0.95, 0.95), Vector3(0, 0.86, 0), Vector3(0.6, 0.62, 0.36)))
			for y in [0.70, 0.86, 1.02]:
				n.add_child(Vox.cube(Color(0.20, 0.35, 0.65), Vector3(0, y, 0), Vector3(0.62, 0.06, 0.38)))
			n.add_child(Vox.cube(skin.darkened(0.1), Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.85, 0.20, 0.20), Vector3(0, 1.68, 0), Vector3(0.52, 0.14, 0.52)))
			n.add_child(Vox.cube(Color(0.94, 0.90, 0.80), Vector3(0.42, 0.85, 0.0), Vector3(0.26, 0.26, 0.6)))
		9:
			# Kupiec: szata w kolorze szafranu, turban z klejnotem, sakiewka złota
			n.add_child(Vox.cube(Color(0.92, 0.55, 0.15), Vector3(0, 0.75, 0), Vector3(0.68, 0.9, 0.46)))
			n.add_child(Vox.cube(Color(0.55, 0.20, 0.45), Vector3(0, 0.85, 0.24), Vector3(0.14, 0.7, 0.02)))
			n.add_child(Vox.cube(skin.darkened(0.15), Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.20, 0.14, 0.10), Vector3(0, 1.27, 0.2), Vector3(0.36, 0.2, 0.12)))
			n.add_child(Vox.cube(Color(0.96, 0.94, 0.88), Vector3(0, 1.74, 0), Vector3(0.58, 0.26, 0.58)))
			n.add_child(Vox.cube(Color(0.30, 0.75, 0.95), Vector3(0, 1.76, 0.3), Vector3(0.12, 0.12, 0.04)))
			n.add_child(Vox.cube(Color(1.0, 0.82, 0.25), Vector3(0.42, 0.7, 0.12), Vector3(0.22, 0.24, 0.22)))
		10:
			# Burmistrz: purpurowy płaszcz, złoty łańcuch, czarny cylinder
			n.add_child(Vox.cube(Color(0.50, 0.12, 0.25), Vector3(0, 0.8, 0), Vector3(0.68, 0.84, 0.44)))
			n.add_child(Vox.cube(Color(1.0, 0.82, 0.25), Vector3(0, 1.02, 0.23), Vector3(0.40, 0.08, 0.02)))
			n.add_child(Vox.cube(Color(1.0, 0.82, 0.25), Vector3(0, 0.9, 0.235), Vector3(0.12, 0.12, 0.02)))
			n.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.55, 0.50, 0.48), Vector3(0, 1.3, 0.2), Vector3(0.40, 0.12, 0.1)))
			n.add_child(Vox.cube(Color(0.08, 0.08, 0.10), Vector3(0, 1.80, 0), Vector3(0.40, 0.34, 0.40)))
			n.add_child(Vox.cube(Color(0.08, 0.08, 0.10), Vector3(0, 1.66, 0), Vector3(0.60, 0.05, 0.60)))
		_:
			# Stolarz: zielona koszula, fartuch, ruda broda, czerwona czapka
			n.add_child(Vox.cube(Color(0.25, 0.55, 0.30), Vector3(0, 0.86, 0), Vector3(0.58, 0.62, 0.36)))
			n.add_child(Vox.cube(Color(0.55, 0.38, 0.22), Vector3(0, 0.75, 0.19), Vector3(0.5, 0.45, 0.04)))
			n.add_child(Vox.cube(skin, Vector3(0, 1.42, 0), Vector3(0.48, 0.48, 0.48)))
			n.add_child(Vox.cube(Color(0.55, 0.32, 0.15), Vector3(0, 1.28, 0.2), Vector3(0.42, 0.22, 0.12)))
			n.add_child(Vox.cube(Color(0.85, 0.2, 0.2), Vector3(0, 1.72, 0), Vector3(0.52, 0.14, 0.52)))
	var face_skin: Color = skin.darkened(0.15) if kind == 9 else (skin.darkened(0.08) if kind == 4 else skin)
	for ex in [-0.1, 0.1]:
		n.add_child(Vox.cube(Color(0.98, 0.98, 0.98), Vector3(ex, 1.48, 0.243), Vector3(0.11, 0.09, 0.02)))
		n.add_child(Vox.cube(Color(0.1, 0.1, 0.1), Vector3(ex + 0.015, 1.475, 0.25), Vector3(0.06, 0.07, 0.02)))
	n.add_child(Vox.cube(face_skin.darkened(0.07), Vector3(0, 1.41, 0.255), Vector3(0.06, 0.08, 0.04)))
	if not kind in [4, 7, 9, 10] and kind > 2:
		n.add_child(Vox.cube(Color(0.55, 0.25, 0.22), Vector3(0, 1.33, 0.243), Vector3(0.12, 0.03, 0.02)))
	# ręce w rękawach i dłonie, buty
	var sleeve: Color = NPC_SLEEVES.get(kind, Color(0.25, 0.55, 0.30))
	for sx in [-1, 1]:
		var shoulder_x: float = 0.4 if kind in [3, 7, 9, 10] else 0.37
		if sx == 1 and kind in [3, 4, 5, 7, 8, 9]:
			# prawa ręka trzyma rzecz (koszyk, młot, worek...): krótsza, wysunięta do przodu
			n.add_child(Vox.cube(sleeve, Vector3(shoulder_x, 1.0, 0.06), Vector3(0.17, 0.3, 0.2)))
			n.add_child(Vox.cube(face_skin, Vector3(shoulder_x, 0.84, 0.1), Vector3(0.15, 0.12, 0.16)))
		else:
			n.add_child(Vox.cube(sleeve, Vector3(shoulder_x * sx, 0.93, 0), Vector3(0.17, 0.42, 0.2)))
			n.add_child(Vox.cube(face_skin, Vector3(shoulder_x * sx, 0.67, 0), Vector3(0.15, 0.13, 0.16)))
	for lx in [-0.13, 0.13]:
		n.add_child(Vox.cube(Color(0.30, 0.19, 0.11), Vector3(lx, 0.07, 0.03), Vector3(0.24, 0.14, 0.3)))
	Vox.textured = true
	if with_tag:
		var tag := Label3D.new()
		tag.text = NPC_NAMES.get(kind, "Stolarz")
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size = 40
		tag.pixel_size = 0.013
		tag.outline_size = 18
		tag.outline_modulate = Color(0.04, 0.06, 0.10, 0.95)
		tag.position = Vector3(0, 2.15, 0)
		n.add_child(tag)
	return n


func _make_resources() -> void:
	var sp: Vector3 = cfg.get("start_pos", Vector3(0, 0, 4))
	var taken := [Vector2(sp.x, sp.z)]
	for id in sites:
		taken.append(Vector2(sites[id].position.x, sites[id].position.z))
	for i in range(-3, 1):
		taken.append(Vector2(_pier_end.x, _pier_end.z) - _pier_dir * (5 + i))
	if _wb_pos != Vector3.INF:
		taken.append(Vector2(_wb_pos.x, _wb_pos.z))
	taken.append(Vector2(chest_pos.x, chest_pos.z))
	var plan: Array = cfg.resources
	for entry in plan:
		var placed := 0
		var reg0: String = entry[2] if entry.size() > 2 else ""
		if reg0.begins_with("lagoon"):
			_place_in_lagoon(entry, taken)
			continue
		var tries := 0
		while placed < entry[1] and tries < 2000:
			tries += 1
			var p := Vector2(_rng.randf_range(-ISLAND_R, ISLAND_R), _rng.randf_range(-ISLAND_R, ISLAND_R)).round()
			if p.length() > ISLAND_R - 1.8 or not _land.has(Vector2i(p)) or _pier_cells.has(Vector2i(p)):
				continue
			if _near_any_site(Vector3(p.x, 0, p.y), 1.8):
				continue
			var region: String = entry[2] if entry.size() > 2 else ""
			if region.begins_with("@"):
				var lid := region.substr(1)
				if not sites.has(lid) or p.distance_to(Vector2(sites[lid].position.x, sites[lid].position.z)) > 9.0:
					continue
			if region == "sand" and not _sand.has(Vector2i(p)):
				continue
			if region == "cliff" and not _near_rock(Vector2i(p), 2):
				continue
			if region in ["north", "south"] and cfg.has("stream"):
				var north := _north_of_stream(Vector3(p.x, 0, p.y))
				if (entry[2] == "north") != north:
					continue
			if cfg.has("stream") and absf(p.y - _stream_z(p.x)) < float(cfg.stream.half_width) + 1.2:
				continue
			# wolne miejsce wokół warsztatu (ze Stolarzem) i skrzynki
			if _wb_pos != Vector3.INF:
				if p.distance_to(Vector2(_wb_pos.x, _wb_pos.z)) < 5.5:
					continue
				# pas między warsztatem a kamerą (kamera patrzy od strony +Z): nic, co by go zasłaniało
				if absf(p.x - _wb_pos.x) < 3.5 and p.y > _wb_pos.z - 1.0 and p.y < _wb_pos.z + 9.0:
					continue
			if p.distance_to(Vector2(chest_pos.x, chest_pos.z)) < 2.6:
				continue
			var ok := true
			for q in taken:
				if p.distance_to(q) < 2.1:
					ok = false
					break
			if not ok:
				continue
			taken.append(p)
			placed += 1
			_spawn_resource(entry[0], Vector3(p.x, 0, p.y))
			if region.begins_with("@"):
				_lock_node(resources[-1], region.substr(1))
		if placed < entry[1]:
			push_warning("Za mało miejsca na %s: %d/%d" % [entry[0], placed, entry[1]])
	_make_sea_plants(taken)


# Wodorosty w morzu wokół wyspy: dają liście, więc pływanie się opłaca.
# Część rośnie dalej, niż sięga podstawowy zasięg pływania (trzeba ulepszyć płetwy).
func _make_sea_plants(taken: Array) -> void:
	var pier_angle := atan2(_pier_dir.y, _pier_dir.x)
	var placed := 0
	var tries := 0
	while placed < 9 and tries < 600:
		tries += 1
		var ang := _rng.randf_range(0, TAU)
		if absf(angle_difference(ang, pier_angle)) < 0.45:
			continue
		var dist := ISLAND_R + (_rng.randf_range(1.2, 2.8) if placed < 6 else _rng.randf_range(3.6, 5.6))
		var p := Vector2(cos(ang), sin(ang)) * dist
		if _land.has(Vector2i(p.round())):
			continue
		var ok := true
		for q in taken:
			if p.distance_to(q) < 2.6:
				ok = false
				break
		if not ok:
			continue
		taken.append(p)
		placed += 1
		_spawn_resource("kelp", Vector3(p.x, 0, p.y))


func _lock_node(n: Node3D, lid: String) -> void:
	n.set_locked(true)
	if not _locked_nodes.has(lid):
		_locked_nodes[lid] = []
	_locked_nodes[lid].append(n)


# Surowce w wodzie laguny: "lagoon" = płycizna przy brzegu, "lagoon_deep" = środek (z „@id” = zablokowane do zbudowania id).
func _place_in_lagoon(entry: Array, taken: Array) -> void:
	var parts: PackedStringArray = str(entry[2]).split("@")
	var deep: bool = parts[0] == "lagoon_deep"
	var c: Vector2 = cfg.lagoon[0]
	var r: float = float(cfg.lagoon[1])
	var placed := 0
	var tries := 0
	while placed < int(entry[1]) and tries < 2000:
		tries += 1
		var ang := _rng.randf_range(0, TAU)
		var dist := _rng.randf_range(1.0, r - 6.0) if deep else _rng.randf_range(r - 4.5, r - 1.8)
		var p := (c + Vector2(cos(ang), sin(ang)) * dist).round()
		if _land.has(Vector2i(p)):
			continue
		var ok := true
		for q in taken:
			if p.distance_to(q) < 2.6:
				ok = false
				break
		if not ok or _near_any_site(Vector3(p.x, 0, p.y), 2.0):
			continue
		taken.append(p)
		placed += 1
		_spawn_resource(entry[0], Vector3(p.x, 0, p.y))
		if parts.size() > 1:
			_lock_node(resources[-1], parts[1])


func _spawn_resource(kind: String, pos: Vector3) -> void:
	var node := ResourceNode.new()
	var visual := Node3D.new()
	var on_sand := _sand.has(Vector2i(roundi(pos.x), roundi(pos.z)))
	match kind:
		"tree":
			if (on_sand and island == 1) or island == 6 or island == 9:
				_build_palm(visual)
				node.setup("drewno", 4, visual, 0.6, Color(0.62, 0.48, 0.30), 1.3)
			elif island == 10:
				# dąb królewski: większy, z gęstą koroną
				_build_oak(visual)
				visual.scale = Vector3(1.25, 1.25, 1.25)
				node.setup("drewno", 4, visual, 0.8, Color(0.48, 0.32, 0.18), 1.4)
			elif island == 8:
				_build_bent_pine(visual)
				node.setup("drewno", 4, visual, 0.7, Color(0.46, 0.32, 0.20), 1.3)
				node.canopy = Vector2(3.0, 1.6)
			elif island == 7:
				_build_spruce(visual, true)
				node.setup("drewno", 4, visual, 0.7, Color(0.45, 0.30, 0.18), 1.3)
			elif island == 5:
				_build_willow(visual)
				node.setup("drewno", 4, visual, 0.7, Color(0.42, 0.34, 0.22), 1.3)
				node.canopy = Vector2(2.9, 1.5)
			elif island == 4:
				if _rng.randf() < 0.6:
					_build_spruce(visual)
					node.setup("drewno", 4, visual, 0.7, Color(0.45, 0.30, 0.18), 1.3)
				else:
					_build_oak(visual)
					node.setup("drewno", 4, visual, 0.7, Color(0.48, 0.32, 0.18), 1.3)
			elif island == 3:
				if _rng.randf() < 0.55:
					_build_spruce(visual)
					node.setup("drewno", 4, visual, 0.7, Color(0.45, 0.30, 0.18), 1.3)
				else:
					_build_mossy_oak(visual)
					node.setup("drewno", 4, visual, 0.7, Color(0.40, 0.28, 0.16), 1.3)
			elif island == 2:
				if _rng.randf() < 0.5:
					_build_birch(visual)
					node.setup("drewno", 4, visual, 0.6, Color(0.90, 0.88, 0.82), 1.3)
				else:
					_build_spruce(visual)
					node.setup("drewno", 4, visual, 0.7, Color(0.45, 0.30, 0.18), 1.3)
			else:
				_build_oak(visual)
				node.setup("drewno", 4, visual, 0.7, Color(0.50, 0.33, 0.19), 1.3)
		"rock":
			var g1 := Color(0.58, 0.58, 0.60)
			var g2 := Color(0.48, 0.48, 0.52)
			visual.add_child(Vox.cube(g1, Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 1.0)))
			visual.add_child(Vox.cube(g2, Vector3(0.35, 1.05, 0.1), Vector3(0.7, 0.5, 0.7)))
			visual.add_child(Vox.cube(g2, Vector3(-0.55, 0.25, 0.35), Vector3(0.5, 0.5, 0.5)))
			if island == 9:
				# piaskowiec: warstwowe, ciepło-żółte bloki
				for c in visual.get_children():
					c.queue_free()
				for k in 3:
					visual.add_child(Vox.cube(Color(0.92, 0.74, 0.48) if k % 2 == 0 else Color(0.84, 0.64, 0.40), Vector3(0.08 * k, 0.25 + k * 0.42, 0), Vector3(1.3 - k * 0.25, 0.42, 1.1 - k * 0.2)))
				node.setup("piaskowiec", 4, visual, 0.8, Color(0.84, 0.66, 0.42), 1.9)
			elif island == 8:
				# łupek: płaskie, ciemnoniebieskie warstwy
				for c in visual.get_children():
					c.queue_free()
				for k in 4:
					visual.add_child(Vox.cube(Color(0.36, 0.40, 0.48) if k % 2 == 0 else Color(0.30, 0.34, 0.42), Vector3(0.1 * (k % 2), 0.15 + k * 0.28, 0.05 * k), Vector3(1.3 - k * 0.2, 0.26, 1.1 - k * 0.15)))
				node.setup("lupek", 4, visual, 0.8, Color(0.32, 0.36, 0.44), 1.9)
			elif island == 7:
				# granit: różowawy, nakrapiany, z czapą śniegu
				for c in visual.get_children():
					c.queue_free()
				visual.add_child(Vox.cube(Color(0.68, 0.58, 0.58), Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 1.0)))
				visual.add_child(Vox.cube(Color(0.60, 0.52, 0.54), Vector3(0.35, 1.05, 0.1), Vector3(0.7, 0.5, 0.7)))
				visual.add_child(Vox.cube(Color(0.20, 0.18, 0.20), Vector3(0.61, 0.5, 0.2), Vector3(0.1, 0.12, 0.1)))
				visual.add_child(Vox.cube(Color(0.95, 0.95, 0.95), Vector3(-0.3, 0.7, 0.51), Vector3(0.12, 0.1, 0.1)))
				visual.add_child(Vox.cube(Color(0.96, 0.98, 1.0), Vector3(0.35, 1.34, 0.1), Vector3(0.74, 0.1, 0.74)))
				node.setup("granit", 4, visual, 0.8, Color(0.60, 0.52, 0.54), 1.9)
				node.hits_per_unit = 2   # twardy: 2 uderzenia na sztukę
			else:
				node.setup("kamien", 4, visual, 0.8, Color(0.5, 0.5, 0.53), 1.9)
		"bush":
			var b1 := Color(0.22, 0.52, 0.22)
			visual.add_child(Vox.cube(b1, Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 1.1)))
			visual.add_child(Vox.cube(b1.lightened(0.15), Vector3(0.1, 0.95, -0.1), Vector3(0.7, 0.5, 0.7)))
			for berry in [Vector3(0.45, 0.6, 0.45), Vector3(-0.4, 0.75, 0.3), Vector3(0.2, 1.15, 0.2)]:
				visual.add_child(Vox.cube(Color(0.85, 0.2, 0.25), berry, Vector3(0.18, 0.18, 0.18)))
			if island == 7:
				visual.add_child(Vox.cube(Color(0.96, 0.98, 1.0), Vector3(0.1, 1.24, -0.1), Vector3(0.6, 0.1, 0.6)))   # śnieg
			node.setup("liscie", 3, visual, 0.7, Color(0.35, 0.28, 0.16), 1.7)
		"ore":
			# złoże rudy żelaza: skała z rdzawymi żyłami (kilof)
			visual.add_child(Vox.cube(Color(0.50, 0.48, 0.47), Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 1.1)))
			visual.add_child(Vox.cube(Color(0.44, 0.42, 0.42), Vector3(-0.2, 1.15, 0.1), Vector3(0.7, 0.4, 0.7)))
			for d in [Vector3(0.61, 0.5, 0.1), Vector3(-0.3, 0.7, 0.56), Vector3(0.2, 0.3, 0.56), Vector3(0.0, 1.36, 0.0)]:
				visual.add_child(Vox.cube(Color(0.72, 0.40, 0.24), d, Vector3(0.24, 0.2, 0.24)))
			node.setup("ruda", 4, visual, 0.8, Color(0.45, 0.42, 0.40), 1.9)
		"coal":
			# złoże węgla: niska ciemna skała z czarnymi grudami (kilof)
			visual.add_child(Vox.cube(Color(0.40, 0.40, 0.42), Vector3(0, 0.4, 0), Vector3(1.2, 0.8, 1.0)))
			for d in [Vector3(0.3, 0.85, 0.2), Vector3(-0.35, 0.6, 0.5), Vector3(0.5, 0.5, -0.3), Vector3(-0.2, 0.9, -0.2)]:
				visual.add_child(Vox.cube(Color(0.10, 0.10, 0.12), d, Vector3(0.3, 0.26, 0.3)))
			node.setup("wegiel", 4, visual, 0.8, Color(0.30, 0.30, 0.32), 1.7)
		"gold":
			# żyła złota: skała piaskowca z błyszczącymi grudkami (kilof)
			visual.add_child(Vox.cube(Color(0.80, 0.64, 0.42), Vector3(0, 0.45, 0), Vector3(1.2, 0.9, 1.0)))
			for d in [Vector3(0.61, 0.5, 0.1), Vector3(-0.2, 0.92, 0.2), Vector3(0.2, 0.3, 0.51), Vector3(-0.45, 0.4, -0.3)]:
				visual.add_child(Vox.cube(Color(1.0, 0.84, 0.25), d, Vector3(0.2, 0.18, 0.2)))
			node.setup("zloto", 3, visual, 0.8, Color(0.75, 0.60, 0.40), 1.8)
		"gem":
			# klejnoty: ciemna skała z wystającymi, kolorowymi kryształami (kilof, 2 uderzenia, rzadkie)
			visual.add_child(Vox.cube(Color(0.40, 0.36, 0.38), Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 1.0)))
			var gcols := [Color(0.30, 0.80, 0.95), Color(0.85, 0.20, 0.40), Color(0.40, 0.90, 0.50)]
			for k in 4:
				var g := Vox.cube(gcols[k % 3], Vector3(_rng.randf_range(-0.35, 0.35), 0.9 + k * 0.05, _rng.randf_range(-0.3, 0.3)), Vector3(0.18, 0.5, 0.18))
				g.rotation.z = _rng.randf_range(-0.4, 0.4)
				visual.add_child(g)
			node.setup("klejnoty", 2, visual, 0.75, Color(0.36, 0.32, 0.34), 3.0)
			node.hits_per_unit = 2
		"marble":
			# marmur: białe bloki z szarymi żyłkami (kilof, 2 uderzenia)
			visual.add_child(Vox.cube(Color(0.95, 0.94, 0.92), Vector3(0, 0.5, 0), Vector3(1.2, 1.0, 1.1)))
			visual.add_child(Vox.cube(Color(0.88, 0.87, 0.86), Vector3(0.25, 1.15, -0.1), Vector3(0.7, 0.5, 0.7)))
			for d in [Vector3(0.61, 0.6, 0.0), Vector3(-0.1, 0.4, 0.56), Vector3(0.3, 0.8, 0.56)]:
				visual.add_child(Vox.cube(Color(0.60, 0.60, 0.64), d, Vector3(0.06, 0.5, 0.06)))
			node.setup("marmur", 4, visual, 0.8, Color(0.85, 0.84, 0.82), 2.0)
			node.hits_per_unit = 2
		"nest":
			# gniazdo mewy przy klifie: wieniec z gałązek, jajka i białe pióra (nóż)
			var tw1 := Color(0.55, 0.42, 0.26)
			for a in 8:
				var ang := a * TAU / 8.0
				visual.add_child(Vox.cube(tw1 if a % 2 == 0 else tw1.darkened(0.15), Vector3(cos(ang) * 0.4, 0.15, sin(ang) * 0.4), Vector3(0.3, 0.22, 0.3)))
			visual.add_child(Vox.cube(Color(0.90, 0.88, 0.80), Vector3(0.05, 0.22, 0.0), Vector3(0.18, 0.22, 0.16)))
			visual.add_child(Vox.cube(Color(0.80, 0.85, 0.75), Vector3(-0.15, 0.2, 0.12), Vector3(0.16, 0.2, 0.14)))
			for f in [Vector3(0.45, 0.4, -0.2), Vector3(-0.3, 0.45, -0.35), Vector3(0.2, 0.5, 0.4)]:
				var fe := Vox.cube(Color(0.98, 0.98, 0.96), f, Vector3(0.07, 0.38, 0.12))
				fe.rotation.z = 0.5
				visual.add_child(fe)
			node.setup("piora", 3, visual, 0.6, Color(0.50, 0.40, 0.25), 1.4)
		"ice":
			# bryły lodu: półprzezroczyste, błękitne kostki (kilof)
			var ic := Color(0.70, 0.88, 1.0, 0.85)
			visual.add_child(Vox.cube(ic, Vector3(0, 0.45, 0), Vector3(1.1, 0.9, 1.0)))
			visual.add_child(Vox.cube(Color(0.82, 0.94, 1.0, 0.85), Vector3(-0.3, 1.1, 0.1), Vector3(0.6, 0.6, 0.6)))
			visual.add_child(Vox.cube(Color(0.60, 0.80, 0.98, 0.85), Vector3(0.45, 0.3, 0.4), Vector3(0.45, 0.6, 0.45)))
			node.setup("lod", 4, visual, 0.75, Color(0.65, 0.80, 0.92), 1.7)
		"coral":
			# koralowiec w płytkiej wodzie: rozgałęzione kolorowe klocki wystające nad wodę (kilof)
			var cc: Color = [Color(0.98, 0.45, 0.45), Color(0.98, 0.62, 0.30), Color(0.78, 0.45, 0.88)][_rng.randi() % 3]
			visual.add_child(Vox.cube(cc.darkened(0.2), Vector3(0, -1.0, 0), Vector3(1.0, 0.6, 1.0)))
			for b in [Vector3(0.25, -0.4, 0.1), Vector3(-0.3, -0.5, -0.2), Vector3(0.0, -0.2, -0.3), Vector3(-0.1, 0.0, 0.25), Vector3(0.35, -0.1, -0.25)]:
				visual.add_child(Vox.cube(cc if b.y > -0.3 else cc.darkened(0.1), b, Vector3(0.22, 0.6, 0.22)))
			node.setup("koral", 4, visual, 0.7, Color(0.80, 0.70, 0.60), 1.6)
			node._stump.position.y = -0.9
		"oyster":
			# ostrygi na dnie laguny, jedna uchylona z perłą (nóż, tylko z maską)
			for i in 3:
				var o := Vector3(_rng.randf_range(-0.4, 0.4), -1.35, _rng.randf_range(-0.4, 0.4))
				visual.add_child(Vox.cube(Color(0.55, 0.55, 0.60), o, Vector3(0.42, 0.14, 0.34)))
				visual.add_child(Vox.cube(Color(0.70, 0.68, 0.72), o + Vector3(0, 0.12, -0.08), Vector3(0.40, 0.08, 0.26)))
			visual.add_child(Vox.cube(Color(0.95, 0.95, 1.0), Vector3(0, -1.18, 0), Vector3(0.14, 0.14, 0.14)))
			visual.add_child(Vox.cube(Color(1, 1, 1, 0.5), Vector3(0, -0.72, 0), Vector3(0.5, 0.04, 0.5)))   # bąbelki na powierzchni
			node.setup("perly", 2, visual, 0.6, Color(0.50, 0.55, 0.58), 1.8)
			node._stump.position.y = -1.3
		"shell":
			# muszle na plaży: kilka białych i różowych muszelek (nóż)
			for i in 5:
				var o := Vector3(_rng.randf_range(-0.45, 0.45), 0.08, _rng.randf_range(-0.45, 0.45))
				visual.add_child(Vox.cube([Color(0.98, 0.92, 0.85), Color(1.0, 0.78, 0.75), Color(0.95, 0.85, 0.65)][i % 3], o, Vector3(0.24, 0.14, 0.2)))
			visual.add_child(Vox.cube(Color(0.96, 0.70, 0.55), Vector3(0.1, 0.2, 0.0), Vector3(0.34, 0.26, 0.28)))   # duża muszla
			node.setup("muszle", 3, visual, 0.55, Color(0.90, 0.82, 0.62), 1.0)
		"reed":
			# trzcina: gęsta kępa wysokich, płowych łodyg z brązowymi pałkami (nóż)
			for i in 9:
				var o := Vector3(_rng.randf_range(-0.45, 0.45), 0, _rng.randf_range(-0.45, 0.45))
				var h := _rng.randf_range(1.2, 1.9)
				visual.add_child(Vox.cube(Color(0.72, 0.68, 0.38) if i % 2 == 0 else Color(0.58, 0.62, 0.32), o + Vector3(0, h / 2.0, 0), Vector3(0.08, h, 0.08)))
				if i % 3 == 0:
					visual.add_child(Vox.cube(Color(0.42, 0.26, 0.14), o + Vector3(0, h - 0.1, 0), Vector3(0.14, 0.34, 0.14)))
			node.setup("trzcina", 3, visual, 0.6, Color(0.50, 0.46, 0.28), 2.2)
		"sand":
			# piasek: niski, jasnożółty kopczyk (łopata)
			visual.add_child(Vox.cube(Color(0.93, 0.84, 0.55), Vector3(0, 0.25, 0), Vector3(1.4, 0.5, 1.2)))
			visual.add_child(Vox.cube(Color(0.97, 0.90, 0.64), Vector3(0.1, 0.6, -0.05), Vector3(0.8, 0.3, 0.7)))
			visual.add_child(Vox.cube(Color(0.86, 0.76, 0.48), Vector3(-0.5, 0.15, 0.45), Vector3(0.4, 0.3, 0.4)))
			node.setup("piasek", 4, visual, 0.75, Color(0.80, 0.72, 0.48), 1.3)
		"resin_pine":
			# stary, złamany pień bez korony, oblany bursztynową żywicą, z wiaderkiem (nóż)
			var bark := Color(0.36, 0.30, 0.26)
			var amber := Color(1.0, 0.62, 0.10)
			visual.add_child(Vox.cube(bark, Vector3(0, 0.9, 0), Vector3(0.9, 1.8, 0.9)))
			visual.add_child(Vox.cube(bark.darkened(0.15), Vector3(0.2, 1.95, 0.15), Vector3(0.4, 0.3, 0.4)))   # poszarpany wierzch
			visual.add_child(Vox.cube(bark.darkened(0.15), Vector3(-0.25, 1.9, -0.2), Vector3(0.3, 0.2, 0.3)))
			for d in [Vector3(0.46, 1.3, 0.1), Vector3(-0.1, 1.0, 0.46), Vector3(0.2, 0.55, 0.46), Vector3(-0.46, 1.5, -0.1), Vector3(0.0, 1.75, 0.46)]:
				visual.add_child(Vox.cube(amber, d, Vector3(0.24, 0.34, 0.24)))
			visual.add_child(Vox.cube(amber.lightened(0.2), Vector3(0.0, 1.45, 0.47), Vector3(0.14, 0.5, 0.1)))   # spływająca strużka
			visual.add_child(Vox.cube(Color(0.55, 0.40, 0.25), Vector3(0.75, 0.2, 0.55), Vector3(0.36, 0.4, 0.36)))   # wiaderko
			visual.add_child(Vox.cube(amber, Vector3(0.75, 0.38, 0.55), Vector3(0.28, 0.06, 0.28)))
			node.setup("zywica", 4, visual, 0.7, Color(0.36, 0.30, 0.26), 2.4)
		"mushroom":
			# kępa grzybów (nóż)
			for i in 4:
				var o := Vector3(_rng.randf_range(-0.45, 0.45), 0, _rng.randf_range(-0.45, 0.45))
				var h := _rng.randf_range(0.25, 0.55)
				visual.add_child(Vox.cube(Color(0.95, 0.92, 0.85), o + Vector3(0, h / 2.0, 0), Vector3(0.14, h, 0.14)))
				var cap := Color(0.82, 0.22, 0.18) if i % 2 == 0 else Color(0.62, 0.40, 0.22)
				visual.add_child(Vox.cube(cap, o + Vector3(0, h + 0.06, 0), Vector3(0.42, 0.14, 0.42)))
			node.setup("grzyby", 3, visual, 0.6, Color(0.35, 0.26, 0.16), 1.2)
		"herb":
			# zioła: cienkie srebrzystozielone łodyżki z fioletowymi kłosami (jak lawenda), bez zielonej kępy (nóż)
			visual.add_child(Vox.cube(Color(0.36, 0.26, 0.16), Vector3(0, 0.04, 0), Vector3(0.9, 0.08, 0.9)))
			for i in 7:
				var o := Vector3(_rng.randf_range(-0.36, 0.36), 0, _rng.randf_range(-0.36, 0.36))
				var h := _rng.randf_range(0.5, 0.95)
				visual.add_child(Vox.cube(Color(0.62, 0.72, 0.55), o + Vector3(0, h / 2.0, 0), Vector3(0.07, h, 0.07)))
				visual.add_child(Vox.cube(Color(0.60, 0.36, 0.82) if i % 3 != 0 else Color(0.78, 0.60, 0.95), o + Vector3(0, h + 0.1, 0), Vector3(0.15, 0.26, 0.15)))
			node.setup("ziola", 3, visual, 0.55, Color(0.30, 0.40, 0.22), 1.2)
		"big_tree":
			# wielki dąb: wolniej się go ścina, ale każde uderzenie daje 4 drewna
			_build_big_oak(visual)
			node.setup("drewno", 3, visual, 1.1, Color(0.45, 0.30, 0.17), 1.8)
			node.yield_amount = 4
			node.slow = 1.6
			node.respawn_time = 80.0 * respawn_mult()
			node.canopy = Vector2(5.0, 2.3)
			node._stump.scale = Vector3(2.0, 1.4, 2.0)
		"big_rock":
			# wielki głaz: wolniej się go rozbija, ale każde uderzenie daje 4 kamienie
			var g1 := Color(0.56, 0.56, 0.58)
			var g2 := Color(0.46, 0.46, 0.50)
			visual.add_child(Vox.cube(g1, Vector3(0, 0.7, 0), Vector3(2.0, 1.4, 1.7)))
			visual.add_child(Vox.cube(g2, Vector3(0.4, 1.6, 0.1), Vector3(1.2, 0.7, 1.1)))
			visual.add_child(Vox.cube(g2, Vector3(-0.9, 0.35, 0.6), Vector3(0.8, 0.7, 0.8)))
			visual.add_child(Vox.cube(Color(0.96, 0.98, 1.0) if island == 7 else Color(0.40, 0.55, 0.30), Vector3(-0.3, 1.45, -0.3), Vector3(0.9, 0.12, 0.7)))   # mech / śnieg
			node.setup({7: "granit", 8: "lupek", 9: "piaskowiec"}.get(island, "kamien"), 3, visual, 1.15, Color(0.48, 0.48, 0.52), 2.4)
			if island == 7:
				node.hits_per_unit = 2
			node.yield_amount = 4
			node.slow = 1.6
			node.respawn_time = 80.0 * respawn_mult()
			node._stump.scale = Vector3(2.4, 1.2, 2.2)
		"clay":
			# glina: pomarańczowo-brązowy kopiec (łopata)
			var c1 := Color(0.74, 0.46, 0.32)
			var c2 := Color(0.64, 0.38, 0.26)
			visual.add_child(Vox.cube(c1, Vector3(0, 0.3, 0), Vector3(1.3, 0.6, 1.1)))
			visual.add_child(Vox.cube(c2, Vector3(-0.2, 0.75, 0.1), Vector3(0.8, 0.35, 0.7)))
			visual.add_child(Vox.cube(c2, Vector3(0.5, 0.2, -0.45), Vector3(0.45, 0.4, 0.45)))
			visual.add_child(Vox.cube(Color(0.85, 0.6, 0.45), Vector3(0.1, 0.95, -0.05), Vector3(0.4, 0.15, 0.35)))
			node.setup("glina", 4, visual, 0.75, Color(0.55, 0.35, 0.24), 1.5)
		"flax":
			# len: kępa cienkich łodyg z niebieskimi kwiatkami (nóż)
			for i in 7:
				var o := Vector3(_rng.randf_range(-0.4, 0.4), 0, _rng.randf_range(-0.4, 0.4))
				var h := _rng.randf_range(0.8, 1.2)
				visual.add_child(Vox.cube(Color(0.45, 0.62, 0.28), o + Vector3(0, h / 2.0, 0), Vector3(0.07, h, 0.07)))
				visual.add_child(Vox.cube(Color(0.45, 0.60, 0.95), o + Vector3(0, h + 0.05, 0), Vector3(0.16, 0.1, 0.16)))
			node.setup("len", 3, visual, 0.55, Color(0.55, 0.50, 0.30), 1.6)
		"kelp":
			var k1 := Color(0.20, 0.45, 0.22)
			var k2 := Color(0.32, 0.52, 0.18)
			for s in [Vector3(0, 0, 0), Vector3(0.35, 0, 0.2), Vector3(-0.3, 0, 0.25), Vector3(0.1, 0, -0.35)]:
				var h := _rng.randf_range(1.6, 2.4)
				for i in int(h / 0.4):
					var sway := sin(i * 0.9 + s.x * 5.0) * 0.08
					visual.add_child(Vox.cube(k1 if i % 2 == 0 else k2, s + Vector3(sway, -1.7 + i * 0.4, 0), Vector3(0.16, 0.42, 0.16)))
			for pad in [Vector3(0.45, -0.66, -0.3), Vector3(-0.5, -0.66, -0.2), Vector3(0.0, -0.66, 0.5)]:
				visual.add_child(Vox.cube(Color(0.30, 0.62, 0.25), pad, Vector3(0.5, 0.06, 0.5)))
			visual.add_child(Vox.cube(Color(0.95, 0.85, 0.3), Vector3(0.45, -0.6, -0.3), Vector3(0.14, 0.1, 0.14)))
			node.setup("liscie", 3, visual, 0.6, Color(0.20, 0.40, 0.20), 0.9)
			node._stump.position.y = -0.68
	node.position = pos
	node.rotation.y = _rng.randf_range(0, TAU)
	add_child(node)
	resources.append(node)


func _build_oak(visual: Node3D) -> void:
	var trunk := Color(0.50, 0.33, 0.19)
	for y in 3:
		visual.add_child(Vox.cube(trunk, Vector3(0, 0.5 + y, 0), Vector3(0.6, 1, 0.6)))
	var leaf := Color(0.28, 0.60, 0.25, 0.8)
	var leaf2 := Color(0.33, 0.68, 0.28, 0.8)
	for off in [Vector3(0, 3.3, 0), Vector3(0.9, 3.0, 0), Vector3(-0.9, 3.0, 0), Vector3(0, 3.0, 0.9), Vector3(0, 3.0, -0.9), Vector3(0, 4.1, 0)]:
		visual.add_child(Vox.cube(leaf if off.y > 3.2 else leaf2, off, Vector3(1.1, 0.9, 1.1)))


# Wielki dąb: gruby pień 2x2, szeroka korona.
func _build_big_oak(visual: Node3D) -> void:
	var trunk := Color(0.45, 0.30, 0.17)
	var trunk2 := Color(0.40, 0.26, 0.15)
	for y in 4:
		visual.add_child(Vox.cube(trunk if y % 2 == 0 else trunk2, Vector3(0, 0.5 + y, 0), Vector3(1.1, 1.0, 1.1)))
	for r in [Vector3(0.7, 0.2, 0), Vector3(-0.7, 0.2, 0.1), Vector3(0, 0.2, 0.7)]:
		visual.add_child(Vox.cube(trunk2, r, Vector3(0.5, 0.4, 0.5)))   # korzenie
	var leaf := Color(0.22, 0.52, 0.22, 0.82)
	var leaf2 := Color(0.28, 0.60, 0.26, 0.82)
	for off in [Vector3(0, 4.6, 0), Vector3(1.3, 4.3, 0.2), Vector3(-1.3, 4.3, -0.2), Vector3(0.2, 4.3, 1.3),
			Vector3(-0.2, 4.3, -1.3), Vector3(0.8, 5.4, 0.6), Vector3(-0.7, 5.5, -0.5), Vector3(0, 6.1, 0)]:
		visual.add_child(Vox.cube(leaf if off.y > 5.0 else leaf2, off, Vector3(1.6, 1.3, 1.6)))


# Omszały dąb (wyspa 3): ciemniejsza korona z jaśniejszymi plamami mchu.
func _build_mossy_oak(visual: Node3D) -> void:
	for y in 3:
		visual.add_child(Vox.cube(Color(0.40, 0.28, 0.16), Vector3(0, 0.5 + y, 0), Vector3(0.65, 1, 0.65)))
	visual.add_child(Vox.cube(Color(0.42, 0.58, 0.30), Vector3(0.2, 0.4, 0.34), Vector3(0.4, 0.5, 0.04)))
	var leaf := Color(0.20, 0.44, 0.22, 0.82)
	var leaf2 := Color(0.26, 0.52, 0.26, 0.82)
	for off in [Vector3(0, 3.4, 0), Vector3(0.9, 3.1, 0.1), Vector3(-0.9, 3.1, -0.1), Vector3(0.1, 3.1, 0.9), Vector3(0, 4.2, 0)]:
		visual.add_child(Vox.cube(leaf if off.y > 3.3 else leaf2, off, Vector3(1.2, 0.95, 1.2)))


# Sosna wygięta przez wiatr (wyspa 8): pochylony pień i korona zepchnięta w jedną stronę.
func _build_bent_pine(visual: Node3D) -> void:
	var bark := Color(0.46, 0.32, 0.20)
	for i in 4:
		visual.add_child(Vox.cube(bark, Vector3(0.18 * i, 0.45 + i * 0.75, 0), Vector3(0.42, 0.8, 0.42)))
	var g1 := Color(0.22, 0.46, 0.28, 0.85)
	var g2 := Color(0.26, 0.52, 0.30, 0.85)
	visual.add_child(Vox.cube(g1, Vector3(0.9, 3.2, 0), Vector3(2.4, 0.7, 1.5)))
	visual.add_child(Vox.cube(g2, Vector3(1.3, 3.7, 0.1), Vector3(1.6, 0.5, 1.1)))
	visual.add_child(Vox.cube(g2, Vector3(0.2, 2.8, -0.1), Vector3(1.0, 0.4, 1.0)))


# Wierzba płacząca (wyspa 5): krępy pień, szeroka korona i zwisające gałązki.
func _build_willow(visual: Node3D) -> void:
	var bark := Color(0.42, 0.34, 0.22)
	for y in 2:
		visual.add_child(Vox.cube(bark, Vector3(0, 0.5 + y, 0), Vector3(0.7, 1, 0.7)))
	visual.add_child(Vox.cube(bark, Vector3(0.35, 2.3, 0.1), Vector3(0.4, 0.6, 0.4)))
	var leaf := Color(0.50, 0.68, 0.32, 0.82)
	var leaf2 := Color(0.44, 0.62, 0.28, 0.82)
	visual.add_child(Vox.cube(leaf, Vector3(0, 2.9, 0), Vector3(2.4, 0.7, 2.4)))
	visual.add_child(Vox.cube(leaf2, Vector3(0, 3.4, 0), Vector3(1.4, 0.5, 1.4)))
	for a in 8:
		var ang := a * TAU / 8.0
		var o := Vector3(cos(ang) * 1.05, 0, sin(ang) * 1.05)
		var h := 1.2 + (a % 3) * 0.25
		visual.add_child(Vox.cube(leaf2 if a % 2 == 0 else leaf, o + Vector3(0, 2.6 - h / 2.0, 0), Vector3(0.35, h, 0.35)))


# Brzoza (wyspa 2): biały pień w czarne kreski, jasna korona.
func _build_birch(visual: Node3D) -> void:
	for y in 4:
		visual.add_child(Vox.cube(Color(0.93, 0.92, 0.88), Vector3(0, 0.5 + y, 0), Vector3(0.45, 1, 0.45)))
		visual.add_child(Vox.cube(Color(0.15, 0.15, 0.15), Vector3(0, 0.75 + y, 0.23), Vector3(0.2, 0.08, 0.02)))
	var leaf := Color(0.55, 0.80, 0.35, 0.8)
	var leaf2 := Color(0.48, 0.74, 0.30, 0.8)
	for off in [Vector3(0, 4.0, 0), Vector3(0.7, 3.5, 0.2), Vector3(-0.6, 3.6, -0.2), Vector3(0.1, 3.4, 0.7), Vector3(-0.1, 4.7, 0)]:
		visual.add_child(Vox.cube(leaf if off.y > 3.8 else leaf2, off, Vector3(0.95, 0.85, 0.95)))


# Świerk (wyspa 2): ciemnozielony stożek z warstw.
func _build_spruce(visual: Node3D, snowy := false) -> void:
	visual.add_child(Vox.cube(Color(0.42, 0.28, 0.16), Vector3(0, 0.6, 0), Vector3(0.45, 1.2, 0.45)))
	var g1 := Color(0.16, 0.42, 0.24, 0.85)
	var g2 := Color(0.20, 0.48, 0.28, 0.85)
	for i in 4:
		var w := 2.0 - i * 0.45
		visual.add_child(Vox.cube(g1 if i % 2 == 0 else g2, Vector3(0, 1.4 + i * 0.85, 0), Vector3(w, 0.8, w)))
		if snowy:
			# śnieg na gałęziach
			visual.add_child(Vox.cube(Color(0.96, 0.98, 1.0), Vector3(0, 1.4 + i * 0.85 + 0.42, 0), Vector3(w * 0.85, 0.12, w * 0.85)))
	visual.add_child(Vox.cube(Color(0.96, 0.98, 1.0) if snowy else g2, Vector3(0, 4.9, 0), Vector3(0.35, 0.5, 0.35)))


func _build_palm(visual: Node3D) -> void:
	var trunk := Color(0.66, 0.52, 0.33)
	var trunk2 := Color(0.58, 0.45, 0.28)
	for i in 5:
		visual.add_child(Vox.cube(trunk if i % 2 == 0 else trunk2, Vector3(0.09 * i * i * 0.5, 0.4 + 0.8 * i, 0), Vector3(0.42, 0.8, 0.42)))
	var top := Vector3(0.72, 4.0, 0)
	var frond := Color(0.30, 0.66, 0.26, 0.82)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		visual.add_child(Vox.cube(frond, top + d * 0.75 + Vector3(0, 0.05, 0), Vector3(0.5, 0.18, 0.5) + d.abs() * 0.7))
		visual.add_child(Vox.cube(frond, top + d * 1.45 - Vector3(0, 0.3, 0), Vector3(0.4, 0.18, 0.4) + d.abs() * 0.3))
	visual.add_child(Vox.cube(frond, top + Vector3(0, 0.25, 0), Vector3(0.7, 0.3, 0.7)))
	for c in [Vector3(0.22, -0.3, 0.18), Vector3(-0.2, -0.32, -0.1)]:
		visual.add_child(Vox.cube(Color(0.40, 0.27, 0.14), top + c, Vector3(0.24, 0.24, 0.24)))


# Drobne detale: kępki trawy, kwiaty, grzyby, muszle, rozgwiazdy, kamyki, wyrzucone drewno.
func _make_decor() -> void:
	var items := []
	var dr := RandomNumberGenerator.new()   # osobne losowanie dla nowych drobiazgów (reszta wyspy bez zmian)
	dr.seed = island * 7919 + 13
	var flowers := [Color(1.0, 0.85, 0.2), Color(1, 1, 1), Color(1.0, 0.55, 0.75), Color(0.7, 0.5, 1.0), Color(1.0, 0.35, 0.3)]
	for cell in _land.keys():
		if _pier_cells.has(cell) or _path.has(cell):
			continue
		var p := Vector3(cell.x, 0, cell.y)
		if _near_any_site(p, 0.9):
			continue
		if _wb_pos != Vector3.INF and Vector2(p.x - _wb_pos.x, p.z - _wb_pos.z).length() < 2.8:
			continue
		if _near_resource(p, 1.0):
			continue
		var r := _rng.randf()
		var o := Vector3(_rng.randf_range(-0.35, 0.35), 0, _rng.randf_range(-0.35, 0.35))
		var rot := _rng.randf_range(0, TAU)
		if cfg.get("marsh", false) and _near_water_cell(cell) and r < 0.55:
			# pałki wodne na brzegu stawów i rzeki
			for k in 3:
				var h := _rng.randf_range(0.6, 1.1)
				var bo := Vector3(_rng.randf_range(-0.2, 0.2), 0, _rng.randf_range(-0.2, 0.2))
				items.append(_decor(p + o + bo, Vector3(0.07, h, 0.07), rot, Color(0.50, 0.62, 0.30)))
				if k == 0:
					items.append(_decor(p + o + bo + Vector3(0, h - 0.15, 0), Vector3(0.12, 0.28, 0.12), rot, Color(0.42, 0.26, 0.14)))
			continue
		if island == 9 and not _path.has(cell):
			if r < 0.02:
				# kaktus
				var h := _rng.randf_range(0.9, 1.6)
				items.append(_decor(p + o + Vector3(0, h / 2.0, 0), Vector3(0.28, h, 0.28), rot, Color(0.30, 0.55, 0.30)))
				items.append(_decor(p + o + Vector3(0.28, h * 0.55, 0), Vector3(0.26, 0.18, 0.2), rot, Color(0.30, 0.55, 0.30)))
				items.append(_decor(p + o + Vector3(0.36, h * 0.7, 0), Vector3(0.18, 0.4, 0.18), rot, Color(0.34, 0.60, 0.32)))
			elif r < 0.05:
				items.append(_decor(p + o, Vector3(0.5, 0.12, 0.3), rot, Color(0.96, 0.86, 0.60)))   # zmarszczki piasku
			elif r < 0.06:
				items.append(_decor(p + o, Vector3(0.3, 0.2, 0.3), rot, Color(0.55, 0.48, 0.30)))   # suchy krzaczek
			continue
		if cfg.get("snow", false):
			# śnieg: zaspy, kamyki, suche źdźbła
			if r < 0.07:
				items.append(_decor(p + o, Vector3(0.6, 0.18, 0.5), rot, Color(0.98, 0.99, 1.0)))
			elif r < 0.11:
				items.append(_decor(p + o, Vector3(0.22, 0.14, 0.18), rot, Color(0.55, 0.55, 0.60)))
			elif r < 0.16 and not _sand.has(cell):
				for k in 2:
					items.append(_decor(p + o + Vector3(k * 0.1, 0, 0), Vector3(0.06, 0.32, 0.06), rot, Color(0.70, 0.62, 0.42)))
			continue
		if _sand.has(cell):
			if r < 0.05:
				items.append(_decor(p + o, Vector3(0.26, 0.08, 0.2), rot, Color(1.0, 0.78, 0.75)))
			elif r < 0.08:
				items.append(_decor(p + o, Vector3(0.42, 0.06, 0.12), rot, Color(1.0, 0.5, 0.2)))
				items.append(_decor(p + o, Vector3(0.12, 0.06, 0.42), rot, Color(1.0, 0.5, 0.2)))
			elif r < 0.13:
				items.append(_decor(p + o, Vector3(0.22, 0.14, 0.18), rot, Color(0.62, 0.62, 0.64)))
			elif r < 0.15:
				items.append(_decor(p + o, Vector3(0.95, 0.22, 0.24), rot, Color(0.66, 0.56, 0.42)))
			elif r < 0.21:
				# muszelki i drobne kamyki rozsypane po plaży
				for k in dr.randi_range(2, 3):
					var sc: Color = [Color(1.0, 0.92, 0.85), Color(0.95, 0.75, 0.65), Color(0.85, 0.85, 0.82), Color(0.98, 0.86, 0.60)][dr.randi() % 4]
					items.append(_decor(p + o + Vector3(dr.randf_range(-0.3, 0.3), 0, dr.randf_range(-0.3, 0.3)), Vector3(0.09, 0.04, 0.07), dr.randf_range(0, TAU), sc))
			elif r < 0.24 and _near_water_cell(cell):
				# wodorosty wyrzucone na brzeg
				items.append(_decor(p + o, Vector3(0.5, 0.03, 0.14), rot, Color(0.22, 0.42, 0.25)))
				items.append(_decor(p + o + Vector3(0.1, 0, 0.1), Vector3(0.3, 0.03, 0.1), rot + 0.8, Color(0.28, 0.48, 0.24)))
		else:
			if r < 0.32:
				for k in _rng.randi_range(2, 3):
					var h := _rng.randf_range(0.22, 0.42)
					var bo := Vector3(_rng.randf_range(-0.12, 0.12), 0, _rng.randf_range(-0.12, 0.12))
					items.append(_decor(p + o + bo, Vector3(0.08, h, 0.08), rot, Color(0.30, 0.58, 0.22) if k % 2 == 0 else Color(0.36, 0.66, 0.26)))
			elif r < 0.32 + float(cfg.get("flowers", 0.07)):
				items.append(_decor(p + o, Vector3(0.05, 0.3, 0.05), rot, Color(0.3, 0.55, 0.2)))
				items.append(_decor(p + o + Vector3(0, 0.3, 0), Vector3(0.17, 0.12, 0.17), rot, flowers[_rng.randi() % flowers.size()]))
			elif r < 0.41:
				items.append(_decor(p + o, Vector3(0.1, 0.16, 0.1), rot, Color(0.95, 0.92, 0.85)))
				items.append(_decor(p + o + Vector3(0, 0.16, 0), Vector3(0.28, 0.1, 0.28), rot, Color(0.85, 0.2, 0.2)))
				items.append(_decor(p + o + Vector3(0.05, 0.26, 0.04), Vector3(0.06, 0.02, 0.06), rot, Color(1, 1, 1)))
			elif r < 0.46:
				# kamyczki
				for k in dr.randi_range(2, 4):
					var sz := dr.randf_range(0.08, 0.18)
					items.append(_decor(p + o + Vector3(dr.randf_range(-0.25, 0.25), 0, dr.randf_range(-0.25, 0.25)), Vector3(sz, sz * 0.6, sz * 0.8), dr.randf_range(0, TAU), Color(0.60, 0.60, 0.62).lerp(Color(0.72, 0.68, 0.62), dr.randf())))
			elif r < 0.50:
				# koniczyna: płaskie listki przy ziemi
				for k in 4:
					items.append(_decor(p + o + Vector3(dr.randf_range(-0.2, 0.2), 0, dr.randf_range(-0.2, 0.2)), Vector3(0.12, 0.03, 0.12), dr.randf_range(0, TAU), Color(0.26, 0.52, 0.22)))
				if dr.randf() < 0.5:
					items.append(_decor(p + o + Vector3(0, 0.03, 0), Vector3(0.07, 0.06, 0.07), rot, Color(0.98, 0.98, 0.95)))
			elif r < 0.525:
				# krzaczek z jagodami
				items.append(_decor(p + o, Vector3(0.42, 0.3, 0.38), rot, Color(0.24, 0.50, 0.22)))
				items.append(_decor(p + o + Vector3(0.05, 0.3, 0.0), Vector3(0.28, 0.14, 0.26), rot, Color(0.30, 0.58, 0.26)))
				for k in 3:
					items.append(_decor(p + o + Vector3(dr.randf_range(-0.18, 0.18), dr.randf_range(0.12, 0.3), dr.randf_range(-0.16, 0.16)), Vector3(0.06, 0.06, 0.06), rot, Color(0.25, 0.30, 0.85) if island % 2 == 0 else Color(0.9, 0.15, 0.2)))
			elif r < 0.535:
				# zwalony pień z mchem
				items.append(_decor(p + o, Vector3(0.95, 0.24, 0.26), rot, Color(0.52, 0.36, 0.22)))
				items.append(_decor(p + o + Vector3(0, 0.24, 0), Vector3(0.5, 0.04, 0.22), rot, Color(0.34, 0.56, 0.26)))
			elif r < 0.55:
				# kępka grzybków
				for k in 3:
					var mp := p + o + Vector3(dr.randf_range(-0.15, 0.15), 0, dr.randf_range(-0.15, 0.15))
					var hh := dr.randf_range(0.06, 0.12)
					items.append(_decor(mp, Vector3(0.04, hh, 0.04), rot, Color(0.92, 0.88, 0.78)))
					items.append(_decor(mp + Vector3(0, hh, 0), Vector3(0.11, 0.05, 0.11), rot, Color(0.62, 0.42, 0.24)))
	# olbrzymie grzyby: wysoki trzon i szeroki kapelusz (tylko ozdoba)
	var giants := int(cfg.get("giant_mushrooms", 0))
	var tries := 0
	while giants > 0 and tries < 400:
		tries += 1
		var p := Vector3(_rng.randf_range(-ISLAND_R, ISLAND_R), 0, _rng.randf_range(-ISLAND_R, ISLAND_R)).round()
		if not _land.has(Vector2i(int(p.x), int(p.z))) or _near_any_site(p, 2.5) or _near_resource(p, 1.5) or _in_stream(p):
			continue
		if Vector2(p.x, p.z).length() > ISLAND_R - 2.5 or (_wb_pos != Vector3.INF and p.distance_to(_wb_pos) < 4.0):
			continue
		giants -= 1
		var h := _rng.randf_range(2.0, 3.4)
		var rot := _rng.randf_range(0, TAU)
		var cap := Color(0.78, 0.20, 0.18) if _rng.randf() < 0.6 else Color(0.58, 0.36, 0.62)
		items.append(_decor(p, Vector3(0.5, h, 0.5), rot, Color(0.93, 0.90, 0.82)))
		items.append(_decor(p + Vector3(0, h, 0), Vector3(2.0, 0.5, 2.0), rot, cap))
		items.append(_decor(p + Vector3(0, h + 0.5, 0), Vector3(1.2, 0.3, 1.2), rot, cap.lightened(0.1)))
		for k in 3:
			items.append(_decor(p + Vector3(_rng.randf_range(-0.7, 0.7), h + 0.55, _rng.randf_range(-0.7, 0.7)), Vector3(0.18, 0.08, 0.18), rot, Color(0.98, 0.96, 0.92)))
		_giant_mushrooms.append(p)
	_add_multimesh(items, false, true)


# Laguna atolu (wyspa 6). Z noise=true brzeg jest lekko poszarpany (tylko przy budowie terenu).
func _in_lagoon(v: Vector2, noise := false) -> bool:
	if not cfg.has("lagoon"):
		return false
	var r: float = float(cfg.lagoon[1]) + (_rng.randf_range(-0.6, 0.6) + 0.8 * sin(atan2(v.y - cfg.lagoon[0].y, v.x - cfg.lagoon[0].x) * 5.0) if noise else 0.0)
	return v.distance_to(cfg.lagoon[0]) < r


func _near_rock(cell: Vector2i, r: int) -> bool:
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			if _rock.has(cell + Vector2i(dx, dz)):
				return true
	return false


func _near_water_cell(cell: Vector2i) -> bool:
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: Vector2i = cell + d
		if not _land.has(c) and Vector2(c).length() < ISLAND_R - 2.0:
			return true
	return false


func _decor(base: Vector3, size: Vector3, rot: float, color: Color) -> Array:
	var b := Basis(Vector3.UP, rot).scaled(size)
	return [Transform3D(b, base + Vector3(0, size.y / 2.0, 0)), color]


func _near_resource(p: Vector3, d: float) -> bool:
	for r in resources:
		if Vector2(p.x - r.position.x, p.z - r.position.z).length() < r.radius + d:
			return true
	return false


# Podskakująca strzałka pokazuje, dokąd iść.
func _make_arrow() -> void:
	_arrow = Node3D.new()
	var c := Color(1.0, 0.85, 0.15)
	_arrow.add_child(Vox.cube(c, Vector3(0, 0.75, 0), Vector3(0.3, 0.7, 0.3)))
	_arrow.add_child(Vox.cube(c, Vector3(0, 0.3, 0), Vector3(0.9, 0.2, 0.9)))
	_arrow.add_child(Vox.cube(c, Vector3(0, 0.1, 0), Vector3(0.55, 0.2, 0.55)))
	_arrow.add_child(Vox.cube(c, Vector3(0, -0.08, 0), Vector3(0.22, 0.16, 0.22)))
	_arrow.visible = false
	add_child(_arrow)


# ---------- Ulepszenia (używane też przez HUD) ----------

# Koszt k-tego zakupu: surowce z „pasma” (1–3: wyspa 1, 4–6: wyspa 2, 7–10: później),
# rosną z każdym poziomem i nie przekraczają tego, co zmieści plecak na danym etapie.
static func _build_upgrades() -> Array:
	var out := []
	for d in UPGRADE_DEFS:
		var u: Dictionary = d.duplicate(true)
		var costs := []
		for k in range(1, u.values.size()):
			if k == 1 and u.has("first"):
				costs.append(u.first)
				continue
			var band := 0 if k <= 3 else (1 if k <= 6 else 2)
			var band_start: int = [1, 4, 7][band]
			var cap: int = 12 if k <= 3 else (16 if k <= 6 else (22 if k <= 8 else 26))
			var c := {}
			for item in u.bases[band]:
				c[item] = clampi(roundi(float(u.bases[band][item]) * (1.0 + 0.3 * (k - band_start))), 1, cap)
			costs.append(c)
		u["costs"] = costs
		out.append(u)
	return out


# Najwyższy poziom, jaki można teraz kupić (zależy od najdalszej odwiedzonej wyspy).
func level_cap(id: String) -> int:
	var far := 1
	for v in visited:
		far = maxi(far, int(v))
	var caps: Dictionary = HELPER_CAPS if id == "pomocnik" else LEVEL_CAPS
	return int(caps.get(mini(far, 4), 10))


func next_unlock_island(id: String) -> int:
	var caps: Dictionary = HELPER_CAPS if id == "pomocnik" else LEVEL_CAPS
	for isl in [1, 2, 3, 4]:
		if int(caps[isl]) > levels[id]:
			return isl
	return 0


func _upg(id: String) -> Dictionary:
	for u in UPGRADES:
		if u.id == id:
			return u
	return {}


func stat(id: String) -> float:
	var u := _upg(id)
	return float(u.values[clampi(levels[id], 0, u.values.size() - 1)])


func item_capacity() -> int:
	return int(stat("plecak")) + (8 if int(stats.get("keeper", 0)) > 0 else 0)


func can_afford(cost: Dictionary) -> bool:
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			return false
	return true


# Liczba z jednostką; spacja przed jednostką jest twarda (\u00a0), żeby jednostka nie spadała do nowej linii.
func fmt_value(u: Dictionary, v: float, with_unit := true) -> String:
	if u.id == "pomocnik" and v <= 0.0:
		return "brak"
	var n := "%.2f" % v if u.id in ["narzedzia", "buty"] else ("%.1f" % v if u.id in ["pomocnik", "pletwy"] else "%d" % int(v))
	var unit: String = str(u.unit).strip_edges()
	return n + ("\u00a0" + unit if with_unit and unit != "" else "")


func cost_text(cost: Dictionary) -> String:
	var parts := []
	for item in cost:
		parts.append("%s %d" % [ITEM_NAMES[item], cost[item]])
	return ", ".join(parts)


func buy_upgrade(id: String) -> void:
	var u := _upg(id)
	var lvl: int = levels[id]
	if lvl >= u.values.size() - 1 or lvl >= level_cap(id) or not can_afford(u.costs[lvl]):
		return
	for item in u.costs[lvl]:
		inventory[item] -= int(u.costs[lvl][item])
	levels[id] = lvl + 1
	_apply_upgrades()
	stat_add("upgrades")
	if levels[id] >= u.values.size() - 1:
		stat_flag(MAX_FLAGS[id])
	if id == "pomocnik":
		stat_flag("helper")
	sfx.play("upgrade", 0.0)
	player.bounce()
	_warned = ""
	_mark_dirty(true)
	if id == "pomocnik" and levels[id] == 1:
		hud.show_toast("Pomocnik AI zatrudniony!")
	else:
		hud.show_toast("%s: poziom %d/%d!" % [u.name, levels[id], u.values.size() - 1])
	hud.refresh()


func _apply_upgrades() -> void:
	player.set_bag_level(levels.plecak)
	player.set_tool_level(levels.narzedzia)
	if levels.pomocnik > 0 and _helper == null:
		_spawn_helper_and_chest()


# ---------- Osiągnięcia ----------

func stat_add(key: String, n := 1, silent := false) -> void:
	stats[key] = int(stats.get(key, 0)) + n
	_check_achievements(key, silent)


# Ustawia flagę (0/1) bez podwajania, np. "szałas ukończony".
func stat_flag(key: String, silent := false) -> void:
	if int(stats.get(key, 0)) < 1:
		stats[key] = 1
	_check_achievements(key, silent)


func _check_achievements(key: String, silent: bool) -> void:
	for a in ACHIEVEMENTS:
		if a.stat == key and not achievements.has(a.id) and int(stats.get(key, 0)) >= int(a.goal):
			achievements.append(a.id)
			_mark_dirty(true)
			if not silent and hud:
				hud.show_achievement(a.name, a.desc)
				sfx.play("upgrade", 0.0, 0.8)


# Zapisy sprzed osiągnięć: zalicz to, co już zrobione (bez okienek).
func _sync_progress_stats() -> void:
	var s1: Dictionary = island_state.get("1", {})
	if int(s1.get("site_stage", 0)) >= 3:
		stat_flag("shack", true)
	var boat_st: Dictionary = s1.get("small", {}).get("boat", {})
	if int(boat_st.get("stage", 0)) >= 2:
		stat_flag("boat", true)
	if visited.has(2):
		stat_flag("visit2", true)
	if int(island_state.get("2", {}).get("site_stage", 0)) >= 4:
		stat_flag("house", true)
	if levels.pomocnik > 0:
		stat_flag("helper", true)
	for id in MAX_FLAGS:
		if levels[id] >= _upg(id).values.size() - 1:
			stat_flag(MAX_FLAGS[id], true)
	if int(island_state.get("2", {}).get("small", {}).get("workbench", {}).get("stage", 0)) >= 1:
		stat_flag("workbench", true)


# ---------- Pomocnik AI i skrzynka ----------

func _spawn_helper_and_chest() -> void:
	_chest = Node3D.new()
	_chest.position = chest_pos
	_chest.rotation.y = 0.3
	add_child(_chest)
	var wood := Color(0.55, 0.36, 0.20)
	_chest.add_child(Vox.cube(wood, Vector3(0, 0.3, 0), Vector3(1.0, 0.6, 0.7)))
	_chest.add_child(Vox.cube(wood.darkened(0.2), Vector3(0, 0.68, 0), Vector3(1.04, 0.18, 0.74)))
	_chest.add_child(Vox.cube(Color(0.95, 0.78, 0.25), Vector3(0, 0.55, 0.36), Vector3(0.14, 0.18, 0.04)))
	for x in [-0.45, 0.45]:
		_chest.add_child(Vox.cube(Color(0.35, 0.35, 0.38), Vector3(x, 0.4, 0), Vector3(0.06, 0.62, 0.76)))
	_chest_label = Label3D.new()
	_chest_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_chest_label.font_size = 40
	_chest_label.pixel_size = 0.013
	_chest_label.outline_size = 18
	_chest_label.outline_modulate = Color(0.04, 0.06, 0.10, 0.95)
	_chest_label.position = Vector3(0, 1.35, 0)
	_chest.add_child(_chest_label)
	_update_chest_label()
	_helper = Helper.new()
	_helper.main = self
	_helper.position = chest_pos + Vector3(1.0, 0, 0.6)
	add_child(_helper)


func _chest_total() -> int:
	var n := 0
	for k in _state().chest:
		n += int(_state().chest[k])
	return n


func chest_free_space() -> int:
	return CHEST_CAP - _chest_total()


func chest_add(items: Dictionary) -> void:
	var box: Dictionary = _state().chest
	var limits := chest_limits()
	for item in items:
		var lim: int = int(limits.get(item, CHEST_CAP / 3))
		var n: int = mini(mini(int(items[item]), chest_free_space()), lim - int(box.get(item, 0)))
		if n > 0:
			box[item] = int(box.get(item, 0)) + n
	_update_chest_label()
	_pop(_chest, 1.12)
	_mark_dirty()


func _update_chest_label() -> void:
	if _chest_label:
		var n := _chest_total()
		_chest_label.text = "Skrzynka %d/%d" % [n, CHEST_CAP]
		_chest_label.modulate = Color(1, 0.6, 0.5) if n >= CHEST_CAP else Color.WHITE


# Co ma zbierać pomocnik: surowce potrzebne do aktualnego celu (deski = drewno),
# a gdy nic nie trzeba, to dowolne z tej wyspy. Wybiera najbliższe dostępne źródło na lądzie.
func helper_pick_resource(from: Vector3) -> Node3D:
	var limits := chest_limits(from)
	if limits.is_empty():
		return null
	var box: Dictionary = _state().chest
	# Wybierz rodzaj, którego w skrzynce jest najmniej względem jego limitu.
	var best_item := ""
	var best_fill := INF
	for item in limits:
		var fill := float(int(box.get(item, 0))) / float(limits[item])
		if fill < 1.0 and fill < best_fill:
			best_fill = fill
			best_item = item
	if best_item == "":
		return null
	var best: Node3D = null
	var best_d := INF
	for r in resources:
		if r.item != best_item or not r.is_available() or r.position.y < -0.1 or not _on_land(r.position) or r == _work_target:
			continue
		if not reachable(from, r.position):
			continue
		var d := from.distance_to(r.position)
		if d < best_d:
			best_d = d
			best = r
	return best


# Limit miejsca w skrzynce dla każdego rodzaju surowca, żeby nie zapchać jej jednym.
# Surowce potrzebne do aktualnego celu dzielą skrzynkę między siebie; gdy nic nie trzeba,
# miejsce dzieli się po równo na wszystko, co da się zebrać na wyspie.
func chest_limits(from := Vector3.INF) -> Dictionary:
	var available := {}
	for r in resources:
		if not r.locked and r.position.y >= -0.1 and _on_land(r.position) and (from == Vector3.INF or reachable(from, r.position)):
			available[r.item] = true
	var g := current_goal()
	var need: Dictionary = sites[g].remaining() if sites.has(g) else (small_remaining(g) if g != "" else {})
	var wanted := {}
	for item in need:
		var its: Array = [item]
		if item == "deski":
			its = ["drewno"]
		elif not station_for(item).is_empty():
			its = station_for(item)["in"]
		for it in its:
			if available.has(it):
				wanted[it] = true
	var pool: Dictionary = wanted if not wanted.is_empty() else available
	var out := {}
	for item in pool:
		out[item] = maxi(3, CHEST_CAP / maxi(pool.size(), 1))
	return out


func helper_hit_fx(r: Node3D, item: String, at: Vector3) -> void:
	var dist := at.distance_to(player.global_position)
	if dist < 12.0:
		sfx.play(HIT_SOUNDS.get(item, "chop"), 0.15, clampf(0.6 - dist * 0.04, 0.15, 0.6))
	_spawn_chips_to(item, r.global_position + Vector3(0, 1.0, 0), at + Vector3(0, 1.5, 0))


# ---------- Pętla gry ----------

func _process(delta: float) -> void:
	_t += delta
	_boat.position.y = _boat.position.y if _traveling else _boat_home.y + sin(_t * 1.6) * 0.06
	_boat.rotation.z = sin(_t * 1.2) * 0.04
	if _wheel:
		_wheel.rotation.z -= delta * 0.9
	if _lantern_light:
		_lantern_light.light_energy = 1.7 + sin(_t * 2.2) * 0.4
	if not in_title:
		stats["play_time"] = float(stats.get("play_time", 0.0)) + delta
	_update_daylight(delta)
	_update_storm(delta)
	_update_caravan(delta)
	if _beam:
		_beam.rotation.y += delta * 0.8
	if _sails:
		_sails.rotation.z -= delta * 1.1
	for gl in _gulls:
		gl[0].rotation.y += delta * gl[1]
	# pulsująca niebieska poświata planowanych budowli
	Vox.ghost_mat().albedo_color.a = 0.30 + 0.14 * sin(_t * 3.0)
	_update_gondola(delta)
	if in_title:
		_title_camera()
		player.animate(delta, false)
		return
	if _traveling:
		if _wake:
			_wake.position = _boat.position + Vector3(0, -0.55, 0)
		player.position = _boat.position + Vector3(0, 0.25, 0)
		player.animate(delta, false)
		_follow_camera(delta)
		return
	if _riding:
		player.animate(delta, false)
		_follow_camera(delta)
		return

	var input: Vector2 = joystick.get_direction()
	var moving := input.length() > 0.1
	var in_water := not _on_land(player.position)
	player.swimming = in_water
	if in_water and not _was_in_water:
		sfx.play("splash")
		_burst(player.position + Vector3(0, -0.4, 0), Color(0.92, 0.97, 1.0, 0.9), 26, 3.5)
	_was_in_water = in_water
	if _dust:
		_dust.emitting = moving and not in_water and Gfx.high
		_foam.emitting = moving and in_water
	if moving:
		_work_target = null
		var dir := Vector3(input.x, 0, input.y)
		var swim_f: float = 1.0 if int(stats.get("fisher", 0)) > 0 else SWIM_SPEED_FACTOR
		var speed := stat("buty") * (swim_f if in_water else 1.0) * (0.7 if _storm_on else 1.0)
		_move_player(dir * speed * delta)
		player.face_dir(dir)
		player.working = false
		if in_water:
			_swim_sound_cd -= delta
			if _swim_sound_cd <= 0.0:
				_swim_sound_cd = 0.75
				sfx.play("swim", 0.15, 0.7)
	else:
		_auto_actions(delta)
	player.position.y = move_toward(player.position.y, SWIM_Y if in_water else 0.0, delta * 3.0)
	player.animate(delta, moving)
	_update_boat_interaction()
	_update_arrow()
	player.set_xray(_player_hidden())
	_follow_camera(delta)

	_far_warn_cd = maxf(_far_warn_cd - delta, 0.0)
	_place_sound_cd = maxf(_place_sound_cd - delta, 0.0)
	_save_cd -= delta
	if _dirty and _save_cd <= 0.0:
		save_game()


func _follow_camera(delta: float) -> void:
	var z: float = joystick.take_zoom() if joystick else 1.0
	if absf(z - 1.0) > 0.0001:
		zoom = clampf(zoom * z, ZOOM_MIN, ZOOM_MAX)
		settings.zoom = zoom
	var focus := player.position if _cam_focus == Vector3.INF else _cam_focus
	var target := Vector3(focus.x, 0, focus.z) + CAMERA_OFFSET * (zoom if _cam_focus == Vector3.INF else 2.6)
	if _cam_blend < 1.0:
		camera.global_transform = _cam_from.interpolate_with(Transform3D(_cam_follow_basis, target), _cam_blend)
		return
	camera.global_basis = _cam_follow_basis
	camera.position = camera.position.lerp(target, clampf(delta * 6.0, 0.0, 1.0))
	Gfx.focus_miniature(_tilt, camera.position.distance_to(focus))
	if _shake > 0.0:
		_shake = maxf(_shake - delta, 0.0)
		camera.position += Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), 0) * _shake * 0.35


var _walk_acc := 0.0


func _blocked_reason(p: Vector3) -> String:
	if _rock.has(Vector2i(roundi(p.x), roundi(p.z))):
		return ""   # wydma, góra, klif: po prostu nie da się wejść
	if _in_stream(p):
		if cfg.stream.get("frozen", false):
			return "Lód jest za cienki. Przeprawisz się kolejką linową."
		return "Nurt jest za silny. Przejdziesz dopiero po moście."
	if _on_land(p):
		return ""
	if levels.pletwy < _upg("pletwy").values.size() - 1:
		return "Za daleko! Ulepsz płetwy, by pływać dalej."
	return "Dalej jest otwarte morze."


func _move_player(step: Vector3) -> void:
	for axis in [Vector3(step.x, 0, 0), Vector3(0, 0, step.z)]:
		var next: Vector3 = player.position + axis
		if _walkable(next):
			player.position = next
			_walk_acc += axis.length()
		elif _far_warn_cd <= 0.0:
			# powód blokady: o płetwach mówimy tylko na granicy pływania w morzu
			var why := _blocked_reason(next)
			if why != "":
				_far_warn_cd = 5.0
				hud.show_toast(why)
	if _walk_acc >= 10.0:
		stat_add("walked", int(_walk_acc))
		_walk_acc -= int(_walk_acc)
	_push_out_of_obstacles()


func _on_land(p: Vector3) -> bool:
	return _land.has(Vector2i(roundi(p.x), roundi(p.z)))


func _walkable(p: Vector3) -> bool:
	if _rock.has(Vector2i(roundi(p.x), roundi(p.z))):
		return false
	if _in_stream(p) and not _on_bridge(p):
		return false   # nurt strumienia: tylko przez mostek (także w morzu przy ujściu)
	return _on_land(p) or Vector2(p.x, p.z).length() < ISLAND_R + stat("pletwy")


# ---------- Strumień (wyspa 3) ----------

func _stream_z(x: float) -> float:
	var st: Dictionary = cfg.stream
	return float(st.z0) + float(st.amp) * sin(x * float(st.freq))


func _in_stream(p: Vector3) -> bool:
	if not cfg.has("stream"):
		return false
	return absf(p.z - _stream_z(p.x)) < float(cfg.stream.half_width)


# Północny brzeg = za strumieniem (mniejsze z).
func _north_of_stream(p: Vector3) -> bool:
	return cfg.has("stream") and p.z < _stream_z(p.x)


func _bridge_open() -> bool:
	return sites.has("bridge") and sites["bridge"].is_complete()


func _on_bridge(p: Vector3) -> bool:
	if not _bridge_open():
		return false
	var b: Vector3 = sites["bridge"].position
	return absf(p.x - b.x) < 1.4 and absf(p.z - b.z) < sites["bridge"].half_ext.y + 0.1


# Czy z punktu A da się dojść do B (strumień bez mostu dzieli wyspę na dwie części).
func reachable(a: Vector3, b: Vector3) -> bool:
	return not cfg.has("stream") or _bridge_open() or _north_of_stream(a) == _north_of_stream(b)


# Gdy trzeba przejść przez strumień, najpierw idziemy na mostek.
func route_point(from: Vector3, to: Vector3) -> Vector3:
	if not (cfg.has("stream") and _bridge_open() and _north_of_stream(from) != _north_of_stream(to)):
		return to
	var b: Vector3 = sites["bridge"].position
	var south := not _north_of_stream(from)
	var hz: float = sites["bridge"].half_ext.y
	# już na mostku (albo tuż przy nim): idź na drugi koniec, aż za strumień
	if absf(from.x - b.x) < 1.2 and absf(from.z - b.z) < hz + 0.8:
		return b + Vector3(0, 0, -(hz + 0.9) if south else hz + 0.9)
	# najpierw podejdź do wejścia na mostek po swojej stronie
	return b + Vector3(0, 0, hz + 0.2 if south else -(hz + 0.2))


func _push_out_of_obstacles() -> void:
	var pp := push_out_point(Vector2(player.position.x, player.position.z), 0.35, null)
	if _chest and pp.distance_to(Vector2(chest_pos.x, chest_pos.z)) < 0.9:
		var cp := Vector2(chest_pos.x, chest_pos.z)
		pp = cp + (pp - cp).normalized() * 0.9
	player.position = Vector3(pp.x, player.position.y, pp.y)


func is_land(p: Vector3) -> bool:
	return _on_land(p)


# Wypycha punkt (postać, pomocnik) z przeszkód: surowce, plac budowy, warsztat.
func push_out_point(pp: Vector2, body_r: float, ignore: Node3D) -> Vector2:
	for r in resources:
		if not r.is_available() or r == ignore:
			continue
		var rp := Vector2(r.position.x, r.position.z)
		var min_d: float = r.radius + body_r
		var d := pp.distance_to(rp)
		if d < min_d:
			pp = rp + (pp - rp).normalized() * min_d if d > 0.001 else rp + Vector2(min_d, 0)
	for id in sites:
		var bs: Node3D = sites[id]
		if not bs.solid:
			continue    # np. most: po nim się chodzi
		var lx: float = bs.half_ext.x + 0.4
		var lz: float = bs.half_ext.y + 0.4
		var dx: float = pp.x - bs.position.x
		var dz: float = pp.y - bs.position.z
		if absf(dx) < lx and absf(dz) < lz:
			if lx - absf(dx) < lz - absf(dz):
				pp.x = bs.position.x + signf(dx) * lx
			else:
				pp.y = bs.position.z + signf(dz) * lz
	if _workbench:
		var wp := Vector2(_wb_pos.x, _wb_pos.z)
		if pp.distance_to(wp) < 1.25:
			pp = wp + (pp - wp).normalized() * 1.25
	return pp


# Przy budowie, gdy w plecaku nie ma potrzebnego surowca: dymek, czego brakuje i skąd to wziąć.
var _missing_key := ""
func _tell_missing(key: String, rem: Dictionary) -> void:
	if key == _missing_key:
		return
	_missing_key = key
	var parts := []
	for item in rem:
		if inventory[item] > 0:
			continue
		parts.append("%s (%s)" % [ITEM_NAMES[item], where_to_get(item)])
		if parts.size() == 3:
			break
	if not parts.is_empty():
		hud.show_toast("Brakuje: " + ", ".join(parts) + ".")


# Skąd wziąć surowiec: ze skrzynki, ze stacji na tej wyspie, z tej wyspy albo z innej (numer i nazwa).
func where_to_get(item: String) -> String:
	if int(_state().chest.get(item, 0)) > 0:
		return "jest w skrzynce pomocnika"
	var st := station_for(item)
	if not st.is_empty():
		return "zrobisz " + str(st.at)
	if item == "deski" and _workbench:
		return "zrobisz przy warsztacie"
	if cfg.items.has(item):
		return "zbierzesz na tej wyspie"
	var src := source_island(item)
	if src > 0:
		return "wyspa %d · %s" % [src, Islands.ISLANDS[src].name]
	return "zbierz go gdzieś po drodze"


func _auto_actions(delta: float) -> void:
	player.working = false
	_refresh_active_site()   # cel mógł się zmienić (np. po odbudowie łodzi następna jest kuźnia)
	# 1) Przy budowie: wkładaj surowce
	var dx := absf(player.position.x - site.position.x)
	var dz := absf(player.position.z - site.position.z)
	var goal := current_goal()
	var near_site: bool = dx < site.half_ext.x + 1.4 and dz < site.half_ext.y + 1.4
	if not near_site and not (goal != "" and not sites.has(goal) and _near_small(goal)):
		_missing_key = ""
	if near_site and not site.is_complete() and goal != "" and not sites.has(goal) and _warned != "goal_" + goal:
		_warned = "goal_" + goal
		hud.show_toast("Najpierw: %s." % SMALL_PROJECTS[goal].name.to_lower())
	if sites.has(goal) and near_site:
		_deliver_cd -= delta
		if _deliver_cd <= 0.0:
			_deliver_cd = DELIVER_INTERVAL
			var stage_before: int = site.stage
			var item: String = site.deliver_one(inventory)
			if item == "":
				_tell_missing("site_%s_%d" % [goal, site.remaining().size()], site.remaining())
			if item != "":
				player.working = true
				player.work_mode = "throw"
				player.face_point(site.global_position)
				var finished_item: bool = site.stage == stage_before and \
					int(site.delivered.get(item, 0)) >= int(site.stages[site.stage].cost[item])
				_fly_item(item, 1.0, finished_item)
				_warned = ""
				_mark_dirty()
				hud.refresh()
				return
	# 1b) Mały projekt (łódź, warsztat): oddawaj surowce w jego miejscu
	if goal != "" and not sites.has(goal) and _near_small(goal):
		_deliver_cd -= delta
		if _deliver_cd <= 0.0:
			_deliver_cd = DELIVER_INTERVAL
			var res := _small_deliver_one(goal)
			if res.is_empty():
				_tell_missing("small_%s_%d" % [goal, small_remaining(goal).size()], small_remaining(goal))
			if not res.is_empty():
				player.working = true
				player.work_mode = "throw"
				var node := _small_node(goal)
				player.face_point(node.global_position)
				_fly_item(res.item, 1.0, res.item_done, node.global_position + Vector3(0, 0.5, 0), res.stage_done, goal)
				_warned = ""
				_mark_dirty()
				hud.refresh()
				return
	var cap := item_capacity()
	# 1c) Przy skrzynce pomocnika: przenoś surowce do plecaka
	if _chest and Vector2(player.position.x - chest_pos.x, player.position.z - chest_pos.z).length() < 1.9:
		var box: Dictionary = _state().chest
		var pick := ""
		for item in box:
			if int(box[item]) > 0 and inventory[item] < cap:
				pick = item
				break
		if pick != "":
			_chest_cd -= delta
			player.working = true
			player.work_mode = "throw"
			player.face_point(chest_pos)
			if _chest_cd <= 0.0:
				_chest_cd = 0.14
				box[pick] = int(box[pick]) - 1
				if int(box[pick]) <= 0:
					box.erase(pick)
				inventory[pick] += 1
				stat_add("chest_taken")
				_spawn_chips(pick, chest_pos + Vector3(0, 0.8, 0))
				_update_chest_label()
				_mark_dirty()
				hud.refresh()
			return
		elif not box.is_empty() and _warned != "chest_full":
			_warned = "chest_full"
			hud.show_toast("Plecak pełny na surowce ze skrzynki.")
	# 1d) Przy gotowym warsztacie: rób deski z drewna
	if _workbench and small_done("workbench") and _near_small("workbench") and inventory.drewno > 0 and inventory.deski < cap:
		var interval := CRAFT_INTERVAL * (0.5 if _npc else 1.0)
		if _work_target != _workbench:
			_work_target = _workbench
			_craft_cd = interval
		player.working = true
		player.work_mode = "strike"
		player.use_tool("axe")
		player.face_point(_wb_pos)
		_craft_cd -= delta
		player.work_phase = clampf(1.0 - _craft_cd / interval, 0.0, 1.0)
		if _craft_cd <= 0.0:
			_craft_cd += interval
			inventory.drewno -= 1
			inventory.deski += 1
			stat_add("planks")
			sfx.play("saw", 0.08)
			_spawn_chips("deski", _wb_pos + Vector3(0, 1.1, 0))
			_float_text("+1 Deski", _wb_pos + Vector3(0, 2.2, 0))
			_mark_dirty()
			hud.refresh()
		return
	# 1e) Przy gotowej stacji (piec, cegielnia): przerabiaj surowce (np. 1 ruda + 1 węgiel = 1 sztabka)
	for st in stations():
		if not _station_ready(st) or not _near_station(st):
			continue
		var ins: Array = st["in"]
		var out: String = st.out
		var miss := _missing_input(st)
		if miss != "" and _has_any_input(st) and _warned != "craft_missing_" + out:
			_warned = "craft_missing_" + out
			hud.show_toast("Brakuje: %s! %s. %s." % [ITEM_NAMES_LOWER[miss], recipe_text(st), str(st.where[miss]).capitalize()])
		if miss == "" and inventory[out] < cap:
			var stn: Node3D = sites[st.site]
			var interval := CRAFT_INTERVAL * 1.3 * (0.8 if _smith() else 1.0)
			if _work_target != stn:
				_work_target = stn
				_craft_cd = interval
			player.working = true
			player.work_mode = "strike"
			player.use_tool(str(st.get("tool", "pickaxe")))
			player.face_point(stn.position)
			_craft_cd -= delta
			player.work_phase = clampf(1.0 - _craft_cd / interval, 0.0, 1.0)
			if _craft_cd <= 0.0:
				_craft_cd += interval
				for it in ins:
					inventory[it] -= 1
				inventory[out] += 1
				stat_add(str(st.stat))
				sfx.play(str(st.get("sfx", "stone")), 0.08, 1.0, 1.4)
				_spawn_chips(out, stn.position + Vector3(0, 1.0, stn.half_ext.y))
				_float_text("+1 " + ITEM_NAMES[out], stn.position + Vector3(0, 3.0, 0))
				_mark_dirty()
				hud.refresh()
			return
	# 2) Przy źródle surowca: zbieraj (pomijaj surowce, na które nie ma miejsca)
	var near: Node3D = null
	var full_near: Node3D = null
	var best := INF
	for r in resources:
		if not r.is_available():
			continue
		var d: float = Vector2(player.position.x - r.position.x, player.position.z - r.position.z).length() - r.radius
		if d >= REACH:
			continue
		if inventory[r.item] >= cap:
			full_near = r
			continue
		if d < best:
			best = d
			near = r
	if near == null:
		_work_target = null
		if full_near and _warned != full_near.item:
			_warned = full_near.item
			hud.show_toast("Brak miejsca na %s! Zanieś je na budowę albo ulepsz plecak." % ITEM_NAMES_LOWER[full_near.item])
		return
	var interval: float = stat("narzedzia") * near.slow * (0.8 if _smith() else 1.0)
	if near != _work_target:
		_work_target = near
		_action_cd = interval          # pełny zamach przed pierwszym uderzeniem
	player.working = true
	player.work_mode = "strike"
	player.use_tool(TOOLS[near.item])
	player.face_point(near.global_position)
	_action_cd -= delta
	player.work_phase = clampf(1.0 - _action_cd / interval, 0.0, 1.0)
	if _action_cd <= 0.0:
		_action_cd += interval
		player.work_phase = 0.0
		var got: String = near.hit()
		if got == "" and near.is_available():
			sfx.play(HIT_SOUNDS[near.item], 0.12, 0.8, 0.85)   # uderzenie bez urobku (twardy surowiec)
		if got != "":
			var amount: int = mini(near.yield_amount, cap - inventory[got])
			if int(stats.get("merchant", 0)) > 0 and randf() < 0.2 and inventory[got] + amount < cap:
				amount += 1   # nagroda Kupca: czasem podwójny urobek
				_float_text("x2!", near.position + Vector3(0, 2.6, 0))
			inventory[got] += amount
			stat_add("got_" + got, amount)
			if not _on_land(near.position) and got == "liscie":
				stat_add("got_kelp", amount)
			if near.yield_amount > 1 and not near.is_available():
				stat_add("big_tree_down" if got == "drewno" else "big_rock_down")
			sfx.play(HIT_SOUNDS[got], 0.12)
			_spawn_chips(got, near.global_position + Vector3(0, 1.0, 0))
			_float_text("+%d %s" % [amount, ITEM_NAMES[got]], near.global_position + Vector3(0, 2.4 + (1.0 if near.yield_amount > 1 else 0.0), 0))
			_mark_dirty()
			hud.refresh()


# ---------- Wyspa 4: piec, kopalnia, Kowal ----------

# ---------- Stacje przetwórcze (piec, cegielnia) z danych wyspy ----------

func stations() -> Array:
	return cfg.get("stations", [])


# Stacja, która robi dany surowiec (albo pusty słownik).
func station_for(item: String) -> Dictionary:
	for st in stations():
		if st.out == item:
			return st
	return {}


func _station_ready(st: Dictionary) -> bool:
	return sites.has(st.site) and sites[st.site].is_complete()


func _near_station(st: Dictionary) -> bool:
	var stn: Node3D = sites[st.site]
	return absf(player.position.x - stn.position.x) < stn.half_ext.x + 1.5 and absf(player.position.z - stn.position.z) < stn.half_ext.y + 1.5


func recipe_text(st: Dictionary) -> String:
	var parts := []
	for it in st["in"]:
		parts.append("1 " + ITEM_NAMES[it].to_lower())
	return "%s = 1 %s" % [" + ".join(parts), st.one]


# Pierwszy brakujący składnik stacji ("" = wszystko jest).
func _missing_input(st: Dictionary) -> String:
	for it in st["in"]:
		if inventory[it] <= 0:
			return it
	return ""


func _has_any_input(st: Dictionary) -> bool:
	for it in st["in"]:
		if inventory[it] > 0:
			return true
	return false


# Nagroda Kowala (kuźnia na wyspie 4): szybsze zbieranie na wszystkich wyspach.
func _smith() -> bool:
	return int(stats.get("smith", 0)) > 0


# Wyspa, z której można przywieźć surowiec (pierwsza, która go ma; 0 = żadna).
func source_island(item: String) -> int:
	var ids: Array = Islands.ISLANDS.keys()
	ids.sort()
	for id in ids:
		if id != island and Islands.ISLANDS[id].items.has(item):
			return id
	return 0


# Wyspa 10: surowce z poprzednich wysp, których tu nie ma; mówi, skąd je przywieźć.
func import_note(rem: Dictionary) -> String:
	for item in rem:
		if cfg.items.has(item) or inventory[item] >= int(rem[item]):
			continue
		var src := source_island(item)
		if src > 0:
			return "%s przywieź łodzią z wyspy %d · %s (masz %d, brakuje %d)." % [ITEM_NAMES[item], src, Islands.ISLANDS[src].name,
				inventory[item], int(rem[item]) - inventory[item]]
	return ""


# Podpowiedź do przerabianego surowca: czego brakuje, żeby zrobić kolejne.
func craft_note(st: Dictionary) -> String:
	var out: String = st.out
	if inventory[out] > 0:
		return "Zanieś %s na budowę. %s %s." % [ITEM_NAMES_LOWER[out], recipe_text(st).capitalize(), st.at]
	var miss := _missing_input(st)
	if miss == "":
		return "Stań %s: %s %s (%s)." % [st.at, st.verb, ITEM_NAMES_LOWER[out], recipe_text(st)]
	if _has_any_input(st):
		return "Brakuje: %s. %s, potem stań %s (%s)." % [ITEM_NAMES_LOWER[miss], str(st.where[miss]).capitalize(), st.at, recipe_text(st)]
	return "%s %s %s: %s." % [ITEM_NAMES[out], st.verb, st.at, recipe_text(st)]


# Pierwszy brakujący surowiec do zrobienia na stacji (albo pusty słownik).
func _crafted_need(need: Dictionary) -> Dictionary:
	for item in need:
		var st := station_for(item)
		if not st.is_empty():
			return st
	return {}


# Trzeba czegoś ze stacji, nie ma tego w plecaku, ale są oba składniki: prowadź do stacji.
func _craft_target(need: Dictionary) -> Vector3:
	var st := _crafted_need(need)
	if st.is_empty() or not _station_ready(st) or inventory[st.out] > 0:
		return Vector3.INF
	if _missing_input(st) == "":
		return sites[st.site].position + Vector3(0, 7.5, 0)
	return Vector3.INF


func _unlock_site(lid: String, animate: bool) -> void:
	if not _locked_nodes.has(lid):
		return
	if _astar:
		_unlock_mine_later.call_deferred()
	for n in _locked_nodes[lid]:
		if not n.locked:
			continue
		n.set_locked(false)
		if animate:
			n.scale = Vector3(0.1, 0.1, 0.1)
			create_tween().tween_property(n, "scale", Vector3.ONE, 0.6).set_delay(randf_range(0.2, 1.0)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _unlock_mine_later() -> void:
	rebuild_paths()


# Światło latarenki (wyspa 6): ciepła lampa, która lekko pulsuje.
var _lantern_light: OmniLight3D
var _beam: Node3D
func _light_lantern() -> void:
	if _lantern_light:
		return
	_lantern_light = OmniLight3D.new()
	var lh: Node3D = sites["lighthouse"]
	_lantern_light.position = lh.position + Vector3(0, maxf(lh.built_top - 2.0, 6.0), 0)
	if lh.project == "lighthouse":
		# wielka latarnia (wyspa 7): obracający się snop światła nad morzem
		_beam = Node3D.new()
		_beam.position = _lantern_light.position
		add_child(_beam)
		for sgn in [-1.0, 1.0]:
			var ray := Vox.cube(Color(1.0, 0.95, 0.65, 0.28), Vector3(sgn * 6.0, 0, 0), Vector3(11.0, 0.5, 0.5))
			ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_beam.add_child(ray)
	_lantern_light.light_color = Color(1.0, 0.85, 0.5)
	_lantern_light.omni_range = 9.0
	_lantern_light.light_energy = 2.0
	add_child(_lantern_light)


# ---------- Kolejka linowa (wyspa 7) ----------

var _gondola: Node3D
var _riding := false
var _gondola_t := 0.0


func _make_gondola() -> void:
	if _gondola:
		return
	_gondola = Node3D.new()
	add_child(_gondola)
	var red := Color(0.85, 0.20, 0.20)
	_gondola.add_child(Vox.cube(red, Vector3(0, 0, 0), Vector3(1.4, 0.2, 1.5)))                       # podłoga
	_gondola.add_child(Vox.cube(red, Vector3(0, 1.25, 0), Vector3(1.4, 0.2, 1.5)))                    # dach
	for c in [Vector3(-0.6, 0.62, -0.65), Vector3(0.6, 0.62, -0.65), Vector3(-0.6, 0.62, 0.65), Vector3(0.6, 0.62, 0.65)]:
		_gondola.add_child(Vox.cube(red.darkened(0.2), c, Vector3(0.14, 1.1, 0.14)))
	_gondola.add_child(Vox.cube(Color(0.70, 0.92, 0.98, 0.5), Vector3(0, 0.62, 0), Vector3(1.3, 1.0, 1.4)))   # szyby
	_gondola.add_child(Vox.cube(Color(0.25, 0.25, 0.28), Vector3(0, 1.75, 0), Vector3(0.12, 0.8, 0.12)))     # wieszak


# Gondola sama jeździ tam i z powrotem; po wejściu na stację wiezie postać na drugi brzeg.
func _update_gondola(delta: float) -> void:
	if not _gondola:
		return
	var b: Vector3 = sites["bridge"].position
	if not _riding:
		_gondola_t += delta * 0.25
		var k := (sin(_gondola_t) + 1.0) * 0.5
		_gondola.position = b + Vector3(0, 2.4, lerpf(-3.6, 3.6, k))
		if not _traveling and _on_bridge(player.position):
			_ride_cable()


func _ride_cable() -> void:
	_riding = true
	var b: Vector3 = sites["bridge"].position
	var hz: float = sites["bridge"].half_ext.y
	var south := player.position.z > b.z
	var a := b + Vector3(0, 2.4, 3.6 if south else -3.6)
	var e := b + Vector3(0, 2.4, -3.6 if south else 3.6)
	player.working = false
	sfx.play("place", 0.0, 0.8)
	var tw := create_tween()
	tw.tween_property(_gondola, "position", a, 0.5)
	tw.parallel().tween_property(player, "position", a + Vector3(0, 0.12, 0), 0.5)
	tw.tween_method(func(t: float):
		_gondola.position = a.lerp(e, t) + Vector3(0, sin(t * PI) * 0.4, 0)
		player.position = _gondola.position + Vector3(0, 0.12, 0), 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func():
		player.position = b + Vector3(0, 0, -(hz + 1.0) if south else hz + 1.0)
		_gondola_t = asin(-1.0 if south else 1.0)
		_riding = false)


# Padający śnieg (wyspa 7): drobne płatki wokół postaci.
func _make_snowfall() -> void:
	var p := CPUParticles3D.new()
	p.amount = 260
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(18, 0.5, 18)
	p.direction = Vector3(0.2, -1, 0)
	p.spread = 15.0
	p.gravity = Vector3(0, -0.6, 0)
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.0
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.09, 0.09, 0.09)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 1, 1, 0.9)
	mesh.material = mat
	p.mesh = mesh
	p.position = Vector3(0, 11, 0)
	player.add_child(p)


# Śmigła wiatraka (wyspa 8): cztery płócienne skrzydła obracające się na wietrze.
var _sails: Node3D
func _make_sails(animate: bool) -> void:
	if _sails or not sites.has("windmill"):
		return
	_sails = Node3D.new()
	_sails.position = sites["windmill"].position + Vector3(0, 6.5, 2.6)
	add_child(_sails)
	_sails.add_child(Vox.cube(Color(0.40, 0.27, 0.15), Vector3.ZERO, Vector3(0.4, 0.4, 0.4)))
	for i in 4:
		var arm := Node3D.new()
		arm.rotation.z = i * TAU / 4.0
		_sails.add_child(arm)
		arm.add_child(Vox.cube(Color(0.45, 0.30, 0.17), Vector3(0, 1.9, 0), Vector3(0.16, 3.6, 0.12)))
		arm.add_child(Vox.cube(Color(0.94, 0.90, 0.80), Vector3(0.42, 2.2, 0), Vector3(0.7, 2.8, 0.05)))
	if animate:
		_sails.scale = Vector3(0.1, 0.1, 0.1)
		create_tween().tween_property(_sails, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Mewy krążące nad klifami (wyspa 8).
var _gulls := []
func _make_gulls() -> void:
	for i in 5:
		var g := Node3D.new()
		add_child(g)
		var body := Node3D.new()
		g.add_child(body)
		body.position = Vector3(6.0 + i * 3.0, 9.0 + i * 0.8, 0)
		body.add_child(Vox.cube(Color(0.97, 0.97, 0.97), Vector3.ZERO, Vector3(0.22, 0.14, 0.4)))
		for sgn in [-1.0, 1.0]:
			var w := Vox.cube(Color(0.92, 0.92, 0.94), Vector3(sgn * 0.35, 0.06, 0), Vector3(0.5, 0.05, 0.22))
			w.rotation.z = sgn * 0.3
			body.add_child(w)
		g.position = Vector3(_rng.randf_range(-20, 20), 0, _rng.randf_range(-28, -5))
		g.rotation.y = _rng.randf_range(0, TAU)
		_gulls.append([g, _rng.randf_range(0.25, 0.45) * (1 if i % 2 == 0 else -1)])


# ---------- Drobne efekty (kurz, piana, chlapnięcia, ślad łodzi) ----------

func _fx_particles(col: Color, amount: int, life: float, size: float, vel: float, grav: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.emitting = false
	p.direction = Vector3.UP
	p.spread = 70.0
	p.gravity = grav
	p.initial_velocity_min = vel * 0.5
	p.initial_velocity_max = vel
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size, size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	p.mesh = mesh
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([col, Color(col.r, col.g, col.b, 0.0)])
	p.color_ramp = g
	p.local_coords = false
	return p


# Jednorazowy rozprysk (wejście do wody, wodowanie).
func _burst(pos: Vector3, col: Color, amount: int, vel: float) -> void:
	var b := _fx_particles(col, amount, 0.8, 0.16, vel, Vector3(0, -9, 0))
	b.one_shot = true
	b.explosiveness = 1.0
	b.spread = 50.0
	b.position = pos
	add_child(b)
	b.emitting = true
	get_tree().create_timer(1.5).timeout.connect(b.queue_free)


# ---------- Dzień i noc ----------

var _sky_cd := 0.0
var _rain: CPUParticles3D
var _rain_t := 90.0
var _raining := false


# Pora doby płynie cały czas (zapisywana w statystykach, więc trwa też po rejsie).
func _update_daylight(delta: float) -> void:
	if _sun == null or _env == null:
		return
	var ph: float = fposmod(float(stats.get("day", 0.22)) + delta / Gfx.DAY_LEN, 1.0)
	stats["day"] = ph
	var v: Array = Gfx.day_values(ph)
	var tint: Color = cfg.get("sun", Color.WHITE)
	var dim: float = 0.75 if _raining else 1.0
	_sun.light_color = v[0] * tint
	_sun.light_energy = v[1] * dim
	_env.ambient_light_color = v[2]
	_env.ambient_light_energy = v[3]
	var night: float = v[5]
	RenderingServer.global_shader_parameter_set("g_night", night)
	# słońce wędruje po niebie: nisko o świcie i zachodzie, wysoko w południe; nocą księżyc stoi wyżej
	var day_arc: float = clampf(ph / 0.76, 0.0, 1.0)
	var elev: float = lerpf(18.0, 62.0, sin(day_arc * PI))
	if night > 0.5:
		elev = 50.0
	_sun.rotation_degrees = Vector3(-elev, -35.0 + (ph - 0.4) * 90.0, 0)
	# niebo odświeżane rzadziej (oszczędza telefon)
	_sky_cd -= delta
	if _sky_cd <= 0.0 and _env.sky:
		_sky_cd = 0.5
		var sm: ProceduralSkyMaterial = _env.sky.sky_material
		var base: Color = cfg.get("sky", Color(0.25, 0.52, 0.85))
		var top: Color = base.lerp(v[4], 0.55) * (0.8 if _raining else 1.0)
		sm.sky_top_color = top
		sm.sky_horizon_color = top.lerp(Color(1.0, 0.82, 0.70) if night < 0.5 and (ph < 0.12 or ph > 0.62) else Color(0.85, 0.92, 1.0), 0.55)
		sm.ground_horizon_color = sm.sky_horizon_color
	# poranna mgła: gęstnieje o świcie, rozwiewa się przed południem (nie w burzy piaskowej)
	var mist: float = 0.0
	if island in [1, 2, 3, 5, 6, 8, 10]:
		mist = clampf(1.0 - absf(ph - 0.04) / 0.12, 0.0, 1.0) if ph < 0.5 else clampf(1.0 - absf(ph - 1.04) / 0.12, 0.0, 1.0)
	if not _storm_on:
		var base_fog: float = float(cfg.get("fog", 0.0))
		var dens: float = base_fog + mist * 0.016
		_env.fog_enabled = dens > 0.001
		_env.fog_density = dens
		var fc: Color = Color(cfg.get("fog_color", Color(0.70, 0.80, 0.78))) if cfg.has("fog") else Color(0.92, 0.90, 0.88)
		if mist > 0.0 and cfg.has("fog"):
			fc = fc.lerp(Color(0.92, 0.90, 0.88), mist)
		_env.fog_light_color = fc * lerpf(1.0, 0.45, night)
	# latarka postaci i świetliki nocą
	if _lantern:
		_lantern.light_energy = night * 1.8
	if island in [1, 2, 3, 5] and Gfx.high:
		if _fireflies == null and night > 0.3:
			_fireflies = _make_fireflies()
		if _fireflies:
			_fireflies.emitting = night > 0.5
	_update_rain(delta)
	_update_critters(delta, night)


# ---------- Życie: motyle w dzień, ptaki krążące nad wyspą ----------

var _butterflies: CPUParticles3D
var _birds: Array = []
var _birds_t := 0.0


func _update_critters(delta: float, night: float) -> void:
	if not Gfx.high or in_title:
		return
	if island in [1, 2, 3, 5, 8, 10]:
		if _butterflies == null:
			_butterflies = _make_butterflies()
		_butterflies.emitting = night < 0.3 and not _raining
	if _birds.is_empty() and island != 7:
		for i in 3:
			_birds.append(_make_bird(i))
	_birds_t += delta
	for i in _birds.size():
		var b: Node3D = _birds[i]
		b.visible = night < 0.6 and not _raining
		var r: float = 16.0 + i * 3.0
		var a: float = _birds_t * (0.22 + i * 0.03) + i * 2.1
		var center := Vector3(player.position.x * 0.5, 9.0 + i * 1.2 + sin(_birds_t * 0.6 + i) * 0.8, player.position.z * 0.5)
		b.position = center + Vector3(cos(a), 0, sin(a)) * r
		b.rotation.y = -a
		var flap: float = sin(_birds_t * 9.0 + i) * 0.6
		b.get_child(0).rotation.z = flap
		b.get_child(1).rotation.z = -flap


func _make_bird(i: int) -> Node3D:
	var b := Node3D.new()
	var col := Color(0.95, 0.95, 0.95) if i % 2 == 0 else Color(0.25, 0.25, 0.28)
	for side in [-1, 1]:
		var pivot := Node3D.new()
		var w := Vox.cube(col, Vector3(0.35 * side, 0, 0), Vector3(0.7, 0.06, 0.28))
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(w)
		b.add_child(pivot)
	var body := Vox.cube(col, Vector3.ZERO, Vector3(0.18, 0.16, 0.5))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.add_child(body)
	add_child(b)
	return b


func _make_butterflies() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 10
	p.lifetime = 8.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(10, 0.6, 10)
	p.position = Vector3(0, 1.0, 0)
	p.direction = Vector3(1, 0.3, 0)
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.9
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.particle_flag_rotate_y = true
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.22, 0.16)
	mesh.orientation = PlaneMesh.FACE_Y
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	p.mesh = mesh
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.15, 0.85, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	p.color_ramp = g
	var cols := Gradient.new()
	cols.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	cols.colors = PackedColorArray([Color(1.0, 0.85, 0.25), Color(1.0, 1.0, 1.0), Color(0.55, 0.75, 1.0), Color(1.0, 0.55, 0.30)])
	cols.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	p.color_initial_ramp = cols
	player.add_child(p)
	return p


func _make_fireflies() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 40
	p.lifetime = 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(12, 1.0, 12)
	p.position = Vector3(0, 1.2, 0)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.4
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.08, 0.08, 0.08)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 1.0, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(0.9, 1.0, 0.4)
	mat.emission_energy_multiplier = 3.0
	mesh.material = mat
	p.mesh = mesh
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	p.color_ramp = g
	player.add_child(p)
	return p


# Deszcz na zielonych wyspach: co kilka minut przelotna ulewa (ciemniejsze niebo, krople, szum).
func _update_rain(delta: float) -> void:
	if not island in [1, 2, 3, 5, 8, 10] or in_title:
		return
	_rain_t -= delta
	if _rain_t > 0.0:
		return
	_raining = not _raining
	_rain_t = randf_range(35.0, 50.0) if _raining else randf_range(200.0, 320.0)
	if _raining:
		if _rain == null:
			_rain = CPUParticles3D.new()
			_rain.amount = 500 if Gfx.high else 200
			_rain.lifetime = 0.9
			_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_rain.emission_box_extents = Vector3(16, 0.5, 16)
			_rain.position = Vector3(2, 12, 0)
			_rain.direction = Vector3(-0.15, -1, 0)
			_rain.spread = 3.0
			_rain.gravity = Vector3(0, -20, 0)
			_rain.initial_velocity_min = 10.0
			_rain.initial_velocity_max = 13.0
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.03, 0.45, 0.03)
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color(0.75, 0.85, 1.0, 0.55)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mesh.material = mat
			_rain.mesh = mesh
			player.add_child(_rain)
		_rain.emitting = true
		hud.show_toast("Zaczyna padać deszcz.")
	elif _rain:
		_rain.emitting = false


# ---------- Wyspa 9: burza piaskowa, karawana, złota kopuła ----------

var _storm_on := false
var _storm_t := 70.0
var _storm_fx: CPUParticles3D
var _fog_base := 0.0


# Co ok. 2,5 minuty nadciąga burza piaskowa: żółta mgła, piasek leci poziomo, postać idzie wolniej.
func _update_storm(delta: float) -> void:
	if not cfg.get("sandstorm", false) or in_title or _env == null:
		return
	_storm_t -= delta
	if _storm_t > 0.0:
		return
	_storm_on = not _storm_on
	_storm_t = 20.0 if _storm_on else randf_range(130.0, 170.0)
	if _storm_on:
		hud.show_toast("Nadciąga burza piaskowa! Przez chwilę idziesz wolniej.")
		_env.fog_enabled = true
		_env.fog_light_color = Color(0.92, 0.74, 0.45)
		_env.fog_density = 0.0
		create_tween().tween_property(_env, "fog_density", 0.045, 3.0)
		if _storm_fx == null:
			_storm_fx = CPUParticles3D.new()
			_storm_fx.amount = 420
			_storm_fx.lifetime = 2.2
			_storm_fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_storm_fx.emission_box_extents = Vector3(2, 5, 18)
			_storm_fx.direction = Vector3(1, -0.05, 0.1)
			_storm_fx.spread = 8.0
			_storm_fx.gravity = Vector3.ZERO
			_storm_fx.initial_velocity_min = 11.0
			_storm_fx.initial_velocity_max = 16.0
			var mesh := BoxMesh.new()
			mesh.size = Vector3(0.22, 0.06, 0.06)
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color(0.95, 0.80, 0.50, 0.8)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mesh.material = mat
			_storm_fx.mesh = mesh
			_storm_fx.position = Vector3(-16, 3, 0)
			player.add_child(_storm_fx)
		_storm_fx.emitting = true
	else:
		hud.show_toast("Burza minęła.")
		var tw := create_tween()
		tw.tween_property(_env, "fog_density", 0.0, 3.0)
		tw.tween_callback(func(): _env.fog_enabled = false)
		if _storm_fx:
			_storm_fx.emitting = false


# Karawana: kupiec i trzy wielbłądy powoli okrążają oazę.
var _caravan: Node3D
var _caravan_a := 0.0
func _make_caravan() -> void:
	_caravan = Node3D.new()
	add_child(_caravan)
	for i in 4:
		var c: Node3D = npc_model(9, false) if i == 0 else _camel()
		c.name = "c%d" % i
		_caravan.add_child(c)


func _camel() -> Node3D:
	var n := Node3D.new()
	var fur := Color(0.80, 0.62, 0.38)
	var fur2 := Color(0.72, 0.54, 0.32)
	n.add_child(Vox.cube(fur, Vector3(0, 1.3, 0), Vector3(0.7, 0.6, 1.5)))
	n.add_child(Vox.cube(fur2, Vector3(0, 1.75, 0.1), Vector3(0.5, 0.4, 0.6)))          # garb
	n.add_child(Vox.cube(fur, Vector3(0, 1.7, 0.85), Vector3(0.28, 0.8, 0.28)))         # szyja
	n.add_child(Vox.cube(fur, Vector3(0, 2.1, 1.1), Vector3(0.3, 0.3, 0.55)))           # głowa
	n.add_child(Vox.cube(Color(0.85, 0.20, 0.25), Vector3(0, 1.62, -0.2), Vector3(0.74, 0.12, 0.6)))   # derka
	for lx in [-0.22, 0.22]:
		for lz in [-0.55, 0.55]:
			var leg := Vox.cube(fur2, Vector3(lx, 0.5, lz), Vector3(0.16, 1.0, 0.16))
			leg.name = "leg"
			n.add_child(leg)
	return n


# Trasa karawany: oaza → brama karawanseraju → przed targiem → z powrotem, wyznaczona po siatce wyspy
# (ta sama co dla robota), więc omija budowle, drzewa i skały.
var _caravan_path := PackedVector3Array()
var _caravan_cum := PackedFloat32Array()
var _caravan_d := 0.0


func _build_caravan_path() -> void:
	var stops := [Vector3(cfg.oasis[0].x, 0, cfg.oasis[0].y + 10.0)]
	if sites.has("caravanserai"):
		var cs: Node3D = sites["caravanserai"]
		stops.append(cs.position + Vector3(0, 0, cs.half_ext.y + 2.2))
	if sites.has("market"):
		var mk: Node3D = sites["market"]
		stops.append(mk.position + Vector3(0, 0, mk.half_ext.y + 2.4))
	stops.append(Vector3(cfg.oasis[0].x - 9.0, 0, cfg.oasis[0].y + 2.0))
	var pts := PackedVector3Array()
	for k in stops.size():
		var a: Vector3 = stops[k]
		var b: Vector3 = stops[(k + 1) % stops.size()]
		pts.append(a)
		for q in find_path(a, b):
			pts.append(Vector3(q.x, 0, q.y))
	# wygładzenie narożników (średnia z sąsiadami)
	var smooth := PackedVector3Array()
	for k in pts.size():
		smooth.append((pts[(k - 1 + pts.size()) % pts.size()] + pts[k] * 2.0 + pts[(k + 1) % pts.size()]) / 4.0)
	_caravan_path = smooth
	_caravan_cum = PackedFloat32Array([0.0])
	for k in range(1, smooth.size() + 1):
		_caravan_cum.append(_caravan_cum[k - 1] + smooth[k - 1].distance_to(smooth[k % smooth.size()]))


func _caravan_point(d: float) -> Array:
	var total: float = _caravan_cum[_caravan_cum.size() - 1]
	d = fposmod(d, total)
	var k := _caravan_cum.bsearch(d) - 1
	k = clampi(k, 0, _caravan_path.size() - 1)
	var a := _caravan_path[k]
	var b := _caravan_path[(k + 1) % _caravan_path.size()]
	var seg: float = maxf(_caravan_cum[k + 1] - _caravan_cum[k], 0.001)
	return [a.lerp(b, (d - _caravan_cum[k]) / seg), b - a]


func _update_caravan(delta: float) -> void:
	if not cfg.get("caravan", false) or _caravan == null or _astar == null:
		return
	if _caravan_path.is_empty():
		_build_caravan_path()
		if _caravan_path.size() < 2:
			return
	_caravan_d += delta * 0.55
	for i in _caravan.get_child_count():
		var pd: Array = _caravan_point(_caravan_d - i * 2.3)
		var node: Node3D = _caravan.get_child(i)
		var p: Vector3 = pd[0]
		var dir: Vector3 = pd[1]
		node.position = Vector3(p.x, absf(sin(_t * 4.0 + i)) * 0.06, p.z)
		if dir.length() > 0.01:
			node.rotation.y = lerp_angle(node.rotation.y, atan2(dir.x, dir.z), clampf(delta * 4.0, 0.0, 1.0))
		for leg in node.get_children():
			if leg.name.begins_with("leg"):
				leg.rotation.x = sin(_t * 4.0 + leg.position.z * 3.0) * 0.4


# Złota kopuła pałacu kupca: blask, iskierki i snop światła w niebo.
func _make_dome_glow(animate: bool) -> void:
	var pal: Node3D = sites["palace"]
	var top := pal.position + Vector3(0, 7.5, 0)
	var light := OmniLight3D.new()
	light.position = top
	light.light_color = Color(1.0, 0.85, 0.45)
	light.omni_range = 12.0
	light.light_energy = 2.2
	add_child(light)
	var beam := Vox.cube(Color(1.0, 0.92, 0.55, 0.22), top + Vector3(0, 14, 0), Vector3(1.2, 28, 1.2))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)
	add_child(_sparkles(top, Vector3(3.5, 2.5, 3.5), Color(1.0, 0.88, 0.35), 70))
	if animate:
		beam.scale = Vector3(1, 0.01, 1)
		create_tween().tween_property(beam, "scale", Vector3.ONE, 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _sparkles(pos: Vector3, box: Vector3, col: Color, amount: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = 1.6
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = box
	p.direction = Vector3.UP
	p.spread = 40.0
	p.gravity = Vector3(0, 0.6, 0)
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.2
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12, 0.12, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mesh.material = mat
	p.mesh = mesh
	return p


# ---------- Wyspa 10: fontanna, korona i wielki finał ----------

func _make_fountain_jets() -> void:
	var sq: Node3D = sites["square"]
	var p := CPUParticles3D.new()
	p.position = sq.position + Vector3(0, 2.8, 0)
	p.amount = 90
	p.lifetime = 1.3
	p.direction = Vector3.UP
	p.spread = 22.0
	p.gravity = Vector3(0, -9.0, 0)
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 5.0
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.12, 0.12, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.70, 0.88, 1.0, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	p.mesh = mesh
	add_child(p)


func _make_crown_glow() -> void:
	var pal: Node3D = sites["palace"]
	var top := pal.position + Vector3(0, 7.5, 0)
	var light := OmniLight3D.new()
	light.position = top
	light.light_color = Color(1.0, 0.85, 0.45)
	light.omni_range = 14.0
	light.light_energy = 2.5
	add_child(light)
	add_child(_sparkles(top, Vector3(2.5, 1.0, 2.5), Color(1.0, 0.86, 0.30), 50))


# Wielki finał: wszyscy mieszkańcy na rynku, fajerwerki nad pałacem, konfetti, a potem ekran końcowy.
var _finale_npcs := []
var _cam_focus := Vector3.INF   # finał: kamera patrzy na rynek i pałac zamiast na postać
func _start_finale() -> void:
	var sq: Vector3 = sites["square"].position
	for k in range(2, 11):
		var n := npc_model(k)
		var a := (k - 2) * TAU / 9.0
		n.position = sq + Vector3(cos(a) * 5.0, 0, sin(a) * 5.0)
		n.rotation.y = -a - PI / 2.0
		n.scale = Vector3(0.1, 0.1, 0.1)
		add_child(n)
		var tw := create_tween()
		tw.tween_interval(0.25 * (k - 2))
		tw.tween_property(n, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_finale_npcs.append(n)
	# taniec radości: podskoki w różnym rytmie
	var jump := create_tween().set_loops(14)
	jump.tween_method(func(t: float):
		for i in _finale_npcs.size():
			_finale_npcs[i].position.y = absf(sin(t * PI * 2.0 + i * 0.7)) * 0.6, 0.0, 1.0, 0.8)
	# fajerwerki
	var fw := create_tween().set_loops(24)
	fw.tween_callback(_firework)
	fw.tween_interval(0.25)
	fw.tween_callback(_firework)
	fw.tween_interval(0.3)
	# konfetti nad rynkiem
	var conf := _sparkles(sq + Vector3(0, 9, 0), Vector3(9, 1, 9), Color(1, 1, 1), 160)
	conf.direction = Vector3.DOWN
	conf.gravity = Vector3(0, -2.0, 0)
	conf.lifetime = 4.0
	conf.color_initial_ramp = _rainbow()
	add_child(conf)
	# kamera odjeżdża: widać rynek, pałac i niebo z fajerwerkami
	_cam_focus = (sq + sites["palace"].position) * 0.5 + Vector3(0, 0, 4)
	var end := create_tween()
	end.tween_interval(11.0)
	end.tween_callback(func():
		conf.emitting = false
		_cam_focus = Vector3.INF
		hud.show_end_screen(_end_stats()))


func _rainbow() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	g.colors = PackedColorArray([Color(1, 0.3, 0.3), Color(1, 0.85, 0.2), Color(0.3, 0.9, 0.4), Color(0.3, 0.6, 1), Color(0.8, 0.4, 1)])
	return g


func _firework() -> void:
	var pal: Vector3 = sites["palace"].position
	var start := pal + Vector3(randf_range(-12, 12), 1, randf_range(2, 12))
	var peak := start + Vector3(randf_range(-2, 2), randf_range(9, 14), randf_range(-2, 2))
	var col: Color = [Color(1, 0.35, 0.35), Color(1, 0.85, 0.3), Color(0.4, 0.95, 0.5), Color(0.4, 0.7, 1), Color(0.9, 0.5, 1), Color(1, 1, 1)][randi() % 6]
	var rocket := Vox.cube(Color(1, 0.95, 0.7), start, Vector3(0.15, 0.4, 0.15))
	add_child(rocket)
	var tw := create_tween()
	tw.tween_property(rocket, "position", peak, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func():
		rocket.queue_free()
		var b := _sparkles(peak, Vector3(0.2, 0.2, 0.2), col, 130)
		b.one_shot = true
		b.explosiveness = 1.0
		b.spread = 180.0
		b.lifetime = 1.8
		b.scale_amount_min = 2.2
		b.scale_amount_max = 3.2
		b.initial_velocity_min = 8.0
		b.initial_velocity_max = 12.0
		var flash := OmniLight3D.new()
		flash.position = peak
		flash.light_color = col
		flash.omni_range = 16.0
		flash.light_energy = 4.0
		add_child(flash)
		create_tween().tween_property(flash, "light_energy", 0.0, 0.7)
		get_tree().create_timer(0.8).timeout.connect(flash.queue_free)
		b.gravity = Vector3(0, -3.5, 0)
		b.damping_min = 2.0
		b.damping_max = 3.0
		add_child(b)
		b.emitting = true
		sfx.play("place", 0.15, 1.0, randf_range(0.5, 0.9))
		get_tree().create_timer(2.5).timeout.connect(b.queue_free))


func _end_stats() -> Dictionary:
	var gathered := 0
	for k in stats:
		if str(k).begins_with("got_") and k != "got_kelp":
			gathered += int(stats[k])
	var built := 0
	for isl in island_state:
		built += int(island_state[isl].get("sites", {}).size())
	return {"time": float(stats.get("play_time", 0.0)), "gathered": gathered, "voyages": int(stats.get("voyages", 0)),
		"achievements": achievements.size(), "achievements_total": ACHIEVEMENTS.size()}


# Koło wodne młyna (wyspa 5): drewniane szprychy i łopatki, obraca się bez końca.
func _make_wheel(animate: bool) -> void:
	if _wheel or not sites.has("mill"):
		return
	_wheel = Node3D.new()
	_wheel.position = sites["mill"].position + Vector3(2.4, 1.1, 3.4)
	add_child(_wheel)
	var wood := Color(0.50, 0.34, 0.20)
	var wood2 := Color(0.42, 0.28, 0.16)
	_wheel.add_child(Vox.cube(wood2, Vector3.ZERO, Vector3(0.35, 0.35, 0.9)))
	for i in 8:
		var arm := Node3D.new()
		arm.rotation.z = i * TAU / 8.0
		_wheel.add_child(arm)
		arm.add_child(Vox.cube(wood, Vector3(0, 0.9, 0), Vector3(0.18, 1.6, 0.18)))
		arm.add_child(Vox.cube(wood2, Vector3(0, 1.75, 0), Vector3(0.5, 0.16, 0.75)))
	if animate:
		_wheel.scale = Vector3(0.1, 0.1, 0.1)
		create_tween().tween_property(_wheel, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Skały w morzu przy pomoście (wyspa 4).
func _make_reef() -> void:
	var D := Vector3(_pier_dir.x, 0, _pier_dir.y)
	var perp := Vector3(-D.z, 0, D.x)
	var items := []
	var c := _boat_home + D * 6.3
	var spots := [[c + perp * 1.55, 1.4, 1.4], [c + perp * 2.7 + D * 1.0, 0.9, 0.9], [c - perp * 2.6 - D * 0.6, 0.9, 0.8]]
	for sp in spots:
		var base: Vector3 = sp[0]
		var w: float = sp[1]
		var h: float = sp[2]
		var rot := _rng.randf_range(0, TAU)
		items.append(_decor(Vector3(base.x, -1.2, base.z), Vector3(w, h + 1.0, w), rot, Color(0.45, 0.45, 0.48)))
		items.append(_decor(Vector3(base.x + 0.2, -1.2 + h + 0.4, base.z), Vector3(w * 0.6, 0.6, w * 0.6), rot, Color(0.55, 0.55, 0.57)))
		items.append(_decor(Vector3(base.x, -0.72, base.z), Vector3(w + 0.5, 0.08, w + 0.5), rot, Color(0.92, 0.96, 1.0)))   # piana
	_add_multimesh(items, true)


# Pierwsze przypłynięcie na wyspę 4: łódź uderza w skały i rozpada się.
func _play_shipwreck() -> void:
	_traveling = true
	hud.set_sail_visible(false)
	var D := Vector3(_pier_dir.x, 0, _pier_dir.y)
	var perp := Vector3(-D.z, 0, D.x)
	var start := _boat_home + D * 18.0 + perp * 0.7
	var hit := _boat_home + D * 6.6 + perp * 0.7
	var home_rot := _boat.rotation.y
	_set_boat(2)
	_boat.position = start
	_boat.rotation.y = home_rot + PI
	player.position = start + Vector3(0, 0.25, 0)
	camera.position = Vector3(start.x, 0, start.z) + CAMERA_OFFSET * zoom
	var tw := create_tween()
	tw.tween_property(_boat, "position", hit, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		sfx.play("stone", 0.0, 1.0, 0.6)
		sfx.play("splash", 0.0, 1.0, 0.8)
		sfx.play("chop", 0.0, 1.0, 0.7)
		_shake = 1.0
		_set_boat(0)
		for i in 14:
			var col: Color = [Color(0.50, 0.32, 0.18), Color(0.60, 0.40, 0.22), Color(0.97, 0.95, 0.88)][i % 3]
			var chip := Vox.cube(col, hit + Vector3(0, 0.6, 0), Vector3(0.22, 0.12, 0.4))
			add_child(chip)
			var land_at := hit + Vector3(randf_range(-2.6, 2.6), -0.62, randf_range(-2.6, 2.6))
			var up := (hit + land_at) * 0.5 + Vector3(0, randf_range(1.6, 2.8), 0)
			var ct := create_tween()
			ct.tween_property(chip, "position", up, 0.35).set_ease(Tween.EASE_OUT)
			ct.tween_property(chip, "position", land_at, 0.45).set_ease(Tween.EASE_IN)
			ct.parallel().tween_property(chip, "rotation", Vector3(randf_range(-3, 3), randf_range(-3, 3), 0), 0.8)
			ct.tween_interval(2.5)
			ct.tween_property(chip, "scale", Vector3(0.05, 0.05, 0.05), 0.6)
			ct.tween_callback(chip.queue_free)
		hud.show_toast("Trzask! Łódź uderzyła w skały!"))
	tw.tween_interval(0.9)
	tw.tween_property(_boat, "position", _boat_home, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(_boat, "rotation:y", home_rot + PI * 0.9, 2.6)
	tw.tween_callback(func():
		_boat.rotation.y = home_rot
		_traveling = false
		player.position = _pier_end
		player.rotation.y = atan2(-_pier_dir.x, -_pier_dir.y)
		_refresh_boat_flag()
		hud.show_banner("Rozbita łódź!", "Łódź roztrzaskała się o skały. Odbudujesz ją, gdy przyjdzie jej kolej na karcie celu.")
		create_tween().tween_callback(func(): stat_flag("visit4")).set_delay(4.0)
		sfx.play("stage", 0.0, 0.8)
		hud.refresh())


# ---------- Naprawa łodzi ----------

func _near_pier() -> bool:
	return Vector2(player.position.x - _pier_end.x, player.position.z - _pier_end.z).length() < 2.0


# ---------- Stan wysp i małe projekty ----------

func _state() -> Dictionary:
	var key := str(island)
	if not island_state.has(key):
		island_state[key] = {"site_stage": 0, "site_delivered": {}, "small": {}}
	if not island_state[key].has("chest"):
		island_state[key]["chest"] = {}
	return island_state[key]


func small_state(id: String) -> Dictionary:
	var st := _state()
	if not st.has("small"):
		st["small"] = {}
	if not st.small.has(id):
		st.small[id] = {"stage": 0, "delivered": {}}
	return st.small[id]


func small_stages(id: String) -> Array:
	var base: Array = cfg.boat_stages if id == "boat" and cfg.has("boat_stages") else SMALL_PROJECTS[id].stages
	if difficulty <= 1:
		return base
	var key := "%d_%s" % [island, id]
	if not _scaled_small.has(key):
		var out := []
		for st in base:
			var d: Dictionary = st.duplicate(true)
			for item in d.cost:
				d.cost[item] = int(ceil(int(d.cost[item]) * cost_mult()))
			out.append(d)
		_scaled_small[key] = out
	return _scaled_small[key]


var _scaled_small := {}


# Koszty budów: +50% na każdy poziom trudności (najwyżej ×3).
func cost_mult() -> float:
	return minf(1.0 + 0.5 * (difficulty - 1), 3.0)


# Odrastanie dużych drzew i skał: +25% czasu na poziom.
func respawn_mult() -> float:
	return 1.0 + 0.25 * (difficulty - 1)


func small_done(id: String) -> bool:
	return int(small_state(id).stage) >= small_stages(id).size()


func small_remaining(id: String) -> Dictionary:
	var out := {}
	if small_done(id):
		return out
	var ss := small_state(id)
	var cost: Dictionary = small_stages(id)[int(ss.stage)].cost
	for item in cost:
		var left: int = int(cost[item]) - int(ss.delivered.get(item, 0))
		if left > 0:
			out[item] = left
	return out


func boat_remaining() -> Dictionary:
	return small_remaining("boat")


func _small_pos(id: String) -> Vector3:
	if id == "bigboat":
		return sites["shipyard"].position + Vector3(0, 0, sites["shipyard"].half_ext.y + 0.8)
	return _pier_end if id == "boat" else _wb_pos


func _near_small(id: String) -> bool:
	var p := _small_pos(id)
	return Vector2(player.position.x - p.x, player.position.z - p.z).length() < (2.0 if id == "boat" else 2.3)


func _small_node(id: String) -> Node3D:
	if id == "bigboat":
		return _bigboat_node()
	return _boat if id == "boat" else _workbench


func _small_visual(id: String, stage: int) -> void:
	if id == "bigboat":
		_set_bigboat(stage)
	elif id == "boat":
		_set_boat(stage)
	else:
		_set_workbench(stage)


# Budowle wyspy z danych (wyspy 1–2 mają jedną: "site" w punkcie SITE_POS).
func site_defs() -> Array:
	if cfg.has("sites"):
		return cfg.sites
	return [{"id": "site", "project": cfg.project, "pos": SITE_POS}]


# Aktywna budowla = aktualny cel, a gdy cel to nie budowla, ostatnia z listy.
func _refresh_active_site() -> void:
	var g := current_goal()
	if sites.has(g):
		site = sites[g]
	else:
		site = sites[site_order[-1]]


func _near_any_site(p: Vector3, margin: float) -> bool:
	for sd in site_defs():
		var he := Vector2(3.0, 3.0)
		if sites.has(sd.id):
			he = sites[sd.id].half_ext
		if absf(p.x - sd.pos.x) < he.x + margin and absf(p.z - sd.pos.z) < he.y + margin:
			return true
		# szerszy plac wokół budowli (np. bruk rynku): bez drzew, skał i dekoracji
		var clear: float = float(sd.get("clear", 0.0))
		if clear > 0.0 and Vector2(p.x - sd.pos.x, p.z - sd.pos.z).length() < clear + margin * 0.5:
			return true
	return false


# Pierwszy niedokończony cel na wyspie ("site", "boat", "workbench") albo "" gdy wszystko gotowe.
func current_goal() -> String:
	for g in cfg.goals:
		if sites.has(g):
			if not sites[g].is_complete():
				return g
		elif not small_done(g):
			return g
	return ""


func _refresh_boat_flag() -> void:
	boat_repaired = not cfg.goals.has("boat") or small_done("boat")


# Przenosi 1 sztukę potrzebnego surowca z plecaka do małego projektu.
func _small_deliver_one(id: String) -> Dictionary:
	var need := small_remaining(id)
	var ss := small_state(id)
	for item in need:
		if inventory[item] > 0:
			inventory[item] -= 1
			ss.delivered[item] = int(ss.delivered.get(item, 0)) + 1
			var stage_done := small_remaining(id).is_empty()
			var item_done: bool = not stage_done and int(ss.delivered[item]) >= int(small_stages(id)[int(ss.stage)].cost[item])
			if stage_done:
				ss.stage = int(ss.stage) + 1
				ss.delivered = {}
				_refresh_boat_flag()
				_mark_dirty(true)
			return {"item": item, "item_done": item_done, "stage_done": stage_done}
	return {}


# Wywoływane, gdy ostatni surowiec etapu doleci na miejsce.
func _small_stage_landed(id: String) -> void:
	var ss := small_state(id)
	_small_visual(id, int(ss.stage))
	_pop(_small_node(id), 1.15)
	_shake = 0.35
	if small_done(id):
		sfx.play("fanfare", 0.0)
		_confetti(_small_node(id).global_position + Vector3(0, 2, 0))
		var done_txt: Array = cfg.boat_done if id == "boat" and cfg.has("boat_done") else SMALL_PROJECTS[id].done
		hud.show_banner(done_txt[0], done_txt[1])
		_refresh_active_site()
		if id == "boat":
			stat_flag("boat")
		elif id == "bigboat":
			stat_flag("big_boat")
			_set_boat(2)
			_spawn_npc(true)
		elif id == "workbench":
			stat_flag("workbench")
	else:
		sfx.play("stage", 0.0)
		hud.show_toast("Etap ukończony: %s!" % small_stages(id)[int(ss.stage) - 1].name)
	hud.refresh()


# Delikatne „pop”: powiększenie i powrót.
func _pop(node: Node3D, amount := 1.08) -> void:
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector3(amount, amount * 1.05, amount), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# Dolny komunikat: krótka wskazówka, co zrobić teraz (karta u góry mówi, CO jest celem).
func next_hint() -> String:
	var g := current_goal()
	if g == "":
		return str(cfg.get("next_hint", "Rozwijaj ulepszenia albo wypłyń dalej."))
	if sites.has(g):
		if sites[g].remaining().has("deski") and _workbench:
			return "Stań przy warsztacie z drewnem w plecaku, a zrobisz deski."
		var cst := _crafted_need(sites[g].remaining())
		if not cst.is_empty():
			return craft_note(cst)
		var imp := import_note(sites[g].remaining())
		if imp != "":
			return imp
		return "Zbierz surowce z karty u góry. Strzałka pokaże, dokąd je zanieść."
	if g == "boat":
		return "Zanieś surowce na koniec pomostu. Strzałka pokaże drogę."
	return "Zanieś surowce tam, gdzie pokazuje strzałka."


# Co pokazać w karcie celu.
func goal_info() -> Dictionary:
	var g := current_goal()
	if sites.has(g):
		var bs: Node3D = sites[g]
		var st: Dictionary = bs.stages[bs.stage]
		var rows := []
		for item in st.cost:
			rows.append([item, int(bs.delivered.get(item, 0)), int(st.cost[item])])
		var note := "Zbieraj surowce i zanieś je na plac budowy."
		if st.cost.has("deski"):
			note = "Deski zrobisz z drewna przy warsztacie stolarskim."
		var cst := _crafted_need(bs.remaining())
		if not cst.is_empty():
			note = craft_note(cst)
		var imp := import_note(bs.remaining())
		if imp != "":
			note = imp
		return {"title": "%s · etap %d/%d: %s" % [bs.project_name, bs.stage + 1, bs.stages.size(), st.name],
			"rows": rows, "note": note}
	if g != "":
		var pr: Dictionary = SMALL_PROJECTS[g]
		var ss := small_state(g)
		var pst: Array = small_stages(g)
		var bs: Dictionary = pst[int(ss.stage)]
		var rows := []
		for item in bs.cost:
			rows.append([item, int(ss.delivered.get(item, 0)), int(bs.cost[item])])
		var title: String = "%s · etap %d/%d: %s" % [pr.name, int(ss.stage) + 1, pst.size(), bs.name] if pst.size() > 1 \
			else "%s: %s" % [pr.name, bs.name]
		var snote: String = str(cfg.boat_note) if g == "boat" and cfg.has("boat_note") else pr.note
		var cst := _crafted_need(small_remaining(g))
		if not cst.is_empty():
			snote = craft_note(cst)
		return {"title": title, "rows": rows, "note": snote}
	return {"title": cfg.all_done[0], "rows": [], "note": cfg.all_done[1]}


func _mark_dirty(now := false) -> void:
	_dirty = true
	if now:
		_save_cd = 0.0


func _update_boat_interaction() -> void:
	var near := Vector2(player.position.x - _pier_end.x, player.position.z - _pier_end.z).length() < 1.8
	hud.set_sail_visible(near and boat_repaired and not hud.modal_open())
	if near and not boat_repaired and not _boat_warned:
		_boat_warned = true
		if sites.has(current_goal()):
			hud.show_toast("Łódź jest rozbita. Najpierw: %s." % sites[current_goal()].project_name.to_lower())
		else:
			var has_any := false
			for item in boat_remaining():
				if inventory[item] > 0:
					has_any = true
			if not has_any:
				hud.show_toast("Do naprawy brakuje: " + cost_text(boat_remaining()))
	if not near:
		_boat_warned = false


func _update_arrow() -> void:
	var target := Vector3.INF
	_gps_site = false
	var g := current_goal()
	if sites.has(g):
		var need: Dictionary = site.remaining()
		var carrying := false
		for item in need:
			if inventory[item] > 0:
				carrying = true
		var far := Vector2(player.position.x - site.position.x, player.position.z - site.position.z).length() > 5.0
		if need.has("deski") and inventory.deski == 0 and inventory.drewno > 0 and _workbench:
			# brakuje desek, a w plecaku jest drewno: prowadź do warsztatu
			target = _wb_pos + Vector3(0, 2.6, 0)
		elif _craft_target(need) != Vector3.INF:
			target = _craft_target(need)
		elif carrying and far:
			target = site.position + Vector3(0, maxf(site.built_top, 1.0) + 1.6, 0)
			_gps_site = true
	elif g != "":
		var carrying_small := false
		for item in small_remaining(g):
			if inventory[item] > 0:
				carrying_small = true
		if _craft_target(small_remaining(g)) != Vector3.INF:
			target = _craft_target(small_remaining(g))
		elif carrying_small:
			target = _small_pos(g) + Vector3(0, 2.4, 0)
	else:
		target = _pier_end + Vector3(0, 2.4, 0)
	_update_gps(target)
	if target == Vector3.INF or Vector2(player.position.x - target.x, player.position.z - target.z).length() < 2.0:
		_arrow.visible = false
		return
	_arrow.visible = true
	_arrow.position = target + Vector3(0, absf(sin(_t * 4.0)) * 0.5, 0)
	_arrow.rotation.y = _t * 2.0


# ---------- Czy coś zasłania postać? (budowla, korona drzewa, skała, warsztat) ----------

func _player_hidden() -> bool:
	var from := camera.global_position
	var to := player.global_position + Vector3(0, 0.9, 0)
	for id in sites:
		var bs: Node3D = sites[id]
		if bs.built_top > 0.5 and bs.solid:
			var box := AABB(bs.position - Vector3(bs.half_ext.x, 0, bs.half_ext.y),
				Vector3(bs.half_ext.x * 2.0, bs.built_top, bs.half_ext.y * 2.0))
			if box.grow(0.3).intersects_segment(from, to):
				return true
	for r in resources:
		if not r.is_available() or r.position.y < -0.1:
			continue
		var c: Vector3 = r.position
		if Vector2(c.x - to.x, c.z - to.z).length() > 7.0:
			continue
		if r.item == "drewno":
			if _segment_hits_sphere(from, to, c + Vector3(0, r.canopy.x, 0), r.canopy.y):
				return true
		elif AABB(c - Vector3(r.radius * 0.85, 0, r.radius * 0.85), Vector3(r.radius * 1.7, r.radius * 1.7, r.radius * 1.7)).intersects_segment(from, to):
			return true
	if _workbench and AABB(_wb_pos - Vector3(0.9, 0, 0.5), Vector3(1.8, 1.1, 1.0)).intersects_segment(from, to):
		return true
	return false


func _segment_hits_sphere(a: Vector3, b: Vector3, c: Vector3, r: float) -> bool:
	var ab := b - a
	var t := clampf((c - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return (a + ab * t).distance_to(c) < r


# ---------- GPS: przesuwające się strzałki na ziemi od postaci do celu ----------

const GPS_COUNT := 10
const GPS_STEP := 1.3


func _make_gps() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.78, 0.15, 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in GPS_COUNT:
		var a := Node3D.new()
		# strzałka ">" z dwóch płaskich belek, skierowana w +Z
		for side in [-1, 1]:
			var bar := MeshInstance3D.new()
			bar.mesh = Vox.box_mesh(Vector3(0.14, 0.03, 0.55))
			bar.material_override = m
			bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bar.position = Vector3(side * 0.16, 0, -0.1)
			bar.rotation.y = -side * 0.75
			a.add_child(bar)
		a.visible = false
		add_child(a)
		_gps.append(a)


func _update_gps(target: Vector3) -> void:
	var show := target != Vector3.INF
	var goal := Vector2.ZERO
	if show:
		if _gps_site:
			# najbliższy punkt na brzegu placu budowy
			var lx: float = site.half_ext.x + 0.8
			var lz: float = site.half_ext.y + 0.8
			var sp := site.position
			goal = Vector2(clampf(player.position.x, sp.x - lx, sp.x + lx), clampf(player.position.z, sp.z - lz, sp.z + lz))
		else:
			goal = Vector2(target.x, target.z)
		var via := route_point(player.position, Vector3(goal.x, 0, goal.y))
		goal = Vector2(via.x, via.z)
	var from := Vector2(player.position.x, player.position.z)
	var dist := from.distance_to(goal)
	if not show or dist < 2.5:
		for a in _gps:
			a.visible = false
		return
	var dir := (goal - from) / dist
	var scroll := fmod(_t * 1.6, GPS_STEP)
	for i in GPS_COUNT:
		var a: Node3D = _gps[i]
		var d := 1.0 + i * GPS_STEP + scroll
		if d > dist - 1.0:
			a.visible = false
			continue
		var p := from + dir * d
		var on_land := _land.has(Vector2i(p.round()))
		a.visible = true
		a.position = Vector3(p.x, 0.05 if on_land else -0.64, p.y)
		a.rotation.y = atan2(dir.x, dir.y)
		# zanikanie na końcach ścieżki
		var fade := clampf(minf(d - 0.8, dist - 1.0 - d) / 1.2, 0.0, 1.0)
		a.scale = Vector3.ONE * (0.6 + 0.4 * fade)


func _on_stage_completed(index: int, id := "site") -> void:
	var bs: Node3D = sites[id]
	_refresh_active_site()
	_mark_dirty(true)
	_shake = 0.35
	if not bs.is_complete():
		sfx.play("stage", 0.0)
		hud.show_toast("Etap ukończony: %s!" % bs.stages[index].name)
	hud.refresh()


# Gotowa budowla: skutki w świecie (np. most otwiera drugi brzeg, mieszkańcy).
func _was_built(id: String) -> bool:
	if stats.get("done_%d_%s" % [island, id], 0) > 0:
		return true
	if id == "site":
		return stats.get("shack" if island == 1 else "house", 0) > 0
	return false


func _on_site_built(id: String) -> void:
	_label_site(id, true)
	stat_flag("done_%d_%s" % [island, id], true)
	if id == "bridge":
		_open_bridge()   # mostek (wyspa 3) i kamienny most (wyspa 5): po ukończeniu jest lądem
	if sites[id].project == "bridge":
		stat_flag("bridge")
	if sites[id].project == "herb_hut":
		stat_flag("herb_hut")
	if island == 3 and id == site_order[-1]:
		_spawn_npc(true)
	_unlock_site(id, true)
	if sites[id].project in ["boardwalk", "stilt_harbor"]:
		_open_walkway(id)
	if sites[id].project == "stilt_harbor":
		stat_flag("fisher")
		_spawn_npc(true)
	if sites[id].project == "merchant_palace":
		_make_dome_glow(true)
		stat_flag("merchant")
		_spawn_npc(true)
	if sites[id].project == "town_hall":
		_spawn_npc(true)
	if sites[id].project == "town_square":
		_make_fountain_jets()
	if sites[id].project == "royal_palace":
		_make_crown_glow()
		if int(stats.get("finale", 0)) == 0:
			stat_flag("finale")
			get_tree().create_timer(3.5).timeout.connect(_start_finale)
	if sites[id].project == "windmill":
		_make_sails(true)
	if sites[id].project == "shipyard":
		_set_bigboat(0)
	if sites[id].project == "cable_car":
		_make_gondola()
	if sites[id].project == "lighthouse":
		_light_lantern()
		stat_flag("keeper")
		_spawn_npc(true)
	if sites[id].project == "lantern":
		_light_lantern()
	if sites[id].project == "mill":
		_make_wheel(true)
		stat_flag("miller")
		_spawn_npc(true)
	if sites[id].project == "forge":
		stat_flag("smith")
		_spawn_npc(true)
	hud.refresh()


# ---------- Wyznaczanie drogi (pomocnik) ----------

# Siatka 1 x 1 po komórkach wyspy: woda, góry, budowle, warsztat, skrzynka i surowce są przeszkodami.
func rebuild_paths() -> void:
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(GRID_MIN, GRID_MIN, GRID_SIZE, GRID_SIZE)
	_astar.cell_size = Vector2.ONE
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	for x in range(GRID_MIN, GRID_MIN + GRID_SIZE):
		for z in range(GRID_MIN, GRID_MIN + GRID_SIZE):
			if not _land.has(Vector2i(x, z)):
				_astar.set_point_solid(Vector2i(x, z), true)
	for id in sites:
		var bs: Node3D = sites[id]
		if not bs.solid:
			continue
		var he: Vector2 = bs.half_ext + Vector2(0.9, 0.9)   # tyle, ile odpycha push_out_point (+0.4) i pół komórki
		for x in range(floori(bs.position.x - he.x), ceili(bs.position.x + he.x) + 1):
			for z in range(floori(bs.position.z - he.y), ceili(bs.position.z + he.y) + 1):
				if absf(x - bs.position.x) < he.x and absf(z - bs.position.z) < he.y:
					_set_solid(Vector2i(x, z))
	if _workbench:
		_set_solid(Vector2i(roundi(_wb_pos.x), roundi(_wb_pos.z)))
	for r in resources:
		if r.locked or not _on_land(r.position):
			continue
		var c := Vector2i(roundi(r.position.x), roundi(r.position.z))
		_set_solid(c)
		if r.radius > 1.0:
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				_set_solid(c + d)


func _set_solid(c: Vector2i) -> void:
	if _astar.is_in_boundsv(c):
		_astar.set_point_solid(c, true)


# Droga z punktu do punktu jako lista punktów w świecie (bez punktu startowego).
func find_path(from: Vector3, to: Vector3) -> Array:
	if _astar == null:
		return []
	var a := Vector2i(roundi(from.x), roundi(from.z))
	var b := Vector2i(roundi(to.x), roundi(to.z))
	if not _astar.is_in_boundsv(a) or not _astar.is_in_boundsv(b):
		return []
	# start i cel mogą leżeć „w przeszkodzie” (np. przy drzewie): odblokuj je na chwilę
	var a_solid := _astar.is_point_solid(a)
	var b_solid := _astar.is_point_solid(b)
	_astar.set_point_solid(a, false)
	_astar.set_point_solid(b, false)
	var ids := _astar.get_id_path(a, b, true)
	_astar.set_point_solid(a, a_solid)
	_astar.set_point_solid(b, b_solid)
	var out := []
	for i in range(1, ids.size()):
		out.append(Vector2(ids[i].x, ids[i].y))
	return out


# Kładka (wyspa 5) i przystań (wyspa 6): po ukończeniu po pomoście się chodzi, a nie pływa.
func _open_walkway(id: String) -> void:
	var bs: Node3D = sites[id]
	var he: Vector2 = bs.half_ext
	for x in range(floori(bs.position.x - he.x + 0.5), ceili(bs.position.x + he.x - 0.5) + 1):
		for z in range(floori(bs.position.z - he.y + 0.5), ceili(bs.position.z + he.y - 0.5) + 1):
			_land[Vector2i(x, z)] = true
	if _astar:
		rebuild_paths()


func _open_bridge() -> void:
	# pomost mostka staje się lądem (postać nie płynie, tylko idzie)
	var b: Vector3 = sites["bridge"].position
	var hz: float = sites["bridge"].half_ext.y
	for x in range(roundi(b.x) - 1, roundi(b.x) + 2):
		for z in range(floori(b.z - hz), ceili(b.z + hz) + 1):
			_land[Vector2i(x, z)] = true
	if _astar:
		rebuild_paths()


func _on_project_completed(_id := "") -> void:
	_refresh_active_site()
	_mark_dirty(true)
	hud.refresh()


# Ostatni klocek dachu wylądował: szałas podskakuje, gra dżingiel, pojawia się duży napis.
# Ostatni klocek budowli wylądował: podskok, dżingiel, duży napis.
func _on_build_finished(id := "site") -> void:
	var bs: Node3D = sites[id]
	_pop(bs, 1.08)
	sfx.play("fanfare", 0.0)
	_shake = 0.5
	_confetti(bs.position + Vector3(0, bs.built_top, 0))
	# ostatnia budowla wyspy: tekst z danych wyspy; wcześniejsze: tekst budowli
	var last_site: bool = site_order[-1] == id
	if last_site and cfg.has("site_done"):
		hud.show_banner(cfg.site_done[0], cfg.site_done[1])
	else:
		hud.show_banner(bs.done_text[0], bs.done_text[1])
	_refresh_active_site()
	_on_site_built(id)
	if island <= 2:
		stat_flag("shack" if island == 1 else "house")
	if island == 2:
		_spawn_npc(true)
	hud.refresh()


func _on_block_placed(pos: Vector3, id := "site") -> void:
	var world: Vector3 = sites[id].to_global(pos)
	for i in 4:
		var c := Vox.cube(Color(0.9, 0.85, 0.75), world + Vector3(0, -0.45, 0), Vector3(0.14, 0.14, 0.14))
		add_child(c)
		var dir := Vector3(cos(i * PI / 2.0 + 0.4), 0, sin(i * PI / 2.0 + 0.4))
		var tw := create_tween().set_parallel(true)
		tw.tween_property(c, "position", c.position + dir * 0.8 + Vector3(0, 0.25, 0), 0.35)
		tw.tween_property(c, "scale", Vector3(0.05, 0.05, 0.05), 0.35)
		tw.chain().tween_callback(c.queue_free)
	sfx.play("place", 0.03, 0.9)


# ---------- Podróż ----------

func start_voyage() -> void:
	if _traveling or not boat_repaired:
		return
	var options := []
	for id in Islands.ISLANDS:
		if id == island:
			options.append({"id": id, "name": Islands.ISLANDS[id].name, "enabled": false, "hint": "", "here": true})
			continue
		var unlocked: bool = visited.has(id) or (id == island + 1 and current_goal() == "")
		options.append({"id": id, "name": Islands.ISLANDS[id].name, "enabled": unlocked,
			"hint": "" if unlocked else "Najpierw ukończ cele na tej wyspie"})
	for id in Islands.COMING:
		options.append({"id": id, "name": Islands.COMING[id], "enabled": false, "hint": "wkrótce"})
	hud.show_voyage(options)


# Rejs na wybraną wyspę: łódź odpływa, ekran ściemnia się, wczytuje się nowa wyspa.
func sail_to(dest: int) -> void:
	if _traveling:
		return
	_traveling = true
	hud.set_sail_visible(false)
	_arrow.visible = false
	player.swimming = false
	player.working = false
	player.rotation.y = _boat.rotation.y
	save_game()
	sfx.play("splash", 0.0)
	# piana i ślad za łodzią
	_wake = _fx_particles(Color(0.95, 0.98, 1.0, 0.9), 60, 1.4, 0.22, 1.2, Vector3.ZERO)
	_wake.position = _boat.position + Vector3(0, -0.5, 0)
	_wake.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_wake.emission_box_extents = Vector3(0.6, 0.05, 0.6)
	add_child(_wake)
	_wake.emitting = true
	var out := _boat_home + Vector3(_pier_dir.x, 0, _pier_dir.y) * 20.0
	var tw := create_tween()
	var spd: float = 0.5 if int(stats.get("big_boat", 0)) > 0 else 1.0   # większa łódź: 2× szybciej
	tw.tween_property(_boat, "position", out, 4.0 * spd).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	var dcfg := Islands.get_island(dest)
	var t2 := create_tween()
	t2.tween_interval(2.4 * spd)
	t2.tween_callback(func():
		hud.fade_to(1.0, 1.2, "Wyspa %d · %s" % [dest, dcfg.name], "Płyniemy…"))
	t2.tween_interval(2.2 * maxf(spd, 0.7))
	t2.tween_callback(func():
		stat_add("voyages")
		island = dest
		save_game()
		arrive_island = dest
		get_tree().reload_current_scene())


# ---------- Efekty ----------

# Kosteczki lecą do dowolnego punktu (np. do pomocnika).
func _spawn_chips_to(item: String, from: Vector3, to: Vector3) -> void:
	for i in 2:
		var c := Vox.cube(ITEM_COLORS[item], from, Vector3(0.14, 0.14, 0.14))
		add_child(c)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(c, "position", to, 0.4 + i * 0.08).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(c, "scale", Vector3(0.3, 0.3, 0.3), 0.45)
		tw.chain().tween_callback(c.queue_free)


# Kosteczki surowca lecą z drzewa/skały do plecaka postaci.
func _spawn_chips(item: String, from: Vector3) -> void:
	for i in 3:
		var c := Vox.cube(ITEM_COLORS[item], from + Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(0, 0.4), _rng.randf_range(-0.3, 0.3)), Vector3(0.16, 0.16, 0.16))
		add_child(c)
		var dur := 0.35 + i * 0.06
		var tw := create_tween().set_parallel(true)
		tw.tween_method(func(k: float):
			var bag: Vector3 = player.position + Vector3(0, 1.1, 0)
			var p: Vector3 = c.get_meta("start").lerp(bag, k)
			p.y += sin(k * PI) * 1.0
			c.position = p, 0.0, 1.0, dur)
		tw.tween_property(c, "rotation", Vector3(4, 5, 0), dur)
		c.set_meta("start", c.position)
		tw.chain().tween_callback(c.queue_free)
		if i == 2:
			tw.chain().tween_callback(func():
				sfx.play("pickup", 0.1, 0.6)
				player.bag_bump())


func _fly_item(item: String, pitch := 1.0, finished_item := false, target := Vector3.INF, small_stage_done := false, small_id := "") -> void:
	var c := Vox.cube(ITEM_COLORS[item], player.position + Vector3(0, 1.3, 0), Vector3(0.3, 0.3, 0.3))
	add_child(c)
	var to_boat := target != Vector3.INF
	var end := target + Vector3(_rng.randf_range(-0.4, 0.4), 0, _rng.randf_range(-0.4, 0.4)) if to_boat \
		else site.position + Vector3(_rng.randf_range(-1.5, 1.5), 1.0 + site.stage * 1.2, _rng.randf_range(-1.5, 1.5))
	var dur := 0.8
	var tw := create_tween().set_parallel(true)
	tw.tween_property(c, "position:x", end.x, dur)
	tw.tween_property(c, "position:z", end.z, dur)
	tw.tween_property(c, "position:y", maxf(c.position.y, end.y) + 1.6, dur * 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(c, "rotation", Vector3(2, 3, 0), dur)
	tw.chain().tween_property(c, "position:y", end.y, dur * 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.chain().tween_callback(func():
		sfx.play("deliver", 0.0, 0.45, pitch)
		if to_boat:
			sfx.play("place", 0.03, 0.9)    # stuk młotka przy łodzi
			_pop(_small_node(small_id) if small_id != "" else _boat, 1.05)
		if finished_item:
			sfx.play("item_done", 0.0, 0.8)
			_float_text("%s gotowe!" % ITEM_NAMES[item], (target if to_boat else site.position) + Vector3(0, 2.5 if to_boat else 3.5, 0))
		if small_stage_done:
			_small_stage_landed(small_id))
	tw.chain().tween_property(c, "scale", Vector3(0.01, 0.01, 0.01), 0.12)
	tw.chain().tween_callback(c.queue_free)


func _float_text(text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 48
	l.pixel_size = 0.012
	l.outline_size = 22
	l.outline_modulate = Color(0.04, 0.06, 0.10, 0.95)
	l.position = pos
	add_child(l)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "position", pos + Vector3(0, 1.2, 0), 0.9)
	tw.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)


func _confetti(origin: Vector3) -> void:
	var colors := [Color(1, 0.3, 0.3), Color(1, 0.85, 0.2), Color(0.3, 0.8, 1), Color(0.5, 1, 0.4), Color(1, 0.5, 0.9)]
	for i in 50:
		var c := Vox.cube(colors[i % colors.size()], origin, Vector3(0.2, 0.2, 0.2))
		add_child(c)
		var end := origin + Vector3(_rng.randf_range(-6, 6), 0, _rng.randf_range(-6, 6))
		end.y = 0.1
		var tw := create_tween().set_parallel(true)
		tw.tween_property(c, "position:x", end.x, 1.4)
		tw.tween_property(c, "position:z", end.z, 1.4)
		tw.tween_property(c, "position:y", origin.y + 3.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(c, "rotation", Vector3(_rng.randf() * 8, _rng.randf() * 8, 0), 1.4)
		tw.chain().tween_property(c, "position:y", 0.1, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.chain().tween_interval(1.5)
		tw.chain().tween_callback(c.queue_free)


# ---------- Ustawienia, zapis, menu ----------

func apply_settings() -> void:
	sfx.sound_volume = float(settings.sound)
	sfx.music_volume = float(settings.music)
	sfx.apply_volumes()
	Engine.max_fps = int(settings.fps)
	# jakość grafiki: „szybka” wyłącza blask, efekt miniatury, wiatr, cienie chmur i świetliki
	Gfx.apply_quality(settings.get("gfx", "high") == "high")
	if _env:
		_env.glow_enabled = Gfx.high
	# wygładzanie krawędzi (MSAA 4x) w jakości „ładnej”
	get_viewport().msaa_3d = Viewport.MSAA_4X if Gfx.high else Viewport.MSAA_DISABLED


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))


func _load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text()) if f else null
	if data is Dictionary:
		settings.sound = clampf(float(data.get("sound", 0.8)), 0.0, 1.0)
		settings.music = clampf(float(data.get("music", 0.5)), 0.0, 1.0)
		settings.fps = 30 if int(data.get("fps", 60)) == 30 else 60
		settings.gfx = "low" if str(data.get("gfx", "high")) == "low" else "high"


func save_game() -> void:
	_dirty = false
	_save_cd = 2.0
	# Budowle w scenie należą do _world_island. W trakcie rejsu `island` wskazuje już
	# wyspę docelową, więc nie wolno ich zapisać pod jej numerem (stąd znikał dom z wyspy 2).
	var wkey := str(_world_island)
	if not island_state.has(wkey):
		island_state[wkey] = {"site_stage": 0, "site_delivered": {}, "small": {}, "chest": {}}
	var st: Dictionary = island_state[wkey]
	if not sites.is_empty():
		var sd := {}
		for id in sites:
			sd[id] = {"stage": sites[id].stage, "delivered": sites[id].delivered, "project": sites[id].project}
		st["sites"] = sd
		if sites.has("site"):    # zgodność ze starszymi zapisami
			st.site_stage = sites["site"].stage
			st.site_delivered = sites["site"].delivered
	var data := {"version": GAME_VERSION, "save_version": 3, "island": island, "visited": visited,
		"inventory": inventory, "levels": levels, "islands": island_state,
		"stats": stats, "achievements": achievements, "difficulty": difficulty}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func _read_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text()) if f else null
	return data if data is Dictionary else {}


# Zapisy sprzed 0.10 miały 3–5 dużych poziomów ulepszeń. Przeliczamy je na nową skalę
# (najbliższy nowy poziom o tej samej lub mniejszej sile), nie wyżej niż pozwala wyspa.
func _migrate_levels_v3() -> void:
	var old := {"plecak": [12, 16, 22, 28, 35], "narzedzia": [0.90, 0.74, 0.60, 0.50, 0.40],
		"buty": [3.5, 4.0, 4.6, 5.2, 5.8], "pletwy": [3.0, 5.0, 7.0], "pomocnik": [0.0, 3.0, 2.2, 1.5]}
	for id in levels:
		var ov: Array = old[id]
		var old_v: float = float(ov[clampi(levels[id], 0, ov.size() - 1)])
		var vals: Array = _upg(id).values
		var lower_better: bool = id in ["narzedzia", "pomocnik"]
		var new_lvl := 0
		for i in vals.size():
			var v: float = float(vals[i])
			if id == "pomocnik" and old_v <= 0.0:
				break
			var ok: bool = (v >= old_v - 0.001) if lower_better else (v <= old_v + 0.001)
			if ok:
				new_lvl = i
		if id == "pomocnik" and old_v > 0.0:
			new_lvl = maxi(new_lvl, 1)
		levels[id] = mini(new_lvl, maxi(level_cap(id), 0 if id == "pomocnik" and old_v <= 0.0 else 1))


func _load_game(data: Dictionary) -> void:
	if not data.is_empty():
		for k in inventory:
			inventory[k] = int(data.get("inventory", {}).get(k, 0))
		for k in levels:
			levels[k] = clampi(int(data.get("levels", {}).get(k, 0)), 0, _upg(k).values.size() - 1)
		visited = []
		for v in data.get("visited", [1]):
			visited.append(int(v))
		if not visited.has(1):
			visited.append(1)
		if int(data.get("save_version", 1)) < 3:
			_migrate_levels_v3()
		for k in data.get("stats", {}):
			# pora doby i czas gry są ułamkowe; reszta to liczniki
			stats[k] = float(data.stats[k]) if k in ["day", "play_time"] else int(data.stats[k])
		achievements = []
		for a in data.get("achievements", []):
			achievements.append(str(a))
		if data.has("islands"):
			island_state = data.islands
		else:
			# zapisy z 0.03-0.08: tylko wyspa 1
			var old_repaired := bool(data.get("boat", false))
			var boat_st := int(data.get("boat_stage", 2 if old_repaired else 0))
			island_state = {"1": {"site_stage": int(data.get("stage", 0)), "site_delivered": data.get("delivered", {}),
				"small": {"boat": {"stage": boat_st, "delivered": data.get("boat_delivered", {})}}}}
	if not visited.has(island):
		pass   # pierwszy przyjazd obsługuje _ready (baner z nazwą wyspy)
	var st := _state()
	var saved_sites: Dictionary = st.get("sites", {})
	for id in sites:
		var stage := 0
		var raw := {}
		if saved_sites.has(id) and str(saved_sites[id].get("project", sites[id].project)) == sites[id].project:
			stage = int(saved_sites[id].get("stage", 0))
			raw = saved_sites[id].get("delivered", {})
		elif id == "site":
			stage = int(st.get("site_stage", 0))
			raw = st.get("site_delivered", {})
		var delivered := {}
		for k in raw:
			delivered[k] = int(raw[k])
		# Naprawa zapisów zepsutych przez rejs (0.09–0.11): jeśli budowla była już ukończona,
		# przywróć ją w całości.
		if _was_built(id) and stage < sites[id].stages.size():
			stage = sites[id].stages.size()
			delivered = {}
		sites[id].restore(stage, delivered)
	for id in st.get("small", {}):
		var ss: Dictionary = st.small[id]
		ss.stage = int(ss.get("stage", 0))
		var d := {}
		for k in ss.get("delivered", {}):
			d[k] = int(ss.delivered[k])
		ss.delivered = d
	_refresh_boat_flag()
	_sync_progress_stats()


func new_game() -> void:
	pending_difficulty = 1
	_restart()


# Po ukończeniu gry: od nowa, na wyższym poziomie trudności.
func new_game_plus() -> void:
	pending_difficulty = difficulty + 1
	_restart()


# Zapis i powrót do ekranu startowego.
func exit_to_title() -> void:
	get_tree().paused = false
	save_game()
	arrive_island = 0
	skip_title = false
	intro_shown = true
	get_tree().reload_current_scene()


func _restart() -> void:
	get_tree().paused = false
	arrive_island = 0
	skip_title = true
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	get_tree().reload_current_scene()


func quit_game() -> void:
	save_game()
	save_settings()
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if site:
			save_game()
		save_settings()


# ---------- Sprawdzanie nowej wersji (GitHub) ----------

func _check_for_update() -> void:
	if FileAccess.file_exists(UPDATE_FILE):
		DirAccess.remove_absolute(UPDATE_FILE)   # sprzątanie po poprzedniej aktualizacji
	if OS.has_feature("editor") or DisplayServer.get_name() == "headless":
		return
	var req := HTTPRequest.new()
	req.timeout = 8.0
	add_child(req)
	req.request_completed.connect(func(result: int, code: int, _headers, body: PackedByteArray):
		req.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			return
		var data = JSON.parse_string(body.get_string_from_utf8())
		if not (data is Dictionary):
			return
		var tag := str(data.get("tag_name", "")).trim_prefix("v")
		if _version_newer(tag, GAME_VERSION):
			var apk_url := ""
			var apk_size := 0
			for a in data.get("assets", []):
				if str(a.get("name", "")).ends_with(".apk"):
					apk_url = str(a.get("browser_download_url", ""))
					apk_size = int(a.get("size", 0))
			_update_info = {"version": tag, "page": str(data.get("html_url", "")), "apk": apk_url, "size": apk_size}
			hud.show_update(tag, apk_size))
	req.request(UPDATE_URL, ["User-Agent: IslandHutHop", "Accept: application/vnd.github+json"])


# ---------- Wbudowana aktualizacja: pobranie APK i otwarcie instalatora Androida ----------

var _update_info := {}
var _download: HTTPRequest


func start_update() -> void:
	if _update_info.is_empty():
		return
	save_game()
	save_settings()
	if not OS.has_feature("android") or _update_info.apk == "":
		OS.shell_open(_update_info.page)   # na komputerze: strona wydania
		return
	if _download:
		return
	_download = HTTPRequest.new()
	_download.process_mode = Node.PROCESS_MODE_ALWAYS
	_download.use_threads = true
	_download.download_file = UPDATE_FILE
	_download.max_redirects = 10
	add_child(_download)
	_download.request_completed.connect(_on_update_downloaded)
	var err := _download.request(_update_info.apk, ["User-Agent: IslandHutHop"])
	if err != OK:
		_update_failed("Nie udało się rozpocząć pobierania.")


func update_progress() -> float:
	if _download == null:
		return -1.0
	var total: int = _update_info.size if _update_info.size > 0 else _download.get_body_size()
	return clampf(float(_download.get_downloaded_bytes()) / maxf(total, 1), 0.0, 1.0)


func _on_update_downloaded(result: int, code: int, _headers, _body) -> void:
	_download.queue_free()
	_download = null
	var f := FileAccess.open(UPDATE_FILE, FileAccess.READ)
	var size := f.get_length() if f else 0
	if f:
		f.close()
	if result != HTTPRequest.RESULT_SUCCESS or code != 200 or size == 0 \
			or (_update_info.size > 0 and size != _update_info.size):
		_update_failed("Pobieranie się nie udało (kod %d)." % code)
		return
	hud.update_downloaded()
	install_update()


func install_update() -> void:
	# Ścieżka zaczynająca się od "/" otwiera plik przez FileProvider w instalatorze Androida.
	var err := OS.shell_open(ProjectSettings.globalize_path(UPDATE_FILE))
	if err != OK:
		_update_failed("Nie udało się otworzyć instalatora.")


func _update_failed(msg: String) -> void:
	hud.update_failed(msg)


func open_update_page() -> void:
	OS.shell_open(_update_info.apk if _update_info.apk != "" else _update_info.page)


static func _version_newer(a: String, b: String) -> bool:
	var pa := a.split(".")
	var pb := b.split(".")
	for i in maxi(pa.size(), pb.size()):
		var x := int(pa[i]) if i < pa.size() else 0
		var y := int(pb[i]) if i < pb.size() else 0
		if x != y:
			return x > y
	return false
