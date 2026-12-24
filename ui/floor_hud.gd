extends CanvasLayer
class_name FloorHud

const BOSS_BAR_WIDTH := 160.0
const HUD_INSET := 6.0

var _dungeon: WorldDungeonRandom
var _boss_name_label: Label
var _boss_health_bar: ProgressBar
var _minimap: FloorMiniMap
var _bound_boss: EnemyBase
var _bound_boss_stats: Stats
var _refresh_elapsed := 0.0

func _ready() -> void:
	layer = 3
	var screen := Control.new()
	screen.name = "FloorHudScreen"
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen)
	_boss_name_label = Label.new()
	_boss_name_label.name = "BossName"
	_boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_label.add_theme_font_size_override("font_size", 8)
	_boss_name_label.visible = false
	screen.add_child(_boss_name_label)
	_boss_health_bar = ProgressBar.new()
	_boss_health_bar.name = "BossHealthBar"
	_boss_health_bar.show_percentage = false
	_boss_health_bar.visible = false
	screen.add_child(_boss_health_bar)
	_minimap = FloorMiniMap.new()
	_minimap.name = "FloorMiniMap"
	_minimap.custom_minimum_size = Vector2(72.0, 46.0)
	_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(_minimap)
	_dungeon = get_parent() as WorldDungeonRandom
	get_viewport().size_changed.connect(_layout_hud)
	_layout_hud()

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_layout_hud):
		get_viewport().size_changed.disconnect(_layout_hud)
	_unbind_boss()

func _process(delta: float) -> void:
	if _dungeon == null or not is_instance_valid(_dungeon):
		return
	_refresh_elapsed += delta
	if _refresh_elapsed < 0.1:
		return
	_refresh_elapsed = 0.0
	_minimap.set_room_states(_dungeon.get_minimap_room_data())
	_refresh_active_boss()

func _layout_hud() -> void:
	if not is_instance_valid(_minimap):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	_boss_name_label.position = Vector2((viewport_size.x - BOSS_BAR_WIDTH) * 0.5, 3.0)
	_boss_name_label.size = Vector2(BOSS_BAR_WIDTH, 12.0)
	_boss_health_bar.position = Vector2((viewport_size.x - BOSS_BAR_WIDTH) * 0.5, 15.0)
	_boss_health_bar.size = Vector2(BOSS_BAR_WIDTH, 7.0)
	_minimap.position = Vector2(viewport_size.x - 72.0 - HUD_INSET, HUD_INSET)
	_minimap.size = Vector2(72.0, 46.0)

func _refresh_active_boss() -> void:
	var active_room := Room.find_active_room(_dungeon)
	var boss: EnemyBase
	if active_room != null and active_room.is_boss_room():
		for child: Node in active_room.enemies.get_children():
			if child is EnemyBase and not child.is_queued_for_deletion():
				boss = child as EnemyBase
				break
	if boss != _bound_boss:
		_bind_boss(boss)
	if boss == null:
		_boss_name_label.visible = false
		_boss_health_bar.visible = false

func _bind_boss(boss: EnemyBase) -> void:
	_unbind_boss()
	_bound_boss = boss
	if _bound_boss == null:
		return
	_bound_boss_stats = _bound_boss.stats
	if _bound_boss_stats != null:
		_bound_boss_stats.health_changed.connect(_update_boss_health)
		_bound_boss_stats.max_health_changed.connect(_update_boss_health)
	_boss_name_label.text = _get_boss_name(_bound_boss)
	_boss_name_label.visible = true
	_boss_health_bar.visible = true
	_update_boss_health()

func _unbind_boss() -> void:
	if is_instance_valid(_bound_boss_stats):
		if _bound_boss_stats.health_changed.is_connected(_update_boss_health):
			_bound_boss_stats.health_changed.disconnect(_update_boss_health)
		if _bound_boss_stats.max_health_changed.is_connected(_update_boss_health):
			_bound_boss_stats.max_health_changed.disconnect(_update_boss_health)
	_bound_boss = null
	_bound_boss_stats = null

func _update_boss_health(_value: float = 0.0) -> void:
	if not is_instance_valid(_bound_boss_stats):
		return
	_boss_health_bar.max_value = maxf(1.0, _bound_boss_stats.max_health)
	_boss_health_bar.value = clampf(_bound_boss_stats.health, 0.0, _boss_health_bar.max_value)

func _get_boss_name(boss: EnemyBase) -> String:
	var boss_scene_path := boss.scene_file_path
	if boss_scene_path.ends_with("baby_plum_boss.tscn"):
		return "BABY PLUM"
	if boss_scene_path.ends_with("rapper_enemy.tscn"):
		return "RAPPER"
	if boss_scene_path.ends_with("charger_boss.tscn"):
		return "CHARGER"
	if boss_scene_path.ends_with("summoner_boss.tscn"):
		return "SUMMONER"
	if boss_scene_path.ends_with("artillery_boss.tscn"):
		return "ARTILLERY"
	if boss_scene_path.ends_with("spore_boss.tscn"):
		return "SPORE MOTHER"
	if boss_scene_path.ends_with("monstro_boss.tscn"):
		return "MONSTRO"
	if boss_scene_path.ends_with("dingle_boss.tscn"):
		return "DINGLE"
	if boss_scene_path.ends_with("duke_boss.tscn"):
		return "DUKE OF FLIES"
	if boss_scene_path.ends_with("gurdy_boss.tscn"):
		return "GURDY"
	if boss_scene_path.ends_with("pin_boss.tscn"):
		return "PIN"
	if boss_scene_path.ends_with("loki_boss.tscn"):
		return "LOKI"
	if boss_scene_path.ends_with("gemini_boss.tscn"):
		return "GEMINI"
	if boss_scene_path.ends_with("fistula_boss.tscn"):
		return "FISTULA"
	if boss_scene_path.ends_with("widow_boss.tscn"):
		return "WIDOW"
	if boss_scene_path.ends_with("haunt_boss.tscn"):
		return "HAUNT"
	if boss_scene_path.ends_with("gurglings_boss.tscn"):
		return "GURGLINGS"
	if boss_scene_path.ends_with("wormwood_boss.tscn"):
		return "WORMWOOD"
	if boss_scene_path.ends_with("rainmaker_boss.tscn"):
		return "RAINMAKER"
	if boss_scene_path.ends_with("bloat_boss.tscn"):
		return "BLOAT"
	if boss_scene_path.ends_with("chub_boss.tscn"):
		return "CHUB"
	if boss_scene_path.ends_with("vis_boss.tscn"):
		return "VIS"
	if boss_scene_path.ends_with("ring_boss.tscn"):
		return "RING WARDEN"
	return boss.name.to_upper()
