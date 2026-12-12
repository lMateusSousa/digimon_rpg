class_name StatusApplicationDefinition
extends Resource

@export var status: StatusDefinition
@export_range(0, 100, 1) var chance_percent: int = 100


func is_valid() -> bool:
	return status != null and status.is_valid() and chance_percent >= 0 and chance_percent <= 100

