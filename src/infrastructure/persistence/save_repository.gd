class_name SaveRepository
extends RefCounted


func save(_snapshot: SaveSnapshot) -> Error:
	return ERR_UNAVAILABLE


func load_slot(_slot_id: StringName) -> SaveLoadResult:
	return SaveLoadResult.failure(ERR_UNAVAILABLE)


func list_slots() -> Array[StringName]:
	return []


func delete_slot(_slot_id: StringName) -> Error:
	return ERR_UNAVAILABLE

