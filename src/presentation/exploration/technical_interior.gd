class_name TechnicalInterior
extends Node2D

const AREA_SIZE := Vector2(1152.0, 648.0)

@onready var player: LabPlayer = $Player
@onready var status_label: Label = $Interface/Margin/Panel/Content/Status
@onready var interact_button: Button = $Interface/Margin/Panel/Content/Interact
@onready var save_panel: ExplorationSavePanel = $Interface/SavePanel


func _ready() -> void:
	InputActions.ensure_defaults()
	var game_flow := get_node_or_null("/root/GameFlow")
	if game_flow != null:
		player.global_position = game_flow.call("consume_spawn", player.global_position)
	save_panel.configure(player, scene_file_path)
	interact_button.pressed.connect(player.try_interact)
	player.interaction_completed.connect(_on_interaction_completed)
	queue_redraw()


func _process(_delta: float) -> void:
	interact_button.disabled = not player.has_nearby_interactable()


func _on_interaction_completed(response: String) -> void:
	status_label.text = response


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, AREA_SIZE), Color("151126"), true)
	for x in range(0, int(AREA_SIZE.x) + 1, 32):
		draw_line(Vector2(x, 0), Vector2(x, AREA_SIZE.y), Color("282044"), 1.0)
	for y in range(0, int(AREA_SIZE.y) + 1, 32):
		draw_line(Vector2(0, y), Vector2(AREA_SIZE.x, y), Color("282044"), 1.0)
	draw_rect(Rect2(16, 16, AREA_SIZE.x - 32, AREA_SIZE.y - 32), Color("b678e6"), false, 2.0)
