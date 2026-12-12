class_name LabPlayer
extends CharacterBody2D

@export var movement_speed := 180.0
@export var movement_bounds := Rect2(32.0, 32.0, 1536.0, 836.0)

var movement_input: MovementInput = LocalMovementInput.new()


func _ready() -> void:
	queue_redraw()


func _physics_process(_delta: float) -> void:
	var direction := movement_input.get_vector()
	velocity = direction * movement_speed
	move_and_slide()
	global_position.x = clampf(global_position.x, movement_bounds.position.x, movement_bounds.end.x)
	global_position.y = clampf(global_position.y, movement_bounds.position.y, movement_bounds.end.y)


func _draw() -> void:
	# Avatar técnico: não representa protagonista ou criatura canônica.
	draw_circle(Vector2.ZERO, 16.0, Color("55d6be"))
	draw_circle(Vector2(0.0, -3.0), 8.0, Color("10273d"))
	draw_circle(Vector2(-3.0, -5.0), 1.5, Color.WHITE)
	draw_circle(Vector2(3.0, -5.0), 1.5, Color.WHITE)
	draw_line(Vector2(-9.0, 13.0), Vector2(-9.0, 20.0), Color("55d6be"), 4.0)
	draw_line(Vector2(9.0, 13.0), Vector2(9.0, 20.0), Color("55d6be"), 4.0)

