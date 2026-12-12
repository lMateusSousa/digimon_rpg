class_name StatusCollection
extends RefCounted

var _instances: Dictionary[StringName, StatusInstance] = {}


func apply(definition: StatusDefinition) -> Error:
	if definition == null or not definition.is_valid():
		return ERR_INVALID_PARAMETER
	# Reaplicar atualiza a duração; empilhamento poderá ser definido por status no futuro.
	_instances[definition.id] = StatusInstance.create(definition)
	return OK


func has(status_id: StringName) -> bool:
	return _instances.has(status_id)


func remaining(status_id: StringName) -> int:
	var instance := _instances.get(status_id) as StatusInstance
	return instance.remaining_ticks if instance != null else 0


func blocks_techniques() -> bool:
	for instance in _instances.values():
		if instance.definition.blocks_techniques:
			return true
	return false


func advance_tick() -> StatusTickResult:
	var result := StatusTickResult.new()
	var status_ids := _instances.keys()
	for status_id: StringName in status_ids:
		var instance := _instances[status_id] as StatusInstance
		result.periodic_damage += instance.definition.periodic_damage
		instance.remaining_ticks -= 1
		if instance.remaining_ticks <= 0:
			_instances.erase(status_id)
			result.expired_status_ids.append(status_id)
	return result


func purify() -> Array[StringName]:
	var removed: Array[StringName] = []
	for status_id: StringName in _instances.keys():
		removed.append(status_id)
	_instances.clear()
	return removed


func end_battle() -> Array[StringName]:
	var removed: Array[StringName] = []
	for status_id: StringName in _instances.keys():
		var instance := _instances[status_id] as StatusInstance
		if not instance.definition.persists_after_battle:
			_instances.erase(status_id)
			removed.append(status_id)
	return removed


func active_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for status_id: StringName in _instances.keys():
		ids.append(status_id)
	return ids

