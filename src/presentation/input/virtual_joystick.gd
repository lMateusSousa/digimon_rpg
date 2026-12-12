class_name TouchMovementPad
extends Control

@export var radius := 64.0
@export_range(0.0, 1.0, 0.01) var dead_zone := 0.18

var _pointer_id := -1
var _mouse_active := false
var _knob := Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2.ONE * radius * 2.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _pointer_id == -1:
			_pointer_id = event.index
			_update_from_local(event.position)
		elif not event.pressed and event.index == _pointer_id:
			_pointer_id = -1
			_release_actions()
	elif event is InputEventScreenDrag and event.index == _pointer_id:
		_update_from_local(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_active = event.pressed
		if _mouse_active:
			_update_from_local(event.position)
		else:
			_release_actions()
	elif event is InputEventMouseMotion and _mouse_active:
		_update_from_local(event.position)


func _exit_tree() -> void:
	_release_actions()


func _update_from_local(local_position: Vector2) -> void:
	var center := size * 0.5
	var raw := local_position - center
	_knob = raw.limit_length(radius)
	var direction := _knob / radius
	if direction.length() < dead_zone:
		direction = Vector2.ZERO
	_apply_direction(direction)
	queue_redraw()


func _apply_direction(direction: Vector2) -> void:
	_set_action(InputActions.MOVE_LEFT, maxf(-direction.x, 0.0))
	_set_action(InputActions.MOVE_RIGHT, maxf(direction.x, 0.0))
	_set_action(InputActions.MOVE_UP, maxf(-direction.y, 0.0))
	_set_action(InputActions.MOVE_DOWN, maxf(direction.y, 0.0))


func _set_action(action: StringName, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _release_actions() -> void:
	_knob = Vector2.ZERO
	_apply_direction(Vector2.ZERO)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, radius, Color(0.10, 0.20, 0.29, 0.62))
	draw_arc(center, radius - 2.0, 0.0, TAU, 48, Color(0.33, 0.84, 0.75, 0.8), 3.0)
	draw_circle(center + _knob, radius * 0.38, Color(0.33, 0.84, 0.75, 0.85))
