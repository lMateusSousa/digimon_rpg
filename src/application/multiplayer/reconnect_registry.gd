class_name ReconnectRegistry
extends RefCounted

var grace_period_msec := 30_000
var _roster := SessionRoster.new()


func _init(configured_grace_period_msec: int = 30_000) -> void:
	grace_period_msec = maxi(configured_grace_period_msec, 0)


func register_new(
	peer_id: int,
	stable_player_id: StringName,
	partner_state_id: StringName,
	reconnect_token: String
) -> Error:
	if (
		peer_id <= 0
		or stable_player_id.is_empty()
		or reconnect_token.is_empty()
		or _roster.find_by_stable_id(stable_player_id) != null
	):
		return ERR_INVALID_PARAMETER
	var participant := SessionParticipant.create(peer_id, partner_state_id, stable_player_id)
	participant.reconnect_token = reconnect_token
	return _roster.add(participant)


func mark_disconnected(peer_id: int, now_msec: int) -> Error:
	var participant := _roster.participant(peer_id)
	if participant == null or now_msec < 0:
		return ERR_DOES_NOT_EXIST
	participant.connected = false
	participant.disconnected_at_msec = now_msec
	return OK


func reconnect(
	stable_player_id: StringName,
	reconnect_token: String,
	new_peer_id: int,
	now_msec: int
) -> Error:
	var participant := _roster.find_by_stable_id(stable_player_id)
	if participant == null or participant.connected:
		return ERR_DOES_NOT_EXIST
	if reconnect_token.is_empty() or reconnect_token != participant.reconnect_token:
		return ERR_UNAUTHORIZED
	if now_msec < participant.disconnected_at_msec:
		return ERR_INVALID_PARAMETER
	if now_msec - participant.disconnected_at_msec > grace_period_msec:
		return ERR_TIMEOUT
	var replace_error := _roster.replace_peer_id(participant, new_peer_id)
	if replace_error != OK:
		return replace_error
	participant.connected = true
	participant.disconnected_at_msec = -1
	return OK


func expire(now_msec: int) -> Array[StringName]:
	var expired: Array[StringName] = []
	for participant in _roster.all():
		if (
			not participant.connected
			and now_msec - participant.disconnected_at_msec > grace_period_msec
		):
			expired.append(participant.stable_player_id)
			_roster.remove(participant.peer_id)
	return expired


func roster() -> SessionRoster:
	return _roster
