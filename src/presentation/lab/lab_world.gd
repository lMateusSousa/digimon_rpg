class_name LabWorld
extends Node2D

const GRID_SIZE := 32
const LAB_SIZE := Vector2i(1600, 900)

@onready var player: LabPlayer = $Player
@onready var coordinates_label: Label = $Interface/Margin/Panel/Content/Coordinates
@onready var exploration_status_label: Label = $Interface/Margin/Panel/Content/Status
@onready var interact_button: Button = $Interface/Margin/Panel/Content/Interact
@onready var combat_round_label: Label = $Interface/BattleMargin/Panel/Content/Round
@onready var combat_order_label: Label = $Interface/BattleMargin/Panel/Content/Order
@onready var combat_log_label: Label = $Interface/BattleMargin/Panel/Content/Log
@onready var attack_button: Button = $Interface/BattleMargin/Panel/Content/Actions/Attack
@onready var technique_button: Button = $Interface/BattleMargin/Panel/Content/Actions/Technique
@onready var defend_button: Button = $Interface/BattleMargin/Panel/Content/Actions/Defend
@onready var item_button: Button = $Interface/BattleMargin/Panel/Content/Actions/Item
@onready var target_title: Label = $Interface/BattleMargin/Panel/Content/TargetTitle
@onready var target_buttons: HBoxContainer = $Interface/BattleMargin/Panel/Content/Targets

var offline_transport := OfflineSessionTransport.new()
var lab_roster := BattleRoster.new()
var lab_turn_cycle := TurnCycle.new()
var lab_action_resolver := ActionResolver.new(50)
var lab_enemy_ai := SimpleBattleAi.new()
var lab_technique := TechniqueDefinition.new()
var lab_burn := StatusDefinition.new()
var lab_item := BattleItemDefinition.new()
var lab_item_inventory := BattleItemInventory.new()
var lab_battle_report := BattleReport.new()
var lab_active_actor: CombatantState
var lab_pending_action: StringName
var lab_ai_turn_pending := false
var lab_round_transition_pending := false


func _ready() -> void:
	InputActions.ensure_defaults()
	var error := offline_transport.start_session()
	if error != OK:
		push_error("Falha ao iniciar sessão offline: %s" % error_string(error))
	_setup_combat_lab()
	attack_button.pressed.connect(_choose_lab_attack)
	technique_button.pressed.connect(_choose_lab_technique)
	defend_button.pressed.connect(_perform_lab_defend)
	item_button.pressed.connect(_choose_lab_item)
	interact_button.pressed.connect(player.try_interact)
	player.interaction_completed.connect(_on_exploration_interaction_completed)
	queue_redraw()


func _process(_delta: float) -> void:
	coordinates_label.text = "POSIÇÃO  %04d, %04d" % [player.global_position.x, player.global_position.y]
	interact_button.disabled = not player.has_nearby_interactable()
	if Input.is_action_just_pressed(InputActions.LAB_ATTACK):
		_choose_lab_attack()
	elif Input.is_action_just_pressed(InputActions.LAB_TECHNIQUE):
		_choose_lab_technique()
	elif Input.is_action_just_pressed(InputActions.LAB_DEFEND):
		_perform_lab_defend()


func _on_exploration_interaction_completed(response: String) -> void:
	exploration_status_label.text = response


func _exit_tree() -> void:
	offline_transport.stop_session()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(LAB_SIZE)), Color("0b1728"), true)
	for x in range(0, LAB_SIZE.x + 1, GRID_SIZE):
		draw_line(Vector2(x, 0), Vector2(x, LAB_SIZE.y), Color("132a43"), 1.0)
	for y in range(0, LAB_SIZE.y + 1, GRID_SIZE):
		draw_line(Vector2(0, y), Vector2(LAB_SIZE.x, y), Color("132a43"), 1.0)
	draw_rect(Rect2(16, 16, LAB_SIZE.x - 32, LAB_SIZE.y - 32), Color("55d6be"), false, 2.0)


func _setup_combat_lab() -> void:
	var definitions := [
		[&"aliado_slot_1", 0, 0, 0, 12, CombatAttribute.Kind.VACCINE],
		[&"aliado_slot_2", 0, 1, 1, 7, CombatAttribute.Kind.INFORMATION],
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
		var combatant := CombatantState.create(
			definition[0], definition[1], definition[2], definition[3], stats, definition[5]
		)
		var add_error := lab_roster.add(combatant)
		if add_error != OK:
			push_error("Falha ao montar elenco do laboratório: %s" % error_string(add_error))
	lab_technique.id = &"tecnica_teste"
	lab_technique.power = 14
	lab_technique.mp_cost = 5
	lab_technique.cooldown_ticks = 2
	lab_technique.damage_type = DamageType.Kind.SPECIAL
	lab_burn.id = &"queimadura_teste"
	lab_burn.kind = StatusKind.Kind.BURN
	lab_burn.duration_ticks = 2
	lab_burn.periodic_damage = 5
	var burn_application := StatusApplicationDefinition.new()
	burn_application.status = lab_burn
	burn_application.chance_percent = 100
	lab_technique.status_applications = [burn_application]
	lab_item.id = &"item_recuperacao_teste"
	lab_item.hp_restore = 25
	lab_item.mp_restore = 10
	lab_item_inventory.add(lab_item.id, 2)
	_start_lab_round()


func _start_lab_round() -> void:
	var error := lab_turn_cycle.begin_round(lab_roster)
	if error != OK:
		combat_log_label.text = "ERRO AO INICIAR RODADA"
		return
	combat_round_label.text = "RODADA %02d" % lab_turn_cycle.round_number
	combat_log_label.text = "NOVA RODADA"
	_prepare_next_lab_actor()


func _prepare_next_lab_actor() -> void:
	var outcome := BattleOutcome.evaluate(lab_roster)
	if outcome.is_finished():
		lab_active_actor = null
		lab_pending_action = &""
		_clear_target_buttons()
		_update_action_buttons()
		combat_order_label.text = "BATALHA ENCERRADA"
		combat_log_label.text = "EMPATE" if outcome.state == BattleOutcome.State.DRAW else (
			"LADO VENCEDOR: %d" % outcome.winner_side_id
		)
		combat_log_label.text += "\nAÇÕES REGISTRADAS: %d" % lab_battle_report.entry_count()
		return
	if not lab_turn_cycle.has_pending_actors():
		lab_active_actor = null
		lab_pending_action = &""
		_clear_target_buttons()
		_update_action_buttons()
		combat_order_label.text = "RODADA CONCLUÍDA"
		combat_log_label.text += "\nPREPARANDO PRÓXIMA RODADA..."
		_schedule_next_lab_round()
		return
	lab_active_actor = lab_turn_cycle.next_actor()
	lab_active_actor.begin_turn()
	# Política temporária do laboratório: recarga avança no começo do turno próprio.
	lab_active_actor.cooldowns.advance_tick()
	combat_order_label.text = "TURNO: %s [%s]\nHP %d/%d  MP %d/%d\nRESTANTES: %s" % [
		String(lab_active_actor.id),
		CombatAttribute.display_name(lab_active_actor.combat_attribute),
		lab_active_actor.current_hp,
		lab_active_actor.stats.max_hp,
		lab_active_actor.current_mp,
		lab_active_actor.stats.max_mp,
		" > ".join(lab_turn_cycle.pending_ids().map(func(id: StringName) -> String: return String(id))),
	]
	lab_pending_action = &""
	_clear_target_buttons()
	_update_action_buttons()
	if lab_active_actor.side_id == 0:
		combat_log_label.text = "ESCOLHA UMA AÇÃO"
	else:
		combat_log_label.text = "OPONENTE ANALISANDO..."
		_schedule_lab_ai_turn()


func _ensure_active_lab_actor() -> bool:
	if (
		lab_active_actor != null
		and lab_active_actor.is_alive()
		and lab_active_actor.side_id == 0
	):
		return true
	return false


func _schedule_next_lab_round() -> void:
	if lab_round_transition_pending or lab_roster.living_side_ids().size() <= 1:
		return
	lab_round_transition_pending = true
	await get_tree().create_timer(0.65).timeout
	lab_round_transition_pending = false
	if lab_active_actor == null and lab_roster.living_side_ids().size() > 1:
		_start_lab_round()


func _schedule_lab_ai_turn() -> void:
	if lab_ai_turn_pending or lab_active_actor == null or lab_active_actor.side_id == 0:
		return
	lab_ai_turn_pending = true
	var scheduled_actor := lab_active_actor
	await get_tree().create_timer(0.55).timeout
	lab_ai_turn_pending = false
	if lab_active_actor != scheduled_actor or not scheduled_actor.is_alive():
		return
	var decision := lab_enemy_ai.decide(scheduled_actor, lab_roster, lab_technique, 10)
	if decision == null:
		return
	var target := lab_roster.find(decision.target_id)
	var result: ActionResult
	if decision.action == AiDecision.ActionKind.TECHNIQUE:
		result = lab_action_resolver.use_technique(scheduled_actor, target, lab_technique)
	else:
		result = lab_action_resolver.attack(scheduled_actor, target, 10, DamageType.Kind.PHYSICAL)
	_finish_lab_action(result)


func _choose_lab_attack() -> void:
	if not _ensure_active_lab_actor():
		return
	lab_pending_action = &"attack"
	_show_target_buttons()
	combat_log_label.text = "ATAQUE SELECIONADO\nCLIQUE NO ALVO"


func _choose_lab_technique() -> void:
	if not _ensure_active_lab_actor():
		return
	if not lab_active_actor.can_use(lab_technique):
		combat_log_label.text = "TÉCNICA INDISPONÍVEL\nMP OU RECARGA INSUFICIENTE"
		return
	lab_pending_action = &"technique"
	_show_target_buttons()
	combat_log_label.text = "TÉCNICA SELECIONADA\nCLIQUE NO ALVO"


func _perform_lab_defend() -> void:
	if not _ensure_active_lab_actor():
		return
	_finish_lab_action(lab_action_resolver.defend(lab_active_actor))


func _choose_lab_item() -> void:
	if not _ensure_active_lab_actor():
		return
	if lab_item_inventory.quantity(lab_item.id) <= 0:
		combat_log_label.text = "SEM ITENS DE TESTE"
		return
	lab_pending_action = &"item"
	_show_target_buttons()
	combat_log_label.text = "ITEM SELECIONADO\nCLIQUE EM UM ALIADO"


func _show_target_buttons() -> void:
	_clear_target_buttons()
	if lab_active_actor == null:
		return
	target_title.visible = true
	for combatant in lab_roster.all():
		var targets_allies := lab_pending_action == &"item"
		var wrong_side := (
			combatant.side_id != lab_active_actor.side_id
			if targets_allies
			else combatant.side_id == lab_active_actor.side_id
		)
		if wrong_side or not combatant.is_alive():
			continue
		var button := Button.new()
		button.text = "%s  [%s]\nHP %d/%d" % [
			String(combatant.id),
			CombatAttribute.display_name(combatant.combat_attribute),
			combatant.current_hp,
			combatant.stats.max_hp,
		]
		button.tooltip_text = "Selecionar %s como alvo" % String(combatant.id)
		button.pressed.connect(_on_lab_target_selected.bind(combatant.id))
		target_buttons.add_child(button)


func _clear_target_buttons() -> void:
	target_title.visible = false
	for child in target_buttons.get_children():
		target_buttons.remove_child(child)
		child.queue_free()


func _on_lab_target_selected(target_id: StringName) -> void:
	if lab_active_actor == null or lab_pending_action.is_empty():
		return
	var target := lab_roster.find(target_id)
	var result: ActionResult
	if lab_pending_action == &"item":
		result = lab_action_resolver.use_item(lab_active_actor, target, lab_item)
		if result.succeeded:
			lab_item_inventory.consume(lab_item.id)
	elif lab_pending_action == &"technique":
		result = lab_action_resolver.use_technique(lab_active_actor, target, lab_technique)
	else:
		result = lab_action_resolver.attack(lab_active_actor, target, 10, DamageType.Kind.PHYSICAL)
	lab_pending_action = &""
	_clear_target_buttons()
	_finish_lab_action(result)


func _update_action_buttons() -> void:
	var has_actor := (
		lab_active_actor != null
		and lab_active_actor.is_alive()
		and lab_active_actor.side_id == 0
	)
	attack_button.disabled = not has_actor
	defend_button.disabled = not has_actor
	technique_button.disabled = not has_actor or not lab_active_actor.can_use(lab_technique)
	item_button.disabled = not has_actor or lab_item_inventory.quantity(lab_item.id) <= 0
	item_button.text = "ITEM\nQTD %d" % lab_item_inventory.quantity(lab_item.id)
	if has_actor:
		technique_button.text = "TÉCNICA\nMP %d • REC %d" % [
			lab_technique.mp_cost,
			lab_active_actor.cooldowns.remaining(lab_technique.id),
		]
	else:
		technique_button.text = "TÉCNICA"


func _finish_lab_action(result: ActionResult) -> void:
	if not result.succeeded:
		combat_log_label.text = "AÇÃO INVÁLIDA"
		return
	if result.damage == null:
		combat_log_label.text = "%s USOU %s" % [String(result.actor_id), result.action_label]
		if result.restored_hp > 0:
			combat_log_label.text += "\nHP RECUPERADO: %d" % result.restored_hp
		if result.restored_mp > 0:
			combat_log_label.text += "\nMP RECUPERADO: %d" % result.restored_mp
		if not result.removed_status_ids.is_empty():
			combat_log_label.text += "\nSTATUS REMOVIDOS: %d" % result.removed_status_ids.size()
	else:
		combat_log_label.text = "%s → %s\n%s: %d DANO  ATRIBUTO %d%%" % [
			String(result.actor_id),
			String(result.target_id),
			result.action_label,
			result.applied_damage,
			result.damage.attribute_percent,
		]
		if result.damage.defense_percent < 100:
			combat_log_label.text += "  DEFESA %d%%" % result.damage.defense_percent
		if result.target_defeated:
			combat_log_label.text += "\nALVO DERROTADO"
		if not result.applied_status_ids.is_empty():
			combat_log_label.text += "\nSTATUS: %s" % ", ".join(
				result.applied_status_ids.map(func(id: StringName) -> String: return String(id))
			)
	var end_turn_result := lab_active_actor.end_turn()
	var report_error := lab_battle_report.record_action(
		lab_turn_cycle.round_number, result, end_turn_result
	)
	if report_error != OK:
		push_error("Falha ao registrar ação do laboratório: %s" % error_string(report_error))
	if end_turn_result.applied_damage > 0:
		combat_log_label.text += "\nSTATUS: %d DANO NO FIM DO TURNO" % end_turn_result.applied_damage
	if end_turn_result.combatant_defeated:
		combat_log_label.text += "\nATACANTE DERROTADO POR STATUS"
	lab_active_actor = null
	_prepare_next_lab_actor()

