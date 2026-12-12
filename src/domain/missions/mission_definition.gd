class_name MissionDefinition
extends Resource

@export var id: StringName
@export var objectives: Array[ObjectiveDefinition] = []


func is_valid() -> bool:
	if id.is_empty() or objectives.is_empty():
		return false
	var ids: Array[StringName] = []
	for objective in objectives:
		if objective == null or not objective.is_valid() or ids.has(objective.id):
			return false
		ids.append(objective.id)
	return true
