class_name EquipmentLoadout
extends RefCounted

var _equipped: Dictionary[StringName, StringName] = {}


func equip(definition: EquipmentDefinition) -> Error:
	if definition == null or not definition.is_valid():
		return ERR_INVALID_PARAMETER
	_equipped[definition.slot_id] = definition.id
	return OK


func unequip(slot_id: StringName) -> StringName:
	var item_id: StringName = _equipped.get(slot_id, &"")
	_equipped.erase(slot_id)
	return item_id


func equipped_item(slot_id: StringName) -> StringName:
	return _equipped.get(slot_id, &"")


func to_dict() -> Dictionary:
	var data := {}
	for slot_id: StringName in _equipped:
		data[String(slot_id)] = String(_equipped[slot_id])
	return data


static func from_dict(data: Dictionary) -> EquipmentLoadout:
	var loadout := EquipmentLoadout.new()
	for raw_slot: Variant in data:
		var slot_id := StringName(str(raw_slot))
		var item_id := StringName(str(data[raw_slot]))
		if not slot_id.is_empty() and not item_id.is_empty():
			loadout._equipped[slot_id] = item_id
	return loadout
