class_name CombatMechanicsTest
extends RefCounted


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_roster_limits(failures)
	_test_turn_order(failures)
	_test_defeated_combatant_loses_turn(failures)
	_test_mp_and_cooldown(failures)
	_test_exact_damage_and_recovery(failures)
	_test_attribute_triangle(failures)
	_test_physical_and_special_damage(failures)
	_test_action_resolution(failures)
	_test_simple_enemy_ai(failures)
	_test_status_lifecycle(failures)
	_test_seal_and_purification(failures)
	_test_technique_applies_configured_status(failures)
	_test_battle_outcome(failures)
	_test_deterministic_battle_report(failures)
	_test_battle_item_and_inventory(failures)
	_test_complete_battle_flow(failures)
	_test_strategic_enemy_ai(failures)
	return failures


static func _stats(hp: int, mp: int, speed: int) -> CombatantStats:
	var stats := CombatantStats.new()
	stats.max_hp = hp
	stats.max_mp = mp
	stats.speed = speed
	stats.attack = 20
	stats.defense = 10
	stats.special_attack = 30
	stats.special_defense = 15
	return stats


static func _combatant(id: StringName, side: int, slot: int, order: int, speed: int = 1) -> CombatantState:
	return CombatantState.create(id, side, slot, order, _stats(100, 20, speed))


static func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)


static func _test_roster_limits(failures: Array[String]) -> void:
	var roster := BattleRoster.new()
	for index in BattleRoster.MAX_COMBATANTS_PER_SIDE:
		var result := roster.add(_combatant(StringName("side_0_%d" % index), 0, index, index))
		_expect(result == OK, "Elenco deveria aceitar até quatro combatentes por lado.", failures)
	var overflow := roster.add(_combatant(&"side_0_overflow", 0, 4, 4))
	_expect(overflow != OK, "Elenco aceitou mais de quatro combatentes no mesmo lado.", failures)
	_expect(roster.add(_combatant(&"side_1_0", 1, 0, 5)) == OK, "Outro lado deveria ter limite independente.", failures)


static func _test_turn_order(failures: Array[String]) -> void:
	var slower := _combatant(&"slower", 0, 0, 0, 3)
	var faster := _combatant(&"faster", 1, 0, 1, 9)
	var tied_first := _combatant(&"tied_first", 0, 1, 2, 6)
	var tied_second := _combatant(&"tied_second", 1, 1, 3, 6)
	var ordered := TurnOrder.build([slower, tied_second, faster, tied_first])
	_expect(ordered.map(func(actor: CombatantState) -> StringName: return actor.id) == [
		&"faster", &"tied_first", &"tied_second", &"slower"
	], "Ordem por Velocidade ou desempate técnico ficou incorreta.", failures)


static func _test_defeated_combatant_loses_turn(failures: Array[String]) -> void:
	var roster := BattleRoster.new()
	var first := _combatant(&"first", 0, 0, 0, 10)
	var defeated := _combatant(&"defeated", 1, 0, 1, 5)
	roster.add(first)
	roster.add(defeated)
	var cycle := TurnCycle.new()
	cycle.begin_round(roster)
	_expect(cycle.next_actor() == first, "Combatente mais rápido deveria agir primeiro.", failures)
	defeated.receive_exact_damage(defeated.current_hp)
	_expect(cycle.next_actor() == null, "Combatente derrotado permaneceu na rodada.", failures)


static func _test_mp_and_cooldown(failures: Array[String]) -> void:
	var actor := _combatant(&"resource_actor", 0, 0, 0)
	var technique := TechniqueDefinition.new()
	technique.id = &"technical_technique"
	technique.mp_cost = 7
	technique.cooldown_ticks = 2
	_expect(actor.commit_technique(technique) == OK, "Técnica válida deveria ser utilizável.", failures)
	_expect(actor.current_mp == 13, "Custo de MP não foi aplicado.", failures)
	_expect(not actor.can_use(technique), "Técnica em recarga foi reutilizada.", failures)
	actor.cooldowns.advance_tick()
	_expect(actor.cooldowns.remaining(technique.id) == 1, "Primeiro tick de recarga incorreto.", failures)
	actor.cooldowns.advance_tick()
	_expect(actor.can_use(technique), "Técnica não liberou após a recarga.", failures)


static func _test_exact_damage_and_recovery(failures: Array[String]) -> void:
	var actor := _combatant(&"health_actor", 0, 0, 0)
	_expect(actor.receive_exact_damage(30) == 30 and actor.current_hp == 70, "Dano exato incorreto.", failures)
	_expect(actor.restore_hp(500) == 30 and actor.current_hp == 100, "Restauração de HP deveria respeitar o máximo.", failures)
	actor.current_mp = 3
	_expect(actor.restore_mp(5) == 5 and actor.current_mp == 8, "Restauração de MP incorreta.", failures)


static func _test_attribute_triangle(failures: Array[String]) -> void:
	_expect(
		CombatAttribute.evaluate(CombatAttribute.Kind.VACCINE, CombatAttribute.Kind.VIRUS)
		== CombatAttribute.Matchup.ADVANTAGE,
		"Vacina deveria ter vantagem contra Vírus.",
		failures
	)


static func _test_physical_and_special_damage(failures: Array[String]) -> void:
	var attacker := _combatant(&"damage_attacker", 0, 0, 0)
	var defender := _combatant(&"damage_defender", 1, 0, 1)
	attacker.combat_attribute = CombatAttribute.Kind.VACCINE
	defender.combat_attribute = CombatAttribute.Kind.VIRUS
	var physical := DamageFormula.calculate(attacker, defender, 10, DamageType.Kind.PHYSICAL)
	_expect(physical.base_damage == 20, "Fórmula física deveria calcular Poder × Ataque ÷ Defesa.", failures)
	_expect(physical.final_damage == 24, "Vantagem deveria transformar dano físico 20 em 24.", failures)
	var special := DamageFormula.calculate(attacker, defender, 10, DamageType.Kind.SPECIAL)
	_expect(special.base_damage == 20, "Fórmula especial deveria usar atributos especiais.", failures)
	var defended := DamageFormula.calculate(attacker, defender, 10, DamageType.Kind.PHYSICAL, 50)
	_expect(defended.final_damage == 12, "Defesa de laboratório deveria reduzir o dano final em 50%.", failures)


static func _test_action_resolution(failures: Array[String]) -> void:
	var attacker := _combatant(&"action_attacker", 0, 0, 0)
	var defender := _combatant(&"action_defender", 1, 0, 1)
	var resolver := ActionResolver.new(50)
	var technique := TechniqueDefinition.new()
	technique.id = &"test_technique"
	technique.power = 10
	technique.mp_cost = 5
	technique.cooldown_ticks = 2
	technique.damage_type = DamageType.Kind.SPECIAL
	var before_hp := defender.current_hp
	var result := resolver.use_technique(attacker, defender, technique)
	_expect(result.succeeded, "Técnica válida deveria resolver com sucesso.", failures)
	_expect(attacker.current_mp == 15, "Técnica deveria consumir MP.", failures)
	_expect(defender.current_hp < before_hp, "Técnica deveria aplicar dano.", failures)
	_expect(not attacker.can_use(technique), "Técnica em recarga não deveria estar disponível.", failures)
	var defend_result := resolver.defend(defender)
	_expect(defend_result.succeeded and defender.is_defending, "Ação Defender deveria ativar defesa.", failures)
	defender.begin_turn()
	_expect(not defender.is_defending, "Defesa deveria terminar no início do próximo turno próprio.", failures)


static func _test_simple_enemy_ai(failures: Array[String]) -> void:
	var roster := BattleRoster.new()
	var actor := _combatant(&"ai_actor", 1, 0, 0)
	var healthy := _combatant(&"healthy_target", 0, 0, 1)
	var vulnerable := _combatant(&"vulnerable_target", 0, 1, 2)
	vulnerable.receive_exact_damage(60)
	roster.add(actor)
	roster.add(healthy)
	roster.add(vulnerable)
	var technique := TechniqueDefinition.new()
	technique.id = &"ai_technique"
	technique.power = 20
	technique.mp_cost = 5
	technique.damage_type = DamageType.Kind.SPECIAL
	var decision := SimpleBattleAi.new().decide(actor, roster, technique, 10)
	_expect(decision != null, "IA simples deveria produzir uma decisão.", failures)
	_expect(decision.target_id == vulnerable.id, "IA simples deveria priorizar o alvo mais vulnerável.", failures)
	_expect(
		decision.action == AiDecision.ActionKind.TECHNIQUE,
		"IA simples deveria usar técnica quando ela causa mais dano.",
		failures
	)


static func _test_status_lifecycle(failures: Array[String]) -> void:
	var actor := _combatant(&"status_actor", 0, 0, 0)
	var burn := StatusDefinition.new()
	burn.id = &"test_burn"
	burn.kind = StatusKind.Kind.BURN
	burn.duration_ticks = 2
	burn.periodic_damage = 4
	_expect(actor.statuses.apply(burn) == OK, "Status válido deveria ser aplicado.", failures)
	var hp_before_turn := actor.current_hp
	actor.begin_turn()
	_expect(actor.current_hp == hp_before_turn, "Dano periódico não deve ocorrer no início do turno.", failures)
	var first_tick := actor.end_turn()
	_expect(first_tick.periodic_damage == 4, "Dano periódico configurado deveria ser retornado.", failures)
	_expect(first_tick.applied_damage == 4, "Dano periódico deveria ser aplicado no fim do turno.", failures)
	_expect(actor.statuses.remaining(burn.id) == 1, "Duração do status deveria diminuir por tick.", failures)
	var second_tick := actor.end_turn()
	_expect(not actor.statuses.has(burn.id), "Status deveria expirar ao fim da duração.", failures)
	_expect(second_tick.expired_status_ids.has(burn.id), "Expiração deveria ser informada no resultado.", failures)


static func _test_seal_and_purification(failures: Array[String]) -> void:
	var actor := _combatant(&"sealed_actor", 0, 0, 0)
	var technique := TechniqueDefinition.new()
	technique.id = &"sealed_technique"
	technique.power = 10
	var seal := StatusDefinition.new()
	seal.id = &"test_seal"
	seal.kind = StatusKind.Kind.SEAL
	seal.duration_ticks = 3
	seal.blocks_techniques = true
	actor.statuses.apply(seal)
	_expect(not actor.can_use(technique), "Selamento deveria bloquear técnicas.", failures)
	var removed := actor.statuses.purify()
	_expect(removed.has(seal.id), "Purificação deveria informar status removidos.", failures)
	_expect(actor.can_use(technique), "Purificação deveria restaurar uso de técnicas.", failures)


static func _test_technique_applies_configured_status(failures: Array[String]) -> void:
	var attacker := _combatant(&"status_attacker", 0, 0, 0)
	var defender := _combatant(&"status_defender", 1, 0, 1)
	var burn := StatusDefinition.new()
	burn.id = &"guaranteed_burn"
	burn.kind = StatusKind.Kind.BURN
	burn.duration_ticks = 2
	var application := StatusApplicationDefinition.new()
	application.status = burn
	application.chance_percent = 100
	var technique := TechniqueDefinition.new()
	technique.id = &"burning_technique"
	technique.power = 1
	technique.status_applications = [application]
	var result := ActionResolver.new(50, 123).use_technique(attacker, defender, technique)
	_expect(result.succeeded, "Técnica com status válido deveria resolver.", failures)
	_expect(defender.statuses.has(burn.id), "Status garantido deveria ser aplicado ao alvo.", failures)
	_expect(result.applied_status_ids.has(burn.id), "Resultado deveria informar status aplicado.", failures)
	_expect(
		CombatAttribute.evaluate(CombatAttribute.Kind.VIRUS, CombatAttribute.Kind.INFORMATION)
		== CombatAttribute.Matchup.ADVANTAGE,
		"Vírus deveria ter vantagem contra Informação.",
		failures
	)
	_expect(
		CombatAttribute.evaluate(CombatAttribute.Kind.INFORMATION, CombatAttribute.Kind.VACCINE)
		== CombatAttribute.Matchup.ADVANTAGE,
		"Informação deveria ter vantagem contra Vacina.",
		failures
	)
	_expect(
		CombatAttribute.evaluate(CombatAttribute.Kind.VIRUS, CombatAttribute.Kind.VACCINE)
		== CombatAttribute.Matchup.DISADVANTAGE,
		"A direção inversa do ciclo deveria gerar desvantagem.",
		failures
	)
	_expect(
		CombatAttribute.evaluate(CombatAttribute.Kind.INFORMATION, CombatAttribute.Kind.INFORMATION)
		== CombatAttribute.Matchup.NEUTRAL,
		"Atributos iguais deveriam ser neutros.",
		failures
	)
	_expect(
		CombatAttribute.apply_damage_modifier(
			100, CombatAttribute.Kind.VACCINE, CombatAttribute.Kind.VIRUS
		) == 120,
		"Vantagem de atributo deveria aplicar 120% do dano-base.",
		failures
	)
	_expect(
		CombatAttribute.apply_damage_modifier(
			100, CombatAttribute.Kind.VIRUS, CombatAttribute.Kind.VACCINE
		) == 80,
		"Desvantagem de atributo deveria aplicar 80% do dano-base.",
		failures
	)
	_expect(
		CombatAttribute.apply_damage_modifier(
			100, CombatAttribute.Kind.INFORMATION, CombatAttribute.Kind.INFORMATION
		) == 100,
		"Relação neutra deveria preservar 100% do dano-base.",
		failures
	)


static func _test_battle_outcome(failures: Array[String]) -> void:
	var roster := BattleRoster.new()
	var ally := _combatant(&"outcome_ally", 0, 0, 0)
	var opponent := _combatant(&"outcome_opponent", 1, 0, 1)
	roster.add(ally)
	roster.add(opponent)
	_expect(
		BattleOutcome.evaluate(roster).state == BattleOutcome.State.ONGOING,
		"Batalha com dois lados vivos deveria continuar.",
		failures
	)
	opponent.receive_exact_damage(opponent.current_hp)
	var victory := BattleOutcome.evaluate(roster)
	_expect(
		victory.state == BattleOutcome.State.WON and victory.winner_side_id == ally.side_id,
		"Resultado deveria identificar o único lado sobrevivente.",
		failures
	)
	ally.receive_exact_damage(ally.current_hp)
	_expect(
		BattleOutcome.evaluate(roster).state == BattleOutcome.State.DRAW,
		"Batalha sem sobreviventes deveria terminar empatada.",
		failures
	)


static func _test_deterministic_battle_report(failures: Array[String]) -> void:
	var attacker := _combatant(&"report_attacker", 0, 0, 0)
	var defender := _combatant(&"report_defender", 1, 0, 1)
	var action := ActionResolver.new().attack(
		attacker, defender, 10, DamageType.Kind.PHYSICAL
	)
	var report := BattleReport.new()
	_expect(
		report.record_action(1, action, attacker.end_turn()) == OK,
		"Relatório deveria aceitar uma ação resolvida.",
		failures
	)
	var entries := report.entries()
	_expect(entries.size() == 1, "Relatório deveria conter a ação registrada.", failures)
	if not entries.is_empty():
		_expect(entries[0].sequence_number == 1, "Sequência do relatório deveria começar em um.", failures)
		_expect(entries[0].actor_id == attacker.id, "Relatório deveria preservar o ator.", failures)
		_expect(entries[0].applied_damage == action.applied_damage, "Relatório deveria preservar o dano.", failures)
	var serialized := report.to_dict()
	_expect(
		serialized.has("entries") and serialized["entries"].size() == 1,
		"Relatório serializado deveria ter estrutura estável.",
		failures
	)


static func _test_battle_item_and_inventory(failures: Array[String]) -> void:
	var actor := _combatant(&"item_actor", 0, 0, 0)
	var target := _combatant(&"item_target", 0, 1, 1)
	target.receive_exact_damage(30)
	target.current_mp = 5
	var item := BattleItemDefinition.new()
	item.id = &"technical_recovery_item"
	item.hp_restore = 20
	item.mp_restore = 7
	var inventory := BattleItemInventory.new()
	_expect(inventory.add(item.id, 2) == OK, "Inventário deveria aceitar item válido.", failures)
	var result := ActionResolver.new().use_item(actor, target, item)
	_expect(result.succeeded, "Item de recuperação deveria ser utilizável em aliado ferido.", failures)
	_expect(result.restored_hp == 20 and result.restored_mp == 7, "Item deveria informar recuperação aplicada.", failures)
	_expect(inventory.consume(item.id) == OK, "Uso válido deveria permitir consumo do item.", failures)
	_expect(inventory.quantity(item.id) == 1, "Inventário deveria reduzir a quantidade consumida.", failures)


static func _test_complete_battle_flow(failures: Array[String]) -> void:
	var roster := BattleRoster.new()
	var side_zero := _combatant(&"full_battle_side_zero", 0, 0, 0, 10)
	var side_one := _combatant(&"full_battle_side_one", 1, 0, 1, 5)
	roster.add(side_zero)
	roster.add(side_one)
	var cycle := TurnCycle.new()
	var resolver := ActionResolver.new()
	var report := BattleReport.new()
	var action_limit := 20
	while not BattleOutcome.evaluate(roster).is_finished() and action_limit > 0:
		cycle.begin_round(roster)
		while cycle.has_pending_actors() and not BattleOutcome.evaluate(roster).is_finished():
			var actor := cycle.next_actor()
			if actor == null:
				break
			actor.begin_turn()
			var target := roster.first_living_opponent(actor.side_id)
			var action := resolver.attack(actor, target, 20, DamageType.Kind.PHYSICAL)
			var end_turn := actor.end_turn()
			report.record_action(cycle.round_number, action, end_turn)
			action_limit -= 1
	var outcome := BattleOutcome.evaluate(roster)
	_expect(outcome.state == BattleOutcome.State.WON, "Batalha simulada deveria terminar com vencedor.", failures)
	_expect(outcome.winner_side_id == 0, "Combatente mais rápido deveria vencer a simulação estável.", failures)
	_expect(action_limit > 0, "Batalha simulada excedeu o limite de segurança.", failures)
	_expect(report.entry_count() > 0, "Batalha completa deveria produzir relatório de ações.", failures)


static func _test_strategic_enemy_ai(failures: Array[String]) -> void:
	var roster := BattleRoster.new()
	var actor := _combatant(&"strategic_actor", 1, 0, 0)
	var target := _combatant(&"strategic_target", 0, 0, 1)
	roster.add(actor)
	roster.add(target)
	var profile := BattleAiProfile.new()
	profile.defend_below_hp_percent = 30
	actor.receive_exact_damage(80)
	var technique := TechniqueDefinition.new()
	technique.id = &"strategic_technique"
	technique.power = 20
	var decision := StrategicBattleAi.new(profile).decide(actor, roster, technique, 10)
	_expect(
		decision != null and decision.action == AiDecision.ActionKind.DEFEND,
		"Perfil estratégico deveria defender abaixo do limiar configurado.", failures
	)
	actor.restore_hp(100)
	profile.defend_below_hp_percent = 0
	decision = StrategicBattleAi.new(profile).decide(actor, roster, technique, 10)
	_expect(
		decision != null and decision.action == AiDecision.ActionKind.TECHNIQUE,
		"IA estratégica deveria escolher a ação de maior pontuação.", failures
	)

