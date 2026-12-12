extends Node

var inventory := InventoryState.new()


func inventory_to_dict() -> Dictionary:
	return inventory.to_dict()


func replace_inventory(data: Dictionary) -> void:
	inventory = InventoryState.from_dict(data)
