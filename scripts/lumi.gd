class_name Lumi
extends Control
# Lumi — 별빛 등대를 지키는 작은 등불 요정 (코드 벡터 아바타, Step 4.5)
# 상태: idle · think · cheer · worry. 움직임 줄이기면 둥둥·기울임·점프 같은 장식 모션을 끈다.

const BODY_COLOR := Color("fff1c4")
const BODY_OUTLINE := Color("d99a2b")
const INNER_GLOW := Color(1.0, 0.82, 0.45, 0.55)
const FACE_INK := Color("3a2a4d")
const CHEEK := Color(1.0, 0.55, 0.65, 0.55)
const FLAME_GOLD := Color("ffcf5c")
const FLAME_MINT := Color("7ef0c0")
const SPARK := Color("fff4d6")

var state: String = "idle"
var _t: float = 0.0
var _blink_t: float = 2.0
var _blinking: bool = false
var _cheer_t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(220, 250)
	set_process(true)
	_blink_t = 1.6 + randf() * 2.0

func set_state(new_state: String) -> void:
	if state == new_state:
		return
	state = new_state
	if state == "cheer":
		_cheer_t = 0.95
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	_cheer_t = maxf(0.0, _cheer_t - delta)
	_blink_t -= delta
	if _blink_t <= 0.0:
		_blinking = not _blinking
		_blink_t = 0.11 if _blinking else 1.7 + randf() * 2.5
	queue_redraw()

func _star_points(radius: float, inner: float = 0.42) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 8:
		var a := -PI / 2.0 + i * TAU / 8.0
		var r := radius if i % 2 == 0 else radius * inner
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts

func _draw() -> void:
	var reduce: bool = SettingsData.reduced_motion
	var bob := 0.0
	var jump := 0.0
	var tilt := 0.0
	if not reduce:
		bob = sin(_t * 2.1) * 5.0
		if state == "cheer" and _cheer_t > 0.0:
			jump = -sin((1.0 - _cheer_t / 0.95) * PI) * 34.0
		elif state == "think":
			tilt = sin(_t * 2.4) * 0.07 + 0.04
		elif state == "worry":
			tilt = sin(_t * 1.7) * 0.035
	var center := Vector2(size.x * 0.5, size.y * 0.56 + bob + jump)

	# 은은한 빛무리
	draw_circle(center, 94.0, Color(1.0, 0.85, 0.55, 0.08))
	draw_circle(center, 78.0, Color(1.0, 0.88, 0.62, 0.10))

	draw_set_transform(center, tilt, Vector2.ONE)
	# 몸통
	draw_circle(Vector2.ZERO, 64.0, BODY_COLOR)
	draw_circle(Vector2.ZERO, 46.0, INNER_GLOW)
	draw_arc(Vector2.ZERO, 64.0, 0.0, TAU, 56, BODY_OUTLINE, 5.0, true)
	# 등불 손잡이 아치
	draw_arc(Vector2(0.0, -63.0), 26.0, PI + 0.2, TAU - 0.2, 24, BODY_OUTLINE, 5.0, true)
	# 머리 위 별빛 불꽃
	var flame_scale := 1.0
	if not reduce:
		flame_scale += sin(_t * 5.0) * 0.08
	var flame := PackedVector2Array([
		Vector2(0.0, -112.0 * flame_scale),
		Vector2(14.0, -88.0),
		Vector2(0.0, -72.0),
		Vector2(-14.0, -88.0),
	])
	draw_colored_polygon(flame, FLAME_GOLD)
	var flame_in := PackedVector2Array([
		Vector2(0.0, -101.0 * flame_scale),
		Vector2(6.5, -88.0),
		Vector2(0.0, -80.0),
		Vector2(-6.5, -88.0),
	])
	draw_colored_polygon(flame_in, FLAME_MINT)

	# 팔
	if state == "cheer":
		draw_line(Vector2(-56.0, 8.0), Vector2(-88.0, -25.0), BODY_OUTLINE, 9.0, true)
		draw_circle(Vector2(-89.0, -26.0), 9.0, BODY_COLOR)
		draw_line(Vector2(56.0, 8.0), Vector2(88.0, -25.0), BODY_OUTLINE, 9.0, true)
		draw_circle(Vector2(89.0, -26.0), 9.0, BODY_COLOR)
	elif state == "worry":
		draw_line(Vector2(-55.0, 22.0), Vector2(-76.0, 48.0), BODY_OUTLINE, 8.0, true)
		draw_line(Vector2(55.0, 22.0), Vector2(76.0, 48.0), BODY_OUTLINE, 8.0, true)
	elif state == "think":
		draw_line(Vector2(-55.0, 20.0), Vector2(-74.0, 42.0), BODY_OUTLINE, 8.0, true)
		draw_line(Vector2(55.0, 18.0), Vector2(30.0, 34.0), BODY_OUTLINE, 8.0, true)
		draw_circle(Vector2(28.0, 35.0), 8.0, BODY_COLOR)
	else:
		draw_line(Vector2(-56.0, 16.0), Vector2(-68.0, 38.0), BODY_OUTLINE, 8.0, true)
		draw_line(Vector2(56.0, 16.0), Vector2(68.0, 38.0), BODY_OUTLINE, 8.0, true)

	# 볼
	draw_circle(Vector2(-38.0, 17.0), 10.0, CHEEK)
	draw_circle(Vector2(38.0, 17.0), 10.0, CHEEK)

	# 눈
	var eye_y := -7.0
	if _blinking and not reduce:
		draw_line(Vector2(-31.0, eye_y), Vector2(-13.0, eye_y), FACE_INK, 5.0, true)
		draw_line(Vector2(13.0, eye_y), Vector2(31.0, eye_y), FACE_INK, 5.0, true)
	elif state == "cheer":
		draw_arc(Vector2(-22.0, eye_y + 3.0), 9.0, PI + 0.15, TAU - 0.15, 16, FACE_INK, 5.0, true)
		draw_arc(Vector2(22.0, eye_y + 3.0), 9.0, PI + 0.15, TAU - 0.15, 16, FACE_INK, 5.0, true)
	else:
		var look := Vector2.ZERO
		if state == "think":
			look = Vector2(2.5, -2.5)
		elif state == "worry":
			look = Vector2(0.0, 2.0)
		draw_circle(Vector2(-22.0, eye_y) + look, 7.5, FACE_INK)
		draw_circle(Vector2(22.0, eye_y) + look, 7.5, FACE_INK)
		draw_circle(Vector2(-24.5, eye_y - 2.5) + look, 2.4, Color.WHITE)
		draw_circle(Vector2(19.5, eye_y - 2.5) + look, 2.4, Color.WHITE)
		if state == "worry":
			draw_line(Vector2(-32.0, -23.0), Vector2(-15.0, -18.0), FACE_INK, 4.0, true)
			draw_line(Vector2(32.0, -23.0), Vector2(15.0, -18.0), FACE_INK, 4.0, true)
		elif state == "think":
			draw_line(Vector2(-32.0, -21.0), Vector2(-16.0, -24.0), FACE_INK, 4.0, true)
			draw_line(Vector2(16.0, -22.0), Vector2(31.0, -25.0), FACE_INK, 4.0, true)

	# 입
	if state == "cheer":
		draw_circle(Vector2(0.0, 19.0), 13.0, FACE_INK)
		draw_circle(Vector2(0.0, 23.0), 7.5, Color("ff8b9a"))
	elif state == "worry":
		draw_arc(Vector2(0.0, 30.0), 12.0, PI + 0.2, TAU - 0.2, 16, FACE_INK, 4.5, true)
	elif state == "think":
		draw_line(Vector2(-7.0, 22.0), Vector2(9.0, 18.0), FACE_INK, 4.5, true)
	else:
		draw_arc(Vector2(0.0, 12.0), 14.0, 0.2, PI - 0.2, 18, FACE_INK, 4.5, true)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 반짝이 장식
	if state == "cheer":
		draw_colored_polygon(_star_points_at(Vector2(30.0, 30.0), 10.0), SPARK)
		draw_colored_polygon(_star_points_at(Vector2(-38.0, 14.0), 7.0), FLAME_GOLD)
	elif state == "think":
		var twinkle := 1.0 if reduce else 0.75 + 0.25 * sin(_t * 4.0)
		draw_colored_polygon(_star_points_at(Vector2(72.0, 34.0), 9.0 * twinkle), FLAME_MINT)

func _star_points_at(at: Vector2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 8:
		var a := -PI / 2.0 + i * TAU / 8.0
		var r := radius if i % 2 == 0 else radius * 0.4
		pts.append(at + Vector2(cos(a), sin(a)) * r)
	return pts
