class_name TurnOrder
extends RefCounted


static func build(combatants: Array[CombatantState]) -> Array[CombatantState]:
	var ordered := combatants.filter(
		func(combatant: CombatantState) -> bool: return combatant != null and combatant.is_alive()
	)
	ordered.sort_custom(_acts_before)
	return ordered


static func _acts_before(left: CombatantState, right: CombatantState) -> bool:
	if left.speed() != right.speed():
		return left.speed() > right.speed()
	# Desempate técnico determinístico para o laboratório. A regra de design está pendente.
	return left.registration_order < right.registration_order

