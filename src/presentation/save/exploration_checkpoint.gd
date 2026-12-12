class_name ExplorationCheckpoint
extends Area2D

signal save_completed(error: Error)

const AUTOSAVE_SLOT: StringName = &"autosave"

var _service := ExplorationSaveService.new(LocalJsonSaveRepository.new())
var _player_inside := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _player_inside or body is not LabPlayer:
		return
	_player_inside = true
	var current_scene := get_tree().current_scene
	if current_scene == null or current_scene.scene_file_path.is_empty():
		save_completed.emit(ERR_DOES_NOT_EXIST)
		return
	var error := _service.save_position(
		AUTOSAVE_SLOT, current_scene.scene_file_path, body.global_position
	)
	save_completed.emit(error)


func _on_body_exited(body: Node2D) -> void:
	if body is LabPlayer:
		_player_inside = false


func _draw() -> void:
	# Checkpoint técnico; posição e aparência não são conteúdo final.
	draw_circle(Vector2.ZERO, 28.0, Color("244f45"))
	draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 32, Color("55d6be"), 4.0)
	draw_circle(Vector2.ZERO, 6.0, Color("f0b85b"))
