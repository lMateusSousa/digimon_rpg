class_name DamageFormula
extends RefCounted

const NORMAL_DEFENSE_PERCENT := 100


static func calculate(
	attacker: CombatantState,
	defender: CombatantState,
	power: int,
	damage_type: DamageType.Kind,
	defending_damage_percent: int = NORMAL_DEFENSE_PERCENT
) -> DamageResult:
	if attacker == null or defender == null or power <= 0:
		return DamageResult.create(0, CombatAttribute.Matchup.NEUTRAL, 100, 100, 0)

	var offensive_stat := _offensive_stat(attacker, damage_type)
	var defensive_stat := maxi(_defensive_stat(defender, damage_type), 1)
	var base_damage := maxi(roundi(float(power * offensive_stat) / defensive_stat), 1)
	var matchup := CombatAttribute.evaluate(attacker.combat_attribute, defender.combat_attribute)
	var attribute_percent := CombatAttribute.damage_percent(matchup)
	var after_attribute := maxi(roundi(base_damage * attribute_percent / 100.0), 1)
	var safe_defense_percent := clampi(defending_damage_percent, 0, 100)
	var final_damage := maxi(roundi(after_attribute * safe_defense_percent / 100.0), 1)
	return DamageResult.create(
		base_damage,
		matchup,
		attribute_percent,
		safe_defense_percent,
		final_damage
	)


static func _offensive_stat(combatant: CombatantState, damage_type: DamageType.Kind) -> int:
	if damage_type == DamageType.Kind.SPECIAL:
		return combatant.stats.special_attack
	return combatant.stats.attack


static func _defensive_stat(combatant: CombatantState, damage_type: DamageType.Kind) -> int:
	if damage_type == DamageType.Kind.SPECIAL:
		return combatant.stats.special_defense
	return combatant.stats.defense

