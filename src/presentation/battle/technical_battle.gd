class_name TechnicalBattle
extends Node2D

@onready var round_label: Label = $Interface/PanelMargin/Panel/Content/Round
@onready var order_label: Label = $Interface/PanelMargin/Panel/Content/Order
@onready var log_label: Label = $Interface/PanelMargin/Panel/Content/Log
@onready var attack_button: Button = $Interface/PanelMargin/Panel/Content/Actions/Attack
@onready var technique_button: Button = $Interface/PanelMargin/Panel/Content/Actions/Technique
@onready var defend_button: Button = $Interface/PanelMargin/Panel/Content/Actions/Defend
@onready var item_button: Button = $Interface/PanelMargin/Panel/Content/Actions/Item
@onready var target_title: Label = $Interface/PanelMargin/Panel/Content/TargetTitle
@onready var target_buttons: HBoxContainer = $Interface/PanelMargin/Panel/Content/Targets
@onready var return_button: Button = $Interface/PanelMargin/Panel/Content/Return
@onready var animation_director: BattleAnimationDirector = $BattleAnimationDirector

var offline_transport := OfflineSessionTransport.new()
var roster := BattleRoster.new()
var turn_cycle := TurnCycle.new()
var resolver := ActionResolver.new(50)
var enemy_profile := BattleAiProfile.new()
var enemy_ai := StrategicBattleAi.new(enemy_profile)
var technique := TechniqueDefinition.new()
var burn := StatusDefinition.new()
var item := BattleItemDefinition.new()
var item_inventory := BattleItemInventory.new()
var report := BattleReport.new()
var battle_participation_policy := preload(
	"res://data/technical/progression/technical_battle_participation_policy.tres"
) as BattleParticipationPolicy
var progression_policy := preload(
	"res://data/technical/progression/technical_progression_policy.tres"
) as ProgressionPolicy
var active_actor: CombatantState
var pending_action: StringName
var ai_turn_pending := false
var round_transition_pending := false
var post_battle_autosave_done := false
var battle_progression_awarded := false
var animation_busy := false


func _ready() -> void:
	InputActions.ensure_defaults()
	var error := offline_transport.start_session()
	if error != OK:
		push_error("Falha ao iniciar batalha offline: %s" % error_string(error))
	attack_button.pressed.connect(_choose_attack)
	technique_button.pressed.connect(_choose_technique)
	defend_button.pressed.connect(_perform_defend)
	item_button.pressed.connect(_choose_item)
	return_button.pressed.connect(_return_to_exploration)
	var coop_session := get_node_or_null("/root/CoopSession")
	if coop_session != null:
		await coop_session.call("wait_for_current_transition")
	_setup_battle()
	queue_redraw()


func _exit_tree() -> void:
	offline_transport.stop_session()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1152, 648), Color("090f1d"), true)
	draw_circle(Vector2(260, 330), 100.0, Color("142b43"))
	draw_circle(Vector2(892, 330), 100.0, Color("3b1e32"))


func _setup_battle() -> void:
	enemy_profile.defend_below_hp_percent = 25
	enemy_profile.damage_weight = 100
	enemy_profile.finishing_blow_bonus = 50
	enemy_profile.technique_mp_cost_weight = 1
	var definitions := [
		[&"technical_creature", 0, 0, 0, 12, CombatAttribute.Kind.VACCINE],
		[&"technical_creature_2", 0, 1, 1, 7, CombatAttribute.Kind.INFORMATION],
		[&"oponente_slot_1", 1, 0, 2, 9, CombatAttribute.Kind.VIRUS],
		[&"oponente_slot_2", 1, 1, 3, 4, CombatAttribute.Kind.INFORMATION],
	]
	for definition: Array in definitions:
		var stats := CombatantStats.new()
		stats.max_hp = 100
		stats.max_mp = 20
		stats.speed = definition[4]
		stats.attack = 20
		stats.defense = 10
		stats.special_attack = 24
		stats.special_defense = 12
		roster.add(CombatantState.create(
			definition[0], definition[1], definition[2], definition[3], stats, definition[5]
		))
	technique.id = &"tecnica_teste"
	technique.power = 14
	technique.mp_cost = 5
	technique.cooldown_ticks = 2
	technique.damage_type = DamageType.Kind.SPECIAL
	burn.id = &"queimadura_teste"
	burn.kind = StatusKind.Kind.BURN
	burn.duration_ticks = 2
	burn.periodic_damage = 5
	var application := StatusApplicationDefinition.new()
	application.status = burn
	application.chance_percent = 100
	technique.status_applications = [application]
	item.id = &"item_recuperacao_teste"
	item.hp_restore = 25
	item.mp_restore = 10
	item_inventory.add(item.id, 2)
	_start_round()


func _start_round() -> void:
	if turn_cycle.begin_round(roster) != OK:
		log_label.text = "ERRO AO INICIAR RODADA"
		return
	round_label.text = "RODADA %02d" % turn_cycle.round_number
	log_label.text = "NOVA RODADA"
	_prepare_next_actor()


func _prepare_next_actor() -> void:
	var outcome := BattleOutcome.evaluate(roster)
	if outcome.is_finished():
		active_actor = null
		pending_action = &""
		_clear_targets()
		_update_buttons()
		order_label.text = "BATALHA ENCERRADA"
		log_label.text = "EMPATE" if outcome.state == BattleOutcome.State.DRAW else (
			"LADO VENCEDOR: %d" % outcome.winner_side_id
		)
		log_label.text += "\nAÇÕES REGISTRADAS: %d" % report.entry_count()
		_award_battle_progression(outcome)
		_autosave_after_battle()
		return_button.visible = true
		return
	if not turn_cycle.has_pending_actors():
		active_actor = null
		pending_action = &""
		_clear_targets()
		_update_buttons()
		order_label.text = "RODADA CONCLUÍDA"
		log_label.text += "\nPREPARANDO PRÓXIMA RODADA..."
		_schedule_next_round()
		return
	active_actor = turn_cycle.next_actor()
	active_actor.begin_turn()
	active_actor.cooldowns.advance_tick()
	order_label.text = "TURNO: %s [%s]\nHP %d/%d  MP %d/%d\nRESTANTES: %s" % [
		String(active_actor.id), CombatAttribute.display_name(active_actor.combat_attribute),
		active_actor.current_hp, active_actor.stats.max_hp,
		active_actor.current_mp, active_actor.stats.max_mp,
		" > ".join(turn_cycle.pending_ids().map(func(id: StringName) -> String: return String(id))),
	]
	pending_action = &""
	_clear_targets()
	_update_buttons()
	if active_actor.side_id == 0:
		log_label.text = "ESCOLHA UMA AÇÃO"
	else:
		log_label.text = "OPONENTE ANALISANDO..."
		_schedule_ai_turn()


func _schedule_next_round() -> void:
	if round_transition_pending:
		return
	round_transition_pending = true
	await get_tree().create_timer(0.65).timeout
	round_transition_pending = false
	if active_actor == null and not BattleOutcome.evaluate(roster).is_finished():
		_start_round()


func _schedule_ai_turn() -> void:
	if ai_turn_pending or active_actor == null or active_actor.side_id == 0:
		return
	ai_turn_pending = true
	var scheduled_actor := active_actor
	await get_tree().create_timer(0.55).timeout
	ai_turn_pending = false
	if active_actor != scheduled_actor or not scheduled_actor.is_alive():
		return
	var decision := enemy_ai.decide(scheduled_actor, roster, technique, 10)
	if decision == null:
		return
	var target := roster.find(decision.target_id)
	var result: ActionResult
	if decision.action == AiDecision.ActionKind.DEFEND:
		result = resolver.defend(scheduled_actor)
	elif decision.action == AiDecision.ActionKind.TECHNIQUE:
		result = resolver.use_technique(scheduled_actor, target, technique)
	else:
		result = resolver.attack(scheduled_actor, target, 10, DamageType.Kind.PHYSICAL)
	_finish_action(result)


func _has_player_actor() -> bool:
	return (
		active_actor != null
		and active_actor.is_alive()
		and active_actor.side_id == 0
		and not animation_busy
	)


func _choose_attack() -> void:
	if not _has_player_actor():
		return
	pending_action = &"attack"
	_show_targets()
	log_label.text = "ATAQUE SELECIONADO\nCLIQUE NO ALVO"


func _choose_technique() -> void:
	if not _has_player_actor() or not active_actor.can_use(technique):
		return
	pending_action = &"technique"
	_show_targets()
	log_label.text = "TÉCNICA SELECIONADA\nCLIQUE NO ALVO"


func _perform_defend() -> void:
	if _has_player_actor():
		_finish_action(resolver.defend(active_actor))


func _choose_item() -> void:
	if not _has_player_actor() or item_inventory.quantity(item.id) <= 0:
		return
	pending_action = &"item"
	_show_targets()
	log_label.text = "ITEM SELECIONADO\nCLIQUE EM UM ALIADO"


func _show_targets() -> void:
	_clear_targets()
	target_title.visible = true
	for combatant in roster.all():
		var targets_allies := pending_action == &"item"
		var wrong_side := combatant.side_id != active_actor.side_id if targets_allies else (
			combatant.side_id == active_actor.side_id
		)
		if wrong_side or not combatant.is_alive():
			continue
		var button := Button.new()
		button.text = "%s [%s]\nHP %d/%d" % [
			String(combatant.id), CombatAttribute.display_name(combatant.combat_attribute),
			combatant.current_hp, combatant.stats.max_hp,
		]
		button.pressed.connect(_on_target_selected.bind(combatant.id))
		target_buttons.add_child(button)


func _clear_targets() -> void:
	target_title.visible = false
	for child in target_buttons.get_children():
		child.queue_free()


func _on_target_selected(target_id: StringName) -> void:
	if active_actor == null or pending_action.is_empty():
		return
	var target := roster.find(target_id)
	var result: ActionResult
	if pending_action == &"item":
		result = resolver.use_item(active_actor, target, item)
		if result.succeeded:
			item_inventory.consume(item.id)
	elif pending_action == &"technique":
		result = resolver.use_technique(active_actor, target, technique)
	else:
		result = resolver.attack(active_actor, target, 10, DamageType.Kind.PHYSICAL)
	pending_action = &""
	_clear_targets()
	_finish_action(result)


func _update_buttons() -> void:
	var enabled := _has_player_actor()
	attack_button.disabled = not enabled
	defend_button.disabled = not enabled
	technique_button.disabled = not enabled or not active_actor.can_use(technique)
	item_button.disabled = not enabled or item_inventory.quantity(item.id) <= 0
	item_button.text = "ITEM\nQTD %d" % item_inventory.quantity(item.id)


func _finish_action(result: ActionResult) -> void:
	if not result.succeeded:
		log_label.text = "AÇÃO INVÁLIDA"
		return
	animation_busy = true
	_update_buttons()
	var target_side := active_actor.side_id
	var target := roster.find(result.target_id)
	if target != null:
		target_side = target.side_id
	await animation_director.play_action(active_actor.side_id, target_side)
	log_label.text = "%s USOU %s" % [String(result.actor_id), result.action_label]
	if result.damage != null:
		log_label.text += " EM %s\nDANO: %d  ATRIBUTO %d%%" % [
			String(result.target_id), result.applied_damage, result.damage.attribute_percent,
		]
		if result.target_defeated:
			log_label.text += "\nALVO DERROTADO"
	elif result.restored_hp > 0 or result.restored_mp > 0:
		log_label.text += "\nHP +%d  MP +%d" % [result.restored_hp, result.restored_mp]
	var end_turn := active_actor.end_turn()
	report.record_action(turn_cycle.round_number, result, end_turn)
	if end_turn.applied_damage > 0:
		log_label.text += "\nSTATUS: %d DANO" % end_turn.applied_damage
	animation_busy = false
	active_actor = null
	_prepare_next_actor()


func _return_to_exploration() -> void:
	var coop_session := get_node_or_null("/root/CoopSession")
	if coop_session == null:
		log_label.text = "RETORNO INDISPONÍVEL"
		return
	var error: Error = coop_session.call("request_battle_return")
	if error != OK:
		log_label.text = (
			"AGUARDANDO O ANFITRIÃO" if error == ERR_UNAUTHORIZED
			else "RETORNO INDISPONÍVEL"
		)


func _autosave_after_battle() -> void:
	if post_battle_autosave_done:
		return
	post_battle_autosave_done = true
	var game_flow := get_node_or_null("/root/GameFlow")
	var game_session := get_node_or_null("/root/GameSession")
	if game_flow == null or game_session == null:
		return
	var scene_path: String = game_flow.call("return_scene_path")
	var position: Vector2 = game_flow.call("return_position")
	if scene_path.is_empty():
		return
	var save_service := ExplorationSaveService.new(LocalJsonSaveRepository.new())
	var error := save_service.save_position(
		ExplorationCheckpoint.AUTOSAVE_SLOT,
		scene_path,
		position,
		game_session.call("inventory_to_dict"),
		game_session.call("creatures_to_array"),
		game_session.call("missions_to_array"),
		game_session.call("tamer_profile_to_dict")
	)
	if error == OK:
		log_label.text += "\nAUTOSAVE CONCLUÍDO"


func _award_battle_progression(outcome: BattleOutcome) -> void:
	if battle_progression_awarded:
		return
	battle_progression_awarded = true
	var game_session := get_node_or_null("/root/GameSession")
	if game_session == null:
		return
	var results := BattleProgressionService.award(
		report,
		game_session.creatures,
		battle_participation_policy,
		progression_policy,
		outcome.state == BattleOutcome.State.WON and outcome.winner_side_id == 0
	)
	if results.is_empty():
		log_label.text += "\nSEM XP DE PARTICIPAÇÃO"
		return
	log_label.text += "\nXP INDIVIDUAL POR PARTICIPAÇÃO"
	for result in results:
		log_label.text += "\n%s: +%d XP • NÍVEL %d" % [
			String(result.creature_id), result.awarded_xp, result.current_level,
		]
		if result.leveled_up():
			log_label.text += " (SUBIU DE %d)" % result.previous_level
