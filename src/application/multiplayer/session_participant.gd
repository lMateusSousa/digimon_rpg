class_name SessionParticipant
extends RefCounted

var peer_id := 0
var stable_player_id: StringName
var partner_state_id: StringName
var reconnect_token := ""
var connected := true
var disconnected_at_msec := -1
var last_command_sequence := -1


static func create(
	id: int,
	partner_id: StringName = &"",
	stable_id: StringName = &""
) -> SessionParticipant:
	var participant := SessionParticipant.new()
	participant.peer_id = id
	participant.partner_state_id = partner_id
	participant.stable_player_id = stable_id
	return participant


func is_valid() -> bool:
	return peer_id > 0 and not stable_player_id.is_empty()
