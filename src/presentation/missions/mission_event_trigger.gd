class_name MissionEventTrigger
extends Area2D

signal event_recorded(event_id: StringName)

@export var event_id: StringName = &"technical_trigger_event"
@export var amount := 1
@export var one_shot := true

var _triggered := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body is not LabPlayer or event_id.is_empty() or amount <= 0:
		return
	if one_shot and _triggered:
		return
	var session := get_node_or_null("/root/GameSession")
	if session == null:
		return
	session.call("record_mission_event", event_id, amount)
	_triggered = true
	event_recorded.emit(event_id)


func _draw() -> void:
	# Gatilho técnico; objetivos e apresentação finais virão dos dados narrativos.
	draw_rect(Rect2(-24, -24, 48, 48), Color("f0b85b"), false, 4.0)
	draw_line(Vector2(-14, 0), Vector2(14, 0), Color("f0b85b"), 4.0)
	draw_line(Vector2(0, -14), Vector2(0, 14), Color("f0b85b"), 4.0)
