class_name BattleItemInventory
extends RefCounted

var _quantities: Dictionary[StringName, int] = {}


func add(item_id: StringName, amount: int = 1) -> Error:
	if item_id.is_empty() or amount <= 0:
		return ERR_INVALID_PARAMETER
	_quantities[item_id] = quantity(item_id) + amount
	return OK


func consume(item_id: StringName, amount: int = 1) -> Error:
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
