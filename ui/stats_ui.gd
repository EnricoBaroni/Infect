extends Control

var player_stats: Stats
var _bound_player: Player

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
	get_tree().node_added.connect(_on_node_added)
	_bind_to_current_player()
	call_deferred("_bind_to_current_player")

func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	if is_instance_valid(_bound_player) and _bound_player.stat_evaluation != null:
		if _bound_player.stat_evaluation.stats_recalculated.is_connected(_on_stats_recalculated):
			_bound_player.stat_evaluation.stats_recalculated.disconnect(_on_stats_recalculated)

func _process(_delta):
	if player_stats == null:
		return
	damage_label.text = "⚔ " + str(player_stats.damage)
	fire_rate_label.text = "🔥 " + str(player_stats.fire_rate)
	speed_label.text = "👟 " + str(player_stats.move_speed)
	range_label.text = "🏹 " + str(player_stats.range)
	bullet_speed_label.text = "💧 " + str(player_stats.bullet_speed)
	luck_label.text = "🍀 " + str(player_stats.luck)
	drops_label.text = "🧪 " + str(Global.drops)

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
	player_stats.max_health_changed.connect(set_empty_hearts)
	player_stats.health_changed.connect(set_full_hearts)
	set_empty_hearts(player_stats.max_health)
	set_full_hearts(player_stats.health)
	_stat_snapshot = _capture_stats(player_stats)
	if player.stat_evaluation != null and not player.stat_evaluation.stats_recalculated.is_connected(_on_stats_recalculated):
		player.stat_evaluation.stats_recalculated.connect(_on_stats_recalculated)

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
		label.add_theme_color_override("font_color", Color(0.62, 0.84, 0.64) if bool(change["improved"]) else Color(0.88, 0.64, 0.64))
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
	return Vector2(17.0, row_y + 2.0)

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
