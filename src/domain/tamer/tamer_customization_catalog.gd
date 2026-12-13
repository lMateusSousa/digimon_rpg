class_name TamerCustomizationCatalog
extends Resource

@export var skin_tones: Array[Color] = []
@export var hair_styles: Array[StringName] = []
@export var hair_colors: Array[Color] = []
@export var outfit_styles: Array[StringName] = []
@export var outfit_colors: Array[Color] = []
@export var accent_colors: Array[Color] = []
@export var accessories: Array[StringName] = []


func is_valid() -> bool:
	return (
		not skin_tones.is_empty()
		and not hair_styles.is_empty()
		and not hair_colors.is_empty()
		and not outfit_styles.is_empty()
		and not outfit_colors.is_empty()
		and not accent_colors.is_empty()
		and not accessories.is_empty()
	)


func normalized(source: TamerAppearance) -> TamerAppearance:
	var result := TamerAppearance.new()
	if source == null or not is_valid():
		return result
	result.skin_tone_index = clampi(source.skin_tone_index, 0, skin_tones.size() - 1)
	result.hair_style_index = clampi(source.hair_style_index, 0, hair_styles.size() - 1)
	result.hair_color_index = clampi(source.hair_color_index, 0, hair_colors.size() - 1)
	result.outfit_style_index = clampi(source.outfit_style_index, 0, outfit_styles.size() - 1)
	result.outfit_color_index = clampi(source.outfit_color_index, 0, outfit_colors.size() - 1)
	result.accent_color_index = clampi(source.accent_color_index, 0, accent_colors.size() - 1)
	result.accessory_index = clampi(source.accessory_index, 0, accessories.size() - 1)
	return result
