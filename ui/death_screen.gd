extends CanvasLayer

const TalentMapCanvas := preload("res://ui/talent_map_canvas.gd")

var _screen_root: Control
var _map_canvas: Control
var _balance_label: Label
var _selected_name: Label
var _selected_state: Label
var _description_label: Label
var _current_effect_label: Label
var _next_effect_label: Label
var _level_label: Label
var _cost_label: Label
var _requirements_label: Label
var _purchase_button: Button
var _restart_button: Button
var _main_menu_button: Button
var _ascend_button: Button

func _ready() -> void:
	hide()
	EventBus.player_died.connect(_on_player_died)
	_build_screen()
	get_viewport().size_changed.connect(_layout_screen)

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_layout_screen):
		get_viewport().size_changed.disconnect(_layout_screen)
	if EventBus.player_died.is_connected(_on_player_died):
		EventBus.player_died.disconnect(_on_player_died)

func _build_screen() -> void:
	_screen_root = Control.new()
	_screen_root.name = "ProgressionScreen"
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen_root.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_screen_root)
	var background := ColorRect.new()
	background.color = Color("#07111b")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_root.add_child(background)

	var title := Label.new()
	title.name = "TreeTitle"
	title.text = "MUTATION MAP"
	title.add_theme_font_size_override("font_size", 10)
	title.position = Vector2(5, 2)
	title.size = Vector2(150, 12)
	_screen_root.add_child(title)
	_balance_label = Label.new()
	_balance_label.name = "CurrencyBalance"
	_balance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_balance_label.add_theme_font_size_override("font_size", 6)
	_screen_root.add_child(_balance_label)

	_map_canvas = TalentMapCanvas.new()
	_map_canvas.name = "TalentMapCanvas"
	_map_canvas.node_selected.connect(_on_node_selected)
	_screen_root.add_child(_map_canvas)
	var map_buttons := HBoxContainer.new()
	map_buttons.name = "MapViewButtons"
	map_buttons.add_theme_constant_override("separation", 2)
	map_buttons.position = Vector2(6, 32)
	map_buttons.size = Vector2(92, 12)
	_screen_root.add_child(map_buttons)
	var center_button := _make_button("CENTER", Vector2(35, 11))
	center_button.pressed.connect(_map_canvas.center_start)
	map_buttons.add_child(center_button)
	var overview_button := _make_button("OVERVIEW", Vector2(43, 11))
	overview_button.pressed.connect(_map_canvas.fit_visible_map)
	map_buttons.add_child(overview_button)

	_build_info_panel()
	var footer := HBoxContainer.new()
	footer.name = "ProgressionActions"
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 4)
	_screen_root.add_child(footer)
	_ascend_button = _make_button("ASCEND", Vector2(48, 14))
	_ascend_button.name = "AscendButton"
	_ascend_button.pressed.connect(_on_ascend_pressed)
	footer.add_child(_ascend_button)
	_restart_button = _make_button("PLAY AGAIN", Vector2(55, 14))
	_restart_button.name = "RestartButton"
	_restart_button.pressed.connect(_on_restart_pressed)
	footer.add_child(_restart_button)
	_main_menu_button = _make_button("EXIT", Vector2(42, 14))
	_main_menu_button.name = "MainMenuButton"
	_main_menu_button.pressed.connect(_on_main_menu_pressed)
	footer.add_child(_main_menu_button)
	_layout_screen()

func _build_info_panel() -> void:
	var panel := PanelContainer.new()
	panel.name = "TalentInfoPanel"
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#101f2a")
	panel_style.border_color = Color("#476274")
	panel_style.set_border_width_all(1)
	panel_style.set_content_margin_all(4)
	panel.add_theme_stylebox_override("panel", panel_style)
	_screen_root.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 2)
	panel.add_child(content)
	_selected_name = _make_info_label(7)
	content.add_child(_selected_name)
	_selected_state = _make_info_label(5)
	content.add_child(_selected_state)
	_description_label = _make_info_label(5)
	_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_description_label)
	_current_effect_label = _make_info_label(5)
	_current_effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_current_effect_label)
	_next_effect_label = _make_info_label(5)
	_next_effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_next_effect_label)
	_level_label = _make_info_label(5)
	content.add_child(_level_label)
	_cost_label = _make_info_label(5)
	content.add_child(_cost_label)
	_requirements_label = _make_info_label(5)
	_requirements_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_requirements_label)
	_purchase_button = _make_button("BUY", Vector2(74, 15))
	_purchase_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_purchase_button.pressed.connect(_on_purchase_pressed)
	content.add_child(_purchase_button)
	panel.set_meta("panel_content", content)

func _make_info_label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _make_button(text: String, minimum_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = minimum_size
	button.add_theme_font_size_override("font_size", 5)
	button.focus_mode = Control.FOCUS_NONE
	return button

func _layout_screen() -> void:
	if not is_instance_valid(_screen_root):
		return
	var viewport := get_viewport().get_visible_rect().size
	var width := maxf(320.0, viewport.x)
	var height := maxf(180.0, viewport.y)
	_balance_label.position = Vector2(width - 135.0, 3.0)
	_balance_label.size = Vector2(130.0, 11.0)
	_map_canvas.position = Vector2(4.0, 29.0)
	_map_canvas.size = Vector2(maxf(150.0, width - 111.0), maxf(100.0, height - 51.0))
	var panel := _screen_root.get_node("TalentInfoPanel") as PanelContainer
	panel.position = Vector2(width - 103.0, 29.0)
	panel.size = Vector2(99.0, maxf(100.0, height - 51.0))
	var footer := _screen_root.get_node("ProgressionActions") as HBoxContainer
	footer.position = Vector2(0, height - 17.0)
	footer.size = Vector2(width, 15.0)

func _on_player_died(_payload: Dictionary) -> void:
	Global.is_dead = true
	Global.record_floor_reached(Global.floor_number)
	_map_canvas.center_start()
	_refresh_tree()
	show()
	get_tree().paused = true

func _refresh_tree() -> void:
	_balance_label.text = "COINS %d   ESSENCE %d" % [Global.drops, Global.boss_essences]
	if Global.ascension_points > 0:
		_ascend_button.text = "POINT +DMG"
		_ascend_button.disabled = false
		_ascend_button.tooltip_text = "Spend 1 of %d Ascension Points for +10%% permanent damage." % Global.ascension_points
	else:
		_ascend_button.text = "ASCEND"
		_ascend_button.disabled = not Global.can_ascend()
		_ascend_button.tooltip_text = "Reach floor 4 and defeat a boss in this run to ascend." if not Global.can_ascend() else "Reset talents and gain ascension points."
	_update_selected_info()
	_map_canvas.queue_redraw()

func _on_node_selected(talent_id: String) -> void:
	_map_canvas.selected_id = talent_id
	_update_selected_info()
	_map_canvas.queue_redraw()

func _update_selected_info() -> void:
	var talent_id := str(_map_canvas.selected_id)
	var definition := Global.get_talent_definition(talent_id)
	if definition.is_empty():
		return
	var level := Global.get_talent_level(talent_id)
	var maximum := int(definition["max_level"])
	var requirements: Array[String] = Global.get_talent_requirements(talent_id)
	var missing: Array[String] = []
	for required_id: String in requirements:
		if Global.get_talent_level(required_id) <= 0:
			missing.append(str(Global.get_talent_definition(required_id).get("name", required_id)))
	_selected_name.text = str(definition["name"])
	_selected_state.text = "COMPLETED" if level >= maximum else ("AVAILABLE" if Global.can_purchase_talent(talent_id) else ("NEEDS REQUIREMENTS" if not missing.is_empty() else "LOCKED · NEED CURRENCY"))
	_description_label.text = str(definition["description"])
	_current_effect_label.text = "NOW: %s" % _format_effect(definition, level)
	_next_effect_label.text = "NEXT: MAXED" if level >= maximum else "NEXT: %s" % _format_effect(definition, level + 1)
	_level_label.text = "LEVEL %d / %d" % [level, maximum] if maximum > 1 else ("ONE-TIME UPGRADE" if level == 0 else "ONE-TIME · ACQUIRED")
	var essence_cost := bool(definition.get("essence", false))
	var cost := Global.get_talent_cost(talent_id)
	_cost_label.text = "COST: %d %s" % [cost, "essence" if essence_cost else "coins"] if level < maximum else "COST: —"
	_requirements_label.text = "REQUIRES: " + ", ".join(missing) if not missing.is_empty() else "REQUIREMENTS MET"
	_purchase_button.text = "COMPLETE" if level >= maximum else ("UPGRADE" if level > 0 else "BUY")
	_purchase_button.disabled = level >= maximum or not Global.can_purchase_talent(talent_id)

func _format_effect(definition: Dictionary, level: int) -> String:
	if level <= 0:
		return "none"
	var compound_stats: Dictionary = definition.get("stats", {})
	if not compound_stats.is_empty():
		var effects: PackedStringArray = []
		for compound_stat: String in compound_stats:
			effects.append(_format_stat_effect(compound_stat, float(compound_stats[compound_stat]) * float(level)))
		return ", ".join(effects)
	return _format_stat_effect(str(definition.get("stat", "")), float(definition.get("amount", 0.0)) * float(level))

func _format_stat_effect(stat: String, amount: float) -> String:
	match stat:
		"damage": return "+%s damage" % _number_text(amount)
		"max_health": return "+%s max health" % _number_text(amount)
		"move_speed_multiplier": return "+%d%% move speed" % roundi(amount * 100.0)
		"fire_rate_multiplier": return "+%d%% firing rate" % roundi(amount * 100.0)
		"extra_projectile": return "+%d projectile" % roundi(amount)
		"coin_bonus": return "+%d coin per enemy drop" % roundi(amount)
		"bullet_speed": return "+%d projectile speed" % roundi(amount)
		"range": return "+%d attack range" % roundi(amount)
		"luck": return "+%d luck" % roundi(amount)
		"shop_discount": return "-%d%% shop prices" % roundi(amount * 100.0)
		"attack_infection_chance": return "+%d%% infection chance" % roundi(amount * 100.0)
		"attack_bounce": return "+%d wall bounce" % roundi(amount)
		"attack_pierce": return "+%d pierced enemy" % roundi(amount)
		"attack_homing_strength": return "projectiles home toward enemies"
		"attack_fracture": return "+%d impact shards" % roundi(amount)
		"attack_crit_chance": return "+%d%% critical chance" % roundi(amount * 100.0)
		"attack_explosion_radius": return "small damaging blast"
		"attack_proptosis": return "large, strong tears that fade with distance"
		"attack_double_shot": return "a partner projectile on every shot path"
	return stat

func _number_text(value: float) -> String:
	return str(roundi(value)) if is_equal_approx(value, roundf(value)) else "%.1f" % value

func _on_purchase_pressed() -> void:
	if Global.purchase_talent(str(_map_canvas.selected_id)):
		_refresh_tree()

func _on_ascend_pressed() -> void:
	if Global.ascension_points > 0 and Global.purchase_ascension_damage():
		_refresh_tree()
	elif Global.ascend():
		_refresh_tree()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	Global.reset_run_state()
	get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	Global.reset_run_state()
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")
