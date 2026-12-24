extends Node2D
class_name WorldDungeonRandom

const FLOOR_TRANSITION_SCENE = preload("res://world/floor_transition.tscn")
const DEMO_ENEMY_ROSTER: Array[PackedScene] = [
	preload("res://enemies/bat_enemy.tscn"),
	preload("res://enemies/bully_enemy.tscn"),
	preload("res://enemies/globin_enemy.tscn"),
	preload("res://enemies/host_enemy.tscn"),
	preload("res://enemies/nerd_enemy.tscn"),
	preload("res://enemies/pooter_enemy.tscn"),
	preload("res://enemies/rapper_enemy.tscn"),
	preload("res://enemies/charger_enemy.tscn"),
	preload("res://enemies/hopper_enemy.tscn"),
	preload("res://enemies/mulligan_enemy.tscn"),
	preload("res://enemies/splitter_enemy.tscn"),
	preload("res://enemies/gaper_enemy.tscn"),
	preload("res://enemies/spitter_enemy.tscn"),
	preload("res://enemies/strafer_enemy.tscn"),
	preload("res://enemies/leaper_enemy.tscn"),
	preload("res://enemies/burrower_enemy.tscn"),
	preload("res://enemies/nester_enemy.tscn"),
	preload("res://enemies/bomber_enemy.tscn"),
	preload("res://enemies/retaliator_enemy.tscn"),
	preload("res://enemies/swarmer_enemy.tscn"),
	preload("res://enemies/shieldling_enemy.tscn"),
	preload("res://enemies/mimic_enemy.tscn"),
	preload("res://enemies/healer_enemy.tscn"),
	preload("res://enemies/teleporter_enemy.tscn"),
	preload("res://enemies/ghost_enemy.tscn"),
	preload("res://enemies/flanker_enemy.tscn"),
	preload("res://enemies/volleyer_enemy.tscn"),
	preload("res://enemies/bouncer_enemy.tscn"),
	preload("res://enemies/leech_enemy.tscn"),
	preload("res://enemies/mine_layer_enemy.tscn"),
	preload("res://enemies/exploder_enemy.tscn"),
	preload("res://enemies/caster_enemy.tscn"),
	preload("res://enemies/berserker_enemy.tscn")
]
const FLOOR_CYCLE_LENGTH := 4
const GRID_DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

@export_range(3, 6) var min_combat_rooms_per_floor := 3
@export_range(3, 6) var max_combat_rooms_per_floor := 6
@export var room_spacing := Vector2(352.0, 216.0)
@export var start_position := Vector2.ZERO
@export var max_spawn_tier := 5
@export var base_floor_difficulty := 1

@export var floor_transition_scene: PackedScene = FLOOR_TRANSITION_SCENE
@export var floor_configurations: Array[FloorConfiguration] = []

@onready var drops_label: Label = $CanvasLayer/StatsUI/DropsLabel

var _spawn_rng := RandomNumberGenerator.new()
var _enemy_roster: Array[PackedScene] = []
var _generated_rooms: Array[Room] = []
var _active_floor_transition: Node = null

func _ready() -> void:
	EventBus.room_entered.connect(_on_room_entered)
	_spawn_rng.randomize()
	_sync_progression_state_on_load()
	Global.record_floor_reached(Global.floor_number)
	_enemy_roster = _discover_enemy_roster()
	_generate_floor()

func _exit_tree() -> void:
	if EventBus.room_entered.is_connected(_on_room_entered):
		EventBus.room_entered.disconnect(_on_room_entered)

func _on_room_entered(payload: Dictionary) -> void:
	var room := payload.get("room") as Room
	if room == null:
		return
	if not _generated_rooms.has(room):
		return
	room.set_meta("floor_map_visited", true)

func _process(_delta: float) -> void:
	drops_label.text = str(Global.drops)

func get_current_spawn_tier() -> int:
	return clampi(Global.floor_number, 1, max_spawn_tier)

func get_generation_rng() -> RandomNumberGenerator:
	return _spawn_rng

func get_minimap_room_data() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var visited_positions: Dictionary = {}
	for room in _generated_rooms:
		if bool(room.get_meta("floor_map_visited", false)):
			visited_positions[room.get_meta("floor_grid_position", Vector2i.ZERO)] = true
	for room in _generated_rooms:
		var position: Vector2i = room.get_meta("floor_grid_position", Vector2i.ZERO)
		var visited := bool(room.get_meta("floor_map_visited", false))
		var neighbors: Array = room.get_meta("floor_grid_neighbors", [])
		var visible := visited
		for neighbor in neighbors:
			if visited_positions.has(neighbor):
				visible = true
				break
		result.append({
			"visible": visible,
			"visited": visited,
			"current": room.active,
			"cleared": visited and not room.has_enemies(),
			"type": room.room_type if visited else -1,
			"position": position,
			"neighbors": neighbors
		})
	return result

func get_floor_configuration_index(floor_depth: int) -> int:
	return clampi(ceili(float(maxi(1, floor_depth)) / 2.0), 1, FLOOR_CYCLE_LENGTH)

func notify_boss_room_cleared(room: Room) -> void:
	if room == null or not room.is_boss_room():
		return
	if _active_floor_transition != null and is_instance_valid(_active_floor_transition):
		return

	EventBus.emit_boss_killed({
		"room": room,
		"room_name": room.name,
		"floor_number": Global.floor_number,
		"spawn_tier": get_current_spawn_tier()
	})

	_spawn_floor_transition_in_room(room)

func advance_to_next_floor() -> bool:
	var next_floor := Global.floor_number + 1
	if not _has_configured_floor(next_floor):
		push_warning("Floor depth %d has no complete room and boss configuration for cycle slot %d; transition was blocked." % [next_floor, get_floor_configuration_index(next_floor)])
		return false
	Global.floor_number += 1
	Global.difficulty_level = max(base_floor_difficulty, Global.floor_number)
	Global.record_floor_reached(Global.floor_number)
	Global.reset_shop_for_new_floor()
	call_deferred("_generate_floor")
	return true

func _sync_progression_state_on_load() -> void:
	Global.floor_number = max(1, Global.floor_number)
	Global.difficulty_level = max(base_floor_difficulty, Global.floor_number, Global.difficulty_level)

func _generate_floor() -> void:
	_clear_floor_transition()
	_clear_generated_rooms()

	var floor_layout := _build_floor_layout()
	var room_sequence: Array[PackedScene] = floor_layout.get("scenes", [])
	var grid_positions: Array[Vector2i] = floor_layout.get("positions", [])
	var room_edges: Array[Vector2i] = floor_layout.get("edges", [])
	if room_sequence.is_empty() or room_sequence.size() != grid_positions.size():
		return

	for index in room_sequence.size():
		var room_scene := room_sequence[index]
		if room_scene == null:
			continue
		var room_instance := room_scene.instantiate() as Room
		if room_instance == null:
			continue

		_add_room_metadata(room_instance, index, room_sequence.size())
		room_instance.position = start_position + Vector2(grid_positions[index]) * room_spacing
		room_instance.set_meta("floor_grid_position", grid_positions[index])
		add_child(room_instance)
		if room_instance.is_boss_room():
			var floor_configuration := _get_floor_configuration(Global.floor_number)
			if floor_configuration != null:
				var boss_pool := floor_configuration.get_boss_pool()
				room_instance.set_boss_scene(boss_pool[_spawn_rng.randi_range(0, boss_pool.size() - 1)])
		_generated_rooms.append(room_instance)

	_connect_room_graph(_generated_rooms, grid_positions, room_edges)
	_configure_enemy_generation(_generated_rooms)

	for room in _generated_rooms:
		room.respawn_enemies()

	var gacha_room := _get_gacha_room()
	if gacha_room != null:
		_activate_room(gacha_room)
		_move_player_and_camera_to_room(gacha_room)

func _build_floor_layout() -> Dictionary:
	var sequence: Array[PackedScene] = []
	var configuration := _get_floor_configuration(Global.floor_number)
	if configuration == null or not configuration.has_content(min_combat_rooms_per_floor):
		push_warning("Floor %d is missing a complete room and boss configuration." % Global.floor_number)
		return {}
	var combat_min := clampi(min_combat_rooms_per_floor, 3, 6)
	var combat_max := maxi(combat_min, clampi(max_combat_rooms_per_floor, 3, 6))
	var combat_count := _spawn_rng.randi_range(combat_min, combat_max)
	var total_count := combat_count + 2
	var tree := _build_random_room_tree(total_count)
	var positions: Array[Vector2i] = tree.get("positions", [])
	var parent_indices: Array[int] = tree.get("parents", [])
	var boss_tree_index := _choose_boss_terminal(positions, parent_indices)
	var tree_to_room_index: Dictionary = {0: 0}
	var ordered_tree_indices: Array[int] = [0]
	for tree_index in range(1, total_count):
		if tree_index == boss_tree_index:
			continue
		tree_to_room_index[tree_index] = ordered_tree_indices.size()
		ordered_tree_indices.append(tree_index)
	tree_to_room_index[boss_tree_index] = ordered_tree_indices.size()
	ordered_tree_indices.append(boss_tree_index)
	sequence.append(configuration.gacha_room_template)
	for _index in combat_count:
		sequence.append(_pick_random_combat_template(configuration.combat_room_templates))
	sequence.append(configuration.boss_room_template)
	var ordered_positions: Array[Vector2i] = []
	for tree_index in ordered_tree_indices:
		ordered_positions.append(positions[tree_index])
	var edges: Array[Vector2i] = []
	var known_edge_keys: Dictionary = {}
	for child_index in range(1, parent_indices.size()):
		var parent_index: int = parent_indices[child_index]
		var first_room_index := int(tree_to_room_index[parent_index])
		var second_room_index := int(tree_to_room_index[child_index])
		edges.append(Vector2i(first_room_index, second_room_index))
		known_edge_keys[_get_edge_key(first_room_index, second_room_index)] = true
	var room_index_by_position: Dictionary = {}
	for room_index in ordered_positions.size():
		room_index_by_position[ordered_positions[room_index]] = room_index
	for room_index in range(ordered_positions.size() - 1):
		for direction in GRID_DIRECTIONS:
			var adjacent_position: Vector2i = ordered_positions[room_index] + direction
			if not room_index_by_position.has(adjacent_position):
				continue
			var adjacent_room_index: int = room_index_by_position[adjacent_position]
			var edge_key := _get_edge_key(room_index, adjacent_room_index)
			if known_edge_keys.has(edge_key):
				continue
			edges.append(Vector2i(room_index, adjacent_room_index))
			known_edge_keys[edge_key] = true
	return {"scenes": sequence, "positions": ordered_positions, "edges": edges}

func _get_edge_key(first_index: int, second_index: int) -> String:
	return "%d:%d" % [mini(first_index, second_index), maxi(first_index, second_index)]

func _build_random_room_tree(room_count: int) -> Dictionary:
	var positions: Array[Vector2i] = [Vector2i.ZERO]
	var parents: Array[int] = [-1]
	while positions.size() < room_count:
		var candidates: Array[Vector2i] = []
		var candidate_parents: Array[int] = []
		for parent_index in range(positions.size()):
			for direction in GRID_DIRECTIONS:
				var candidate: Vector2i = positions[parent_index] + direction
				if positions.has(candidate) or candidates.has(candidate):
					continue
				candidates.append(candidate)
				candidate_parents.append(parent_index)
		if candidates.is_empty():
			break
		var candidate_index := _spawn_rng.randi_range(0, candidates.size() - 1)
		positions.append(candidates[candidate_index])
		parents.append(candidate_parents[candidate_index])
	return {"positions": positions, "parents": parents}

func _choose_boss_terminal(positions: Array[Vector2i], parents: Array[int]) -> int:
	var child_counts: Array[int] = []
	child_counts.resize(positions.size())
	child_counts.fill(0)
	for child_index in range(1, parents.size()):
		child_counts[parents[child_index]] += 1
	var terminal_indices: Array[int] = []
	var terminal_distances: Array[int] = []
	for index in range(1, positions.size()):
		if child_counts[index] != 0:
			continue
		var distance := 0
		var cursor := index
		while cursor > 0:
			distance += 1
			cursor = parents[cursor]
		terminal_indices.append(index)
		terminal_distances.append(distance)
	var minimum_distance := 3
	while minimum_distance > 1:
		var eligible: Array[int] = []
		for index in terminal_indices.size():
			if terminal_distances[index] >= minimum_distance:
				eligible.append(terminal_indices[index])
		if not eligible.is_empty():
			return eligible[_spawn_rng.randi_range(0, eligible.size() - 1)]
		minimum_distance -= 1
	return terminal_indices[_spawn_rng.randi_range(0, terminal_indices.size() - 1)] if not terminal_indices.is_empty() else positions.size() - 1

func _get_floor_configuration(number: int) -> FloorConfiguration:
	var configuration_index := get_floor_configuration_index(number)
	for configuration in floor_configurations:
		if configuration != null and configuration.floor_number == configuration_index:
			return configuration
	return null

func _has_configured_floor(number: int) -> bool:
	var configuration := _get_floor_configuration(number)
	return configuration != null and configuration.has_content(min_combat_rooms_per_floor)

func _pick_random_combat_template(templates: Array[PackedScene]) -> PackedScene:
	var index := _spawn_rng.randi_range(0, templates.size() - 1)
	return templates[index]

func _add_room_metadata(room: Room, index: int, total_rooms: int) -> void:
	var room_name := "Floor_%02d_Room_%02d" % [Global.floor_number, index]
	room.name = room_name

	if index == 0:
		room.room_type = Room.RoomType.GACHA
		room.combat_room = false
		return

	if index == total_rooms - 1:
		room.room_type = Room.RoomType.BOSS
		room.combat_room = true
		return

	room.room_type = Room.RoomType.COMBAT
	room.combat_room = true

func _connect_room_graph(rooms: Array[Room], positions: Array[Vector2i], edges: Array[Vector2i]) -> void:
	for room in rooms:
		_clear_room_door_destinations(room)
	var neighbors_by_room: Array[Array] = []
	for _index in rooms.size():
		neighbors_by_room.append([])
	for edge in edges:
		var first_index := edge.x
		var second_index := edge.y
		var direction := positions[second_index] - positions[first_index]
		var first_door := rooms[first_index].get_door_in_direction(direction)
		var second_door := rooms[second_index].get_door_in_direction(-direction)
		_set_room_door_destination(first_door, rooms[second_index].name)
		_set_room_door_destination(second_door, rooms[first_index].name)
		(neighbors_by_room[first_index] as Array).append(positions[second_index])
		(neighbors_by_room[second_index] as Array).append(positions[first_index])
	for index in rooms.size():
		rooms[index].set_meta("floor_grid_neighbors", neighbors_by_room[index])

func _clear_room_door_destinations(room: Room) -> void:
	for door in room.doors:
		door.tp_position = ""
		door.close()

func _set_room_door_destination(door: Door, destination_room_name: String) -> void:
	if door == null:
		return
	door.tp_position = destination_room_name

func _configure_enemy_generation(rooms: Array[Room]) -> void:
	var configuration := _get_floor_configuration(Global.floor_number)
	var floor_enemy_pool := configuration.get_enemy_pool() if configuration != null else []
	if floor_enemy_pool.is_empty():
		floor_enemy_pool = _enemy_roster.duplicate()
	if floor_enemy_pool.is_empty():
		return
	for room in rooms:
		if not room.combat_room:
			continue
		if room.is_boss_room():
			continue
		room.set_enemy_pool(floor_enemy_pool)

func _discover_enemy_roster() -> Array[PackedScene]:
	return DEMO_ENEMY_ROSTER.duplicate()

func _spawn_floor_transition_in_room(room: Room) -> void:
	if floor_transition_scene == null:
		return
	var transition_instance := floor_transition_scene.instantiate()
	if transition_instance == null:
		return
	if transition_instance.has_method("set_world_dungeon"):
		transition_instance.set_world_dungeon(self)
	room.add_child(transition_instance)
	if transition_instance is Node2D:
		(transition_instance as Node2D).global_position = room.get_room_center_position()
	_active_floor_transition = transition_instance

func _clear_generated_rooms() -> void:
	for room in _generated_rooms:
		if room != null and is_instance_valid(room):
			room.deactivate()
			room.queue_free()
	_generated_rooms.clear()

func _clear_floor_transition() -> void:
	if _active_floor_transition != null and is_instance_valid(_active_floor_transition):
		_active_floor_transition.call_deferred("queue_free")
	_active_floor_transition = null

func _get_gacha_room() -> Room:
	if _generated_rooms.is_empty():
		return null
	return _generated_rooms[0]

func _activate_room(room: Room) -> void:
	for candidate in _generated_rooms:
		candidate.deactivate()
	room.activate()

func _move_player_and_camera_to_room(room: Room) -> void:
	var room_center := room.get_room_center_position()
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		player = get_node_or_null("Player") as Node2D
	if player != null:
		player.global_position = room_center

	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.position = room_center

	Global.recently_moved = true
	await get_tree().create_timer(0.3).timeout
	Global.recently_moved = false
