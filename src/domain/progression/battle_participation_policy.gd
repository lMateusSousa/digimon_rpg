class_name BattleParticipationPolicy
extends Resource

## Política orientada a dados. Os valores concretos pertencem ao balanceamento.
@export var source_id: StringName = &"battle_participation"
@export_range(0, 1000) var action_xp := 0
@export_range(0, 1000) var defend_xp := 0
@export_range(0, 1000) var support_xp := 0
@export_range(0, 1000) var target_defeated_xp := 0
@export_range(0, 1000) var victory_xp := 0
@export_range(1, 10000) var damage_per_xp := 1


func is_valid() -> bool:
	return not source_id.is_empty() and damage_per_xp > 0
