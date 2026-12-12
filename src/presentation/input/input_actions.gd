class_name InputActions
extends RefCounted

const MOVE_LEFT: StringName = &"move_left"
const MOVE_RIGHT: StringName = &"move_right"
const MOVE_UP: StringName = &"move_up"
const MOVE_DOWN: StringName = &"move_down"
const INTERACT: StringName = &"interact"
const LAB_ATTACK: StringName = &"lab_attack"
const LAB_TECHNIQUE: StringName = &"lab_technique"
const LAB_DEFEND: StringName = &"lab_defend"


static func ensure_defaults() -> void:
	_ensure_action(MOVE_LEFT, [KEY_A, KEY_LEFT])
	_ensure_action(MOVE_RIGHT, [KEY_D, KEY_RIGHT])
	_ensure_action(MOVE_UP, [KEY_W, KEY_UP])
	_ensure_action(MOVE_DOWN, [KEY_S, KEY_DOWN])
	_ensure_action(INTERACT, [KEY_E, KEY_ENTER])
	_ensure_action(LAB_ATTACK, [KEY_J])
	_ensure_action(LAB_TECHNIQUE, [KEY_K])
	_ensure_action(LAB_DEFEND, [KEY_L])


static func _ensure_action(action: StringName, keys: Array[Key]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	if not InputMap.action_get_events(action).is_empty():
		return
	for keycode in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action, event)

