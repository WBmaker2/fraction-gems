extends Control

const SETTINGS_SCENE := preload("res://scenes/settings.tscn")
const CREDITS_SCENE := preload("res://scenes/credits.tscn")

# 별빛 등대 — 등불 지도 (Step 3.4, 분수 도감 Step 3.8, UI 다듬기 Phase 5)
# 등불 6개 카드: 해금/잠금, 별 1~3개, 최고 점수. 해금된 카드만 도전 가능.
# 분수 도감: 분모가 다른 등치 가족을 처음 터뜨리면 카드가 열린다.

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
const CARD_ROW_STEP := 244.0
const COLLECTION_PANEL_POS := Vector2(110, 40)
const COLLECTION_PANEL_SIZE := Vector2(1060, 640)
const COLLECTION_CARD_SIZE := Vector2(234, 132)
const COLLECTION_CARD_START := Vector2(38, 110)
const COLLECTION_CARD_GAP := Vector2(16, 14)

var _cards_layer: Control
var _progress_label: Label
var _collection_button: Button
var _collection_overlay: ColorRect
var _collection_count: Label
var _collection_cards: Control
var _collection_close_button: Button
var _family_catalog: Array = []
var _settings_panel: Control
var _credits_panel: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_family_catalog = _load_family_catalog()
	_build_static_ui()
	_build_overlays()
	_refresh()
	SettingsData.apply_text_scale(self)
	Feel.wire_buttons(self)

func _build_overlays() -> void:
	_settings_panel = SETTINGS_SCENE.instantiate()
	_settings_panel.name = "SettingsPanel"
	add_child(_settings_panel)

	_credits_panel = CREDITS_SCENE.instantiate()
	_credits_panel.name = "CreditsPanel"
	add_child(_credits_panel)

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

	var title_button := UiKit.make_button("타이틀", false, 17, Vector2(130, 46))
	title_button.name = "HomeButton"
	title_button.position = Vector2(24, 34)
	title_button.size = Vector2(130, 46)
	UiKit.apply_icon(title_button, "house", 20)
	title_button.pressed.connect(_on_title_pressed)
	add_child(title_button)

	var settings_button := UiKit.make_button("설정", false, 17, Vector2(110, 46))
	settings_button.name = "SettingsButton"
	settings_button.position = Vector2(166, 34)
	settings_button.size = Vector2(110, 46)
	UiKit.apply_icon(settings_button, "cog", 20)
	settings_button.pressed.connect(_open_settings)
	add_child(settings_button)

	var credits_button := UiKit.make_button("크레딧", false, 17, Vector2(110, 46))
	credits_button.name = "CreditsButton"
	credits_button.position = Vector2(288, 34)
	credits_button.size = Vector2(110, 46)
	UiKit.apply_icon(credits_button, "star", 20)
	credits_button.pressed.connect(_open_credits)
	add_child(credits_button)

	_collection_button = Button.new()
	_collection_button.name = "CollectionButton"
	_collection_button.position = Vector2(1034, 34)
	_collection_button.size = Vector2(206, 46)
	_collection_button.add_theme_font_size_override("font_size", 17)
	_collection_button.add_theme_stylebox_override("normal", _button_style(Color("2a2340")))
	_collection_button.add_theme_stylebox_override("hover", _button_style(Color("3b3560")))
	_collection_button.add_theme_stylebox_override("pressed", _button_style(GOLD))
	_collection_button.add_theme_color_override("font_color", CREAM)
	_collection_button.add_theme_color_override("font_hover_color", CREAM)
	_collection_button.add_theme_color_override("font_pressed_color", INK)
	_collection_button.pressed.connect(_open_collection)
	add_child(_collection_button)
	UiKit.apply_icon(_collection_button, "book_open", 22)

	_build_collection_overlay()

func _build_collection_overlay() -> void:
	_collection_overlay = ColorRect.new()
	_collection_overlay.name = "CollectionOverlay"
	_collection_overlay.color = Color(0.055, 0.071, 0.157, 0.9)
	_collection_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_collection_overlay.visible = false
	_collection_overlay.position = Vector2.ZERO
	_collection_overlay.size = Vector2(1280, 720)
	add_child(_collection_overlay)

	var panel := Panel.new()
	panel.name = "CollectionPanel"
	panel.position = COLLECTION_PANEL_POS
	panel.size = COLLECTION_PANEL_SIZE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("232849")
	panel_style.border_color = GOLD
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(24)
	panel.add_theme_stylebox_override("panel", panel_style)
	_collection_overlay.add_child(panel)

	var title := Label.new()
	title.name = "CollectionTitle"
	title.text = "분수 도감"
	title.position = Vector2(0, 16)
	title.size = Vector2(COLLECTION_PANEL_SIZE.x, 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", GOLD)
	panel.add_child(title)

	_collection_count = Label.new()
	_collection_count.name = "CollectionCount"
	_collection_count.position = Vector2(0, 64)
	_collection_count.size = Vector2(COLLECTION_PANEL_SIZE.x, 28)
	_collection_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_collection_count.add_theme_font_size_override("font_size", 19)
	_collection_count.add_theme_color_override("font_color", Color("cfd3ea"))
	panel.add_child(_collection_count)

	_collection_cards = Control.new()
	_collection_cards.name = "CollectionCards"
	_collection_cards.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_collection_cards)

	_collection_close_button = Button.new()
	_collection_close_button.name = "CollectionCloseButton"
	_collection_close_button.text = "닫기"
	_collection_close_button.position = Vector2((COLLECTION_PANEL_SIZE.x - 200) / 2.0, 572)
	_collection_close_button.size = Vector2(200, 44)
	_collection_close_button.add_theme_font_size_override("font_size", 20)
	_collection_close_button.add_theme_stylebox_override("normal", _button_style(GOLD))
	_collection_close_button.add_theme_stylebox_override("hover", _button_style(Color("ffe08a")))
	_collection_close_button.add_theme_stylebox_override("pressed", _button_style(Color("e0b24a")))
	_collection_close_button.add_theme_color_override("font_color", INK)
	_collection_close_button.add_theme_color_override("font_hover_color", INK)
	_collection_close_button.add_theme_color_override("font_pressed_color", INK)
	_collection_close_button.pressed.connect(_close_collection)
	panel.add_child(_collection_close_button)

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
		_refresh_collection_summary()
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
		card.position = CARD_START + Vector2(col * (CARD_SIZE.x + CARD_GAP.x), row * CARD_ROW_STEP)
		card.size = CARD_SIZE
		_cards_layer.add_child(card)
	_progress_label.text = "밝힌 등불 %d / %d" % [cleared_count, lanterns.size()]
	_refresh_collection_summary()
	Feel.wire_buttons(_cards_layer)
	SettingsData.apply_text_scale(_cards_layer)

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
	button.custom_minimum_size = Vector2(0, 44)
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
	if Transition.is_busy():
		return
	SaveGame.selected_lantern_id = lantern_id
	Feel.sfx(&"menu_confirm")
	Transition.change_scene("res://scenes/main.tscn")

func _on_title_pressed() -> void:
	if Transition.is_busy():
		return
	SaveGame.selected_lantern_id = ""
	Feel.sfx(&"menu_back")
	Transition.change_scene("res://scenes/title.tscn")

func _open_settings() -> void:
	if _settings_panel != null:
		_settings_panel.open()

func _open_credits() -> void:
	if _credits_panel != null:
		_credits_panel.open("credits")

# ── 분수 도감 (Step 3.8) ──────────────────────────────────────────────

func _load_family_catalog() -> Array:
	var by_family := {}
	for lantern in StageData.load_all():
		var tiles = lantern.get("tiles", [])
		if typeof(tiles) != TYPE_ARRAY:
			continue
		for tile in tiles:
			if typeof(tile) != TYPE_DICTIONARY:
				continue
			var num := int(tile.get("num", 0))
			var den := int(tile.get("den", 0))
			if num <= 0 or den <= 0:
				continue
			var key := Frac.family_key(num, den)
			if not by_family.has(key):
				by_family[key] = {}
			by_family[key][Frac.label(num, den)] = true
	var families: Array = []
	for key in by_family.keys():
		var labels: Array = by_family[key].keys()
		labels.sort_custom(_sort_fraction_label)
		families.append({"key": str(key), "labels": labels})
	families.sort_custom(_sort_family_entry)
	return families

func _sort_fraction_label(a: String, b: String) -> bool:
	var ap := a.split("/")
	var bp := b.split("/")
	if ap.size() < 2 or bp.size() < 2:
		return a < b
	if int(ap[1]) != int(bp[1]):
		return int(ap[1]) < int(bp[1])
	return int(ap[0]) < int(bp[0])

func _sort_family_entry(a: Dictionary, b: Dictionary) -> bool:
	var a_key := str(a.get("key", ""))
	var b_key := str(b.get("key", ""))
	var ap := a_key.split("/")
	var bp := b_key.split("/")
	if ap.size() < 2 or bp.size() < 2:
		return a_key < b_key
	var left := int(ap[0]) * int(bp[1])
	var right := int(bp[0]) * int(ap[1])
	if left != right:
		return left < right
	return a_key < b_key

func _found_family_count() -> int:
	var found := 0
	for entry in _family_catalog:
		if SaveGame.discovered_families.has(str(entry.get("key", ""))):
			found += 1
	return found

func _refresh_collection_summary() -> void:
	if _collection_button == null:
		return
	var total := _family_catalog.size()
	var found := _found_family_count()
	_collection_button.text = "분수 도감 %d / %d" % [found, total]

func _open_collection() -> void:
	_refresh_collection_cards()
	_collection_overlay.visible = true
	_collection_close_button.grab_focus()

func _close_collection() -> void:
	_collection_overlay.visible = false
	_collection_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if _collection_overlay != null and _collection_overlay.visible and event.is_action_pressed("ui_cancel"):
		_close_collection()
		get_viewport().set_input_as_handled()

func _refresh_collection_cards() -> void:
	for child in _collection_cards.get_children():
		_collection_cards.remove_child(child)
		child.queue_free()
	var found := 0
	var total := _family_catalog.size()
	for i in _family_catalog.size():
		var entry: Dictionary = _family_catalog[i]
		var key := str(entry.get("key", ""))
		var is_found: bool = SaveGame.discovered_families.has(key)
		if is_found:
			found += 1
		var card := _build_family_card(entry, is_found)
		card.name = "FamilyCard%d" % (i + 1)
		var col := i % 4
		@warning_ignore("integer_division")
		var row := i / 4
		card.position = COLLECTION_CARD_START + Vector2(col * (COLLECTION_CARD_SIZE.x + COLLECTION_CARD_GAP.x), row * (COLLECTION_CARD_SIZE.y + COLLECTION_CARD_GAP.y))
		card.size = COLLECTION_CARD_SIZE
		_collection_cards.add_child(card)
	_collection_count.text = "분모가 다른 등치 가족을 처음 터뜨리면 카드가 열려요 · 발견 %d / %d" % [found, total]

func _build_family_card(entry: Dictionary, is_found: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = CREAM if is_found else Color("1c2240")
	sb.border_color = GOLD if is_found else Color("3a416b")
	sb.set_border_width_all(3 if is_found else 2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", sb)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)

	var title := Label.new()
	title.name = "FamilyTitle"
	title.text = ("%s 가족" % str(entry.get("key", ""))) if is_found else "??? 가족"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", INK if is_found else Color("9aa0c0"))
	box.add_child(title)

	var labels := Label.new()
	labels.name = "FamilyLabels"
	labels.text = str(" · ".join(entry.get("labels", []))) if is_found else "· · ·"
	labels.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	labels.custom_minimum_size = Vector2(0, 42)
	labels.add_theme_font_size_override("font_size", 16)
	labels.add_theme_color_override("font_color", Color("3a3452") if is_found else Color("697096"))
	box.add_child(labels)

	var status := Label.new()
	status.name = "FamilyStatus"
	status.text = "발견 완료" if is_found else "아직 발견하지 못했어요"
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_color", Color("1f7a5c") if is_found else Color("7f86aa"))
	box.add_child(status)
	return card
