class_name BondState
extends RefCounted

var trust := 0
var affection := 0
var respect := 0


func adjust_trust(delta: int) -> void:
	trust = maxi(trust + delta, 0)


func adjust_affection(delta: int) -> void:
	affection = maxi(affection + delta, 0)


func adjust_respect(delta: int) -> void:
	respect = maxi(respect + delta, 0)


func to_dict() -> Dictionary:
	return {"trust": trust, "affection": affection, "respect": respect}


static func from_dict(data: Dictionary) -> BondState:
	var state := BondState.new()
	state.trust = maxi(int(data.get("trust", 0)), 0)
	state.affection = maxi(int(data.get("affection", 0)), 0)
	state.respect = maxi(int(data.get("respect", 0)), 0)
	return state
