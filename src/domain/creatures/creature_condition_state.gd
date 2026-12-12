class_name CreatureConditionState
extends RefCounted

var fatigue := 0
var stress := 0
var motivation := 0


func adjust_fatigue(delta: int) -> void:
	fatigue = maxi(fatigue + delta, 0)


func adjust_stress(delta: int) -> void:
	stress = maxi(stress + delta, 0)


func adjust_motivation(delta: int) -> void:
	motivation = maxi(motivation + delta, 0)


func to_dict() -> Dictionary:
	return {"fatigue": fatigue, "stress": stress, "motivation": motivation}


static func from_dict(data: Dictionary) -> CreatureConditionState:
	var state := CreatureConditionState.new()
	state.fatigue = maxi(int(data.get("fatigue", 0)), 0)
	state.stress = maxi(int(data.get("stress", 0)), 0)
	state.motivation = maxi(int(data.get("motivation", 0)), 0)
	return state
