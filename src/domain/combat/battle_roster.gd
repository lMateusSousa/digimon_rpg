class_name BattleRoster
extends RefCounted

const MIN_COMBATANTS_PER_SIDE := 1
const MAX_COMBATANTS_PER_SIDE := 4

var _combatants: Array[CombatantState] = []


func add(combatant: CombatantState) -> Error:
	if combatant == null or combatant.id.is_empty():
		return ERR_INVALID_PARAMETER
	if find(combatant.id) != null:
		return ERR_ALREADY_EXISTS
	if count_side(combatant.side_id) >= MAX_COMBATANTS_PER_SIDE:
		return ERR_OUT_OF_MEMORY
	_combatants.append(combatant)
	return OK


func find(combatant_id: StringName) -> CombatantState:
	for combatant in _combatants:
		if combatant.id == combatant_id:
			return combatant
	return null


func count_side(side_id: int) -> int:
	var count := 0
	for combatant in _combatants:
		if combatant.side_id == side_id:
			count += 1
	return count


func all() -> Array[CombatantState]:
	return _combatants.duplicate()


func living() -> Array[CombatantState]:
	return _combatants.filter(func(combatant: CombatantState) -> bool: return combatant.is_alive())


func side_has_living_combatants(side_id: int) -> bool:
	for combatant in _combatants:
		if combatant.side_id == side_id and combatant.is_alive():
			return true
	return false


func first_living_opponent(side_id: int) -> CombatantState:
	for combatant in _combatants:
		if combatant.side_id != side_id and combatant.is_alive():
			return combatant
	return null


func living_side_ids() -> Array[int]:
	var side_ids: Array[int] = []
	for combatant in _combatants:
		if combatant.is_alive() and not side_ids.has(combatant.side_id):
			side_ids.append(combatant.side_id)
	return side_ids

