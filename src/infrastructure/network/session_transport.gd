class_name SessionTransport
extends RefCounted

signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal payload_received(peer_id: int, payload: PackedByteArray)


func start_session(_options: Dictionary = {}) -> Error:
	return ERR_UNAVAILABLE


func stop_session() -> void:
	pass


func send_payload(_peer_id: int, _payload: PackedByteArray) -> Error:
	return ERR_UNAVAILABLE


func is_online() -> bool:
	return false


func local_peer_id() -> int:
	return 1

