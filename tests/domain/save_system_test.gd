class_name SaveSystemTest
extends RefCounted


static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_snapshot_round_trip(failures)
	_test_local_repository(failures)
	_test_exploration_save_service(failures)
	_test_autosave_uses_independent_slot(failures)
	_test_inventory_round_trip_and_schema_migration(failures)
	_test_creature_persistent_state(failures)
	_test_tamer_profile_and_schema_migration(failures)
	return failures


static func _expect(condition: bool, message: String, failures: Array[String]) -> void:
	if not condition:
		failures.append(message)


static func _json_normalized(value: Variant) -> Variant:
	return JSON.parse_string(JSON.stringify(value))


static func _snapshot(slot_id: StringName) -> SaveSnapshot:
	var snapshot := SaveSnapshot.new()
	snapshot.slot_id = slot_id
	snapshot.world_state = {"technical_map": "lab", "position": [12, 34]}
	snapshot.party_state = [{"id": "technical_actor", "hp": 75, "mp": 10}]
	snapshot.decisions = {"technical_flag": true}
	snapshot.metadata = {"label": "Test Slot"}
	return snapshot


static func _test_snapshot_round_trip(failures: Array[String]) -> void:
	var original := _snapshot(&"slot_test")
	var restored := SaveSnapshot.from_dict(original.to_dict())
	_expect(restored.is_valid(), "Snapshot restaurado deveria ser válido.", failures)
	_expect(restored.slot_id == original.slot_id, "Slot deveria sobreviver ao round-trip.", failures)
	_expect(restored.world_state == original.world_state, "Estado do mundo deveria sobreviver ao round-trip.", failures)
	_expect(restored.party_state == original.party_state, "Estado do grupo deveria sobreviver ao round-trip.", failures)


static func _test_local_repository(failures: Array[String]) -> void:
	var test_directory := "user://aurora_automated_tests/saves"
	var repository := LocalJsonSaveRepository.new(test_directory)
	var snapshot := _snapshot(&"slot_repository_test")
	var save_error := repository.save(snapshot)
	_expect(save_error == OK, "Repositório local deveria salvar snapshot válido.", failures)
	var loaded := repository.load_slot(snapshot.slot_id)
	_expect(loaded.succeeded(), "Repositório local deveria carregar slot salvo.", failures)
	if loaded.succeeded():
		_expect(
			loaded.snapshot.world_state == _json_normalized(snapshot.world_state),
			"Save carregado deveria preservar dados JSON.",
			failures
		)
	_expect(repository.list_slots().has(snapshot.slot_id), "Listagem deveria incluir slot salvo.", failures)
	_expect(repository.delete_slot(snapshot.slot_id) == OK, "Slot de teste deveria ser excluído.", failures)
	var absolute_directory := ProjectSettings.globalize_path(test_directory)
	DirAccess.remove_absolute(absolute_directory)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aurora_automated_tests"))


static func _test_exploration_save_service(failures: Array[String]) -> void:
	var test_directory := "user://aurora_exploration_save_tests/saves"
	var repository := LocalJsonSaveRepository.new(test_directory)
	var service := ExplorationSaveService.new(repository)
	var expected_position := Vector2(321.5, 654.25)
	var error := service.save_position(
		&"slot_1", "res://src/presentation/lab/lab_world.tscn", expected_position
	)
	_expect(error == OK, "Serviço deveria salvar posição de exploração.", failures)
	var loaded := service.load_position(&"slot_1")
	_expect(loaded.succeeded(), "Serviço deveria carregar posição de exploração.", failures)
	if loaded.succeeded():
		_expect(
			ExplorationSaveService.read_scene_path(loaded.snapshot)
			== "res://src/presentation/lab/lab_world.tscn",
			"Save deveria preservar a cena de exploração.",
			failures
		)
		_expect(
			ExplorationSaveService.read_player_position(loaded.snapshot).is_equal_approx(expected_position),
			"Save deveria preservar a posição do jogador.",
			failures
		)
	repository.delete_slot(&"slot_1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_directory))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aurora_exploration_save_tests"))


static func _test_autosave_uses_independent_slot(failures: Array[String]) -> void:
	var test_directory := "user://aurora_autosave_tests/saves"
	var repository := LocalJsonSaveRepository.new(test_directory)
	var service := ExplorationSaveService.new(repository)
	service.save_position(&"slot_1", "res://manual_scene.tscn", Vector2.ONE)
	service.save_position(&"autosave", "res://checkpoint_scene.tscn", Vector2(2, 3))
	_expect(
		repository.list_slots().has(&"slot_1") and repository.list_slots().has(&"autosave"),
		"Autosave deveria coexistir com slots manuais.",
		failures
	)
	_expect(
		ExplorationSaveService.read_scene_path(service.load_position(&"slot_1").snapshot)
		== "res://manual_scene.tscn",
		"Autosave não deveria sobrescrever save manual.",
		failures
	)
	repository.delete_slot(&"slot_1")
	repository.delete_slot(&"autosave")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_directory))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aurora_autosave_tests"))


static func _test_inventory_round_trip_and_schema_migration(failures: Array[String]) -> void:
	var inventory := InventoryState.new()
	_expect(inventory.add(&"technical_material", 3) == OK, "Inventário deveria aceitar quantidade válida.", failures)
	_expect(inventory.remove(&"technical_material", 1) == OK, "Inventário deveria remover quantidade disponível.", failures)
	_expect(inventory.quantity(&"technical_material") == 2, "Quantidade restante deveria ser determinística.", failures)
	var restored := InventoryState.from_dict(inventory.to_dict())
	_expect(restored.quantity(&"technical_material") == 2, "Inventário deveria sobreviver à serialização.", failures)
	var legacy_data := {
		"schema_version": 1,
		"slot_id": "legacy_slot",
		"world_state": {},
		"party_state": [],
		"decisions": {},
		"metadata": {},
	}
	var migrated := SaveSnapshot.from_dict(legacy_data)
	_expect(migrated.is_valid(), "Save versão 1 deveria continuar carregável.", failures)
	_expect(migrated.inventory_state.is_empty(), "Migração deveria criar inventário vazio para save antigo.", failures)
	var current := SaveSnapshot.new()
	current.slot_id = &"inventory_slot"
	current.inventory_state = inventory.to_dict()
	var current_restored := SaveSnapshot.from_dict(current.to_dict())
	_expect(
		current_restored.inventory_state == inventory.to_dict(),
		"Snapshot atual deveria preservar inventário.",
		failures
	)
	var version_two := {
		"schema_version": 2,
		"slot_id": "version_two_slot",
		"world_state": {},
		"party_state": [],
		"inventory_state": {},
		"decisions": {},
		"metadata": {},
	}
	var version_two_migrated := SaveSnapshot.from_dict(version_two)
	_expect(version_two_migrated.is_valid(), "Save versão 2 deveria continuar carregável.", failures)
	_expect(version_two_migrated.missions_state.is_empty(), "Migração da versão 2 deveria iniciar missões vazias.", failures)


static func _test_creature_persistent_state(failures: Array[String]) -> void:
	var creature := CreaturePersistentState.new()
	creature.id = &"technical_creature"
	creature.condition.adjust_fatigue(4)
	creature.condition.adjust_stress(2)
	creature.condition.adjust_motivation(7)
	creature.bond.adjust_trust(3)
	creature.bond.adjust_affection(5)
	creature.bond.adjust_respect(1)
	creature.personality.set_trait(&"technical_trait", -2)
	var memory := MemoryRecord.new()
	memory.id = &"technical_memory"
	memory.context = {"decision": "placeholder"}
	_expect(creature.remember(memory) == OK, "Criatura deveria registrar memória válida.", failures)
	var restored := CreaturePersistentState.from_dict(creature.to_dict())
	_expect(restored.is_valid(), "Estado persistente restaurado deveria ser válido.", failures)
	_expect(restored.condition.fatigue == 4, "Fadiga deveria persistir.", failures)
	_expect(restored.bond.affection == 5, "Afeto deveria persistir independentemente.", failures)
	_expect(restored.personality.value(&"technical_trait") == -2, "Traço dinâmico deveria persistir.", failures)
	_expect(restored.memories.size() == 1, "Memórias deveriam persistir.", failures)


static func _test_tamer_profile_and_schema_migration(failures: Array[String]) -> void:
	var profile := TamerProfile.new()
	profile.display_name = "Technical Tamer"
	profile.appearance.hair_style_index = 2
	profile.appearance.outfit_color_index = 3
	var snapshot := SaveSnapshot.new()
	snapshot.slot_id = &"tamer_slot"
	snapshot.player_profile_state = profile.to_dict()
	var restored_snapshot := SaveSnapshot.from_dict(snapshot.to_dict())
	var restored := TamerProfile.from_dict(restored_snapshot.player_profile_state)
	_expect(restored.is_valid(), "Perfil do Tamer deveria sobreviver ao save.", failures)
	_expect(restored.display_name == profile.display_name, "Nome do Tamer deveria persistir.", failures)
	_expect(restored.appearance.hair_style_index == 2, "Cabelo escolhido deveria persistir.", failures)
	var version_three := {
		"schema_version": 3,
		"slot_id": "version_three_slot",
		"world_state": {},
		"party_state": [],
		"inventory_state": {},
		"missions_state": [],
		"decisions": {},
		"metadata": {},
	}
	var migrated := SaveSnapshot.from_dict(version_three)
	_expect(migrated.is_valid(), "Save versão 3 deveria continuar carregável.", failures)
	_expect(migrated.player_profile_state.is_empty(), "Migração da versão 3 deveria aceitar perfil vazio.", failures)

