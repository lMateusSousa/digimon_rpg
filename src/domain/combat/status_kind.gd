class_name StatusKind
extends RefCounted

enum Kind {
	BURN,
	FREEZE,
	PARALYSIS,
	POISON,
	CONFUSION,
	SEAL,
	CORRUPTION,
}


static func display_name(kind: Kind) -> String:
	match kind:
		Kind.BURN:
			return "QUEIMADURA"
		Kind.FREEZE:
			return "CONGELAMENTO"
		Kind.PARALYSIS:
			return "PARALISIA"
		Kind.POISON:
			return "ENVENENAMENTO"
		Kind.CONFUSION:
			return "CONFUSÃO"
		Kind.SEAL:
			return "SELAMENTO"
		Kind.CORRUPTION:
			return "CORRUPÇÃO"
		_:
			return "DESCONHECIDO"

