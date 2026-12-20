# Plac budowy wielkiego projektu (na wyspie 1: szałas).
# Projekt ma etapy. Każdy etap kosztuje surowce, a klocki pojawiają się
# jeden po drugim w miarę dostarczania surowców.
extends Node3D

# Mnożnik kosztów budów (poziom trudności, ustawia main przed tworzeniem budów).
static var cost_mult := 1.0

signal stage_completed(index: int)
signal project_completed
signal block_placed(pos: Vector3)
signal build_finished   # ostatni klocek całej budowli wylądował (czas na efekt ukończenia)

const Vox = preload("res://scripts/voxel.gd")

const ITEM_NAMES := {"drewno": "Drewno", "liscie": "Liście", "kamien": "Kamień", "glina": "Glina", "len": "Len", "deski": "Deski", "grzyby": "Grzyby", "ziola": "Zioła", "zywica": "Żywica", "ruda": "Ruda", "wegiel": "Węgiel", "sztabki": "Sztabki", "trzcina": "Trzcina", "piasek": "Piasek", "cegly": "Cegły", "koral": "Koral", "muszle": "Muszle", "perly": "Perły", "granit": "Granit", "lod": "Lód", "szklo": "Szkło", "lupek": "Łupek", "piora": "Pióra", "plotno": "Płótno", "piaskowiec": "Piaskowiec", "zloto": "Złoto", "klejnoty": "Klejnoty", "marmur": "Marmur"}

var project_name := "Szałas"
var stages := []          # [{name, cost: {item: n}, blocks: [{pos, color}]}]
var stage := 0            # aktualny etap
var delivered := {}       # ile dostarczono w aktualnym etapie
var half_size := 2.5      # połowa szerokości podstawy (do kolizji)
var half_ext := Vector2(2.5, 2.5)   # połowa wymiarów podstawy w X i Z
var solid := true         # false dla mostu (po nim się chodzi)
var done_text := ["Budowla ukończona!", ""]
var project := "shack"    # "shack" (wyspa 1) albo "house" (wyspa 2); ustawiane przed dodaniem do sceny

var _label: Label3D
var _nodes := []          # klocki aktualnego etapu (najpierw jako "duchy")
var _shown := 0
var _queue := []          # klocki czekające na pojawienie się (po jednym, każdy z dźwiękiem)
var _queue_cd := 0.0
var _announce := false
var built_top := 0.0      # wysokość najwyższego postawionego klocka (do sprawdzania zasłaniania postaci)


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
	match project:
		"house": _define_house()
		"dryer": _define_dryer()
		"bridge": _define_bridge()
		"garden": _define_garden()
		"herb_hut": _define_herb_hut()
		"mine": _define_mine()
		"furnace": _define_furnace()
		"forge": _define_forge()
		"stone_house": _define_stone_house()
		"boardwalk": _define_boardwalk()
		"brickworks": _define_brickworks()
		"stone_bridge": _define_stone_bridge()
		"mill": _define_mill()
		"fishing_hut": _define_fishing_hut()
		"smokehouse": _define_smokehouse()
		"lantern": _define_lantern()
		"stilt_harbor": _define_stilt_harbor()
		"shelter": _define_shelter()
		"glassworks": _define_glassworks()
		"cable_car": _define_cable_car()
		"lighthouse": _define_lighthouse()
		"loom": _define_loom()
		"sailmaker": _define_sailmaker()
		"windmill": _define_windmill()
		"shipyard": _define_shipyard()
		"well": _define_well()
		"market": _define_market()
		"caravanserai": _define_caravanserai()
		"merchant_palace": _define_merchant_palace()
		"town_hall": _define_town_hall()
		"town_square": _define_town_square()
		"houses": _define_houses()
		"royal_palace": _define_royal_palace()
		_: _define_shack()
	# wyższy poziom trudności: budowy kosztują więcej
	if cost_mult > 1.0:
		for st in stages:
			var c := {}
			for item in st.cost:
				c[item] = int(ceil(int(st.cost[item]) * cost_mult))
			st.cost = c


# ---------- Definicja szałasu ----------

# ---------- Wyspa 3: Grzybowy Las ----------

func _sort_by_height(arr: Array) -> void:
	arr.sort_custom(func(a, b):
		if a.pos.y != b.pos.y:
			return a.pos.y < b.pos.y
		return a.pos.x + a.pos.z * 0.3 < b.pos.x + b.pos.z * 0.3)


# Suszarnia ziół: drewniana rama 5 x 3, dach ze strzechy, półki i pęczki ziół.
func _define_dryer() -> void:
	project_name = "Suszarnia ziół"
	half_ext = Vector2(2.5, 1.5)
	half_size = 2.5
	done_text = ["Suszarnia gotowa!", "Teraz zbuduj mostek nad strumieniem."]
	var log1 := Color(0.50, 0.33, 0.19)
	var log2 := Color(0.44, 0.29, 0.16)
	var frame := []
	for x in [-2, 0, 2]:
		for z in [-1, 1]:
			for y in [0.5, 1.5, 2.5]:
				frame.append({"pos": Vector3(x, y, z), "color": log1 if int(y) % 2 == 0 else log2})
	for x in range(-2, 3):
		for z in [-1, 1]:
			frame.append({"pos": Vector3(x, 3.5, z), "color": log2})
	_sort_by_height(frame)
	var top := []
	for x in range(-2, 3):
		for z in range(-1, 2):
			top.append({"pos": Vector3(x, 4.5, z), "color": Color(0.80, 0.70, 0.38) if (x + z) % 2 == 0 else Color(0.72, 0.62, 0.32)})
	for x in [-1, 1]:
		top.append({"pos": Vector3(x, 1.5, 0), "color": Color(0.75, 0.56, 0.34)})          # półki
	for x in [-1, 0, 1]:
		top.append({"pos": Vector3(x, 2.5, 0), "color": Color(0.42, 0.62, 0.30) if x != 0 else Color(0.62, 0.42, 0.55)})   # pęczki
	_sort_by_height(top)
	stages = [
		{"name": "Rama", "cost": {"drewno": 14, "kamien": 6}, "blocks": frame},
		{"name": "Dach i półki", "cost": {"drewno": 8, "liscie": 10, "grzyby": 6}, "blocks": top},
	]


# Mostek nad strumieniem: pale, pomost i poręcze. Po nim się chodzi (nie jest przeszkodą).
func _define_bridge() -> void:
	project_name = "Mostek"
	half_ext = Vector2(2.5, 2.5)
	half_size = 2.5
	solid = false
	done_text = ["Mostek gotowy!", "Drugi brzeg stoi otworem: zioła i żywica czekają."]
	var post := Color(0.42, 0.28, 0.16)
	var plank := Color(0.74, 0.55, 0.34)
	var plank2 := Color(0.66, 0.48, 0.29)
	var posts := []
	for x in [-2, 2]:
		for z in [-2, 0, 2]:
			for y in [-1.0, 0.0]:
				posts.append({"pos": Vector3(x, y, z), "color": post})
	_sort_by_height(posts)
	var deck := []
	for z in range(-2, 3):
		for x in range(-1, 2):
			deck.append({"pos": Vector3(x, -0.5, z), "color": plank if (x + z) % 2 == 0 else plank2})
	for x in [-2, 2]:
		for z in range(-2, 3):
			deck.append({"pos": Vector3(x, 1.0, z), "color": post})
	_sort_by_height(deck)
	stages = [
		{"name": "Pale", "cost": {"drewno": 12, "kamien": 10}, "blocks": posts},
		{"name": "Pomost i poręcze", "cost": {"drewno": 16, "liscie": 6}, "blocks": deck},
	]


# Ogród: płot, grządki ze ścieżką z kamieni, sadzonki ziół.
func _define_garden() -> void:
	project_name = "Ogród"
	half_ext = Vector2(3.5, 2.5)
	half_size = 3.5
	done_text = ["Ogród założony!", "Ostatnia budowla: chata zielarki."]
	var fence := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			if abs(x) != 3 and abs(z) != 2:
				continue
			if x == 0 and z == 2:
				continue   # furtka
			fence.append({"pos": Vector3(x, 0.5, z), "color": Color(0.62, 0.44, 0.26) if (x + z) % 2 == 0 else Color(0.55, 0.38, 0.22)})
	fence.sort_custom(func(a, b): return atan2(a.pos.z, a.pos.x) < atan2(b.pos.z, b.pos.x))
	var beds := []
	for x in range(-2, 3):
		for z in [-1, 1]:
			beds.append({"pos": Vector3(x, 0.5, z), "color": Color(0.32, 0.22, 0.14)})
		beds.append({"pos": Vector3(x, 0.5, 0), "color": Color(0.66, 0.66, 0.68)})
	beds.sort_custom(func(a, b): return a.pos.x < b.pos.x)
	var plants := []
	var pc := [Color(0.40, 0.72, 0.30), Color(0.62, 0.42, 0.75), Color(0.95, 0.85, 0.30), Color(0.35, 0.62, 0.28)]
	for x in range(-2, 3):
		for z in [-1, 1]:
			plants.append({"pos": Vector3(x, 1.5, z), "color": pc[(x + 2 + (z + 1)) % pc.size()]})
	plants.sort_custom(func(a, b): return a.pos.x < b.pos.x)
	stages = [
		{"name": "Płot", "cost": {"drewno": 14}, "blocks": fence},
		{"name": "Grządki", "cost": {"kamien": 8, "liscie": 10, "grzyby": 6}, "blocks": beds},
		{"name": "Sadzonki", "cost": {"ziola": 12, "liscie": 4}, "blocks": plants},
	]


# Chata zielarki: kamienny fundament, ściany z bali, dach z mchu, komin i doniczki z ziołami.
func _define_herb_hut() -> void:
	project_name = "Chata zielarki"
	half_ext = Vector2(2.5, 2.5)
	half_size = 2.5
	done_text = ["Chata zielarki ukończona!", ""]
	var stone := Color(0.55, 0.56, 0.56)
	var moss_stone := Color(0.45, 0.55, 0.40)
	var log1 := Color(0.46, 0.31, 0.18)
	var log2 := Color(0.40, 0.27, 0.15)
	var found := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			found.append({"pos": Vector3(x, 0.5, z), "color": moss_stone if (x * 3 + z) % 4 == 0 else stone})
	_sort_by_height(found)
	var walls := []
	for y in [1.5, 2.5, 3.5]:
		for x in range(-2, 3):
			for z in range(-2, 3):
				if abs(x) != 2 and abs(z) != 2:
					continue
				if x == 0 and z == 2 and y < 3.0:
					continue   # drzwi
				if (x == -2 or x == 2) and z == 0 and y == 2.5:
					continue   # okna
				walls.append({"pos": Vector3(x, y, z), "color": log1 if int(y) % 2 == 1 else log2})
	_sort_by_height(walls)
	var roof := []
	var moss := [Color(0.28, 0.48, 0.24), Color(0.34, 0.56, 0.28), Color(0.24, 0.42, 0.22)]
	for layer in [[3, 4.5], [2, 5.5], [1, 6.5]]:
		var r: int = layer[0]
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if abs(x) == r or abs(z) == r or r == 1:
					roof.append({"pos": Vector3(x, layer[1], z), "color": moss[(x + z + r) % 3]})
	roof.append({"pos": Vector3(0, 7.5, 0), "color": moss[1]})
	_sort_by_height(roof)
	var deco := []
	for y in [5.5, 6.5, 7.5, 8.5]:
		deco.append({"pos": Vector3(1, y, -1), "color": stone})        # komin
	deco.append({"pos": Vector3(0, 1.5, 2), "color": Color(0.55, 0.30, 0.45)})   # drzwi
	deco.append({"pos": Vector3(0, 2.5, 2), "color": Color(0.55, 0.30, 0.45)})
	for pos in [Vector3(-2, 2.5, 0), Vector3(2, 2.5, 0)]:
		deco.append({"pos": pos, "color": Color(0.95, 0.85, 0.45)})    # okna z ciepłym światłem
	for pos in [Vector3(-1, 0.5, 3), Vector3(1, 0.5, 3)]:
		deco.append({"pos": pos, "color": Color(0.62, 0.42, 0.75)})    # doniczki z ziołami
	_sort_by_height(deco)
	stages = [
		{"name": "Fundament", "cost": {"kamien": 14, "zywica": 4}, "blocks": found},
		{"name": "Ściany", "cost": {"drewno": 18, "zywica": 6}, "blocks": walls},
		{"name": "Dach z mchu", "cost": {"liscie": 16, "ziola": 8}, "blocks": roof},
		{"name": "Komin i zioła", "cost": {"kamien": 8, "grzyby": 8, "ziola": 6}, "blocks": deco},
	]


# ---------- Wyspa 4: Skaliste Wzgórza ----------

const STONE_A := Color(0.56, 0.56, 0.58)
const STONE_B := Color(0.47, 0.47, 0.50)
const STONE_C := Color(0.62, 0.60, 0.56)
const IRON := Color(0.40, 0.42, 0.46)
const EMBER := Color(1.0, 0.55, 0.15)


func _stone(x: int, y: float, z: int) -> Color:
	var k := (x * 7 + int(y) * 3 + z * 5) % 3
	return STONE_A if k == 0 else (STONE_B if k == 1 else STONE_C)


# Kopalnia: kamienne obramowanie wejścia z belkami, tory i wózek z rudą.
func _define_mine() -> void:
	project_name = "Kopalnia"
	half_ext = Vector2(2.5, 1.5)
	half_size = 2.5
	done_text = ["Kopalnia otwarta!", "Przy kopalni odsłoniły się złoża rudy żelaza."]
	var beam := Color(0.45, 0.30, 0.17)
	var frame := []
	for x in range(-2, 3):
		for z in [-1]:
			for y in [0.5, 1.5, 2.5]:
				if absi(x) <= 1 and y < 2.0:
					continue   # otwór sztolni
				frame.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	for x in [-1, 1]:
		for y in [0.5, 1.5]:
			frame.append({"pos": Vector3(x, y, 0), "color": beam})
	for x in range(-1, 2):
		frame.append({"pos": Vector3(x, 2.5, 0), "color": beam})
	for x in range(-2, 3):
		frame.append({"pos": Vector3(x, 3.5, -1), "color": _stone(x, 3.5, -1)})
	_sort_by_height(frame)
	var rails := []
	for z in [0, 1]:
		for x in [-1, 1]:
			rails.append({"pos": Vector3(x * 0.5, 0.1, z), "color": IRON})
	rails.append({"pos": Vector3(0, 0.1, 0), "color": Color(0.20, 0.20, 0.22)})   # ciemne wnętrze
	rails.append({"pos": Vector3(0, 1.1, -1), "color": Color(0.10, 0.10, 0.12)})
	rails.append({"pos": Vector3(0, 0.6, 1), "color": Color(0.38, 0.26, 0.15)})   # wózek
	rails.append({"pos": Vector3(0, 1.2, 1), "color": Color(0.62, 0.38, 0.28)})   # ruda w wózku
	rails.append({"pos": Vector3(2, 0.5, 1), "color": Color(0.95, 0.75, 0.30)})   # latarnia
	_sort_by_height(rails)
	stages = [
		{"name": "Wejście", "cost": {"drewno": 16, "kamien": 8}, "blocks": frame},
		{"name": "Tory i wózek", "cost": {"drewno": 8, "kamien": 10, "wegiel": 4}, "blocks": rails},
	]


# Piec hutniczy: kamienna wieża z żarzącym się paleniskiem i kominem.
func _define_furnace() -> void:
	project_name = "Piec hutniczy"
	half_ext = Vector2(1.5, 1.5)
	half_size = 1.5
	done_text = ["Piec rozpalony!", "Stań przy nim z rudą i węglem, a wytopisz sztabki żelaza."]
	var base := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			for y in [0.5, 1.5]:
				if x == 0 and z == 1 and y < 1.0:
					continue
				base.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	_sort_by_height(base)
	var chamber := []
	for y in [2.5, 3.5]:
		for x in range(-1, 2):
			for z in range(-1, 2):
				if x == 0 and z == 0:
					continue
				chamber.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	chamber.append({"pos": Vector3(0, 0.5, 1), "color": EMBER})     # palenisko
	chamber.append({"pos": Vector3(0, 0.5, 0), "color": Color(1.0, 0.35, 0.10)})
	_sort_by_height(chamber)
	var chimney := []
	for y in [4.5, 5.5, 6.5]:
		for p in [Vector2(0, 0), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0), Vector2(0, 1)]:
			if y > 5.0 and p != Vector2.ZERO and p != Vector2(1, 0):
				continue
			chimney.append({"pos": Vector3(p.x, y, p.y), "color": _stone(int(p.x), y, int(p.y)) if p != Vector2.ZERO else Color(0.25, 0.22, 0.22)})
	chimney.append({"pos": Vector3(-1.0, 0.5, 2.0), "color": Color(0.15, 0.15, 0.17)})   # kupka węgla
	chimney.append({"pos": Vector3(1.0, 0.5, 2.0), "color": Color(0.62, 0.38, 0.28)})    # kupka rudy
	_sort_by_height(chimney)
	stages = [
		{"name": "Podstawa", "cost": {"kamien": 18}, "blocks": base},
		{"name": "Komora", "cost": {"kamien": 12, "wegiel": 8}, "blocks": chamber},
		{"name": "Komin", "cost": {"kamien": 10, "ruda": 6}, "blocks": chimney},
	]


# Kuźnia: palenisko, wiata na słupach, kowadło.
func _define_forge() -> void:
	project_name = "Kuźnia"
	half_ext = Vector2(2.5, 2.5)
	half_size = 2.5
	done_text = ["Kuźnia gotowa!", "Kowal wykuł żelazne narzędzia: zbierasz o 20% szybciej na wszystkich wyspach."]
	var hearth := []
	for x in range(-2, 0):
		for z in range(-2, 0):
			for y in [0.5, 1.5]:
				hearth.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	hearth.append({"pos": Vector3(-1, 2.5, -2), "color": _stone(-1, 2.5, -2)})
	hearth.append({"pos": Vector3(-2, 2.5, -2), "color": _stone(-2, 2.5, -2)})
	_sort_by_height(hearth)
	var shed := []
	var post := Color(0.42, 0.28, 0.16)
	for x in [-2, 2]:
		for z in [-2, 2]:
			for y in [0.5, 1.5, 2.5, 3.5]:
				if x == -2 and z == -2 and y < 3.0:
					continue
				shed.append({"pos": Vector3(x, y, z), "color": post})
	var roof := [Color(0.35, 0.36, 0.40), Color(0.30, 0.31, 0.35)]
	for x in range(-2, 3):
		for z in range(-2, 3):
			shed.append({"pos": Vector3(x, 4.5, z), "color": roof[(x + z + 4) % 2]})
	for x in range(-1, 2):
		shed.append({"pos": Vector3(x, 5.5, 0), "color": roof[0]})
	_sort_by_height(shed)
	var tools := []
	tools.append({"pos": Vector3(1, 0.5, 0), "color": Color(0.38, 0.26, 0.15)})   # pień
	tools.append({"pos": Vector3(1, 1.5, 0), "color": IRON})                       # kowadło
	tools.append({"pos": Vector3(-1, 0.5, 1), "color": Color(0.30, 0.30, 0.33)})  # beczka z wodą
	tools.append({"pos": Vector3(-1, 1.5, -1), "color": EMBER})                    # żar
	tools.append({"pos": Vector3(0, 0.5, -2), "color": Color(0.50, 0.32, 0.20)})  # miech
	tools.append({"pos": Vector3(-1, 3.5, -2), "color": Color(0.25, 0.22, 0.22)}) # komin
	_sort_by_height(tools)
	stages = [
		{"name": "Palenisko", "cost": {"kamien": 14, "wegiel": 8}, "blocks": hearth},
		{"name": "Wiata", "cost": {"drewno": 18, "kamien": 8}, "blocks": shed},
		{"name": "Kowadło", "cost": {"sztabki": 8, "wegiel": 6}, "blocks": tools},
	]


# Kamienny dom: 7 x 5, kamienne ściany, dach z łupka, okiennice i komin.
func _define_stone_house() -> void:
	project_name = "Kamienny dom"
	half_ext = Vector2(3.5, 2.5)
	half_size = 3.5
	done_text = ["Kamienny dom ukończony!", ""]
	var found := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			found.append({"pos": Vector3(x, 0.5, z), "color": STONE_B if (x + z) % 2 == 0 else Color(0.43, 0.43, 0.46)})
	_sort_by_height(found)
	var walls := []
	for y in [1.5, 2.5, 3.5]:
		for x in range(-3, 4):
			for z in range(-2, 3):
				if absi(x) != 3 and absi(z) != 2:
					continue
				if x == 0 and z == 2 and y < 3.0:
					continue   # drzwi
				if absi(x) == 2 and z == 2 and y == 2.5:
					continue   # okna z przodu
				walls.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	_sort_by_height(walls)
	var roof := []
	var slate := [Color(0.32, 0.36, 0.44), Color(0.27, 0.31, 0.38)]
	for i in 3:
		var y := 4.5 + i
		for x in range(-3 - (1 if i == 0 else 0), 4 + (1 if i == 0 else 0)):
			for z in [-2 + i, 2 - i]:
				roof.append({"pos": Vector3(x, y, z), "color": slate[(x + i) % 2]})
	for x in range(-3, 4):
		roof.append({"pos": Vector3(x, 7.5, 0), "color": slate[0]})
	for y in [4.5, 5.5]:
		for z in [-1, 0, 1]:
			if y == 5.5 and z != 0:
				continue
			for x in [-3, 3]:
				roof.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})   # szczyty
	_sort_by_height(roof)
	var deco := []
	for y in [5.5, 6.5, 7.5, 8.5]:
		deco.append({"pos": Vector3(2, y, -1), "color": _stone(2, y, -1)})     # komin
	deco.append({"pos": Vector3(0, 1.5, 2), "color": IRON.darkened(0.2)})       # okute drzwi
	deco.append({"pos": Vector3(0, 2.5, 2), "color": IRON.darkened(0.2)})
	for x in [-2, 2]:
		deco.append({"pos": Vector3(x, 2.5, 2), "color": Color(0.95, 0.85, 0.45)})   # okna
	for x in [-3, 3]:
		deco.append({"pos": Vector3(x * 1.0, 1.5, 3), "color": Color(0.30, 0.30, 0.33)})   # latarnie
		deco.append({"pos": Vector3(x * 1.0, 2.5, 3), "color": Color(1.0, 0.75, 0.30)})
	_sort_by_height(deco)
	stages = [
		{"name": "Fundament", "cost": {"kamien": 24}, "blocks": found},
		{"name": "Ściany", "cost": {"kamien": 26, "drewno": 8}, "blocks": walls},
		{"name": "Dach z łupka", "cost": {"drewno": 16, "kamien": 12}, "blocks": roof},
		{"name": "Okucia i komin", "cost": {"sztabki": 10, "kamien": 8, "wegiel": 4}, "blocks": deco},
	]


# ---------- Wyspa 5: Rzeczne Mokradła ----------

const BRICK_A := Color(0.72, 0.36, 0.26)
const BRICK_B := Color(0.64, 0.30, 0.22)
const THATCH_A := Color(0.80, 0.70, 0.40)
const THATCH_B := Color(0.72, 0.62, 0.34)


func _brick(x: int, y: float, z: int) -> Color:
	return BRICK_A if (x + int(y) + z) % 2 == 0 else BRICK_B


# Kładka na palach: pale wbite w mokradło i pomost z desek. Po niej się chodzi.
func _define_boardwalk() -> void:
	project_name = "Kładka na palach"
	half_ext = Vector2(2.5, 1.5)
	half_size = 2.5
	solid = false
	done_text = ["Kładka gotowa!", "Przy kładce można już ścinać trzcinę."]
	var post := Color(0.40, 0.28, 0.17)
	var posts := []
	for x in [-2, 0, 2]:
		for z in [-1, 1]:
			for y in [-1.0, 0.0]:
				posts.append({"pos": Vector3(x, y, z), "color": post})
	_sort_by_height(posts)
	var deck := []
	var p1 := Color(0.70, 0.52, 0.32)
	var p2 := Color(0.62, 0.45, 0.27)
	for x in range(-2, 3):
		for z in range(-1, 2):
			deck.append({"pos": Vector3(x, -0.5, z), "color": p1 if (x + z) % 2 == 0 else p2})
	for x in [-2, 2]:
		deck.append({"pos": Vector3(x, 1.0, -1), "color": post})
		deck.append({"pos": Vector3(x, 1.0, 1), "color": post})
	deck.append({"pos": Vector3(2, 2.0, -1), "color": Color(0.95, 0.80, 0.35)})   # latarenka
	deck.sort_custom(func(a, b): return a.pos.x < b.pos.x if a.pos.y == b.pos.y else a.pos.y < b.pos.y)
	stages = [
		{"name": "Pale", "cost": {"drewno": 16, "kamien": 6}, "blocks": posts},
		{"name": "Pomost", "cost": {"drewno": 14, "liscie": 8}, "blocks": deck},
	]


# Cegielnia: gliniany piec w kształcie kopuły, wiata z trzciny i stos cegieł.
func _define_brickworks() -> void:
	project_name = "Cegielnia"
	half_ext = Vector2(2.5, 2.0)
	half_size = 2.5
	done_text = ["Cegielnia gotowa!", "Stań przy niej z gliną i piaskiem, a wypalisz cegły."]
	var clay := Color(0.70, 0.46, 0.32)
	var clay2 := Color(0.62, 0.40, 0.28)
	var kiln := []
	for x in range(-2, 1):
		for z in range(-1, 2):
			kiln.append({"pos": Vector3(x, 0.5, z), "color": clay if (x + z) % 2 == 0 else clay2})
	for x in range(-2, 1):
		for z in range(-1, 2):
			if x == -1 and z == 0:
				continue
			kiln.append({"pos": Vector3(x, 1.5, z), "color": clay if (x + z) % 2 == 1 else clay2})
	kiln.append({"pos": Vector3(-1, 2.5, 0), "color": clay2})
	kiln.append({"pos": Vector3(-1, 0.5, 2), "color": Color(1.0, 0.55, 0.15)})   # żar przy wejściu
	_sort_by_height(kiln)
	var shed := []
	var post := Color(0.42, 0.29, 0.17)
	for x in [0, 2]:
		for z in [-1, 1]:
			for y in [0.5, 1.5, 2.5]:
				shed.append({"pos": Vector3(x + 0.0, y, z), "color": post})
	for x in range(0, 3):
		for z in range(-2, 3):
			shed.append({"pos": Vector3(x, 3.5, z), "color": THATCH_A if (x + z) % 2 == 0 else THATCH_B})
	for z in range(-1, 2):
		shed.append({"pos": Vector3(1, 4.5, z), "color": THATCH_B})
	_sort_by_height(shed)
	var bricks := []
	for x in [1, 2]:
		for y in [0.5, 1.5]:
			bricks.append({"pos": Vector3(x, y, 0), "color": _brick(x, y, 0)})
	bricks.append({"pos": Vector3(-2, 0.5, 2), "color": Color(0.85, 0.78, 0.50)})   # piasek
	bricks.append({"pos": Vector3(0, 0.5, 2), "color": clay})                        # glina
	_sort_by_height(bricks)
	stages = [
		{"name": "Gliniany piec", "cost": {"glina": 16, "kamien": 10}, "blocks": kiln},
		{"name": "Wiata z trzciny", "cost": {"drewno": 12, "trzcina": 14}, "blocks": shed},
		{"name": "Pierwsze cegły", "cost": {"glina": 6, "piasek": 6}, "blocks": bricks},
	]


# Kamienny most nad rzeką: filary, przęsło z desek na łuku, ceglana balustrada. Po nim się chodzi.
func _define_stone_bridge() -> void:
	project_name = "Kamienny most"
	half_ext = Vector2(2.0, 3.5)
	half_size = 2.0
	solid = false
	done_text = ["Most gotowy!", "Północny brzeg rzeki stoi otworem."]
	var piers := []
	for z in [-3, -1, 1, 3]:
		for x in [-1, 1]:
			for y in [-1.0, 0.0]:
				piers.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	_sort_by_height(piers)
	var deck := []
	for z in range(-3, 4):
		for x in [-1, 0, 1]:
			deck.append({"pos": Vector3(x, -0.5, z), "color": _brick(x, 0, z)})
	deck.sort_custom(func(a, b): return a.pos.z < b.pos.z)
	var rail := []
	for z in range(-3, 4):
		for x in [-2, 2]:
			rail.append({"pos": Vector3(x, 0.5, z), "color": _brick(x, 1, z)})
	for z in [-3, 3]:
		for x in [-2, 2]:
			rail.append({"pos": Vector3(x, 1.5, z), "color": _stone(x, 1.5, z)})
	rail.sort_custom(func(a, b): return a.pos.z < b.pos.z if a.pos.y == b.pos.y else a.pos.y < b.pos.y)
	stages = [
		{"name": "Filary", "cost": {"kamien": 18, "cegly": 6}, "blocks": piers},
		{"name": "Przęsło", "cost": {"drewno": 14, "cegly": 10}, "blocks": deck},
		{"name": "Balustrada", "cost": {"cegly": 8, "kamien": 6}, "blocks": rail},
	]


# Młyn wodny: ceglana podstawa, ściany z bali, dach z trzciny; koło wodne obraca się po ukończeniu.
func _define_mill() -> void:
	project_name = "Młyn wodny"
	half_ext = Vector2(2.5, 2.5)
	half_size = 2.5
	done_text = ["Młyn wodny ukończony!", ""]
	var base := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			base.append({"pos": Vector3(x, 0.5, z), "color": _brick(x, 0, z)})
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) == 2 or absi(z) == 2:
				if not (x == 0 and z == 2):
					base.append({"pos": Vector3(x, 1.5, z), "color": _brick(x, 1, z)})
	_sort_by_height(base)
	var walls := []
	var log1 := Color(0.52, 0.36, 0.22)
	var log2 := Color(0.46, 0.31, 0.18)
	for y in [2.5, 3.5]:
		for x in range(-2, 3):
			for z in range(-2, 3):
				if absi(x) != 2 and absi(z) != 2:
					continue
				if x == 0 and absi(z) == 2 and y == 2.5:
					continue   # okna
				walls.append({"pos": Vector3(x, y, z), "color": log1 if int(y) % 2 == 0 else log2})
	_sort_by_height(walls)
	var roof := []
	for layer in [[3, 4.5], [2, 5.5], [1, 6.5]]:
		var r: int = layer[0]
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) == r or absi(z) == r or r == 1:
					roof.append({"pos": Vector3(x, layer[1], z), "color": THATCH_A if (x + z + r) % 2 == 0 else THATCH_B})
	roof.append({"pos": Vector3(0, 7.5, 0), "color": THATCH_B})
	_sort_by_height(roof)
	var wheel := []
	for y in [0.5, 1.5]:
		wheel.append({"pos": Vector3(2, y, 3), "color": log2})   # podpora osi koła
	wheel.append({"pos": Vector3(0, 1.5, 2), "color": Color(0.40, 0.27, 0.15)})   # drzwi
	wheel.append({"pos": Vector3(0, 2.5, -2), "color": Color(0.95, 0.85, 0.45)})  # okno
	wheel.append({"pos": Vector3(-2, 0.5, 3), "color": Color(0.95, 0.94, 0.88)})  # worek mąki
	wheel.append({"pos": Vector3(-1, 0.5, 3), "color": Color(0.92, 0.90, 0.82)})
	_sort_by_height(wheel)
	stages = [
		{"name": "Ceglana podstawa", "cost": {"kamien": 16, "cegly": 10}, "blocks": base},
		{"name": "Ściany", "cost": {"drewno": 18, "cegly": 8}, "blocks": walls},
		{"name": "Dach z trzciny", "cost": {"trzcina": 20, "drewno": 8}, "blocks": roof},
		{"name": "Koło wodne", "cost": {"drewno": 16, "kamien": 6}, "blocks": wheel},
	]


# ---------- Wyspa 6: Koralowa Laguna ----------

const PALM_LEAF := Color(0.36, 0.62, 0.26)
const PALM_LEAF2 := Color(0.30, 0.55, 0.22)
const BAMBOO := Color(0.78, 0.68, 0.40)
const BAMBOO2 := Color(0.70, 0.60, 0.34)
const CORAL_C := Color(0.98, 0.50, 0.45)
const SHELL_C := Color(0.98, 0.92, 0.85)


# Chatka rybacka na palach, ściany z bambusa, dach z liści palmowych, sieci.
func _define_fishing_hut() -> void:
	project_name = "Chatka rybacka"
	half_ext = Vector2(2.0, 2.0)
	half_size = 2.0
	done_text = ["Chatka rybacka gotowa!", "W środku wisiała stara maska do nurkowania. Na dnie laguny widać ostrygi z perłami."]
	var post := Color(0.45, 0.32, 0.20)
	var floor_b := []
	for x in [-2, 2]:
		for z in [-2, 2]:
			floor_b.append({"pos": Vector3(x, 0.5, z), "color": post})
	for x in range(-2, 3):
		for z in range(-2, 3):
			floor_b.append({"pos": Vector3(x, 1.5, z), "color": BAMBOO if (x + z) % 2 == 0 else BAMBOO2})
	_sort_by_height(floor_b)
	var walls := []
	for y in [2.5, 3.5]:
		for x in range(-2, 3):
			for z in range(-2, 3):
				if absi(x) != 2 and absi(z) != 2:
					continue
				if x == 0 and z == 2:
					continue   # wejście
				if absi(x) == 2 and z == 0 and y == 2.5:
					continue   # okna
				walls.append({"pos": Vector3(x, y, z), "color": BAMBOO if (x + int(y)) % 2 == 0 else BAMBOO2})
	_sort_by_height(walls)
	var roof := []
	for layer in [[3, 4.5], [2, 5.5], [1, 6.5]]:
		var r: int = layer[0]
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) == r or absi(z) == r or r == 1:
					roof.append({"pos": Vector3(x, layer[1], z), "color": PALM_LEAF if (x + z) % 2 == 0 else PALM_LEAF2})
	roof.append({"pos": Vector3(-2, 2.5, 3), "color": Color(0.85, 0.85, 0.80)})   # sieć
	roof.append({"pos": Vector3(2, 0.5, 3), "color": SHELL_C})                     # muszle przy wejściu
	_sort_by_height(roof)
	stages = [
		{"name": "Pale i podłoga", "cost": {"drewno": 16, "kamien": 6}, "blocks": floor_b},
		{"name": "Ściany z bambusa", "cost": {"drewno": 14, "liscie": 10}, "blocks": walls},
		{"name": "Dach z liści palmowych", "cost": {"liscie": 16, "muszle": 6}, "blocks": roof},
	]


# Wędzarnia: kamienne palenisko z koralowymi zdobieniami, komin i ruszty z rybami.
func _define_smokehouse() -> void:
	project_name = "Wędzarnia"
	half_ext = Vector2(2.0, 1.5)
	half_size = 2.0
	done_text = ["Wędzarnia gotowa!", "Pachnie wędzoną rybą. Teraz latarenka na północnym brzegu."]
	var hearth := []
	for x in range(-2, 3):
		for z in range(-1, 2):
			hearth.append({"pos": Vector3(x, 0.5, z), "color": _stone(x, 0, z)})
	for x in [-2, 2]:
		hearth.append({"pos": Vector3(x, 1.5, 1), "color": CORAL_C})
	hearth.append({"pos": Vector3(0, 0.5, 2), "color": Color(1.0, 0.55, 0.15)})   # żar
	_sort_by_height(hearth)
	var chimney := []
	for y in [1.5, 2.5, 3.5, 4.5]:
		for x in [-2, -1]:
			chimney.append({"pos": Vector3(x, y, -1), "color": _stone(x, y, -1)})
	chimney.append({"pos": Vector3(-2, 5.5, -1), "color": Color(0.30, 0.28, 0.28)})
	_sort_by_height(chimney)
	var racks := []
	var wood := Color(0.48, 0.34, 0.20)
	for x in [0, 2]:
		for y in [1.5, 2.5]:
			racks.append({"pos": Vector3(x, y, 1), "color": wood})
	for x in range(0, 3):
		racks.append({"pos": Vector3(x, 3.5, 1), "color": wood})
		racks.append({"pos": Vector3(x, 2.0, 0), "color": Color(0.85, 0.55, 0.30)})   # ryby
	for x in range(-2, 3):
		racks.append({"pos": Vector3(x, 4.5, 0), "color": PALM_LEAF if x % 2 == 0 else PALM_LEAF2})
	_sort_by_height(racks)
	stages = [
		{"name": "Palenisko", "cost": {"kamien": 14, "koral": 6}, "blocks": hearth},
		{"name": "Komin", "cost": {"kamien": 10, "drewno": 10}, "blocks": chimney},
		{"name": "Ruszty i daszek", "cost": {"drewno": 12, "liscie": 8}, "blocks": racks},
	]


# Latarenka: kamienna wieża w biało-koralowe pasy, na szczycie lampa z perłową soczewką.
func _define_lantern() -> void:
	project_name = "Latarenka"
	half_ext = Vector2(1.5, 1.5)
	half_size = 1.5
	done_text = ["Latarenka świeci!", "Łodzie bezpiecznie trafią do laguny. Teraz przystań."]
	var base := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			for y in [0.5, 1.5]:
				base.append({"pos": Vector3(x, y, z), "color": _stone(x, y, z)})
	_sort_by_height(base)
	var tower := []
	for y in [2.5, 3.5, 4.5, 5.5]:
		for p in [Vector2(0, 0), Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			tower.append({"pos": Vector3(p.x, y, p.y), "color": SHELL_C if int(y) % 2 == 0 else CORAL_C})
	_sort_by_height(tower)
	var lamp := []
	for p in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		lamp.append({"pos": Vector3(p.x, 6.5, p.y), "color": Color(0.35, 0.32, 0.30)})
	lamp.append({"pos": Vector3(0, 6.5, 0), "color": Color(1.0, 0.92, 0.55)})   # światło
	lamp.append({"pos": Vector3(0, 7.5, 0), "color": Color(0.92, 0.92, 1.0)})   # perłowa soczewka
	for x in range(-1, 2):
		for z in range(-1, 2):
			lamp.append({"pos": Vector3(x, 8.5, z), "color": CORAL_C.darkened(0.2)})
	_sort_by_height(lamp)
	stages = [
		{"name": "Podstawa", "cost": {"kamien": 18, "koral": 8}, "blocks": base},
		{"name": "Wieża w pasy", "cost": {"kamien": 14, "muszle": 10}, "blocks": tower},
		{"name": "Lampa z perłą", "cost": {"perly": 6, "drewno": 6}, "blocks": lamp},
	]


# Przystań na palach: pomost wchodzący w lagunę, zadaszona altana i łódka rybacka. Po pomoście się chodzi.
func _define_stilt_harbor() -> void:
	project_name = "Przystań na palach"
	half_ext = Vector2(1.5, 3.0)
	half_size = 3.0
	solid = false
	done_text = ["Przystań ukończona!", ""]
	var post := Color(0.42, 0.30, 0.18)
	var piles := []
	for z in [-3, -1, 1, 3]:
		for x in [-1, 1]:
			for y in [-1.0, 0.0]:
				piles.append({"pos": Vector3(x, y, z), "color": post})
	_sort_by_height(piles)
	var deck := []
	for z in range(-3, 4):
		for x in [-1, 0, 1]:
			deck.append({"pos": Vector3(x, -0.5, z), "color": BAMBOO if (x + z) % 2 == 0 else BAMBOO2})
	for z in [-3, 0, 3]:
		deck.append({"pos": Vector3(1, 0.5, z), "color": SHELL_C})
	deck.sort_custom(func(a, b): return a.pos.z > b.pos.z if a.pos.y == b.pos.y else a.pos.y < b.pos.y)
	var roof := []
	for z in [-3, -1]:
		for x in [-1, 1]:
			for y in [0.5, 1.5]:
				roof.append({"pos": Vector3(x, y, z), "color": post})
	for z in range(-3, 0):
		for x in range(-1, 2):
			roof.append({"pos": Vector3(x, 2.5, z), "color": PALM_LEAF if (x + z) % 2 == 0 else PALM_LEAF2})
	roof.append({"pos": Vector3(0, 3.5, -2), "color": CORAL_C})
	roof.append({"pos": Vector3(-2, -0.6, 2), "color": Color(0.55, 0.36, 0.22)})   # łódka rybacka
	roof.append({"pos": Vector3(-2, -0.6, 3), "color": Color(0.55, 0.36, 0.22)})
	roof.append({"pos": Vector3(0, 0.5, -3), "color": Color(0.92, 0.92, 1.0)})     # perła w muszli
	_sort_by_height(roof)
	stages = [
		{"name": "Pale", "cost": {"drewno": 18, "kamien": 8}, "blocks": piles},
		{"name": "Pomost", "cost": {"drewno": 16, "muszle": 8}, "blocks": deck},
		{"name": "Altana", "cost": {"liscie": 14, "koral": 6, "perly": 6}, "blocks": roof},
	]


# ---------- Wyspa 7: Mroźny Szczyt ----------

const GRANITE_A := Color(0.66, 0.60, 0.60)
const GRANITE_B := Color(0.58, 0.53, 0.54)
const SNOW := Color(0.95, 0.97, 1.0)
const GLASS := Color(0.70, 0.92, 0.98)


func _granite(x: int, y: float, z: int) -> Color:
	return GRANITE_A if (x * 3 + int(y) + z * 2) % 2 == 0 else GRANITE_B


# Schronisko: granitowy cokół, ściany z bali, stromy dach przysypany śniegiem.
func _define_shelter() -> void:
	project_name = "Schronisko"
	half_ext = Vector2(3.0, 2.0)
	half_size = 3.0
	done_text = ["Schronisko gotowe!", "Ciepło i sucho. Teraz huta szkła."]
	var base := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			base.append({"pos": Vector3(x, 0.5, z), "color": _granite(x, 0, z)})
	_sort_by_height(base)
	var walls := []
	var log1 := Color(0.50, 0.34, 0.20)
	var log2 := Color(0.44, 0.29, 0.17)
	for y in [1.5, 2.5, 3.5]:
		for x in range(-3, 4):
			for z in range(-2, 3):
				if absi(x) != 3 and absi(z) != 2:
					continue
				if x == 0 and z == 2 and y < 3.0:
					continue
				if absi(x) == 2 and z == 2 and y == 2.5:
					walls.append({"pos": Vector3(x, y, z), "color": Color(1.0, 0.85, 0.45)})   # ciepłe okna
					continue
				walls.append({"pos": Vector3(x, y, z), "color": log1 if int(y) % 2 == 0 else log2})
	_sort_by_height(walls)
	var roof := []
	for i in 3:
		for x in range(-4, 5):
			for z in [-2 + i, 2 - i]:
				roof.append({"pos": Vector3(x, 4.5 + i, z), "color": SNOW if i == 2 or (x + z) % 3 != 0 else Color(0.42, 0.28, 0.17)})
	for x in range(-4, 5):
		roof.append({"pos": Vector3(x, 7.5, 0), "color": SNOW})
	for y in [5.5, 6.5, 7.5, 8.5]:
		roof.append({"pos": Vector3(2, y, -1), "color": _granite(2, y, -1)})   # komin
	_sort_by_height(roof)
	stages = [
		{"name": "Granitowy cokół", "cost": {"granit": 18}, "blocks": base},
		{"name": "Ściany z bali", "cost": {"drewno": 20, "liscie": 6}, "blocks": walls},
		{"name": "Dach i komin", "cost": {"drewno": 12, "granit": 8, "lod": 4}, "blocks": roof},
	]


# Huta szkła: granitowy piec z żarem, hala z oknami, wysoki komin.
func _define_glassworks() -> void:
	project_name = "Huta szkła"
	half_ext = Vector2(2.5, 2.0)
	half_size = 2.5
	done_text = ["Huta szkła gotowa!", "Stań przy niej z piaskiem i węglem, a wytopisz szkło."]
	var kiln := []
	for x in range(-2, 0):
		for z in range(-1, 2):
			for y in [0.5, 1.5]:
				kiln.append({"pos": Vector3(x, y, z), "color": _granite(x, y, z)})
	kiln.append({"pos": Vector3(-1, 0.5, 2), "color": Color(1.0, 0.55, 0.15)})
	kiln.append({"pos": Vector3(-2, 0.5, 2), "color": Color(1.0, 0.70, 0.25)})
	_sort_by_height(kiln)
	var hall := []
	var wood := Color(0.48, 0.33, 0.20)
	for x in range(0, 3):
		for z in range(-2, 3):
			if absi(z) == 2 or x == 2:
				for y in [0.5, 1.5, 2.5]:
					var win: bool = y == 1.5 and x == 2 and absi(z) == 1
					hall.append({"pos": Vector3(x, y, z), "color": GLASS if win else wood})
	for x in range(-2, 3):
		for z in range(-2, 3):
			hall.append({"pos": Vector3(x, 3.5, z), "color": SNOW if (x + z) % 2 == 0 else Color(0.85, 0.88, 0.94)})
	_sort_by_height(hall)
	var chimney := []
	for y in [4.5, 5.5, 6.5, 7.5]:
		chimney.append({"pos": Vector3(-2, y, -2), "color": _granite(-2, y, -2)})
	chimney.append({"pos": Vector3(1, 0.5, 3), "color": GLASS})                    # gotowe tafle
	chimney.append({"pos": Vector3(2, 0.5, 3), "color": GLASS.darkened(0.1)})
	chimney.append({"pos": Vector3(-1, 0.5, 3), "color": Color(0.93, 0.84, 0.55)}) # piasek
	_sort_by_height(chimney)
	stages = [
		{"name": "Piec", "cost": {"granit": 16, "wegiel": 6}, "blocks": kiln},
		{"name": "Hala", "cost": {"drewno": 16, "granit": 8}, "blocks": hall},
		{"name": "Komin", "cost": {"granit": 10, "piasek": 6}, "blocks": chimney},
	]


# Kolejka linowa nad zamarzniętą rzeką: dwie stacje na brzegach i liny; gondola jeździ po ukończeniu.
func _define_cable_car() -> void:
	project_name = "Kolejka linowa"
	half_ext = Vector2(1.5, 4.5)
	half_size = 1.5
	solid = false
	done_text = ["Kolejka linowa jeździ!", "Wejdź na stację, a gondola przewiezie cię nad lodem."]
	var towers := []
	for z in [-4, 4]:
		for x in [-1, 1]:
			for y in [0.5, 1.5, 2.5, 3.5]:
				towers.append({"pos": Vector3(x, y, z), "color": _granite(x, y, z) if y < 2.0 else Color(0.42, 0.29, 0.17)})
		for x in range(-1, 2):
			towers.append({"pos": Vector3(x, 4.5, z), "color": Color(0.42, 0.29, 0.17)})
	_sort_by_height(towers)
	var cabin := []
	for z in range(-3, 4):
		cabin.append({"pos": Vector3(-1, 4.6, z), "color": Color(0.25, 0.25, 0.28)})   # liny
		cabin.append({"pos": Vector3(1, 4.6, z), "color": Color(0.25, 0.25, 0.28)})
	for z in [-4, 4]:
		cabin.append({"pos": Vector3(0, 5.5, z), "color": Color(0.85, 0.20, 0.20)})   # dachy stacji
	_sort_by_height(cabin)
	stages = [
		{"name": "Stacje", "cost": {"granit": 14, "drewno": 12}, "blocks": towers},
		{"name": "Liny i gondola", "cost": {"drewno": 10, "szklo": 6, "lod": 4}, "blocks": cabin},
	]


# Latarnia morska: wysoka granitowa wieża w czerwone pasy, szklana laterna; światło obraca się po ukończeniu.
func _define_lighthouse() -> void:
	project_name = "Latarnia morska"
	half_ext = Vector2(2.0, 2.0)
	half_size = 2.0
	done_text = ["Latarnia morska świeci!", ""]
	var base := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) + absi(z) <= 3:
				base.append({"pos": Vector3(x, 0.5, z), "color": _granite(x, 0, z)})
	_sort_by_height(base)
	var tower := []
	var red := Color(0.85, 0.22, 0.20)
	for y in [1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5]:
		for x in range(-1, 2):
			for z in range(-1, 2):
				if x == 0 and z == 0:
					continue
				tower.append({"pos": Vector3(x, y, z), "color": red if int(y) % 3 == 0 else SNOW})
	_sort_by_height(tower)
	var gallery := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) == 2 or absi(z) == 2:
				gallery.append({"pos": Vector3(x, 9.5, z), "color": Color(0.30, 0.30, 0.34)})
	for x in range(-1, 2):
		for z in range(-1, 2):
			gallery.append({"pos": Vector3(x, 9.5, z), "color": Color(0.40, 0.29, 0.18)})
	_sort_by_height(gallery)
	var lantern := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			lantern.append({"pos": Vector3(x, 10.5, z), "color": GLASS if not (x == 0 and z == 0) else Color(1.0, 0.92, 0.55)})
	for x in range(-1, 2):
		for z in range(-1, 2):
			lantern.append({"pos": Vector3(x, 11.5, z), "color": red})
	lantern.append({"pos": Vector3(0, 12.5, 0), "color": red.darkened(0.3)})
	_sort_by_height(lantern)
	stages = [
		{"name": "Fundament", "cost": {"granit": 20}, "blocks": base},
		{"name": "Wieża", "cost": {"granit": 18, "drewno": 6, "lod": 4}, "blocks": tower},
		{"name": "Galeria", "cost": {"drewno": 10, "szklo": 4}, "blocks": gallery},
		{"name": "Szklana laterna", "cost": {"szklo": 10, "wegiel": 4}, "blocks": lantern},
	]


# ---------- Wyspa 8: Wyspa Wiatrów ----------

const SLATE_A := Color(0.36, 0.40, 0.48)
const SLATE_B := Color(0.30, 0.34, 0.42)
const CANVAS := Color(0.94, 0.90, 0.80)
const TIMBER := Color(0.52, 0.36, 0.22)
const TIMBER2 := Color(0.45, 0.30, 0.18)


func _slate(x: int, y: float, z: int) -> Color:
	return SLATE_A if (x + int(y) + z) % 2 == 0 else SLATE_B


# Dom tkacza z krosnem: podłoga, rama krosna z naciągniętym płótnem, dach z łupka.
func _define_loom() -> void:
	project_name = "Krosno"
	half_ext = Vector2(2.5, 2.0)
	half_size = 2.5
	done_text = ["Krosno gotowe!", "Stań przy nim z lnem, a utkasz płótno."]
	var floor_b := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			floor_b.append({"pos": Vector3(x, 0.5, z), "color": TIMBER if (x + z) % 2 == 0 else TIMBER2})
	_sort_by_height(floor_b)
	var frame := []
	for x in [-2, 2]:
		for y in [1.5, 2.5, 3.5]:
			for z in [-2, 2]:
				frame.append({"pos": Vector3(x, y, z), "color": TIMBER2})
	for x in [-1, 0, 1]:
		frame.append({"pos": Vector3(x, 1.5, 0), "color": TIMBER})        # rama krosna
		frame.append({"pos": Vector3(x, 2.5, 0), "color": CANVAS})        # płótno
	frame.append({"pos": Vector3(1, 1.5, 1), "color": Color(0.86, 0.82, 0.62)})   # snopek lnu
	_sort_by_height(frame)
	var roof := []
	for i in 3:
		for x in range(-3, 4):
			for z in [-2 + i, 2 - i]:
				roof.append({"pos": Vector3(x, 4.5 + i, z), "color": _slate(x, i, z)})
	for x in range(-3, 4):
		roof.append({"pos": Vector3(x, 7.5, 0), "color": SLATE_B})
	_sort_by_height(roof)
	stages = [
		{"name": "Podłoga", "cost": {"drewno": 14, "lupek": 6}, "blocks": floor_b},
		{"name": "Rama krosna", "cost": {"drewno": 12, "len": 8}, "blocks": frame},
		{"name": "Dach z łupka", "cost": {"lupek": 12, "drewno": 6}, "blocks": roof},
	]


# Pracownia żaglomistrza: długi stół, rozwieszone żagle, łupkowy dach.
func _define_sailmaker() -> void:
	project_name = "Pracownia żaglomistrza"
	half_ext = Vector2(3.0, 2.0)
	half_size = 3.0
	done_text = ["Pracownia żaglomistrza gotowa!", "Pora na wiatrak na wzgórzu."]
	var walls := []
	for y in [0.5, 1.5, 2.5]:
		for x in range(-3, 4):
			for z in range(-2, 3):
				if absi(x) != 3 and z != -2:
					continue
				walls.append({"pos": Vector3(x, y, z), "color": _slate(x, y, z) if y < 1.0 else (TIMBER if (x + int(y)) % 2 == 0 else TIMBER2)})
	_sort_by_height(walls)
	var table := []
	for x in range(-2, 3):
		table.append({"pos": Vector3(x, 0.5, 0), "color": TIMBER})
		table.append({"pos": Vector3(x, 1.1, 0), "color": CANVAS})
	for z in [-1, 0, 1]:
		table.append({"pos": Vector3(-2, 2.5, z), "color": CANVAS})           # rozwieszony żagiel
	table.append({"pos": Vector3(2, 1.5, 1), "color": Color(0.95, 0.95, 0.92)})   # pióra w kałamarzu
	_sort_by_height(table)
	var roof := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			roof.append({"pos": Vector3(x, 3.5, z), "color": _slate(x, 3, z)})
	for x in range(-3, 4):
		for z in range(-1, 2):
			roof.append({"pos": Vector3(x, 4.5, z), "color": _slate(x, 4, z)})
	_sort_by_height(roof)
	stages = [
		{"name": "Ściany", "cost": {"drewno": 16, "lupek": 8}, "blocks": walls},
		{"name": "Stół do szycia", "cost": {"plotno": 8, "piora": 6}, "blocks": table},
		{"name": "Dach", "cost": {"lupek": 10, "drewno": 8}, "blocks": roof},
	]


# Wiatrak: kamienna podstawa, drewniana wieża; śmigła obracają się po ukończeniu (main.gd).
func _define_windmill() -> void:
	project_name = "Wiatrak"
	half_ext = Vector2(2.0, 2.0)
	half_size = 2.0
	done_text = ["Wiatrak się kręci!", "Ostatnia budowla: stocznia przy pomoście."]
	var base := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) + absi(z) <= 3:
				base.append({"pos": Vector3(x, 0.5, z), "color": _slate(x, 0, z)})
				if absi(x) + absi(z) >= 2:
					base.append({"pos": Vector3(x, 1.5, z), "color": _slate(x, 1, z)})
	_sort_by_height(base)
	var tower := []
	for y in [2.5, 3.5, 4.5, 5.5, 6.5]:
		var r := 1 if y < 5.0 else 1
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) == r or absi(z) == r:
					tower.append({"pos": Vector3(x, y, z), "color": TIMBER if int(y) % 2 == 0 else TIMBER2})
	_sort_by_height(tower)
	var cap := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			cap.append({"pos": Vector3(x, 7.5, z), "color": Color(0.75, 0.25, 0.20)})
	cap.append({"pos": Vector3(0, 8.5, 0), "color": Color(0.75, 0.25, 0.20)})
	cap.append({"pos": Vector3(0, 6.5, 2), "color": TIMBER2})   # oś śmigieł
	_sort_by_height(cap)
	stages = [
		{"name": "Kamienna podstawa", "cost": {"lupek": 18}, "blocks": base},
		{"name": "Wieża", "cost": {"drewno": 18, "lupek": 8}, "blocks": tower},
		{"name": "Śmigła z płótna", "cost": {"plotno": 10, "drewno": 10}, "blocks": cap},
	]


# Stocznia: pochylnia schodząca do wody, dźwig z belek i magazyn; po niej buduje się większą łódź.
func _define_shipyard() -> void:
	project_name = "Stocznia"
	half_ext = Vector2(3.0, 2.5)
	half_size = 3.0
	done_text = ["Stocznia gotowa!", ""]
	var slip := []
	for z in range(-2, 3):
		for x in [-1, 0, 1]:
			slip.append({"pos": Vector3(x, 0.5 if z < 1 else 0.0, z), "color": TIMBER if (x + z) % 2 == 0 else TIMBER2})
	_sort_by_height(slip)
	var crane := []
	for y in [1.5, 2.5, 3.5, 4.5]:
		crane.append({"pos": Vector3(-3, y, -2), "color": TIMBER2})
	for x in range(-3, 1):
		crane.append({"pos": Vector3(x, 5.5, -2), "color": TIMBER})
	crane.append({"pos": Vector3(0, 4.5, -2), "color": Color(0.30, 0.30, 0.32)})   # hak
	_sort_by_height(crane)
	var store := []
	for x in [2, 3]:
		for z in [-2, -1, 0]:
			for y in [0.5, 1.5]:
				store.append({"pos": Vector3(x, y, z), "color": _slate(x, y, z) if y < 1.0 else TIMBER})
	for x in [2, 3]:
		for z in [-2, -1, 0]:
			store.append({"pos": Vector3(x, 2.5, z), "color": SLATE_B})
	store.append({"pos": Vector3(2, 0.5, 1), "color": CANVAS})            # bele płótna
	store.append({"pos": Vector3(3, 0.5, 1), "color": Color(0.95, 0.95, 0.92)})
	_sort_by_height(store)
	stages = [
		{"name": "Pochylnia", "cost": {"drewno": 20, "lupek": 10}, "blocks": slip},
		{"name": "Dźwig", "cost": {"drewno": 14, "liscie": 8}, "blocks": crane},
		{"name": "Magazyn", "cost": {"plotno": 8, "piora": 6, "lupek": 8}, "blocks": store},
	]


# ---------- Wyspa 9: Złote Wydmy ----------

const SAND_A := Color(0.90, 0.74, 0.48)
const SAND_B := Color(0.84, 0.68, 0.42)
const GOLD := Color(1.0, 0.80, 0.22)
const GOLD2 := Color(0.95, 0.70, 0.15)
const AWNINGS := [Color(0.85, 0.20, 0.25), Color(0.20, 0.55, 0.85), Color(0.95, 0.70, 0.15), Color(0.30, 0.65, 0.35)]


func _sand(x: int, y: float, z: int) -> Color:
	return SAND_A if (x + int(y) * 2 + z) % 3 != 0 else SAND_B


# Studnia w oazie: okrągła cembrowina z piaskowca, daszek na słupkach, wiadro.
func _define_well() -> void:
	project_name = "Studnia"
	half_ext = Vector2(1.5, 1.5)
	half_size = 1.5
	done_text = ["Studnia gotowa!", "Jest woda dla karawan. Teraz targ."]
	var ring := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			if x == 0 and z == 0:
				ring.append({"pos": Vector3(0, 0.0, 0), "color": Color(0.20, 0.45, 0.70)})   # woda
				continue
			for y in [0.5, 1.0]:
				ring.append({"pos": Vector3(x, y - 0.25, z), "color": _sand(x, y, z)})
	_sort_by_height(ring)
	var roof := []
	for x in [-1, 1]:
		for y in [1.5, 2.5]:
			roof.append({"pos": Vector3(x, y, 0), "color": Color(0.48, 0.33, 0.20)})
	for x in range(-1, 2):
		roof.append({"pos": Vector3(x, 3.5, 0), "color": Color(0.48, 0.33, 0.20)})
		for z in [-1, 0, 1]:
			roof.append({"pos": Vector3(x, 4.0, z), "color": AWNINGS[(x + z + 3) % 4]})
	roof.append({"pos": Vector3(0, 2.5, 0), "color": Color(0.55, 0.40, 0.25)})   # wiadro
	_sort_by_height(roof)
	stages = [
		{"name": "Cembrowina", "cost": {"piaskowiec": 16}, "blocks": ring},
		{"name": "Daszek i kołowrót", "cost": {"drewno": 12, "liscie": 6}, "blocks": roof},
	]


# Targ: trzy kramy pod kolorowymi markizami, skrzynie z towarem i dzbany.
func _define_market() -> void:
	project_name = "Targ"
	half_ext = Vector2(3.5, 2.0)
	half_size = 3.5
	done_text = ["Targ otwarty!", "Kupcy rozkładają towar. Teraz karawanseraj."]
	var stalls := []
	for sx in [-3, 0, 3]:
		for y in [0.5]:
			stalls.append({"pos": Vector3(sx, y, 0), "color": _sand(sx, y, 0)})
			stalls.append({"pos": Vector3(sx, y, 1), "color": Color(0.55, 0.38, 0.22)})
		for px in [sx - 1, sx + 1]:
			for y in [0.5, 1.5, 2.5]:
				stalls.append({"pos": Vector3(px, y, -1), "color": Color(0.48, 0.33, 0.20)})
	_sort_by_height(stalls)
	var awn := []
	for i in 3:
		var sx: int = [-3, 0, 3][i]
		for x in range(sx - 1, sx + 2):
			for z in [-1, 0, 1]:
				awn.append({"pos": Vector3(x, 3.5 - z * 0.25, z), "color": AWNINGS[i] if (x + z) % 2 == 0 else Color(0.96, 0.94, 0.88)})
	_sort_by_height(awn)
	var goods := []
	goods.append({"pos": Vector3(-3, 1.2, 0), "color": GOLD})
	goods.append({"pos": Vector3(0, 1.2, 0), "color": Color(0.30, 0.75, 0.95)})
	goods.append({"pos": Vector3(3, 1.2, 0), "color": Color(0.90, 0.40, 0.20)})
	for x in [-2, 2]:
		goods.append({"pos": Vector3(x, 0.5, 2), "color": Color(0.75, 0.45, 0.25)})   # dzbany
	_sort_by_height(goods)
	stages = [
		{"name": "Kramy", "cost": {"drewno": 14, "piaskowiec": 10}, "blocks": stalls},
		{"name": "Kolorowe markizy", "cost": {"liscie": 14, "drewno": 6}, "blocks": awn},
		{"name": "Towary", "cost": {"zloto": 4, "klejnoty": 2}, "blocks": goods},
	]


# Karawanseraj: kwadratowy zajazd z dziedzińcem, łukowa brama, płaski dach z blankami.
func _define_caravanserai() -> void:
	project_name = "Karawanseraj"
	half_ext = Vector2(4.0, 3.0)
	half_size = 4.0
	done_text = ["Karawanseraj gotowy!", "Karawany mają gdzie odpocząć. Teraz pałac kupca."]
	var walls := []
	for y in [0.5, 1.5, 2.5]:
		for x in range(-4, 5):
			for z in range(-3, 4):
				if absi(x) != 4 and absi(z) != 3:
					continue
				if x == 0 and z == 3 and y < 2.0:
					continue   # brama
				walls.append({"pos": Vector3(x, y, z), "color": _sand(x, y, z)})
	_sort_by_height(walls)
	var court := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			court.append({"pos": Vector3(x, -0.42, z), "color": SAND_B.darkened(0.08) if (x + z) % 2 == 0 else SAND_A})
	court.append({"pos": Vector3(0, 0.5, 0), "color": Color(0.20, 0.45, 0.70)})       # sadzawka
	court.append({"pos": Vector3(-2, 0.5, -1), "color": Color(0.30, 0.60, 0.30)})     # palemka
	court.append({"pos": Vector3(2, 0.5, -1), "color": Color(0.30, 0.60, 0.30)})
	_sort_by_height(court)
	var top := []
	for x in range(-4, 5):
		for z in range(-3, 4):
			if (absi(x) == 4 or absi(z) == 3) and (x + z) % 2 == 0:
				top.append({"pos": Vector3(x, 3.5, z), "color": _sand(x, 3, z)})   # blanki
	top.append({"pos": Vector3(0, 2.5, 3), "color": AWNINGS[0]})   # łuk bramy
	top.append({"pos": Vector3(-4, 4.5, -3), "color": Color(0.85, 0.20, 0.25)})
	top.append({"pos": Vector3(4, 4.5, -3), "color": Color(0.20, 0.55, 0.85)})
	_sort_by_height(top)
	stages = [
		{"name": "Mury", "cost": {"piaskowiec": 22}, "blocks": walls},
		{"name": "Dziedziniec", "cost": {"piaskowiec": 10, "drewno": 10}, "blocks": court},
		{"name": "Blanki i proporce", "cost": {"drewno": 10, "liscie": 10}, "blocks": top},
	]


# Pałac kupca: szeroki gmach z piaskowca, dwie wieżyczki i wielka złota kopuła (błyszczy po ukończeniu).
func _define_merchant_palace() -> void:
	project_name = "Pałac kupca"
	half_ext = Vector2(4.5, 4.0)
	half_size = 4.5
	done_text = ["Pałac kupca ukończony!", ""]
	var base := []
	for x in range(-4, 5):
		for z in range(-4, 5):
			base.append({"pos": Vector3(x, 0.5, z), "color": _sand(x, 0, z)})
	_sort_by_height(base)
	var walls := []
	for y in [1.5, 2.5, 3.5]:
		for x in range(-3, 4):
			for z in range(-3, 4):
				if absi(x) != 3 and absi(z) != 3:
					continue
				var arch: bool = z == 3 and absi(x) <= 1 and y < 3.0
				walls.append({"pos": Vector3(x, y, z), "color": Color(0.15, 0.12, 0.10) if arch else _sand(x, y, z)})
	_sort_by_height(walls)
	var towers := []
	for tx in [-4, 4]:
		for y in [1.5, 2.5, 3.5, 4.5, 5.5]:
			towers.append({"pos": Vector3(tx, y, 4), "color": _sand(tx, y, 4)})
		towers.append({"pos": Vector3(tx, 6.5, 4), "color": GOLD})
	_sort_by_height(towers)
	var dome := []
	for layer in [[3, 4.5], [3, 5.5], [2, 6.5], [2, 7.5], [1, 8.5]]:
		var r: int = layer[0]
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if Vector2(x, z).length() <= r + 0.3:
					dome.append({"pos": Vector3(x, layer[1], z), "color": GOLD if (x + z) % 2 == 0 else GOLD2})
	dome.append({"pos": Vector3(0, 9.5, 0), "color": Color(0.30, 0.75, 0.95)})   # klejnot na szczycie
	_sort_by_height(dome)
	stages = [
		{"name": "Fundament", "cost": {"piaskowiec": 24}, "blocks": base},
		{"name": "Mury i łuki", "cost": {"piaskowiec": 20, "drewno": 8}, "blocks": walls},
		{"name": "Wieżyczki", "cost": {"piaskowiec": 14, "zloto": 6}, "blocks": towers},
		{"name": "Złota kopuła", "cost": {"zloto": 12, "klejnoty": 5}, "blocks": dome},
	]


# ---------- Wyspa 10: Wyspa Koronna (finał) ----------

const MARBLE_A := Color(0.94, 0.93, 0.90)
const MARBLE_B := Color(0.86, 0.85, 0.84)
const ROYAL := Color(0.45, 0.15, 0.55)
const ROOF_BLUE := Color(0.22, 0.35, 0.65)


func _marble(x: int, y: float, z: int) -> Color:
	return MARBLE_A if (x * 2 + int(y) + z) % 3 != 0 else MARBLE_B


# Ratusz: marmurowy gmach, wieża z zegarem, niebieski dach.
func _define_town_hall() -> void:
	project_name = "Ratusz"
	half_ext = Vector2(3.0, 2.5)
	half_size = 3.0
	done_text = ["Ratusz gotowy!", "Burmistrz zaprasza na rynek."]
	var base := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			base.append({"pos": Vector3(x, 0.5, z), "color": _marble(x, 0, z)})
	for y in [1.5, 2.5]:
		for x in range(-3, 4):
			for z in range(-2, 3):
				if absi(x) == 3 or absi(z) == 2:
					var win: bool = z == 2 and absi(x) == 2 and y == 2.5
					base.append({"pos": Vector3(x, y, z), "color": Color(0.70, 0.92, 0.98) if win else _marble(x, y, z)})
	_sort_by_height(base)
	var walls := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			walls.append({"pos": Vector3(x, 3.5, z), "color": Color(0.72, 0.38, 0.28) if (x + z) % 2 == 0 else Color(0.64, 0.32, 0.24)})
	for x in range(-2, 3):
		for z in range(-1, 2):
			walls.append({"pos": Vector3(x, 4.5, z), "color": ROOF_BLUE})
	_sort_by_height(walls)
	var tower := []
	for y in [5.5, 6.5, 7.5]:
		for p in [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)]:
			tower.append({"pos": Vector3(p.x, y, p.y), "color": _marble(int(p.x), y, int(p.y))})
	tower.append({"pos": Vector3(0, 7.0, 1.6), "color": Color(0.98, 0.96, 0.90)})   # tarcza zegara
	tower.append({"pos": Vector3(0, 8.5, 0), "color": ROOF_BLUE})
	tower.append({"pos": Vector3(0, 9.5, 0), "color": GOLD})
	_sort_by_height(tower)
	stages = [
		{"name": "Marmurowe mury", "cost": {"marmur": 16, "kamien": 10}, "blocks": base},
		{"name": "Ceglane gzymsy i dach", "cost": {"cegly": 8, "drewno": 10}, "blocks": walls},
		{"name": "Wieża z zegarem", "cost": {"marmur": 8, "szklo": 6, "sztabki": 4}, "blocks": tower},
	]


# Rynek: bruk, fontanna z marmuru (tryska po ukończeniu), kramy z płóciennymi daszkami.
func _define_town_square() -> void:
	project_name = "Rynek z fontanną"
	half_ext = Vector2(2.4, 2.4)
	half_size = 2.0
	done_text = ["Rynek gotowy!", "Fontanna tryska. Teraz domy mieszkańców."]
	var paving := []
	for x in range(-5, 6):
		for z in range(-5, 6):
			if Vector2(x, z).length() < 5.6:
				paving.append({"pos": Vector3(x, -0.42, z), "color": Color(0.62, 0.60, 0.58) if (x + z) % 2 == 0 else Color(0.55, 0.54, 0.52)})
	paving.sort_custom(func(a, b): return Vector2(a.pos.x, a.pos.z).length() < Vector2(b.pos.x, b.pos.z).length())
	var fountain := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) == 2 or absi(z) == 2:
				fountain.append({"pos": Vector3(x, 0.5, z), "color": _marble(x, 0, z)})
			else:
				fountain.append({"pos": Vector3(x, 0.3, z), "color": Color(0.35, 0.65, 0.90)})
	fountain.append({"pos": Vector3(0, 1.0, 0), "color": MARBLE_A})
	fountain.append({"pos": Vector3(0, 2.0, 0), "color": MARBLE_B})
	fountain.append({"pos": Vector3(0, 2.6, 0), "color": Color(0.80, 0.70, 0.95)})   # perłowa kula
	_sort_by_height(fountain)
	var stalls := []
	for corner in [Vector2(-4, -3), Vector2(4, -3), Vector2(-4, 3), Vector2(4, 3)]:
		for y in [0.5, 1.5]:
			stalls.append({"pos": Vector3(corner.x, y, corner.y), "color": Color(0.48, 0.33, 0.20)})
		stalls.append({"pos": Vector3(corner.x, 2.5, corner.y), "color": AWNINGS[int(corner.x + corner.y + 8) % 4]})
	_sort_by_height(stalls)
	stages = [
		{"name": "Bruk", "cost": {"kamien": 20}, "blocks": paving},
		{"name": "Marmurowa fontanna", "cost": {"marmur": 12, "perly": 4}, "blocks": fountain},
		{"name": "Kramy z daszkami", "cost": {"drewno": 12, "plotno": 8}, "blocks": stalls},
	]


# Domy mieszkańców: sześć kolorowych kamieniczek w rzędzie (po dwie na etap).
func _define_houses() -> void:
	project_name = "Domy mieszkańców"
	half_ext = Vector2(6.0, 2.0)
	half_size = 6.0
	done_text = ["Domy gotowe!", "Mieszkańcy mają gdzie zamieszkać. Ostatni: pałac!"]
	var fronts := [Color(0.95, 0.80, 0.55), Color(0.70, 0.85, 0.95), Color(0.95, 0.70, 0.70), Color(0.75, 0.90, 0.70), Color(0.95, 0.90, 0.70), Color(0.85, 0.75, 0.95)]
	var roofs := [Color(0.72, 0.36, 0.26), ROOF_BLUE, Color(0.35, 0.50, 0.30)]
	stages = []
	var costs := [{"drewno": 16, "cegly": 8}, {"drewno": 14, "szklo": 6}, {"kamien": 12, "plotno": 6}]
	var names := ["Domy 1 i 2", "Domy 3 i 4", "Domy 5 i 6"]
	for st in 3:
		var blocks := []
		for h in 2:
			var idx: int = st * 2 + h
			var cx: int = -5 + idx * 2
			for y in [0.5, 1.5, 2.5]:
				for x in [cx, cx + 1]:
					for z in [-1, 0, 1]:
						if z != 1 and x != cx and x != cx + 1:
							continue
						var win: bool = z == 1 and y == 1.5 and x == cx + 1
						var door: bool = z == 1 and y < 1.0 and x == cx
						blocks.append({"pos": Vector3(x, y, z), "color": Color(0.70, 0.92, 0.98) if win else (Color(0.40, 0.27, 0.15) if door else fronts[idx])})
			for x in [cx, cx + 1]:
				for z in [-1, 0, 1]:
					blocks.append({"pos": Vector3(x, 3.5, z), "color": roofs[idx % 3]})
				blocks.append({"pos": Vector3(x, 4.5, 0), "color": roofs[idx % 3].darkened(0.1)})
		_sort_by_height(blocks)
		stages.append({"name": names[st], "cost": costs[st], "blocks": blocks})


# Pałac królewski: marmurowe mury, cztery wieże z flagami, szklane okna i złota korona na szczycie.
func _define_royal_palace() -> void:
	project_name = "Pałac królewski"
	half_ext = Vector2(6.0, 5.0)
	half_size = 6.0
	done_text = ["Pałac ukończony!", ""]
	var base := []
	for x in range(-6, 7):
		for z in range(-5, 6):
			base.append({"pos": Vector3(x, 0.5, z), "color": _marble(x, 0, z)})
	for x in range(-2, 3):
		base.append({"pos": Vector3(x, 0.5, 6), "color": MARBLE_B})   # schody
	_sort_by_height(base)
	var walls := []
	for y in [1.5, 2.5, 3.5, 4.5]:
		for x in range(-5, 6):
			for z in range(-4, 5):
				if absi(x) != 5 and absi(z) != 4:
					continue
				var gate: bool = z == 4 and absi(x) <= 1 and y < 3.0
				var brick: bool = int(y) == 4
				walls.append({"pos": Vector3(x, y, z), "color": Color(0.20, 0.15, 0.12) if gate else (Color(0.72, 0.36, 0.26) if brick else _marble(x, y, z))})
	_sort_by_height(walls)
	var towers := []
	for t in [Vector2(-5, -4), Vector2(5, -4), Vector2(-5, 4), Vector2(5, 4)]:
		for y in [5.5, 6.5, 7.5, 8.5]:
			for d in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
				towers.append({"pos": Vector3(t.x + d.x - 0.5, y, t.y + d.y - 0.5), "color": _marble(int(t.x), y, int(t.y))})
		towers.append({"pos": Vector3(t.x, 9.5, t.y), "color": Color(0.30, 0.31, 0.36)})   # iglica (metal)
	_sort_by_height(towers)
	var windows := []
	for x in [-3, 3]:
		for y in [2.5, 3.5]:
			windows.append({"pos": Vector3(x, y, 4.05), "color": Color(0.70, 0.92, 0.98)})
	for t in [Vector2(-5, -4), Vector2(5, -4), Vector2(-5, 4), Vector2(5, 4)]:
		windows.append({"pos": Vector3(t.x, 10.5, t.y), "color": ROYAL})                    # flagi z płótna
		windows.append({"pos": Vector3(t.x + 0.6, 10.5, t.y), "color": ROYAL.lightened(0.2)})
	for x in range(-4, 5):
		for z in range(-3, 4):
			windows.append({"pos": Vector3(x, 5.5, z), "color": ROOF_BLUE if (x + z) % 2 == 0 else ROOF_BLUE.darkened(0.1)})
	_sort_by_height(windows)
	var crown := []
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) == 2 or absi(z) == 2:
				crown.append({"pos": Vector3(x, 6.5, z), "color": GOLD})
				if (x + z) % 2 == 0:
					crown.append({"pos": Vector3(x, 7.5, z), "color": GOLD2})
	crown.append({"pos": Vector3(0, 7.0, 2.1), "color": Color(0.85, 0.15, 0.25)})   # rubin
	crown.append({"pos": Vector3(0, 7.0, -2.1), "color": Color(0.30, 0.75, 0.95)})  # szafir
	crown.append({"pos": Vector3(2.1, 7.0, 0), "color": Color(0.95, 0.95, 1.0)})    # perła
	crown.append({"pos": Vector3(-2.1, 7.0, 0), "color": Color(0.95, 0.95, 1.0)})
	_sort_by_height(crown)
	stages = [
		{"name": "Marmurowy fundament", "cost": {"marmur": 24, "kamien": 12}, "blocks": base},
		{"name": "Mury z ceglanym gzymsem", "cost": {"marmur": 22, "cegly": 10}, "blocks": walls},
		{"name": "Cztery wieże", "cost": {"marmur": 16, "sztabki": 8}, "blocks": towers},
		{"name": "Okna, dach i sztandary", "cost": {"szklo": 10, "plotno": 10}, "blocks": windows},
		{"name": "Złota korona", "cost": {"zloto": 10, "perly": 6}, "blocks": crown},
	]


# ---------- Drewniany dom (wyspa 2): 7 x 5 klocków, dach dwuspadowy ----------

func _define_house() -> void:
	project_name = "Dom"
	half_ext = Vector2(3.5, 2.5)
	half_size = 3.5
	var stone := Color(0.62, 0.62, 0.64)
	var clay := Color(0.74, 0.46, 0.32)
	var plank := Color(0.80, 0.60, 0.38)
	var plank2 := Color(0.72, 0.53, 0.32)
	var beam := Color(0.50, 0.33, 0.19)
	var glass := Color(0.62, 0.84, 0.95)
	var door := Color(0.42, 0.26, 0.14)
	var tile := Color(0.70, 0.30, 0.22)
	var tile2 := Color(0.60, 0.25, 0.19)

	# Etap 1: fundament z kamienia i gliny
	var found := []
	for x in range(-3, 4):
		for z in range(-2, 3):
			var edge: bool = abs(x) == 3 or abs(z) == 2
			found.append({"pos": Vector3(x, 0.5, z), "color": stone if edge else clay})
	found.sort_custom(func(a, b): return a.pos.x + a.pos.z * 0.5 < b.pos.x + b.pos.z * 0.5)

	# Otwory: drzwi z przodu, okna z przodu, z tyłu i po bokach (wypełniane w etapie 3)
	var openings := {Vector3(0, 1.5, 2): door, Vector3(0, 2.5, 2): door,
		Vector3(-2, 2.5, 2): glass, Vector3(2, 2.5, 2): glass,
		Vector3(-2, 2.5, -2): glass, Vector3(2, 2.5, -2): glass,
		Vector3(-3, 2.5, 0): glass, Vector3(3, 2.5, 0): glass}

	# Etap 2: ściany z desek, belka na górze
	var walls := []
	for y in [1.5, 2.5, 3.5]:
		for x in range(-3, 4):
			for z in range(-2, 3):
				if abs(x) != 3 and abs(z) != 2:
					continue
				var pos := Vector3(x, y, z)
				if openings.has(pos):
					continue
				var corner: bool = abs(x) == 3 and abs(z) == 2
				var c: Color = beam if corner or y == 3.5 else (plank if (x + z + int(y)) % 2 == 0 else plank2)
				walls.append({"pos": pos, "color": c})
	walls.sort_custom(func(a, b):
		if a.pos.y != b.pos.y:
			return a.pos.y < b.pos.y
		return atan2(a.pos.z, a.pos.x) < atan2(b.pos.z, b.pos.x))

	# Etap 3: drzwi, okna, zasłony z lnu (parapety) i komin
	var details := []
	for pos in openings:
		details.append({"pos": pos, "color": openings[pos]})
	details.sort_custom(func(a, b): return a.pos.x < b.pos.x)

	# Etap 4: dach dwuspadowy z dachówek (glina) i szczyty z desek
	var roof := []
	for k in 4:
		var y := 4.5 + k
		var zs := [3 - k, -(3 - k)] if k < 3 else [0]
		for z in zs:
			for x in range(-4, 5):
				roof.append({"pos": Vector3(x, y, z), "color": tile if (x + k) % 2 == 0 else tile2})
	for k in 3:
		for z in range(-(2 - k), 3 - k):
			for x in [-3, 3]:
				roof.append({"pos": Vector3(x, 4.5 + k, z), "color": plank2})
	for y in [6.5, 7.5, 8.5]:
		roof.append({"pos": Vector3(2, y, -1), "color": stone})
	roof.sort_custom(func(a, b):
		if a.pos.y != b.pos.y:
			return a.pos.y < b.pos.y
		return a.pos.x < b.pos.x)

	stages = [
		{"name": "Fundament", "cost": {"kamien": 10, "glina": 8}, "blocks": found},
		{"name": "Ściany", "cost": {"deski": 14, "drewno": 6}, "blocks": walls},
		{"name": "Drzwi i okna", "cost": {"deski": 6, "len": 8, "glina": 4}, "blocks": details},
		{"name": "Dach", "cost": {"deski": 10, "glina": 8, "len": 4}, "blocks": roof},
	]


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

# ---------- Miękkie cienie w zakamarkach ----------
# Każdy postawiony klocek 1x1x1 dostaje siatkę przyciemnioną tam, gdzie styka się z sąsiadami
# (narożniki, styk ściany z dachem, wnęki okien).
func _apply_ao() -> void:
	if not is_inside_tree():
		return
	var unit: Mesh = Vox.box_mesh(Vector3.ONE)
	var ghost := Vox.ghost_mat()
	var blocks := []
	var occ := {}
	for c in get_children():
		if c is MeshInstance3D and c.material_override != ghost and not c.is_queued_for_deletion():
			if c.mesh == unit or c.has_meta("ao"):
				var key := Vector3i(roundi(c.position.x), floori(c.position.y), roundi(c.position.z))
				occ[key] = true
				blocks.append([c, key])
	for b in blocks:
		var key: Vector3i = b[1]
		var mask := 0
		for z in [-1, 0, 1]:
			for y in [-1, 0, 1]:
				for x in [-1, 0, 1]:
					if occ.has(key + Vector3i(x, y, z)):
						mask |= 1 << ((x + 1) + (y + 1) * 3 + (z + 1) * 9)
		var mi: MeshInstance3D = b[0]
		mi.mesh = Vox.block_ao_mesh(mask)
		mi.set_meta("ao", true)


# ---------- Drobiazgi przy gotowym budynku ----------
# Beczki, skrzynie, doniczki, worki, drewno na opał i latarenki stoją tuż przy ścianach
# (w pasie, którego postać i tak nie przekracza), nigdy przy wejściu.
var _props: Node3D


func _dress() -> void:
	if _props:
		_props.queue_free()
		_props = null
	if not solid or built_top < 3.0:
		return
	var walls := {}
	var floor_cells := {}
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for st in stages:
		for b in st.blocks:
			var bp: Vector3 = b.pos
			if absf(bp.y - 0.5) < 0.1:
				floor_cells[Vector2i(roundi(bp.x), roundi(bp.z))] = true
			var bc: Color = b.color
			if absf(bp.y - 1.5) < 0.1 and bc.get_luminance() > 0.2:   # ciemne klocki to drzwi/łuki
				walls[Vector2i(roundi(bp.x), roundi(bp.z))] = true
				mn = Vector2(minf(mn.x, bp.x), minf(mn.y, bp.z))
				mx = Vector2(maxf(mx.x, bp.x), maxf(mx.y, bp.z))
	if walls.is_empty():
		return
	_props = Node3D.new()
	add_child(_props)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(project + str(position.round()))
	var gap := 0.18
	var sides := [
		[Vector2(1, 0), mx.x], [Vector2(-1, 0), mn.x], [Vector2(0, 1), mx.y], [Vector2(0, -1), mn.y]]
	var kind_i := rng.randi() % 6
	for sd in sides:
		var nrm: Vector2 = sd[0]
		var edge: float = sd[1]
		# pas między ścianą a granicą kolizji
		var limit: float = (half_ext.x if nrm.x != 0 else half_ext.y) + 0.4
		var off: float = absf(edge) + 0.5 + gap
		if off + 0.2 > limit + 0.05:
			continue
		var last := -99
		for k in range(-12, 13):
			var cell := Vector2i(roundi(edge), k) if nrm.x != 0 else Vector2i(k, roundi(edge))
			if not walls.has(cell) or k - last < 2 or rng.randf() > 0.6:
				continue
			# nie obok wejścia: sąsiad wzdłuż ściany (w obrębie budynku) musi być ścianą
			var lo: float = mn.y if nrm.x != 0 else mn.x
			var hi: float = mx.y if nrm.x != 0 else mx.x
			var ok := true
			for dk in [-1, 1]:
				var kk: int = k + dk
				if kk < roundi(lo) or kk > roundi(hi):
					continue
				var nb := Vector2i(cell.x, kk) if nrm.x != 0 else Vector2i(kk, cell.y)
				if not walls.has(nb):
					ok = false
			if not ok:
				continue
			last = k
			var along := Vector3(0, 0, k) if nrm.x != 0 else Vector3(k, 0, 0)
			var pos := along + Vector3(nrm.x, 0, nrm.y) * off
			# stoi na posadzce/fundamencie, jeśli jest pod nią
			var under := Vector2i(roundi(pos.x), roundi(pos.z))
			if floor_cells.has(under) and not walls.has(under):
				pos.y = 1.0
			var prop := _prop(kind_i % 6, rng)
			kind_i += 1 + rng.randi() % 2
			prop.position = pos
			prop.rotation.y = atan2(nrm.x, nrm.y)
			_props.add_child(prop)


func _prop(kind: int, rng: RandomNumberGenerator) -> Node3D:
	var n := Node3D.new()
	var wood := Color(0.58, 0.40, 0.22)
	match kind:
		0:   # beczka z obręczami
			n.add_child(Vox.cube(wood, Vector3(0, 0.22, 0), Vector3(0.32, 0.44, 0.32)))
			for y in [0.08, 0.36]:
				n.add_child(Vox.cube(Color(0.35, 0.35, 0.38), Vector3(0, y, 0), Vector3(0.34, 0.04, 0.34)))
			n.add_child(Vox.cube(wood.darkened(0.2), Vector3(0, 0.45, 0), Vector3(0.26, 0.02, 0.26)))
		1:   # skrzynia z ramą
			n.add_child(Vox.cube(Color(0.70, 0.52, 0.30), Vector3(0, 0.17, 0), Vector3(0.34, 0.34, 0.34)))
			n.add_child(Vox.cube(Color(0.48, 0.32, 0.18), Vector3(0, 0.17, 0.0), Vector3(0.36, 0.06, 0.36)))
			n.add_child(Vox.cube(Color(0.48, 0.32, 0.18), Vector3(0, 0.33, 0.0), Vector3(0.36, 0.03, 0.36)))
		2:   # doniczka z kwiatami
			n.add_child(Vox.cube(Color(0.80, 0.45, 0.30), Vector3(0, 0.1, 0), Vector3(0.26, 0.2, 0.26)))
			n.add_child(Vox.cube(Color(0.30, 0.55, 0.25), Vector3(0, 0.27, 0), Vector3(0.24, 0.14, 0.24)))
			var fc: Color = [Color(1.0, 0.85, 0.2), Color(1.0, 0.5, 0.7), Color(0.95, 0.3, 0.3), Color(0.7, 0.5, 1.0)][rng.randi() % 4]
			for f in [Vector3(-0.06, 0.37, 0.05), Vector3(0.07, 0.39, -0.04), Vector3(0.0, 0.41, 0.07)]:
				n.add_child(Vox.cube(fc, f, Vector3(0.08, 0.06, 0.08)))
		3:   # worki
			n.add_child(Vox.cube(Color(0.88, 0.80, 0.62), Vector3(-0.04, 0.15, 0), Vector3(0.3, 0.3, 0.26)))
			n.add_child(Vox.cube(Color(0.70, 0.55, 0.35), Vector3(-0.04, 0.32, 0), Vector3(0.12, 0.06, 0.12)))
			n.add_child(Vox.cube(Color(0.84, 0.76, 0.58), Vector3(0.1, 0.1, 0.08), Vector3(0.22, 0.2, 0.2)))
		4:   # stos drewna na opał
			for i in 3:
				n.add_child(Vox.cube(Color(0.55, 0.36, 0.2) if i % 2 == 0 else Color(0.48, 0.31, 0.17), Vector3(-0.1 + i * 0.1, 0.07, 0), Vector3(0.1, 0.12, 0.34)))
			for i in 2:
				n.add_child(Vox.cube(Color(0.52, 0.34, 0.19), Vector3(-0.05 + i * 0.1, 0.18, 0), Vector3(0.1, 0.11, 0.34)))
			n.add_child(Vox.cube(Color(0.86, 0.72, 0.52), Vector3(0, 0.18, 0.175), Vector3(0.2, 0.08, 0.01)))
		_:   # latarenka na słupku (nocą świeci)
			n.add_child(Vox.cube(Color(0.30, 0.28, 0.28), Vector3(0, 0.45, 0), Vector3(0.07, 0.9, 0.07)))
			n.add_child(Vox.cube(Color(0.25, 0.24, 0.24), Vector3(0, 0.92, 0), Vector3(0.2, 0.04, 0.2)))
			n.add_child(Vox.cube(Color(1.0, 0.85, 0.45), Vector3(0, 1.02, 0), Vector3(0.14, 0.16, 0.14)))
			n.add_child(Vox.cube(Color(0.25, 0.24, 0.24), Vector3(0, 1.12, 0), Vector3(0.2, 0.04, 0.2)))
	for c in n.get_children():
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if kind == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return n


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
			built_top = maxf(built_top, info.pos.y + 0.5)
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
	if _queue.is_empty():
		get_tree().create_timer(0.5).timeout.connect(_apply_ao)
	if _queue.is_empty() and _announce:
		_announce = false
		var done := create_tween()
		done.tween_interval(0.4)
		done.tween_callback(func():
			_dress()
			build_finished.emit())
	var mi: MeshInstance3D = entry[0]
	var info: Dictionary = entry[1]
	if not is_instance_valid(mi):
		return
	mi.material_override = Vox.mat(info.color)
	built_top = maxf(built_top, info.pos.y + 0.5)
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
		_update_plot()
	else:
		_spawn_ghosts()


# Niebieska płyta pod placem budowy, dopóki budowla nie jest ukończona.
var _plot: MeshInstance3D
func _update_plot() -> void:
	if is_complete():
		if _plot:
			_plot.queue_free()
			_plot = null
		return
	if _plot:
		return
	_plot = Vox.cube(Color.WHITE, Vector3(0, 0.03, 0), Vector3(half_ext.x * 2.0 + 0.6, 0.06, half_ext.y * 2.0 + 0.6))
	_plot.material_override = Vox.ghost_mat()
	_plot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_plot)


func _spawn_ghosts() -> void:
	_update_plot()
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
	_plot = null
	stage = clampi(p_stage, 0, stages.size())
	delivered = p_delivered.duplicate()
	built_top = 0.0
	for i in range(stage):
		for info in stages[i].blocks:
			add_child(Vox.cube(info.color, info.pos))
			built_top = maxf(built_top, info.pos.y + 0.5)
	if not is_complete():
		_spawn_ghosts()
		_reveal(false)
	else:
		_update_plot()
		_dress()
	_apply_ao()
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
