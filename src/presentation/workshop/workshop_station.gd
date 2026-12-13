class_name WorkshopStation
extends WorldInteractable

signal workshop_requested


func interact() -> String:
	workshop_requested.emit()
	return "OFICINA TÉCNICA ABERTA."


func _draw() -> void:
	# Marcador técnico; não representa uma oficina canônica.
	draw_rect(Rect2(-24.0, -24.0, 48.0, 48.0), Color("df8f3f"), true)
	draw_rect(Rect2(-17.0, -17.0, 34.0, 34.0), Color("182c46"), true)
	draw_circle(Vector2.ZERO, 10.0, Color("f4c95d"), false, 4.0)
	draw_line(Vector2(-13.0, 13.0), Vector2(13.0, -13.0), Color("55d6be"), 4.0)
