class_name PersonalityState
extends RefCounted

var _traits: Dictionary[StringName, int] = {}


func set_trait(trait_id: StringName, value: int) -> Error:
	if trait_id.is_empty():
		return ERR_INVALID_PARAMETER
	_traits[trait_id] = value
	return OK


func adjust_trait(trait_id: StringName, delta: int) -> Error:
	return set_trait(trait_id, value(trait_id) + delta)


func value(trait_id: StringName) -> int:
	return _traits.get(trait_id, 0)


func trait_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for trait_id: StringName in _traits:
		ids.append(trait_id)
	ids.sort()
	return ids


func to_dict() -> Dictionary:
	var serialized := {}
	for trait_id in trait_ids():
		serialized[String(trait_id)] = value(trait_id)
	return serialized


static func from_dict(data: Dictionary) -> PersonalityState:
	var state := PersonalityState.new()
	for raw_id: Variant in data:
		var trait_id := StringName(str(raw_id))
		if not trait_id.is_empty():
			state._traits[trait_id] = int(data[raw_id])
	return state
