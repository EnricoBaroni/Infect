extends Control
class_name FloorMiniMap

const CELL_SIZE := Vector2(8.0, 8.0)
const CELL_STEP := Vector2(12.0, 0.0)

var room_states: Array[Dictionary] = []

func set_room_states(states: Array[Dictionary]) -> void:
	if room_states == states:
		return
	room_states = states
	queue_redraw()

func _draw() -> void:
	for index in range(room_states.size() - 1):
		if bool(room_states[index].get("visible", false)) and bool(room_states[index + 1].get("visible", false)):
			draw_rect(Rect2(Vector2(index * CELL_STEP.x + CELL_SIZE.x, 3.0), Vector2(CELL_STEP.x - CELL_SIZE.x, 2.0)), Color(0.55, 0.6, 0.68, 0.85))
	for index in range(room_states.size()):
		var state: Dictionary = room_states[index]
		if not bool(state.get("visible", false)):
			continue
		var cell := Rect2(Vector2(index * CELL_STEP.x, 0.0), CELL_SIZE)
		var fill := Color(0.08, 0.1, 0.14, 0.7)
		if bool(state.get("visited", false)):
			match int(state.get("type", -1)):
				0: fill = Color(0.36, 0.28, 0.55, 0.95)
				1: fill = Color(0.22, 0.32, 0.4, 0.95)
				2: fill = Color(0.5, 0.18, 0.2, 0.95)
		if bool(state.get("current", false)):
			fill = Color(0.95, 0.78, 0.35, 1.0)
		draw_rect(cell, fill, true)
		var border := Color(0.78, 0.82, 0.9, 0.95) if bool(state.get("visited", false)) else Color(0.42, 0.46, 0.53, 0.8)
		if bool(state.get("current", false)):
			border = Color(1.0, 0.92, 0.62, 1.0)
		draw_rect(cell, border, false, 1.0)
