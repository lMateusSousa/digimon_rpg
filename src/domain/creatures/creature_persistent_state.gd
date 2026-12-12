class_name CreaturePersistentState
extends RefCounted

var id: StringName
var condition := CreatureConditionState.new()
var bond := BondState.new()
var personality := PersonalityState.new()
var progression := ProgressionState.new()
var equipment := EquipmentLoadout.new()
var memories: Array[MemoryRecord] = []


func is_valid() -> bool:
	return not id.is_empty()


func remember(record: MemoryRecord) -> Error:
	if record == null or not record.is_valid():
		return ERR_INVALID_PARAMETER
	for existing in memories:
		if existing.id == record.id:
			return ERR_ALREADY_EXISTS
	memories.append(record)
	return OK


func to_dict() -> Dictionary:
	var serialized_memories: Array[Dictionary] = []
	for record in memories:
		serialized_memories.append(record.to_dict())
	return {
		"id": String(id),
		"condition": condition.to_dict(),
		"bond": bond.to_dict(),
		"personality": personality.to_dict(),
		"progression": progression.to_dict(),
		"equipment": equipment.to_dict(),
		"memories": serialized_memories,
	}


static func from_dict(data: Dictionary) -> CreaturePersistentState:
	var state := CreaturePersistentState.new()
	state.id = StringName(str(data.get("id", "")))
	state.condition = CreatureConditionState.from_dict(_dictionary(data.get("condition")))
	state.bond = BondState.from_dict(_dictionary(data.get("bond")))
	state.personality = PersonalityState.from_dict(_dictionary(data.get("personality")))
	state.progression = ProgressionState.from_dict(_dictionary(data.get("progression")))
	state.equipment = EquipmentLoadout.from_dict(_dictionary(data.get("equipment")))
	var stored_memories: Variant = data.get("memories")
	if stored_memories is Array:
		for stored_memory in stored_memories:
			if stored_memory is Dictionary:
				var record := MemoryRecord.from_dict(stored_memory)
				if record.is_valid():
					state.memories.append(record)
	return state


static func _dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}
