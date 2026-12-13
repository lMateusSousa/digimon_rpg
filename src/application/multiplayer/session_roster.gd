class_name SessionRoster
extends RefCounted

const MAX_PLAYERS := 4

var _participants: Dictionary[int, SessionParticipant] = {}


func add(participant: SessionParticipant) -> Error:
	if participant == null or participant.peer_id <= 0:
		return ERR_INVALID_PARAMETER
	if _participants.has(participant.peer_id):
		return ERR_ALREADY_EXISTS
	if _participants.size() >= MAX_PLAYERS:
		return ERR_OUT_OF_MEMORY
	_participants[participant.peer_id] = participant
	return OK


func remove(peer_id: int) -> void:
	_participants.erase(peer_id)


func count() -> int:
	return _participants.size()


func has(peer_id: int) -> bool:
	return _participants.has(peer_id)


func participant(peer_id: int) -> SessionParticipant:
	return _participants.get(peer_id) as SessionParticipant


func find_by_stable_id(stable_id: StringName) -> SessionParticipant:
	for stored in _participants.values():
		var participant_state := stored as SessionParticipant
		if participant_state.stable_player_id == stable_id:
			return participant_state
	return null


func replace_peer_id(participant_state: SessionParticipant, new_peer_id: int) -> Error:
	if participant_state == null or new_peer_id <= 0 or _participants.has(new_peer_id):
		return ERR_INVALID_PARAMETER
	_participants.erase(participant_state.peer_id)
	participant_state.peer_id = new_peer_id
	_participants[new_peer_id] = participant_state
	return OK


func all() -> Array[SessionParticipant]:
	var result: Array[SessionParticipant] = []
	for stored in _participants.values():
		result.append(stored as SessionParticipant)
	result.sort_custom(func(left: SessionParticipant, right: SessionParticipant) -> bool:
		return left.peer_id < right.peer_id
	)
	return result
