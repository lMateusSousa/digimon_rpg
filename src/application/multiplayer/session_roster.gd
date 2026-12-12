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
