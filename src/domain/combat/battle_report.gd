class_name BattleReport
extends RefCounted

var _entries: Array[BattleLogEntry] = []


func record_action(
	round_number: int,
	action: ActionResult,
	end_turn: StatusTickResult = null
) -> Error:
	if round_number <= 0 or action == null or not action.succeeded:
		return ERR_INVALID_PARAMETER
	var entry := BattleLogEntry.from_results(
		_entries.size() + 1, round_number, action, end_turn
	)
	_entries.append(entry)
	return OK


func entries() -> Array[BattleLogEntry]:
	return _entries.duplicate()


func entry_count() -> int:
	return _entries.size()


func to_dict() -> Dictionary:
	var serialized_entries: Array[Dictionary] = []
	for entry in _entries:
		serialized_entries.append(entry.to_dict())
	return {"entries": serialized_entries}
