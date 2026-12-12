class_name ObjectiveDefinition
extends Resource

@export var id: StringName
@export var event_id: StringName
@export_range(1, 999999, 1) var required_count := 1


func is_valid() -> bool:
	return not id.is_empty() and not event_id.is_empty() and required_count > 0
