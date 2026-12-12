class_name FieldItemDefinition
extends ItemDefinition

@export var fatigue_delta := 0
@export var stress_delta := 0
@export var motivation_delta := 0


func is_valid() -> bool:
	return (
		super.is_valid()
		and category == ItemCategory.Kind.RECOVERY
		and (fatigue_delta != 0 or stress_delta != 0 or motivation_delta != 0)
	)
