class_name CoopProfileLoadResult
extends RefCounted

var error: Error = OK
var bundle: CoopPersistenceBundle


static func success(profile: CoopPersistenceBundle) -> CoopProfileLoadResult:
	var result := CoopProfileLoadResult.new()
	result.bundle = profile
	return result


static func failure(load_error: Error) -> CoopProfileLoadResult:
	var result := CoopProfileLoadResult.new()
	result.error = load_error
	return result


func succeeded() -> bool:
	return error == OK and bundle != null
