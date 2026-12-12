class_name MemoryRecord
extends RefCounted

var id: StringName
var context: Dictionary = {}


func is_valid() -> bool:
	return not id.is_empty()


func to_dict() -> Dictionary:
	return {"id": String(id), "context": context.duplicate(true)}


static func from_dict(data: Dictionary) -> MemoryRecord:
	var record := MemoryRecord.new()
	record.id = StringName(str(data.get("id", "")))
	var stored_context: Variant = data.get("context")
	if stored_context is Dictionary:
		record.context = stored_context.duplicate(true)
	return record
