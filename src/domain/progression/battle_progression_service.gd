class_name BattleProgressionService
extends RefCounted


static func award(
	report: BattleReport,
	participants: Array[CreaturePersistentState],
	battle_policy: BattleParticipationPolicy,
	progression_policy: ProgressionPolicy,
	player_side_won: bool
) -> Array[BattleProgressionResult]:
	var results: Array[BattleProgressionResult] = []
	if (
		report == null
		or battle_policy == null
		or not battle_policy.is_valid()
		or progression_policy == null
		or not progression_policy.is_valid()
	):
		return results
	var xp_by_actor: Dictionary[StringName, int] = {}
	for entry in report.entries():
		var earned := battle_policy.action_xp
		earned += entry.applied_damage / battle_policy.damage_per_xp
		if entry.action_label == "DEFENDER":
			earned += battle_policy.defend_xp
		if entry.restored_hp > 0 or entry.restored_mp > 0 or not entry.removed_status_ids.is_empty():
			earned += battle_policy.support_xp
		if entry.target_defeated:
			earned += battle_policy.target_defeated_xp
		xp_by_actor[entry.actor_id] = xp_by_actor.get(entry.actor_id, 0) + earned
	for creature in participants:
		if creature == null or not creature.is_valid():
			continue
		var awarded: int = xp_by_actor.get(creature.id, 0)
		if awarded <= 0:
			continue
		if player_side_won:
			awarded += battle_policy.victory_xp
		var result := BattleProgressionResult.new()
		result.creature_id = creature.id
		result.awarded_xp = awarded
		result.previous_level = creature.progression.level
		if creature.progression.grant_xp(
			battle_policy.source_id, awarded, progression_policy
		) != OK:
			continue
		result.current_level = creature.progression.level
		results.append(result)
	return results
