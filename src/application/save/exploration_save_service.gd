class_name ExplorationSaveService
extends RefCounted

var _repository: SaveRepository


func _init(repository: SaveRepository) -> void:
	_repository = repository


func save_position(
	slot_id: StringName,
	scene_path: String,
	position: Vector2,
	inventory_state: Dictionary = {},
	party_state: Array[Dictionary] = [],
	missions_state: Array[Dictionary] = [],
	player_profile_state: Dictionary = {}
) -> Error:
	if _repository == null or scene_path.is_empty():
		return ERR_INVALID_PARAMETER
	var snapshot := SaveSnapshot.new()
	snapshot.slot_id = slot_id
	snapshot.world_state = {
		"scene_path": scene_path,
		"player_position": [position.x, position.y],
	}
	snapshot.metadata = {"kind": "technical_exploration_save"}
	snapshot.inventory_state = inventory_state.duplicate(true)
	snapshot.party_state = party_state.duplicate(true)
	snapshot.missions_state = missions_state.duplicate(true)
	snapshot.player_profile_state = player_profile_state.duplicate(true)
	return _repository.save(snapshot)


func load_position(slot_id: StringName) -> SaveLoadResult:
	if _repository == null:
		return SaveLoadResult.failure(ERR_INVALID_PARAMETER)
	return _repository.load_slot(slot_id)


func available_slots() -> Array[StringName]:
	return _repository.list_slots() if _repository != null else []


static func read_scene_path(snapshot: SaveSnapshot) -> String:
	if snapshot == null:
		return ""
	return str(snapshot.world_state.get("scene_path", ""))


static func read_player_position(snapshot: SaveSnapshot) -> Vector2:
	if snapshot == null:
		return Vector2.ZERO
	var stored: Variant = snapshot.world_state.get("player_position")
	if stored is not Array or stored.size() != 2:
		return Vector2.ZERO
	return Vector2(float(stored[0]), float(stored[1]))
