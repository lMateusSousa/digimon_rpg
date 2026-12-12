class_name CombatantStats
extends Resource

## Estrutura aprovada de atributos. Valores e fórmulas continuam pendentes.
@export_range(1, 999999, 1) var max_hp: int = 1
@export_range(0, 999999, 1) var max_mp: int = 0
@export_range(0, 999999, 1) var attack: int = 0
@export_range(0, 999999, 1) var defense: int = 0
@export_range(0, 999999, 1) var special_attack: int = 0
@export_range(0, 999999, 1) var special_defense: int = 0
@export_range(0, 999999, 1) var speed: int = 0


func duplicate_values() -> CombatantStats:
	var copy := CombatantStats.new()
	copy.max_hp = max_hp
	copy.max_mp = max_mp
	copy.attack = attack
	copy.defense = defense
	copy.special_attack = special_attack
	copy.special_defense = special_defense
	copy.speed = speed
	return copy

