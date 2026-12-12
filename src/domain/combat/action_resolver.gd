class_name ActionResolver
extends RefCounted

var defending_damage_percent: int
var _random := RandomNumberGenerator.new()


func _init(configured_defending_damage_percent: int = 50, random_seed: int = 1) -> void:
	defending_damage_percent = clampi(configured_defending_damage_percent, 0, 100)
	_random.seed = random_seed


func attack(
	actor: CombatantState,
	target: CombatantState,
	power: int,
	damage_type: DamageType.Kind
) -> ActionResult:
	return _resolve_damage(actor, target, power, damage_type, "ATAQUE")


func use_technique(
	actor: CombatantState,
	target: CombatantState,
	technique: TechniqueDefinition
) -> ActionResult:
	if actor == null or technique == null:
		return ActionResult.failure(ERR_INVALID_PARAMETER, "TÉCNICA")
	var commit_error := actor.commit_technique(technique)
	if commit_error != OK:
		return ActionResult.failure(commit_error, "TÉCNICA")
	var result := _resolve_damage(actor, target, technique.power, technique.damage_type, "TÉCNICA")
	if result.succeeded and target.is_alive():
		_apply_statuses(target, technique.status_applications, result)
	return result


func defend(actor: CombatantState) -> ActionResult:
	if actor == null or not actor.is_alive():
		return ActionResult.failure(ERR_INVALID_PARAMETER, "DEFENDER")
	actor.is_defending = true
	var result := ActionResult.new()
	result.succeeded = true
	result.actor_id = actor.id
	result.action_label = "DEFENDER"
	return result


func use_item(
	actor: CombatantState,
	target: CombatantState,
	item: BattleItemDefinition
) -> ActionResult:
	if (
		actor == null
		or target == null
		or item == null
		or not actor.is_alive()
		or not target.is_alive()
		or not item.is_valid()
	):
		return ActionResult.failure(ERR_INVALID_PARAMETER, "ITEM")
	var can_restore_hp := item.hp_restore > 0 and target.current_hp < target.stats.max_hp
	var can_restore_mp := item.mp_restore > 0 and target.current_mp < target.stats.max_mp
	var can_purify := item.purifies_statuses and not target.statuses.active_ids().is_empty()
	if not can_restore_hp and not can_restore_mp and not can_purify:
		return ActionResult.failure(ERR_UNAVAILABLE, "ITEM")
	var result := ActionResult.new()
	result.succeeded = true
	result.actor_id = actor.id
	result.target_id = target.id
	result.action_label = "ITEM"
	result.restored_hp = target.restore_hp(item.hp_restore)
	result.restored_mp = target.restore_mp(item.mp_restore)
	if item.purifies_statuses:
		result.removed_status_ids = target.statuses.purify()
	return result


func _resolve_damage(
	actor: CombatantState,
	target: CombatantState,
	power: int,
	damage_type: DamageType.Kind,
	label: String
) -> ActionResult:
	if actor == null or target == null or not actor.is_alive() or not target.is_alive():
		return ActionResult.failure(ERR_INVALID_PARAMETER, label)
	var defense_percent := defending_damage_percent if target.is_defending else 100
	var damage := DamageFormula.calculate(actor, target, power, damage_type, defense_percent)
	var applied_damage := target.receive_exact_damage(damage.final_damage)
	var result := ActionResult.new()
	result.succeeded = true
	result.actor_id = actor.id
	result.target_id = target.id
	result.action_label = label
	result.damage = damage
	result.applied_damage = applied_damage
	result.target_defeated = not target.is_alive()
	return result


func _apply_statuses(
	target: CombatantState,
	applications: Array[StatusApplicationDefinition],
	result: ActionResult
) -> void:
	for application in applications:
		if application == null or not application.is_valid():
			continue
		if _random.randi_range(1, 100) > application.chance_percent:
			continue
		if target.statuses.apply(application.status) == OK:
			result.applied_status_ids.append(application.status.id)

