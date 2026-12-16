extends Node2D

const LUMI_SCRIPT := preload("res://scripts/lumi.gd")
const SETTINGS_SCENE := preload("res://scenes/settings.tscn")
const DIALOGUE_BLIP := "res://sounds/dialogue_blip.ogg"

@export_subgroup("Properties")
@export var width: int = 8
@export var height: int = 8
@export var offset: int = 68
@export var start_lantern_id: String = "lantern-1"

@export_subgroup("Scenes")
@export var tile_scene: PackedScene 
@export var sparkles_scene: PackedScene

@export_subgroup("Tiles")
@export var textures: Array[Texture2D] 

@export_subgroup("Cursors")
@export var open_hand_cursor: Texture2D
@export var closed_hand_cursor: Texture2D

@onready var camera: Camera2D = $Camera2D
@onready var container = $Board
@onready var ui_layer: CanvasLayer = $UI
@onready var moves_label: Label = $UI/MovesLabel
@onready var energy_label: Label = $UI/EnergyLabel
@onready var score_label: Label = $UI/ScoreLabel
@onready var result_label: Label = $UI/ResultLabel
@onready var result_backdrop: ColorRect = $UI/ResultBackdrop
@onready var feedback_label: Label = $UI/FeedbackLabel
@onready var restart_button: Button = $UI/RestartButton
@onready var map_button: Button = $UI/MapButton
@onready var hint_button: Button = $UI/HintButton
@onready var retry_button: Button = $UI/RetryButton
@onready var result_map_button: Button = $UI/ResultMapButton
var next_button: Button
var pause_button: Button
var _result_card: Panel
var _lumi: Control
var _lumi_speech_panel: PanelContainer
var _lumi_speech: Label
var _overlay_layer: CanvasLayer
var _pause_overlay: Control
var _pause_resume_button: Button
var _pause_settings_button: Button
var _settings_panel: Control
var _credits_panel: Control
var _speech_type_accum := 0.0
var _speech_hold_left := 0.0
var _speech_active := false
var _lumi_hint_time := 0.0
var _last_result_win := false

# Phase 2.5 그레이박스 목표 (등불 1 기준). Phase 3에서 stages.json 로더로 교체
const START_MOVES := 16
const GOAL_ENERGY := 8
const START_SEED := 101
const HINT_IDLE_SECONDS := 10.0
const HINT_FLASH_SECONDS := 0.8
const MAX_CASCADE_WAVES := 3

# State

var grid = []
var first_touch = Vector2i(-1, -1)
var is_swapping = false
var combo_count: int = 0
var moves_left: int = START_MOVES
var goal_energy: int = GOAL_ENERGY
var score: int = 0
var energy: int = 0
var is_game_over: bool = false
var shuffle_count: int = 0
var current_stage: Dictionary = {}
var current_tiles: Array = []
var current_seed: int = START_SEED
var fail_hint: String = ""
var hints_used: int = 0
var invalid_streak: int = 0
var idle_time: float = 0.0
var same_only_lines: int = 0
var is_paused: bool = false
var kb_cursor := Vector2i(-1, -1)
var keyboard_mode: bool = false
var _press_local_pos := Vector2.ZERO
var _press_on_tile := false

# Phase 2.2 임시 더미 분수 4종 (x = 분자, y = 분모). Phase 2.3/3.3에서 스테이지 타일 풀로 교체
const FRACTION_POOL := [
	Vector2i(1, 2),
	Vector2i(2, 4),
	Vector2i(1, 4),
	Vector2i(3, 4),
]

# Functions

func _ready():
	
	set_cursor(open_hand_cursor)
	randomize()
	restart_button.pressed.connect(_restart_game)
	map_button.pressed.connect(_go_to_map)
	hint_button.pressed.connect(_on_hint_button_pressed)
	retry_button.pressed.connect(_restart_game)
	result_map_button.pressed.connect(_go_to_map)
	get_viewport().size_changed.connect(center_grid_on_screen)
	_build_aux_ui()
	var lantern_id := SaveGame.selected_lantern_id
	if lantern_id.is_empty():
		lantern_id = start_lantern_id
	_apply_stage(StageData.load_lantern(lantern_id))
	SettingsData.apply_text_scale(self)
	Feel.wire_buttons(self)

func _build_aux_ui() -> void:
	var hud_bar := Panel.new()
	hud_bar.name = "HudBar"
	hud_bar.position = Vector2.ZERO
	hud_bar.size = Vector2(1280, 62)
	hud_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hud_style := StyleBoxFlat.new()
	hud_style.bg_color = Color(0.055, 0.075, 0.16, 0.62)
	hud_style.border_color = Color(0.5, 0.55, 0.78, 0.25)
	hud_style.border_width_bottom = 2
	hud_bar.add_theme_stylebox_override("panel", hud_style)
	ui_layer.add_child(hud_bar)
	ui_layer.move_child(hud_bar, 0)

	for hud_label in [moves_label, energy_label, score_label]:
		(hud_label as Label).add_theme_color_override("font_color", UiKit.CREAM)
		(hud_label as Label).add_theme_color_override("font_outline_color", Color(0.06, 0.07, 0.16, 0.9))
		(hud_label as Label).add_theme_constant_override("outline_size", 5)
	feedback_label.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.88))
	feedback_label.add_theme_constant_override("outline_size", 5)

	UiKit.style_button(restart_button, false, 17)
	UiKit.apply_icon(restart_button, "compass", 20)
	UiKit.style_button(map_button, false, 18)
	UiKit.apply_icon(map_button, "map", 22)
	UiKit.style_button(hint_button, false, 18)
	UiKit.apply_icon(hint_button, "lightbulb", 22)
	UiKit.style_button(retry_button, true, 22)
	UiKit.add_pulse(retry_button)
	retry_button.offset_left = 310.0
	retry_button.offset_top = 484.0
	retry_button.offset_right = 500.0
	retry_button.offset_bottom = 536.0
	UiKit.style_button(result_map_button, false, 22)
	UiKit.apply_icon(result_map_button, "map", 24)
	result_map_button.offset_left = 770.0
	result_map_button.offset_top = 484.0
	result_map_button.offset_right = 970.0
	result_map_button.offset_bottom = 536.0

	next_button = UiKit.make_button("다음 등불", false, 22, Vector2(220, 52))
	next_button.name = "NextButton"
	next_button.position = Vector2(530, 484)
	next_button.size = Vector2(220, 52)
	next_button.add_theme_stylebox_override("normal", UiKit.button_style(Color("1f7a5c"), 12, UiKit.MINT, 2))
	next_button.add_theme_stylebox_override("hover", UiKit.button_style(Color("28946f"), 12, UiKit.MINT, 2))
	next_button.add_theme_stylebox_override("pressed", UiKit.button_style(Color("155c45"), 12, UiKit.MINT, 2))
	next_button.add_theme_stylebox_override("focus", UiKit.button_style(Color("1f7a5c"), 12, Color.WHITE, 2))
	next_button.pressed.connect(_next_lantern)
	next_button.visible = false
	ui_layer.add_child(next_button)
	UiKit.add_pulse(next_button)

	pause_button = UiKit.make_button("일시정지", false, 16, Vector2(152, 48))
	pause_button.name = "PauseButton"
	pause_button.position = Vector2(400, 654)
	pause_button.size = Vector2(152, 48)
	pause_button.pressed.connect(_pause_game)
	ui_layer.add_child(pause_button)

	_result_card = Panel.new()
	_result_card.name = "ResultCard"
	_result_card.position = Vector2(220, 138)
	_result_card.size = Vector2(840, 436)
	_result_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_card.add_theme_stylebox_override("panel", UiKit.panel_style(Color("fff4d6"), UiKit.GOLD, 4, 28))
	_result_card.visible = false
	ui_layer.add_child(_result_card)
	ui_layer.move_child(_result_card, result_label.get_index())
	result_label.offset_left = 260.0
	result_label.offset_right = 1020.0
	result_label.offset_top = 164.0
	result_label.offset_bottom = 472.0
	result_label.add_theme_font_size_override("font_size", 30)
	result_label.add_theme_constant_override("outline_size", 0)

	_lumi = LUMI_SCRIPT.new()
	_lumi.name = "Lumi"
	_lumi.position = Vector2(1084, 322)
	_lumi.size = Vector2(180, 240)
	ui_layer.add_child(_lumi)

	_lumi_speech_panel = PanelContainer.new()
	_lumi_speech_panel.name = "LumiSpeechPanel"
	_lumi_speech_panel.position = Vector2(922, 578)
	_lumi_speech_panel.size = Vector2(340, 108)
	_lumi_speech_panel.custom_minimum_size = Vector2(340, 108)
	_lumi_speech_panel.add_theme_stylebox_override("panel", UiKit.panel_style(UiKit.CREAM, UiKit.GOLD, 3, 16, 10))
	_lumi_speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lumi_speech_panel.visible = false
	_lumi_speech = Label.new()
	_lumi_speech.name = "LumiSpeech"
	_lumi_speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lumi_speech.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lumi_speech.add_theme_font_size_override("font_size", 16)
	_lumi_speech.add_theme_color_override("font_color", UiKit.INK)
	_lumi_speech.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lumi_speech_panel.add_child(_lumi_speech)
	ui_layer.add_child(_lumi_speech_panel)

	_build_pause_overlay()

func _build_pause_overlay() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.name = "OverlayLayer"
	_overlay_layer.layer = 30
	add_child(_overlay_layer)

	_pause_overlay = Control.new()
	_pause_overlay.name = "PauseOverlay"
	_pause_overlay.visible = false
	_pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_layer.add_child(_pause_overlay)
	_pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.04, 0.055, 0.13, 0.84)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_overlay.add_child(backdrop)

	var panel := Panel.new()
	panel.name = "PausePanel"
	panel.position = Vector2(400, 145)
	panel.size = Vector2(480, 430)
	panel.add_theme_stylebox_override("panel", UiKit.panel_style(UiKit.PANEL_BG, UiKit.GOLD, 3, 24))
	_pause_overlay.add_child(panel)

	var title := UiKit.make_label("일시정지", 34, UiKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, 18)
	title.size = Vector2(480, 44)
	panel.add_child(title)

	var subtitle := UiKit.make_label("잠시 쉬어 가요. 등불은 그대로 기다리고 있어요.", 16, UiKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	subtitle.position = Vector2(0, 62)
	subtitle.size = Vector2(480, 24)
	panel.add_child(subtitle)

	_pause_resume_button = UiKit.make_button("계속하기", true, 22, Vector2(300, 54))
	_pause_resume_button.name = "PauseResumeButton"
	_pause_resume_button.position = Vector2(90, 96)
	_pause_resume_button.size = Vector2(300, 54)
	_pause_resume_button.pressed.connect(_resume_game)
	panel.add_child(_pause_resume_button)
	UiKit.add_pulse(_pause_resume_button)

	var restart_pause := UiKit.make_button("다시 하기", false, 20, Vector2(300, 50))
	restart_pause.name = "PauseRestartButton"
	restart_pause.position = Vector2(90, 164)
	restart_pause.size = Vector2(300, 50)
	restart_pause.pressed.connect(_pause_restart)
	panel.add_child(restart_pause)

	_pause_settings_button = UiKit.make_button("설정", false, 20, Vector2(300, 50))
	_pause_settings_button.name = "PauseSettingsButton"
	_pause_settings_button.position = Vector2(90, 226)
	_pause_settings_button.size = Vector2(300, 50)
	UiKit.apply_icon(_pause_settings_button, "cog", 22)
	_pause_settings_button.pressed.connect(_open_settings_from_pause)
	panel.add_child(_pause_settings_button)

	var map_pause := UiKit.make_button("등불 지도", false, 20, Vector2(300, 50))
	map_pause.name = "PauseMapButton"
	map_pause.position = Vector2(90, 288)
	map_pause.size = Vector2(300, 50)
	UiKit.apply_icon(map_pause, "map", 22)
	map_pause.pressed.connect(_pause_to_map)
	panel.add_child(map_pause)

	var title_pause := UiKit.make_button("타이틀", false, 20, Vector2(300, 50))
	title_pause.name = "PauseTitleButton"
	title_pause.position = Vector2(90, 350)
	title_pause.size = Vector2(300, 50)
	UiKit.apply_icon(title_pause, "house", 22)
	title_pause.pressed.connect(_pause_to_title)
	panel.add_child(title_pause)

	_settings_panel = SETTINGS_SCENE.instantiate()
	_settings_panel.name = "SettingsPanel"
	_settings_panel.closed.connect(_on_settings_closed)
	_overlay_layer.add_child(_settings_panel)

func _lumi_say(text: String, hold_seconds: float = 4.5) -> void:
	if _lumi_speech_panel == null or _lumi_speech == null or text.strip_edges().is_empty():
		return
	_lumi_speech.text = text
	_lumi_speech_panel.visible = true
	_speech_active = true
	_speech_type_accum = 0.0
	_speech_hold_left = hold_seconds + float(text.length()) / 30.0
	if SettingsData.reduced_motion:
		_lumi_speech.visible_characters = -1
	else:
		_lumi_speech.visible_characters = 0
	SettingsData.apply_text_scale(_lumi_speech_panel)

func _hide_lumi_speech() -> void:
	_speech_active = false
	if _lumi_speech_panel != null:
		_lumi_speech_panel.visible = false

func _update_lumi_speech(delta: float) -> void:
	if not _speech_active or _lumi_speech == null:
		return
	if SettingsData.reduced_motion:
		_lumi_speech.visible_characters = -1
	elif _lumi_speech.visible_characters != -1:
		var total := _lumi_speech.text.length()
		_speech_type_accum += delta
		var target := mini(total, int(_speech_type_accum * 30.0) + 1)
		var prev := _lumi_speech.visible_characters
		if target != prev:
			_lumi_speech.visible_characters = target
			if prev >= 0 and target < total and target - prev >= 2 and target % 3 == 0:
				Audio.play(DIALOGUE_BLIP, false, 1.15, 0.3)
		if target >= total:
			_lumi_speech.visible_characters = -1
	_speech_hold_left -= delta
	if _speech_hold_left <= 0.0:
		_hide_lumi_speech()

func _stage_number(stage: Dictionary) -> int:
	var id := str(stage.get("id", "lantern-1"))
	var num := 1
	if id.begins_with("lantern-"):
		num = int(id.trim_prefix("lantern-"))
	return clampi(num, 1, 6)

func _on_settings_closed() -> void:
	if _pause_overlay != null and _pause_overlay.visible and _pause_settings_button != null:
		_pause_settings_button.grab_focus()

# Phase 3.3: 등불 데이터로 보드 크기·이동·목표·타일 풀·실패 힌트를 적용
func load_stage(lantern_id: String) -> void:
	_apply_stage(StageData.load_lantern(lantern_id))

func _apply_stage(stage: Dictionary) -> void:
	current_stage = stage
	start_lantern_id = str(stage.get("id", "lantern-1"))
	width = int(stage.get("cols", width))
	height = int(stage.get("rows", height))
	moves_left = int(stage.get("moves", START_MOVES))
	goal_energy = int(stage.get("goal_energy", GOAL_ENERGY))
	current_seed = int(stage.get("seed", START_SEED))
	current_tiles = stage.get("tiles", [])
	fail_hint = str(stage.get("fail_hint", ""))
	score = 0
	energy = 0
	is_game_over = false
	shuffle_count = 0
	first_touch = Vector2i(-1, -1)
	kb_cursor = Vector2i(-1, -1)
	keyboard_mode = false
	is_paused = false
	combo_count = 0
	hints_used = 0
	invalid_streak = 0
	idle_time = 0.0
	same_only_lines = 0
	_last_result_win = false
	_lumi_hint_time = 0.0
	result_label.visible = false
	result_backdrop.visible = false
	if _result_card != null:
		_result_card.visible = false
	retry_button.visible = false
	result_map_button.visible = false
	if next_button != null:
		next_button.visible = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _settings_panel != null and _settings_panel.visible:
		_settings_panel.visible = false
	if _lumi != null:
		_lumi.set_state("idle")
		_lumi.set_process(true)
	_hide_lumi_speech()
	feedback_label.text = ""
	_update_hud()
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
	center_grid_on_screen()
	setup_grid_array()
	is_swapping = true
	process_board_state(false)
	var num := _stage_number(stage)
	var teach := str(stage.get("teach", ""))
	var intro := ""
	if num == 1:
		intro = "분모가 달라도 크기가 같으면 이어져!"
		if not teach.is_empty():
			intro += " " + teach
	else:
		var stitle := str(stage.get("title", "등불 %d" % num))
		intro = "등불 %d — %s" % [num, stitle]
		if not teach.is_empty():
			intro += "\n" + teach
	_lumi_say(intro, 4.5)

# Centers the board on-screen, the above conection ensures the board is centered after resizing the window

func center_grid_on_screen():
	var view_size := get_viewport_rect().size
	container.position = Vector2(view_size.x / 2.0, 360.0) - Vector2(width - 1, height - 1) * offset / 2.0

# Initialize grid

func setup_grid_array():
	
	grid = []
	for x in width:
		grid.append([])
		grid[x].resize(height)
		grid[x].fill(null)
	
	# 초기 3연속 없음 + 유효 이동 존재 보장 (MatchRules.generate_board)
	var initial_board = _generate_fraction_board(current_seed)
	
	for x in width:
		for y in height:
			if initial_board.is_empty():
				spawn_at(x, y)
			else:
				spawn_at(x, y, int(initial_board[x][y].num), int(initial_board[x][y].den))

# Spawn a new tile at a certain grid position

func spawn_at(x, y, p_num: int = -1, p_den: int = -1):
	
	var created_piece = tile_scene.instantiate() 
	if p_num > 0 and p_den > 0:
		created_piece.setup_fraction(p_num, p_den)
	else:
		var fraction: Vector2i = _pick_stage_tile()
		created_piece.setup_fraction(fraction.x, fraction.y)
	
	container.add_child(created_piece) 
	
	created_piece.tile_pressed.connect(_on_tile_pressed) 
	created_piece.grid_position = Vector2i(x, y) 
	created_piece.position = grid_to_pixel(x, y) 
	
	grid[x][y] = created_piece

# Interaction

func _is_adjacent(a: Vector2i, b: Vector2i) -> bool:
	return abs(a.x - b.x) + abs(a.y - b.y) == 1

func _on_tile_pressed(grid_position: Vector2i):
	idle_time = 0.0
	if is_swapping or is_game_over or is_paused:
		return
	if keyboard_mode:
		_clear_kb_ring()
		keyboard_mode = false
	if first_touch == Vector2i(-1, -1):
		first_touch = grid_position
		_set_tile_selected(first_touch, true)
		set_cursor(closed_hand_cursor)
	elif grid_position == first_touch:
		_set_tile_selected(first_touch, false)
		first_touch = Vector2i(-1, -1)
		set_cursor(open_hand_cursor)
	elif _is_adjacent(first_touch, grid_position):
		var a: Vector2i = first_touch
		first_touch = Vector2i(-1, -1)
		_set_tile_selected(a, false)
		set_cursor(open_hand_cursor)
		handle_swap_logic(a, grid_position)
	else:
		_set_tile_selected(first_touch, false)
		first_touch = grid_position
		_set_tile_selected(first_touch, true)
		set_cursor(closed_hand_cursor)

func _set_tile_selected(pos: Vector2i, selected: bool) -> void:
	if not is_within_grid(pos):
		return
	var tile = grid[pos.x][pos.y]
	if tile != null and is_instance_valid(tile):
		tile.set_selected(selected)

func _clear_kb_ring() -> void:
	if is_within_grid(kb_cursor):
		var tile = grid[kb_cursor.x][kb_cursor.y]
		if tile != null and is_instance_valid(tile):
			tile.set_kb_cursor(false)
	kb_cursor = Vector2i(-1, -1)

func _move_kb_ring(new_pos: Vector2i) -> void:
	if is_within_grid(kb_cursor):
		var old_tile = grid[kb_cursor.x][kb_cursor.y]
		if old_tile != null and is_instance_valid(old_tile):
			old_tile.set_kb_cursor(false)
	kb_cursor = new_pos
	if is_within_grid(kb_cursor):
		var new_tile = grid[kb_cursor.x][kb_cursor.y]
		if new_tile != null and is_instance_valid(new_tile):
			new_tile.set_kb_cursor(true)

func _handle_keyboard_input(event: InputEvent) -> bool:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return false
	if is_swapping or is_game_over or is_paused:
		return false
	var key: int = event.keycode
	var dir := Vector2i.ZERO
	match key:
		KEY_LEFT:
			dir = Vector2i(-1, 0)
		KEY_RIGHT:
			dir = Vector2i(1, 0)
		KEY_UP:
			dir = Vector2i(0, -1)
		KEY_DOWN:
			dir = Vector2i(0, 1)
	if dir != Vector2i.ZERO:
		if not keyboard_mode:
			keyboard_mode = true
			kb_cursor = first_touch if first_touch != Vector2i(-1, -1) else Vector2i(width / 2, height / 2)
		else:
			kb_cursor.x = clampi(kb_cursor.x, 0, width - 1)
			kb_cursor.y = clampi(kb_cursor.y, 0, height - 1)
		var target := kb_cursor + dir
		target.x = clampi(target.x, 0, width - 1)
		target.y = clampi(target.y, 0, height - 1)
		_move_kb_ring(target)
		Feel.sfx(&"button_hover", -10.0)
		return true
	if key == KEY_ENTER or key == KEY_KP_ENTER:
		if not keyboard_mode:
			return false
		_kb_activate()
		return true
	return false

func _kb_activate() -> void:
	var pos := kb_cursor
	if not is_within_grid(pos):
		return
	if first_touch == Vector2i(-1, -1):
		first_touch = pos
		_set_tile_selected(pos, true)
		set_cursor(closed_hand_cursor)
		feedback_label.text = "방향키로 이웃 칸을 고르고 Enter를 누르세요."
		feedback_label.add_theme_color_override("font_color", Color("1f6f9c"))
	elif pos == first_touch:
		_set_tile_selected(pos, false)
		first_touch = Vector2i(-1, -1)
		set_cursor(open_hand_cursor)
		feedback_label.text = ""
	elif _is_adjacent(first_touch, pos):
		var a: Vector2i = first_touch
		first_touch = Vector2i(-1, -1)
		_set_tile_selected(a, false)
		set_cursor(open_hand_cursor)
		handle_swap_logic(a, pos)
	else:
		_set_tile_selected(first_touch, false)
		first_touch = pos
		_set_tile_selected(pos, true)
		feedback_label.text = "이웃한 칸을 고르고 Enter를 누르세요."
		feedback_label.add_theme_color_override("font_color", Color("1f6f9c"))

func _process(delta: float) -> void:
	if is_paused:
		return
	_update_lumi_speech(delta)
	_update_lumi_state(delta)
	if is_swapping or is_game_over:
		idle_time = 0.0
		return
	idle_time += delta
	if idle_time >= HINT_IDLE_SECONDS:
		idle_time = 0.0
		_show_hint(false)

func _update_lumi_state(delta: float) -> void:
	if _lumi == null:
		return
	if is_game_over:
		_lumi.set_state("cheer" if _last_result_win else "worry")
		return
	if _lumi_hint_time > 0.0:
		_lumi_hint_time = maxf(0.0, _lumi_hint_time - delta)
		_lumi.set_state("think")
	elif is_swapping or keyboard_mode or first_touch != Vector2i(-1, -1):
		_lumi.set_state("think")
	elif moves_left <= 3:
		_lumi.set_state("worry")
	else:
		_lumi.set_state("idle")

func _input(event):
	if _settings_panel != null and _settings_panel.visible:
		return
	# 단순 마우스 커서 이동(hover)은 힌트 대기 시간을 초기화하지 않는다.
	# 클릭·드래그(버튼 누름)·키·터치만 활동으로 센다.
	if not (event is InputEventMouseMotion and event.button_mask == 0) and not is_paused:
		idle_time = 0.0
	if is_paused:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			_resume_game()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if not is_game_over:
				if first_touch != Vector2i(-1, -1):
					_set_tile_selected(first_touch, false)
					first_touch = Vector2i(-1, -1)
				_pause_game()
				get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_R:
			_restart_game()
			return
		if event.keycode == KEY_H:
			_on_hint_button_pressed()
			return
		if _handle_keyboard_input(event):
			get_viewport().set_input_as_handled()
			return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press_local_pos = container.get_local_mouse_position()
			_press_on_tile = _point_on_tile(_press_local_pos)
			if not _press_on_tile and first_touch != Vector2i(-1, -1) and not is_paused and not is_game_over and not is_swapping:
				_set_tile_selected(first_touch, false)
				first_touch = Vector2i(-1, -1)
				set_cursor(open_hand_cursor)
		else:
			if is_game_over or is_paused or is_swapping:
				return
			if first_touch != Vector2i(-1, -1) and _press_on_tile:
				var local_mouse_pos: Vector2 = container.get_local_mouse_position()
				var start_tile_pos: Vector2 = grid_to_pixel(first_touch.x, first_touch.y)
				var drag_distance: float = local_mouse_pos.distance_to(_press_local_pos)
				if _press_local_pos.distance_to(start_tile_pos) <= 58.0 and drag_distance > 32.0:
					calculate_swipe(local_mouse_pos)

func _point_on_tile(local_pos: Vector2) -> bool:
	var col := int(round(local_pos.x / float(offset)))
	var row := int(round(local_pos.y / float(offset)))
	if col < 0 or col >= width or row < 0 or row >= height:
		return false
	return local_pos.distance_to(grid_to_pixel(col, row)) <= 46.0

func calculate_swipe(final_pos: Vector2):
	if is_game_over or is_paused or first_touch == Vector2i(-1, -1):
		return
	var difference = final_pos - grid_to_pixel(first_touch.x, first_touch.y)
	if difference.length() > 32:
		var other_touch = first_touch
		if abs(difference.x) > abs(difference.y): # Horizontal dragging
			other_touch.x += 1 if difference.x > 0 else -1
		else: # Vertical dragging
			other_touch.y += 1 if difference.y > 0 else -1
		if is_within_grid(other_touch):
			var a: Vector2i = first_touch
			_set_tile_selected(a, false)
			set_cursor(open_hand_cursor)
			first_touch = Vector2i(-1, -1)
			handle_swap_logic(a, other_touch)
			Audio.play("res://sounds/tile-swap.ogg", false, randf_range(0.8, 1.2), 0.3)
			return
	_set_tile_selected(first_touch, false)
	set_cursor(open_hand_cursor)
	first_touch = Vector2i(-1, -1)

# Game loop

func handle_swap_logic(pos_a: Vector2i, pos_b: Vector2i):
	
	if is_swapping or is_game_over or is_paused:
		return
	is_swapping = true
	idle_time = 0.0
	feedback_label.text = ""
	swap_pieces(pos_a, pos_b)
	
	await get_tree().create_timer(0.3).timeout
	
	if not MatchRules.find_match_groups(grid).is_empty():
		invalid_streak = 0
		moves_left -= 1
		_update_hud()
		await process_board_state(true)
	else:
		swap_pieces(pos_a, pos_b)
		Audio.play("res://sounds/tile-swap.ogg", false, 2, 0.3)
		_shake_tiles(pos_a, pos_b)
		var mid_pos: Vector2 = container.position + (grid_to_pixel(pos_a.x, pos_a.y) + grid_to_pixel(pos_b.x, pos_b.y)) * 0.5
		Feel.invalid_pop(mid_pos + Vector2(0.0, -24.0))
		Feel.sfx(&"error", -4.0)
		feedback_label.text = "같은 값이 아니야 — 분모가 달라도 크기가 같은 분수를 이어 보세요."
		feedback_label.add_theme_color_override("font_color", Color("9f3a3a"))
		_lumi_say("같은 값이 아니야! 두 분수의 크기를 비교해 봐.", 2.4)
		await get_tree().create_timer(0.3).timeout
		is_swapping = false
		invalid_streak += 1
		if invalid_streak >= 2:
			invalid_streak = 0
			_show_hint(true)

# 무효 스왑: 두 타일을 좌우로 흔들어 '안 돼!' 피드백
func _shake_tiles(pos_a: Vector2i, pos_b: Vector2i) -> void:
	for pos in [pos_a, pos_b]:
		var tile = grid[pos.x][pos.y]
		if tile == null:
			continue
		var tween = tile.create_tween()
		tween.tween_property(tile, "rotation", 0.12, 0.05)
		tween.tween_property(tile, "rotation", -0.12, 0.09)
		tween.tween_property(tile, "rotation", 0.07, 0.07)
		tween.tween_property(tile, "rotation", 0.0, 0.06)

func swap_pieces(a: Vector2i, b: Vector2i):
	
	var piece_a = grid[a.x][a.y]
	var piece_b = grid[b.x][b.y]
	
	if piece_a and piece_b:
		grid[a.x][a.y] = piece_b
		grid[b.x][b.y] = piece_a
		
		piece_a.grid_position = b
		piece_b.grid_position = a
		
		piece_a.move_to(grid_to_pixel(b.x, b.y), false)
		piece_b.move_to(grid_to_pixel(a.x, a.y), false)

func process_board_state(award_progress: bool = true):
	
	combo_count = 0 
	var groups = MatchRules.find_match_groups(grid)
	
	while groups.size() > 0:
		combo_count += 1
		Audio.play("res://sounds/tile-match.ogg", true, 1.0 + (combo_count * 0.1))
		var first_wave := combo_count == 1
		var wave_center := Vector2.ZERO
		var wave_center_count := 0
		var any_big_group := false
		var any_mixed_wave := false
		var max_group_size := 0
		if award_progress:
			var result = MatchRules.score_groups(groups, grid, combo_count, first_wave)
			score += int(result.score)
			energy += int(result.energy)
			same_only_lines += int(result.same_only_groups)
			_update_hud()
			if not first_wave:
				feedback_label.text = "연쇄 ×%d · 점수만" % combo_count
				feedback_label.add_theme_color_override("font_color", Color("64748b"))
			elif result.mixed_groups == 0 and result.same_only_groups > 0:
				feedback_label.text = "에너지 0 · 점수만"
				feedback_label.add_theme_color_override("font_color", Color("64748b"))
				print("에너지 0 · 점수만 | 같은 분모 라인 %d개, 점수 +%d" % [result.same_only_groups, result.score])
			else:
				if result.bonus > 0:
					feedback_label.text = "등치 에너지 +%d · 삼색 등치 보너스 +2!" % result.energy
				else:
					feedback_label.text = "등치 에너지 +%d" % result.energy
				if result.same_only_groups > 0:
					feedback_label.text += " (같은 분모 라인은 에너지 0)"
				feedback_label.add_theme_color_override("font_color", Color("1f7a5c"))
			print("combo=%d groups=%d energy=+%d bonus=%d score=+%d mixed=%d same_only=%d | total energy=%d/%d score=%d moves=%d" % [combo_count, groups.size(), result.energy, result.bonus, result.score, result.mixed_groups, result.same_only_groups, energy, goal_energy, score, moves_left])
			for family in MatchRules.families_in_groups(groups, grid):
				if SaveGame.discover_family(str(family)):
					print("도감 발견: %s 가족" % str(family))
			var group_index := 0
			for group in groups:
				group_index += 1
				var dens := {}
				var centroid := Vector2.ZERO
				var cell_count := 0
				for pos in group:
					var gp: Vector2i = pos
					if gp.x < 0 or gp.x >= grid.size() or gp.y < 0 or gp.y >= (grid[gp.x] as Array).size():
						continue
					var tile = grid[gp.x][gp.y]
					if tile == null:
						continue
					dens[int(tile.den)] = true
					var tile_center: Vector2 = container.position + grid_to_pixel(gp.x, gp.y)
					centroid += tile_center
					wave_center += tile_center
					wave_center_count += 1
					cell_count += 1
				if cell_count <= 0:
					continue
				centroid /= float(cell_count)
				max_group_size = maxi(max_group_size, cell_count)
				var group_mixed: bool = dens.size() >= 2
				var tri_color: bool = dens.size() >= 3
				if group_mixed:
					any_mixed_wave = true
					if cell_count >= 4:
						any_big_group = true
					if first_wave:
						var gain := cell_count + (2 if tri_color else 0)
						Feel.energy_pop(centroid + Vector2(0.0, -16.0), "등치 +%d" % gain)
						if tri_color:
							Feel.bonus_pop(centroid + Vector2(0.0, -48.0), "삼색 등치 +2!")
				elif first_wave:
					Feel.info_pop(centroid + Vector2(0.0, -18.0), "에너지 0")
				if combo_count >= 2:
					Feel.chain_pop(centroid + Vector2(0.0, -52.0 - 8.0 * float(group_index - 1)), "연쇄 ×%d" % combo_count)
			if wave_center_count > 0:
				var average_center := wave_center / float(wave_center_count)
				if combo_count >= 2:
					Feel.chain_hit(camera, average_center, combo_count)
				elif any_big_group:
					Feel.big_hit(camera, average_center)
				else:
					Feel.small_hit(camera, average_center)
		
		for group in groups:
			for pos in group:
				var p: Vector2i = pos
				var piece = grid[p.x][p.y]
				if piece == null:
					continue
				if award_progress:
					Feel.tile_burst(piece, max_group_size >= 4)
					Feel.score_pop(piece.global_position + Vector2(0.0, -16.0), "+%d" % int(10 * combo_count))
					if max_group_size >= 4:
						Feel.flash(piece)
				grid[p.x][p.y] = null
				
				var tween = piece.create_tween()
				tween.tween_property(piece, "scale", Vector2.ZERO, 0.2)
				tween.finished.connect(piece.queue_free)
		
		await get_tree().create_timer(0.3).timeout
		await collapse_columns()
		await refill_board()
		
		groups = MatchRules.find_match_groups(grid)
		if award_progress and combo_count >= MAX_CASCADE_WAVES and not groups.is_empty():
			print("cascade cap: %d waves settled (extra waves score/energy 0)" % combo_count)
			var settled: bool = await _settle_cascade_board()
			if settled:
				groups = []
	
	if award_progress:
		_check_end_state()
		if not is_game_over and MatchRules.find_valid_moves(grid).is_empty():
			await _shuffle_board()
	is_swapping = false

func _update_hud() -> void:
	moves_label.text = "이동 %d" % moves_left
	energy_label.text = "등불 에너지 %d / %d" % [energy, goal_energy]
	score_label.text = "점수 %d" % score

func _check_end_state() -> void:
	if energy >= goal_energy:
		_show_result(true)
	elif moves_left <= 0:
		_show_result(false)

func _show_result(is_win: bool) -> void:
	is_game_over = true
	is_paused = false
	_last_result_win = is_win
	keyboard_mode = false
	if is_within_grid(kb_cursor):
		var kb_tile = grid[kb_cursor.x][kb_cursor.y]
		if kb_tile != null and is_instance_valid(kb_tile):
			kb_tile.set_kb_cursor(false)
	kb_cursor = Vector2i(-1, -1)
	if first_touch != Vector2i(-1, -1):
		_set_tile_selected(first_touch, false)
	first_touch = Vector2i(-1, -1)
	set_cursor(open_hand_cursor)
	feedback_label.text = ""
	if is_win:
		var stars := MatchRules.stars_for(energy, goal_energy, moves_left)
		var stage_id := str(current_stage.get("id", start_lantern_id))
		SaveGame.record_clear(stage_id, stars, score, moves_left)
		var star_text := "★".repeat(stars) + "☆".repeat(3 - stars)
		result_label.text = "승리! 등불을 밝혔어요\n%s\n등불 에너지 %d / %d · 점수 %d · 남은 이동 %d" % [star_text, energy, goal_energy, score, moves_left]
		Feel.lantern_ignite(camera, Vector2(640.0, 330.0))
		_lumi_say("별빛 등불이 켜졌어! 정말 멋져!", 5.5)
	else:
		var deficit := maxi(goal_energy - energy, 0)
		result_label.text = "아깝다! 등불 에너지 %d 부족\n등불 에너지 %d / %d · 점수 %d · 같은 분수만 이은 라인 %d회 (에너지 0)\n힌트: %s" % [deficit, energy, goal_energy, score, same_only_lines, fail_hint]
		SaveGame.save_progress()
		Feel.sfx(&"notification", -4.0)
		_lumi_say("아쉬워! 같은 분모만 이으면 에너지가 안 올라. 다음엔 분모가 다른 등치를 이어 보자!", 6.0)
	result_label.visible = true
	result_backdrop.visible = true
	if _result_card != null:
		_result_card.visible = true
	retry_button.visible = true
	result_map_button.visible = true
	var stage_num := _stage_number(current_stage)
	var next_num := stage_num + 1
	var can_next := is_win and next_num <= 6 and SaveGame.is_unlocked(next_num)
	if next_button != null:
		next_button.visible = can_next
		next_button.text = "다음 등불 %d" % next_num
	retry_button.grab_focus()

func _next_lantern() -> void:
	if Transition.is_busy():
		return
	var next_num := _stage_number(current_stage) + 1
	if next_num > 6 or not SaveGame.is_unlocked(next_num):
		return
	SaveGame.selected_lantern_id = "lantern-%d" % next_num
	Feel.sfx(&"menu_confirm")
	Transition.change_scene("res://scenes/main.tscn")

func _restart_game() -> void:
	if Transition.is_busy():
		return
	is_paused = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	Transition.change_scene("res://scenes/main.tscn")

func _go_to_map() -> void:
	if Transition.is_busy():
		return
	is_paused = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	Transition.change_scene("res://scenes/lantern_map.tscn")

func _pause_game() -> void:
	if is_paused or is_game_over or is_swapping:
		return
	is_paused = true
	idle_time = 0.0
	if _pause_overlay == null:
		is_paused = false
		return
	_pause_overlay.visible = true
	if _lumi != null:
		_lumi.set_process(false)
	_pause_resume_button.grab_focus()
	Feel.sfx(&"panel_open")

func _resume_game() -> void:
	if not is_paused:
		return
	is_paused = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _lumi != null:
		_lumi.set_process(true)
	Feel.sfx(&"panel_close")

func _open_settings_from_pause() -> void:
	if not is_paused or _settings_panel == null:
		return
	_settings_panel.open()

func _pause_restart() -> void:
	is_paused = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _lumi != null:
		_lumi.set_process(true)
	Transition.change_scene("res://scenes/main.tscn")

func _pause_to_map() -> void:
	is_paused = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _lumi != null:
		_lumi.set_process(true)
	Transition.change_scene("res://scenes/lantern_map.tscn")

func _pause_to_title() -> void:
	SaveGame.selected_lantern_id = ""
	is_paused = false
	if _pause_overlay != null:
		_pause_overlay.visible = false
	if _lumi != null:
		_lumi.set_process(true)
	Transition.change_scene("res://scenes/title.tscn")

func _on_hint_button_pressed() -> void:
	if is_swapping or is_game_over or is_paused:
		return
	idle_time = 0.0
	_show_hint(false)

func _pick_hint_move() -> Dictionary:
	var moves: Array = MatchRules.find_valid_moves(grid)
	if moves.is_empty():
		return {}
	var best: Array = moves[0]
	var best_energy := -1
	var best_family := ""
	for m in moves:
		var trial: Array = MatchRules._copy_board(grid)
		var a: Vector2i = m[0]
		var b: Vector2i = m[1]
		var tmp = trial[a.x][a.y]
		trial[a.x][a.y] = trial[b.x][b.y]
		trial[b.x][b.y] = tmp
		var groups: Array = MatchRules.find_match_groups(trial)
		var result: Dictionary = MatchRules.score_groups(groups, trial, 1)
		if int(result.mixed_groups) > 0 and int(result.energy) > best_energy:
			best = m
			best_energy = int(result.energy)
			best_family = _family_from_groups(groups, trial)
	if best_energy < 0:
		return {"a": moves[0][0], "b": moves[0][1], "family": "", "mixed": false}
	return {"a": best[0], "b": best[1], "family": best_family, "mixed": true}

func _family_from_groups(groups: Array, board: Array) -> String:
	for group in groups:
		var dens := {}
		var fam := ""
		for pos in group:
			var p: Vector2i = pos
			var tile = board[p.x][p.y]
			if tile == null:
				continue
			dens[int(tile.den)] = true
			if fam.is_empty():
				fam = Frac.family_key(int(tile.num), int(tile.den))
		if dens.size() >= 2 and not fam.is_empty():
			return fam
	return ""

func _show_hint(from_failure: bool) -> void:
	if is_swapping or is_game_over or is_paused:
		return
	var hint := _pick_hint_move()
	if hint.is_empty():
		return
	_lumi_hint_time = 1.6
	var a: Vector2i = hint.a
	var b: Vector2i = hint.b
	for pos in [a, b]:
		var tile = grid[pos.x][pos.y]
		if tile != null and is_instance_valid(tile):
			tile.show_hint(HINT_FLASH_SECONDS)
	hints_used += 1
	SaveGame.record_hint(str(current_stage.get("id", start_lantern_id)))
	var family := str(hint.get("family", ""))
	if from_failure and not family.is_empty():
		feedback_label.text = "힌트: %s 가족 — 반짝이는 두 보석을 이어 보세요!" % family
	else:
		feedback_label.text = "힌트: 반짝이는 두 보석을 바꿔 보세요!"
	feedback_label.add_theme_color_override("font_color", Color("1f6f9c"))
	print("hint #%d from_failure=%s pair=%s-%s family=%s" % [hints_used, str(from_failure), str(a), str(b), family])

# Phase 3.3: 현재 등불의 타일 풀과 가중치로 보충 타일을 뽑는다 (풀이 비면 임시 풀 사용)
func _pick_stage_tile() -> Vector2i:
	if current_tiles.is_empty():
		return FRACTION_POOL[randi_range(0, FRACTION_POOL.size() - 1)]
	var total := 0.0
	for t in current_tiles:
		total += float(t.get("weight", 1))
	var r := randf() * total
	var acc := 0.0
	for t in current_tiles:
		acc += float(t.get("weight", 1))
		if r <= acc:
			return Vector2i(int(t.num), int(t.den))
	var last = current_tiles[current_tiles.size() - 1]
	return Vector2i(int(last.num), int(last.den))

# Phase 3 게이트: 자동 연쇄는 최대 MAX_CASCADE_WAVES물결까지만. 남은 매치는 점수·에너지 없이 안정 보드로 정리한다.
func _settle_cascade_board() -> bool:
	var seed_base := current_seed + moves_left * 131 + combo_count * 7919 + shuffle_count * 104729
	var new_board: Array = []
	for k in 5:
		new_board = _generate_fraction_board(seed_base + k * 104729)
		if not new_board.is_empty():
			break
	if new_board.is_empty():
		push_warning("cascade cap: 안정 보드를 만들지 못해 연쇄를 계속합니다.")
		return false
	for x in width:
		for y in height:
			var tile = grid[x][y]
			if tile == null:
				continue
			tile.setup_fraction(int(new_board[x][y].num), int(new_board[x][y].den))
			tile.scale = Vector2(0.35, 0.35)
			var tween = tile.create_tween()
			tween.tween_property(tile, "scale", Vector2(0.5, 0.5), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.2).timeout
	return true

# Phase 2.6: 막힌 보드(유효 이동 0)일 때 이동 수 차감 없이 자동 셔플
func _generate_fraction_board(seed_base: int) -> Array:
	var tiles: Array = current_tiles
	if tiles.is_empty():
		tiles = []
		for f in FRACTION_POOL:
			tiles.append({"num": f.x, "den": f.y, "weight": 1})
	for attempt in 10:
		var board = MatchRules.generate_board(width, height, tiles, seed_base + attempt * 101)
		if not board.is_empty():
			return board
	return []

func _shuffle_board() -> void:
	shuffle_count += 1
	var new_board = _generate_fraction_board(current_seed + shuffle_count * 7919)
	if new_board.is_empty():
		push_warning("자동 셔플 실패: 유효한 보드를 만들지 못했습니다.")
		return
	print("board blocked: auto shuffle #%d (moves unchanged=%d)" % [shuffle_count, moves_left])
	for x in width:
		for y in height:
			var tile = grid[x][y]
			if tile == null:
				continue
			tile.setup_fraction(int(new_board[x][y].num), int(new_board[x][y].den))
			tile.scale = Vector2(0.35, 0.35)
			var tween = tile.create_tween()
			tween.tween_property(tile, "scale", Vector2(0.5, 0.5), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Audio.play("res://sounds/tile-swap.ogg", false, 0.7, 0.4)
	await get_tree().create_timer(0.4).timeout

func collapse_columns():
	
	for x in width:
		for y in range(height - 1, -1, -1):
			if grid[x][y] == null:
				for k in range(y - 1, -1, -1):
					if grid[x][k] != null:
						grid[x][y] = grid[x][k]
						grid[x][k] = null
						grid[x][y].grid_position = Vector2i(x, y)
						grid[x][y].move_to(grid_to_pixel(x, y))
						break
	await get_tree().create_timer(0.3).timeout

func refill_board():
	
	for x in width:
		for y in height:
			if grid[x][y] == null:
				spawn_at(x, y)
				grid[x][y].position.y -= offset * 2 
				grid[x][y].move_to(grid_to_pixel(x, y))
	await get_tree().create_timer(0.3).timeout

# Utilities for coordinates

func grid_to_pixel(column: int, row: int) -> Vector2:
	
	return Vector2(offset * column, offset * row)

func is_within_grid(pos: Vector2i) -> bool:
	
	return pos.x >= 0 and pos.x < width and pos.y >= 0 and pos.y < height

# Utilities

func set_cursor(cursor_texture: Texture2D):
	Input.set_custom_mouse_cursor(cursor_texture, Input.CURSOR_ARROW, Vector2(16, 16))
