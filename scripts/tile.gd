extends Area2D

signal tile_pressed(pos)

# Phase 3.1 최종 보석 타일: 분모 = 색·모양, 숫자 = 분수 값 (가로선 포함)
const BASE_SCALE := Vector2(0.5, 0.5)
const HOVER_SCALE := Vector2(0.55, 0.55)

const DEN_COLORS := {
	2: Color("3b82f6"),   # 파랑 — 다이아몬드
	3: Color("2fa866"),   # 초록 — 삼각형
	4: Color("e05252"),   # 빨강 — 정사각형
	5: Color("14a3a3"),   # 청록 — 오각형
	6: Color("8b5cf6"),   # 보라 — 육각형
	8: Color("f59e0b"),   # 주황 — 별
	10: Color("ec4899"),  # 분홍 — 원
	12: Color("b8863b"),  # 금갈색 — 마름모
}
const FALLBACK_COLOR := Color("64748b")
const BORDER_COLOR := Color(1, 1, 1, 0.92)
const SELECT_COLOR := Color("ffcf5c")

var num: int = 0
var den: int = 1
var grid_position: Vector2i
var is_selected: bool = false
var is_kb_cursor: bool = false
var _pulse_t: float = 0.0
var _hint_time_left: float = 0.0
var _hint_phase: float = 0.0

func _ready() -> void:
	$Sprite2D.visible = false
	scale = BASE_SCALE
	set_process(false)
	queue_redraw()

func setup_fraction(p_num: int, p_den: int) -> void:
	num = p_num
	den = p_den
	queue_redraw()

func set_selected(value: bool) -> void:
	if is_selected == value:
		return
	is_selected = value
	if is_selected:
		_pulse_t = 0.0
	set_process(is_selected or _hint_time_left > 0.0)
	queue_redraw()

func show_hint(duration: float = 0.8) -> void:
	_hint_time_left = duration
	_hint_phase = 0.0
	set_process(true)
	queue_redraw()

func set_kb_cursor(value: bool) -> void:
	if is_kb_cursor == value:
		return
	is_kb_cursor = value
	set_process(is_selected or is_kb_cursor or _hint_time_left > 0.0)
	queue_redraw()

func _process(delta: float) -> void:
	var active := false
	if is_selected or is_kb_cursor:
		_pulse_t += delta
		active = true
	if _hint_time_left > 0.0:
		_hint_time_left = maxf(0.0, _hint_time_left - delta)
		_hint_phase += delta
		active = true
	if not active:
		_hint_time_left = 0.0
		set_process(false)
	queue_redraw()

func _fill_color() -> Color:
	return DEN_COLORS.get(den, FALLBACK_COLOR) as Color

func _shape_points() -> PackedVector2Array:
	match den:
		2: # 다이아몬드
			return PackedVector2Array([Vector2(0, -62), Vector2(56, 0), Vector2(0, 62), Vector2(-56, 0)])
		3: # 삼각형
			return PackedVector2Array([Vector2(0, -62), Vector2(58, 46), Vector2(-58, 46)])
		4: # 정사각형
			return PackedVector2Array([Vector2(-48, -48), Vector2(48, -48), Vector2(48, 48), Vector2(-48, 48)])
		5: # 오각형
			var pts := PackedVector2Array()
			for i in 5:
				var a := -PI / 2.0 + i * TAU / 5.0
				pts.append(Vector2(cos(a), sin(a)) * 61.0)
			return pts
		6: # 육각형
			var pts := PackedVector2Array()
			for i in 6:
				var a := -PI / 2.0 + i * TAU / 6.0
				pts.append(Vector2(cos(a), sin(a)) * 57.0)
			return pts
		8: # 별
			var pts := PackedVector2Array()
			for i in 16:
				var a := -PI / 2.0 + i * TAU / 16.0
				var r := 62.0 if i % 2 == 0 else 43.0
				pts.append(Vector2(cos(a), sin(a)) * r)
			return pts
		12: # 마름모 (넓은 다이아몬드)
			return PackedVector2Array([Vector2(0, -58), Vector2(64, 0), Vector2(0, 58), Vector2(-64, 0)])
		_: # 10(원)과 미등록 분모는 원으로 대체
			return PackedVector2Array()

func _draw() -> void:
	if num <= 0 or den <= 0:
		return
	var fill := _fill_color()
	var pts := _shape_points()
	if pts.is_empty():
		draw_circle(Vector2.ZERO, 60.0, fill)
		draw_arc(Vector2.ZERO, 58.0, 0.0, TAU, 56, BORDER_COLOR, 6.0, true)
	else:
		draw_colored_polygon(pts, fill)
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, BORDER_COLOR, 6.0, true)
	if is_selected:
		var pulse := 0.5 + 0.5 * sin(_pulse_t * 8.0)
		var ring := SELECT_COLOR
		ring.a = 0.45 + 0.55 * pulse
		draw_arc(Vector2.ZERO, 68.0, 0.0, TAU, 56, ring, 5.0 + 2.0 * pulse, true)
	if _hint_time_left > 0.0:
		var hint_pulse := 0.5 + 0.5 * sin(_hint_phase * 16.0)
		var hint_ring := Color("7ef0c0")
		hint_ring.a = 0.35 + 0.65 * hint_pulse
		draw_arc(Vector2.ZERO, 70.0, 0.0, TAU, 56, hint_ring, 5.0 + 2.5 * hint_pulse, true)
	if is_kb_cursor:
		var kb_pulse := 0.5 + 0.5 * sin(_pulse_t * 5.0)
		var kb_ring := Color("7dd3fc")
		kb_ring.a = 0.65 + 0.35 * kb_pulse
		draw_arc(Vector2.ZERO, 74.0, 0.0, TAU, 64, kb_ring, 4.5, true)
		for i in 4:
			var a := -PI / 2.0 + i * TAU / 4.0
			draw_circle(Vector2(cos(a), sin(a)) * 74.0, 5.0, kb_ring)
	_draw_fraction()

func _draw_fraction() -> void:
	var font := ThemeDB.fallback_font
	var num_text := str(num)
	var den_text := str(den)
	var fs := 46 if (num_text.length() == 1 and den_text.length() == 1) else 40
	var ty := 5.0 if den == 3 else 0.0
	var num_w := font.get_string_size(num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var den_w := font.get_string_size(den_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var num_pos := Vector2(-num_w / 2.0, ty - 12.0)
	var den_pos := Vector2(-den_w / 2.0, ty + 40.0)
	var line_y := ty + 1.0
	var line_half := 22.0 if fs == 46 else 18.0
	var shadow := Color(0, 0, 0, 0.35)
	draw_string(font, num_pos + Vector2(2.0, 2.0), num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, shadow)
	draw_string(font, num_pos, num_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
	draw_line(Vector2(-line_half, line_y), Vector2(line_half, line_y), Color.WHITE, 5.0, true)
	draw_string(font, den_pos + Vector2(2.0, 2.0), den_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, shadow)
	draw_string(font, den_pos, den_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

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
