class_name OfflineSessionTransport
extends SessionTransport

var _active := false


func start_session(_options: Dictionary = {}) -> Error:
	_active = true
	return OK


func stop_session() -> void:
	_active = false


func send_payload(peer_id: int, payload: PackedByteArray) -> Error:
	if not _active:
		return ERR_UNCONFIGURED
	if peer_id != local_peer_id():
		return ERR_DOES_NOT_EXIST
	payload_received.emit(peer_id, payload)
	return OK


func is_online() -> bool:
	return false


func is_active() -> bool:
	return _active

