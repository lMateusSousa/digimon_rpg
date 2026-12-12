class_name DamageType
extends RefCounted

enum Kind {
	PHYSICAL,
	SPECIAL,
}


static func display_name(kind: Kind) -> String:
	match kind:
		Kind.PHYSICAL:
			return "FÍSICO"
		Kind.SPECIAL:
			return "ESPECIAL"
		_:
			return "DESCONHECIDO"

