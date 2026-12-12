class_name InventoryPanel
extends PanelContainer

@export var technical_recovery_item: FieldItemDefinition

@onready var item_list: ItemList = $Content/Items
@onready var use_button: Button = $Content/Use
@onready var status_label: Label = $Content/Status

var _item_ids: Array[StringName] = []


func _ready() -> void:
	use_button.pressed.connect(_use_selected_item)
	item_list.item_selected.connect(_on_item_selected)
	refresh()


func refresh() -> void:
	item_list.clear()
	_item_ids.clear()
	var session := get_node_or_null("/root/GameSession")
	if session == null:
		use_button.disabled = true
		return
	var inventory: InventoryState = session.inventory
	for item_id in inventory.item_ids():
		_item_ids.append(item_id)
		item_list.add_item("%s  ×%d" % [String(item_id), inventory.quantity(item_id)])
	use_button.disabled = true


func _on_item_selected(index: int) -> void:
	use_button.disabled = (
		index < 0
		or index >= _item_ids.size()
		or technical_recovery_item == null
		or _item_ids[index] != technical_recovery_item.id
	)


func _use_selected_item() -> void:
	var selected := item_list.get_selected_items()
	if selected.is_empty():
		return
	var session := get_node_or_null("/root/GameSession")
	if session == null or session.creatures.is_empty():
		status_label.text = "SEM ALVO TÉCNICO"
		return
	var error := FieldItemService.use(
		session.inventory, session.creatures[0], technical_recovery_item
	)
	status_label.text = "ITEM USADO" if error == OK else "USO INDISPONÍVEL"
	refresh()
