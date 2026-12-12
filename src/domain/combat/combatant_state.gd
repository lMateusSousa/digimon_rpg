class_name CombatantState
extends RefCounted

var id: StringName
var side_id: int
var slot_index: int
var registration_order: int
var stats: CombatantStats
var combat_attribute: CombatAttribute.Kind = CombatAttribute.Kind.UNSET
var current_hp: int
var current_mp: int
var is_defending := false
var cooldowns := CooldownTracker.new()
var statuses := StatusCollection.new()


static func create(
	combatant_id: StringName,
	combatant_side_id: int,
	combatant_slot_index: int,
	combatant_registration_order: int,
	base_stats: CombatantStats,
	attribute: CombatAttribute.Kind = CombatAttribute.Kind.UNSET
) -> CombatantState:
	var state := CombatantState.new()
	state.id = combatant_id
	state.side_id = combatant_side_id
	state.slot_index = combatant_slot_index
	state.registration_order = combatant_registration_order
	state.stats = base_stats.duplicate_values()
	state.combat_attribute = attribute
	state.current_hp = state.stats.max_hp
	state.current_mp = state.stats.max_mp
	return state


func is_alive() -> bool:
	return current_hp > 0


func speed() -> int:
	return stats.speed


func can_use(technique: TechniqueDefinition) -> bool:
	return (
		technique != null
		and technique.is_valid()
		and is_alive()
		and current_mp >= technique.mp_cost
		and cooldowns.is_ready(technique.id)
		and not statuses.blocks_techniques()
	)


func commit_technique(technique: TechniqueDefinition) -> Error:
	if not can_use(technique):
		return ERR_UNAVAILABLE
	current_mp -= technique.mp_cost
	cooldowns.activate(technique.id, technique.cooldown_ticks)
	return OK


func receive_exact_damage(amount: int) -> int:
	# Recebe um valor já resolvido por uma futura política de dano.
	var applied := mini(maxi(amount, 0), current_hp)
	current_hp -= applied
	return applied


func restore_hp(amount: int) -> int:
	var before := current_hp
	current_hp = mini(current_hp + maxi(amount, 0), stats.max_hp)
	return current_hp - before


func restore_mp(amount: int) -> int:
	var before := current_mp
	current_mp = mini(current_mp + maxi(amount, 0), stats.max_mp)
	return current_mp - before


func begin_turn() -> void:
	# Defender dura até o começo da próxima ação do próprio combatente.
	is_defending = false


func end_turn() -> StatusTickResult:
	# Regra aprovada: dano periódico acontece no fim do turno da criatura afetada.
	var result := statuses.advance_tick()
	result.applied_damage = receive_exact_damage(result.periodic_damage)
	result.combatant_defeated = not is_alive()
	return result

