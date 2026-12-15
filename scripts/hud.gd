# Interfejs: górny pasek z plecakiem, karta celu, komunikaty, ulepszenia,
# menu (zapis, nowa gra, wyjście), ustawienia i ekran podróży.
extends CanvasLayer

const Icons = preload("res://scripts/icons.gd")

const Joystick = preload("res://scripts/joystick.gd")
const ITEMS := ["drewno", "liscie", "kamien", "glina", "len", "deski", "grzyby", "ziola", "zywica", "ruda", "wegiel", "sztabki", "trzcina", "piasek", "cegly", "koral", "muszle", "perly", "granit", "lod", "szklo", "lupek", "piora", "plotno", "piaskowiec", "zloto", "klejnoty", "marmur"]

var main: Node
var joystick: Control
var ui: Control

var _item_labels := {}
var _item_cells := {}
var _item_flow: HFlowContainer
var _goal_title: Label
var _goal_rows := []
var _goal_flow: HFlowContainer
var _last_note := ""
var _toast_panel: PanelContainer
var _toast: Label
var _toast_tween: Tween
var _upg_button: Button
var _sail_button: Button
var _upg_panel: PanelContainer
var _upg_rows := {}
var _menu_panel: PanelContainer
var _settings_panel: PanelContainer
var _confirm_panel: PanelContainer
var _fps_buttons := {}
var _sound_slider: HSlider
var _music_slider: HSlider
var _fade: ColorRect
var _travel_title: Label
var _travel_text: Label
var _bar_styles := {}


func build(p_main: Node) -> void:
	main = p_main
	process_mode = Node.PROCESS_MODE_ALWAYS
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = _make_theme()
	add_child(ui)

	joystick = Joystick.new()
	ui.add_child(joystick)

	_build_top()
	_build_toast()
	_build_bottom()
	_build_banner()
	_build_dim()
	_build_title()
	_build_upgrades()
	_build_menu()
	_build_settings()
	_build_confirm()
	_build_voyage()
	_build_achievements()
	_build_fade()
	_build_update_button()
	joystick.blockers = [_upg_button, _bag_button, _sail_button, _upg_panel, _menu_panel, _settings_panel, _confirm_panel, _update_button] + _late_blockers


# ---------- Wygląd ----------

func _box(color: Color, radius := 18, margin := 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margin + 4
	sb.content_margin_right = margin + 4
	sb.content_margin_top = margin
	sb.content_margin_bottom = margin
	return sb


func _make_theme() -> Theme:
	var th := Theme.new()
	th.default_font_size = 28
	var normal := _box(Color(0.20, 0.47, 0.80), 16, 10)
	var hover := _box(Color(0.26, 0.55, 0.90), 16, 10)
	var pressed := _box(Color(0.15, 0.36, 0.65), 16, 10)
	var disabled := _box(Color(0.30, 0.32, 0.36, 0.9), 16, 10)
	for state in [["normal", normal], ["hover", hover], ["pressed", pressed], ["disabled", disabled], ["focus", StyleBoxEmpty.new()]]:
		th.set_stylebox(state[0], "Button", state[1])
	th.set_color("font_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color(0.75, 0.75, 0.78))
	th.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.85))
	th.set_constant("outline_size", "Label", 6)
	th.set_stylebox("panel", "PanelContainer", _box(Color(0.08, 0.10, 0.16, 0.86)))
	var slider_bg := _box(Color(0.25, 0.27, 0.33), 8, 0)
	slider_bg.content_margin_top = 8
	slider_bg.content_margin_bottom = 8
	th.set_stylebox("slider", "HSlider", slider_bg)
	th.set_stylebox("grabber_area", "HSlider", _box(Color(0.30, 0.65, 1.0), 8, 8))
	th.set_stylebox("grabber_area_highlight", "HSlider", _box(Color(0.40, 0.72, 1.0), 8, 8))
	th.set_stylebox("background", "ProgressBar", _box(Color(0, 0, 0, 0.45), 6, 0))
	for k in ["ok", "warn", "full", "goal", "done"]:
		var c: Color = {"ok": Color(0.35, 0.85, 0.40), "warn": Color(1.0, 0.78, 0.20), "full": Color(1.0, 0.35, 0.30),
			"goal": Color(0.35, 0.70, 1.0), "done": Color(0.35, 0.85, 0.40)}[k]
		_bar_styles[k] = _box(c, 6, 0)
	return th


func _label(size: int, text := "") -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _bar(height := 12) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, height)
	b.max_value = 1.0
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func _button(text: String, cb: Callable, height := 84) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, height)
	b.pressed.connect(func():
		main.sfx.play("click", 0.02)
		cb.call())
	return b


# ---------- Płynne przewijanie palcem ----------
# Lista przesuwa się za palcem w każdym miejscu (także po przyciskach) i po puszczeniu toczy się dalej.
# Krótkie dotknięcie bez przesuwania naciska przycisk pod palcem; przesuwanie niczego nie naciska.
var _scrolls := {}


func _touch_scroll(sc: ScrollContainer) -> void:
	_scrolls[sc] = {"down": false, "drag": false, "start": Vector2.ZERO, "pos": 0.0, "vel": 0.0, "t": 0}
	sc.gui_input.connect(_on_scroll_input.bind(sc))


func _on_scroll_input(ev: InputEvent, sc: ScrollContainer) -> void:
	var st: Dictionary = _scrolls[sc]
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			st.down = true
			st.drag = false
			st.start = ev.position
			st.pos = float(sc.scroll_vertical)
			st.vel = 0.0
			st.t = Time.get_ticks_usec()
		else:
			if st.down and not st.drag:
				_tap_in(sc, sc.get_global_transform() * ev.position)
			st.down = false
		sc.accept_event()
	elif ev is InputEventMouseMotion and st.down:
		if not st.drag and ev.position.distance_to(st.start) > 14.0:
			st.drag = true
		if st.drag:
			st.pos = clampf(st.pos - ev.relative.y, 0.0, _scroll_max(sc))
			sc.scroll_vertical = int(st.pos)
			var now: int = Time.get_ticks_usec()
			var dt: float = maxf((now - st.t) / 1000000.0, 0.004)
			st.t = now
			st.vel = lerpf(st.vel, -ev.relative.y / dt, 0.4)
		sc.accept_event()


func _scroll_max(sc: ScrollContainer) -> float:
	var child: Control = sc.get_child(0) if sc.get_child_count() > 0 else null
	return maxf(0.0, (child.size.y if child else 0.0) - sc.size.y)


func _tap_in(sc: ScrollContainer, gpos: Vector2) -> void:
	for b in sc.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and b.get_global_rect().has_point(gpos):
			b.modulate = Color(0.8, 0.8, 0.8)
			create_tween().tween_property(b, "modulate", Color.WHITE, 0.18)
			b.pressed.emit()
			return


# bezwładność po puszczeniu palca
func _update_scrolls(delta: float) -> void:
	for sc in _scrolls:
		var st: Dictionary = _scrolls[sc]
		if st.down or absf(st.vel) < 15.0 or not sc.is_visible_in_tree():
			continue
		st.pos = clampf(st.pos + st.vel * delta, 0.0, _scroll_max(sc))
		sc.scroll_vertical = int(st.pos)
		st.vel *= pow(0.03, delta)
		if st.pos <= 0.0 or st.pos >= _scroll_max(sc):
			st.vel = 0.0


func _center_panel(width: int, height: int) -> PanelContainer:
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -width / 2
	p.offset_right = width / 2
	p.offset_top = -height / 2
	p.offset_bottom = height / 2
	p.add_theme_stylebox_override("panel", _box(Color(0.08, 0.10, 0.16, 0.95), 24, 24))
	p.visible = false
	ui.add_child(p)
	return p


# ---------- Górny pasek i karta celu ----------

func _build_top() -> void:
	var top := MarginContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	for side in ["left", "right", "top"]:
		top.add_theme_constant_override("margin_" + side, 20)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(col)

	# 1) pasek: kafelki surowców tej wyspy (ikonka + liczba) oraz Plecak i Menu
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(panel)
	panel.add_theme_stylebox_override("panel", _box(Color(0.08, 0.10, 0.16, 0.82), 18, 8))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	_item_flow = HFlowContainer.new()
	_item_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_flow.add_theme_constant_override("h_separation", 6)
	_item_flow.add_theme_constant_override("v_separation", 8)
	row.add_child(_item_flow)
	for item in ITEMS:
		var chip := Button.new()
		chip.custom_minimum_size = Vector2(74, 50)
		chip.focus_mode = Control.FOCUS_NONE
		chip.pressed.connect(func():
			show_toast("%s: %d/%d" % [main.ITEM_NAMES[item], main.inventory[item], main.item_capacity()]))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 5)
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(hb)
		var icon := Panel.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(18, 18)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.custom_minimum_size = Vector2(24, 24)
		icon.add_theme_stylebox_override("panel", _icon_box(item))
		hb.add_child(icon)
		var l := _label(24)
		hb.add_child(l)
		_item_flow.add_child(chip)
		_item_cells[item] = chip
		_item_labels[item] = l
		_late_blockers.append(chip)
	var menu_btn := _button("Menu", open_menu, 50)
	menu_btn.custom_minimum_size = Vector2(90, 50)
	menu_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	menu_btn.add_theme_font_size_override("font_size", 22)
	row.add_child(menu_btn)
	joystick_blocker_late(menu_btn)

	# 2) karta celu w dwóch linijkach: tytuł i surowce jako kafelki „5/12”
	var goal := PanelContainer.new()
	goal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal.add_theme_stylebox_override("panel", _box(Color(0.08, 0.10, 0.16, 0.74), 16, 8))
	col.add_child(goal)
	var gcol := VBoxContainer.new()
	gcol.add_theme_constant_override("separation", 6)
	goal.add_child(gcol)
	_goal_title = _label(24)
	_goal_title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	_goal_title.clip_text = true
	gcol.add_child(_goal_title)
	_goal_flow = HFlowContainer.new()
	_goal_flow.add_theme_constant_override("h_separation", 18)
	_goal_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gcol.add_child(_goal_flow)
	for i in 4:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon := Panel.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(24, 24)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(icon)
		var l := _label(23)
		hb.add_child(l)
		_goal_flow.add_child(hb)
		_goal_rows.append({"row": hb, "icon": icon, "label": l})
	_build_bag()


# Ekran końcowy po finale (wyspa 10): podziękowanie, statystyki i dalsza gra w trybie swobodnym.
func show_end_screen(st: Dictionary) -> void:
	var panel := _center_panel(660, 900)
	panel.add_theme_stylebox_override("panel", _box(Color(0.10, 0.08, 0.16, 0.96), 28, 28))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(col)
	var crown := _label(80, "♛")
	crown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crown.add_theme_color_override("font_color", Color(1.0, 0.84, 0.30))
	col.add_child(crown)
	var t := _label(52, "Koniec podróży!")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	col.add_child(t)
	var sub := _label(28, "Wszystkie 10 wysp zbudowane.\nWyspa Koronna jest twoja!")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	var secs := int(st.time)
	var lines := [
		"Czas gry: %d h %02d min" % [secs / 3600, (secs / 60) % 60],
		"Zebrane surowce: %d" % st.gathered,
		"Rejsy łodzią: %d" % st.voyages,
		"Osiągnięcia: %d / %d" % [st.achievements, st.achievements_total],
		"Poziom trudności: %d" % main.difficulty,
	]
	for l in lines:
		var lb := _label(28, l)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.add_theme_color_override("font_color", Color(0.85, 0.90, 1.0))
		col.add_child(lb)
	var thanks := _label(30, "Dziękuję za grę!\n— Trippeee")
	thanks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	thanks.add_theme_color_override("font_color", Color(1.0, 0.92, 0.6))
	col.add_child(thanks)
	var next_lvl: int = main.difficulty + 1
	var again := _button("Zagraj ponownie – poziom %d" % next_lvl, func(): main.new_game_plus())
	again.add_theme_stylebox_override("normal", _box(Color(0.95, 0.62, 0.15), 22, 12))
	again.add_theme_stylebox_override("hover", _box(Color(1.0, 0.70, 0.25), 22, 12))
	col.add_child(again)
	var info := _label(22, "Od wyspy 1: budowy drożej, surowce odrastają\nwolniej. Obecny postęp zostanie zastąpiony.")
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.modulate.a = 0.75
	col.add_child(info)
	col.add_child(_button("Wyjdź do menu", func(): main.exit_to_title()))
	_end_panel = panel
	panel.visible = true
	panel.scale = Vector2(0.8, 0.8)
	panel.pivot_offset = panel.size / 2.0
	create_tween().tween_property(panel, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	main.sfx.play("stage", 0.0, 0.9)
	_sync_modal()


var _end_panel: PanelContainer


# Plecak: pełna lista surowców ze wszystkich wysp.
var _bag_panel: PanelContainer
var _bag_button: Button
var _bag_grid: GridContainer
func _build_bag() -> void:
	_bag_panel = _center_panel(640, 820)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	_bag_panel.add_child(col)
	var title := _label(40, "Plecak")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_touch_scroll(scroll)
	_bag_grid = GridContainer.new()
	_bag_grid.columns = 2
	_bag_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bag_grid.add_theme_constant_override("h_separation", 24)
	_bag_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_bag_grid)
	col.add_child(_button("Zamknij", func():
		_bag_panel.visible = false
		_sync_modal()))


func open_bag() -> void:
	for c in _bag_grid.get_children():
		c.queue_free()
	var cap: int = main.item_capacity()
	for item in ITEMS:
		var n: int = main.inventory[item]
		if n == 0 and not main.cfg.items.has(item):
			continue
		var c := VBoxContainer.new()
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		var icon := Panel.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(30, 30)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.add_theme_stylebox_override("panel", _icon_box(item))
		line.add_child(icon)
		var l := _label(26, "%s %d/%d" % [main.ITEM_NAMES[item], n, cap])
		if n >= cap:
			l.add_theme_color_override("font_color", Color(1, 0.55, 0.5))
		line.add_child(l)
		c.add_child(line)
		var b := _bar(8)
		var ratio := float(n) / cap
		b.value = ratio
		b.add_theme_stylebox_override("fill", _bar_styles["ok" if ratio < 0.7 else ("warn" if ratio < 1.0 else "full")])
		c.add_child(b)
		_bag_grid.add_child(c)
	_bag_panel.visible = true
	_sync_modal()


var _late_blockers := []
func joystick_blocker_late(c: Control) -> void:
	_late_blockers.append(c)


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", _box(Color(0.05, 0.07, 0.12, 0.85), 20, 14))
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_panel.offset_left = -320
	_toast_panel.offset_right = 320
	_toast_panel.offset_top = -400
	_toast_panel.offset_bottom = -280
	_toast_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.modulate.a = 0.0
	ui.add_child(_toast_panel)
	_toast = _label(30)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast.add_theme_color_override("font_color", Color(1, 0.95, 0.65))
	_toast_panel.add_child(_toast)


# ---------- Osiągnięcia ----------

var _ach_panel: PanelContainer
var _ach_title: Label
var _ach_list: VBoxContainer
var _ach_popup: PanelContainer
var _ach_popup_name: Label
var _ach_tween: Tween


func _build_achievements() -> void:
	_ach_panel = _center_panel(640, 1000)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_ach_panel.add_child(col)
	_ach_title = _label(40)
	_ach_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_ach_title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_touch_scroll(scroll)
	_ach_list = VBoxContainer.new()
	_ach_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_list.add_theme_constant_override("separation", 10)
	scroll.add_child(_ach_list)
	col.add_child(_button("Wróć", func(): _show_only(_menu_panel)))

	# okienko po zdobyciu osiągnięcia (u góry ekranu)
	_ach_popup = PanelContainer.new()
	_ach_popup.add_theme_stylebox_override("panel", _box(Color(0.16, 0.12, 0.04, 0.92), 20, 14))
	_ach_popup.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_ach_popup.offset_left = -300
	_ach_popup.offset_right = 300
	_ach_popup.offset_top = 520
	_ach_popup.offset_bottom = 640
	_ach_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ach_popup.visible = false
	ui.add_child(_ach_popup)
	var pc := VBoxContainer.new()
	pc.add_theme_constant_override("separation", 2)
	_ach_popup.add_child(pc)
	var head := _label(24, "Osiągnięcie zdobyte!")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	pc.add_child(head)
	_ach_popup_name = _label(34)
	_ach_popup_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ach_popup_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(_ach_popup_name)


func show_achievement(title: String, desc: String) -> void:
	_ach_popup_name.text = title + "\n" + desc
	_ach_popup_name.add_theme_font_size_override("font_size", 28)
	_ach_popup.visible = true
	_ach_popup.offset_bottom = 660
	_ach_popup.pivot_offset = Vector2(300, 60)
	_ach_popup.scale = Vector2(0.6, 0.6)
	_ach_popup.modulate.a = 0.0
	if _ach_tween and _ach_tween.is_valid():
		_ach_tween.kill()
	_ach_tween = create_tween().set_parallel(true)
	_ach_tween.tween_property(_ach_popup, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_ach_tween.tween_property(_ach_popup, "modulate:a", 1.0, 0.2)
	_ach_tween.chain().tween_interval(2.8)
	_ach_tween.chain().tween_property(_ach_popup, "modulate:a", 0.0, 0.5)
	_ach_tween.chain().tween_callback(func(): _ach_popup.visible = false)


func open_achievements() -> void:
	for c in _ach_list.get_children():
		c.queue_free()
	var got := 0
	for a in main.ACHIEVEMENTS:
		var done: bool = main.achievements.has(a.id)
		if done:
			got += 1
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _box(Color(0.25, 0.20, 0.06, 0.9) if done else Color(0.14, 0.16, 0.22, 0.9), 14, 10))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		row.add_child(h)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(info)
		var n := _label(28, a.name)
		n.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35) if done else Color(0.85, 0.87, 0.92))
		info.add_child(n)
		var d := _label(22, a.desc)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.modulate.a = 0.85
		info.add_child(d)
		var have := mini(int(main.stats.get(a.stat, 0)), int(a.goal))
		var st := _label(24, "Zdobyte" if done else ("%d/%d" % [have, int(a.goal)] if int(a.goal) > 1 else "—"))
		st.add_theme_color_override("font_color", Color(0.5, 1.0, 0.55) if done else Color(0.75, 0.78, 0.85))
		st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(st)
		_ach_list.add_child(row)
	_ach_title.text = "Osiągnięcia %d/%d" % [got, main.ACHIEVEMENTS.size()]
	_show_only(_ach_panel)


# ---------- Wybór celu rejsu ----------

var _voyage_panel: PanelContainer
var _voyage_list: VBoxContainer


func _build_voyage() -> void:
	_voyage_panel = _center_panel(600, 960)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	_voyage_panel.add_child(col)
	var title := _label(40, "Dokąd płyniemy?")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	# lista wysp przewijana palcem; przycisk „Zostań na wyspie” zawsze widoczny pod nią
	_voyage_scroll = ScrollContainer.new()
	_voyage_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_voyage_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_voyage_scroll)
	_touch_scroll(_voyage_scroll)
	_voyage_list = VBoxContainer.new()
	_voyage_list.add_theme_constant_override("separation", 12)
	_voyage_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_voyage_scroll.add_child(_voyage_list)
	col.add_child(_button("Zostań na wyspie", func():
		_voyage_panel.visible = false
		_sync_modal()))


var _voyage_scroll: ScrollContainer
var _voyage_here: Control


func show_voyage(options: Array) -> void:
	_voyage_here = null
	for c in _voyage_list.get_children():
		c.queue_free()
	for o in options:
		var text := "Wyspa %d · %s" % [o.id, o.name]
		if o.hint != "":
			text += "\n(%s)" % o.hint
		var b := _button(text, func():
			_voyage_panel.visible = false
			_sync_modal()
			main.sail_to(o.id), 86)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE   # dotyk obsługuje przewijana lista
		b.disabled = not o.enabled
		if o.get("here", false):
			# wyspa, na której stoisz: zielona ramka i dopisek
			b.text = "Wyspa %d · %s\n(tu jesteś)" % [o.id, o.name]
			var here := _box(Color(0.16, 0.40, 0.24), 16, 10)
			here.border_color = Color(0.45, 0.90, 0.55)
			here.set_border_width_all(4)
			b.add_theme_stylebox_override("disabled", here)
			b.add_theme_color_override("font_disabled_color", Color(0.85, 1.0, 0.88))
		if o.enabled:
			b.add_theme_stylebox_override("normal", _box(Color(0.95, 0.62, 0.15), 16, 10))
			b.add_theme_stylebox_override("hover", _box(Color(1.0, 0.70, 0.25), 16, 10))
		_voyage_list.add_child(b)
		if o.get("here", false):
			_voyage_here = b
	_voyage_panel.visible = true
	_sync_modal()
	# przewiń tak, żeby było widać wyspę, na której stoisz
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_voyage_here):
		_voyage_scroll.ensure_control_visible(_voyage_here)


# ---------- Duży napis po ukończeniu budowli ----------

var _banner: VBoxContainer
var _banner_title: Label
var _banner_sub: Label
var _banner_tween: Tween


func _build_banner() -> void:
	_banner = VBoxContainer.new()
	_banner.set_anchors_preset(Control.PRESET_CENTER)
	_banner.offset_left = -340
	_banner.offset_right = 340
	_banner.offset_top = -250
	_banner.offset_bottom = -50
	_banner.alignment = BoxContainer.ALIGNMENT_CENTER
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	ui.add_child(_banner)
	_banner_title = _label(76)
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	_banner_title.add_theme_color_override("font_outline_color", Color(0.05, 0.12, 0.25))
	_banner_title.add_theme_constant_override("outline_size", 22)
	_banner_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	_banner_title.add_theme_constant_override("shadow_offset_y", 6)
	_banner.add_child(_banner_title)
	_banner_sub = _label(32)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_sub.add_theme_constant_override("outline_size", 10)
	_banner.add_child(_banner_sub)


func show_banner(title: String, sub := "") -> void:
	_banner_title.text = title
	# długi tytuł (np. „Kamienny dom ukończony!”): zmniejsz czcionkę, żeby zmieścił się w ekranie
	var max_w: float = get_viewport().get_visible_rect().size.x * 0.92 - 44.0
	var fsize := 76
	var font: Font = _banner_title.get_theme_font("font")
	while fsize > 34 and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > max_w:
		fsize -= 2
	_banner_title.add_theme_font_size_override("font_size", fsize)
	_banner_title.add_theme_constant_override("outline_size", int(22.0 * fsize / 76.0))
	_banner_sub.text = sub
	_banner.visible = true
	_banner.pivot_offset = Vector2(340, 100)
	_banner.scale = Vector2(0.4, 0.4)
	_banner.modulate.a = 0.0
	_toast_panel.modulate.a = 0.0
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.set_parallel(true)
	_banner_tween.tween_property(_banner, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.25)
	# czas na przeczytanie: co najmniej 5 s, dłużej przy długim podtytule
	_banner_tween.chain().tween_interval(maxf(5.0, 3.0 + 0.045 * (title.length() + sub.length())))
	_banner_tween.chain().tween_property(_banner, "modulate:a", 0.0, 0.6)
	_banner_tween.chain().tween_callback(func(): _banner.visible = false)


func show_toast(text: String) -> void:
	_toast.text = text
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_panel.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(4.0)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.5)


func _build_bottom() -> void:
	_upg_button = _button("Ulepszenia", toggle_upgrades, 86)
	_upg_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_upg_button.offset_left = 24
	_upg_button.offset_right = 284
	_upg_button.offset_top = -112
	_upg_button.offset_bottom = -26
	ui.add_child(_upg_button)
	# Plecak: pełna lista surowców ze wszystkich wysp (górny pasek pokazuje tylko tę wyspę)
	_bag_button = _button("Plecak", open_bag, 86)
	_bag_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_bag_button.offset_left = 300
	_bag_button.offset_right = 490
	_bag_button.offset_top = -112
	_bag_button.offset_bottom = -26
	ui.add_child(_bag_button)

	_sail_button = _button("Wypłyń!", func(): main.start_voyage(), 100)
	_sail_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_sail_button.offset_left = -150
	_sail_button.offset_right = 150
	_sail_button.offset_top = -250
	_sail_button.offset_bottom = -150
	_sail_button.add_theme_font_size_override("font_size", 38)
	_sail_button.add_theme_stylebox_override("normal", _box(Color(0.95, 0.62, 0.15), 20, 10))
	_sail_button.add_theme_stylebox_override("hover", _box(Color(1.0, 0.70, 0.25), 20, 10))
	_sail_button.visible = false
	ui.add_child(_sail_button)


# ---------- Animacja wczytywania: „Island Hut Hop! · by Trippeee” ----------

var _intro: ColorRect
var _intro_done: Callable
var _intro_finished := false


func play_intro(done: Callable) -> void:
	_intro_done = done
	_intro = ColorRect.new()
	_intro.color = Color(0.043, 0.122, 0.227)
	_intro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_intro.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(_intro)
	_intro.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			_finish_intro())   # dotknięcie pomija animację
	joystick.enabled = false

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(col)

	# trzy klocki (drewno, liście, kamień), które podskakują po kolei
	var blocks_row := HBoxContainer.new()
	blocks_row.alignment = BoxContainer.ALIGNMENT_CENTER
	blocks_row.add_theme_constant_override("separation", 22)
	blocks_row.custom_minimum_size = Vector2(0, 110)
	blocks_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(blocks_row)
	var blocks := []
	for c in [Color(0.59, 0.37, 0.20), Color(0.37, 0.69, 0.27), Color(0.63, 0.63, 0.65)]:
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(64, 110)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		blocks_row.add_child(holder)
		var b := Panel.new()
		var sb := _box(c, 10, 0)
		sb.border_color = Color(1, 1, 1, 0.55)
		sb.set_border_width_all(3)
		b.add_theme_stylebox_override("panel", sb)
		b.size = Vector2(64, 64)
		b.position = Vector2(0, 46)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(b)
		blocks.append(b)

	var logo := VBoxContainer.new()
	logo.add_theme_constant_override("separation", 0)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(logo)
	for line in ["Island Hut", "Hop!"]:
		var l := _label(104 if line == "Island Hut" else 124, line)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", Color(1.0, 0.86, 0.32) if line == "Island Hut" else Color(0.45, 0.92, 1.0))
		l.add_theme_color_override("font_outline_color", Color(0.04, 0.10, 0.20))
		l.add_theme_constant_override("outline_size", 24)
		logo.add_child(l)
	var by := _label(36, "by Trippeee")
	by.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	by.add_theme_color_override("font_color", Color(0.88, 0.91, 0.96))
	by.modulate.a = 0.0
	col.add_child(by)

	logo.modulate.a = 0.0
	var tw := create_tween()
	# klocki podskakują po kolei
	for i in blocks.size():
		var b: Panel = blocks[i]
		var hop := create_tween()
		hop.tween_interval(0.12 * i)
		hop.tween_property(b, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop.tween_property(b, "position:y", 46.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		hop.tween_interval(0.35)
		hop.tween_property(b, "position:y", 10.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop.tween_property(b, "position:y", 46.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	# logo wskakuje, potem podpis
	tw.tween_interval(0.35)
	tw.tween_callback(func():
		logo.pivot_offset = logo.size / 2.0
		logo.scale = Vector2(0.6, 0.6))
	tw.set_parallel(true)
	tw.tween_property(logo, "modulate:a", 1.0, 0.35)
	tw.tween_property(logo, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.set_parallel(false)
	tw.tween_property(by, "modulate:a", 1.0, 0.5)
	tw.tween_interval(1.3)
	tw.tween_callback(_finish_intro)


func _finish_intro() -> void:
	if _intro_finished:
		return
	_intro_finished = true
	var tw := create_tween()
	tw.tween_property(_intro, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		_intro.queue_free()
		_sync_modal())
	if _intro_done.is_valid():
		_intro_done.call()


# ---------- Ekran startowy ----------

var _title: Control
var _title_label: Label
var _title_head: Control
var _title_continue: Button
var _title_play: Button
var _title_hidden := []
var _return_to_title := false


func _gradient_band(top_side: bool, height: int, alpha: float) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.07, 0.16, alpha if top_side else 0.0))
	g.set_color(1, Color(0.02, 0.07, 0.16, 0.0 if top_side else alpha))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 4
	tex.height = 64
	var r := TextureRect.new()
	r.texture = tex
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_TOP_WIDE if top_side else Control.PRESET_BOTTOM_WIDE)
	if top_side:
		r.offset_bottom = height
	else:
		r.offset_top = -height
	return r


func _build_title() -> void:
	_title = Control.new()
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.visible = false
	ui.add_child(_title)
	_title.add_child(_gradient_band(true, 560, 0.9))
	_title.add_child(_gradient_band(false, 760, 0.92))

	var head := VBoxContainer.new()
	head.set_anchors_preset(Control.PRESET_TOP_WIDE)
	head.offset_top = 150
	head.offset_bottom = 420
	head.add_theme_constant_override("separation", 6)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.add_child(head)
	_title_head = head
	for line in ["Island Hut", "Hop!"]:
		var l := _label(112 if line == "Island Hut" else 128, line)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", Color(1.0, 0.86, 0.32) if line == "Island Hut" else Color(0.45, 0.92, 1.0))
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.12, 0.25))
		l.add_theme_constant_override("outline_size", 26)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
		l.add_theme_constant_override("shadow_offset_y", 8)
		head.add_child(l)
		if line == "Island Hut":
			_title_label = l
	# podtytuł na ciemnej „pigułce”, żeby był czytelny na tle wyspy
	var sub_box := CenterContainer.new()
	sub_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(sub_box)
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _box(Color(0.03, 0.07, 0.15, 0.72), 22, 8))
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_box.add_child(pill)
	var sub := _label(30, "Zbieraj · Buduj · Odkrywaj wyspy")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	sub.add_theme_constant_override("outline_size", 10)
	pill.add_child(sub)

	var foot := VBoxContainer.new()
	foot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	foot.offset_left = 110
	foot.offset_right = -110
	foot.offset_top = -470
	foot.offset_bottom = -60
	foot.add_theme_constant_override("separation", 18)
	_title.add_child(foot)
	_title_continue = _button("Kontynuuj", func(): main.begin_play(), 104)
	_title_continue.add_theme_font_size_override("font_size", 40)
	_title_continue.add_theme_stylebox_override("normal", _box(Color(0.25, 0.70, 0.35), 22, 12))
	_title_continue.add_theme_stylebox_override("hover", _box(Color(0.30, 0.78, 0.40), 22, 12))
	foot.add_child(_title_continue)
	_title_play = _button("Graj", _on_title_play, 104)
	_title_play.add_theme_font_size_override("font_size", 40)
	foot.add_child(_title_play)
	var settings := _button("Ustawienia", func():
		_return_to_title = true
		_show_only(_settings_panel), 80)
	foot.add_child(settings)
	var ver := _label(22, "wersja " + main.GAME_VERSION + ("  ·  poziom trudności %d" % main.difficulty if main.difficulty > 1 else ""))
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.modulate.a = 0.7
	foot.add_child(ver)


func _on_title_play() -> void:
	if _title_continue.visible:
		# jest zapis: "Nowa gra" pyta o potwierdzenie
		_return_to_title = true
		_show_only(_confirm_panel)
	else:
		main.begin_play()


func show_title(has_save: bool) -> void:
	_title_continue.visible = has_save
	_title_play.text = "Nowa gra" if has_save else "Graj"
	var play_color := Color(0.20, 0.47, 0.80) if has_save else Color(0.95, 0.62, 0.15)
	_title_play.add_theme_stylebox_override("normal", _box(play_color, 22, 12))
	_title_play.add_theme_stylebox_override("hover", _box(play_color.lightened(0.1), 22, 12))
	for c in ui.get_children():
		if c in [_title, _dim, _fade, joystick] or c in _modal_panels() or not (c is Control):
			continue
		if c.visible:
			_title_hidden.append(c)
			c.visible = false
	_title.visible = true
	_title.modulate.a = 0.0
	create_tween().tween_property(_title, "modulate:a", 1.0, 0.8)
	var bob := create_tween().set_loops()
	bob.tween_property(_title_head, "position:y", -12.0, 1.4).as_relative().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_title_head, "position:y", 12.0, 1.4).as_relative().set_trans(Tween.TRANS_SINE)
	_sync_modal()


func hide_title() -> void:
	for c in _title_hidden:
		c.visible = true
	_title_hidden = []
	var tw := create_tween()
	tw.tween_property(_title, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		_title.visible = false
		_sync_modal())


# Przyciemnienie tła pod otwartym oknem; blokuje dotyk elementów pod spodem.
var _dim: ColorRect


func _build_dim() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.02, 0.04, 0.08, 0.62)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.visible = false
	_dim.gui_input.connect(func(ev):
		# dotknięcie poza oknem zamyka ulepszenia i okno aktualizacji (menu zamyka się przyciskiem)
		if ev is InputEventMouseButton and ev.pressed:
			if _upg_panel.visible:
				toggle_upgrades()
			elif _update_panel and _update_panel.visible and _update_state != "downloading":
				_update_panel.visible = false
				_sync_modal())
	ui.add_child(_dim)


func _modal_panels() -> Array:
	return [_upg_panel, _menu_panel, _settings_panel, _confirm_panel, _update_panel, _voyage_panel, _ach_panel, _bag_panel, _end_panel]


func modal_open() -> bool:
	for p in _modal_panels():
		if p and p.visible:
			return true
	return false


func _sync_modal() -> void:
	var top: Control = null
	for p in _modal_panels():
		if p and p.visible:
			top = p
	_dim.visible = top != null
	if top:
		var ti := top.get_index()
		ui.move_child(_dim, ti - 1 if _dim.get_index() < ti else ti)
		_toast_panel.modulate.a = 0.0
	joystick.enabled = top == null and not _fade.visible and not (_title and _title.visible)
	for c in _late_blockers + [_update_panel]:
		if c and not joystick.blockers.has(c):
			joystick.blockers.append(c)


func set_sail_visible(v: bool) -> void:
	_sail_button.visible = v


# ---------- Ulepszenia ----------

func _build_upgrades() -> void:
	_upg_panel = _center_panel(660, 880)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_upg_panel.add_child(col)
	var title := _label(38, "Ulepszenia postaci")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	# lista ulepszeń przewijana (na niskich ekranach nie mieści się w całości)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_touch_scroll(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for u in main.UPGRADES:
		list.add_child(HSeparator.new())
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		list.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var name_l := _label(28)
		var effect_l := _label(22)
		var cost_l := _label(22)
		effect_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cost_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(name_l)
		info.add_child(effect_l)
		info.add_child(cost_l)
		var btn := _button("Ulepsz", main.buy_upgrade.bind(u.id), 80)
		btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.custom_minimum_size = Vector2(150, 80)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(btn)
		_upg_rows[u.id] = {"name": name_l, "effect": effect_l, "cost": cost_l, "button": btn, "row": row}
	col.add_child(_button("Zamknij", toggle_upgrades))


func toggle_upgrades() -> void:
	_upg_panel.visible = not _upg_panel.visible
	_update_input_lock()
	refresh()


# ---------- Menu, ustawienia, potwierdzenie ----------

func _build_menu() -> void:
	_menu_panel = _center_panel(560, 860)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	_menu_panel.add_child(col)
	var title := _label(42, "Menu")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	col.add_child(_button("Wróć do gry", close_menu))
	col.add_child(_button("Osiągnięcia", func(): open_achievements()))
	col.add_child(_button("Ustawienia", func(): _show_only(_settings_panel)))
	col.add_child(_button("Zapisz grę", func():
		main.save_game()
		show_toast("Gra zapisana")))
	var new_game := _button("Nowa gra", func(): _show_only(_confirm_panel))
	new_game.add_theme_stylebox_override("normal", _box(Color(0.70, 0.30, 0.25), 16, 10))
	new_game.add_theme_stylebox_override("hover", _box(Color(0.80, 0.36, 0.30), 16, 10))
	col.add_child(new_game)
	col.add_child(_button("Wyjdź z gry", func(): main.quit_game()))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	var ver := _label(22, "Island Hut Hop · wersja " + main.GAME_VERSION)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.modulate.a = 0.7
	col.add_child(ver)


func _build_settings() -> void:
	_settings_panel = _center_panel(600, 900)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_settings_panel.add_child(col)
	var title := _label(42, "Ustawienia")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	col.add_child(_label(28, "Głośność dźwięków"))
	_sound_slider = _slider(main.settings.sound)
	_sound_slider.value_changed.connect(func(v):
		main.settings.sound = v
		main.apply_settings()
		main.sfx.play("pickup", 0.0))
	col.add_child(_sound_slider)

	col.add_child(_label(28, "Głośność muzyki"))
	_music_slider = _slider(main.settings.music)
	_music_slider.value_changed.connect(func(v):
		main.settings.music = v
		main.apply_settings())
	col.add_child(_music_slider)

	col.add_child(_label(28, "Klatki na sekundę"))
	var fps_row := HBoxContainer.new()
	fps_row.add_theme_constant_override("separation", 16)
	col.add_child(fps_row)
	for fps in [30, 60]:
		var b := _button("%d FPS" % fps, func():
			main.settings.fps = fps
			main.apply_settings()
			_refresh_fps_buttons())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fps_row.add_child(b)
		_fps_buttons[fps] = b
	var hint := _label(20, "30 FPS oszczędza baterię, 60 FPS jest płynniejsze.")
	hint.modulate.a = 0.75
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(hint)

	col.add_child(_label(28, "Grafika"))
	var gfx_row := HBoxContainer.new()
	gfx_row.add_theme_constant_override("separation", 16)
	col.add_child(gfx_row)
	for q in ["high", "low"]:
		var gb := _button("Ładna" if q == "high" else "Szybka", func():
			main.settings.gfx = q
			main.apply_settings()
			_refresh_gfx_buttons())
		gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gfx_row.add_child(gb)
		_gfx_buttons[q] = gb
	var ghint := _label(20, "„Szybka” wyłącza blask, rozmycie miniatury, wiatr, cienie chmur i świetliki – dla słabszych telefonów.")
	ghint.modulate.a = 0.75
	ghint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(ghint)
	_refresh_gfx_buttons()

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	col.add_child(_button("Wróć", func():
		main.save_settings()
		_show_only(null if _return_to_title else _menu_panel)))
	_refresh_fps_buttons()


func _slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(0, 56)
	return s


var _gfx_buttons := {}
func _refresh_gfx_buttons() -> void:
	for q in _gfx_buttons:
		var on: bool = str(main.settings.get("gfx", "high")) == q
		_gfx_buttons[q].add_theme_stylebox_override("normal", _box(Color(0.25, 0.70, 0.35) if on else Color(0.20, 0.47, 0.80), 16, 10))
		_gfx_buttons[q].text = ("✓ " if on else "") + ("Ładna" if q == "high" else "Szybka")


func _refresh_fps_buttons() -> void:
	for fps in _fps_buttons:
		var on: bool = int(main.settings.fps) == fps
		_fps_buttons[fps].add_theme_stylebox_override("normal", _box(Color(0.25, 0.70, 0.35) if on else Color(0.20, 0.47, 0.80), 16, 10))
		_fps_buttons[fps].text = ("✓ " if on else "") + "%d FPS" % fps


func _build_confirm() -> void:
	_confirm_panel = _center_panel(600, 460)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_confirm_panel.add_child(col)
	var title := _label(36, "Nowa gra")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var text := _label(26, "Na pewno chcesz zacząć od nowa? Cały postęp zniknie. Ustawienia zostaną.")
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(text)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	var yes := _button("Tak, zacznij od nowa", func(): main.new_game())
	yes.add_theme_stylebox_override("normal", _box(Color(0.70, 0.30, 0.25), 16, 10))
	col.add_child(yes)
	col.add_child(_button("Anuluj", func(): _show_only(null if _return_to_title else _menu_panel)))


func open_menu() -> void:
	_return_to_title = false
	if _upg_panel.visible:
		_upg_panel.visible = false
	_show_only(_menu_panel)


func close_menu() -> void:
	_show_only(null)


func _show_only(panel: Control) -> void:
	for p in [_menu_panel, _settings_panel, _confirm_panel, _ach_panel]:
		p.visible = p == panel
	if panel == _settings_panel:
		_sound_slider.set_value_no_signal(main.settings.sound)
		_music_slider.set_value_no_signal(main.settings.music)
		_refresh_fps_buttons()
	get_tree().paused = panel != null
	if panel != null:
		_toast_panel.modulate.a = 0.0
	_update_input_lock()


func menu_open() -> bool:
	return _menu_panel.visible or _settings_panel.visible or _confirm_panel.visible or _ach_panel.visible


func _update_input_lock() -> void:
	_sync_modal()


# ---------- Nowa wersja ----------

var _update_button: Button
var _update_panel: PanelContainer
var _update_title: Label
var _update_text: Label
var _update_bar: ProgressBar
var _update_go: Button
var _update_later: Button
var _update_state := "idle"   # idle, downloading, ready, failed


func _process(_delta: float) -> void:
	_update_scrolls(_delta)
	if _update_state == "downloading":
		var p: float = main.update_progress()
		if p >= 0.0:
			_update_bar.value = p
			var mb := _update_size / 1048576.0
			_update_text.text = "Pobieranie… %d%%\n%s / %s" % [int(p * 100), _mb(mb * p), _mb(mb)] if _update_size > 0 \
				else "Pobieranie… %d%%" % int(p * 100)


func _build_update_button() -> void:
	_update_button = _button("Nowa wersja", func(): _open_update_panel(), 70)
	_update_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_update_button.offset_left = -430
	_update_button.offset_right = -24
	_update_button.offset_top = -100
	_update_button.offset_bottom = -30
	_update_button.add_theme_font_size_override("font_size", 24)
	_update_button.add_theme_stylebox_override("normal", _box(Color(0.25, 0.70, 0.35), 16, 10))
	_update_button.visible = false
	ui.add_child(_update_button)

	_update_panel = _center_panel(620, 560)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	_update_panel.add_child(col)
	_update_title = _label(38)
	_update_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_update_title)
	_update_text = _label(26)
	_update_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_update_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_update_text)
	_update_bar = _bar(22)
	_update_bar.visible = false
	col.add_child(_update_bar)
	_update_bar.add_theme_stylebox_override("fill", _bar_styles["ok"])
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	_update_go = _button("Aktualizuj", _on_update_go)
	_update_go.add_theme_stylebox_override("normal", _box(Color(0.25, 0.70, 0.35), 16, 10))
	col.add_child(_update_go)
	_update_later = _button("Później", func():
		_update_panel.visible = false
		_update_input())
	col.add_child(_update_later)


var _update_size := 0


# Rozmiar w MB z przecinkiem, np. „45,1 MB”.
func _mb(v: float) -> String:
	return ("%.1f MB" % v).replace(".", ",")


func show_update(version: String, size_bytes := 0) -> void:
	_update_size = size_bytes
	_update_title.text = "Nowa wersja %s" % version
	_update_button.text = "Aktualizuj do %s" % version
	if size_bytes > 0:
		_update_button.text += " (%s)" % _mb(size_bytes / 1048576.0)
	_update_button.visible = true
	_set_update_state("idle")
	show_toast("Dostępna nowa wersja %s!" % version)


func _open_update_panel() -> void:
	_update_panel.visible = true
	_toast_panel.modulate.a = 0.0
	_update_input()


func _update_input() -> void:
	_sync_modal()


func _on_update_go() -> void:
	match _update_state:
		"idle", "failed":
			_set_update_state("downloading")
			main.start_update()
		"ready":
			main.install_update()


func _set_update_state(state: String) -> void:
	_update_state = state
	_update_bar.visible = state == "downloading" or state == "ready"
	_update_go.disabled = state == "downloading"
	match state:
		"idle":
			_update_text.text = ("Rozmiar pobierania: %s\n\n" % _mb(_update_size / 1048576.0) if _update_size > 0 else "") + \
				"Gra pobierze nową wersję i otworzy instalator. Dotknij „Zaktualizuj”, gdy Android zapyta. Postęp gry zostanie zachowany."
			_update_go.text = "Aktualizuj"
			_update_bar.value = 0.0
		"downloading":
			_update_text.text = "Pobieranie…"
			_update_go.text = "Pobieranie…"
		"ready":
			_update_bar.value = 1.0
			_update_text.text = "Pobrano. Jeśli Android poprosił o zgodę na instalowanie z tej gry, włącz ją, wróć tutaj i dotknij „Zainstaluj”."
			_update_go.text = "Zainstaluj"


func update_downloaded() -> void:
	_set_update_state("ready")


func update_failed(msg: String) -> void:
	_set_update_state("idle")
	_update_state = "failed"
	_update_text.text = msg + " Spróbuj ponownie albo pobierz plik ze strony wydania."
	_update_go.text = "Spróbuj ponownie"
	if _update_later.text == "Później":
		var web := _button("Pobierz przez przeglądarkę", func(): main.open_update_page())
		_update_later.get_parent().add_child(web)
		_update_later.get_parent().move_child(web, _update_later.get_index())


# ---------- Podróż ----------

func _build_fade() -> void:
	_fade = ColorRect.new()
	_fade.color = Color(0.03, 0.12, 0.25)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.modulate.a = 0.0
	_fade.visible = false
	ui.add_child(_fade)
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 24)
	_fade.add_child(col)
	_travel_title = _label(46)
	_travel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_travel_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	col.add_child(_travel_title)
	_travel_text = _label(28)
	_travel_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_travel_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_travel_text.custom_minimum_size = Vector2(600, 0)
	_travel_text.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(_travel_text)


func fade_to(alpha: float, duration: float, title := "", text := "") -> Tween:
	_travel_title.text = title
	_travel_text.text = text
	_fade.visible = true
	_update_input_lock()
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", alpha, duration)
	if alpha <= 0.0:
		tw.tween_callback(func():
			_fade.visible = false
			_update_input_lock())
	return tw


# ---------- Odświeżanie ----------

func refresh() -> void:
	var cap: int = main.item_capacity()
	# kafelki: tylko surowce tej wyspy; kolor liczby mówi o zapełnieniu
	var needed := {}
	for row in main.goal_info().rows:
		needed[row[0]] = true
	for item in ITEMS:
		var n: int = main.inventory[item]
		_item_cells[item].visible = main.cfg.items.has(item) or needed.has(item)
		_item_labels[item].text = str(n)
		var ratio := float(n) / cap
		var col := Color.WHITE if ratio < 0.7 else (Color(1.0, 0.85, 0.35) if ratio < 1.0 else Color(1.0, 0.45, 0.40))
		_item_labels[item].add_theme_color_override("font_color", col)
		var sb := _box(Color(0.16, 0.19, 0.26, 0.95), 12, 6)
		if ratio >= 1.0:
			sb.border_color = Color(1.0, 0.40, 0.35)
			sb.set_border_width_all(3)
		for st in ["normal", "hover", "pressed"]:
			_item_cells[item].add_theme_stylebox_override(st, sb)

	# karta celu: tytuł i kafelki „5/12” (✓ gdy gotowe)
	var goal: Dictionary = main.goal_info()
	_goal_title.text = goal.title
	var rows: Array = goal.rows
	for i in _goal_rows.size():
		var r: Dictionary = _goal_rows[i]
		r.row.visible = i < rows.size()
		if i < rows.size():
			var item: String = rows[i][0]
			var have: int = rows[i][1]
			var need: int = rows[i][2]
			var done := have >= need
			r.label.text = "%s %d/%d%s" % [main.ITEM_NAMES[item], have, need, " ✓" if done else ""]
			r.label.add_theme_color_override("font_color", Color(0.55, 0.95, 0.60) if done else Color.WHITE)
			r.icon.add_theme_stylebox_override("panel", _icon_box(item))
	_goal_flow.visible = not rows.is_empty()
	# podpowiedź: dymek na dole, tylko gdy się zmienia
	if goal.note != _last_note:
		_last_note = goal.note
		if goal.note != "" and not modal_open() and main.is_node_ready() and not main.in_title:
			show_toast(goal.note)

	var can_buy := _refresh_upgrades()
	_upg_button.text = "Ulepszenia (!)" if can_buy else "Ulepszenia"
	_upg_button.add_theme_color_override("font_color", Color(1, 0.92, 0.35) if can_buy else Color.WHITE)


func _refresh_upgrades() -> bool:
	var any_affordable := false
	for u in main.UPGRADES:
		var r: Dictionary = _upg_rows[u.id]
		var locked: bool = u.has("requires_island") and not main.visited.has(int(u.requires_island))
		r.row.visible = not locked
		var sep = r.row.get_parent().get_child(r.row.get_index() - 1)
		if sep is HSeparator:
			sep.visible = not locked
		if locked:
			continue
		var lvl: int = main.levels[u.id]
		var max_lvl: int = u.values.size() - 1
		r.name.text = "%s · poziom %d/%d" % [u.name, lvl, max_lvl]
		if lvl >= max_lvl:
			r.effect.text = "%s: %s (maks.)" % [u.stat, main.fmt_value(u, u.values[lvl])]
			r.cost.text = ""
			r.button.disabled = true
			r.button.text = "Maks."
			continue
		if lvl >= main.level_cap(u.id):
			# kolejne poziomy wymagają dalszej wyspy
			r.effect.text = "%s: %s" % [u.stat, main.fmt_value(u, u.values[lvl])]
			r.cost.text = "Kolejne poziomy po dotarciu na wyspę %d." % main.next_unlock_island(u.id)
			r.cost.add_theme_color_override("font_color", Color(0.75, 0.78, 0.85))
			r.button.disabled = true
			r.button.text = "Wyspa %d" % main.next_unlock_island(u.id)
			continue
		var cost: Dictionary = u.costs[lvl]
		var ok: bool = main.can_afford(cost)
		any_affordable = any_affordable or ok
		r.effect.text = "%s: %s\u00a0→\u00a0%s" % [u.stat, main.fmt_value(u, u.values[lvl], false), main.fmt_value(u, u.values[lvl + 1])]
		r.cost.text = "Koszt: " + main.cost_text(cost)
		r.cost.add_theme_color_override("font_color", Color(0.6, 1, 0.6) if ok else Color(1, 0.6, 0.55))
		r.button.disabled = not ok
		r.button.text = "Zatrudnij" if u.id == "pomocnik" and lvl == 0 else "Ulepsz"
	return any_affordable


# Rysowana ikonka surowca jako tło panelu (pikselowa, bez rozmycia).
var _icon_boxes := {}
func _icon_box(item: String) -> StyleBoxTexture:
	if not _icon_boxes.has(item):
		var sb := StyleBoxTexture.new()
		sb.texture = Icons.icon(item)
		_icon_boxes[item] = sb
	return _icon_boxes[item]
