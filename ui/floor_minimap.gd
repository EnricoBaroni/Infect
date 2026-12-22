extends Control
class_name FloorMiniMap

const MAP_MARGIN := 4.0
const MAX_CELL_STEP := 12.0
const MAX_CELL_SIZE := 7.0

var room_states: Array[Dictionary] = []

func set_room_states(states: Array[Dictionary]) -> void:
	if room_states == states:
		return
	room_states = states
	queue_redraw()

func _draw() -> void:
	if room_states.is_empty():
		return
	var min_grid := Vector2i(99999, 99999)
	var max_grid := Vector2i(-99999, -99999)
	for state in room_states:
		var grid_position: Vector2i = state.get("position", Vector2i.ZERO)
		min_grid.x = mini(min_grid.x, grid_position.x)
		min_grid.y = mini(min_grid.y, grid_position.y)
		max_grid.x = maxi(max_grid.x, grid_position.x)
		max_grid.y = maxi(max_grid.y, grid_position.y)
	var span := max_grid - min_grid
	var step_x := minf(MAX_CELL_STEP, (size.x - MAP_MARGIN * 2.0) / maxf(1.0, float(span.x)))
	var step_y := minf(MAX_CELL_STEP, (size.y - MAP_MARGIN * 2.0) / maxf(1.0, float(span.y)))
	var step := maxf(1.0, minf(step_x, step_y))
	var cell_size := Vector2(minf(MAX_CELL_SIZE, step * 0.68), minf(MAX_CELL_SIZE, step * 0.68))
	var used_size := Vector2(span) * step + cell_size
	var origin := (size - used_size) * 0.5
	var points_by_position: Dictionary = {}
	for state in room_states:
		if not bool(state.get("visible", false)):
			continue
		var grid_position: Vector2i = state.get("position", Vector2i.ZERO)
		var point := origin + Vector2(grid_position - min_grid) * step
		points_by_position[grid_position] = point

	for state in room_states:
		if not bool(state.get("visited", false)):
			continue
		var grid_position: Vector2i = state.get("position", Vector2i.ZERO)
		var start: Vector2 = points_by_position.get(grid_position, Vector2.ZERO) + cell_size * 0.5
		var neighbors: Array = state.get("neighbors", [])
		for neighbor_position in neighbors:
			if not points_by_position.has(neighbor_position):
				continue
			var end: Vector2 = points_by_position[neighbor_position] + cell_size * 0.5
			draw_line(start, end, Color(0.58, 0.64, 0.74, 0.9), 1.5, true)

	for state in room_states:
		if not bool(state.get("visible", false)):
			continue
		var grid_position: Vector2i = state.get("position", Vector2i.ZERO)
		var cell := Rect2(points_by_position[grid_position], cell_size)
		var fill := Color(0.07, 0.09, 0.12, 0.65)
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
