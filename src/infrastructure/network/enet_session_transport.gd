class_name EnetSessionTransport
extends Node

signal session_started(hosting: bool)
signal connected_to_host
signal connection_failed(error: Error)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal host_lost
signal payload_received(peer_id: int, payload: PackedByteArray)

enum State {
	OFFLINE,
	HOSTING,
	CONNECTING,
	CONNECTED,
}

const SERVER_PEER_ID := 1
const MAX_CLIENTS := SessionRoster.MAX_PLAYERS - 1

var state: State = State.OFFLINE
var _peer: ENetMultiplayerPeer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func host(port: int, bind_address: String = "*") -> Error:
	if not _valid_port(port) or bind_address.is_empty():
		return ERR_INVALID_PARAMETER
	stop_session()
	_peer = ENetMultiplayerPeer.new()
	_peer.set_bind_ip(bind_address)
	var error := _peer.create_server(port, MAX_CLIENTS)
	if error != OK:
		_peer = null
		return error
	multiplayer.multiplayer_peer = _peer
	state = State.HOSTING
	session_started.emit(true)
	return OK


func join(address: String, port: int) -> Error:
	if address.strip_edges().is_empty() or not _valid_port(port):
		return ERR_INVALID_PARAMETER
	stop_session()
	_peer = ENetMultiplayerPeer.new()
	var error := _peer.create_client(address.strip_edges(), port)
	if error != OK:
		_peer = null
		return error
	multiplayer.multiplayer_peer = _peer
	state = State.CONNECTING
	return OK


func stop_session() -> void:
	if _peer != null:
		_peer.close()
	_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	state = State.OFFLINE


func send_payload(peer_id: int, payload: PackedByteArray, reliable: bool = true) -> Error:
	if (
		state == State.OFFLINE
		or peer_id <= 0
		or payload.is_empty()
		or payload.size() > NetworkEnvelope.MAX_PAYLOAD_BYTES
	):
		return ERR_INVALID_PARAMETER
	if reliable:
		_receive_reliable.rpc_id(peer_id, payload)
	else:
		_receive_unreliable.rpc_id(peer_id, payload)
	return OK


func is_host() -> bool:
	return state == State.HOSTING


func has_active_connection() -> bool:
	return state == State.HOSTING or state == State.CONNECTED


func local_peer_id() -> int:
	return multiplayer.get_unique_id() if state != State.OFFLINE else 0


@rpc("any_peer", "call_remote", "reliable", 0)
func _receive_reliable(payload: PackedByteArray) -> void:
	_emit_received_payload(payload)


@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func _receive_unreliable(payload: PackedByteArray) -> void:
	_emit_received_payload(payload)


func _emit_received_payload(payload: PackedByteArray) -> void:
	var sender := multiplayer.get_remote_sender_id()
	if sender > 0 and not payload.is_empty() and payload.size() <= NetworkEnvelope.MAX_PAYLOAD_BYTES:
		payload_received.emit(sender, payload)


func _on_peer_connected(peer_id: int) -> void:
	peer_joined.emit(peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	peer_left.emit(peer_id)


func _on_connected_to_server() -> void:
	state = State.CONNECTED
	connected_to_host.emit()
	session_started.emit(false)


func _on_connection_failed() -> void:
	stop_session()
	connection_failed.emit(ERR_CANT_CONNECT)


func _on_server_disconnected() -> void:
	stop_session()
	host_lost.emit()


func _valid_port(port: int) -> bool:
	return port >= 1024 and port <= 65535
