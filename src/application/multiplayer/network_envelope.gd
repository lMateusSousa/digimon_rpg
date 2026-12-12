class_name NetworkEnvelope
extends RefCounted

const CURRENT_VERSION := 1
const MAX_PAYLOAD_BYTES := 64 * 1024

var version := CURRENT_VERSION
var sequence := 0
var sender_peer_id := 0
var message_type: StringName
var payload: Dictionary = {}


func is_valid() -> bool:
	return (
		version == CURRENT_VERSION
		and sequence >= 0
		and sender_peer_id > 0
		and not message_type.is_empty()
	)


func encode() -> PackedByteArray:
	if not is_valid():
		return PackedByteArray()
	var data := JSON.stringify({
		"version": version,
		"sequence": sequence,
		"sender_peer_id": sender_peer_id,
		"message_type": String(message_type),
		"payload": payload,
	}).to_utf8_buffer()
	return data if data.size() <= MAX_PAYLOAD_BYTES else PackedByteArray()


static func decode(data: PackedByteArray) -> NetworkEnvelope:
	if data.is_empty() or data.size() > MAX_PAYLOAD_BYTES:
		return null
	var parsed: Variant = JSON.parse_string(data.get_string_from_utf8())
	if parsed is not Dictionary:
		return null
	var envelope := NetworkEnvelope.new()
	envelope.version = int(parsed.get("version", 0))
	envelope.sequence = int(parsed.get("sequence", -1))
	envelope.sender_peer_id = int(parsed.get("sender_peer_id", 0))
	envelope.message_type = StringName(str(parsed.get("message_type", "")))
	var stored_payload: Variant = parsed.get("payload")
	if stored_payload is Dictionary:
		envelope.payload = stored_payload.duplicate(true)
	return envelope if envelope.is_valid() else null
