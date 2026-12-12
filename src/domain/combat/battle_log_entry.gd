class_name BattleLogEntry
extends RefCounted

var sequence_number := 0
var round_number := 0
var actor_id: StringName
var target_id: StringName
var action_label: String
var applied_damage := 0
var target_defeated := false
var applied_status_ids: Array[StringName] = []
var restored_hp := 0
var restored_mp := 0
var removed_status_ids: Array[StringName] = []
var end_turn_damage := 0
var actor_defeated_by_status := false


static func from_results(
	sequence: int,
	round: int,
	action: ActionResult,
	end_turn: StatusTickResult
) -> BattleLogEntry:
	var entry := BattleLogEntry.new()
	entry.sequence_number = sequence
	entry.round_number = round
	entry.actor_id = action.actor_id
	entry.target_id = action.target_id
	entry.action_label = action.action_label
	entry.applied_damage = action.applied_damage
	entry.target_defeated = action.target_defeated
	entry.applied_status_ids = action.applied_status_ids.duplicate()
	entry.restored_hp = action.restored_hp
	entry.restored_mp = action.restored_mp
	entry.removed_status_ids = action.removed_status_ids.duplicate()
	if end_turn != null:
		entry.end_turn_damage = end_turn.applied_damage
		entry.actor_defeated_by_status = end_turn.combatant_defeated
	return entry


func to_dict() -> Dictionary:
	return {
		"sequence_number": sequence_number,
		"round_number": round_number,
		"actor_id": String(actor_id),
		"target_id": String(target_id),
		"action_label": action_label,
		"applied_damage": applied_damage,
		"target_defeated": target_defeated,
		"applied_status_ids": applied_status_ids.map(
			func(status_id: StringName) -> String: return String(status_id)
		),
		"restored_hp": restored_hp,
		"restored_mp": restored_mp,
		"removed_status_ids": removed_status_ids.map(
			func(status_id: StringName) -> String: return String(status_id)
		),
		"end_turn_damage": end_turn_damage,
		"actor_defeated_by_status": actor_defeated_by_status,
	}
