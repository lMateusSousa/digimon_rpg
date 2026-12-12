class_name ProgressionPolicy
extends Resource

## XP acumulado exigido para alcançar cada nível seguinte. A tabela vem dos dados de balanceamento.
@export var cumulative_xp_thresholds: Array[int] = []


func is_valid() -> bool:
	var previous := 0
	for threshold in cumulative_xp_thresholds:
		if threshold <= previous:
			return false
		previous = threshold
	return true


func level_for_xp(total_xp: int) -> int:
	var calculated_level := 1
	for threshold in cumulative_xp_thresholds:
		if total_xp < threshold:
			break
		calculated_level += 1
	return calculated_level
