class_name ExplorationSavePanel
extends PanelContainer

@onready var slot_selector: OptionButton = $Content/Slot
@onready var save_button: Button = $Content/Actions/Save
@onready var load_button: Button = $Content/Actions/Load
@onready var status_label: Label = $Content/Status

var _player: LabPlayer
var _scene_path := ""
var _service := ExplorationSaveService.new(LocalJsonSaveRepository.new())


func _ready() -> void:
	for index in 3:
		slot_selector.add_item("SLOT %d" % (index + 1))
	slot_selector.add_item("AUTOSAVE")
	slot_selector.item_selected.connect(_on_slot_selected)
	save_button.pressed.connect(_save_selected_slot)
	load_button.pressed.connect(_load_selected_slot)
	_refresh_buttons()


func configure(player: LabPlayer, scene_path: String) -> void:
	_player = player
	_scene_path = scene_path
	_refresh_buttons()


func _selected_slot_id() -> StringName:
	if slot_selector.selected == 3:
		return ExplorationCheckpoint.AUTOSAVE_SLOT
	return StringName("slot_%d" % (slot_selector.selected + 1))


func _on_slot_selected(_index: int) -> void:
	status_label.text = "PRONTO"
	_refresh_buttons()


func _save_selected_slot() -> void:
	if _selected_slot_id() == ExplorationCheckpoint.AUTOSAVE_SLOT:
		status_label.text = "AUTOSAVE É AUTOMÁTICO"
		return
	if _player == null or _scene_path.is_empty():
		status_label.text = "EXPLORAÇÃO INDISPONÍVEL"
		return
	var inventory_state := {}
	var party_state: Array[Dictionary] = []
	var missions_state: Array[Dictionary] = []
	var player_profile_state := {}
	var game_session := get_node_or_null("/root/GameSession")
	if game_session != null:
		inventory_state = game_session.call("inventory_to_dict")
		party_state = game_session.call("creatures_to_array")
		missions_state = game_session.call("missions_to_array")
		player_profile_state = game_session.call("tamer_profile_to_dict")
	var error := _service.save_position(
		_selected_slot_id(), _scene_path, _player.global_position,
		inventory_state, party_state, missions_state, player_profile_state
	)
	status_label.text = "SALVO" if error == OK else "ERRO: %s" % error_string(error)
	_refresh_buttons()


func _load_selected_slot() -> void:
	var loaded := _service.load_position(_selected_slot_id())
	if not loaded.succeeded():
		status_label.text = "SLOT VAZIO"
		_refresh_buttons()
		return
	var scene_path := ExplorationSaveService.read_scene_path(loaded.snapshot)
	var position := ExplorationSaveService.read_player_position(loaded.snapshot)
	if not scene_path.begins_with("res://src/presentation/") or not ResourceLoader.exists(scene_path):
		status_label.text = "SAVE INVÁLIDO"
		return
	var game_flow := get_node_or_null("/root/GameFlow")
	if game_flow == null:
		status_label.text = "FLUXO INDISPONÍVEL"
		return
	var game_session := get_node_or_null("/root/GameSession")
	if game_session != null:
		game_session.call("replace_inventory", loaded.snapshot.inventory_state)
		game_session.call("replace_creatures", loaded.snapshot.party_state)
		game_session.call("replace_missions", loaded.snapshot.missions_state)
		game_session.call("replace_tamer_profile", loaded.snapshot.player_profile_state)
	var error: Error = game_flow.call("travel_to_scene", scene_path, position)
	if error != OK:
		status_label.text = "ERRO: %s" % error_string(error)


func _refresh_buttons() -> void:
	if not is_node_ready():
		return
	save_button.disabled = (
		_player == null
		or _scene_path.is_empty()
		or _selected_slot_id() == ExplorationCheckpoint.AUTOSAVE_SLOT
	)
	load_button.disabled = not _service.available_slots().has(_selected_slot_id())
