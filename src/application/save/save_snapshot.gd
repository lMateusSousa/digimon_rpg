class_name SaveSnapshot
extends RefCounted

const CURRENT_SCHEMA_VERSION := 4

var schema_version := CURRENT_SCHEMA_VERSION
var slot_id: StringName
var world_state: Dictionary = {}
var party_state: Array[Dictionary] = []
var inventory_state: Dictionary = {}
var missions_state: Array[Dictionary] = []
var player_profile_state: Dictionary = {}
var decisions: Dictionary = {}
var metadata: Dictionary = {}


func is_valid() -> bool:
	return (
		schema_version > 0
		and schema_version <= CURRENT_SCHEMA_VERSION
		and _is_safe_slot_id(String(slot_id))
	)


func to_dict() -> Dictionary:
	return {
		"schema_version": schema_version,
		"slot_id": String(slot_id),
		"world_state": world_state.duplicate(true),
		"party_state": party_state.duplicate(true),
		"inventory_state": inventory_state.duplicate(true),
		"missions_state": missions_state.duplicate(true),
		"player_profile_state": player_profile_state.duplicate(true),
		"decisions": decisions.duplicate(true),
		"metadata": metadata.duplicate(true),
	}


static func from_dict(data: Dictionary) -> SaveSnapshot:
	var snapshot := SaveSnapshot.new()
	snapshot.schema_version = int(data.get("schema_version", 0))
	snapshot.slot_id = StringName(str(data.get("slot_id", "")))
	snapshot.world_state = _dictionary_or_empty(data.get("world_state"))
	snapshot.party_state = _dictionary_array_or_empty(data.get("party_state"))
	snapshot.inventory_state = _dictionary_or_empty(data.get("inventory_state"))
	snapshot.missions_state = _dictionary_array_or_empty(data.get("missions_state"))
	snapshot.player_profile_state = _dictionary_or_empty(data.get("player_profile_state"))
	snapshot.decisions = _dictionary_or_empty(data.get("decisions"))
	snapshot.metadata = _dictionary_or_empty(data.get("metadata"))
	return snapshot


static func _dictionary_or_empty(value: Variant) -> Dictionary:
	return value.duplicate(true) if value is Dictionary else {}


static func _dictionary_array_or_empty(value: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if value is not Array:
		return result
	for entry in value:
		if entry is Dictionary:
			result.append(entry.duplicate(true))
	return result


static func _is_safe_slot_id(value: String) -> bool:
	if value.is_empty():
		return false
	for character in value:
		if not (
			character >= "a" and character <= "z"
			or character >= "0" and character <= "9"
			or character == "_"
		):
			return false
	return true

