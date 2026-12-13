class_name EquipmentService
extends RefCounted


static func equip_from_inventory(
	inventory: InventoryState,
	loadout: EquipmentLoadout,
	definition: EquipmentDefinition
) -> Error:
	if inventory == null or loadout == null or definition == null or not definition.is_valid():
		return ERR_INVALID_PARAMETER
	if inventory.quantity(definition.id) <= 0:
		return ERR_UNAVAILABLE
	var previous := loadout.equipped_item(definition.slot_id)
	var remove_error := inventory.remove(definition.id)
	if remove_error != OK:
		return remove_error
	var equip_error := loadout.equip(definition)
	if equip_error != OK:
		inventory.add(definition.id)
		return equip_error
	if not previous.is_empty():
		inventory.add(previous)
	return OK


static func unequip_to_inventory(
	inventory: InventoryState,
	loadout: EquipmentLoadout,
	slot_id: StringName
) -> Error:
	if inventory == null or loadout == null or slot_id.is_empty():
		return ERR_INVALID_PARAMETER
	var equipped_item := loadout.equipped_item(slot_id)
	if equipped_item.is_empty():
		return ERR_UNAVAILABLE
	var item_id := loadout.unequip(slot_id)
	var add_error := inventory.add(item_id)
	if add_error != OK:
		return add_error
	return OK
