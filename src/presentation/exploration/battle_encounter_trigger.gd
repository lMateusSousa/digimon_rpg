class_name BattleEncounterTrigger
extends Area2D

@export_file("*.tscn") var battle_scene_path: String
@export_file("*.tscn") var return_scene_path: String
@export var return_position := Vector2.ZERO

var _triggered := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _triggered or body is not LabPlayer:
		return
	_triggered = true
	var game_flow := get_node_or_null("/root/GameFlow")
	if game_flow == null:
		_triggered = false
		push_error("GameFlow não está disponível para iniciar o encontro técnico.")
		return
	var error: Error = game_flow.call(
		"enter_battle", battle_scene_path, return_scene_path, return_position
	)
	if error != OK:
		_triggered = false
		push_error("Falha ao iniciar encontro técnico: %s" % error_string(error))


func _draw() -> void:
	# Marcador de encontro puramente técnico, sem identidade canônica.
	var points := PackedVector2Array([
		Vector2(0.0, -28.0), Vector2(28.0, 0.0),
		Vector2(0.0, 28.0), Vector2(-28.0, 0.0),
	])
	draw_colored_polygon(points, Color("e46666"))
	draw_polyline(points + PackedVector2Array([points[0]]), Color("ffd2a6"), 3.0)
