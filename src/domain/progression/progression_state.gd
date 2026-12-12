class_name ProgressionState
extends RefCounted

var level := 1
var total_xp := 0
var participation_xp: Dictionary[StringName, int] = {}
var trained_attributes: Dictionary[StringName, int] = {}


func grant_xp(source_id: StringName, amount: int, policy: ProgressionPolicy) -> Error:
	if source_id.is_empty() or amount <= 0 or policy == null or not policy.is_valid():
		return ERR_INVALID_PARAMETER
	total_xp += amount
	participation_xp[source_id] = participation_xp.get(source_id, 0) + amount
	level = policy.level_for_xp(total_xp)
	return OK


func add_trained_attribute(attribute_id: StringName, amount: int) -> Error:
	if attribute_id.is_empty() or amount == 0:
		return ERR_INVALID_PARAMETER
	trained_attributes[attribute_id] = trained_attributes.get(attribute_id, 0) + amount
	return OK


func to_dict() -> Dictionary:
	return {
		"level": level,
		"total_xp": total_xp,
		"participation_xp": _string_keyed(participation_xp),
		"trained_attributes": _string_keyed(trained_attributes),
	}


static func from_dict(data: Dictionary) -> ProgressionState:
	var state := ProgressionState.new()
	state.level = maxi(int(data.get("level", 1)), 1)
	state.total_xp = maxi(int(data.get("total_xp", 0)), 0)
	state.participation_xp = _typed_int_dictionary(data.get("participation_xp"))
	state.trained_attributes = _typed_int_dictionary(data.get("trained_attributes"))
	return state


static func _string_keyed(values: Dictionary) -> Dictionary:
	var result := {}
	for key: StringName in values:
		result[String(key)] = values[key]
	return result


static func _typed_int_dictionary(value: Variant) -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	if value is Dictionary:
		for raw_key: Variant in value:
			result[StringName(str(raw_key))] = int(value[raw_key])
	return result
