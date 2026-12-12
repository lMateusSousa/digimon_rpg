class_name MissionState
extends RefCounted

enum Status { ACTIVE, COMPLETED }

var mission_id: StringName
var status: Status = Status.ACTIVE
var progress: Dictionary[StringName, int] = {}


static func create(definition: MissionDefinition) -> MissionState:
	var state := MissionState.new()
	if definition != null:
		state.mission_id = definition.id
	return state


func record_event(definition: MissionDefinition, event_id: StringName, amount: int = 1) -> Error:
	if definition == null or definition.id != mission_id or amount <= 0 or status != Status.ACTIVE:
		return ERR_INVALID_PARAMETER
	for objective in definition.objectives:
		if objective.event_id != event_id:
			continue
		progress[objective.id] = mini(
			progress.get(objective.id, 0) + amount, objective.required_count
		)
	if is_complete(definition):
		status = Status.COMPLETED
	return OK


func is_complete(definition: MissionDefinition) -> bool:
	if definition == null or definition.id != mission_id:
		return false
	for objective in definition.objectives:
		if progress.get(objective.id, 0) < objective.required_count:
			return false
	return true


func to_dict() -> Dictionary:
	var serialized_progress := {}
	for objective_id: StringName in progress:
		serialized_progress[String(objective_id)] = progress[objective_id]
	return {"mission_id": String(mission_id), "status": int(status), "progress": serialized_progress}


static func from_dict(data: Dictionary) -> MissionState:
	var state := MissionState.new()
	state.mission_id = StringName(str(data.get("mission_id", "")))
	state.status = int(data.get("status", Status.ACTIVE)) as Status
	var stored: Variant = data.get("progress")
	if stored is Dictionary:
		for raw_id: Variant in stored:
			state.progress[StringName(str(raw_id))] = maxi(int(stored[raw_id]), 0)
	return state
