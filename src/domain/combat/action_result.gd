class_name ActionResult
extends RefCounted

var succeeded := false
var error: Error = OK
var actor_id: StringName
var target_id: StringName
var action_label: String
var damage: DamageResult
var applied_damage := 0
var target_defeated := false
var applied_status_ids: Array[StringName] = []
var restored_hp := 0
var restored_mp := 0
var removed_status_ids: Array[StringName] = []


static func failure(action_error: Error, label: String) -> ActionResult:
	var result := ActionResult.new()
	result.error = action_error
	result.action_label = label
	return result

