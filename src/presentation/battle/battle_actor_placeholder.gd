class_name BattleActorPlaceholder
extends Node2D

@export var body_color := Color("55d6be")


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 42.0, body_color)
	draw_circle(Vector2(-13.0, -8.0), 5.0, Color.WHITE)
	draw_circle(Vector2(13.0, -8.0), 5.0, Color.WHITE)
	draw_line(Vector2(-18, 18), Vector2(18, 18), Color("10273d"), 4.0)
