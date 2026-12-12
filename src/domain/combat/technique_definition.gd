class_name TechniqueDefinition
extends Resource

## Definição orientada a dados. Não contém fórmula de dano ou conteúdo canônico.
@export var id: StringName
@export_range(0, 999999, 1) var mp_cost: int = 0
@export_range(0, 99, 1) var cooldown_ticks: int = 0
@export_range(0, 999999, 1) var power: int = 0
@export var damage_type: DamageType.Kind = DamageType.Kind.PHYSICAL
@export var status_applications: Array[StatusApplicationDefinition] = []


func is_valid() -> bool:
	if id.is_empty() or mp_cost < 0 or cooldown_ticks < 0 or power < 0:
		return false
	for application in status_applications:
		if application == null or not application.is_valid():
			return false
	return true

