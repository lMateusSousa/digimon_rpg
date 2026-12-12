class_name CooldownTracker
extends RefCounted

var _remaining_by_technique: Dictionary[StringName, int] = {}


func is_ready(technique_id: StringName) -> bool:
	return remaining(technique_id) == 0


func remaining(technique_id: StringName) -> int:
	return _remaining_by_technique.get(technique_id, 0)


func activate(technique_id: StringName, ticks: int) -> void:
	if ticks <= 0:
		_remaining_by_technique.erase(technique_id)
		return
	_remaining_by_technique[technique_id] = ticks


func advance_tick() -> void:
	# O chamador decide quando um tick acontece. A regra final ainda está pendente.
	var technique_ids := _remaining_by_technique.keys()
	for technique_id: StringName in technique_ids:
		var next_value := remaining(technique_id) - 1
		if next_value <= 0:
			_remaining_by_technique.erase(technique_id)
		else:
			_remaining_by_technique[technique_id] = next_value


func clear() -> void:
	_remaining_by_technique.clear()


func snapshot() -> Dictionary[StringName, int]:
	return _remaining_by_technique.duplicate(true)

