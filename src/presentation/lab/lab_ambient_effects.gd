class_name LabAmbientEffects
extends Node2D

var _elapsed := 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	queue_redraw()


func _draw() -> void:
	var pulse := (sin(_elapsed * 2.4) + 1.0) * 0.5
	var soft_alpha := lerpf(0.08, 0.20, pulse)
	var strong_alpha := lerpf(0.22, 0.48, pulse)
	draw_circle(Vector2(800.0, 118.0), 48.0, Color(0.20, 0.95, 1.0, soft_alpha))
	draw_circle(Vector2(800.0, 450.0), 54.0, Color(0.20, 0.88, 1.0, soft_alpha * 0.7))
	draw_rect(Rect2(572.0, 574.0, 20.0, 116.0), Color(0.67, 0.34, 1.0, strong_alpha), true)
	draw_rect(Rect2(1008.0, 574.0, 20.0, 116.0), Color(1.0, 0.55, 0.18, strong_alpha), true)
	for position in [Vector2(715, 405), Vector2(885, 405), Vector2(715, 495), Vector2(885, 495)]:
		draw_circle(position, 7.0 + pulse * 2.0, Color(0.20, 0.95, 1.0, strong_alpha))
