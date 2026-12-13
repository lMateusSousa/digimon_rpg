class_name CoopPersistenceBundle
extends RefCounted

var owner_player_id: StringName
var campaign_state: Dictionary = {}
var partner_state: Dictionary = {}
var inventory_state: Dictionary = {}


func is_host_bundle() -> bool:
	return not campaign_state.is_empty()


func to_dict() -> Dictionary:
	return {
		"owner_player_id": String(owner_player_id),
		"campaign_state": campaign_state.duplicate(true),
		"partner_state": partner_state.duplicate(true),
		"inventory_state": inventory_state.duplicate(true),
	}
