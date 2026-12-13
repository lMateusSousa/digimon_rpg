class_name NetworkFoundationTest
extends RefCounted


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_envelope_round_trip(failures)
	_test_four_player_local_hub(failures)
	_test_command_sequence_guard(failures)
	_test_reconnect_registry(failures)
	_test_hybrid_persistence(failures)
	_test_local_guest_profile_repository(failures)
	return failures


static func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)


static func _test_envelope_round_trip(failures: Array[String]) -> void:
	var envelope := NetworkEnvelope.new()
	envelope.sequence = 7
	envelope.sender_peer_id = 1
	envelope.message_type = &"technical_command"
	envelope.payload = {"action": "placeholder"}
	var restored := NetworkEnvelope.decode(envelope.encode())
	_expect(restored != null, "Envelope válido deveria sobreviver ao codec.", failures)
	if restored != null:
		_expect(restored.sequence == 7, "Sequência de rede deveria persistir.", failures)
		_expect(restored.payload.get("action") == "placeholder", "Payload deveria persistir.", failures)


static func _test_four_player_local_hub(failures: Array[String]) -> void:
	var hub := LocalSessionHub.new()
	var transports: Array[InMemorySessionTransport] = []
	for _index in SessionRoster.MAX_PLAYERS:
		var transport := InMemorySessionTransport.new(hub)
		_expect(transport.start_session() == OK, "Hub local deveria aceitar até quatro jogadores.", failures)
		transports.append(transport)
	var overflow := InMemorySessionTransport.new(hub)
	_expect(overflow.start_session() != OK, "Hub local não deveria aceitar quinto jogador.", failures)
	var received := {"from": 0, "payload": PackedByteArray()}
	transports[1].payload_received.connect(func(peer_id: int, payload: PackedByteArray) -> void:
		received["from"] = peer_id
		received["payload"] = payload
	)
	var envelope := NetworkEnvelope.new()
	envelope.sender_peer_id = transports[0].local_peer_id()
	envelope.message_type = &"technical_command"
	_expect(
		transports[0].send_payload(transports[1].local_peer_id(), envelope.encode()) == OK,
		"Transporte local deveria entregar comando entre pares.", failures
	)
	_expect(received["from"] == transports[0].local_peer_id(), "Receptor deveria conhecer remetente.", failures)
	_expect(NetworkEnvelope.decode(received["payload"]) != null, "Comando entregue deveria permanecer válido.", failures)
	for transport in transports:
		transport.stop_session()


static func _test_command_sequence_guard(failures: Array[String]) -> void:
	var guard := CommandSequenceGuard.new()
	_expect(guard.accept(&"technical_player", 0), "Primeiro comando deveria ser aceito.", failures)
	_expect(not guard.accept(&"technical_player", 0), "Comando repetido deveria ser rejeitado.", failures)
	_expect(not guard.accept(&"technical_player", -1), "Sequência negativa deveria ser rejeitada.", failures)
	_expect(guard.accept(&"technical_player", 2), "Sequência posterior deveria ser aceita.", failures)


static func _test_reconnect_registry(failures: Array[String]) -> void:
	var registry := ReconnectRegistry.new(1_000)
	_expect(
		registry.register_new(2, &"technical_player", &"technical_partner", "technical_token") == OK,
		"Participante deveria entrar com identidade e token.", failures
	)
	_expect(registry.mark_disconnected(2, 5_000) == OK, "Desconexão deveria abrir janela de retorno.", failures)
	_expect(
		registry.reconnect(&"technical_player", "wrong", 3, 5_500) == ERR_UNAUTHORIZED,
		"Token incorreto deveria impedir reconexão.", failures
	)
	_expect(
		registry.reconnect(&"technical_player", "technical_token", 3, 5_500) == OK,
		"Mesmo participante deveria retornar dentro da janela.", failures
	)
	_expect(registry.roster().has(3), "Reconexão deveria substituir o peer transitório.", failures)


static func _test_hybrid_persistence(failures: Array[String]) -> void:
	var host := CoopPersistenceService.host_bundle(
		&"host", {"mission": "technical"}, {"xp": 10}, {"item": 1}
	)
	var guest := CoopPersistenceService.guest_bundle(
		&"guest", {"xp": 7}, {"item": 2}
	)
	_expect(host.is_host_bundle(), "Anfitrião deveria persistir campanha.", failures)
	_expect(not guest.is_host_bundle(), "Convidado não deveria persistir campanha do anfitrião.", failures)
	_expect(guest.partner_state.get("xp") == 7, "Convidado deveria persistir parceiro próprio.", failures)
	_expect(guest.inventory_state.get("item") == 2, "Convidado deveria persistir inventário próprio.", failures)


static func _test_local_guest_profile_repository(failures: Array[String]) -> void:
	var test_directory := "user://aurora_coop_profile_tests/profiles"
	var repository := LocalCoopProfileRepository.new(test_directory)
	var bundle := CoopPersistenceService.guest_bundle(
		&"technical_guest", {"id": "technical_partner", "xp": 12}, {"technical_item": 2}
	)
	_expect(repository.save_guest_profile(bundle) == OK, "Perfil do convidado deveria ser salvo.", failures)
	var loaded := repository.load_guest_profile(bundle.owner_player_id)
	_expect(loaded.succeeded(), "Perfil do convidado deveria ser carregado.", failures)
	if loaded.succeeded():
		_expect(loaded.bundle.campaign_state.is_empty(), "Perfil convidado não deveria conter campanha.", failures)
		_expect(loaded.bundle.partner_state.get("xp") == 12, "Parceiro convidado deveria persistir.", failures)
		_expect(loaded.bundle.inventory_state.get("technical_item") == 2, "Inventário convidado deveria persistir.", failures)
	_expect(repository.delete_guest_profile(bundle.owner_player_id) == OK, "Perfil técnico deveria ser removível.", failures)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_directory))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aurora_coop_profile_tests"))
