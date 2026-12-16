extends Node
# Feel — 게임 필 래퍼 (Step 4.1)
# Spark·GodotxLabelUp·Juice·PulseLiteUI API는 이 파일 안에서만 직접 호출한다.
# 다른 스크립트는 Feel.*만 호출한다. 움직임 줄이기(SettingsData.reduced_motion)이면
# 파티클·흔들림·히트스톱·플래시·플로팅 텍스트를 끄고 HUD 텍스트만 남긴다.

const FONT_PATH := "res://assets/fonts/NotoSansKR-Regular.ttf"

var _style_score: GodotxLabelUpStyle
var _style_energy: GodotxLabelUpStyle
var _style_bonus: GodotxLabelUpStyle
var _style_chain: GodotxLabelUpStyle
var _style_invalid: GodotxLabelUpStyle
var _style_info: GodotxLabelUpStyle

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if has_node("/root/PulseLiteUI"):
		var pulse := get_node("/root/PulseLiteUI")
		if "bus" in pulse:
			pulse.bus = &"SFX"
	_build_styles()

func _make_style(font_size: int, color: Color, outline: int, duration: float = 0.9, distance: float = 55.0) -> GodotxLabelUpStyle:
	var s := GodotxLabelUpStyle.new()
	var font_res = load(FONT_PATH)
	if font_res is Font:
		s.font = font_res
	s.font_size = font_size
	s.font_color = color
	s.outline_size = outline
	s.outline_color = Color(0.08, 0.06, 0.16, 0.95)
	s.duration = duration
	s.distance = distance
	s.appear_animation = GodotxLabelUpEnums.AppearAnimation.SCALE_IN
	s.exit_animation = GodotxLabelUpEnums.ExitAnimation.FADE_OUT
	return s

func _build_styles() -> void:
	_style_score = _make_style(21, Color("ffcf5c"), 3, 0.8, 46.0)
	_style_energy = _make_style(25, Color("54e0a5"), 4, 1.0, 64.0)
	_style_bonus = _make_style(26, Color("ff9f43"), 4, 1.05, 70.0)
	_style_chain = _make_style(27, Color("f9a8ff"), 4, 1.05, 74.0)
	_style_invalid = _make_style(20, Color("ffd9d9"), 3, 0.8, 40.0)
	_style_info = _make_style(21, Color("fff4d6"), 3, 0.9, 44.0)

func effects_on() -> bool:
	return not SettingsData.reduced_motion

func wire_buttons(root: Node) -> void:
	if root != null:
		PulseLiteUI.wire_buttons(root)

func sfx(event: StringName, volume_offset_db: float = 0.0) -> void:
	PulseLiteUI.play(event, volume_offset_db)

func burst_at(target: Variant, preset: String = "spark") -> void:
	if not effects_on():
		return
	if typeof(target) == TYPE_VECTOR2:
		Spark.burst(target, preset)
	elif target is Node:
		Spark.at(target, preset)

func tile_burst(tile: Node, big: bool = false) -> void:
	if not effects_on() or tile == null:
		return
	Spark.at(tile, "explode" if big else "pickup")

func confetti_at(pos: Vector2, spread_x: float = 0.0) -> void:
	if not effects_on():
		return
	Spark.burst(pos + Vector2(-spread_x, 0.0), "confetti")
	if spread_x > 0.0:
		Spark.burst(pos + Vector2(spread_x, 0.0), "confetti")

func _pop(pos: Vector2, text: String, style: GodotxLabelUpStyle) -> void:
	if not effects_on() or style == null:
		return
	GodotxLabelUp.show(pos, text, style)

func score_pop(pos: Vector2, text: String = "+10") -> void:
	_pop(pos, text, _style_score)

func energy_pop(pos: Vector2, text: String) -> void:
	_pop(pos, text, _style_energy)

func bonus_pop(pos: Vector2, text: String = "삼색 등치 +2!") -> void:
	_pop(pos, text, _style_bonus)

func chain_pop(pos: Vector2, text: String) -> void:
	_pop(pos, text, _style_chain)

func invalid_pop(pos: Vector2) -> void:
	_pop(pos, "같은 값이 아니야", _style_invalid)

func info_pop(pos: Vector2, text: String) -> void:
	_pop(pos, text, _style_info)

func shake(camera: Camera2D, amount: float) -> void:
	if not effects_on() or camera == null:
		return
	Juice.shake(camera, amount)

func hitstop(duration: float = 0.07) -> void:
	if not effects_on():
		return
	Juice.hitstop(duration)

func flash(node: CanvasItem) -> void:
	if not effects_on() or node == null:
		return
	Juice.flash(node)

func pop(node: Node) -> void:
	if not effects_on() or node == null:
		return
	Juice.pop(node)

func small_hit(camera: Camera2D, center: Vector2 = Vector2.ZERO) -> void:
	if not effects_on():
		return
	burst_at(center, "spark")
	shake(camera, 0.14)

func big_hit(camera: Camera2D, center: Vector2) -> void:
	if not effects_on():
		return
	burst_at(center, "explode")
	shake(camera, 0.55)
	hitstop(0.075)
	sfx(&"coin_pickup")

func chain_hit(camera: Camera2D, center: Vector2, chain: int) -> void:
	if not effects_on():
		return
	burst_at(center, "hit")
	shake(camera, 0.22 + minf(float(chain) * 0.06, 0.24))
	if chain >= 2:
		hitstop(0.045)

func lantern_ignite(camera: Camera2D, center: Vector2 = Vector2(640, 320)) -> void:
	sfx(&"reward")
	sfx(&"level_up")
	if not effects_on():
		return
	confetti_at(center, 210.0)
	shake(camera, 0.65)
	hitstop(0.09)
