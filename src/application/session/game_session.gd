extends Node

var inventory := InventoryState.new()
var creatures: Array[CreaturePersistentState] = []


func inventory_to_dict() -> Dictionary:
	return inventory.to_dict()


func replace_inventory(data: Dictionary) -> void:
	inventory = InventoryState.from_dict(data)


func creatures_to_array() -> Array[Dictionary]:
	var serialized: Array[Dictionary] = []
	for creature in creatures:
		serialized.append(creature.to_dict())
	return serialized


func replace_creatures(data: Array[Dictionary]) -> void:
	creatures.clear()
	for stored_creature in data:
		var creature := CreaturePersistentState.from_dict(stored_creature)
		if creature.is_valid():
			creatures.append(creature)
