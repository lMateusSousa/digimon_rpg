class_name BattleAiProfile
extends Resource

## Pesos configuráveis; perfis finais pertencem aos dados de inimigos aprovados.
@export_range(0, 100, 1) var defend_below_hp_percent := 0
@export var damage_weight := 100
@export var finishing_blow_bonus := 0
@export var technique_mp_cost_weight := 0


func is_valid() -> bool:
	return (
		defend_below_hp_percent >= 0
		and defend_below_hp_percent <= 100
		and damage_weight >= 0
		and finishing_blow_bonus >= 0
		and technique_mp_cost_weight >= 0
	)
