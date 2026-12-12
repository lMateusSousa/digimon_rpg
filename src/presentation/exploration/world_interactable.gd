class_name WorldInteractable
extends Area2D

@export var interaction_id: StringName = &"technical_interaction"
@export_multiline var technical_response := "INTERAÇÃO TÉCNICA VALIDADA."


func _ready() -> void:
	queue_redraw()


func interact() -> String:
	return technical_response


func _draw() -> void:
	# Marcador técnico: será substituído por arte e conteúdo aprovados.
	draw_rect(Rect2(-18.0, -22.0, 36.0, 44.0), Color("f0b85b"), true)
	draw_rect(Rect2(-13.0, -17.0, 26.0, 22.0), Color("19324a"), true)
	draw_circle(Vector2(0.0, 13.0), 3.0, Color("55d6be"))
