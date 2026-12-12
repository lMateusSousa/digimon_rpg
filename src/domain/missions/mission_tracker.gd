class_name MissionTracker
extends RefCounted

var _states: Dictionary[StringName, MissionState] = {}


func start(definition: MissionDefinition) -> Error:
	if definition == null or not definition.is_valid():
		return ERR_INVALID_PARAMETER
	if _states.has(definition.id):
		return ERR_ALREADY_EXISTS
	_states[definition.id] = MissionState.create(definition)
	return OK


func state(mission_id: StringName) -> MissionState:
	return _states.get(mission_id)


func record_event(definitions: Dictionary, event_id: StringName, amount: int = 1) -> void:
	for mission_id: StringName in _states:
		var definition := definitions.get(mission_id) as MissionDefinition
		if definition != null:
			_states[mission_id].record_event(definition, event_id, amount)


func to_array() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var ids: Array[StringName] = []
	ids.assign(_states.keys())
	ids.sort()
	for mission_id in ids:
		result.append(_states[mission_id].to_dict())
	return result


static func from_array(data: Array[Dictionary]) -> MissionTracker:
	var tracker := MissionTracker.new()
	for stored in data:
		var mission_state := MissionState.from_dict(stored)
		if not mission_state.mission_id.is_empty():
			tracker._states[mission_state.mission_id] = mission_state
	return tracker
