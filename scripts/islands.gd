# Dane wysp. Każda wyspa ma własny wygląd, surowce, kolejne cele i pomost z łodzią.
# Nowa wyspa = nowy wpis tutaj (i ewentualnie nowy projekt w build_site.gd).
extends RefCounted

const ISLANDS := {
	1: {
		"name": "Plaża Rozbitka",
		"seed": 2026,
		"sand_band": 2.6,
		"grass": [Color(0.42, 0.72, 0.30), Color(0.37, 0.66, 0.27)],
		"pier_dir": Vector2(0.55, 0.83),
		"resources": [["tree", 11], ["rock", 7], ["bush", 6]],
		"project": "shack",
		# kolejne cele na wyspie; "site" = wielka budowla, reszta to małe projekty (SMALL_PROJECTS w main.gd)
		"goals": ["site", "boat"],
		"items": ["drewno", "liscie", "kamien"],
		"site_done": ["Szałas ukończony!", "Teraz napraw łódź przy pomoście."],
		"all_done": ["Łódź gotowa do drogi!", "Wejdź na pomost i wypłyń na kolejną wyspę."],
	},
	2: {
		"name": "Zielona Dolina",
		"seed": 777,
		"radius": 12.6,
		"sand_band": 1.7,
		"grass": [Color(0.36, 0.70, 0.30), Color(0.31, 0.63, 0.26)],
		"pier_dir": Vector2(-0.6, 0.8),
		"resources": [["clay", 5], ["flax", 6], ["rock", 6], ["tree", 11], ["bush", 4]],
		"project": "house",
		"goals": ["workbench", "site"],
		"items": ["drewno", "liscie", "kamien", "glina", "len", "deski"],
		"workbench_pos": Vector3(6.5, 0, 1.5),
		"site_done": ["Dom ukończony!", "Stolarz wprowadził się do doliny."],
		"all_done": ["Zielona Dolina ukończona!", "Stolarz robi deski 2× szybciej. Kolejne wyspy w następnych wersjach."],
	},
}

# Wyspy, które pokazujemy jako „wkrótce” na mapie rejsów.
const COMING := {3: "Grzybowy Las"}


static func get_island(id: int) -> Dictionary:
	return ISLANDS.get(id, ISLANDS[1])
