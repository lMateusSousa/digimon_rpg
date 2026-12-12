class_name EquipmentDefinition
extends ItemDefinition

@export var slot_id: StringName
@export var compatibility_tags: Array[StringName] = []
@export var modifiers: Dictionary = {}


func is_valid() -> bool:
	return super.is_valid() and category == ItemCategory.Kind.EQUIPMENT and not slot_id.is_empty()
