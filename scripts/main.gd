extends Node2D

@export_subgroup("Properties")
@export var width: int = 8
@export var height: int = 8
@export var offset: int = 68

@export_subgroup("Scenes")
@export var tile_scene: PackedScene 
@export var sparkles_scene: PackedScene

@export_subgroup("Tiles")
@export var textures: Array[Texture2D] 

@export_subgroup("Cursors")
@export var open_hand_cursor: Texture2D
@export var closed_hand_cursor: Texture2D

@onready var container = $Board

# State

var grid = []
var first_touch = Vector2i(-1, -1)
var is_swapping = false
var combo_count: int = 0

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
	
	setup_grid_array() 
	process_board_state()
	
	center_grid_on_screen() 
	
	get_viewport().size_changed.connect(center_grid_on_screen)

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
		
	# Spawn initial pieces
	
	for x in width:
		for y in height:
			spawn_at(x, y)

# Spawn a new tile at a certain grid position

func spawn_at(x, y):
	
	var created_piece = tile_scene.instantiate() 
	var fraction: Vector2i = FRACTION_POOL[randi_range(0, FRACTION_POOL.size() - 1)]
	created_piece.setup_fraction(fraction.x, fraction.y)
	
	container.add_child(created_piece) 
	
	created_piece.tile_pressed.connect(_on_tile_pressed) 
	created_piece.grid_position = Vector2i(x, y) 
	created_piece.position = grid_to_pixel(x, y) 
	
	grid[x][y] = created_piece

# Interaction

func _on_tile_pressed(grid_position: Vector2i):
	
	if not is_swapping:
		first_touch = grid_position
		set_cursor(closed_hand_cursor)

func _input(event):
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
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
	
	set_cursor(open_hand_cursor)
	first_touch = Vector2i(-1, -1)

# Game loop

func handle_swap_logic(pos_a: Vector2i, pos_b: Vector2i):
	
	is_swapping = true
	swap_pieces(pos_a, pos_b)
	
	await get_tree().create_timer(0.3).timeout
	
	if not MatchRules.find_match_groups(grid).is_empty():
		process_board_state()
	else:
		swap_pieces(pos_a, pos_b)
		Audio.play("res://sounds/tile-swap.ogg", false, 2, 0.3)
		_shake_tiles(pos_a, pos_b)
		await get_tree().create_timer(0.3).timeout
		is_swapping = false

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

func process_board_state():
	
	combo_count = 0 
	var groups = MatchRules.find_match_groups(grid)
	
	while groups.size() > 0:
		combo_count += 1
		Audio.play("res://sounds/tile-match.ogg", true, 1.0 + (combo_count * 0.1))
		var result = MatchRules.score_groups(groups, grid, combo_count)
		print("combo=%d groups=%d energy=%d bonus=%d score=%d mixed=%d same_only=%d" % [combo_count, groups.size(), result.energy, result.bonus, result.score, result.mixed_groups, result.same_only_groups])
		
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
	
	is_swapping = false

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
