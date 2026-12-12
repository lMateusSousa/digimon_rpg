class_name AiDecision
extends RefCounted

enum ActionKind {
	ATTACK,
	TECHNIQUE,
	DEFEND,
}

var action: ActionKind
var target_id: StringName


static func create(selected_action: ActionKind, selected_target_id: StringName) -> AiDecision:
	var decision := AiDecision.new()
	decision.action = selected_action
	decision.target_id = selected_target_id
	return decision

