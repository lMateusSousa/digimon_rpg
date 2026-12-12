class_name SimpleBattleAi
extends RefCounted


func decide(
	actor: CombatantState,
	roster: BattleRoster,
	technique: TechniqueDefinition,
	basic_attack_power: int
) -> AiDecision:
	var target := _choose_target(actor, roster)
	if target == null:
		return null
	if _technique_is_better(actor, target, technique, basic_attack_power):
		return AiDecision.create(AiDecision.ActionKind.TECHNIQUE, target.id)
	return AiDecision.create(AiDecision.ActionKind.ATTACK, target.id)


func _choose_target(actor: CombatantState, roster: BattleRoster) -> CombatantState:
	if actor == null or roster == null:
		return null
	var candidates: Array[CombatantState] = []
	for combatant in roster.all():
		if combatant.side_id != actor.side_id and combatant.is_alive():
			candidates.append(combatant)
	if candidates.is_empty():
		return null
	candidates.sort_custom(_is_more_vulnerable)
	return candidates[0]


func _is_more_vulnerable(left: CombatantState, right: CombatantState) -> bool:
	var left_ratio := float(left.current_hp) / maxi(left.stats.max_hp, 1)
	var right_ratio := float(right.current_hp) / maxi(right.stats.max_hp, 1)
	if not is_equal_approx(left_ratio, right_ratio):
		return left_ratio < right_ratio
	return left.registration_order < right.registration_order


func _technique_is_better(
	actor: CombatantState,
	target: CombatantState,
	technique: TechniqueDefinition,
	basic_attack_power: int
) -> bool:
	if technique == null or not actor.can_use(technique):
		return false
	var attack_result := DamageFormula.calculate(
		actor, target, basic_attack_power, DamageType.Kind.PHYSICAL
	)
	var technique_result := DamageFormula.calculate(
		actor, target, technique.power, technique.damage_type
	)
	return technique_result.final_damage > attack_result.final_damage

