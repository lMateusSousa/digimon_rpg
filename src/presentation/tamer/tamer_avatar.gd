class_name TamerAvatar
extends Node2D

@export var catalog: TamerCustomizationCatalog
@export var preview_mode := false

var profile := TamerProfile.new()
var _direction := Vector2.DOWN
var _walk_elapsed := 0.0
var _preview_direction_index := 0


func _ready() -> void:
	if not preview_mode:
		var game_session := get_node_or_null("/root/GameSession")
		if game_session != null:
			profile = game_session.tamer_profile
	queue_redraw()


func configure(configured_profile: TamerProfile) -> void:
	if configured_profile != null:
		profile = configured_profile
	queue_redraw()


func _process(delta: float) -> void:
	var moving := true
	if preview_mode:
		_walk_elapsed += delta
		_preview_direction_index = int(_walk_elapsed / 1.4) % 4
		_direction = [Vector2.DOWN, Vector2.LEFT, Vector2.UP, Vector2.RIGHT][
			_preview_direction_index
		]
	else:
		var body := get_parent() as CharacterBody2D
		moving = body != null and body.velocity.length_squared() > 1.0
		if moving:
			_direction = body.velocity.normalized()
			_walk_elapsed += delta
	queue_redraw()


func _draw() -> void:
	if catalog == null or not catalog.is_valid():
		return
	var appearance := catalog.normalized(profile.appearance)
	var skin := catalog.skin_tones[appearance.skin_tone_index]
	var hair := catalog.hair_colors[appearance.hair_color_index]
	var outfit := catalog.outfit_colors[appearance.outfit_color_index]
	var accent := catalog.accent_colors[appearance.accent_color_index]
	var walk_offset := 1 if int(_walk_elapsed * 8.0) % 2 == 0 else -1
	var outline := Color("111827")
	# Sombra e pernas.
	draw_ellipse(Vector2(0, 15), 12.0, 5.0, Color(0, 0, 0, 0.28))
	draw_rect(Rect2(-8, 8 + walk_offset, 6, 10), outline)
	draw_rect(Rect2(2, 8 - walk_offset, 6, 10), outline)
	draw_rect(Rect2(-7, 7 + walk_offset, 4, 9), outfit.darkened(0.25))
	draw_rect(Rect2(3, 7 - walk_offset, 4, 9), outfit.darkened(0.25))
	# Corpo em camadas.
	draw_rect(Rect2(-11, -6, 22, 17), outline)
	draw_rect(Rect2(-9, -5, 18, 14), outfit)
	if appearance.outfit_style_index == 0:
		draw_rect(Rect2(-2, -5, 4, 14), accent)
	elif appearance.outfit_style_index == 1:
		draw_rect(Rect2(-7, 2, 14, 3), accent)
	else:
		draw_arc(Vector2(0, -3), 6.0, 0.0, PI, 8, accent, 2.0)
	# Cabeça, cabelo e orientação.
	draw_rect(Rect2(-9, -20, 18, 16), outline)
	draw_rect(Rect2(-7, -18, 14, 13), skin)
	if appearance.hair_style_index == 0:
		draw_rect(Rect2(-8, -20, 16, 6), hair)
	elif appearance.hair_style_index == 1:
		draw_polygon(PackedVector2Array([
			Vector2(-9, -14), Vector2(-8, -21), Vector2(-3, -18),
			Vector2(1, -23), Vector2(4, -18), Vector2(9, -20), Vector2(8, -13),
		]), PackedColorArray([hair]))
	else:
		draw_rect(Rect2(-9, -20, 18, 7), hair)
		draw_rect(Rect2(-9, -16, 4, 15), hair)
		draw_rect(Rect2(5, -16, 4, 15), hair)
	if _direction.y > -0.5:
		var eye_y := -12.0
		if absf(_direction.x) > 0.5:
			var eye_x := 3.0 if _direction.x > 0 else -3.0
			draw_rect(Rect2(eye_x - 1, eye_y, 2, 2), outline)
		else:
			draw_rect(Rect2(-4, eye_y, 2, 2), outline)
			draw_rect(Rect2(2, eye_y, 2, 2), outline)
	if appearance.accessory_index == 1:
		draw_line(Vector2(-6, -11), Vector2(6, -11), accent, 2.0)
	elif appearance.accessory_index == 2:
		draw_arc(Vector2(0, -14), 9.0, PI, TAU, 12, accent, 2.0)
		draw_rect(Rect2(-10, -15, 3, 6), accent)
		draw_rect(Rect2(7, -15, 3, 6), accent)
