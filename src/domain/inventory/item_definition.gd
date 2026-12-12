class_name ItemDefinition
extends Resource

## Identidade e categoria orientadas a dados; nomes e efeitos ficam no conteúdo aprovado.
@export var id: StringName
@export var category: ItemCategory.Kind = ItemCategory.Kind.MATERIAL


func is_valid() -> bool:
	return not id.is_empty() and category >= 0 and category < ItemCategory.Kind.size()
