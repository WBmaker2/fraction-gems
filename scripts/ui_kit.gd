class_name UiKit
# 공통 UI 팔레트·스타일·버튼·아이콘 도우미. 지도·타이틀·설정·크레딧·일시정지가 같은 스타일을 쓴다.

const BG_COLOR := Color("1b1f3b")
const PANEL_BG := Color("232849")
const PANEL_DARK := Color("161b35")
const CARD_BG := Color("2a3057")
const CREAM := Color("fff4d6")
const INK := Color("2a2340")
const GOLD := Color("ffcf5c")
const MINT := Color("7ef0c0")
const MINT_DARK := Color("1f7a5c")
const MUTED := Color("9aa0c0")
const SOFT_TEXT := Color("cfd3ea")
const DANGER := Color("ef6b6b")

static func panel_style(bg: Color, border: Color = GOLD, border_width: int = 3, radius: int = 20, margin: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = margin
	sb.content_margin_bottom = margin
	return sb

static func button_style(bg: Color, radius: int = 12, border: Color = Color.TRANSPARENT, border_width: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb

static func style_button(button: Button, primary: bool = false, font_size: int = 19) -> void:
	button.add_theme_font_size_override("font_size", font_size)
	if primary:
		button.add_theme_stylebox_override("normal", button_style(GOLD, 12))
		button.add_theme_stylebox_override("hover", button_style(Color("ffe08a"), 12))
		button.add_theme_stylebox_override("pressed", button_style(Color("e0b24a"), 12))
		button.add_theme_stylebox_override("focus", button_style(Color("ffe9ad"), 12, Color.WHITE, 2))
		button.add_theme_color_override("font_color", INK)
		button.add_theme_color_override("font_hover_color", INK)
		button.add_theme_color_override("font_pressed_color", INK)
		button.add_theme_color_override("font_focus_color", INK)
	else:
		button.add_theme_stylebox_override("normal", button_style(Color("2a2340"), 12))
		button.add_theme_stylebox_override("hover", button_style(Color("3b3560"), 12))
		button.add_theme_stylebox_override("pressed", button_style(CARD_BG, 12, GOLD, 2))
		button.add_theme_stylebox_override("focus", button_style(Color("3b3560"), 12, GOLD, 2))
		button.add_theme_stylebox_override("disabled", button_style(Color("252a4a"), 12))
		button.add_theme_color_override("font_color", CREAM)
		button.add_theme_color_override("font_hover_color", CREAM)
		button.add_theme_color_override("font_pressed_color", GOLD)
		button.add_theme_color_override("font_focus_color", CREAM)
		button.add_theme_color_override("font_disabled_color", Color("7f86aa"))

static func make_button(text: String, primary: bool = false, font_size: int = 19, min_size: Vector2 = Vector2(0, 46)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	style_button(b, primary, font_size)
	return b

static func apply_icon(button: Button, icon_name: String, max_width: int = 24) -> void:
	var path := "res://art/icons/%s.svg" % icon_name
	if ResourceLoader.exists(path):
		button.icon = load(path)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", max_width)

static func make_label(text: String, font_size: int, color: Color = CREAM, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	return l

static func add_pulse(button: Button) -> void:
	for child in button.get_children():
		if child.name == "PulseRing":
			return
	var ring := Control.new()
	ring.name = "PulseRing"
	ring.set_script(load("res://scripts/pulse_ring.gd"))
	button.add_child(ring)

static func add_backdrop(root: Control, name: String = "Backdrop", alpha: float = 0.88) -> ColorRect:
	var bg := ColorRect.new()
	bg.name = name
	bg.color = Color(0.055, 0.071, 0.157, alpha)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(bg)
	return bg
