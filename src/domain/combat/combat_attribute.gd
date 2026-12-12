class_name CombatAttribute
extends RefCounted

enum Kind {
	UNSET = -1,
	VACCINE = 0,
	VIRUS = 1,
	INFORMATION = 2,
}

enum Matchup {
	DISADVANTAGE = -1,
	NEUTRAL = 0,
	ADVANTAGE = 1,
}

const ADVANTAGE_PERCENT := 120
const NEUTRAL_PERCENT := 100
const DISADVANTAGE_PERCENT := 80


static func evaluate(attacker: Kind, defender: Kind) -> Matchup:
	if attacker == Kind.UNSET or defender == Kind.UNSET or attacker == defender:
		return Matchup.NEUTRAL
	if (
		(attacker == Kind.VACCINE and defender == Kind.VIRUS)
		or (attacker == Kind.VIRUS and defender == Kind.INFORMATION)
		or (attacker == Kind.INFORMATION and defender == Kind.VACCINE)
	):
		return Matchup.ADVANTAGE
	return Matchup.DISADVANTAGE


static func display_name(kind: Kind) -> String:
	match kind:
		Kind.VACCINE:
			return "VACINA"
		Kind.VIRUS:
			return "VÍRUS"
		Kind.INFORMATION:
			return "INFORMAÇÃO"
		_:
			return "NÃO DEFINIDO"


static func damage_percent(matchup: Matchup) -> int:
	match matchup:
		Matchup.ADVANTAGE:
			return ADVANTAGE_PERCENT
		Matchup.DISADVANTAGE:
			return DISADVANTAGE_PERCENT
		_:
			return NEUTRAL_PERCENT


static func apply_damage_modifier(base_damage: int, attacker: Kind, defender: Kind) -> int:
	if base_damage <= 0:
		return 0
	var matchup := evaluate(attacker, defender)
	return roundi(base_damage * damage_percent(matchup) / 100.0)

