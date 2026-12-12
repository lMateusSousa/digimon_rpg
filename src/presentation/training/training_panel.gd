class_name TrainingPanel
extends PanelContainer

signal status_changed(message: String)
signal closed

@export var common_training: TrainingDefinition
@export var rest_activity: TrainingDefinition
@export var modifier_policy: DevelopmentModifierPolicy
@export var progression_policy: ProgressionPolicy

@onready var creature_selector: OptionButton = $Content/Creature
@onready var state_label: Label = $Content/State
@onready var progress_label: Label = $Content/Progress
@onready var result_label: Label = $Content/Result
@onready var train_button: Button = $Content/Actions/Train
@onready var rest_button: Button = $Content/Actions/Rest
@onready var close_button: Button = $Content/Close

var _game_session: Node


func _ready() -> void:
	_game_session = get_node_or_null("/root/GameSession")
	creature_selector.item_selected.connect(_on_creature_selected)
	train_button.pressed.connect(_apply_activity.bind(common_training, "TREINO"))
	rest_button.pressed.connect(_apply_activity.bind(rest_activity, "DESCANSO"))
	close_button.pressed.connect(close)
	_refresh()


func open() -> void:
	visible = true
	_refresh()


func close() -> void:
	visible = false
	closed.emit()


func _on_creature_selected(_index: int) -> void:
	_refresh_state()


func _apply_activity(definition: TrainingDefinition, label: String) -> void:
	var creature := _selected_creature()
	if creature == null:
		result_label.text = "CRIATURA INDISPONÍVEL"
		return
	var result := TrainingService.apply(
		creature, definition, modifier_policy, progression_policy
	)
	if not result.succeeded:
		result_label.text = "%s INDISPONÍVEL" % label
		return
	result_label.text = "%s CONCLUÍDO • EFICIÊNCIA %d%%" % [
		label, result.efficiency_percent,
	]
	status_changed.emit("%s: %s" % [String(creature.id), result_label.text])
	_refresh_state()


func _refresh() -> void:
	var previous_index := creature_selector.selected
	creature_selector.clear()
	if _game_session != null:
		for creature: CreaturePersistentState in _game_session.creatures:
			creature_selector.add_item(String(creature.id))
	if creature_selector.item_count > 0:
		creature_selector.select(clampi(previous_index, 0, creature_selector.item_count - 1))
	_refresh_state()


func _refresh_state() -> void:
	var creature := _selected_creature()
	var available := creature != null and _configuration_is_valid()
	train_button.disabled = not available
	rest_button.disabled = not available
	if creature == null:
		state_label.text = "NENHUMA CRIATURA DISPONÍVEL"
		progress_label.text = ""
		return
	state_label.text = (
		"FADIGA %d • ESTRESSE %d • MOTIVAÇÃO %d\n"
		+ "CONFIANÇA %d • AFETO %d • RESPEITO %d"
	) % [
		creature.condition.fatigue,
		creature.condition.stress,
		creature.condition.motivation,
		creature.bond.trust,
		creature.bond.affection,
		creature.bond.respect,
	]
	progress_label.text = "NÍVEL %d • XP %d • TREINO %s" % [
		creature.progression.level,
		creature.progression.total_xp,
		_trained_attributes_text(creature.progression),
	]


func _selected_creature() -> CreaturePersistentState:
	if (
		_game_session == null
		or creature_selector.selected < 0
		or creature_selector.selected >= _game_session.creatures.size()
	):
		return null
	return _game_session.creatures[creature_selector.selected]


func _configuration_is_valid() -> bool:
	return (
		common_training != null
		and common_training.is_valid()
		and rest_activity != null
		and rest_activity.is_valid()
		and modifier_policy != null
		and progression_policy != null
		and progression_policy.is_valid()
	)


func _trained_attributes_text(progression: ProgressionState) -> String:
	if progression.trained_attributes.is_empty():
		return "SEM GANHOS"
	var parts: PackedStringArray = []
	var ids := progression.trained_attributes.keys()
	ids.sort()
	for attribute_id: StringName in ids:
		parts.append("%s +%d" % [
			String(attribute_id), progression.trained_attributes[attribute_id],
		])
	return ", ".join(parts)
