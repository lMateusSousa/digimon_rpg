class_name CraftingRecipe
extends Resource

@export var id: StringName
@export var ingredients: Dictionary = {}
@export var outputs: Dictionary = {}
@export var requires_station := false


func is_valid() -> bool:
	return not id.is_empty() and _valid_quantities(ingredients) and _valid_quantities(outputs) and not outputs.is_empty()


func _valid_quantities(values: Dictionary) -> bool:
	for raw_id: Variant in values:
		if str(raw_id).is_empty() or int(values[raw_id]) <= 0:
			return false
	return true
