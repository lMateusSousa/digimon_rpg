class_name NetworkFoundationTest
extends RefCounted


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_envelope_round_trip(failures)
	_test_four_player_local_hub(failures)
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
