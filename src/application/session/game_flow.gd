extends Node

var _return_scene_path := ""
var _return_position := Vector2.ZERO
var _has_pending_spawn := false


func enter_battle(
	battle_scene_path: String,
	return_scene_path: String,
	return_position: Vector2
) -> Error:
	if battle_scene_path.is_empty() or return_scene_path.is_empty():
		return ERR_INVALID_PARAMETER
	_return_scene_path = return_scene_path
	_return_position = return_position
	_has_pending_spawn = false
	return get_tree().change_scene_to_file(battle_scene_path)


func return_from_battle() -> Error:
	if _return_scene_path.is_empty():
		return ERR_DOES_NOT_EXIST
	_has_pending_spawn = true
	return get_tree().change_scene_to_file(_return_scene_path)


func travel_to_scene(scene_path: String, spawn_position: Vector2) -> Error:
	if scene_path.is_empty():
		return ERR_INVALID_PARAMETER
	_return_position = spawn_position
	_has_pending_spawn = true
	return get_tree().change_scene_to_file(scene_path)


func consume_spawn(default_position: Vector2) -> Vector2:
	if not _has_pending_spawn:
		return default_position
	_has_pending_spawn = false
	return _return_position


func return_scene_path() -> String:
	return _return_scene_path


func return_position() -> Vector2:
	return _return_position
