class_name TurnCycle
extends RefCounted

var round_number := 0
var _pending: Array[CombatantState] = []


func begin_round(roster: BattleRoster) -> Error:
	if roster == null or roster.living().is_empty():
		return ERR_INVALID_DATA
	round_number += 1
	_pending = TurnOrder.build(roster.all())
	return OK


func next_actor() -> CombatantState:
	while not _pending.is_empty():
		var candidate: CombatantState = _pending.pop_front()
		if candidate.is_alive():
			return candidate
	return null


func has_pending_actors() -> bool:
	for combatant in _pending:
		if combatant.is_alive():
			return true
	return false


func pending_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for combatant in _pending:
		if combatant.is_alive():
			ids.append(combatant.id)
	return ids

