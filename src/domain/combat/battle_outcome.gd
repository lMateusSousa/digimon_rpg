class_name BattleOutcome
extends RefCounted

enum State {
	ONGOING,
	WON,
	DRAW,
}

var state: State = State.ONGOING
var winner_side_id := -1


static func evaluate(roster: BattleRoster) -> BattleOutcome:
	var outcome := BattleOutcome.new()
	if roster == null:
		outcome.state = State.DRAW
		return outcome
	var living_sides := roster.living_side_ids()
	if living_sides.is_empty():
		outcome.state = State.DRAW
	elif living_sides.size() == 1:
		outcome.state = State.WON
		outcome.winner_side_id = living_sides[0]
	return outcome


func is_finished() -> bool:
	return state != State.ONGOING
