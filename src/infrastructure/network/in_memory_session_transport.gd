class_name InMemorySessionTransport
extends SessionTransport

var _hub: LocalSessionHub
var _peer_id := 0


func _init(hub: LocalSessionHub = null) -> void:
	_hub = hub


func start_session(_options: Dictionary = {}) -> Error:
	if _hub == null:
		return ERR_UNCONFIGURED
	_peer_id = _hub.register(self)
	return OK if _peer_id > 0 else ERR_CANT_CREATE


func stop_session() -> void:
	if _hub != null and _peer_id > 0:
		_hub.unregister(_peer_id)
	_peer_id = 0


func send_payload(peer_id: int, payload: PackedByteArray) -> Error:
	if _peer_id <= 0 or payload.is_empty() or payload.size() > NetworkEnvelope.MAX_PAYLOAD_BYTES:
		return ERR_INVALID_DATA
	return _hub.deliver(_peer_id, peer_id, payload)


func is_online() -> bool:
	return _peer_id > 0


func local_peer_id() -> int:
	return _peer_id


func assigned_peer_id() -> int:
	return _peer_id


func notify_peer_joined(peer_id: int) -> void:
	peer_joined.emit(peer_id)


func notify_peer_left(peer_id: int) -> void:
	peer_left.emit(peer_id)


func receive_from_hub(sender_peer_id: int, payload: PackedByteArray) -> void:
	payload_received.emit(sender_peer_id, payload)
