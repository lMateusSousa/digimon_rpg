extends Node

var inventory := InventoryState.new()
var creatures: Array[CreaturePersistentState] = []
var mission_tracker := MissionTracker.new()
var mission_definitions: Dictionary[StringName, MissionDefinition] = {}


func _ready() -> void:
	# Estado exclusivamente técnico para exercitar UI e persistência antes do conteúdo canônico.
	if creatures.is_empty():
		var placeholder := CreaturePersistentState.new()
		placeholder.id = &"technical_creature"
		placeholder.condition.fatigue = 2
		placeholder.condition.stress = 1
		creatures.append(placeholder)
	if inventory.item_ids().is_empty():
		inventory.add(&"technical_recovery_item", 2)
	if mission_definitions.is_empty():
		var objective := ObjectiveDefinition.new()
		objective.id = &"technical_objective"
		objective.event_id = &"technical_trigger_event"
		objective.required_count = 1
		var mission := MissionDefinition.new()
		mission.id = &"technical_mission"
		mission.objectives = [objective]
		mission_definitions[mission.id] = mission
		mission_tracker.start(mission)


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


func missions_to_array() -> Array[Dictionary]:
	return mission_tracker.to_array()


func replace_missions(data: Array[Dictionary]) -> void:
	mission_tracker = MissionTracker.from_array(data)


func record_mission_event(event_id: StringName, amount: int = 1) -> void:
	mission_tracker.record_event(mission_definitions, event_id, amount)
