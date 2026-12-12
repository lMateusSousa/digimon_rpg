class_name LocalMovementInput
extends MovementInput


func get_vector() -> Vector2:
	return Input.get_vector(
		InputActions.MOVE_LEFT,
		InputActions.MOVE_RIGHT,
		InputActions.MOVE_UP,
		InputActions.MOVE_DOWN
	)

