extends Node2D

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

@onready var container = $Board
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
	var lantern_id := SaveGame.selected_lantern_id
	if lantern_id.is_empty():
		lantern_id = start_lantern_id
	_apply_stage(StageData.load_lantern(lantern_id))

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
	combo_count = 0
	hints_used = 0
	invalid_streak = 0
	idle_time = 0.0
	same_only_lines = 0
	result_label.visible = false
	result_backdrop.visible = false
	retry_button.visible = false
	result_map_button.visible = false
	feedback_label.text = ""
	_update_hud()
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
	center_grid_on_screen()
	setup_grid_array()
	is_swapping = true
	process_board_state(false)

# Centers the board on-screen, the above conection ensures the board is centered after resizing the window

func center_grid_on_screen():
	
	container.position = get_viewport_rect().size / 2.0 - Vector2(width - 1, height - 1) * offset / 2.0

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

func _on_tile_pressed(grid_position: Vector2i):
	
	idle_time = 0.0
	if not is_swapping and not is_game_over:
		if first_touch != Vector2i(-1, -1):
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

func _process(delta: float) -> void:
	if is_swapping or is_game_over:
		idle_time = 0.0
		return
	idle_time += delta
	if idle_time >= HINT_IDLE_SECONDS:
		idle_time = 0.0
		_show_hint(false)

func _input(event):
	
	# 단순 마우스 커서 이동(hover)은 힌트 대기 시간을 초기화하지 않는다.
	# 클릭·드래그(버튼 누름)·키·터치만 활동으로 센다.
	if not (event is InputEventMouseMotion and event.button_mask == 0):
		idle_time = 0.0
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_restart_game()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		_on_hint_button_pressed()
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			if is_game_over:
				return
			if first_touch != Vector2i(-1, -1):
				var local_mouse_pos = container.get_local_mouse_position()
				calculate_swipe(local_mouse_pos)

func calculate_swipe(final_pos: Vector2):
	
	var difference = final_pos - grid_to_pixel(first_touch.x, first_touch.y)
	
	if difference.length() > 32:
		var other_touch = first_touch
		if abs(difference.x) > abs(difference.y): # Horizontal dragging
			other_touch.x += 1 if difference.x > 0 else -1
		else: # Vertical dragging
			other_touch.y += 1 if difference.y > 0 else -1
		
		if is_within_grid(other_touch):
			handle_swap_logic(first_touch, other_touch)
			Audio.play("res://sounds/tile-swap.ogg", false, randf_range(0.8, 1.2), 0.3)
	
	if first_touch != Vector2i(-1, -1):
		_set_tile_selected(first_touch, false)
	set_cursor(open_hand_cursor)
	first_touch = Vector2i(-1, -1)

# Game loop

func handle_swap_logic(pos_a: Vector2i, pos_b: Vector2i):
	
	if is_swapping or is_game_over:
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
		if award_progress:
			var first_wave := combo_count == 1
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
		
		for group in groups:
			for pos in group:
				var p: Vector2i = pos
				var piece = grid[p.x][p.y]
				if piece == null:
					continue
				var effect = sparkles_scene.instantiate()
				effect.position = piece.position
				container.add_child(effect)
				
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
	else:
		var deficit := maxi(goal_energy - energy, 0)
		result_label.text = "아깝다! 등불 에너지 %d 부족\n등불 에너지 %d / %d · 점수 %d · 같은 분수만 이은 라인 %d회 (에너지 0)\n힌트: %s" % [deficit, energy, goal_energy, score, same_only_lines, fail_hint]
		SaveGame.save_progress()
	result_label.visible = true
	result_backdrop.visible = true
	retry_button.visible = true
	result_map_button.visible = true
	retry_button.grab_focus()

func _restart_game() -> void:
	get_tree().reload_current_scene()

func _go_to_map() -> void:
	get_tree().change_scene_to_file("res://scenes/lantern_map.tscn")

func _on_hint_button_pressed() -> void:
	if is_swapping or is_game_over:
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
	if is_swapping or is_game_over:
		return
	var hint := _pick_hint_move()
	if hint.is_empty():
		return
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
