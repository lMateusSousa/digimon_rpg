class_name SaveLoadResult
extends RefCounted

var error: Error = OK
var snapshot: SaveSnapshot


static func success(loaded_snapshot: SaveSnapshot) -> SaveLoadResult:
	var result := SaveLoadResult.new()
	result.snapshot = loaded_snapshot
	return result


static func failure(load_error: Error) -> SaveLoadResult:
	var result := SaveLoadResult.new()
	result.error = load_error
	return result


func succeeded() -> bool:
	return error == OK and snapshot != null

