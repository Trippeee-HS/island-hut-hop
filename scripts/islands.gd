# Dane wysp. Każda wyspa ma własny wygląd, surowce, kolejne cele i pomost z łodzią.
# Zasada: każda kolejna wyspa jest większa (radius) i ma własny kształt brzegu (coast),
# kolory, roślinność i charakterystyczny element krajobrazu (np. staw, ścieżka).
# Nowa wyspa = nowy wpis tutaj (i ewentualnie nowy projekt w build_site.gd).
extends RefCounted

const ISLANDS := {
	1: {
		"name": "Plaża Rozbitka",
		"seed": 2026,
		"radius": 15.0,
		"sand_band": 2.6,
		"grass": [Color(0.42, 0.72, 0.30), Color(0.37, 0.66, 0.27)],
		"pier_dir": Vector2(0.55, 0.83),
		"resources": [["big_tree", 2], ["big_rock", 2], ["tree", 14], ["rock", 9], ["bush", 8]],
		"project": "shack",
		# kolejne cele na wyspie; "site" = wielka budowla, reszta to małe projekty (SMALL_PROJECTS w main.gd)
		"goals": ["site", "boat"],
		"items": ["drewno", "liscie", "kamien"],
		"site_done": ["Szałas ukończony!", "Teraz napraw łódź przy pomoście."],
		"all_done": ["Plaża Rozbitka ukończona!", "Nagroda: naprawiona łódź, możesz pływać między wyspami."],
		"next_hint": "Wejdź na pomost i dotknij „Wypłyń!”, żeby popłynąć do Zielonej Doliny.",
	},
	2: {
		"name": "Zielona Dolina",
		"seed": 777,
		"radius": 18.0,
		"coast": [1.3, 3, 0.8],                    # falisty brzeg z trzema zatoczkami
		"pond": [Vector2(-11.0, -9.0), 2.6],        # staw z liliami
		"path": true,                              # kamienna ścieżka od domu do pomostu
		"flowers": 0.16,                           # łąka: więcej kwiatów
		"sand_band": 1.7,
		"grass": [Color(0.36, 0.70, 0.30), Color(0.31, 0.63, 0.26)],
		"pier_dir": Vector2(-0.6, 0.8),
		"resources": [["big_tree", 3], ["big_rock", 2], ["clay", 7], ["flax", 8], ["rock", 8], ["tree", 15], ["bush", 6]],
		"project": "house",
		"goals": ["workbench", "site"],
		"items": ["drewno", "liscie", "kamien", "glina", "len", "deski"],
		"workbench_pos": Vector3(7.5, 0, 3.0),   # przed domem, na otwartej łące
		"site_done": ["Dom ukończony!", "Stolarz wprowadził się do doliny."],
		"all_done": ["Zielona Dolina ukończona!", "Nagroda: Stolarz robi deski 2× szybciej. Możesz płynąć do Grzybowego Lasu."],
		"next_hint": "Wejdź na pomost i popłyń do Grzybowego Lasu (wyspa 3).",
	},
	3: {
		"name": "Grzybowy Las",
		"seed": 3131,
		"radius": 22.0,
		"coast": [1.8, 4, 0.3],
		"sand_band": 1.4,
		"grass": [Color(0.24, 0.52, 0.26), Color(0.20, 0.46, 0.23)],
		"pier_dir": Vector2(0.3, 0.95),
		# strumień przecina wyspę; drugi brzeg (północ) dostępny po zbudowaniu mostka
		"stream": {"z0": 1.0, "amp": 1.6, "freq": 0.17, "half_width": 1.4},
		"fog": 0.012,
		"giant_mushrooms": 16,
		"flowers": 0.05,
		"sites": [
			{"id": "dryer", "project": "dryer", "pos": Vector3(-7, 0, 9)},
			{"id": "bridge", "project": "bridge", "pos": Vector3(0, 0, 1.0)},
			{"id": "garden", "project": "garden", "pos": Vector3(7, 0, -7)},
			{"id": "hut", "project": "herb_hut", "pos": Vector3(-6, 0, -11)},
		],
		"goals": ["dryer", "bridge", "garden", "hut"],
		# trzeci element: "south" / "north" = tylko po tej stronie strumienia
		"resources": [["big_tree", 3, ""], ["resin_pine", 6, "north"], ["herb", 9, "north"],
			["mushroom", 5, "south"], ["mushroom", 4, "north"], ["big_rock", 2, ""],
			["tree", 18, ""], ["rock", 9, ""], ["bush", 7, ""]],
		"items": ["drewno", "liscie", "kamien", "grzyby", "ziola", "zywica"],
		"site_done": ["Chata zielarki ukończona!", "Zielarka zamieszkała w lesie."],
		"all_done": ["Grzybowy Las ukończony!", "Nagroda: Zielarka sprawia, że surowce na tej wyspie odrastają 2× szybciej."],
		"next_hint": "Wejdź na pomost i popłyń na wyspę 4: Skaliste Wzgórza.",
	},
	4: {
		"name": "Skaliste Wzgórza",
		"seed": 4242,
		"radius": 25.0,
		"coast": [2.2, 5, 1.1],
		"sand_band": 1.2,
		"grass": [Color(0.46, 0.55, 0.28), Color(0.40, 0.50, 0.25)],
		"pier_dir": Vector2(-0.35, 0.94),
		# góry na północy: [środek, promień, wysokość w klockach]; nie da się po nich chodzić
		"peaks": [[Vector2(-9, -19), 6.5, 7], [Vector2(4, -21), 6.0, 8], [Vector2(14, -15), 5.0, 6], [Vector2(-18, -10), 4.5, 5]],
		# skały w morzu przy pomoście: przy pierwszym przypłynięciu łódź się o nie rozbija
		"reef": true,
		"flowers": 0.02,
		"sites": [
			{"id": "mine", "project": "mine", "pos": Vector3(-8, 0, -10)},
			{"id": "furnace", "project": "furnace", "pos": Vector3(3, 0, -6)},
			{"id": "forge", "project": "forge", "pos": Vector3(11, 0, 2)},
			{"id": "house", "project": "stone_house", "pos": Vector3(-7, 0, 5)},
		],
		"goals": ["mine", "furnace", "boat", "forge", "house"],
		"boat_stages": [
			{"name": "Nowy kadłub", "cost": {"drewno": 20, "kamien": 4}},
			{"name": "Żelazne okucia i żagiel", "cost": {"sztabki": 6, "liscie": 12, "drewno": 6}}],
		"boat_note": "Odbuduj łódź na końcu pomostu. Okucia zrobisz ze sztabek z pieca.",
		"boat_done": ["Łódź odbudowana!", "Jest mocniejsza niż kiedyś. Teraz kuźnia."],
		# trzeci element "@mine" = złoża rudy przy kopalni, odsłaniane dopiero po jej zbudowaniu
		"resources": [["big_rock", 3, ""], ["ore", 8, "@mine"], ["coal", 8, ""], ["big_tree", 2, ""],
			["tree", 16, ""], ["rock", 12, ""], ["bush", 8, ""]],
		"items": ["drewno", "liscie", "kamien", "ruda", "wegiel", "sztabki"],
		# piec: 1 ruda + 1 węgiel = 1 sztabka
		"stations": [{"site": "furnace", "in": ["ruda", "wegiel"], "out": "sztabki", "at": "przy piecu", "one": "sztabka",
			"stat": "ingots", "sfx": "stone", "tool": "pickaxe", "verb": "wytopisz",
			"where": {"ruda": "wykop ją przy kopalni", "wegiel": "wykop go z czarnych skał"}}],
		"site_done": ["Kamienny dom ukończony!", "Skaliste Wzgórza zdobyte."],
		"all_done": ["Skaliste Wzgórza ukończone!", "Nagroda Kowala: zbierasz o 20% szybciej na wszystkich wyspach."],
		"next_hint": "Wejdź na pomost i popłyń na wyspę 5: Rzeczne Mokradła.",
	},
	5: {
		"name": "Rzeczne Mokradła",
		"seed": 5555,
		"radius": 28.0,
		"coast": [1.5, 6, 0.4],
		"sand_band": 1.3,
		"grass": [Color(0.38, 0.56, 0.30), Color(0.33, 0.50, 0.27)],
		"pier_dir": Vector2(0.35, 0.94),
		# szeroka rzeka przez środek wyspy; północny brzeg dostępny po zbudowaniu mostu
		"stream": {"z0": -1.0, "amp": 2.5, "freq": 0.11, "half_width": 2.0},
		# stawy i rozlewiska (dno pod wodą, lilie, trzcina na brzegu)
		"ponds": [[Vector2(-15, 13), 4.5], [Vector2(-21, -4), 3.0], [Vector2(16, 17), 3.0], [Vector2(-7, -17), 3.5], [Vector2(13.6, -2.2), 1.6]],
		"marsh": true,
		"fog": 0.006,
		"flowers": 0.05,
		"chest_pos": Vector3(-3, 0, 7),
		"sites": [
			{"id": "kladka", "project": "boardwalk", "pos": Vector3(-11, 0, 12)},
			{"id": "brickworks", "project": "brickworks", "pos": Vector3(9, 0, 11)},
			{"id": "bridge", "project": "stone_bridge", "pos": Vector3(2, 0, -0.5)},
			{"id": "mill", "project": "mill", "pos": Vector3(11, 0, -6.5)},
		],
		"goals": ["kladka", "brickworks", "bridge", "mill"],
		# "@kladka" = trzcina przy kładce, dostępna dopiero po jej zbudowaniu
		"resources": [["big_tree", 2, ""], ["big_rock", 2, ""], ["reed", 10, "@kladka"], ["reed", 6, "north"],
			["sand", 8, "south"], ["clay", 6, "south"], ["clay", 4, "north"], ["tree", 18, ""], ["rock", 10, ""], ["bush", 7, ""]],
		"items": ["drewno", "liscie", "kamien", "glina", "piasek", "trzcina", "cegly"],
		# cegielnia: 1 glina + 1 piasek = 1 cegła
		"stations": [{"site": "brickworks", "in": ["glina", "piasek"], "out": "cegly", "at": "przy cegielni", "one": "cegła",
			"stat": "bricks", "sfx": "dig", "tool": "shovel", "verb": "wypalisz",
			"where": {"glina": "wykop ją łopatą z rudych kopców", "piasek": "nabierz go z żółtych kopczyków"}}],
		"site_done": ["Młyn wodny ukończony!", "Młynarz zamieszkał nad rzeką."],
		"all_done": ["Rzeczne Mokradła ukończone!", "Nagroda Młynarza: pomocnik nosi 6 surowców naraz zamiast 3."],
		"next_hint": "Wejdź na pomost i popłyń na wyspę 6: Koralowa Laguna.",
	},
	6: {
		"name": "Koralowa Laguna",
		"seed": 6161,
		"radius": 30.0,
		"coast": [1.4, 7, 0.9],
		"sand_band": 2.4,
		"grass": [Color(0.40, 0.72, 0.34), Color(0.34, 0.66, 0.30)],
		"pier_dir": Vector2(0.0, 1.0),
		# atol: pierścień lądu wokół płytkiej, turkusowej laguny (można w niej pływać i nurkować)
		"lagoon": [Vector2(0, -4), 13.0],
		"start_pos": Vector3(0, 0, 18),
		"chest_pos": Vector3(-3, 0, 21),
		"flowers": 0.10,
		"sites": [
			{"id": "hut", "project": "fishing_hut", "pos": Vector3(-8, 0, 16)},
			{"id": "smokehouse", "project": "smokehouse", "pos": Vector3(9, 0, 16)},
			{"id": "lighthouse", "project": "lantern", "pos": Vector3(3, 0, -24)},
			{"id": "harbor", "project": "stilt_harbor", "pos": Vector3(-4, 0, 8.5)},
		],
		"goals": ["hut", "smokehouse", "lighthouse", "harbor"],
		# "lagoon"/"lagoon_deep" = w wodzie laguny; "sand" = na plaży; "…@hut" = dopiero po zbudowaniu chatki (maska)
		"resources": [["big_tree", 2, ""], ["big_rock", 2, ""], ["coral", 12, "lagoon"], ["oyster", 8, "lagoon_deep@hut"],
			["shell", 10, "sand"], ["tree", 18, ""], ["rock", 10, ""], ["bush", 8, ""]],
		"items": ["drewno", "liscie", "kamien", "koral", "muszle", "perly"],
		"site_done": ["Przystań ukończona!", "Rybaczka przypłynęła do laguny."],
		"all_done": ["Koralowa Laguna ukończona!", "Nagroda Rybaczki: w wodzie poruszasz się tak szybko jak na lądzie."],
		"next_hint": "Wejdź na pomost i popłyń na wyspę 7: Mroźny Szczyt.",
	},
	7: {
		"name": "Mroźny Szczyt",
		"seed": 7171,
		"radius": 34.0,
		"coast": [1.6, 5, 0.5],
		"sand_band": 1.4,
		"grass": [Color(0.93, 0.95, 0.98), Color(0.86, 0.90, 0.96)],
		"shore": [Color(0.80, 0.84, 0.88), Color(0.74, 0.78, 0.84)],   # oblodzony, szary brzeg
		"side": Color(0.62, 0.64, 0.70),
		"snow": true,
		"pier_dir": Vector2(0.2, 0.98),
		# zamarznięta rzeka: cienki lód, nie da się po nim przejść; przeprawa kolejką linową
		"stream": {"z0": -6.0, "amp": 3.0, "freq": 0.09, "half_width": 2.6, "frozen": true},
		"peaks": [[Vector2(-25, -13), 7.0, 9], [Vector2(23, -16), 7.5, 10], [Vector2(-22, 13), 5.0, 6], [Vector2(25, 11), 5.5, 7], [Vector2(-12, -27), 4.5, 6]],
		"fog": 0.004,
		"fog_color": Color(0.80, 0.86, 0.95),
		"sky": Color(0.55, 0.70, 0.86),
		"start_pos": Vector3(0, 0, 14),
		"chest_pos": Vector3(-3, 0, 17),
		"sites": [
			{"id": "shelter", "project": "shelter", "pos": Vector3(-7, 0, 9)},
			{"id": "glassworks", "project": "glassworks", "pos": Vector3(10, 0, 8)},
			{"id": "bridge", "project": "cable_car", "pos": Vector3(0, 0, -6)},
			{"id": "lighthouse", "project": "lighthouse", "pos": Vector3(4, 0, -26)},
		],
		"goals": ["shelter", "glassworks", "bridge", "lighthouse"],
		"resources": [["big_tree", 2, ""], ["big_rock", 2, "south"], ["sand", 7, "south"], ["coal", 6, "south"], ["coal", 3, "north"],
			["ice", 6, "south"], ["ice", 5, "north"], ["rock", 8, "south"], ["rock", 5, "north"], ["tree", 20, ""], ["bush", 7, ""]],
		"items": ["drewno", "liscie", "granit", "lod", "piasek", "wegiel", "szklo"],
		# huta szkła: 1 piasek + 1 węgiel = 1 szkło
		"stations": [{"site": "glassworks", "in": ["piasek", "wegiel"], "out": "szklo", "at": "przy hucie szkła", "one": "szkło",
			"stat": "glass", "sfx": "stone", "tool": "pickaxe", "verb": "wytopisz",
			"where": {"piasek": "nabierz go z kopczyków na brzegu", "wegiel": "wykop go z czarnych skał"}}],
		"site_done": ["Latarnia morska świeci!", "Latarnik zamieszkał na Mroźnym Szczycie."],
		"all_done": ["Mroźny Szczyt ukończony!", "Nagroda Latarnika: plecak mieści o 8 więcej każdego surowca."],
		"next_hint": "Wejdź na pomost i popłyń na wyspę 8: Wyspa Wiatrów.",
	},
	8: {
		"name": "Wyspa Wiatrów",
		"seed": 8282,
		"radius": 37.0,
		"coast": [2.0, 6, 1.3],
		"sand_band": 1.2,
		"grass": [Color(0.52, 0.68, 0.34), Color(0.46, 0.62, 0.30)],
		"side": Color(0.45, 0.42, 0.40),
		"pier_dir": Vector2(0.5, 0.86),
		# klify wzdłuż północnego i zachodniego brzegu; na nich gniazda mew
		"peaks": [[Vector2(-31, -10), 6.0, 7], [Vector2(-27, -24), 7.0, 8], [Vector2(-10, -33), 6.0, 7], [Vector2(10, -33), 6.5, 8], [Vector2(28, -20), 6.0, 7], [Vector2(-33, 6), 5.0, 6]],
		"windy": true,
		"flowers": 0.05,
		"start_pos": Vector3(4, 0, 18),
		"chest_pos": Vector3(0, 0, 21),
		"sites": [
			{"id": "loom", "project": "loom", "pos": Vector3(-8, 0, 12)},
			{"id": "sailmaker", "project": "sailmaker", "pos": Vector3(8, 0, 10)},
			{"id": "windmill", "project": "windmill", "pos": Vector3(-14, 0, -10)},
			{"id": "shipyard", "project": "shipyard", "pos": Vector3(16, 0, 22)},
		],
		"goals": ["loom", "sailmaker", "windmill", "shipyard", "bigboat"],
		"resources": [["big_tree", 2, ""], ["big_rock", 2, ""], ["nest", 9, "cliff"], ["flax", 14, ""], ["tree", 18, ""], ["rock", 12, ""], ["bush", 7, ""]],
		"items": ["drewno", "liscie", "lupek", "len", "piora", "plotno"],
		# krosno: 1 len = 1 płótno
		"stations": [{"site": "loom", "in": ["len"], "out": "plotno", "at": "przy krośnie", "one": "płótno",
			"stat": "cloth", "sfx": "place", "tool": "knife", "verb": "utkasz",
			"where": {"len": "zetnij go nożem na łące"}}],
		"site_done": ["Stocznia gotowa!", "Na pochylni czeka szkielet większej łodzi."],
		"all_done": ["Wyspa Wiatrów ukończona!", "Nagroda Żaglomistrza: większa łódź płynie 2× szybciej na wszystkie wyspy."],
		"next_hint": "Wróć łodzią na wcześniejsze wyspy albo rozwijaj ulepszenia. Wyspa 9 wkrótce.",
	},
}

# Wyspy, które pokazujemy jako „wkrótce” na mapie rejsów.
const COMING := {9: "Złote Wydmy"}


static func get_island(id: int) -> Dictionary:
	return ISLANDS.get(id, ISLANDS[1])
