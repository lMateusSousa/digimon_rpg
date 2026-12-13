class_name NetworkLobbyPanel
extends PanelContainer

signal closed

@onready var player_id_edit: LineEdit = $Content/PlayerId
@onready var partner_id_edit: LineEdit = $Content/PartnerId
@onready var address_edit: LineEdit = $Content/Address
@onready var port_input: SpinBox = $Content/Port
@onready var reconnect_token_edit: LineEdit = $Content/ReconnectToken
@onready var host_button: Button = $Content/Actions/Host
@onready var join_button: Button = $Content/Actions/Join
@onready var disconnect_button: Button = $Content/Actions/Disconnect
@onready var roster_label: Label = $Content/Roster
@onready var status_label: Label = $Content/Status
@onready var close_button: Button = $Content/Close

var _coordinator: Node
var _network_session: EnetSessionTransport


func _ready() -> void:
	_coordinator = get_node("/root/CoopSession")
	_network_session = get_node("/root/NetworkSession")
	host_button.pressed.connect(_host)
	join_button.pressed.connect(_join)
	disconnect_button.pressed.connect(_disconnect)
	close_button.pressed.connect(close)
	_coordinator.status_changed.connect(_on_status_changed)
	_coordinator.roster_changed.connect(_on_roster_changed)
	_refresh_buttons()


func open() -> void:
	visible = true
	_refresh_buttons()


func close() -> void:
	visible = false
	closed.emit()


func _host() -> void:
	var error: Error = _coordinator.call(
		"host_session",
		StringName(player_id_edit.text.strip_edges()),
		StringName(partner_id_edit.text.strip_edges()),
		int(port_input.value)
	)
	if error == OK:
		reconnect_token_edit.text = _coordinator.call("local_reconnect_token")
	_refresh_buttons()


func _join() -> void:
	_coordinator.call(
		"join_session",
		address_edit.text.strip_edges(),
		int(port_input.value),
		StringName(player_id_edit.text.strip_edges()),
		StringName(partner_id_edit.text.strip_edges()),
		reconnect_token_edit.text.strip_edges()
	)
	_refresh_buttons()


func _disconnect() -> void:
	_coordinator.call("disconnect_session")
	_refresh_buttons()


func _on_status_changed(message: String) -> void:
	status_label.text = message
	var token: String = _coordinator.call("local_reconnect_token")
	if not token.is_empty():
		reconnect_token_edit.text = token
	_refresh_buttons()


func _on_roster_changed(participants: Array[Dictionary]) -> void:
	if participants.is_empty():
		roster_label.text = "PARTICIPANTES: OFFLINE"
		return
	var lines: PackedStringArray = ["PARTICIPANTES: %d/4" % participants.size()]
	for participant in participants:
		lines.append("• %s — %s" % [
			str(participant.get("stable_player_id", "?")),
			"CONECTADO" if participant.get("connected", false) else "RECONECTANDO",
		])
	roster_label.text = "\n".join(lines)


func _refresh_buttons() -> void:
	if _network_session == null:
		return
	var active := _network_session.state != EnetSessionTransport.State.OFFLINE
	host_button.disabled = active
	join_button.disabled = active
	disconnect_button.disabled = not active
