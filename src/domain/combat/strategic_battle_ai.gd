class_name StrategicBattleAi
extends RefCounted

var profile: BattleAiProfile


func _init(configured_profile: BattleAiProfile = null) -> void:
	profile = configured_profile if configured_profile != null else BattleAiProfile.new()


func decide(
	actor: CombatantState,
	roster: BattleRoster,
	technique: TechniqueDefinition,
	basic_attack_power: int
) -> AiDecision:
	if actor == null or roster == null or not actor.is_alive() or not profile.is_valid():
		return null
	var hp_percent := actor.current_hp * 100 / maxi(actor.stats.max_hp, 1)
	if hp_percent <= profile.defend_below_hp_percent and not actor.is_defending:
		return AiDecision.create(AiDecision.ActionKind.DEFEND, actor.id)
	var best_target: CombatantState
	var best_action := AiDecision.ActionKind.ATTACK
	var best_score := -1
	for target in roster.all():
		if target.side_id == actor.side_id or not target.is_alive():
			continue
		var attack_damage := DamageFormula.calculate(
			actor, target, basic_attack_power, DamageType.Kind.PHYSICAL
		).final_damage
		var attack_score := _score_damage(attack_damage, target.current_hp)
		if attack_score > best_score:
			best_score = attack_score
			best_target = target
			best_action = AiDecision.ActionKind.ATTACK
		if actor.can_use(technique):
			var technique_damage := DamageFormula.calculate(
				actor, target, technique.power, technique.damage_type
			).final_damage
			var technique_score := (
				_score_damage(technique_damage, target.current_hp)
				- technique.mp_cost * profile.technique_mp_cost_weight
			)
			if technique_score > best_score:
				best_score = technique_score
				best_target = target
				best_action = AiDecision.ActionKind.TECHNIQUE
	return AiDecision.create(best_action, best_target.id) if best_target != null else null


func _score_damage(damage: int, target_hp: int) -> int:
	var score := damage * profile.damage_weight
	if damage >= target_hp:
		score += profile.finishing_blow_bonus
	return score
