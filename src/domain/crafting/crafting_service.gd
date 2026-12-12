class_name CraftingService
extends RefCounted


static func can_craft(recipe: CraftingRecipe, inventory: InventoryState, at_station: bool) -> bool:
	if recipe == null or inventory == null or not recipe.is_valid():
		return false
	if recipe.requires_station and not at_station:
		return false
	for raw_id: Variant in recipe.ingredients:
		if inventory.quantity(StringName(str(raw_id))) < int(recipe.ingredients[raw_id]):
			return false
	return true


static func craft(recipe: CraftingRecipe, inventory: InventoryState, at_station: bool) -> Error:
	if not can_craft(recipe, inventory, at_station):
		return ERR_UNAVAILABLE
	for raw_id: Variant in recipe.ingredients:
		inventory.remove(StringName(str(raw_id)), int(recipe.ingredients[raw_id]))
	for raw_id: Variant in recipe.outputs:
		inventory.add(StringName(str(raw_id)), int(recipe.outputs[raw_id]))
	return OK
