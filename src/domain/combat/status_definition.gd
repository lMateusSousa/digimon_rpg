class_name StatusDefinition
extends Resource

## Valores são definidos por técnica/status; não existem durações globais implícitas.
@export var id: StringName
@export var kind: StatusKind.Kind = StatusKind.Kind.BURN
@export_range(1, 99, 1) var duration_ticks: int = 1
@export_range(0, 999999, 1) var periodic_damage: int = 0
@export var blocks_techniques := false
@export var persists_after_battle := false


func is_valid() -> bool:
	return not id.is_empty() and duration_ticks > 0 and periodic_damage >= 0

