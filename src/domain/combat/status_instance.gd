class_name StatusInstance
extends RefCounted

var definition: StatusDefinition
var remaining_ticks: int


static func create(status_definition: StatusDefinition) -> StatusInstance:
	var instance := StatusInstance.new()
	instance.definition = status_definition
	instance.remaining_ticks = status_definition.duration_ticks
	return instance

