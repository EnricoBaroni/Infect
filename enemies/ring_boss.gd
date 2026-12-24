extends ArtilleryBoss

class_name RingBoss

var _ring_rotation := 0

func get_pattern_directions(base_direction: Vector2, spread_pattern: bool) -> Array[Vector2]:
	if not spread_pattern:
		return super.get_pattern_directions(base_direction, false)
	var directions: Array[Vector2] = []
	var offset := deg_to_rad(float(_ring_rotation * 9))
	_ring_rotation = (_ring_rotation + 1) % 4
	for index in 8:
		directions.append(Vector2.RIGHT.rotated(offset + TAU * float(index) / 8.0))
	return directions

func get_bullet_color() -> Color:
	return Color("#bd65e6")
