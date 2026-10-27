extends Node2D

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	draw_arc(Vector2.ZERO, 16.0, 0.0, TAU, 48, Color(0.18, 0.48, 1.0, 0.88), 2.4, true)
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 48, Color(0.42, 0.68, 1.0, 0.5), 1.2, true)
