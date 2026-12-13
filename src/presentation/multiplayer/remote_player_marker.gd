class_name RemotePlayerMarker
extends Node2D

var stable_player_id: StringName
var target_position := Vector2.ZERO


func configure(player_id: StringName, initial_position: Vector2) -> void:
	stable_player_id = player_id
	global_position = initial_position
	target_position = initial_position
	queue_redraw()


func update_presence(scene_path: String, position: Vector2, local_scene_path: String) -> void:
	visible = scene_path == local_scene_path
	if visible:
		target_position = position


func _process(delta: float) -> void:
	global_position = global_position.lerp(target_position, minf(delta * 10.0, 1.0))


func _draw() -> void:
	# Representação técnica de outro jogador; será substituída pela arte aprovada.
	draw_circle(Vector2.ZERO, 15.0, Color("67b7ff"))
	draw_circle(Vector2.ZERO, 8.0, Color("162a44"))
	draw_line(Vector2(-12.0, -20.0), Vector2(12.0, -20.0), Color("67b7ff"), 3.0)
