extends SceneTree

var _role := ""
var _port := 27841
var _client_phase := 0
var _saved_token := ""
var _coordinator: Node
var _host_transition_requested := false


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--role="):
			_role = argument.trim_prefix("--role=")
		elif argument.begins_with("--port="):
			_port = int(argument.trim_prefix("--port="))
	call_deferred("_start_test")


func _start_test() -> void:
	await process_frame
	_coordinator = root.get_node_or_null("CoopSession")
	if _coordinator == null or _role not in ["host", "client"]:
		_finish(false, "configuração inválida")
		return
	_coordinator.snapshot_received.connect(_on_snapshot_received)
	_coordinator.remote_presence_changed.connect(_on_remote_presence_changed)
	_coordinator.scene_transition_committed.connect(_on_scene_transition_committed)
	get_root().get_node("NetworkSession").connection_failed.connect(
		func(_error: Error) -> void: _finish(false, "conexão falhou")
	)
	if _role == "host":
		var error: Error = _coordinator.call(
			"host_session", &"process_host", &"host_partner", _port
		)
		if error != OK:
			_finish(false, "host não iniciou: %s" % error_string(error))
	else:
		var error: Error = _coordinator.call(
			"join_session", "127.0.0.1", _port,
			&"process_client", &"client_partner", ""
		)
		if error != OK:
			_finish(false, "cliente não iniciou: %s" % error_string(error))
	_timeout()


func _on_snapshot_received(_snapshot: Dictionary) -> void:
	if _role != "client":
		return
	if _client_phase == 0:
		_saved_token = str(_coordinator.call("local_reconnect_token"))
		if _saved_token.is_empty():
			_finish(false, "token não recebido")
			return
		_client_phase = 1
		_coordinator.call("disconnect_session")
		await create_timer(0.25).timeout
		var error: Error = _coordinator.call(
			"join_session", "127.0.0.1", _port,
			&"process_client", &"client_partner", _saved_token
		)
		if error != OK:
			_finish(false, "reconexão não iniciou: %s" % error_string(error))
		return
	if _client_phase == 1:
		_client_phase = 2
		var presence_error: Error = _coordinator.call(
			"submit_presence",
			"res://src/presentation/lab/lab_world.tscn",
			Vector2(420.0, 240.0)
		)
		if presence_error != OK:
			_finish(false, "presença não enviada")
			return


func _on_remote_presence_changed(stable_player_id: StringName, presence: Dictionary) -> void:
	if _role != "host" or stable_player_id != &"process_client":
		return
	var position: Array = presence.get("position", [])
	if (
		position.size() == 2
		and int(position[0]) == 420
		and int(position[1]) == 240
		and not _host_transition_requested
	):
		_host_transition_requested = true
		var error: Error = _coordinator.call(
			"request_scene_transition",
			&"battle",
			"res://src/presentation/battle/technical_battle.tscn",
			Vector2.ZERO,
			"res://src/presentation/lab/lab_world.tscn",
			Vector2(1000.0, 450.0)
		)
		if error != OK:
			_finish(false, "transição autoritativa falhou: %s" % error_string(error))


func _on_scene_transition_committed(_transition_id: int, scene_path: String) -> void:
	if scene_path != "res://src/presentation/battle/technical_battle.tscn":
		return
	if current_scene == null or current_scene.scene_file_path != scene_path:
		_finish(false, "commit recebido na cena incorreta")
		return
	if _role == "host":
		await create_timer(0.75).timeout
	_finish(true, "%s confirmou transição após reconexão" % _role)


func _timeout() -> void:
	await create_timer(12.0).timeout
	_finish(false, "tempo limite")


func _finish(succeeded: bool, detail: String) -> void:
	print("ENET PROCESS TEST %s: %s — %s" % [
		_role.to_upper(), "OK" if succeeded else "FAIL", detail,
	])
	quit(0 if succeeded else 1)
