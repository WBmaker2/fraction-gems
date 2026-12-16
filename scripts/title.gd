extends Control
# 타이틀 화면 (Step 4.6) — 시작·등불 지도·설정·크레딧·업데이트 내역 + 별빛 등대 배경 + 루미

const LUMI_SCRIPT := preload("res://scripts/lumi.gd")
const SETTINGS_SCENE := preload("res://scenes/settings.tscn")
const CREDITS_SCENE := preload("res://scenes/credits.tscn")

var _t := 0.0
var _stars: Array = []
var _lumi: Control
var _start_button: Button
var _start_detail: Label
var _settings_panel: Control
var _credits_panel: Control
var _overlay_open := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_refresh_start()
	Feel.wire_buttons(self)
	SettingsData.apply_text_scale(self)
	set_process(true)

func _build_ui() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261215
	for i in 78:
		_stars.append({
			"pos": Vector2(rng.randf_range(20.0, 1260.0), rng.randf_range(18.0, 470.0)),
			"r": rng.randf_range(1.2, 3.0),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(1.2, 2.6),
		})

	var title := UiKit.make_label("분수 젬 마스터", 68, UiKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	title.name = "Title"
	title.position = Vector2(0, 52)
	title.size = Vector2(1280, 88)
	title.add_theme_color_override("font_outline_color", Color("141a36"))
	title.add_theme_constant_override("outline_size", 10)
	add_child(title)

	var subtitle := UiKit.make_label("별빛 등대를 되살리는 등치분수 매치-3", 24, UiKit.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	subtitle.name = "Subtitle"
	subtitle.position = Vector2(0, 142)
	subtitle.size = Vector2(1280, 36)
	subtitle.add_theme_color_override("font_outline_color", Color("141a36"))
	subtitle.add_theme_constant_override("outline_size", 6)
	add_child(subtitle)

	var tagline := UiKit.make_label("분모가 달라도 크기가 같으면 이어져요!", 19, UiKit.MINT, HORIZONTAL_ALIGNMENT_CENTER)
	tagline.name = "Tagline"
	tagline.position = Vector2(0, 186)
	tagline.size = Vector2(1280, 30)
	tagline.add_theme_color_override("font_outline_color", Color("141a36"))
	tagline.add_theme_constant_override("outline_size", 4)
	add_child(tagline)

	_start_button = UiKit.make_button("시작", true, 30, Vector2(364, 68))
	_start_button.name = "StartButton"
	_start_button.position = Vector2(458, 250)
	_start_button.size = Vector2(364, 68)
	_start_button.pressed.connect(_on_start_pressed)
	add_child(_start_button)
	UiKit.add_pulse(_start_button)

	_start_detail = UiKit.make_label("", 18, UiKit.SOFT_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_start_detail.name = "StartDetail"
	_start_detail.position = Vector2(438, 322)
	_start_detail.size = Vector2(404, 28)
	_start_detail.add_theme_color_override("font_outline_color", Color("0d1228"))
	_start_detail.add_theme_constant_override("outline_size", 4)
	add_child(_start_detail)

	var map_button := UiKit.make_button("등불 지도", false, 21, Vector2(364, 52))
	map_button.name = "MapButton"
	map_button.position = Vector2(458, 360)
	map_button.size = Vector2(364, 52)
	UiKit.apply_icon(map_button, "map", 24)
	map_button.pressed.connect(_on_map_pressed)
	add_child(map_button)

	var settings_button := UiKit.make_button("설정", false, 18, Vector2(110, 46))
	settings_button.name = "SettingsButton"
	settings_button.position = Vector2(458, 426)
	settings_button.size = Vector2(110, 46)
	UiKit.apply_icon(settings_button, "cog", 20)
	settings_button.pressed.connect(_on_settings_pressed)
	add_child(settings_button)

	var credits_button := UiKit.make_button("크레딧", false, 18, Vector2(110, 46))
	credits_button.name = "CreditsButton"
	credits_button.position = Vector2(585, 426)
	credits_button.size = Vector2(110, 46)
	UiKit.apply_icon(credits_button, "star", 20)
	credits_button.pressed.connect(_on_credits_pressed)
	add_child(credits_button)

	var updates_button := UiKit.make_button("업데이트 내역", false, 17, Vector2(124, 46))
	updates_button.name = "UpdatesButton"
	updates_button.position = Vector2(698, 426)
	updates_button.size = Vector2(124, 46)
	updates_button.pressed.connect(_on_updates_pressed)
	add_child(updates_button)

	_lumi = LUMI_SCRIPT.new()
	_lumi.name = "TitleLumi"
	_lumi.position = Vector2(930, 292)
	_lumi.size = Vector2(270, 310)
	add_child(_lumi)

	var hints := UiKit.make_label("Enter 시작 · 방향키/Enter 타일 조작 · H 힌트 · M 음소거 · Esc 일시정지", 16, UiKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	hints.name = "InputHint"
	hints.position = Vector2(0, 668)
	hints.size = Vector2(1280, 28)
	hints.add_theme_color_override("font_outline_color", Color("0d1228"))
	hints.add_theme_constant_override("outline_size", 4)
	add_child(hints)

	# 오버레이 (필요할 때만 표시)
	_settings_panel = SETTINGS_SCENE.instantiate()
	_settings_panel.name = "SettingsPanel"
	add_child(_settings_panel)
	_settings_panel.closed.connect(_on_overlay_closed)

	_credits_panel = CREDITS_SCENE.instantiate()
	_credits_panel.name = "CreditsPanel"
	add_child(_credits_panel)
	_credits_panel.closed.connect(_on_overlay_closed)

func _refresh_start() -> void:
	var target_index := _recommended_lantern_index()
	var lantern_id := "lantern-%d" % target_index
	SaveGame.selected_lantern_id = lantern_id
	var stage := StageData.load_lantern(lantern_id)
	_start_detail.text = "등불 %d부터 이어서 · %d×%d · 목표 에너지 %d" % [target_index, int(stage.get("cols", 7)), int(stage.get("rows", 7)), int(stage.get("goal_energy", 8))]
	_start_button.grab_focus()

func _recommended_lantern_index() -> int:
	var unlocked := clampi(SaveGame.unlocked_lantern, 1, 6)
	for i in range(1, unlocked + 1):
		var rec := SaveGame.get_record("lantern-%d" % i)
		if not bool(rec.get("cleared", false)):
			return i
	return unlocked

func _on_start_pressed() -> void:
	if Transition.is_busy():
		return
	Feel.sfx(&"menu_confirm")
	SaveGame.selected_lantern_id = "lantern-%d" % _recommended_lantern_index()
	Transition.change_scene("res://scenes/main.tscn")

func _on_map_pressed() -> void:
	if Transition.is_busy():
		return
	Feel.sfx(&"menu_confirm")
	SaveGame.selected_lantern_id = ""
	Transition.change_scene("res://scenes/lantern_map.tscn")

func _on_settings_pressed() -> void:
	_overlay_open = true
	_settings_panel.open()

func _on_credits_pressed() -> void:
	_overlay_open = true
	_credits_panel.open("credits")

func _on_updates_pressed() -> void:
	_overlay_open = true
	_credits_panel.open("updates")

func _on_overlay_closed() -> void:
	_overlay_open = false
	_refresh_start()

func _process(delta: float) -> void:
	if SettingsData.reduced_motion:
		return
	_t += delta
	queue_redraw()

func _draw() -> void:
	var vw := size.x
	var vh := size.y
	# 밤하늘 그라데이션 (띠)
	var top := Color("0a0f24")
	var mid := Color("1b2a55")
	var low := Color("2a3f73")
	var horizon_y := 500.0
	var bands := 10
	for i in bands:
		var t0 := float(i) / float(bands)
		var t1 := float(i + 1) / float(bands)
		var col := top.lerp(mid, t0 / 0.72) if t0 < 0.72 else mid.lerp(low, (t0 - 0.72) / 0.28)
		draw_rect(Rect2(0.0, t0 * horizon_y, vw, (t1 - t0) * horizon_y + 1.0), col)
	# 바다
	draw_rect(Rect2(0.0, horizon_y, vw, maxf(vh - horizon_y, 220.0)), Color("102044"))
	for i in 18:
		var y := horizon_y + 24.0 + i * 30.0
		if y > vh + 20.0:
			break
		var wave := Color(0.45, 0.65, 0.95, maxf(0.04, 0.10 + i * 0.008))
		draw_line(Vector2(0.0, y), Vector2(vw, y), wave, 2.0)
	# 별
	for star in _stars:
		var a := 0.55 + 0.35 * sin(_t * float(star.speed) + float(star.phase))
		if SettingsData.reduced_motion:
			a = 0.7
		var c := Color(1.0, 0.95, 0.8, a)
		draw_circle(star.pos, float(star.r), c)
	# 달
	var moon_pos := Vector2(vw - 200.0, 128.0)
	draw_circle(moon_pos, 70.0, Color(1.0, 0.9, 0.65, 0.08))
	draw_circle(moon_pos, 46.0, Color("ffe9b0"))
	draw_circle(moon_pos + Vector2(-16.0, -10.0), 40.0, Color("0e1530"))
	# 등대 섬
	var rock := PackedVector2Array([Vector2(40.0, 590.0), Vector2(100.0, 540.0), Vector2(270.0, 528.0), Vector2(360.0, 570.0), Vector2(390.0, 620.0), Vector2(20.0, 620.0)])
	draw_colored_polygon(rock, Color("131a36"))
	draw_line(Vector2(40.0, 590.0), Vector2(150.0, 540.0), Color(0.55, 0.65, 0.9, 0.18), 3.0)
	# 등대 몸통 (아래가 넓은 사다리꼴)
	var tower := PackedVector2Array([Vector2(172.0, 556.0), Vector2(230.0, 556.0), Vector2(218.0, 282.0), Vector2(184.0, 282.0)])
	draw_colored_polygon(tower, Color("1a2548"))
	draw_colored_polygon(PackedVector2Array([Vector2(164.0, 462.0), Vector2(238.0, 462.0), Vector2(235.0, 428.0), Vector2(167.0, 428.0)]), Color("2f3f70"))
	draw_line(Vector2(172.0, 556.0), Vector2(230.0, 556.0), Color("0c1228"), 4.0)
	# 전망대 + 등불
	draw_rect(Rect2(178.0, 260.0, 46.0, 24.0), Color("0f1730"))
	var lamp := Vector2(201.0, 248.0)
	var beam_a := 0.10
	if not SettingsData.reduced_motion:
		beam_a = 0.14 + 0.05 * sin(_t * 1.3)
	var beam_len := 460.0
	var beam_ang := -0.06 if SettingsData.reduced_motion else -0.16 + 0.16 * sin(_t * 0.55)
	var beam_dir := Vector2(cos(beam_ang), sin(beam_ang))
	var beam_p := Vector2(-beam_dir.y, beam_dir.x) * 46.0
	draw_colored_polygon(PackedVector2Array([lamp, lamp + beam_dir * beam_len + beam_p, lamp + beam_dir * beam_len - beam_p]), Color(1.0, 0.86, 0.5, beam_a))
	draw_colored_polygon(PackedVector2Array([lamp, lamp - beam_dir * 260.0 + beam_p * 0.6, lamp - beam_dir * 260.0 - beam_p * 0.6]), Color(1.0, 0.86, 0.5, beam_a * 0.45))
	draw_circle(lamp, 44.0, Color(1.0, 0.85, 0.5, 0.12))
	draw_circle(lamp, 22.0, Color("ffe6a3"))
	draw_circle(lamp, 12.0, Color("fff8df"))
	draw_colored_polygon(PackedVector2Array([Vector2(178.0, 224.0), Vector2(224.0, 224.0), Vector2(201.0, 204.0)]), Color("2f3f70"))
	# 마을 불빛 (수평선 근처)
	for i in 12:
		var lx := 330.0 + i * 27.0
		var ly := 520.0 + sin(i * 1.7) * 6.0
		var la := 0.65
		if not SettingsData.reduced_motion:
			la = 0.45 + 0.3 * sin(_t * 1.8 + i)
		draw_circle(Vector2(lx, ly), 3.2, Color(1.0, 0.82, 0.45, la))
	# 수면 반사
	for i in 5:
		var ry := 528.0 + i * 14.0
		draw_line(Vector2(178.0 + i * 4.0, ry), Vector2(226.0 - i * 2.0, ry), Color(1.0, 0.85, 0.55, 0.14 - i * 0.02), 3.0)

func _unhandled_input(event: InputEvent) -> void:
	if _overlay_open:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
