class_name TrainingService
extends RefCounted


static func apply(
	creature: CreaturePersistentState,
	definition: TrainingDefinition,
	modifier_policy: DevelopmentModifierPolicy,
	progression_policy: ProgressionPolicy
) -> TrainingResult:
	var result := TrainingResult.new()
	if creature == null or definition == null or not definition.is_valid() or modifier_policy == null:
		return result
	result.efficiency_percent = modifier_policy.calculate(creature.condition, creature.bond)
	for raw_id: Variant in definition.attribute_gains:
		var attribute_id := StringName(str(raw_id))
		var configured_gain := int(definition.attribute_gains[raw_id])
		var applied_gain := roundi(configured_gain * result.efficiency_percent / 100.0)
		if not attribute_id.is_empty() and applied_gain != 0:
			creature.progression.add_trained_attribute(attribute_id, applied_gain)
			result.applied_attribute_gains[attribute_id] = applied_gain
	creature.condition.adjust_fatigue(definition.fatigue_delta)
	creature.condition.adjust_stress(definition.stress_delta)
	creature.condition.adjust_motivation(definition.motivation_delta)
	creature.bond.adjust_trust(definition.trust_delta)
	creature.bond.adjust_affection(definition.affection_delta)
	creature.bond.adjust_respect(definition.respect_delta)
	for raw_id: Variant in definition.personality_deltas:
		creature.personality.adjust_trait(
			StringName(str(raw_id)), int(definition.personality_deltas[raw_id])
		)
	if definition.xp_award > 0 and progression_policy != null:
		creature.progression.grant_xp(definition.id, definition.xp_award, progression_policy)
	result.succeeded = true
	return result
