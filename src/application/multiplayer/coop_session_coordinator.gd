extends Node

signal status_changed(message: String)
signal roster_changed(participants: Array[Dictionary])
signal snapshot_received(snapshot: Dictionary)
signal remote_presence_changed(stable_player_id: StringName, presence: Dictionary)
signal session_ended(reason: String)
signal scene_transition_started(transition_id: int, scene_path: String)
signal scene_transition_committed(transition_id: int, scene_path: String)

const RECONNECT_GRACE_MSEC := 30_000
const MAX_PRESENCE_STEP := 256.0

var _registry := ReconnectRegistry.new(RECONNECT_GRACE_MSEC)
var _sequence_guard := CommandSequenceGuard.new()
var _next_sequence := 0
var _local_stable_player_id: StringName
var _local_partner_state_id: StringName
var _local_reconnect_token := ""
var _pending_join := false
var _presence_by_player: Dictionary[StringName, Dictionary] = {}
var _hosting := false
var _profile_repository := LocalCoopProfileRepository.new()
var _next_transition_id := 1
var _pending_transition: Dictionary = {}
var _transition_expected: Dictionary[StringName, bool] = {}
var _transition_ready: Dictionary[StringName, bool] = {}
var _current_transition_committed := true
@onready var _network_session: EnetSessionTransport = get_node("/root/NetworkSession")


func _ready() -> void:
	_network_session.connected_to_host.connect(_on_connected_to_host)
	_network_session.connection_failed.connect(_on_connection_failed)
	_network_session.peer_left.connect(_on_peer_left)
	_network_session.host_lost.connect(_on_host_lost)
	_network_session.payload_received.connect(_on_payload_received)
	get_tree().scene_changed.connect(_on_scene_changed)


func host_session(
	stable_player_id: StringName,
	partner_state_id: StringName,
	port: int
) -> Error:
	if not _valid_identifier(stable_player_id) or not _valid_identifier(partner_state_id):
		return ERR_INVALID_PARAMETER
	reset_session(false)
	_local_stable_player_id = stable_player_id
	_local_partner_state_id = partner_state_id
	_local_reconnect_token = _generate_token()
	_hosting = true
	var error := _network_session.host(port)
	if error != OK:
		status_changed.emit("FALHA AO HOSPEDAR: %s" % error_string(error))
		return error
	_registry.register_new(
		EnetSessionTransport.SERVER_PEER_ID,
		_local_stable_player_id,
		_local_partner_state_id,
		_local_reconnect_token
	)
	status_changed.emit("SESSÃO CRIADA • PORTA UDP %d" % port)
	_emit_roster()
	return OK


func join_session(
	address: String,
	port: int,
	stable_player_id: StringName,
	partner_state_id: StringName,
	reconnect_token: String = ""
) -> Error:
	if not _valid_identifier(stable_player_id) or not _valid_identifier(partner_state_id):
		return ERR_INVALID_PARAMETER
	reset_session(false)
	_local_stable_player_id = stable_player_id
	_local_partner_state_id = partner_state_id
	_local_reconnect_token = reconnect_token
	_hosting = false
	_load_local_guest_profile(stable_player_id)
	_pending_join = true
	var error := _network_session.join(address, port)
	if error != OK:
		_pending_join = false
		status_changed.emit("FALHA AO CONECTAR: %s" % error_string(error))
		return error
	status_changed.emit("CONECTANDO A %s:%d..." % [address, port])
	return OK


func disconnect_session() -> void:
	reset_session(true)


func reset_session(emit_status: bool = true) -> void:
	if _network_session.has_active_connection() and not _hosting:
		_persist_local_guest_profile()
	_network_session.stop_session()
	_registry = ReconnectRegistry.new(RECONNECT_GRACE_MSEC)
	_sequence_guard = CommandSequenceGuard.new()
	_next_sequence = 0
	_pending_join = false
	_presence_by_player.clear()
	_hosting = false
	_pending_transition.clear()
	_transition_expected.clear()
	_transition_ready.clear()
	_current_transition_committed = true
	if emit_status:
		status_changed.emit("SESSÃO ENCERRADA")
		roster_changed.emit([])


func submit_presence(scene_path: String, position: Vector2) -> Error:
	if not _network_session.has_active_connection() or scene_path.is_empty():
		return ERR_UNCONFIGURED
	var presence := {
		"scene_path": scene_path,
		"position": [position.x, position.y],
	}
	if _network_session.is_host():
		_accept_and_broadcast_presence(_local_stable_player_id, presence)
		return OK
	return _send_envelope(
		EnetSessionTransport.SERVER_PEER_ID,
		&"presence_command",
		{"stable_player_id": String(_local_stable_player_id), "presence": presence},
		false
	)


func local_reconnect_token() -> String:
	return _local_reconnect_token


func participants() -> Array[Dictionary]:
	return _serialized_roster()


func local_stable_player_id() -> StringName:
	return _local_stable_player_id


func request_scene_transition(
	mode: StringName,
	destination_scene: String,
	spawn_position: Vector2 = Vector2.ZERO,
	return_scene_path: String = "",
	return_position: Vector2 = Vector2.ZERO
) -> Error:
	var transition := {
		"mode": String(mode),
		"destination_scene": destination_scene,
		"spawn_position": [spawn_position.x, spawn_position.y],
		"return_scene_path": return_scene_path,
		"return_position": [return_position.x, return_position.y],
	}
	if not _network_session.has_active_connection():
		return _apply_transition(transition)
	if not _network_session.is_host():
		return ERR_UNAUTHORIZED
	return _begin_authoritative_transition(transition)


func request_battle_return() -> Error:
	var game_flow := get_node_or_null("/root/GameFlow")
	if game_flow == null:
		return ERR_UNAVAILABLE
	var destination: String = game_flow.call("return_scene_path")
	var return_position: Vector2 = game_flow.call("return_position")
	return request_scene_transition(
		&"battle_return", destination, return_position
	)


func wait_for_current_transition() -> void:
	if _pending_transition.is_empty() or _current_transition_committed:
		return
	await scene_transition_committed


func _on_connected_to_host() -> void:
	if not _pending_join:
		return
	_send_envelope(EnetSessionTransport.SERVER_PEER_ID, &"handshake_request", {
		"stable_player_id": String(_local_stable_player_id),
		"partner_state_id": String(_local_partner_state_id),
		"reconnect_token": _local_reconnect_token,
	})
	status_changed.emit("CONECTADO • VALIDANDO SESSÃO...")


func _on_connection_failed(_error: Error) -> void:
	_pending_join = false
	status_changed.emit("CONEXÃO RECUSADA OU INDISPONÍVEL")


func _on_peer_left(peer_id: int) -> void:
	if not _network_session.is_host():
		return
	if _registry.mark_disconnected(peer_id, Time.get_ticks_msec()) == OK:
		status_changed.emit("PARTICIPANTE DESCONECTADO • AGUARDANDO RETORNO")
		_emit_roster()
		_refresh_transition_expectations()
		_check_transition_ready()


func _on_host_lost() -> void:
	_persist_local_guest_profile()
	_pending_join = false
	status_changed.emit("ANFITRIÃO DESCONECTADO • SESSÃO ENCERRADA")
	session_ended.emit("host_disconnected")
	roster_changed.emit([])


func _on_payload_received(peer_id: int, payload: PackedByteArray) -> void:
	var envelope := NetworkEnvelope.decode(payload)
	if envelope == null or envelope.sender_peer_id != peer_id:
		return
	match envelope.message_type:
		&"handshake_request":
			if _network_session.is_host():
				_handle_handshake(peer_id, envelope.payload)
		&"handshake_accepted":
			if not _network_session.is_host():
				_handle_handshake_accepted(envelope.payload)
		&"handshake_rejected":
			status_changed.emit("ENTRADA RECUSADA: %s" % str(envelope.payload.get("reason", "invalid")))
			_network_session.stop_session()
		&"roster_snapshot":
			if not _network_session.is_host():
				roster_changed.emit(_dictionary_array(envelope.payload.get("participants")))
		&"presence_command":
			if _network_session.is_host():
				_handle_presence_command(peer_id, envelope)
		&"presence_state":
			if not _network_session.is_host():
				_handle_presence_state(envelope.payload)
		&"scene_transition":
			if not _network_session.is_host():
				_receive_scene_transition(envelope.payload)
		&"scene_ready":
			if _network_session.is_host():
				_handle_scene_ready(peer_id, envelope.payload)
		&"scene_committed":
			if not _network_session.is_host():
				_receive_scene_committed(envelope.payload)


func _handle_handshake(peer_id: int, payload: Dictionary) -> void:
	var stable_id := StringName(str(payload.get("stable_player_id", "")))
	var partner_id := StringName(str(payload.get("partner_state_id", "")))
	var token := str(payload.get("reconnect_token", ""))
	if not _valid_identifier(stable_id) or not _valid_identifier(partner_id):
		_send_envelope(peer_id, &"handshake_rejected", {"reason": "invalid_identity"})
		return
	var existing := _registry.roster().find_by_stable_id(stable_id)
	var error := OK
	if existing != null:
		error = _registry.reconnect(stable_id, token, peer_id, Time.get_ticks_msec())
	else:
		token = _generate_token()
		error = _registry.register_new(peer_id, stable_id, partner_id, token)
	if error != OK:
		_send_envelope(peer_id, &"handshake_rejected", {"reason": error_string(error)})
		return
	_send_envelope(peer_id, &"handshake_accepted", {
		"reconnect_token": token,
		"snapshot": _authoritative_snapshot(),
	})
	status_changed.emit("PARTICIPANTE VALIDADO: %s" % String(stable_id))
	_emit_roster()


func _handle_handshake_accepted(payload: Dictionary) -> void:
	_pending_join = false
	_local_reconnect_token = str(payload.get("reconnect_token", ""))
	var snapshot_value: Variant = payload.get("snapshot")
	var snapshot: Dictionary = snapshot_value if snapshot_value is Dictionary else {}
	status_changed.emit("SESSÃO VALIDADA • TOKEN DE RETORNO RECEBIDO")
	snapshot_received.emit(snapshot)
	roster_changed.emit(_dictionary_array(snapshot.get("participants")))
	var pending_value: Variant = snapshot.get("pending_transition")
	if pending_value is Dictionary and not pending_value.is_empty():
		_receive_scene_transition(pending_value)
		if bool(snapshot.get("transition_committed", false)):
			_current_transition_committed = true


func _handle_presence_command(peer_id: int, envelope: NetworkEnvelope) -> void:
	var participant := _registry.roster().participant(peer_id)
	if participant == null or not _sequence_guard.accept(participant.stable_player_id, envelope.sequence):
		return
	var claimed_id := StringName(str(envelope.payload.get("stable_player_id", "")))
	var presence_value: Variant = envelope.payload.get("presence")
	if claimed_id != participant.stable_player_id or presence_value is not Dictionary:
		return
	_accept_and_broadcast_presence(participant.stable_player_id, presence_value)


func _accept_and_broadcast_presence(stable_id: StringName, presence: Dictionary) -> void:
	if not _valid_presence(presence) or not _presence_step_is_valid(stable_id, presence):
		return
	_presence_by_player[stable_id] = presence.duplicate(true)
	remote_presence_changed.emit(stable_id, presence)
	if _network_session.is_host():
		for participant in _registry.roster().all():
			if participant.peer_id == EnetSessionTransport.SERVER_PEER_ID or not participant.connected:
				continue
			_send_envelope(participant.peer_id, &"presence_state", {
				"stable_player_id": String(stable_id),
				"presence": presence,
			}, false)


func _handle_presence_state(payload: Dictionary) -> void:
	var stable_id := StringName(str(payload.get("stable_player_id", "")))
	var presence_value: Variant = payload.get("presence")
	if stable_id.is_empty() or presence_value is not Dictionary or not _valid_presence(presence_value):
		return
	_presence_by_player[stable_id] = presence_value.duplicate(true)
	remote_presence_changed.emit(stable_id, presence_value)


func _send_envelope(
	peer_id: int,
	message_type: StringName,
	payload: Dictionary,
	reliable: bool = true
) -> Error:
	var envelope := NetworkEnvelope.new()
	envelope.sequence = _next_sequence
	_next_sequence += 1
	envelope.sender_peer_id = _network_session.local_peer_id()
	envelope.message_type = message_type
	envelope.payload = payload.duplicate(true)
	return _network_session.send_payload(peer_id, envelope.encode(), reliable)


func _emit_roster() -> void:
	var serialized := _serialized_roster()
	roster_changed.emit(serialized)
	if not _network_session.is_host():
		return
	for participant in _registry.roster().all():
		if participant.peer_id != EnetSessionTransport.SERVER_PEER_ID and participant.connected:
			_send_envelope(participant.peer_id, &"roster_snapshot", {"participants": serialized})


func _serialized_roster() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for participant in _registry.roster().all():
		result.append({
			"peer_id": participant.peer_id,
			"stable_player_id": String(participant.stable_player_id),
			"partner_state_id": String(participant.partner_state_id),
			"connected": participant.connected,
		})
	return result


func _authoritative_snapshot() -> Dictionary:
	var scene_path := ""
	if get_tree().current_scene != null:
		scene_path = get_tree().current_scene.scene_file_path
	return {
		"scene_path": scene_path,
		"participants": _serialized_roster(),
		"presence": _presence_by_player.duplicate(true),
		"protocol_version": NetworkEnvelope.CURRENT_VERSION,
		"pending_transition": _pending_transition.duplicate(true),
		"transition_committed": _current_transition_committed,
	}


func _valid_presence(presence: Dictionary) -> bool:
	var scene_path := str(presence.get("scene_path", ""))
	var position: Variant = presence.get("position")
	return (
		scene_path.begins_with("res://src/presentation/")
		and position is Array
		and position.size() == 2
		and is_finite(float(position[0]))
		and is_finite(float(position[1]))
	)


func _presence_step_is_valid(stable_id: StringName, presence: Dictionary) -> bool:
	if not _presence_by_player.has(stable_id):
		return true
	var previous: Dictionary = _presence_by_player[stable_id]
	if str(previous.get("scene_path", "")) != str(presence.get("scene_path", "")):
		return true
	var previous_position: Array = previous.get("position", [])
	var next_position: Array = presence.get("position", [])
	if previous_position.size() != 2 or next_position.size() != 2:
		return false
	return Vector2(
		float(previous_position[0]), float(previous_position[1])
	).distance_to(Vector2(float(next_position[0]), float(next_position[1]))) <= MAX_PRESENCE_STEP


func _generate_token() -> String:
	return Crypto.new().generate_random_bytes(24).hex_encode()


func _valid_identifier(identifier: StringName) -> bool:
	var value := String(identifier)
	if value.is_empty() or value.length() > 64:
		return false
	for character in value:
		if not (
			character >= "a" and character <= "z"
			or character >= "0" and character <= "9"
			or character == "_"
		):
			return false
	return true


func _dictionary_array(value: Variant) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if value is Array:
		for entry in value:
			if entry is Dictionary:
				result.append(entry.duplicate(true))
	return result


func _begin_authoritative_transition(transition: Dictionary) -> Error:
	if not _pending_transition.is_empty() and not _current_transition_committed:
		return ERR_BUSY
	transition["transition_id"] = _next_transition_id
	_next_transition_id += 1
	_pending_transition = transition.duplicate(true)
	_current_transition_committed = false
	_transition_expected.clear()
	_transition_ready.clear()
	_refresh_transition_expectations()
	for participant in _registry.roster().all():
		if participant.peer_id == EnetSessionTransport.SERVER_PEER_ID or not participant.connected:
			continue
		_send_envelope(participant.peer_id, &"scene_transition", _pending_transition)
	scene_transition_started.emit(
		int(_pending_transition["transition_id"]),
		str(_pending_transition.get("destination_scene", ""))
	)
	var error := _apply_transition(_pending_transition)
	if error != OK:
		_pending_transition.clear()
		_current_transition_committed = true
	return error


func _receive_scene_transition(transition: Dictionary) -> void:
	if not _valid_transition(transition):
		return
	var received_id := int(transition.get("transition_id", 0))
	var current_id := int(_pending_transition.get("transition_id", 0))
	if received_id < current_id:
		return
	_pending_transition = transition.duplicate(true)
	_current_transition_committed = false
	scene_transition_started.emit(
		received_id, str(transition.get("destination_scene", ""))
	)
	_apply_transition(_pending_transition)


func _on_scene_changed() -> void:
	if _pending_transition.is_empty() or _current_transition_committed:
		return
	var destination := str(_pending_transition.get("destination_scene", ""))
	if get_tree().current_scene == null or get_tree().current_scene.scene_file_path != destination:
		return
	var transition_id := int(_pending_transition.get("transition_id", 0))
	if _network_session.is_host():
		_transition_ready[_local_stable_player_id] = true
		_check_transition_ready()
	else:
		_send_envelope(EnetSessionTransport.SERVER_PEER_ID, &"scene_ready", {
			"transition_id": transition_id,
			"scene_path": destination,
		})


func _handle_scene_ready(peer_id: int, payload: Dictionary) -> void:
	var participant := _registry.roster().participant(peer_id)
	if participant == null or _pending_transition.is_empty():
		return
	if (
		int(payload.get("transition_id", 0))
		!= int(_pending_transition.get("transition_id", 0))
		or str(payload.get("scene_path", ""))
		!= str(_pending_transition.get("destination_scene", ""))
	):
		return
	_transition_ready[participant.stable_player_id] = true
	_check_transition_ready()


func _check_transition_ready() -> void:
	if not _network_session.is_host() or _pending_transition.is_empty():
		return
	for stable_id in _transition_expected:
		if not _transition_ready.get(stable_id, false):
			return
	_current_transition_committed = true
	var transition_id := int(_pending_transition.get("transition_id", 0))
	var destination := str(_pending_transition.get("destination_scene", ""))
	for participant in _registry.roster().all():
		if participant.peer_id != EnetSessionTransport.SERVER_PEER_ID and participant.connected:
			_send_envelope(participant.peer_id, &"scene_committed", {
				"transition_id": transition_id,
				"scene_path": destination,
			})
	scene_transition_committed.emit(transition_id, destination)


func _receive_scene_committed(payload: Dictionary) -> void:
	if _pending_transition.is_empty():
		return
	if (
		int(payload.get("transition_id", 0))
		!= int(_pending_transition.get("transition_id", 0))
	):
		return
	_current_transition_committed = true
	scene_transition_committed.emit(
		int(payload.get("transition_id", 0)),
		str(payload.get("scene_path", ""))
	)


func _refresh_transition_expectations() -> void:
	_transition_expected.clear()
	for participant in _registry.roster().all():
		if participant.connected:
			_transition_expected[participant.stable_player_id] = true


func _apply_transition(transition: Dictionary) -> Error:
	if not _valid_transition(transition):
		return ERR_INVALID_PARAMETER
	var game_flow := get_node_or_null("/root/GameFlow")
	if game_flow == null:
		return ERR_UNAVAILABLE
	return game_flow.call("apply_session_transition", transition)


func _valid_transition(transition: Dictionary) -> bool:
	var mode := StringName(str(transition.get("mode", "")))
	var destination := str(transition.get("destination_scene", ""))
	if mode not in [&"scene", &"travel", &"battle", &"battle_return"]:
		return false
	if (
		not destination.begins_with("res://src/presentation/")
		or not destination.ends_with(".tscn")
		or not ResourceLoader.exists(destination)
	):
		return false
	if mode == &"battle":
		var return_path := str(transition.get("return_scene_path", ""))
		return (
			return_path.begins_with("res://src/presentation/")
			and return_path.ends_with(".tscn")
			and ResourceLoader.exists(return_path)
		)
	return true


func _load_local_guest_profile(stable_player_id: StringName) -> void:
	var loaded := _profile_repository.load_guest_profile(stable_player_id)
	if not loaded.succeeded():
		return
	var game_session := get_node_or_null("/root/GameSession")
	if game_session == null:
		return
	game_session.call("replace_inventory", loaded.bundle.inventory_state)
	if not loaded.bundle.partner_state.is_empty():
		var party: Array[Dictionary] = [loaded.bundle.partner_state]
		game_session.call("replace_creatures", party)


func _persist_local_guest_profile() -> Error:
	if _local_stable_player_id.is_empty():
		return ERR_INVALID_PARAMETER
	var game_session := get_node_or_null("/root/GameSession")
	if game_session == null:
		return ERR_UNAVAILABLE
	var partner_state := {}
	for creature: CreaturePersistentState in game_session.creatures:
		if creature.id == _local_partner_state_id:
			partner_state = creature.to_dict()
			break
	var bundle := CoopPersistenceService.guest_bundle(
		_local_stable_player_id,
		partner_state,
		game_session.call("inventory_to_dict")
	)
	return _profile_repository.save_guest_profile(bundle)
