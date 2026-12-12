class_name DevelopmentModifierPolicy
extends Resource

@export var base_percent := 100
@export var minimum_percent := 0
@export var maximum_percent := 999
@export var fatigue_weight := 0
@export var stress_weight := 0
@export var motivation_weight := 0
@export var trust_weight := 0
@export var affection_weight := 0
@export var respect_weight := 0


func calculate(condition: CreatureConditionState, bond: BondState) -> int:
	if condition == null or bond == null:
		return clampi(base_percent, minimum_percent, maximum_percent)
	var result := (
		base_percent
		- condition.fatigue * fatigue_weight
		- condition.stress * stress_weight
		+ condition.motivation * motivation_weight
		+ bond.trust * trust_weight
		+ bond.affection * affection_weight
		+ bond.respect * respect_weight
	)
	return clampi(result, minimum_percent, maximum_percent)
