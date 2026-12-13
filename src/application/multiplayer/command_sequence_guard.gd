class_name CommandSequenceGuard
extends RefCounted

var _last_sequences: Dictionary[StringName, int] = {}


func accept(stable_player_id: StringName, sequence: int) -> bool:
	if stable_player_id.is_empty() or sequence < 0:
		return false
	var previous: int = _last_sequences.get(stable_player_id, -1)
	if sequence <= previous:
		return false
	_last_sequences[stable_player_id] = sequence
	return true


func last_sequence(stable_player_id: StringName) -> int:
	return _last_sequences.get(stable_player_id, -1)
