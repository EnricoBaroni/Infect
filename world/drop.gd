extends Area2D

var infected_drop := false
var drop_value := 1
var _collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

	$Timer.timeout.connect(queue_free)
	$AnimationPlayer.play("blink")

func setup(is_infected: bool, bonus_value: int = 0) -> void:
	infected_drop = is_infected
	drop_value = (2 if infected_drop else 1) + maxi(0, bonus_value)

	if infected_drop:
		$Sprite2D.frame = 2
	else:
		$Sprite2D.frame = 0

func _on_body_entered(body: Node2D) -> void:
<<<<<<< Updated upstream
	if body.name != "Player":
=======
	if _collected:
		return
	if not body.is_in_group("player"):
>>>>>>> Stashed changes
		return
	_collected = true

	var value_remaining := drop_value
	var player := body as Player
	if player != null and player.stats != null and player.stats.health < player.stats.max_health:
		player.stats.health = minf(player.stats.max_health, player.stats.health + 1.0)
		value_remaining -= 1
	Global.drops += value_remaining

<<<<<<< Updated upstream
=======
	EventBus.emit_drop_collected({
		"drop": self,
		"infected": infected_drop,
		"value": drop_value,
		"healed": value_remaining < drop_value,
		"money_value": value_remaining,
		"player": body,
		"position": global_position
	})

>>>>>>> Stashed changes
	queue_free()
