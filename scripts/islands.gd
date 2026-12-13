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
		"next_hint": "Wróć łodzią na wcześniejsze wyspy albo rozwijaj ulepszenia. Wyspa 4 wkrótce.",
	},
}

# Wyspy, które pokazujemy jako „wkrótce” na mapie rejsów.
const COMING := {4: "Skaliste Wzgórza"}


static func get_island(id: int) -> Dictionary:
	return ISLANDS.get(id, ISLANDS[1])
