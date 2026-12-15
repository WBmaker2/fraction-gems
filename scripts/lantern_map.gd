extends Control

# 별빛 등대 — 등불 지도 (Step 3.4)
# 등불 6개 카드: 해금/잠금, 별 1~3개, 최고 점수. 해금된 카드만 도전 가능.

const BG_COLOR := Color("1b1f3b")
const CREAM := Color("fff4d6")
const INK := Color("2a2340")
const GOLD := Color("ffcf5c")
const MUTED := Color("6f6a86")
const LOCKED_BG := Color("252a4a")
const LOCKED_TEXT := Color("9aa0c0")
const CARD_SIZE := Vector2(356, 214)
const CARD_START := Vector2(82, 166)
const CARD_GAP := Vector2(24, 14)

var _cards_layer: Control
var _progress_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_static_ui()
	_refresh()

func _build_static_ui() -> void:
	var bg := ColorRect.new()
	bg.name = "Background"
	bg.color = BG_COLOR
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var title := Label.new()
	title.name = "Title"
	title.text = "별빛 등대 — 등불 지도"
	title.position = Vector2(0, 28)
	title.size = Vector2(1280, 58)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", CREAM)
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "등불을 골라 분수 보석을 밝혀 보세요"
	subtitle.position = Vector2(0, 92)
	subtitle.size = Vector2(1280, 30)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("cfd3ea"))
	add_child(subtitle)

	_progress_label = Label.new()
	_progress_label.name = "ProgressLabel"
	_progress_label.position = Vector2(0, 128)
	_progress_label.size = Vector2(1280, 28)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_size_override("font_size", 20)
	_progress_label.add_theme_color_override("font_color", GOLD)
	add_child(_progress_label)

	_cards_layer = Control.new()
	_cards_layer.name = "Cards"
	_cards_layer.position = Vector2.ZERO
	_cards_layer.size = Vector2(1280, 720)
	_cards_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cards_layer)

	var tip := Label.new()
	tip.name = "Tip"
	tip.text = "등불 1을 밝히면 등불 2가 열려요 · 별은 남은 이동과 초과 에너지에 따라 최대 3개!"
	tip.position = Vector2(0, 650)
	tip.size = Vector2(1280, 30)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.add_theme_font_size_override("font_size", 18)
	tip.add_theme_color_override("font_color", Color("cfd3ea"))
	add_child(tip)

func _refresh() -> void:
	for child in _cards_layer.get_children():
		_cards_layer.remove_child(child)
		child.queue_free()
	var lanterns := StageData.load_all()
	var cleared_count := 0
	if lanterns.is_empty():
		var empty := Label.new()
		empty.text = "등불 데이터를 불러오지 못했어요. data/stages.json을 확인해 주세요."
		empty.position = Vector2(0, 330)
		empty.size = Vector2(1280, 40)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_theme_font_size_override("font_size", 24)
		empty.add_theme_color_override("font_color", CREAM)
		_cards_layer.add_child(empty)
		_progress_label.text = "밝힌 등불 0 / 0"
		return
	for i in lanterns.size():
		var lantern: Dictionary = lanterns[i]
		var index: int = i + 1
		var unlocked: bool = SaveGame.is_unlocked(index)
		var record: Dictionary = SaveGame.get_record(str(lantern.get("id", "")))
		if bool(record.get("cleared", false)):
			cleared_count += 1
		var card := _build_card(lantern, index, unlocked, record)
		var col: int = i % 3
		@warning_ignore("integer_division")
		var row: int = i / 3
		card.position = CARD_START + Vector2(col * (CARD_SIZE.x + CARD_GAP.x), row * (CARD_SIZE.y + CARD_GAP.y))
		card.size = CARD_SIZE
		_cards_layer.add_child(card)
	_progress_label.text = "밝힌 등불 %d / %d" % [cleared_count, lanterns.size()]

func _build_card(lantern: Dictionary, index: int, unlocked: bool, record: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "LanternCard%d" % index
	card.custom_minimum_size = CARD_SIZE
	card.add_theme_stylebox_override("panel", _card_style(unlocked, bool(record.get("cleared", false))))
	
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	card.add_child(margin)
	
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	
	var eyebrow := Label.new()
	eyebrow.text = "등불 %d" % index
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", GOLD if unlocked else LOCKED_TEXT)
	box.add_child(eyebrow)
	
	var title := Label.new()
	title.text = str(lantern.get("title", "등불 %d" % index))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size = Vector2(0, 46)
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", INK if unlocked else LOCKED_TEXT)
	box.add_child(title)
	
	var meta := Label.new()
	meta.text = "%d×%d · 이동 %d · 목표 %d" % [int(lantern.get("cols", 7)), int(lantern.get("rows", 7)), int(lantern.get("moves", 16)), int(lantern.get("goal_energy", 8))]
	meta.add_theme_font_size_override("font_size", 14)
	meta.add_theme_color_override("font_color", MUTED if unlocked else LOCKED_TEXT)
	box.add_child(meta)
	
	var cleared := bool(record.get("cleared", false))
	var stars := clampi(int(record.get("stars", 0)), 0, 3)
	var state_label := Label.new()
	if not unlocked:
		state_label.text = "잠금"
		state_label.add_theme_font_size_override("font_size", 20)
		state_label.add_theme_color_override("font_color", LOCKED_TEXT)
	else:
		state_label.text = "★".repeat(stars) + "☆".repeat(3 - stars)
		state_label.add_theme_font_size_override("font_size", 24)
		state_label.add_theme_color_override("font_color", Color("b17a10") if cleared else MUTED)
	box.add_child(state_label)
	
	var record_label := Label.new()
	if not unlocked:
		record_label.text = "이전 등불을 밝히면 열려요"
		record_label.add_theme_color_override("font_color", LOCKED_TEXT)
	elif cleared:
		record_label.text = "최고 점수 %d점" % int(record.get("best_score", 0))
		record_label.add_theme_color_override("font_color", INK)
	else:
		record_label.text = "아직 밝히지 않았어요"
		record_label.add_theme_color_override("font_color", MUTED)
	record_label.add_theme_font_size_override("font_size", 14)
	box.add_child(record_label)
	
	var button := Button.new()
	button.name = "PlayButton"
	button.custom_minimum_size = Vector2(0, 40)
	button.add_theme_font_size_override("font_size", 17)
	button.disabled = not unlocked
	if not unlocked:
		button.text = "잠금"
		button.add_theme_stylebox_override("disabled", _button_style(Color("343a5c")))
		button.add_theme_color_override("font_disabled_color", Color("7f86aa"))
	else:
		button.text = "다시 도전" if cleared else "도전하기"
		button.add_theme_stylebox_override("normal", _button_style(Color("2a2340")))
		button.add_theme_stylebox_override("hover", _button_style(Color("3b3560")))
		button.add_theme_stylebox_override("pressed", _button_style(GOLD))
		button.add_theme_color_override("font_color", CREAM)
		button.add_theme_color_override("font_hover_color", CREAM)
		button.add_theme_color_override("font_pressed_color", INK)
		button.pressed.connect(_on_lantern_pressed.bind(str(lantern.get("id", "lantern-1"))))
	box.add_child(button)
	return card

func _card_style(unlocked: bool, cleared: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = CREAM if unlocked else LOCKED_BG
	sb.border_color = GOLD if (unlocked and cleared) else (Color("e2d3ad") if unlocked else Color("3a416b"))
	sb.set_border_width_all(3 if (unlocked and cleared) else 2)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	return sb

func _button_style(bg: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb

func _on_lantern_pressed(lantern_id: String) -> void:
	SaveGame.selected_lantern_id = lantern_id
	get_tree().change_scene_to_file("res://scenes/main.tscn")
