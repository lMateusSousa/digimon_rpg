class_name AreaTransition
extends Area2D

@export_file("*.tscn") var destination_scene: String
@export var transition_label := "PASSAGEM TÉCNICA"

var _transition_pending := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _transition_pending or body is not LabPlayer or destination_scene.is_empty():
		return
	_transition_pending = true
	call_deferred("_change_scene")


func _change_scene() -> void:
	var coop_session := get_node_or_null("/root/CoopSession")
	var error := ERR_UNAVAILABLE
	if coop_session != null:
		error = coop_session.call(
			"request_scene_transition", &"scene", destination_scene
		)
	else:
		error = get_tree().change_scene_to_file(destination_scene)
	if error != OK:
		_transition_pending = false
		if error != ERR_UNAUTHORIZED:
			push_error("Falha na transição técnica: %s" % error_string(error))


func _draw() -> void:
	# Portal técnico sem significado canônico.
	draw_rect(Rect2(-24.0, -38.0, 48.0, 76.0), Color("55d6be"), false, 4.0)
	draw_line(Vector2(-17.0, -28.0), Vector2(17.0, -28.0), Color("19324a"), 3.0)
