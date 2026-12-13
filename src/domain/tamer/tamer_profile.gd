class_name TamerProfile
extends RefCounted

const MAX_DISPLAY_NAME_LENGTH := 24

var display_name := ""
var appearance := TamerAppearance.new()


func is_valid() -> bool:
	var trimmed := display_name.strip_edges()
	return not trimmed.is_empty() and trimmed.length() <= MAX_DISPLAY_NAME_LENGTH


func to_dict() -> Dictionary:
	return {
		"display_name": display_name.strip_edges(),
		"appearance": appearance.to_dict(),
	}


static func from_dict(data: Dictionary) -> TamerProfile:
	var profile := TamerProfile.new()
	profile.display_name = str(data.get("display_name", "")).strip_edges().left(
		MAX_DISPLAY_NAME_LENGTH
	)
	var stored_appearance: Variant = data.get("appearance")
	if stored_appearance is Dictionary:
		profile.appearance = TamerAppearance.from_dict(stored_appearance)
	return profile
