class_name BattleItemDefinition
extends Resource

## Efeitos configuráveis. Nomes, valores e conteúdo canônico vivem nos dados do jogo.
@export var id: StringName
@export_range(0, 999999, 1) var hp_restore := 0
@export_range(0, 999999, 1) var mp_restore := 0
@export var purifies_statuses := false


func is_valid() -> bool:
	return (
		not id.is_empty()
		and hp_restore >= 0
		and mp_restore >= 0
		and (hp_restore > 0 or mp_restore > 0 or purifies_statuses)
	)
