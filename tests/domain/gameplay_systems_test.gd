class_name GameplaySystemsTest
extends RefCounted


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_equipment_and_crafting(failures)
	_test_mission_progress(failures)
	_test_progression_and_training(failures)
	_test_battle_participation_progression(failures)
	_test_field_item_use(failures)
	return failures


static func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)


static func _test_equipment_and_crafting(failures: Array[String]) -> void:
	var inventory := InventoryState.new()
	inventory.add(&"technical_material", 3)
	var recipe := CraftingRecipe.new()
	recipe.id = &"technical_recipe"
	recipe.ingredients = {"technical_material": 2}
	recipe.outputs = {"technical_equipment": 1}
	recipe.requires_station = true
	_expect(not CraftingService.can_craft(recipe, inventory, false), "Receita de oficina não deveria funcionar fora dela.", failures)
	_expect(CraftingService.craft(recipe, inventory, true) == OK, "Receita válida deveria consumir e produzir itens.", failures)
	_expect(inventory.quantity(&"technical_material") == 1, "Fabricação deveria consumir ingredientes.", failures)
	var equipment := EquipmentDefinition.new()
	equipment.id = &"technical_equipment"
	equipment.category = ItemCategory.Kind.EQUIPMENT
	equipment.slot_id = &"technical_slot"
	var loadout := EquipmentLoadout.new()
	_expect(
		EquipmentService.equip_from_inventory(inventory, loadout, equipment) == OK,
		"Equipamento disponível deveria ser equipado.", failures
	)
	_expect(loadout.equipped_item(&"technical_slot") == equipment.id, "Loadout deveria registrar equipamento.", failures)
	_expect(inventory.quantity(equipment.id) == 0, "Equipamento equipado deveria sair do inventário.", failures)
	_expect(
		EquipmentService.unequip_to_inventory(inventory, loadout, equipment.slot_id) == OK,
		"Equipamento deveria poder retornar ao inventário.", failures
	)
	_expect(loadout.equipped_item(equipment.slot_id).is_empty(), "Remoção deveria liberar o slot.", failures)
	_expect(inventory.quantity(equipment.id) == 1, "Equipamento removido deveria voltar ao inventário.", failures)


static func _test_mission_progress(failures: Array[String]) -> void:
	var objective := ObjectiveDefinition.new()
	objective.id = &"technical_objective"
	objective.event_id = &"technical_event"
	objective.required_count = 2
	var mission := MissionDefinition.new()
	mission.id = &"technical_mission"
	mission.objectives = [objective]
	var tracker := MissionTracker.new()
	_expect(tracker.start(mission) == OK, "Missão válida deveria iniciar.", failures)
	tracker.record_event({mission.id: mission}, objective.event_id)
	_expect(tracker.state(mission.id).status == MissionState.Status.ACTIVE, "Objetivo incompleto deveria manter missão ativa.", failures)
	tracker.record_event({mission.id: mission}, objective.event_id)
	_expect(tracker.state(mission.id).status == MissionState.Status.COMPLETED, "Contagem suficiente deveria concluir missão.", failures)
	var restored := MissionTracker.from_array(tracker.to_array())
	_expect(restored.state(mission.id).status == MissionState.Status.COMPLETED, "Progresso de missão deveria persistir.", failures)


static func _test_progression_and_training(failures: Array[String]) -> void:
	var creature := CreaturePersistentState.new()
	creature.id = &"technical_creature"
	creature.condition.motivation = 2
	creature.bond.trust = 1
	var progression_policy := ProgressionPolicy.new()
	progression_policy.cumulative_xp_thresholds = [10, 30]
	var modifier_policy := DevelopmentModifierPolicy.new()
	modifier_policy.motivation_weight = 10
	modifier_policy.trust_weight = 5
	var training := TrainingDefinition.new()
	training.id = &"technical_training"
	training.attribute_gains = {"technical_attribute": 10}
	training.fatigue_delta = 2
	training.xp_award = 10
	var result := TrainingService.apply(creature, training, modifier_policy, progression_policy)
	_expect(result.succeeded, "Treinamento válido deveria ser aplicado.", failures)
	_expect(result.efficiency_percent == 125, "Condição e vínculo deveriam alterar eficiência configurada.", failures)
	_expect(
		creature.progression.trained_attributes.get(&"technical_attribute", 0) == 13,
		"Ganho treinado deveria usar eficiência configurável.", failures
	)
	_expect(creature.progression.level == 2, "XP individual deveria atualizar nível pela tabela.", failures)
	_expect(creature.condition.fatigue == 2, "Treinamento deveria alterar fadiga.", failures)


static func _test_field_item_use(failures: Array[String]) -> void:
	var inventory := InventoryState.new()
	inventory.add(&"technical_field_item")
	var creature := CreaturePersistentState.new()
	creature.id = &"technical_target"
	creature.condition.fatigue = 3
	creature.condition.stress = 2
	var item := FieldItemDefinition.new()
	item.id = &"technical_field_item"
	item.category = ItemCategory.Kind.RECOVERY
	item.fatigue_delta = -2
	item.stress_delta = -1
	item.motivation_delta = 1
	_expect(FieldItemService.use(inventory, creature, item) == OK, "Item de campo válido deveria ser consumido.", failures)
	_expect(inventory.quantity(item.id) == 0, "Item de campo deveria sair do inventário.", failures)
	_expect(
		creature.condition.fatigue == 1 and creature.condition.stress == 1,
		"Item de campo deveria alterar condição configurada.", failures
	)


static func _test_battle_participation_progression(failures: Array[String]) -> void:
	var first := CreaturePersistentState.new()
	first.id = &"first_participant"
	var second := CreaturePersistentState.new()
	second.id = &"second_participant"
	var report := BattleReport.new()
	var attack := ActionResult.new()
	attack.succeeded = true
	attack.actor_id = first.id
	attack.target_id = &"technical_opponent"
	attack.action_label = "ATAQUE"
	attack.applied_damage = 25
	attack.target_defeated = true
	report.record_action(1, attack)
	var support := ActionResult.new()
	support.succeeded = true
	support.actor_id = second.id
	support.target_id = first.id
	support.action_label = "ITEM"
	support.restored_hp = 10
	report.record_action(1, support)
	var battle_policy := BattleParticipationPolicy.new()
	battle_policy.action_xp = 2
	battle_policy.support_xp = 3
	battle_policy.target_defeated_xp = 4
	battle_policy.victory_xp = 5
	battle_policy.damage_per_xp = 10
	var level_policy := ProgressionPolicy.new()
	level_policy.cumulative_xp_thresholds = [10, 30]
	var participants: Array[CreaturePersistentState] = [first, second]
	var results := BattleProgressionService.award(
		report, participants, battle_policy, level_policy, true
	)
	_expect(results.size() == 2, "Cada participante ativo deveria receber resultado individual.", failures)
	_expect(first.progression.total_xp == 13, "Dano, derrota e vitória deveriam compor o XP individual.", failures)
	_expect(second.progression.total_xp == 10, "Suporte e vitória deveriam compor o XP individual.", failures)
	_expect(first.progression.level == 2, "XP de batalha deveria atualizar o nível pela tabela.", failures)
	_expect(
		first.progression.participation_xp.get(&"battle_participation", 0) == 13,
		"A origem do XP de batalha deveria permanecer auditável.", failures
	)
