extends SceneTree

const REQUIRED_RESOURCES := [
	"res://src/presentation/lab/lab_world.tscn",
	"res://src/presentation/lab/lab_ambient_effects.gd",
	"res://assets/concepts/provisional_lab_concept_v2.png",
	"res://src/presentation/exploration/technical_interior.tscn",
	"res://src/presentation/exploration/world_interactable.gd",
	"res://src/presentation/exploration/area_transition.gd",
	"res://src/presentation/exploration/battle_encounter_trigger.gd",
	"res://src/presentation/battle/technical_battle.tscn",
	"res://src/application/session/game_flow.gd",
	"res://src/application/session/game_session.gd",
	"res://src/domain/inventory/item_category.gd",
	"res://src/domain/inventory/item_definition.gd",
	"res://src/domain/inventory/inventory_state.gd",
	"res://src/domain/inventory/field_item_definition.gd",
	"res://src/domain/inventory/field_item_service.gd",
	"res://src/presentation/exploration/technical_follower.gd",
	"res://src/presentation/inventory/inventory_panel.tscn",
	"res://src/presentation/input/virtual_joystick.tscn",
	"res://src/presentation/missions/mission_event_trigger.gd",
	"res://src/presentation/training/training_station.gd",
	"res://src/presentation/training/training_panel.tscn",
	"res://data/technical/training/technical_common_training.tres",
	"res://data/technical/training/technical_rest.tres",
	"res://data/technical/training/technical_development_modifier_policy.tres",
	"res://data/technical/progression/technical_progression_policy.tres",
	"res://data/technical/progression/technical_battle_participation_policy.tres",
	"res://src/presentation/workshop/workshop_station.gd",
	"res://src/presentation/workshop/workshop_panel.tscn",
	"res://data/technical/items/technical_material.tres",
	"res://data/technical/equipment/technical_equipment.tres",
	"res://data/technical/crafting/technical_equipment_recipe.tres",
	"res://src/domain/creatures/creature_condition_state.gd",
	"res://src/domain/creatures/bond_state.gd",
	"res://src/domain/creatures/personality_state.gd",
	"res://src/domain/creatures/memory_record.gd",
	"res://src/domain/creatures/creature_persistent_state.gd",
	"res://src/domain/tamer/tamer_appearance.gd",
	"res://src/domain/tamer/tamer_profile.gd",
	"res://src/domain/tamer/tamer_customization_catalog.gd",
	"res://data/technical/tamer/technical_tamer_catalog.tres",
	"res://src/presentation/tamer/tamer_avatar.tscn",
	"res://src/presentation/tamer/tamer_builder_panel.tscn",
	"res://src/domain/inventory/equipment_definition.gd",
	"res://src/domain/inventory/equipment_loadout.gd",
	"res://src/domain/inventory/equipment_service.gd",
	"res://src/domain/crafting/crafting_recipe.gd",
	"res://src/domain/crafting/crafting_service.gd",
	"res://src/domain/missions/objective_definition.gd",
	"res://src/domain/missions/mission_definition.gd",
	"res://src/domain/missions/mission_state.gd",
	"res://src/domain/missions/mission_tracker.gd",
	"res://src/domain/progression/progression_policy.gd",
	"res://src/domain/progression/progression_state.gd",
	"res://src/domain/progression/battle_participation_policy.gd",
	"res://src/domain/progression/battle_progression_result.gd",
	"res://src/domain/progression/battle_progression_service.gd",
	"res://src/domain/training/development_modifier_policy.gd",
	"res://src/domain/training/training_definition.gd",
	"res://src/domain/training/training_result.gd",
	"res://src/domain/training/training_service.gd",
	"res://src/domain/combat/combatant_stats.gd",
	"res://src/domain/combat/combat_attribute.gd",
	"res://src/domain/combat/damage_formula.gd",
	"res://src/domain/combat/action_resolver.gd",
	"res://src/domain/combat/battle_item_definition.gd",
	"res://src/domain/combat/battle_item_inventory.gd",
	"res://src/domain/combat/simple_battle_ai.gd",
	"res://src/domain/combat/battle_ai_profile.gd",
	"res://src/domain/combat/strategic_battle_ai.gd",
	"res://src/presentation/battle/battle_animation_director.gd",
	"res://src/presentation/battle/battle_actor_placeholder.gd",
	"res://src/domain/combat/status_collection.gd",
	"res://src/domain/combat/status_application_definition.gd",
	"res://src/application/save/save_snapshot.gd",
	"res://src/application/save/exploration_save_service.gd",
	"res://src/presentation/save/exploration_save_panel.tscn",
	"res://src/presentation/save/exploration_checkpoint.gd",
	"res://src/infrastructure/persistence/local_json_save_repository.gd",
	"res://src/domain/combat/combatant_state.gd",
	"res://src/domain/combat/battle_roster.gd",
	"res://src/domain/combat/battle_outcome.gd",
	"res://src/domain/combat/battle_log_entry.gd",
	"res://src/domain/combat/battle_report.gd",
	"res://src/domain/combat/turn_cycle.gd",
	"res://src/domain/combat/technique_definition.gd",
	"res://src/infrastructure/network/offline_session_transport.gd",
	"res://src/application/multiplayer/network_envelope.gd",
	"res://src/application/multiplayer/session_participant.gd",
	"res://src/application/multiplayer/session_roster.gd",
	"res://src/application/multiplayer/command_sequence_guard.gd",
	"res://src/application/multiplayer/reconnect_registry.gd",
	"res://src/application/multiplayer/coop_persistence_bundle.gd",
	"res://src/application/multiplayer/coop_persistence_service.gd",
	"res://src/infrastructure/persistence/coop_profile_load_result.gd",
	"res://src/infrastructure/persistence/local_coop_profile_repository.gd",
	"res://src/infrastructure/network/local_session_hub.gd",
	"res://src/infrastructure/network/in_memory_session_transport.gd",
	"res://src/infrastructure/network/online_session_connector.gd",
	"res://src/infrastructure/network/enet_session_transport.gd",
	"res://src/application/multiplayer/coop_session_coordinator.gd",
	"res://src/presentation/multiplayer/network_lobby_panel.tscn",
	"res://src/presentation/multiplayer/remote_player_marker.gd",
]


func _init() -> void:
	var failures: Array[String] = []
	var loaded_resources: Dictionary[String, Resource] = {}
	for path in REQUIRED_RESOURCES:
		var resource := load(path)
		if resource == null:
			failures.append("Não foi possível carregar: %s" % path)
		elif resource is GDScript and not (resource as GDScript).can_instantiate():
			failures.append("O script não compilou: %s" % path)
		else:
			loaded_resources[path] = resource

	for path in loaded_resources:
		var resource := loaded_resources[path]
		if resource is not PackedScene:
			continue
		var scene := resource as PackedScene
		var instance := scene.instantiate()
		if instance == null:
			failures.append("A cena não pôde ser instanciada: %s" % path)
		else:
			instance.free()

	var mechanics_suite := load("res://tests/domain/combat_mechanics_test.gd")
	if mechanics_suite == null or not mechanics_suite.can_instantiate():
		failures.append("A suíte de mecânicas de combate não compilou.")
	else:
		var mechanics_failures: Array[String] = mechanics_suite.run()
		failures.append_array(mechanics_failures)

	var save_suite := load("res://tests/domain/save_system_test.gd")
	if save_suite == null or not save_suite.can_instantiate():
		failures.append("A suíte de salvamento não compilou.")
	else:
		var save_failures: Array[String] = save_suite.run()
		failures.append_array(save_failures)

	var gameplay_suite := load("res://tests/domain/gameplay_systems_test.gd")
	if gameplay_suite == null or not gameplay_suite.can_instantiate():
		failures.append("A suíte de sistemas de jogo não compilou.")
	else:
		var gameplay_failures: Array[String] = gameplay_suite.run()
		failures.append_array(gameplay_failures)

	var network_suite := load("res://tests/domain/network_foundation_test.gd")
	if network_suite == null or not network_suite.can_instantiate():
		failures.append("A suíte de fundação de rede não compilou.")
	else:
		var network_failures: Array[String] = network_suite.run()
		failures.append_array(network_failures)

	if failures.is_empty():
		print("SMOKE TEST: OK")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

