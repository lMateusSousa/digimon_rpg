class_name DamageResult
extends RefCounted

var base_damage: int
var attribute_matchup: CombatAttribute.Matchup
var attribute_percent: int
var defense_percent: int
var final_damage: int


static func create(
	calculated_base_damage: int,
	matchup: CombatAttribute.Matchup,
	calculated_attribute_percent: int,
	calculated_defense_percent: int,
	calculated_final_damage: int
) -> DamageResult:
	var result := DamageResult.new()
	result.base_damage = calculated_base_damage
	result.attribute_matchup = matchup
	result.attribute_percent = calculated_attribute_percent
	result.defense_percent = calculated_defense_percent
	result.final_damage = calculated_final_damage
	return result

