extends Control

signal node_selected(talent_id: String)

const LAYOUT := preload("res://system/talent_map_layout.gd")
const NODE_RECT := Vector2(42.0, 27.0)
const MIN_ZOOM := 0.075
const MAX_ZOOM := 1.15

var zoom := 0.36
var pan := Vector2.ZERO
var selected_id := "power"
var _dragging := false
var _drag_moved := false
var _last_mouse := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	center_start()

func center_start() -> void:
	zoom = 0.36
	pan = Vector2.ZERO
	queue_redraw()

func fit_visible_map() -> void:
	var visible_positions: Array[Vector2] = []
	for definition: Dictionary in Global.get_talent_definitions():
		if Global.is_talent_revealed(str(definition["id"])):
			visible_positions.append(LAYOUT.position_for(str(definition["id"])))
	if visible_positions.is_empty():
		center_start()
		return
	var bounds := Rect2(visible_positions[0], Vector2.ZERO)
	for point: Vector2 in visible_positions:
		bounds = bounds.expand(point)
	var usable := size - Vector2(20.0, 20.0)
	var content_size := bounds.size + NODE_RECT
	zoom = clampf(minf(usable.x / maxf(1.0, content_size.x), usable.y / maxf(1.0, content_size.y)), MIN_ZOOM, MAX_ZOOM)
	pan = -bounds.get_center() * zoom
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#07111b"), true)
	var definitions: Array[Dictionary] = Global.get_talent_definitions()
	var visible: Dictionary = {}
	var by_id: Dictionary = {}
	for definition: Dictionary in definitions:
		var talent_id := str(definition["id"])
		by_id[talent_id] = definition
		visible[talent_id] = Global.is_talent_revealed(talent_id)

	for definition: Dictionary in definitions:
		var talent_id := str(definition["id"])
		if not bool(visible[talent_id]):
			continue
		for required_id: String in LAYOUT.requirements_for(talent_id, definition):
			if not bool(visible.get(required_id, false)):
				continue
			var from := _screen_position(LAYOUT.position_for(required_id))
			var to := _screen_position(LAYOUT.position_for(talent_id))
			var purchased := Global.get_talent_level(required_id) > 0 and Global.get_talent_level(talent_id) > 0
			var pending_hybrid := LAYOUT.requirements_for(talent_id, definition).size() > 1 and not Global.can_purchase_talent(talent_id)
			var line_color := Color("#65d8aa") if purchased else (Color("#a27be8") if pending_hybrid else Color("#476274"))
			draw_line(from, to, line_color, 2.0 if purchased else 1.0, true)

	for definition: Dictionary in definitions:
		var talent_id := str(definition["id"])
		if not bool(visible[talent_id]):
			continue
		_draw_node(definition, talent_id)

func _draw_node(definition: Dictionary, talent_id: String) -> void:
	var node_scale := clampf(zoom / 0.36, 0.2, 1.0)
	var node_size := NODE_RECT * node_scale
	var rect := Rect2(_screen_position(LAYOUT.position_for(talent_id)) - node_size * 0.5, node_size)
	var level := Global.get_talent_level(talent_id)
	var maximum := int(definition["max_level"])
	var complete := level >= maximum
	var available := Global.can_purchase_talent(talent_id)
	var fill := Color("#16513f") if complete else (Color("#143847") if available else Color("#172532"))
	var border := Color("#75d9a0") if complete else (Color("#70d6da") if available else Color("#71818c"))
	if LAYOUT.requirements_for(talent_id, definition).size() > 1:
		border = Color("#b39aff") if available else Color("#786899")
	draw_rect(rect, fill, true)
	draw_rect(rect, border, false, 1.5)
	if talent_id == "power":
		draw_rect(rect.grow(2.0), Color("#e8c66a"), false, 1.0)
	var font := get_theme_default_font()
	var short_text := str(definition.get("short", "?"))
	var font_size := clampi(roundi(6.0 * node_scale), 4, 6)
	var text_size := font.get_string_size(short_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, Vector2(rect.get_center().x - text_size.x * 0.5, rect.position.y + 9.0 * node_scale), short_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
	var caption := str(definition.get("caption", definition.get("name", "")))
	if caption.length() > 10:
		caption = caption.substr(0, 9) + "…"
	draw_string(font, Vector2(rect.position.x + 2.0 * node_scale, rect.position.y + 19.0 * node_scale), caption, HORIZONTAL_ALIGNMENT_LEFT, node_size.x - 4.0 * node_scale, maxi(4, font_size - 1), Color("#c4d2db"))
	if maximum > 1:
		var level_text := "%d/%d" % [level, maximum]
		draw_string(font, Vector2(rect.position.x + 2.0 * node_scale, rect.position.y + 26.0 * node_scale), level_text, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(4, font_size - 1), Color("#f1d98c"))
	var state_mark := "✓" if complete else ("+" if available else "·")
	draw_string(font, Vector2(rect.end.x - 6.0 * node_scale, rect.position.y + 6.0 * node_scale), state_mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 5, border)
	if talent_id == selected_id:
		draw_rect(rect.grow(3.0), Color("#f5e3a8"), false, 1.0)

func _screen_position(world_position: Vector2) -> Vector2:
	return size * 0.5 + pan + world_position * zoom

func _node_at(point: Vector2) -> String:
	var definitions: Array[Dictionary] = Global.get_talent_definitions()
	var node_size := NODE_RECT * clampf(zoom / 0.36, 0.2, 1.0)
	for index in range(definitions.size() - 1, -1, -1):
		var definition: Dictionary = definitions[index]
		var talent_id := str(definition["id"])
		if Global.is_talent_revealed(talent_id) and Rect2(_screen_position(LAYOUT.position_for(talent_id)) - node_size * 0.5, node_size).has_point(point):
			return talent_id
	return ""

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_dragging = true
				_drag_moved = false
				_last_mouse = mouse.position
			else:
				_dragging = false
				if not _drag_moved:
					var hit := _node_at(mouse.position)
					if not hit.is_empty():
						selected_id = hit
						node_selected.emit(hit)
						queue_redraw()
			accept_event()
		elif mouse.pressed and mouse.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var old_zoom := zoom
			var factor := 1.12 if mouse.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12
			zoom = clampf(zoom * factor, MIN_ZOOM, MAX_ZOOM)
			var map_point := (mouse.position - size * 0.5 - pan) / old_zoom
			pan = mouse.position - size * 0.5 - map_point * zoom
			queue_redraw()
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var motion := event as InputEventMouseMotion
		if motion.position.distance_to(_last_mouse) > 2.0:
			_drag_moved = true
		pan += motion.position - _last_mouse
		_last_mouse = motion.position
		queue_redraw()
		accept_event()
