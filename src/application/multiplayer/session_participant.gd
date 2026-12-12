class_name SessionParticipant
extends RefCounted

var peer_id := 0
var partner_state_id: StringName


static func create(id: int, partner_id: StringName = &"") -> SessionParticipant:
	var participant := SessionParticipant.new()
	participant.peer_id = id
	participant.partner_state_id = partner_id
	return participant
