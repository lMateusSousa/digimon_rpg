class_name TamerBuilderPanel
extends Control

signal profile_applied(profile: TamerProfile)
signal closed

@export var catalog: TamerCustomizationCatalog

@onready var name_edit: LineEdit = $Panel/Margin/Content/Body/Options/Fields/Name
@onready var skin_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/Skin
@onready var hair_style_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/HairStyle
@onready var hair_color_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/HairColor
@onready var outfit_style_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/OutfitStyle
@onready var outfit_color_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/OutfitColor
@onready var accent_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/Accent
@onready var accessory_selector: OptionButton = $Panel/Margin/Content/Body/Options/Fields/Accessory
@onready var preview: TamerAvatar = $Panel/Margin/Content/Body/PreviewCard/Preview
@onready var status_label: Label = $Panel/Margin/Content/Status
@onready var randomize_button: Button = $Panel/Margin/Content/Actions/Randomize
@onready var apply_button: Button = $Panel/Margin/Content/Actions/Apply
@onready var close_button: Button = $Panel/Margin/Content/Actions/Close

var _selectors: Array[OptionButton] = []


func _ready() -> void:
	_selectors = [
		skin_selector, hair_style_selector, hair_color_selector,
		outfit_style_selector, outfit_color_selector, accent_selector,
		accessory_selector,
	]
	_populate_options()
	for selector in _selectors:
		selector.item_selected.connect(_on_option_changed)
	name_edit.text_changed.connect(_on_name_changed)
	randomize_button.pressed.connect(_randomize)
	apply_button.pressed.connect(_apply)
	close_button.pressed.connect(close)
	_load_current_profile()


func open() -> void:
	visible = true
	_load_current_profile()


func close() -> void:
	visible = false
	closed.emit()


func _populate_options() -> void:
	_add_numbered_options(skin_selector, catalog.skin_tones.size(), "TOM")
	_add_numbered_options(hair_style_selector, catalog.hair_styles.size(), "MODELO")
	_add_numbered_options(hair_color_selector, catalog.hair_colors.size(), "COR")
	_add_numbered_options(outfit_style_selector, catalog.outfit_styles.size(), "MODELO")
	_add_numbered_options(outfit_color_selector, catalog.outfit_colors.size(), "COR")
	_add_numbered_options(accent_selector, catalog.accent_colors.size(), "DESTAQUE")
	_add_numbered_options(accessory_selector, catalog.accessories.size(), "ACESSÓRIO")


func _add_numbered_options(selector: OptionButton, count: int, prefix: String) -> void:
	selector.clear()
	for index in count:
		selector.add_item("%s %d" % [prefix, index + 1])


func _load_current_profile() -> void:
	var game_session := get_node_or_null("/root/GameSession")
	if game_session == null:
		return
	var current: TamerProfile = game_session.tamer_profile
	name_edit.text = current.display_name
	var appearance := catalog.normalized(current.appearance)
	skin_selector.select(appearance.skin_tone_index)
	hair_style_selector.select(appearance.hair_style_index)
	hair_color_selector.select(appearance.hair_color_index)
	outfit_style_selector.select(appearance.outfit_style_index)
	outfit_color_selector.select(appearance.outfit_color_index)
	accent_selector.select(appearance.accent_color_index)
	accessory_selector.select(appearance.accessory_index)
	_update_preview()


func _on_option_changed(_index: int) -> void:
	_update_preview()


func _on_name_changed(_new_text: String) -> void:
	_update_preview()


func _update_preview() -> void:
	preview.configure(_profile_from_controls())
	apply_button.disabled = not _profile_from_controls().is_valid()


func _randomize() -> void:
	for selector in _selectors:
		if selector.item_count > 0:
			selector.select(randi_range(0, selector.item_count - 1))
	_update_preview()


func _apply() -> void:
	var profile := _profile_from_controls()
	if not profile.is_valid():
		status_label.text = "DIGITE UM NOME DE ATÉ %d CARACTERES" % TamerProfile.MAX_DISPLAY_NAME_LENGTH
		return
	var game_session := get_node_or_null("/root/GameSession")
	if game_session == null:
		status_label.text = "SESSÃO INDISPONÍVEL"
		return
	game_session.call("replace_tamer_profile", profile.to_dict())
	status_label.text = "TAMER APLICADO À EXPLORAÇÃO"
	profile_applied.emit(game_session.tamer_profile)


func _profile_from_controls() -> TamerProfile:
	var profile := TamerProfile.new()
	profile.display_name = name_edit.text
	profile.appearance.skin_tone_index = skin_selector.selected
	profile.appearance.hair_style_index = hair_style_selector.selected
	profile.appearance.hair_color_index = hair_color_selector.selected
	profile.appearance.outfit_style_index = outfit_style_selector.selected
	profile.appearance.outfit_color_index = outfit_color_selector.selected
	profile.appearance.accent_color_index = accent_selector.selected
	profile.appearance.accessory_index = accessory_selector.selected
	return profile
