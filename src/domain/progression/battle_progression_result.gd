class_name BattleProgressionResult
extends RefCounted

var creature_id: StringName
var awarded_xp := 0
var previous_level := 1
var current_level := 1


func leveled_up() -> bool:
	return current_level > previous_level
