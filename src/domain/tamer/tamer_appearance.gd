class_name TamerAppearance
extends RefCounted

var skin_tone_index := 0
var hair_style_index := 0
var hair_color_index := 0
var outfit_style_index := 0
var outfit_color_index := 0
var accent_color_index := 0
var accessory_index := 0


func to_dict() -> Dictionary:
	return {
		"skin_tone_index": skin_tone_index,
		"hair_style_index": hair_style_index,
		"hair_color_index": hair_color_index,
		"outfit_style_index": outfit_style_index,
		"outfit_color_index": outfit_color_index,
		"accent_color_index": accent_color_index,
		"accessory_index": accessory_index,
	}


static func from_dict(data: Dictionary) -> TamerAppearance:
	var appearance := TamerAppearance.new()
	appearance.skin_tone_index = maxi(int(data.get("skin_tone_index", 0)), 0)
	appearance.hair_style_index = maxi(int(data.get("hair_style_index", 0)), 0)
	appearance.hair_color_index = maxi(int(data.get("hair_color_index", 0)), 0)
	appearance.outfit_style_index = maxi(int(data.get("outfit_style_index", 0)), 0)
	appearance.outfit_color_index = maxi(int(data.get("outfit_color_index", 0)), 0)
	appearance.accent_color_index = maxi(int(data.get("accent_color_index", 0)), 0)
	appearance.accessory_index = maxi(int(data.get("accessory_index", 0)), 0)
	return appearance
