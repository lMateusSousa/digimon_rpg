class_name TrainingDefinition
extends Resource

@export var id: StringName
@export var attribute_gains: Dictionary = {}
@export var fatigue_delta := 0
@export var stress_delta := 0
@export var motivation_delta := 0
@export var trust_delta := 0
@export var affection_delta := 0
@export var respect_delta := 0
@export var personality_deltas: Dictionary = {}
@export var xp_award := 0


func is_valid() -> bool:
	return not id.is_empty() and xp_award >= 0
