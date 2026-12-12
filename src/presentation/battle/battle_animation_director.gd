class_name BattleAnimationDirector
extends Node

@export var ally_path: NodePath
@export var opponent_path: NodePath
@export var approach_distance := 90.0
@export var approach_duration := 0.18
@export var impact_duration := 0.12

@onready var ally: Node2D = get_node(ally_path)
@onready var opponent: Node2D = get_node(opponent_path)


func play_action(actor_side: int, target_side: int) -> void:
	var actor := ally if actor_side == 0 else opponent
	var target := ally if target_side == 0 else opponent
	if actor == target:
		var pulse := create_tween()
		pulse.tween_property(actor, "scale", Vector2(1.15, 1.15), impact_duration)
		pulse.tween_property(actor, "scale", Vector2.ONE, impact_duration)
		await pulse.finished
		return
	var origin := actor.position
	var direction := 1.0 if actor.position.x < target.position.x else -1.0
	var approach := create_tween()
	approach.tween_property(
		actor, "position", origin + Vector2(approach_distance * direction, 0), approach_duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await approach.finished
	var impact := create_tween()
	impact.tween_property(target, "modulate", Color("ff7777"), impact_duration)
	impact.tween_property(target, "modulate", Color.WHITE, impact_duration)
	await impact.finished
	var retreat := create_tween()
	retreat.tween_property(actor, "position", origin, approach_duration).set_trans(Tween.TRANS_QUAD)
	await retreat.finished
