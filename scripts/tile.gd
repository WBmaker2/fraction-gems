extends Area2D

signal tile_pressed(pos)

# Phase 2.2 그레이박스 타일: {num, den} 분수 값 + 임시 분모별 색 + 분수 숫자
const BASE_SCALE := Vector2(0.5, 0.5)
const HOVER_SCALE := Vector2(0.55, 0.55)
const FONT_SIZE := 48

var num: int = 0
var den: int = 1
var grid_position: Vector2i

func _ready() -> void:
	$Sprite2D.visible = false
	scale = BASE_SCALE
	queue_redraw()

func setup_fraction(p_num: int, p_den: int) -> void:
	num = p_num
	den = p_den
	queue_redraw()

func _draw() -> void:
	if num <= 0 or den <= 0:
		return
	draw_circle(Vector2.ZERO, 60.0, _fill_color())
	draw_arc(Vector2.ZERO, 58.0, 0.0, TAU, 48, Color(1, 1, 1, 0.9), 6.0, true)
	var font := ThemeDB.fallback_font
	var num_text := str(num)
	var den_text := str(den)
	var num_w := font.get_string_size(num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var den_w := font.get_string_size(den_text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	draw_string(font, Vector2(-num_w / 2.0 + 2.0, -14.0 + 2.0), num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color(0, 0, 0, 0.35))
	draw_string(font, Vector2(-num_w / 2.0, -14.0), num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)
	draw_line(Vector2(-34.0, 2.0), Vector2(34.0, 2.0), Color.WHITE, 6.0, true)
	draw_string(font, Vector2(-den_w / 2.0 + 2.0, 50.0 + 2.0), den_text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color(0, 0, 0, 0.35))
	draw_string(font, Vector2(-den_w / 2.0, 50.0), den_text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)

func _fill_color() -> Color:
	match den:
		2:
			return Color("4f7cff")
		4:
			return Color("e85d5d")
		_:
			return Color("64748b")

# Highlight tile when hovering mouse

func _on_mouse_entered():
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "scale", HOVER_SCALE, 0.1)

func _on_mouse_exited():
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "scale", BASE_SCALE, 0.1)

# Letting the main code know that a tile has been pressed

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			tile_pressed.emit(grid_position)

# Animations when tile is moving

func move_to(target_position: Vector2, play_sound: bool = true):
	var tween = create_tween()
	tween.tween_property(self, "position", target_position, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if play_sound:
		tween.finished.connect(_on_move_finished)

# Audio that plays after the tile lands on the board

func _on_move_finished():
	Audio.play("res://sounds/tile-land.ogg", false, 1.2 - (grid_position.y * 0.05), 0.2)
