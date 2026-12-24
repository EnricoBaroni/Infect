extends Control

var player_stats: Stats
var _bound_player: Player
var _bound_inventory: InventorySystem
var _item_icon_container: Control
var _item_icon_columns: Array[VBoxContainer] = []
var _item_icon_entries: Array[Dictionary] = []
const ITEM_ICONS_PER_COLUMN := 8
const ITEM_ICON_SIZE := 12.0
const ITEM_ICON_GAP := 1.0

@onready var empty_hearts: TextureRect = $EmptyHearts
@onready var full_hearts: TextureRect = $FullHearts
@onready var damage_label = $DamageLabel
@onready var fire_rate_label = $FireRateLabel
@onready var speed_label = $SpeedLabel
@onready var range_label = $RangeLabel

@onready var bullet_speed_label: Label = $BulletSpeedLabel
@onready var luck_label: Label = $LuckLabel
@onready var drops_label = $DropsLabel
@onready var stat_change_popup: Control = $StatChangePopup

var _stat_snapshot: Dictionary = {}
var _popup_tween: Tween

func _ready() -> void:
	_item_icon_container = Control.new()
	_item_icon_container.name = "AcquiredItemIcons"
	_item_icon_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_item_icon_container)
	get_viewport().size_changed.connect(_layout_item_icon_columns)
	_layout_item_icon_columns()
	get_tree().node_added.connect(_on_node_added)
	_bind_to_current_player()
	call_deferred("_bind_to_current_player")

func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	if get_viewport().size_changed.is_connected(_layout_item_icon_columns):
		get_viewport().size_changed.disconnect(_layout_item_icon_columns)
	if is_instance_valid(_bound_player) and _bound_player.stat_evaluation != null:
		if _bound_player.stat_evaluation.stats_recalculated.is_connected(_on_stats_recalculated):
			_bound_player.stat_evaluation.stats_recalculated.disconnect(_on_stats_recalculated)
	_unbind_inventory()

func _process(_delta):
	if player_stats == null:
		return
	damage_label.text = "⚔ " + str(player_stats.damage)
	fire_rate_label.text = "🔥 " + str(player_stats.fire_rate)
	speed_label.text = "👟 " + str(player_stats.move_speed)
	range_label.text = "🏹 " + str(player_stats.range)
	bullet_speed_label.text = "💧 " + str(player_stats.bullet_speed)
	luck_label.text = "🍀 " + str(player_stats.luck)
	drops_label.text = "COINS " + str(Global.drops)

func _on_node_added(node: Node) -> void:
	if node is Player:
		call_deferred("_bind_player", node)

func _bind_to_current_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		var scene := get_tree().current_scene
		if scene != null:
			player = scene.get_node_or_null("Player") as Player
	if player != null:
		_bind_player(player)

func _bind_player(player: Player) -> void:
	if player.stats == null or (player == _bound_player and player.stats == player_stats):
		return
	if is_instance_valid(_bound_player) and _bound_player.stat_evaluation != null:
		if _bound_player.stat_evaluation.stats_recalculated.is_connected(_on_stats_recalculated):
			_bound_player.stat_evaluation.stats_recalculated.disconnect(_on_stats_recalculated)
	if player_stats != null and is_instance_valid(player_stats):
		if player_stats.health_changed.is_connected(set_full_hearts):
			player_stats.health_changed.disconnect(set_full_hearts)
		if player_stats.max_health_changed.is_connected(set_empty_hearts):
			player_stats.max_health_changed.disconnect(set_empty_hearts)
	_bound_player = player
	player_stats = player.stats
	_bind_inventory(player.inventory)
	player_stats.max_health_changed.connect(set_empty_hearts)
	player_stats.health_changed.connect(set_full_hearts)
	set_empty_hearts(player_stats.max_health)
	set_full_hearts(player_stats.health)
	_stat_snapshot = _capture_stats(player_stats)
	if player.stat_evaluation != null and not player.stat_evaluation.stats_recalculated.is_connected(_on_stats_recalculated):
		player.stat_evaluation.stats_recalculated.connect(_on_stats_recalculated)

func _bind_inventory(inventory: InventorySystem) -> void:
	_unbind_inventory()
	_bound_inventory = inventory
	if _bound_inventory == null:
		return
	_bound_inventory.passive_item_added.connect(_on_passive_item_added)
	_bound_inventory.passive_item_removed.connect(_on_passive_item_removed)
	_rebuild_item_icons()

func _rebuild_item_icons() -> void:
	_item_icon_entries.clear()
	_item_icon_columns.clear()
	if is_instance_valid(_item_icon_container):
		for child: Node in _item_icon_container.get_children():
			child.free()
	for item: ItemData in _bound_inventory.passive_items:
		_add_item_icon(item)
	_layout_item_icon_columns()

func _unbind_inventory() -> void:
	if is_instance_valid(_bound_inventory):
		if _bound_inventory.passive_item_added.is_connected(_on_passive_item_added):
			_bound_inventory.passive_item_added.disconnect(_on_passive_item_added)
		if _bound_inventory.passive_item_removed.is_connected(_on_passive_item_removed):
			_bound_inventory.passive_item_removed.disconnect(_on_passive_item_removed)
	_bound_inventory = null
	if is_instance_valid(_item_icon_container):
		for child: Node in _item_icon_container.get_children():
			child.free()
	_item_icon_columns.clear()
	_item_icon_entries.clear()

func _on_passive_item_added(item: ItemData) -> void:
	_add_item_icon(item)

func _on_passive_item_removed(item: ItemData) -> void:
	_rebuild_item_icons()

func _add_item_icon(item: ItemData) -> void:
	if item == null or item.icon == null or not is_instance_valid(_item_icon_container):
		return
	var column_index := int(_item_icon_entries.size() / ITEM_ICONS_PER_COLUMN)
	if column_index >= _item_icon_columns.size():
		var column := VBoxContainer.new()
		column.name = "ItemIconColumn_%d" % column_index
		column.add_theme_constant_override("separation", int(ITEM_ICON_GAP))
		_item_icon_container.add_child(column)
		_item_icon_columns.append(column)
		_layout_item_icon_columns()
	var column := _item_icon_columns[column_index]
	var icon_control := TextureRect.new()
	icon_control.name = "ItemIcon_%s" % item.id
	icon_control.custom_minimum_size = Vector2(ITEM_ICON_SIZE, ITEM_ICON_SIZE)
	icon_control.texture = item.icon
	icon_control.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_control.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_control.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_control.tooltip_text = "%s\n%s" % [item.name, item.description]
	column.add_child(icon_control)
	_item_icon_entries.append({"item": item, "control": icon_control})

func _layout_item_icon_columns() -> void:
	if not is_instance_valid(_item_icon_container):
		return
	var viewport_width := get_viewport_rect().size.x
	var right_edge_local := viewport_width - get_global_transform_with_canvas().origin.x - 10.0
	for index in range(_item_icon_columns.size()):
		var column := _item_icon_columns[index]
		column.position = Vector2(right_edge_local - ITEM_ICON_SIZE - index * (ITEM_ICON_SIZE + ITEM_ICON_GAP), 58.0)

func _on_stats_recalculated() -> void:
	if player_stats == null or not is_instance_valid(player_stats):
		return
	var current_stats := _capture_stats(player_stats)
	var changes: Array[Dictionary] = []
	for stat_key: String in current_stats:
		var difference: float = float(current_stats[stat_key]) - float(_stat_snapshot.get(stat_key, current_stats[stat_key]))
		if absf(difference) < 0.005:
			continue
		var improved := difference > 0.0
		if stat_key == "fire_rate":
			improved = difference < 0.0
		changes.append({
			"key": stat_key,
			"amount": difference,
			"improved": improved
		})
	_stat_snapshot = current_stats
	if not changes.is_empty():
		_show_stat_changes(changes)

func _capture_stats(stats: Stats) -> Dictionary:
	return {
		"max_health": stats.max_health,
		"damage": stats.damage,
		"fire_rate": stats.fire_rate,
		"move_speed": stats.move_speed,
		"bullet_speed": stats.bullet_speed,
		"range": stats.range,
		"luck": stats.luck
	}

func _show_stat_changes(changes: Array[Dictionary]) -> void:
	if _popup_tween != null and _popup_tween.is_running():
		_popup_tween.kill()
	for child: Node in stat_change_popup.get_children():
		child.free()
	stat_change_popup.visible = true
	stat_change_popup.modulate.a = 1.0
	for change: Dictionary in changes:
		var label := Label.new()
		label.text = _format_stat_delta(float(change["amount"]))
		label.position = _get_stat_change_position(str(change["key"]))
		label.size = Vector2(30.0, 12.0)
		label.add_theme_font_size_override("font_size", 7)
		label.add_theme_color_override("font_color", Color(0.72, 0.92, 0.74) if bool(change["improved"]) else Color(0.96, 0.74, 0.74))
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 2)
		stat_change_popup.add_child(label)
	_popup_tween = create_tween()
	_popup_tween.tween_interval(1.25)
	_popup_tween.tween_property(stat_change_popup, "modulate:a", 0.0, 0.25)
	_popup_tween.tween_callback(_hide_stat_change_popup)

func _get_stat_change_position(stat_key: String) -> Vector2:
	var row_y := 0.0
	match stat_key:
		"max_health": row_y = 0.0
		"damage": row_y = 40.0
		"fire_rate": row_y = 64.0
		"move_speed": row_y = 88.0
		"range": row_y = 112.0
		"bullet_speed": row_y = 136.0
		"luck": row_y = 160.0
	return Vector2(50.0, row_y + 2.0)

func _hide_stat_change_popup() -> void:
	stat_change_popup.visible = false

func _format_stat_delta(value: float) -> String:
	var formatted := String.num(snappedf(value, 0.01), 2)
	while formatted.contains(".") and formatted.ends_with("0"):
		formatted = formatted.substr(0, formatted.length() - 1)
	if formatted.ends_with("."):
		formatted = formatted.substr(0, formatted.length() - 1)
	if value > 0.0:
		formatted = "+" + formatted
	return formatted

func set_empty_hearts(value: float) -> void:
	empty_hearts.size.x = value * 15.0

func set_full_hearts(value: float) -> void:
	full_hearts.size.x = value * 15.0
