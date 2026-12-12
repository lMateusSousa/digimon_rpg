class_name TrainingStation
extends WorldInteractable

signal station_requested


func interact() -> String:
	station_requested.emit()
	return "ESTAÇÃO TÉCNICA DE TREINAMENTO ABERTA."


func _draw() -> void:
	# Marcador técnico; não representa instalação canônica.
	draw_rect(Rect2(-24.0, -24.0, 48.0, 48.0), Color("805ad5"), true)
	draw_rect(Rect2(-17.0, -17.0, 34.0, 34.0), Color("182c46"), true)
	draw_line(Vector2(-10.0, 0.0), Vector2(10.0, 0.0), Color("55d6be"), 4.0)
	draw_line(Vector2(0.0, -10.0), Vector2(0.0, 10.0), Color("55d6be"), 4.0)
