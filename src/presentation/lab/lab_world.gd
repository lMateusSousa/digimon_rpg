class_name LabWorld
extends Node2D

const GRID_SIZE := 32
const LAB_SIZE := Vector2i(1600, 900)

@onready var player: LabPlayer = $Player
@onready var coordinates_label: Label = $Interface/Margin/Panel/Content/Coordinates
@onready var status_label: Label = $Interface/Margin/Panel/Content/Status
@onready var interact_button: Button = $Interface/Margin/Panel/Content/Interact
@onready var save_panel: ExplorationSavePanel = $Interface/SavePanel
@onready var checkpoint: ExplorationCheckpoint = $TechnicalCheckpoint
@onready var mission_trigger: MissionEventTrigger = $TechnicalMissionTrigger
@onready var training_station: TrainingStation = $TechnicalTrainingStation
@onready var training_panel: TrainingPanel = $Interface/TrainingPanel
@onready var workshop_station: WorkshopStation = $TechnicalWorkshopStation
@onready var workshop_panel: WorkshopPanel = $Interface/WorkshopPanel
@onready var inventory_panel: InventoryPanel = $Interface/InventoryPanel
@onready var network_button: Button = $Interface/Margin/Panel/Content/Network
@onready var network_lobby: NetworkLobbyPanel = $Interface/NetworkLobbyPanel
@onready var tamer_builder_button: Button = $Interface/Margin/Panel/Content/TamerBuilder
@onready var tamer_builder: TamerBuilderPanel = $Interface/TamerBuilderPanel
@onready var tamer_avatar: TamerAvatar = $Player/TamerAvatar

var _presence_elapsed := 0.0
var _remote_markers: Dictionary[StringName, RemotePlayerMarker] = {}


func _ready() -> void:
	InputActions.ensure_defaults()
	var game_flow := get_node_or_null("/root/GameFlow")
	if game_flow != null:
		player.global_position = game_flow.call("consume_spawn", player.global_position)
	save_panel.configure(player, scene_file_path)
	interact_button.pressed.connect(player.try_interact)
	player.interaction_completed.connect(_on_interaction_completed)
	checkpoint.save_completed.connect(_on_checkpoint_save_completed)
	mission_trigger.event_recorded.connect(_on_mission_event_recorded)
	training_station.station_requested.connect(_on_training_station_requested)
	training_panel.status_changed.connect(_on_training_status_changed)
	training_panel.closed.connect(_on_training_panel_closed)
	workshop_station.workshop_requested.connect(_on_workshop_requested)
	workshop_panel.status_changed.connect(_on_workshop_status_changed)
	workshop_panel.inventory_changed.connect(inventory_panel.refresh)
	workshop_panel.closed.connect(_on_workshop_panel_closed)
	network_button.pressed.connect(_on_network_requested)
	network_lobby.closed.connect(_on_network_panel_closed)
	var coop_session := get_node("/root/CoopSession")
	coop_session.remote_presence_changed.connect(_on_remote_presence_changed)
	coop_session.roster_changed.connect(_on_network_roster_changed)
	tamer_builder_button.pressed.connect(_on_tamer_builder_requested)
	tamer_builder.profile_applied.connect(_on_tamer_profile_applied)
	tamer_builder.closed.connect(_on_tamer_builder_closed)
	queue_redraw()


func _process(delta: float) -> void:
	coordinates_label.text = "POSIÇÃO  %04d, %04d" % [
		player.global_position.x, player.global_position.y
	]
	interact_button.disabled = not player.has_nearby_interactable()
	_presence_elapsed += delta
	if _presence_elapsed >= 0.1:
		_presence_elapsed = 0.0
		var network_session: EnetSessionTransport = get_node("/root/NetworkSession")
		if network_session.has_active_connection():
			get_node("/root/CoopSession").call(
				"submit_presence", scene_file_path, player.global_position
			)


func _on_interaction_completed(response: String) -> void:
	status_label.text = response


func _on_checkpoint_save_completed(error: Error) -> void:
	status_label.text = "AUTOSAVE CONCLUÍDO" if error == OK else (
		"FALHA NO AUTOSAVE: %s" % error_string(error)
	)


func _on_mission_event_recorded(event_id: StringName) -> void:
	status_label.text = "EVENTO DE MISSÃO: %s" % String(event_id)


func _on_training_station_requested() -> void:
	training_panel.open()
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO


func _on_training_status_changed(message: String) -> void:
	status_label.text = message


func _on_training_panel_closed() -> void:
	player.set_physics_process(true)


func _on_workshop_requested() -> void:
	workshop_panel.open()
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO


func _on_workshop_status_changed(message: String) -> void:
	status_label.text = message


func _on_workshop_panel_closed() -> void:
	player.set_physics_process(true)


func _on_network_requested() -> void:
	network_lobby.open()
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO


func _on_network_panel_closed() -> void:
	player.set_physics_process(true)


func _on_tamer_builder_requested() -> void:
	tamer_builder.open()
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO


func _on_tamer_profile_applied(profile: TamerProfile) -> void:
	tamer_avatar.configure(profile)
	status_label.text = "TAMER ATUALIZADO: %s" % profile.display_name


func _on_tamer_builder_closed() -> void:
	player.set_physics_process(true)


func _on_remote_presence_changed(stable_player_id: StringName, presence: Dictionary) -> void:
	var coop_session := get_node("/root/CoopSession")
	if stable_player_id == coop_session.call("local_stable_player_id"):
		return
	var stored_position: Array = presence.get("position", [])
	if stored_position.size() != 2:
		return
	var position := Vector2(float(stored_position[0]), float(stored_position[1]))
	var marker := _remote_markers.get(stable_player_id) as RemotePlayerMarker
	if marker == null:
		marker = RemotePlayerMarker.new()
		marker.configure(stable_player_id, position)
		_remote_markers[stable_player_id] = marker
		add_child(marker)
	marker.update_presence(str(presence.get("scene_path", "")), position, scene_file_path)


func _on_network_roster_changed(participants: Array[Dictionary]) -> void:
	var active_ids: Dictionary[StringName, bool] = {}
	for participant in participants:
		if participant.get("connected", false):
			active_ids[StringName(str(participant.get("stable_player_id", "")))] = true
	for stable_id in _remote_markers.keys():
		if active_ids.has(stable_id):
			continue
		var marker := _remote_markers[stable_id] as RemotePlayerMarker
		marker.queue_free()
		_remote_markers.erase(stable_id)


func _draw() -> void:
	# A imagem é um conceito provisório; a borda preserva os limites técnicos do mapa.
	draw_rect(Rect2(16, 16, LAB_SIZE.x - 32, LAB_SIZE.y - 32), Color(0.33, 0.84, 0.75, 0.55), false, 2.0)
