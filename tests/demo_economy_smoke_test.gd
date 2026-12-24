extends Node

var _captured_death_payloads: Array[Dictionary] = []

func _ready() -> void:
	_run()

func _run() -> void:
	var progression_snapshot := {
		"drops": Global.drops,
		"boss_essences": Global.boss_essences,
		"purchased_talents": Global.purchased_talents.duplicate(true),
		"unlocked_content": Global.unlocked_content.duplicate(true),
		"achievements": Global.achievements.duplicate(true),
		"ascension_count": Global.ascension_count,
		"ascension_points": Global.ascension_points,
		"ascension_upgrades": Global.ascension_upgrades.duplicate(true),
		"run_stats": Global.run_stats.duplicate(true),
		"lifetime_stats": Global.lifetime_stats.duplicate(true)
	}
	# Run the smoke test against a clean in-memory profile, then restore the
	# user's persisted profile at the end of the test.
	Global.drops = Global.STARTING_DROPS
	Global.boss_essences = 0
	Global.purchased_talents.clear()
	Global.unlocked_content = {"advanced_items": false}
	Global.achievements.clear()
	Global.ascension_count = 0
	Global.ascension_points = 0
	Global.ascension_upgrades = {"damage": 0}
	assert(Global.get_talent_definitions().size() >= 40, "The expanded radial progression should expose a much broader set of existing-system upgrades.")
	Global.purchased_talents = {"shopkeeper_instinct": 2}
	assert(Global.get_effective_shop_cost(10) == 8, "Permanent shopkeeper talents should apply their discount to real store prices.")
	Global.purchased_talents.clear()
	var player_scene := load("res://player/player.tscn") as PackedScene
	var player := player_scene.instantiate() as Player
	get_tree().root.add_child.call_deferred(player)
	await get_tree().process_frame
	assert(player.stats.max_health == 3.0 and player.stats.health == 3.0, "Player should start with three health.")
	var permanent_attack_bonus_snapshot: Dictionary = player.weapon_system.get("_permanent_attack_bonuses").duplicate(true)
	player.weapon_system.set("_permanent_attack_bonuses", {"attack_infection_chance": 0.1, "attack_bounce": 1.0, "attack_pierce": 1.0, "attack_homing_strength": 2.5, "attack_fracture": 2.0, "attack_crit_chance": 0.1, "attack_explosion_radius": 18.0, "attack_proptosis": 1.0, "attack_double_shot": 1.0})
	var permanent_attack_probe := AttackData.new()
	player.weapon_system.call("_apply_permanent_attack_bonuses", permanent_attack_probe)
	assert(is_equal_approx(permanent_attack_probe.infection_chance, 0.15) and permanent_attack_probe.bounce_count == 1 and permanent_attack_probe.pierce_count == 1 and is_equal_approx(permanent_attack_probe.homing_strength, 2.5) and permanent_attack_probe.fracture_on_hit_count == 2 and is_equal_approx(permanent_attack_probe.crit_chance, 0.1) and is_equal_approx(permanent_attack_probe.explosion_radius, 18.0) and permanent_attack_probe.proptosis_enabled and permanent_attack_probe.appended_shot_offsets.size() == 1, "Permanent Isaac-inspired tear mutations should modify the real AttackData path, including double shot.")
	player.weapon_system.set("_permanent_attack_bonuses", permanent_attack_bonus_snapshot)
	assert(is_equal_approx(player.blink_animation_player.get_animation("blink").length, 0.8), "Player hurt invulnerability should last slightly longer, for 0.8 seconds.")
	var invulnerability_hit := Hitbox.new()
	invulnerability_hit.damage = 1.0
	player.take_hit(invulnerability_hit)
	assert(player.stats.health == 2.0 and player.is_invulnerable(), "The first hit should damage the player and start invulnerability.")
	player.take_hit(invulnerability_hit)
	assert(player.stats.health == 2.0, "Repeated damage during invulnerability must not remove another health point.")
	player.stats.health = 3.0
	await get_tree().create_timer(Player.INVULNERABILITY_DURATION + 0.2).timeout
	assert(not player.is_invulnerable(), "Player invulnerability should end after its configured window.")
	invulnerability_hit.free()
	assert(Global.drops == 8, "Run should start with eight DNA.")
	for attack_scene_path in ["res://attacks/returning_blade.tscn", "res://attacks/remote_orb.tscn", "res://attacks/orbit_shot.tscn", "res://attacks/expanding_ring.tscn", "res://attacks/lob_burst_projectile.tscn"]:
		var visual_scene := load(attack_scene_path) as PackedScene
		var visual_instance := visual_scene.instantiate()
		var attack_sprite := visual_instance.get_node("Sprite2D") as Sprite2D
		assert(attack_sprite.texture != null and attack_sprite.texture.get_width() > 0, "%s should have an assigned projectile visual." % attack_scene_path)
		visual_instance.free()
	var bullet_visual := (load("res://attacks/bullet.tscn") as PackedScene).instantiate() as Area2D
	var bullet_frames := (bullet_visual.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
	assert(bullet_frames.has_animation("default"), "Tears should retain the original base projectile animation.")
	bullet_visual.free()
	var floor_four_visual := (load("res://enemies/baby_plum_boss.tscn") as PackedScene).instantiate() as Node2D
	assert((floor_four_visual.get_node("Sprite2D") as Sprite2D).texture.resource_path.ends_with("baby_plum_animation.png"), "The floor-four boss should use the extracted Baby Plum animation sheet.")
	assert((floor_four_visual.get_node("Sprite2D") as Sprite2D).hframes == 8, "Baby Plum should cycle the authored eight-frame idle row.")
	floor_four_visual.free()
	var spore_boss_visual := (load("res://enemies/spore_boss.tscn") as PackedScene).instantiate() as EnemyBase
	var ring_boss_visual := (load("res://enemies/ring_boss.tscn") as PackedScene).instantiate() as ArtilleryBoss
	assert(spore_boss_visual != null and ring_boss_visual != null and ring_boss_visual.get_pattern_directions(Vector2.RIGHT, true).size() == 8, "The added spore and ring bosses should load and expose distinct summon/radial attack patterns.")
	spore_boss_visual.free()
	ring_boss_visual.free()
	var exit_visual := (load("res://world/floor_transition.tscn") as PackedScene).instantiate() as Node2D
	assert((exit_visual.get_node("Marker") as Sprite2D).texture.resource_path.ends_with("trapdoor_corpse_big.png"), "Floor exits should use the Isaac-style trapdoor.")
	exit_visual.free()
	var main_menu := (load("res://ui/main_menu.tscn") as PackedScene).instantiate() as Control
	var menu_buttons := main_menu.get_node("CenterContainer/Panel/Margin/VBox") as VBoxContainer
	assert(menu_buttons.get_child_count() == 2 and main_menu.get_node_or_null("CenterContainer/Panel/Margin/VBox/Title") == null and main_menu.get_node_or_null("CenterContainer/Panel/Margin/VBox/Subtitle") == null, "The startup menu should contain only run and quit actions, with no title or subtitle.")
	assert((menu_buttons.get_child(0) as Button).text == "START RUN" and (menu_buttons.get_child(1) as Button).text == "QUIT", "The startup menu should expose start and quit buttons.")
	var space_event := InputEventKey.new()
	space_event.keycode = KEY_SPACE
	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	assert(main_menu.call("_get_keyboard_action", space_event) == &"start" and main_menu.call("_get_keyboard_action", escape_event) == &"quit", "Space should start a run and Escape should quit from the startup menu.")
	main_menu.free()
	var stats_ui := (load("res://ui/stats_ui.tscn") as PackedScene).instantiate()
	stats_ui.position = Vector2(8.0, 8.0)
	get_tree().root.add_child(stats_ui)
	await get_tree().process_frame
	stats_ui.call("_layout_item_icon_columns")
	var full_hearts := stats_ui.get_node("FullHearts") as TextureRect
	var dna_label := stats_ui.get_node("DropsLabel") as Label
	assert(dna_label.position.x < 60.0 and dna_label.position.y > full_hearts.size.y and dna_label.position.y + dna_label.size.y < stats_ui.get_node("DamageLabel").position.y, "The DNA counter should occupy the gap below health and above damage.")
	var catalog_ids := ["blood_clot", "cat_o_nine_tails", "contagious_shot", "crickets_body", "green_bounty", "growth_hormones", "lab_coupon", "lord_of_the_pit", "patient_zero", "proptosis", "roid_rage", "rubber_cement", "screw", "soy_milk", "spoon_bender", "steam_sale", "twenty_twenty"]
	for item_id: String in catalog_ids:
		var catalog_item := load("res://items/data/%s.tres" % item_id) as ItemData
		assert(catalog_item != null and catalog_item.icon != null, "Every active item should load its assigned HUD icon: %s." % item_id)
	assert(is_equal_approx(full_hearts.size.x, 45.0), "HUD should bind the live player and show three starting health.")
	player.stats.health = 2.0
	assert(is_equal_approx(full_hearts.size.x, 30.0), "HUD hearts should update when player health decreases.")
	player.stats.health = 3.0
	assert(is_equal_approx(full_hearts.size.x, 45.0), "HUD hearts should update when player is healed.")
	player.remove_from_group("player")
	var replacement_player := player_scene.instantiate() as Player
	get_tree().root.add_child(replacement_player)
	await get_tree().process_frame
	assert(stats_ui.get("_bound_player") == replacement_player and stats_ui.get("player_stats") == replacement_player.stats, "HUD should rebind to a replacement player instance.")
	replacement_player.free()
	player.add_to_group("player")
	stats_ui.call("_bind_player", player)
	var starting_stats := player.stats.duplicate(true) as Stats
	var adaptation_items: Array[ItemData] = []
	for item_id in ["blood_clot", "roid_rage", "screw", "cat_o_nine_tails", "growth_hormones"]:
		var adaptation := (load("res://items/data/%s.tres" % item_id) as ItemData).duplicate(true) as ItemData
		adaptation_items.append(adaptation)
		player.inventory.add_passive_item(adaptation)
	assert(player.stats.damage > starting_stats.damage and player.stats.move_speed > starting_stats.move_speed and player.stats.fire_rate < starting_stats.fire_rate and player.stats.bullet_speed > starting_stats.bullet_speed, "All five adaptation effects should apply through stat recalculation.")
	var item_icons := stats_ui.get_node("AcquiredItemIcons") as Control
	assert(item_icons.get_child_count() == 1 and (item_icons.get_child(0) as VBoxContainer).get_child_count() == 5, "Acquired item icons should stack in one right-aligned column until eight items.")
	var stat_change_popup := stats_ui.get_node("StatChangePopup") as Control
	assert(stat_change_popup.visible and not stat_change_popup.get_children().is_empty(), "A stat-changing item should show a temporary HUD delta popup.")
	var positive_stat_label := stat_change_popup.get_child(0) as Label
	assert(positive_stat_label.text.contains("+") and positive_stat_label.position.x > stats_ui.get_node("DamageLabel").position.x and positive_stat_label.get_theme_color("font_color").g > positive_stat_label.get_theme_color("font_color").r, "Positive stat deltas should appear beside the matching stat in green.")
	player.stat_evaluation.recalculate()
	for adaptation in adaptation_items:
		player.inventory.remove_passive_item(adaptation)
	assert(item_icons.get_child_count() == 0, "Removed items should leave the acquired-item HUD list.")
	assert(is_equal_approx(player.stats.damage, starting_stats.damage) and is_equal_approx(player.stats.move_speed, starting_stats.move_speed) and is_equal_approx(player.stats.fire_rate, starting_stats.fire_rate) and is_equal_approx(player.stats.bullet_speed, starting_stats.bullet_speed), "Removing adaptations should restore base stats without accumulated modifiers.")
	var icon_test_item := load("res://items/data/blood_clot.tres") as ItemData
	for icon_index in range(17):
		player.inventory.add_passive_item(icon_test_item)
	assert(item_icons.get_child_count() == 3, "The acquired-item HUD should create a new column after every eight icons.")
	assert((item_icons.get_child(0) as VBoxContainer).get_child_count() == 8 and (item_icons.get_child(1) as VBoxContainer).get_child_count() == 8 and (item_icons.get_child(2) as VBoxContainer).get_child_count() == 1, "All 17 icons should stay within three compact columns.")
	assert((item_icons.get_child(0) as Control).position.x > (item_icons.get_child(1) as Control).position.x and (item_icons.get_child(1) as Control).position.x > (item_icons.get_child(2) as Control).position.x, "Additional item columns should grow leftward toward the screen center.")
	for icon_column: VBoxContainer in item_icons.get_children():
		var global_icon_left: float = stats_ui.get_global_transform_with_canvas().origin.x + icon_column.position.x
		assert(global_icon_left >= 0.0 and global_icon_left + 12.0 <= get_viewport().get_visible_rect().size.x and icon_column.position.y + icon_column.size.y <= get_viewport().get_visible_rect().size.y, "Every acquired-item column should remain inside the viewport.")
	for icon_index in range(17):
		player.inventory.remove_passive_item(icon_test_item)
	assert(item_icons.get_child_count() == 0, "The multi-column item display should clear when its inventory items are removed.")
	var negative_stat_label := stat_change_popup.get_child(0) as Label
	assert(negative_stat_label.text.contains("-") and negative_stat_label.position.x > stats_ui.get_node("DamageLabel").position.x and negative_stat_label.get_theme_color("font_color").r > negative_stat_label.get_theme_color("font_color").g, "Negative stat deltas should appear beside the matching stat in red.")
	stats_ui.queue_free()
	await get_tree().process_frame
	var initial_player_collision_mask := player.collision_mask
	player.add_lord_of_the_pit()
	assert(player.collision_mask == 5 and player.get_collision_mask_value(1) and player.get_collision_mask_value(3) and not player.get_collision_mask_value(7), "Lord of the Pit should ignore Bush/Grass but keep walls and enable enemy collision.")
	player.remove_lord_of_the_pit()
	assert(player.collision_mask == initial_player_collision_mask, "Removing Lord of the Pit should restore the original collision mask.")
	var twenty_twenty_item := load("res://items/data/twenty_twenty.tres") as ItemData
	player.inventory.add_passive_item(twenty_twenty_item)
	var soy_milk := load("res://items/data/soy_milk.tres") as ItemData
	player.inventory.add_passive_item(soy_milk)
	var soy_damage := player.stats.damage
	var soy_fire_rate := player.stats.fire_rate
	assert(is_equal_approx(soy_damage, 0.16) and is_equal_approx(soy_fire_rate, 0.12), "Soy Milk should scale post-20/20 damage and base fire interval to 20%.")
	player.stat_evaluation.recalculate()
	assert(is_equal_approx(player.stats.damage, soy_damage) and is_equal_approx(player.stats.fire_rate, soy_fire_rate), "Repeated stat recalculation must not compound Soy Milk.")
	var weapon_source := FileAccess.get_file_as_string("res://player/systems/weapon_system.gd")
	assert(weapon_source.contains("attack_data.split_count = 3"), "Base attack should add three directions to its main projectile.")
	var active_shop_template := FileAccess.get_file_as_string("res://world/templates/gacha_room_template.tscn")
	assert(active_shop_template.contains("shop_stand.tscn") and not active_shop_template.contains("gachapon_machine.tscn"), "Active shop room should use the new stands and leave gachapon as legacy.")
	var projectile_system := player.get_node("ProjectileSystem") as ProjectileSystem
	var attack := AttackData.new()
	attack.split_count = 3
	var base_directions: Array = projectile_system.call("_build_full_attack_directions", attack)
	assert(base_directions.size() == 4, "A normal firing action should create exactly four base projectile directions.")
	assert(is_equal_approx(attack.infection_chance, 0.05), "Base infection chance should be five percent.")
	assert(is_equal_approx(EventBus.evaluate_luck_proc(0.05, 0.0, 10.0, 0.5), 0.05), "Zero luck should preserve the base infection chance.")
	assert(is_equal_approx(EventBus.evaluate_luck_proc(0.05, 10.0, 10.0, 0.5), 0.5), "Luck should improve infection chance up to its configured cap.")
	attack.infection_shot = true
	attack.damage = 2.0
	var bullet := (load("res://attacks/bullet.tscn") as PackedScene).instantiate() as Area2D
	bullet.call("setup_attack", attack)
	var bullet_hitbox := bullet.get_node("Hitbox") as Hitbox
	assert(bullet_hitbox.damage == 2.0 and bullet_hitbox.infection_power == 1, "Infected projectile must retain normal damage and also infect.")
	assert(bullet.modulate == Color.GREEN, "Infected projectile should keep its distinct green color.")
	bullet.free()
	var mutated_attack := AttackData.new()
	mutated_attack.split_count = 3
	var mutated_stats := Stats.new()
	mutated_stats.damage = 1.0
	var twenty_twenty := load("res://items/data/twenty_twenty.tres") as ItemData
	for effect in twenty_twenty.effects:
		if effect is AttackEffectData:
			effect.apply_to_attack_data(mutated_attack)
		effect.apply_to_stats(mutated_stats)
	assert(mutated_attack.split_count == 3 and mutated_attack.appended_shot_offsets.size() == 1 and is_equal_approx(mutated_stats.damage, 0.8), "20/20 should pair each of the four base paths at reduced damage.")
	for effect in twenty_twenty.effects:
		if effect is AttackEffectData:
			effect.apply_to_attack_data(mutated_attack)
	var paired_directions: Array = projectile_system.call("_build_full_attack_directions", mutated_attack)
	assert(mutated_attack.appended_shot_offsets.size() == 1 and paired_directions.size() == 8, "20/20 should add exactly one partner to each base path, even if its effect is evaluated twice.")
	for index in 4:
		assert(paired_directions[index + 4].is_equal_approx(paired_directions[index].rotated(deg_to_rad(4.0))), "Each 20/20 partner should stay paired with its base path.")
	var combined_attack := AttackData.new()
	combined_attack.split_count = 3
	for item_id in ["twenty_twenty", "crickets_body", "spoon_bender", "rubber_cement", "proptosis"]:
		var item := load("res://items/data/%s.tres" % item_id) as ItemData
		for effect in item.effects:
			if effect is AttackEffectData:
				effect.apply_to_attack_data(combined_attack)
	assert(combined_attack.split_count == 3 and combined_attack.appended_shot_offsets.size() == 1 and combined_attack.fracture_on_hit_count == 4 and combined_attack.fracture_generations == 1, "Existing mutations should compose without changing the four-way base volley or creating recursive fracture.")
	assert(combined_attack.homing_strength > 0.0 and combined_attack.bounce_count == 2 and combined_attack.proptosis_enabled, "Homing, bounce, and Proptosis modifiers should coexist.")
	assert(combined_attack.fracture_on_hit_count == 4 and combined_attack.fracture_generations == 1, "Soy Milk's stat-only effect must not multiply Cricket's Body fragments or generations.")
	var proptosis_bullet := (load("res://attacks/bullet.tscn") as PackedScene).instantiate() as Area2D
	proptosis_bullet.call("setup_attack", combined_attack)
	get_tree().current_scene.add_child(proptosis_bullet)
	await get_tree().process_frame
	var proptosis_hitbox := proptosis_bullet.get_node("Hitbox") as Hitbox
	var proptosis_sprite := proptosis_bullet.get_node("AnimatedSprite2D") as AnimatedSprite2D
	proptosis_bullet.set("distance_travelled", 0.0)
	proptosis_bullet.call("_apply_proptosis_scaling")
	assert(is_equal_approx(proptosis_hitbox.damage, 2.5), "Proptosis should start at its configured damage multiplier.")
	proptosis_bullet.set("distance_travelled", 60.0)
	proptosis_bullet.call("_apply_proptosis_scaling")
	assert(is_equal_approx(proptosis_hitbox.damage, 1.425) and is_equal_approx(proptosis_sprite.scale.x, 1.275), "Proptosis damage and size should decay by distance.")
	proptosis_bullet.call("_spawn_fracture_projectiles", Vector2.ZERO)
	var combined_fragments := _find_projectiles(load("res://attacks/bullet.gd"))
	var checked_combined_fragments := 0
	for fragment in combined_fragments:
		if fragment == proptosis_bullet:
			continue
		assert(fragment.get("homing_strength") > 0.0 and fragment.get("remaining_bounces") == 2, "Cricket fragments should inherit Spoon Bender homing and bounded Rubber Cement bounces.")
		assert(fragment.get("fracture_generations") == 0 and is_equal_approx(fragment.get("proptosis_start_progress"), 0.5), "Fragments should inherit Proptosis progress and stop recursive fracture.")
		checked_combined_fragments += 1
	assert(checked_combined_fragments == 4, "Cricket's Body should emit exactly its configured four fragments in the combined attack.")
	for fragment in combined_fragments:
		if fragment != proptosis_bullet:
			fragment.queue_free()
	proptosis_bullet.free()
	var infection_fragment_attack := AttackData.new()
	infection_fragment_attack.infection_chance = 1.0
	infection_fragment_attack.fracture_on_hit_count = 4
	infection_fragment_attack.fracture_generations = 1
	var infection_parent := (load("res://attacks/bullet.tscn") as PackedScene).instantiate() as Area2D
	infection_parent.call("setup_attack", infection_fragment_attack)
	get_tree().current_scene.add_child(infection_parent)
	await get_tree().process_frame
	var bullet_script := load("res://attacks/bullet.gd")
	var bullets_before := _find_projectiles(bullet_script).size()
	infection_parent.call("_spawn_fracture_projectiles", Vector2.ZERO)
	var child_bullets := _find_projectiles(bullet_script)
	assert(child_bullets.size() == bullets_before + 4, "Cricket's Body should spawn its configured single generation of four fragments.")
	for child_bullet in child_bullets:
		if child_bullet != infection_parent:
			assert(child_bullet.get("infection_shot") and child_bullet.get("infection_roll_resolved"), "Fragments should inherit the original infection decision without rerolling.")
	for child_bullet in child_bullets:
		if child_bullet != infection_parent:
			child_bullet.queue_free()
	infection_parent.free()
	var contagious_item := load("res://items/data/contagious_shot.tres") as ItemData
	var contagious_attack := AttackData.new()
	for effect in contagious_item.effects:
		if effect is AttackEffectData:
			effect.apply_to_attack_data(contagious_attack)
	assert(contagious_attack.infection_pierce_count == 1, "Contagious Shot should extend an infection projectile through one extra target.")

	var drop_scene := load("res://world/drop.tscn") as PackedScene
	Global.drops = 8
	player.stats.health = 2.0
	var normal_drop := drop_scene.instantiate()
	get_tree().root.add_child(normal_drop)
	normal_drop.setup(false)
	normal_drop._on_body_entered(player)
	normal_drop._on_body_entered(player)
	assert(player.stats.health == 3.0 and Global.drops == 8, "Normal drop should trade its only value for one health.")
	normal_drop.free()
	var full_health_normal_drop := drop_scene.instantiate()
	get_tree().root.add_child(full_health_normal_drop)
	full_health_normal_drop.setup(false)
	full_health_normal_drop._on_body_entered(player)
	assert(Global.drops == 9, "At full health, normal drop should grant one DNA.")
	full_health_normal_drop.free()
	Global.drops = 8

	player.stats.health = 2.0
	var infected_drop := drop_scene.instantiate()
	get_tree().root.add_child(infected_drop)
	infected_drop.setup(true)
	infected_drop._on_body_entered(player)
	assert(player.stats.health == 3.0 and Global.drops == 9, "Infected drop should heal one and convert its remaining value to DNA.")
	infected_drop.free()

	player.stats.health = 3.0
	infected_drop = drop_scene.instantiate()
	get_tree().root.add_child(infected_drop)
	infected_drop.setup(true)
	infected_drop._on_body_entered(player)
	assert(Global.drops == 11, "At full health, infected drop should grant both DNA.")
	infected_drop.free()

	var stand_scene := load("res://world/shop_stand.tscn") as PackedScene
	var stands: Array[ShopStand] = []
	for category in 3:
		var stand := stand_scene.instantiate() as ShopStand
		stand.category = category
		get_tree().root.add_child(stand)
		stands.append(stand)
		for item_id in stand.get_allowed_ids():
			var pooled_item := load("res://items/data/%s.tres" % item_id) as ItemData
			assert(pooled_item != null and not pooled_item.effects.is_empty() and not pooled_item.description.is_empty(), "Every allowlisted item must load with an effect and description: " + item_id)
			for effect in pooled_item.effects:
				assert(effect != null and effect.get_script() != null, "Every active item effect must be connected to a resource script: " + item_id)
	assert(stands[0].get_allowed_ids() == ["blood_clot", "roid_rage", "screw", "cat_o_nine_tails", "growth_hormones"], "Adaptations pool must match the five demo items exactly.")
	assert(stands[1].get_allowed_ids() == ["green_bounty", "patient_zero", "contagious_shot", "steam_sale", "lab_coupon"], "Economy/infection pool must match the five demo items exactly.")
	assert(stands[2].get_allowed_ids() == ["crickets_body", "spoon_bender", "rubber_cement", "twenty_twenty", "soy_milk", "proptosis", "lord_of_the_pit"], "Attack mutation pool must match the seven demo items exactly.")
	assert(stands[0].get_display_price() == 3, "Adaptations should start at 3 DNA.")
	assert(stands[1].get_display_price() == 5, "Economy and infection should start at 5 DNA.")
	assert(stands[2].get_display_price() == 8, "Attack mutations should start at 8 DNA.")
	Global.drops = 2
	assert(not stands[0].purchase(), "Insufficient DNA must block purchase.")
	Global.drops = 20
	assert(stands[0].purchase(), "Adaptations purchase should succeed with sufficient DNA.")
	assert(Global.shop_prices == [4, 5, 8], "A purchase should increase only its own category price.")
	Global.shop_offer_ids[1] = "green_bounty"
	Global.shop_offer_ids[2] = "spoon_bender"
	Global.drops = 100
	assert(stands[1].purchase() and stands[2].purchase(), "Economy and attack stands should both sell their own offers.")
	assert(Global.shop_prices == [4, 6, 9], "Purchases at the other stands should increment only their own prices.")
	var dna_before_floor := Global.drops
	Global.reset_shop_for_new_floor()
	assert(Global.shop_prices == [3, 5, 8], "New floor should reset independent shop prices.")
	assert(Global.drops == dna_before_floor, "New floor must preserve unspent DNA.")
	var coupon := load("res://items/data/lab_coupon.tres") as ItemData
	player.inventory.add_passive_item(coupon)
	Global.reset_shop_for_new_floor()
	assert(Global.lab_coupon_uses_remaining == 1 and stands[0].get_display_price() == 2, "Lab Coupon should discount one offer on the new floor.")
	Global.shop_prices = [3, 5, 8]
	Global.shop_price_multiplier = 0.5
	Global.lab_coupon_uses_remaining = 1
	assert(stands[0].get_display_price() == 1, "Steam Sale should be applied before a single Lab Coupon discount.")
	Global.drops = 10
	assert(stands[0].purchase() and Global.drops == 9 and Global.lab_coupon_uses_remaining == 0, "A combined discount should be charged once and consume one Lab Coupon use.")
	assert(stands[0].get_display_price() == 2, "The next offer should use the raised base price and Steam Sale without reusing the coupon.")
	Global.shop_price_multiplier = 1.0
	Global.lab_coupon_uses_remaining = 0
	var sale_runtime := ShopPriceMultiplierRuntime.new()
	sale_runtime.configure(0.5, 0)
	sale_runtime.activate()
	var balance_before_run_reset := Global.drops
	Global.reset_run_state()
	assert(Global.drops == balance_before_run_reset and Global.shop_prices == [3, 5, 8], "Run reset should preserve unspent shared currency and reset floor shop prices.")
	sale_runtime.deactivate()
	assert(is_equal_approx(Global.shop_price_multiplier, 1.0), "Run reset should not let an old item runtime modify new-run shop prices.")
	Global.drops = 12
	assert(Global.purchase_talent("power") and Global.drops == 6 and Global.get_talent_level("power") == 1, "A permanent talent should consume its rebalanced shared-currency cost and persist its level.")
	Global.drops = 11
	assert(Global.purchase_talent("vitality") and Global.drops == 0, "Permanent health talent should use the shared coin balance.")
	var progression_player := player_scene.instantiate() as Player
	get_tree().root.add_child(progression_player)
	await get_tree().process_frame
	var base_player_stats := load("res://player/player_base_stats.tres") as Stats
	assert(is_equal_approx(progression_player.stats.damage, base_player_stats.damage + 1.0), "Permanent talent bonuses should apply once when the next run's player initializes.")
	assert(is_equal_approx(progression_player.stats.max_health, base_player_stats.max_health + 1.0) and is_equal_approx(progression_player.stats.health, progression_player.stats.max_health), "New run health should start full after permanent maximum-health bonuses.")
	EventBus.player_died.connect(_capture_player_death)
	progression_player.inventory.add_passive_item(load("res://items/data/blood_clot.tres") as ItemData)
	progression_player.stats.health = 0.0
	assert(_captured_death_payloads.size() == 1 and progression_player.inventory.passive_items.is_empty(), "Death should clear temporary items and emit its summary once even when effect cleanup recalculates zero health.")
	EventBus.player_died.disconnect(_capture_player_death)
	progression_player.free()
	Global.unlocked_content["advanced_items"] = false
	Global.boss_essences = 0
	assert(not Global.can_purchase_talent("essence_armor"), "Boss Essence talent should stay locked until a boss unlock is earned.")
	EventBus.emit_boss_killed({"floor_number": 1})
	assert(Global.boss_essences == 1 and bool(Global.unlocked_content["advanced_items"]) and bool(Global.achievements.get("first_boss", false)), "Boss defeat should award an Essence, unlock its talent branch, and award the first-boss achievement.")
	assert(Global.purchase_talent("essence_armor") and Global.boss_essences == 0, "An unlocked high-tier talent should consume Boss Essence currency.")
	Global.record_floor_reached(4)
	assert(Global.can_ascend() and bool(Global.achievements.get("deep_run", false)), "A run that reaches floor four and defeats a boss should unlock ascension and the deep-run achievement.")
	assert(Global.ascend() and Global.ascension_points == 1 and Global.get_talent_level("power") == 0, "Ascension should reset talents and award points from floor depth.")
	assert(not Global.ascend(), "One run must not repeatedly grant ascension points.")
	assert(Global.purchase_ascension_damage() and Global.ascension_points == 0, "Ascension points should purchase a permanent damage upgrade.")
	Global.reset_run_state()
	var floor_one := load("res://world/floor_configurations/floor_01.tres") as FloorConfiguration
	var floor_two := load("res://world/floor_configurations/floor_02.tres") as FloorConfiguration
	var floor_three := load("res://world/floor_configurations/floor_03.tres") as FloorConfiguration
	var floor_four := load("res://world/floor_configurations/floor_04.tres") as FloorConfiguration
	assert(floor_one.room_family_id == &"family_one" and floor_two.room_family_id == &"family_one" and floor_one.has_content(4) and floor_two.has_content(4), "Floors one and two should explicitly use the configured first family.")
	assert(floor_one.boss_scene.resource_path == "res://enemies/rapper_enemy.tscn" and floor_two.boss_scene.resource_path == "res://enemies/charger_boss.tscn", "Floors one and two should explicitly register Rapper and Charger Boss.")
	assert(floor_three.room_family_id == &"family_one" and floor_four.room_family_id == &"family_one" and floor_three.boss_scene.resource_path == "res://enemies/summoner_boss.tscn" and floor_four.boss_scene.resource_path == "res://enemies/baby_plum_boss.tscn" and floor_three.has_content(4) and floor_four.has_content(4), "Floors three and four should reuse the configured room templates while keeping Summoner and Baby Plum.")
	var charger_boss := floor_two.boss_scene.instantiate() as ChargerBoss
	var summoner_boss := floor_three.boss_scene.instantiate() as SummonerBoss
	var artillery_boss := floor_four.boss_scene.instantiate() as ArtilleryBoss
	assert(charger_boss != null and summoner_boss != null and summoner_boss.max_simultaneous_minions == 3 and artillery_boss.get_pattern_directions(Vector2.RIGHT, false).size() == 3 and artillery_boss.get_pattern_directions(Vector2.RIGHT, true).size() == 3, "All new boss scenes should load with configured behavior and bounded attack patterns.")
	assert(charger_boss.roam_duration_min < 5.0 and charger_boss.roam_duration_max < 8.0, "Charger should enter its charges somewhat more often than before.")
	assert(not artillery_boss.get_pattern_directions(Vector2.RIGHT, false)[0].is_equal_approx(artillery_boss.get_pattern_directions(Vector2.RIGHT, true)[0]), "Artillery's concentrated and spread attacks should use distinct directed fans.")
	charger_boss.free()
	summoner_boss.free()
	artillery_boss.free()
	var configured_boss_room := (load("res://world/templates/boss_room_template.tscn") as PackedScene).instantiate() as Room
	get_tree().current_scene.add_child(configured_boss_room)
	configured_boss_room.set_boss_scene(floor_two.boss_scene)
	configured_boss_room.respawn_enemies()
	await get_tree().process_frame
	assert(configured_boss_room.enemies.get_child_count() == 1 and configured_boss_room.enemies.get_child(0) is ChargerBoss, "The floor's configured boss scene should replace the legacy room template's Rapper instance.")
	configured_boss_room.activate()
	var charger_runtime := configured_boss_room.enemies.get_child(0) as ChargerBoss
	charger_runtime.set_physics_process(false)
	charger_runtime.call("_enter_phase", ChargerBoss.Phase.TELEGRAPHING)
	assert(charger_runtime.get_phase_name() == &"telegraphing" and charger_runtime.sprite_2d.modulate.r > charger_runtime.sprite_2d.modulate.b, "Charger Boss should visibly telegraph its charge.")
	charger_runtime._physics_process(charger_runtime.telegraph_duration + 0.01)
	assert(charger_runtime.get_phase_name() == &"charging", "Charger Boss should charge after the warning window.")
	charger_runtime._physics_process(charger_runtime.charge_duration + 0.01)
	assert(charger_runtime.get_phase_name() == &"recovering", "Charger Boss should enter a vulnerable recovery after each bounded charge.")
	charger_runtime.die()
	var boss_coin_drop_found := false
	for child: Node in configured_boss_room.get_children():
		if child.scene_file_path == "res://world/drop.tscn" and int(child.get("drop_value")) >= 10:
			boss_coin_drop_found = true
	assert(boss_coin_drop_found, "A defeated boss should leave a physical coin pickup with its substantial reward bonus.")
	configured_boss_room.deactivate()
	configured_boss_room.queue_free()
	await get_tree().process_frame
	var summon_test_room := (load("res://world/templates/combat_room_template_01.tscn") as PackedScene).instantiate() as Room
	get_tree().current_scene.add_child(summon_test_room)
	summon_test_room.activate()
	var summoner_runtime := floor_three.boss_scene.instantiate() as SummonerBoss
	summoner_runtime.position = summon_test_room.marker_2d.position
	summon_test_room.enemies.add_child(summoner_runtime)
	await get_tree().physics_frame
	summoner_runtime.set_physics_process(false)
	for _attempt in 5:
		summoner_runtime.call("_try_summon_minion")
		await get_tree().physics_frame
	assert(summoner_runtime._minions.size() > 0 and summoner_runtime._minions.size() <= 3, "Summoner Boss should summon only at clear authored positions and respect its three-minion cap.")
	summoner_runtime.spawn_enemy_bullet(Vector2.RIGHT, summoner_runtime.get_bullet_scene(), summoner_runtime.get_bullet_color(), summoner_runtime.projectile_damage, summoner_runtime.projectile_speed)
	assert(_count_room_projectiles(summon_test_room) == 1, "Summoner Boss should use the existing room-owned projectile system for its aimed shot.")
	summoner_runtime.die()
	assert(not summoner_runtime.call("_try_summon_minion") and summoner_runtime._minions.is_empty(), "Summoner Boss must stop summoning and clear its minions on death.")
	await get_tree().process_frame
	assert(_count_room_projectiles(summon_test_room) == 0, "Summoner Boss death should clear its hostile projectiles.")
	summon_test_room.deactivate()
	summon_test_room.queue_free()
	await get_tree().process_frame
	var artillery_test_room := (load("res://world/templates/combat_room_template_01.tscn") as PackedScene).instantiate() as Room
	get_tree().current_scene.add_child(artillery_test_room)
	artillery_test_room.activate()
	var artillery_runtime := floor_four.boss_scene.instantiate() as ArtilleryBoss
	artillery_runtime.position = artillery_test_room.marker_2d.position
	artillery_test_room.enemies.add_child(artillery_runtime)
	await get_tree().physics_frame
	artillery_runtime.set_physics_process(false)
	artillery_runtime.call("_fire_attack_pattern", player)
	var artillery_projectile_count := _count_room_projectiles(artillery_test_room)
	assert(artillery_projectile_count == 3, "Artillery Boss should fire one bounded three-shot aimed fan per attack.")
	artillery_runtime.call("_fire_attack_pattern", player)
	assert(_count_room_projectiles(artillery_test_room) == 6, "Alternating artillery patterns should remain limited to three projectiles each.")
	artillery_runtime.die()
	await get_tree().process_frame
	assert(_count_room_projectiles(artillery_test_room) == 0, "Artillery Boss death should clear its hostile projectiles before the room transition.")
	artillery_test_room.deactivate()
	artillery_test_room.queue_free()
	await get_tree().process_frame
	var dungeon := (load("res://world/world_dungeon_random.tscn") as PackedScene).instantiate() as WorldDungeonRandom
	assert(dungeon.floor_configurations.size() == 4, "The active dungeon should register all four floor slots.")
	var roster := dungeon._discover_enemy_roster()
	var roster_paths: Array[String] = []
	for enemy_scene in roster:
		roster_paths.append(enemy_scene.resource_path.get_file())
		var enemy_body := enemy_scene.instantiate() as CharacterBody2D
		assert(enemy_body != null and enemy_body.get_collision_mask_value(1) and enemy_body.get_collision_mask_value(3) and enemy_body.get_collision_mask_value(7), "Selected enemy collision mask invalid for %s: %d" % [enemy_scene.resource_path, enemy_body.collision_mask if enemy_body else 0])
		enemy_body.free()
	assert(roster_paths.size() == 33 and roster_paths.has("mimic_enemy.tscn") and roster_paths.has("berserker_enemy.tscn"), "The fallback roster should include the expanded tactical enemy set.")
	assert(load("res://enemies/hopper_enemy.tscn") is PackedScene and load("res://enemies/splitter_enemy.tscn") is PackedScene and load("res://enemies/tactical_enemy.gd") is Script and load("res://enemies/pattern_boss.gd") is Script and load("res://enemies/fistula_boss.tscn") is PackedScene and load("res://enemies/mimic_enemy.tscn") is PackedScene and load("res://enemies/vis_boss.tscn") is PackedScene, "The tactical enemy and boss resources should load.")
	assert(dungeon.get_floor_configuration_index(1) == 1 and dungeon.get_floor_configuration_index(2) == 1 and dungeon.get_floor_configuration_index(3) == 2 and dungeon.get_floor_configuration_index(4) == 2 and dungeon.get_floor_configuration_index(5) == 3 and dungeon.get_floor_configuration_index(7) == 4, "Enemy and boss pools should advance in two-floor chapters.")
	Global.floor_number = 1
	Global.drops = 17
	get_tree().current_scene.add_child(dungeon)
	await get_tree().process_frame
	var floor_hud := dungeon.get_node("FloorHud") as FloorHud
	assert(floor_hud != null and FileAccess.get_file_as_string("res://project.godot").contains("run/main_scene=\"res://ui/main_menu.tscn\""), "The project should start at its menu and the generated dungeon should include the floor HUD.")
	var floor_one_configuration := dungeon.floor_configurations[0] as FloorConfiguration
	var selected_floor_boss: Room = null
	for generated_room: Room in dungeon.get("_generated_rooms"):
		if generated_room.is_boss_room():
			selected_floor_boss = generated_room
	assert(floor_one_configuration.get_enemy_pool().size() == 10 and floor_one_configuration.get_boss_pool().size() == 5 and selected_floor_boss != null and floor_one_configuration.get_boss_pool().any(func(scene: PackedScene) -> bool: return scene.resource_path == selected_floor_boss.enemies.get_child(0).scene_file_path), "The first chapter should use its configured enemy pool and randomly select one boss from its chapter pool.")
	var enemy_pool_sizes: Array[int] = []
	var boss_pool_sizes: Array[int] = []
	for configuration: FloorConfiguration in dungeon.floor_configurations:
		enemy_pool_sizes.append(configuration.get_enemy_pool().size())
		boss_pool_sizes.append(configuration.get_boss_pool().size())
	assert(enemy_pool_sizes == [10, 20, 24, 29] and boss_pool_sizes == [5, 10, 9, 10], "The four two-floor chapters should expose their intended enemy and boss pool sizes.")
	var death_screen := dungeon.get_node("DeathScreen") as CanvasLayer
	death_screen.call("_on_player_died", {"floor_number": 1})
	var balance_label := death_screen.get_node("ProgressionScreen/CurrencyBalance") as Label
	var talent_map := death_screen.get_node("ProgressionScreen/TalentMapCanvas")
	assert(death_screen.visible and balance_label.text.contains("COINS 17") and Global.is_talent_revealed("power") and not Global.is_talent_revealed("damage_edge"), "The progression view should start centered on the source node and current currencies.")
	death_screen.call("_on_purchase_pressed")
	assert(Global.is_talent_revealed("damage_edge") and Global.is_talent_revealed("vitality") and Global.is_talent_revealed("mobility") and Global.is_talent_revealed("volley") and not Global.is_talent_revealed("power_mastery"), "Buying the source node should reveal all four radial branches and keep later nodes hidden.")
	Global.drops = 100
	talent_map.selected_id = "damage_edge"
	death_screen.call("_on_purchase_pressed")
	assert(Global.is_talent_revealed("power_mastery") and Global.is_talent_revealed("precision") and not Global.is_talent_revealed("power_endurance"), "Buying a branch node should reveal its descendants without revealing deeper tiers early.")
	talent_map.selected_id = "power_mastery"
	death_screen.call("_on_purchase_pressed")
	assert(Global.is_talent_revealed("power_endurance") and not Global.can_purchase_talent("power_endurance"), "A hybrid node should reveal from its branch while remaining purchase-locked until its second path is met.")
	assert(Global.get_talent_level("power_mastery") == 1, "A multi-level node should remain at its first purchased level while revealing descendants.")
	Global.drops = 100
	death_screen.call("_on_purchase_pressed")
	assert(Global.get_talent_level("power_mastery") == 2, "A multi-level node should remain purchasable after revealing its descendants.")
	Global.drops = 100
	talent_map.selected_id = "volley"
	death_screen.call("_on_purchase_pressed")
	talent_map.selected_id = "volley_damage"
	death_screen.call("_on_purchase_pressed")
	Global.drops = 100
	assert(Global.can_purchase_talent("power_endurance"), "A hybrid node should become buyable after both existing branches meet its requirements.")
	assert(death_screen.get_node("ProgressionScreen/MapViewButtons") is HBoxContainer and death_screen.get_node("ProgressionScreen/TalentInfoPanel") is PanelContainer, "The map should expose recenter/overview controls and a separate selected-node information panel.")
	Global.drops = 17
	Global.purchased_talents.clear()
	Global._save_progression()
	death_screen.call("_refresh_tree")
	assert(death_screen.get_node("ProgressionScreen/ProgressionActions/RestartButton") is Button and death_screen.get_node("ProgressionScreen/ProgressionActions/MainMenuButton") is Button, "The progression map should keep small replay and exit actions at the bottom.")
	get_tree().paused = false
	Global.is_dead = false
	death_screen.hide()
	floor_hud._process(0.1)
	assert(floor_hud.get_node_or_null("FloorHudScreen/FloorLabel") == null, "The floor number should not be shown during normal gameplay.")
	var minimap := floor_hud.get_node("FloorHudScreen/FloorMiniMap") as FloorMiniMap
	assert(minimap.position.y == 6.0 and minimap.position.x > get_viewport().get_visible_rect().size.x * 0.5, "The minimap should sit in the upper-right corner.")
	var initial_map_data := dungeon.get_minimap_room_data()
	assert(initial_map_data.size() >= 5 and initial_map_data.size() <= 8, "Each floor should generate between five and eight rooms including preparation and boss rooms.")
	assert(initial_map_data.size() - 2 >= 3 and initial_map_data.size() - 2 <= 6, "Each floor should contain three to six combat rooms.")
	assert(bool(initial_map_data[0]["current"]) and bool(initial_map_data[0]["visited"]), "The preparation room should be the visited starting room.")
	var graph_positions: Dictionary = {}
	var visible_room_count := 0
	var graph_edge_count := 0
	for state in initial_map_data:
		var grid_position: Vector2i = state["position"]
		assert(not graph_positions.has(grid_position), "Generated floor rooms must occupy unique grid cells.")
		graph_positions[grid_position] = state
	for state in initial_map_data:
		if bool(state["visible"]):
			visible_room_count += 1
		var neighbors: Array = state["neighbors"]
		graph_edge_count += neighbors.size()
		for neighbor in neighbors:
			assert(graph_positions.has(neighbor), "Every generated door link should lead to a room in the floor graph.")
		if not bool(state["visited"]):
			assert(int(state["type"]) == -1, "Unvisited rooms should not disclose their room type on the minimap.")
	var start_neighbors: Array = initial_map_data[0]["neighbors"]
	var boss_neighbors: Array = initial_map_data.back()["neighbors"]
	assert(visible_room_count == 1 + start_neighbors.size(), "The unexplored minimap should reveal only the starting room and its directly connected neighbors.")
	assert(graph_edge_count >= 2 * (initial_map_data.size() - 1), "The generated floor should remain connected while allowing adjacent branches to link directly.")
	assert(boss_neighbors.size() >= 1, "The boss room should remain connected even when another route reaches a neighboring cell.")
	for first_index in range(initial_map_data.size() - 1):
		var first_position: Vector2i = initial_map_data[first_index]["position"]
		var first_neighbors: Array = initial_map_data[first_index]["neighbors"]
		for second_index in range(first_index + 1, initial_map_data.size()):
			var second_position: Vector2i = initial_map_data[second_index]["position"]
			if absi(first_position.x - second_position.x) + absi(first_position.y - second_position.y) == 1:
				assert(first_neighbors.has(second_position), "Any side-by-side rooms, including the boss, should have a direct connecting door.")
	for room_index in dungeon._generated_rooms.size():
		var graph_room: Room = dungeon._generated_rooms[room_index]
		var expected_neighbors: Array = initial_map_data[room_index]["neighbors"]
		var connected_door_count := 0
		for door: Door in graph_room.doors:
			if not door.has_destination():
				assert(not door.enabled, "An exit without a destination should stay closed.")
				continue
			connected_door_count += 1
			var destination := dungeon.get_node_or_null(door.tp_position) as Room
			assert(destination != null, "Every openable room door should point to a generated room.")
			var reciprocal_found := false
			for reciprocal: Door in destination.doors:
				if reciprocal.tp_position == graph_room.name:
					reciprocal_found = true
			assert(reciprocal_found, "Every room connection should have a reciprocal door in the destination.")
		assert(connected_door_count == expected_neighbors.size(), "Each room should connect exactly the neighbors represented in the minimap.")
	var horizontal_room_a := (load("res://world/room.tscn") as PackedScene).instantiate() as Room
	var horizontal_room_b := (load("res://world/room.tscn") as PackedScene).instantiate() as Room
	horizontal_room_a.name = "DoorSmokeA"
	horizontal_room_b.name = "DoorSmokeB"
	horizontal_room_a.combat_room = false
	horizontal_room_b.combat_room = false
	horizontal_room_a.position = Vector2(-800.0, -600.0)
	horizontal_room_b.position = horizontal_room_a.position + Vector2(352.0, 0.0)
	dungeon.add_child(horizontal_room_a)
	dungeon.add_child(horizontal_room_b)
	var horizontal_door_a := horizontal_room_a.get_door_in_direction(Vector2i.RIGHT)
	var horizontal_door_b := horizontal_room_b.get_door_in_direction(Vector2i.LEFT)
	horizontal_door_a.tp_position = horizontal_room_b.name
	horizontal_door_b.tp_position = horizontal_room_a.name
	horizontal_door_a.open()
	horizontal_door_b.open()
	dungeon._generated_rooms[0].deactivate()
	horizontal_room_a.activate()
	var door_test_player := dungeon.get_node("Player") as Player
	Global.recently_moved = false
	horizontal_door_a._on_area_2d_body_entered(door_test_player)
	assert(not horizontal_room_a.active and horizontal_room_b.active, "Horizontal door entry should activate the destination room.")
	assert(door_test_player.global_position.distance_to(horizontal_door_b.global_position) >= 15.0 and door_test_player.global_position.distance_to(horizontal_door_b.global_position) <= 30.0, "Horizontal door spawn should be safely inside but close to the destination doorway.")
	assert(door_test_player.is_invulnerable(), "Entering a room should grant brief invulnerability against nearby enemies.")
	door_test_player.set_physics_process(false)
	door_test_player.global_position = horizontal_door_b.global_position
	door_test_player.velocity = Vector2.LEFT * 100.0
	horizontal_door_b._on_area_2d_body_entered(door_test_player)
	await get_tree().create_timer(0.5).timeout
	assert(horizontal_room_a.active and not horizontal_room_b.active, "A player held inside a door area while blocked should transition when the cooldown clears and movement points outward.")
	door_test_player.set_physics_process(true)
	await get_tree().create_timer(0.5).timeout
	horizontal_room_b.deactivate()
	horizontal_room_a.queue_free()
	horizontal_room_b.queue_free()
	dungeon._generated_rooms[0].activate()
	door_test_player.global_position = dungeon._generated_rooms[0].get_room_center_position()
	await get_tree().process_frame
	dungeon._activate_room(dungeon._generated_rooms[1])
	var advanced_map_data := dungeon.get_minimap_room_data()
	assert(bool(advanced_map_data[1]["current"]) and bool(advanced_map_data[1]["visited"]) and bool(advanced_map_data[0]["visible"]), "Entering a neighboring room should update the current marker and retain discovered rooms.")
	dungeon._activate_room(dungeon._generated_rooms[0])
	var map_boss_room: Room = dungeon._generated_rooms.back() as Room
	dungeon._activate_room(map_boss_room)
	floor_hud._process(0.1)
	var map_boss := map_boss_room.enemies.get_child(0) as EnemyBase
	assert(floor_hud.get_node("FloorHudScreen/BossHealthBar").visible and floor_hud.get_node("FloorHudScreen/BossName").text == floor_hud.call("_get_boss_name", map_boss), "The active boss room should display the selected pooled boss health bar and name.")
	var boss_health_before := map_boss.stats.health
	map_boss.stats.health -= 1.0
	assert((floor_hud.get_node("FloorHudScreen/BossHealthBar") as ProgressBar).value == boss_health_before - 1.0, "The boss health bar should follow the boss Stats signal.")
	dungeon._activate_room(dungeon._generated_rooms[0])
	floor_hud._process(0.1)
	assert(not (floor_hud.get_node("FloorHudScreen/BossHealthBar") as ProgressBar).visible, "The boss health bar should hide outside the boss room.")
	var pause_menu := dungeon.get_node("Pauser/PauseMenu") as PauseMenu
	pause_menu.set_floor_number(Global.floor_number)
	assert(pause_menu.get_node("CenterContainer/Panel/Margin/VBox/Title").text == "PAUSED · FLOOR 1", "The floor number should be visible in the pause menu.")
	var master_bus := AudioServer.get_bus_index("Master")
	var original_master_volume := AudioServer.get_bus_volume_db(master_bus)
	assert(original_master_volume <= -9.0, "The default master volume should be reduced from the original full setting.")
	pause_menu.call("_set_master_volume", 0.4)
	assert(is_equal_approx(AudioServer.get_bus_volume_db(master_bus), linear_to_db(0.4)), "Pause options should adjust master volume.")
	pause_menu.call("_set_master_volume", db_to_linear(original_master_volume))
	pause_menu.show()
	get_tree().paused = true
	pause_menu.get_node("CenterContainer/Panel/Margin/VBox/ContinueButton").emit_signal("pressed")
	assert(not get_tree().paused and not pause_menu.visible, "Continue should close the pause panel and resume gameplay.")
	var persistent_player := dungeon.get_node("Player") as Player
	assert(persistent_player != null, "The active run should have a player before floor-cycle tests.")
	var persistence_item := (load("res://items/data/blood_clot.tres") as ItemData).duplicate(true) as ItemData
	persistent_player.inventory.add_passive_item(persistence_item)
	persistent_player.stats.health = 2.0
	var persistent_damage := persistent_player.stats.damage
	var persistent_inventory_size := persistent_player.inventory.passive_items.size()
	var run_generation := Global.run_state_generation
	for next_depth in range(2, 10):
		var previous_rooms: Array[Room] = dungeon._generated_rooms.duplicate()
		assert(dungeon.advance_to_next_floor() and Global.floor_number == next_depth and Global.drops == 17, "Floor depth %d should advance while retaining DNA." % next_depth)
		await get_tree().process_frame
		await get_tree().process_frame
		for previous_room in previous_rooms:
			assert(not is_instance_valid(previous_room) or not previous_room.active, "Previous floor rooms should be deactivated and removed during transition.")
		var config_index := dungeon.get_floor_configuration_index(next_depth)
		var stage_boss_pool: Array[PackedScene] = (dungeon.floor_configurations[config_index - 1] as FloorConfiguration).get_boss_pool()
		var selected_boss_path: String = str(dungeon._generated_rooms.back().enemies.get_child(0).scene_file_path)
		var selected_boss_is_valid: bool = false
		for boss_scene: PackedScene in stage_boss_pool:
			if boss_scene.resource_path == selected_boss_path:
				selected_boss_is_valid = true
		assert(dungeon._generated_rooms.size() >= 5 and dungeon._generated_rooms.size() <= 8 and selected_boss_is_valid, "Depth %d should generate five to eight rooms and select from two-floor chapter %d's boss pool." % [next_depth, config_index])
		assert(dungeon._generated_rooms[0].name.begins_with("Floor_%02d_" % next_depth), "Generated room identity should show actual floor depth, not the cycle slot.")
		if next_depth == 5:
			assert(dungeon.get_node("Player") == persistent_player and persistent_player.inventory.passive_items.size() == persistent_inventory_size and persistent_player.inventory.has_passive_item(persistence_item), "Floor four to five must preserve the player instance and inventory.")
			assert(is_equal_approx(persistent_player.stats.damage, persistent_damage) and is_equal_approx(persistent_player.stats.health, 2.0) and Global.run_state_generation == run_generation, "Floor four to five must preserve player stats, health and run generation without resetting the run.")
			assert(Global.shop_prices == [3, 5, 8], "A new cycle should reset only per-floor shop prices.")
	dungeon.queue_free()
	await get_tree().process_frame
	Global.floor_number = 2
	Global.difficulty_level = 2
	var infection_test_enemy := (load("res://enemies/bat_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	get_tree().root.add_child(infection_test_enemy)
	await get_tree().process_frame
	var uninfected_speed := infection_test_enemy.speed
	var uninfected_health := infection_test_enemy.stats.health
	infection_test_enemy.infect()
	var infected_speed := infection_test_enemy.speed
	infection_test_enemy.infect()
	assert(infection_test_enemy.infected and is_equal_approx(infected_speed, uninfected_speed * 1.5) and is_equal_approx(infection_test_enemy.speed, infected_speed), "Infection should increase effective speed once without compounding on repeated calls.")
	assert(is_equal_approx(infection_test_enemy.stats.health, uninfected_health) and infection_test_enemy.modulate.g > infection_test_enemy.modulate.r, "Infection should preserve health and apply visible green feedback.")
	infection_test_enemy.free()
	var host_enemy := (load("res://enemies/host_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	get_tree().root.add_child(host_enemy)
	await get_tree().process_frame
	host_enemy.infect()
	host_enemy.call("toggle_state")
	assert(host_enemy.infected and host_enemy.modulate.g > 0.1, "Host state changes should retain a visible infection tint.")
	host_enemy.free()
	var spawn_test_rooms: Array[Room] = []
	var spawn_shape := CircleShape2D.new()
	spawn_shape.radius = 7.0
	for template_index in 5:
		var template_path := "res://world/templates/combat_room_template_%02d.tscn" % (template_index + 1)
		var spawn_test_room := (load(template_path) as PackedScene).instantiate() as Room
		spawn_test_room.position = Vector2(template_index * 400, 0)
		get_tree().root.add_child(spawn_test_room)
		await get_tree().physics_frame
		assert(spawn_test_room.get_spawn_point_positions().size() == 5, "Only the five Marker2D nodes, not Bush/Grass obstacles, should be enemy spawn points: " + template_path)
		for spawn_position in spawn_test_room.get_spawn_point_positions():
			var spawn_query := PhysicsShapeQueryParameters2D.new()
			spawn_query.shape = spawn_shape
			spawn_query.transform = Transform2D(0.0, spawn_test_room.to_global(spawn_position))
			spawn_query.collision_mask = 69
			spawn_query.collide_with_bodies = true
			assert(spawn_test_room.get_world_2d().direct_space_state.intersect_shape(spawn_query, 8).is_empty(), "Enemy spawn markers should not overlap walls or Bush/Grass obstacles: " + template_path)
		spawn_test_rooms.append(spawn_test_room)
	var collision_test_room := spawn_test_rooms[1]
	collision_test_room.reparent(get_tree().current_scene, true)
	collision_test_room.activate()
	var grass := (load("res://world/grass.tscn") as PackedScene).instantiate()
	get_tree().current_scene.add_child(grass)
	await get_tree().physics_frame
	var grass_blocker := grass.get_node("Blocker") as StaticBody2D
	var grass_hurtbox := grass.get_node("Hurtbox") as Hurtbox
	var enemy_tear_scene := load("res://attacks/bullet.tscn") as PackedScene
	var enemy_tear := enemy_tear_scene.instantiate() as Area2D
	enemy_tear.set("enemy_shot", true)
	assert(grass_blocker.collision_layer == 64 and (enemy_tear.collision_mask & 64) != 0, "Grass should be a physical obstacle included in enemy tear collision masks.")
	var enemy_grass_hit := Hitbox.new()
	enemy_grass_hit.source_faction = "enemy"
	grass.call("_on_hurt", enemy_grass_hit)
	assert(not grass.is_queued_for_deletion(), "Enemy hits must not destroy grass.")
	var player_grass_hit := Hitbox.new()
	player_grass_hit.source_faction = "player"
	grass.call("_on_hurt", player_grass_hit)
	assert(grass.is_queued_for_deletion(), "Player hits should destroy grass.")
	grass.queue_free()
	enemy_tear.free()
	enemy_grass_hit.free()
	player_grass_hit.free()
	var death_test_room := (load("res://world/templates/combat_room_template_01.tscn") as PackedScene).instantiate() as Room
	death_test_room.position = Vector2(700.0, -350.0)
	get_tree().current_scene.add_child(death_test_room)
	await get_tree().process_frame
	death_test_room.activate()
	var globin_death_test := (load("res://enemies/globin_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	death_test_room.get_node("Enemies").add_child(globin_death_test)
	var bat_death_test := (load("res://enemies/bat_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	death_test_room.get_node("Enemies").add_child(bat_death_test)
	await get_tree().process_frame
	var lethal_player_hit := Hitbox.new()
	lethal_player_hit.damage = 10.0
	lethal_player_hit.source_faction = "player"
	lethal_player_hit.source_is_projectile = true
	var globin_world_position := globin_death_test.global_position
	globin_death_test.hurtbox.hurt.emit(lethal_player_hit)
	bat_death_test.hurtbox.hurt.emit(lethal_player_hit)
	await get_tree().process_frame
	var death_test_drops := 0
	var death_test_drop_value := 0
	for child in death_test_room.get_children():
		if child.scene_file_path == "res://world/drop.tscn":
			death_test_drops += 1
			death_test_drop_value += int(child.get("drop_value"))
	assert(death_test_drops == 2 and death_test_drop_value >= 4, "Globin and Bat deaths should each produce their improved minimum two-coin pickup.")
	assert(death_test_room.enemies.get_child_count() == 1 and death_test_room.enemies.get_child(0).scene_file_path == "res://enemies/nerd_enemy.tscn", "The black Globin intentionally transforms into a Nerd on death, so the room correctly remains uncleared.")
	var transformed_nerd := death_test_room.enemies.get_child(0) as EnemyBase
	assert(transformed_nerd.global_position.is_equal_approx(globin_world_position), "Globin's transformed Nerd should stay at the Globin's world position in an offset room.")
	assert(transformed_nerd.is_spawn_invulnerable(), "The enemy spawned by Globin should receive a short spawn-invulnerability window.")
	await get_tree().create_timer(0.7).timeout
	assert(not transformed_nerd.is_spawn_invulnerable(), "Spawn invulnerability should expire so the transformed enemy can be defeated normally.")
	transformed_nerd.hurtbox.hurt.emit(lethal_player_hit)
	await get_tree().process_frame
	death_test_room.call("_process", 0.0)
	assert(death_test_room._room_cleared_emitted, "The room should recognize the transformed Nerd's death immediately, before queue_free flushes.")
	await get_tree().process_frame
	assert(death_test_room.enemies.get_child_count() == 0, "The defeated transformed Nerd should leave the room tree after its death frame.")
	await get_tree().create_timer(0.8).timeout
	lethal_player_hit.free()
	death_test_room.queue_free()
	await get_tree().process_frame
	var killed_enemy := (load("res://enemies/bat_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	killed_enemy.position = Vector2.ZERO
	collision_test_room.get_node("Enemies").add_child(killed_enemy)
	var room_projectile := (load("res://attacks/bullet.tscn") as PackedScene).instantiate() as Area2D
	room_projectile.call("setup_attack", AttackData.new())
	collision_test_room.add_room_projectile(room_projectile, Vector2(176, 108))
	var second_room := (load("res://world/templates/combat_room_template_01.tscn") as PackedScene).instantiate() as Room
	second_room.position = collision_test_room.position + Vector2(1.0, 0.0)
	get_tree().current_scene.add_child(second_room)
	second_room.activate()
	var second_room_enemy := (load("res://enemies/bat_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	second_room.get_node("Enemies").add_child(second_room_enemy)
	var same_room_target := (load("res://enemies/bat_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	same_room_target.position = Vector2(45.0, 0.0)
	collision_test_room.get_node("Enemies").add_child(same_room_target)
	await get_tree().process_frame
	var patient_zero_runtime := PatientZeroRuntime.new()
	patient_zero_runtime.configure(player, 120.0, 1.0, 0.0, 1.0)
	patient_zero_runtime.activate()
	var second_room_health := second_room_enemy.stats.health
	room_projectile.call("_on_hitbox_area_entered", second_room_enemy.get_node("Hurtbox"))
	assert(is_equal_approx(second_room_enemy.stats.health, second_room_health), "A projectile must not damage an enemy owned by another room.")
	killed_enemy.infect()
	killed_enemy.die()
	var physical_drop_count := 0
	var room_drop: Area2D = null
	for room_child in collision_test_room.get_children():
		if room_child.scene_file_path == "res://world/drop.tscn":
			physical_drop_count += 1
			room_drop = room_child as Area2D
	assert(physical_drop_count == 1 and room_drop != null and int(room_drop.get("drop_value")) == 6, "Green Bounty and the baseline enemy payout should combine into one infected physical drop. count=%d value=%s" % [physical_drop_count, str(room_drop.get("drop_value") if room_drop != null else -1)])
	assert(same_room_target.infected and not second_room_enemy.infected, "Patient Zero should select only an eligible uninfected target in the source room, even when another-room enemy is closer.")
	patient_zero_runtime.call("_on_enemy_killed", {"infected": true, "position": killed_enemy.global_position, "room": collision_test_room})
	assert(same_room_target.infected and not second_room_enemy.infected, "Repeated infection propagation should not infect the same enemy twice or cross room boundaries.")
	var dna_before_bounty_pickup := Global.drops
	player.stats.health = player.stats.max_health - 1.0
	room_drop._on_body_entered(player)
	assert(player.stats.health == player.stats.max_health and Global.drops == dna_before_bounty_pickup + 5, "The improved infected bounty should heal first and convert the remainder to DNA.")
	patient_zero_runtime.deactivate()
	room_projectile.set("MAX_LIFETIME", 0.05)
	room_projectile.call("_physics_process", 0.06)
	assert(room_projectile.is_queued_for_deletion(), "A projectile with no travel direction should still expire by lifetime.")
	collision_test_room.deactivate()
	assert(room_projectile.is_queued_for_deletion(), "Leaving a room should clear projectiles owned by that room.")
	assert(room_drop.get_parent() == collision_test_room, "Drops should remain owned by their room and be freed with its lifecycle.")
	second_room.deactivate()
	var lifecycle_room_a := (load("res://world/templates/combat_room_template_01.tscn") as PackedScene).instantiate() as Room
	var lifecycle_room_b := (load("res://world/templates/combat_room_template_01.tscn") as PackedScene).instantiate() as Room
	get_tree().current_scene.add_child(lifecycle_room_a)
	get_tree().current_scene.add_child(lifecycle_room_b)
	await get_tree().process_frame
	lifecycle_room_a.activate()
	assert(Room.find_active_room(get_tree().current_scene) == lifecycle_room_a, "Active room lookup should use the current scene's registered rooms.")
	var remote_attack := AttackData.new()
	remote_attack.weapon_type = "remote_orb"
	remote_attack.direction = Vector2.RIGHT
	projectile_system.spawn_projectile(remote_attack, player.BULLET, lifecycle_room_a.marker_2d.global_position)
	var original_remote := _find_room_child_by_script(lifecycle_room_a, "res://attacks/remote_orb.gd")
	assert(original_remote != null and _count_room_children_by_script(lifecycle_room_a, "res://attacks/remote_orb.gd") == 1, "RemoteOrb should be created in the active owning room.")
	projectile_system.spawn_projectile(remote_attack, player.BULLET, lifecycle_room_a.marker_2d.global_position)
	assert(_find_room_child_by_script(lifecycle_room_a, "res://attacks/remote_orb.gd") == original_remote, "RemoteOrb should be reused while it remains in the same active room.")
	var blade_attack := AttackData.new()
	blade_attack.weapon_type = "returning_blade"
	blade_attack.direction = Vector2.RIGHT
	projectile_system.spawn_projectile(blade_attack, player.BULLET, lifecycle_room_a.marker_2d.global_position)
	var room_blade := _find_room_child_by_script(lifecycle_room_a, "res://attacks/returning_blade.gd")
	assert(room_blade != null, "ReturningBlade should be owned by the active room.")
	lifecycle_room_a.deactivate()
	assert(is_instance_valid(original_remote) and original_remote.is_queued_for_deletion(), "Room transition should queue the old RemoteOrb for deletion immediately.")
	assert(is_instance_valid(room_blade) and room_blade.is_queued_for_deletion(), "Room transition should queue ReturningBlade before it can follow the player into another room.")
	lifecycle_room_b.activate()
	projectile_system.spawn_projectile(remote_attack, player.BULLET, lifecycle_room_b.marker_2d.global_position)
	var replacement_remote := _find_room_child_by_script(lifecycle_room_b, "res://attacks/remote_orb.gd")
	assert(replacement_remote != null and replacement_remote != original_remote and _count_room_children_by_script(lifecycle_room_b, "res://attacks/remote_orb.gd") == 1, "A new room should create its own RemoteOrb even while the old orb awaits deletion.")
	var beam_room_enemy := (load("res://enemies/globin_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	var other_room_enemy := (load("res://enemies/bat_enemy.tscn") as PackedScene).instantiate() as EnemyBase
	lifecycle_room_b.enemies.add_child(beam_room_enemy)
	lifecycle_room_a.enemies.add_child(other_room_enemy)
	await get_tree().process_frame
	var beam_attack := AttackData.new()
	beam_attack.weapon_type = "segmented_beam"
	beam_attack.direction = Vector2.RIGHT
	beam_attack.beam_segment_count = 1
	beam_attack.beam_segment_duration = 0.05
	projectile_system.spawn_projectile(beam_attack, player.BULLET, lifecycle_room_b.marker_2d.global_position)
	var beam_segment := _find_room_child_by_script(lifecycle_room_b, "res://attacks/beam_segment.gd")
	assert(beam_segment != null, "Segmented beam should add its configured segment to the room.")
	var beam_candidates: Array = beam_segment.call("_get_enemy_candidates", get_tree().current_scene)
	assert(beam_candidates.has(beam_room_enemy) and not beam_candidates.has(other_room_enemy), "Beam explosion candidates should be limited to enemies in the owning room.")
	beam_room_enemy.queue_free()
	other_room_enemy.queue_free()
	await get_tree().process_frame
	await get_tree().create_timer(0.12).timeout
	assert(not is_instance_valid(beam_segment) or beam_segment.is_queued_for_deletion(), "BeamSegment should expire after its configured in-tree duration.")
	lifecycle_room_b.deactivate()
	assert(is_instance_valid(replacement_remote) and replacement_remote.is_queued_for_deletion(), "Deactivating the new room should clean its RemoteOrb.")
	lifecycle_room_a.queue_free()
	lifecycle_room_b.queue_free()
	await get_tree().process_frame
	for spawn_test_room in spawn_test_rooms:
		spawn_test_room.queue_free()
	second_room.queue_free()
	await get_tree().process_frame
	for stand in stands:
		stand.free()
	Global.drops = int(progression_snapshot["drops"])
	Global.boss_essences = int(progression_snapshot["boss_essences"])
	Global.purchased_talents = progression_snapshot["purchased_talents"]
	Global.unlocked_content = progression_snapshot["unlocked_content"]
	Global.achievements = progression_snapshot["achievements"]
	Global.ascension_count = int(progression_snapshot["ascension_count"])
	Global.ascension_points = int(progression_snapshot["ascension_points"])
	Global.ascension_upgrades = progression_snapshot["ascension_upgrades"]
	Global.run_stats = progression_snapshot["run_stats"]
	Global.lifetime_stats = progression_snapshot["lifetime_stats"]
	Global._save_progression()
	player.hurt_audio_stream_player.stop()
	player.free()

	print("demo_economy_smoke_test: PASS")
	get_tree().quit(0)

func _find_projectiles(bullet_script: Script) -> Array[Node]:
	var projectiles: Array[Node] = []
	for node in get_tree().current_scene.find_children("*", "Area2D", true, false):
		if node.get_script() == bullet_script:
			projectiles.append(node)
	return projectiles

func _count_room_projectiles(room: Room) -> int:
	var count := 0
	for projectile in get_tree().get_nodes_in_group("room_projectiles"):
		if projectile != null and is_instance_valid(projectile) and int(projectile.get_meta("room_instance_id", -1)) == room.get_instance_id():
			count += 1
	return count

func _find_room_child_by_script(room: Room, script_path: String) -> Node:
	for child: Node in room.get_children():
		var child_script := child.get_script() as Script
		if child_script != null and child_script.resource_path == script_path:
			return child
	return null

func _count_room_children_by_script(room: Room, script_path: String) -> int:
	var count := 0
	for child: Node in room.get_children():
		var child_script := child.get_script() as Script
		if child_script != null and child_script.resource_path == script_path:
			count += 1
	return count

func _capture_player_death(payload: Dictionary) -> void:
	_captured_death_payloads.append(payload)
