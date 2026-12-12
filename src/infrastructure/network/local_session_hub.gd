class_name LocalSessionHub
extends RefCounted

var _transports: Dictionary[int, InMemorySessionTransport] = {}
var _next_peer_id := 1


func register(transport: InMemorySessionTransport) -> int:
	if transport == null or _transports.size() >= SessionRoster.MAX_PLAYERS:
		return 0
	var peer_id := _next_peer_id
	_next_peer_id += 1
	for existing in _transports.values():
		existing.notify_peer_joined(peer_id)
		transport.notify_peer_joined(existing.assigned_peer_id())
	_transports[peer_id] = transport
	return peer_id


func unregister(peer_id: int) -> void:
	if not _transports.erase(peer_id):
		return
	for existing in _transports.values():
		existing.notify_peer_left(peer_id)


func deliver(sender_peer_id: int, target_peer_id: int, payload: PackedByteArray) -> Error:
	var target := _transports.get(target_peer_id) as InMemorySessionTransport
	if target == null:
		return ERR_DOES_NOT_EXIST
	target.receive_from_hub(sender_peer_id, payload)
	return OK
