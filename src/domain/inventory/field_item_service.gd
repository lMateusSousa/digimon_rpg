class_name FieldItemService
extends RefCounted


static func use(
	inventory: InventoryState,
	target: CreaturePersistentState,
	definition: FieldItemDefinition
) -> Error:
	if inventory == null or target == null or definition == null or not definition.is_valid():
		return ERR_INVALID_PARAMETER
	if inventory.quantity(definition.id) <= 0:
		return ERR_UNAVAILABLE
	var remove_error := inventory.remove(definition.id)
	if remove_error != OK:
		return remove_error
	target.condition.adjust_fatigue(definition.fatigue_delta)
	target.condition.adjust_stress(definition.stress_delta)
	target.condition.adjust_motivation(definition.motivation_delta)
	return OK
