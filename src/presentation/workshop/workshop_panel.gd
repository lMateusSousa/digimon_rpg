class_name WorkshopPanel
extends PanelContainer

signal status_changed(message: String)
signal inventory_changed
signal closed

@export var recipe: CraftingRecipe
@export var equipment: EquipmentDefinition

@onready var creature_selector: OptionButton = $Content/Creature
@onready var recipe_label: Label = $Content/Recipe
@onready var inventory_label: Label = $Content/Inventory
@onready var equipment_label: Label = $Content/Equipment
@onready var status_label: Label = $Content/Status
@onready var craft_button: Button = $Content/Actions/Craft
@onready var equip_button: Button = $Content/Actions/Equip
@onready var unequip_button: Button = $Content/Actions/Unequip
@onready var close_button: Button = $Content/Close

var _game_session: Node


func _ready() -> void:
	_game_session = get_node_or_null("/root/GameSession")
	creature_selector.item_selected.connect(_on_creature_selected)
	craft_button.pressed.connect(_craft)
	equip_button.pressed.connect(_equip)
	unequip_button.pressed.connect(_unequip)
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


func _craft() -> void:
	if _game_session == null:
		return
	var error := CraftingService.craft(recipe, _game_session.inventory, true)
	_set_result("FABRICAÇÃO CONCLUÍDA" if error == OK else "MATERIAIS INSUFICIENTES")
	if error == OK:
		inventory_changed.emit()
	_refresh_state()


func _equip() -> void:
	var creature := _selected_creature()
	if creature == null or _game_session == null:
		return
	var error := EquipmentService.equip_from_inventory(
		_game_session.inventory, creature.equipment, equipment
	)
	_set_result("EQUIPAMENTO INSTALADO" if error == OK else "EQUIPAMENTO INDISPONÍVEL")
	if error == OK:
		inventory_changed.emit()
	_refresh_state()


func _unequip() -> void:
	var creature := _selected_creature()
	if creature == null or _game_session == null:
		return
	var error := EquipmentService.unequip_to_inventory(
		_game_session.inventory, creature.equipment, equipment.slot_id
	)
	_set_result("EQUIPAMENTO REMOVIDO" if error == OK else "SLOT JÁ ESTÁ VAZIO")
	if error == OK:
		inventory_changed.emit()
	_refresh_state()


func _set_result(message: String) -> void:
	status_label.text = message
	status_changed.emit(message)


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
	var configured := recipe != null and recipe.is_valid() and equipment != null and equipment.is_valid()
	var creature := _selected_creature()
	if _game_session == null or not configured:
		recipe_label.text = "CONFIGURAÇÃO INDISPONÍVEL"
		craft_button.disabled = true
		equip_button.disabled = true
		unequip_button.disabled = true
		return
	var inventory: InventoryState = _game_session.inventory
	recipe_label.text = "RECEITA %s\nREQUER %s • PRODUZ %s" % [
		String(recipe.id),
		_quantities_text(recipe.ingredients),
		_quantities_text(recipe.outputs),
	]
	inventory_label.text = "MATERIAL ×%d • EQUIPAMENTO ×%d" % [
		inventory.quantity(&"technical_material"),
		inventory.quantity(equipment.id),
	]
	var equipped := &"" if creature == null else creature.equipment.equipped_item(equipment.slot_id)
	equipment_label.text = "SLOT %s: %s\nMODIFICADORES: %s" % [
		String(equipment.slot_id),
		"VAZIO" if equipped.is_empty() else String(equipped),
		_quantities_text(equipment.modifiers),
	]
	craft_button.disabled = not CraftingService.can_craft(recipe, inventory, true)
	equip_button.disabled = creature == null or inventory.quantity(equipment.id) <= 0
	unequip_button.disabled = creature == null or equipped.is_empty()


func _selected_creature() -> CreaturePersistentState:
	if (
		_game_session == null
		or creature_selector.selected < 0
		or creature_selector.selected >= _game_session.creatures.size()
	):
		return null
	return _game_session.creatures[creature_selector.selected]


func _quantities_text(values: Dictionary) -> String:
	var parts: PackedStringArray = []
	var ids := values.keys()
	ids.sort()
	for raw_id: Variant in ids:
		parts.append("%s ×%d" % [str(raw_id), int(values[raw_id])])
	return ", ".join(parts)
