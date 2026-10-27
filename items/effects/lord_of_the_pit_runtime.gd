extends ReactiveEffectInstance
class_name LordOfThePitRuntime

var _player: Player

func configure(player: Player) -> void:
	_player = player

func activate() -> void:
	if _player != null and is_instance_valid(_player):
		_player.add_lord_of_the_pit()

func deactivate() -> void:
	if _player != null and is_instance_valid(_player):
		_player.remove_lord_of_the_pit()
