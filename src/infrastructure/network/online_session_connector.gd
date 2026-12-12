class_name OnlineSessionConnector
extends RefCounted

## Ponto de extensão para convite/relay. Provedor e autoridade continuam pendentes.
func create_private_session(_options: Dictionary = {}) -> Error:
	return ERR_UNAVAILABLE


func join_private_session(_invite_token: String) -> Error:
	return ERR_UNAVAILABLE


func disconnect_session() -> void:
	pass
