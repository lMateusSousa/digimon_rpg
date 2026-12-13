class_name CoopPersistenceService
extends RefCounted


static func host_bundle(
	owner_player_id: StringName,
	campaign_state: Dictionary,
	partner_state: Dictionary,
	inventory_state: Dictionary
) -> CoopPersistenceBundle:
	var bundle := CoopPersistenceBundle.new()
	if owner_player_id.is_empty():
		return bundle
	bundle.owner_player_id = owner_player_id
	bundle.campaign_state = campaign_state.duplicate(true)
	bundle.partner_state = partner_state.duplicate(true)
	bundle.inventory_state = inventory_state.duplicate(true)
	return bundle


static func guest_bundle(
	owner_player_id: StringName,
	partner_state: Dictionary,
	inventory_state: Dictionary
) -> CoopPersistenceBundle:
	var bundle := CoopPersistenceBundle.new()
	if owner_player_id.is_empty():
		return bundle
	bundle.owner_player_id = owner_player_id
	bundle.partner_state = partner_state.duplicate(true)
	bundle.inventory_state = inventory_state.duplicate(true)
	return bundle
