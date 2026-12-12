class_name InventoryState
extends RefCounted

var _quantities: Dictionary[StringName, int] = {}


func add(item_id: StringName, amount: int = 1) -> Error:
	if item_id.is_empty() or amount <= 0:
		return ERR_INVALID_PARAMETER
	_quantities[item_id] = quantity(item_id) + amount
	return OK


func remove(item_id: StringName, amount: int = 1) -> Error:
	if item_id.is_empty() or amount <= 0:
		return ERR_INVALID_PARAMETER
	var available := quantity(item_id)
	if available < amount:
		return ERR_UNAVAILABLE
	var remaining := available - amount
	if remaining == 0:
		_quantities.erase(item_id)
	else:
		_quantities[item_id] = remaining
	return OK


func quantity(item_id: StringName) -> int:
	return _quantities.get(item_id, 0)


func item_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for item_id: StringName in _quantities:
		ids.append(item_id)
	ids.sort()
	return ids


func to_dict() -> Dictionary:
	var serialized := {}
	for item_id in item_ids():
		serialized[String(item_id)] = quantity(item_id)
	return serialized


static func from_dict(data: Dictionary) -> InventoryState:
	var inventory := InventoryState.new()
	for raw_id: Variant in data:
		var item_id := StringName(str(raw_id))
		var amount := int(data[raw_id])
		if not item_id.is_empty() and amount > 0:
			inventory._quantities[item_id] = amount
	return inventory
