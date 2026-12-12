class_name TechnicalFollower
extends Node2D

@export var target_path: NodePath
@export var follow_distance := 54.0
@export var follow_speed := 7.0

@onready var target: Node2D = get_node_or_null(target_path)


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if target == null:
		return
	var offset := global_position - target.global_position
	if offset.length() <= follow_distance:
		return
	var desired := target.global_position + offset.normalized() * follow_distance
	global_position = global_position.lerp(desired, clampf(follow_speed * delta, 0.0, 1.0))


func _draw() -> void:
	# Seguidor técnico sem espécie, anatomia ou identidade canônica.
	draw_circle(Vector2.ZERO, 13.0, Color("b678e6"))
	draw_circle(Vector2(-4.0, -2.0), 2.0, Color.WHITE)
	draw_circle(Vector2(4.0, -2.0), 2.0, Color.WHITE)
