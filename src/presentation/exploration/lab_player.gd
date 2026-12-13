class_name LabPlayer
extends CharacterBody2D

signal interaction_completed(response: String)

@export var movement_speed := 180.0
@export var movement_bounds := Rect2(32.0, 32.0, 1536.0, 836.0)

var movement_input: MovementInput = LocalMovementInput.new()

@onready var interaction_detector: Area2D = $InteractionDetector


func _ready() -> void:
	queue_redraw()


func _physics_process(_delta: float) -> void:
	var direction := movement_input.get_vector()
	velocity = direction * movement_speed
	move_and_slide()
	global_position.x = clampf(global_position.x, movement_bounds.position.x, movement_bounds.end.x)
	global_position.y = clampf(global_position.y, movement_bounds.position.y, movement_bounds.end.y)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.INTERACT):
		try_interact()


func try_interact() -> bool:
	var interactable := nearest_interactable()
	if interactable == null:
		return false
	var response: String = str(interactable.call("interact"))
	interaction_completed.emit(response)
	return true


func has_nearby_interactable() -> bool:
	return nearest_interactable() != null


func nearest_interactable() -> Area2D:
	var nearest: Area2D
	var nearest_distance := INF
	for area in interaction_detector.get_overlapping_areas():
		if not area.has_method("interact"):
			continue
		var distance := global_position.distance_squared_to(area.global_position)
		if distance < nearest_distance:
			nearest = area
			nearest_distance = distance
	return nearest


func _draw() -> void:
	# A apresentação é responsabilidade do TamerAvatar em camadas.
	pass

