class_name UIKit
extends RefCounted

const BG := Color("0b1220")
const PANEL := Color("121c2e")
const PANEL_ALT := Color("18263c")
const COBALT := Color("3ec6ff")
const COBALT_DIM := Color("1d6f99")
const AMBER := Color("f0b429")
const TEXT := Color("e8eef7")
const MUTED := Color("9bb0c7")
const DANGER := Color("e05a4f")
const OK := Color("5dce8a")
const HP := Color("d4544a")
const MANA := Color("3aa0e0")
const STAMINA := Color("d4b04a")


static func apply_theme(root: Control) -> void:
	root.theme = build_theme()


static func build_theme() -> Theme:
	var theme := Theme.new()
	var font := ThemeDB.fallback_font
	theme.default_font = font
	theme.default_font_size = 16

	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.6))
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)

	theme.set_stylebox("panel", "PanelContainer", panel_box(PANEL, COBALT_DIM, 2, 8))
	theme.set_stylebox("normal", "Button", button_box(Color("1a2c46"), COBALT_DIM))
	theme.set_stylebox("hover", "Button", button_box(Color("234066"), COBALT))
	theme.set_stylebox("pressed", "Button", button_box(Color("2d5688"), AMBER))
	theme.set_stylebox("disabled", "Button", button_box(Color("1a2230"), Color("334155")))
	theme.set_stylebox("focus", "Button", button_box(Color("234066"), AMBER, 3))
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", AMBER)
	theme.set_color("font_disabled_color", "Button", Color("6b7c90"))
	theme.set_color("font_focus_color", "Button", AMBER)
	theme.set_constant("h_separation", "Button", 8)

	theme.set_stylebox("normal", "LineEdit", panel_box(Color("0d1626"), COBALT_DIM, 2, 6))
	theme.set_stylebox("focus", "LineEdit", panel_box(Color("0d1626"), AMBER, 2, 6))
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("caret_color", "LineEdit", AMBER)
	theme.set_color("font_placeholder_color", "LineEdit", MUTED)

	theme.set_stylebox("background", "ProgressBar", panel_box(Color("0a101a"), Color("243044"), 1, 4))
	theme.set_stylebox("fill", "ProgressBar", panel_box(COBALT, COBALT, 0, 4))

	theme.set_stylebox("panel", "ScrollContainer", panel_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0))
	return theme


static func panel_box(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box


static func button_box(bg: Color, border: Color, border_w: int = 2) -> StyleBoxFlat:
	var box := panel_box(bg, border, border_w, 6)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box


static func full_rect(node: Control) -> void:
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0


static func backdrop(parent: Control, art_key: String, dim: float = 0.45) -> TextureRect:
	var tex := TextureRect.new()
	full_rect(tex)
	tex.texture = load(GameData.art_path(art_key))
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tex)
	var shade := ColorRect.new()
	full_rect(shade)
	shade.color = Color(0.03, 0.05, 0.09, dim)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(shade)
	return tex


static func label(text: String, size: int = 16, color: Color = TEXT, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func button(text: String, min_h: float = 44.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_h)
	b.focus_mode = Control.FOCUS_ALL
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_box(PANEL, COBALT_DIM, 2, 8))
	return p


static func vbox(sep: int = 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func margin(child: Control, px: int = 16) -> MarginContainer:
	var m := MarginContainer.new()
	full_rect(m)
	m.add_theme_constant_override("margin_left", px)
	m.add_theme_constant_override("margin_right", px)
	m.add_theme_constant_override("margin_top", px)
	m.add_theme_constant_override("margin_bottom", px)
	m.add_child(child)
	return m


static func bar(fill: Color) -> ProgressBar:
	var p := ProgressBar.new()
	p.min_value = 0
	p.max_value = 100
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, 16)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill_box := panel_box(fill, fill, 0, 4)
	fill_box.content_margin_left = 0
	fill_box.content_margin_right = 0
	fill_box.content_margin_top = 0
	fill_box.content_margin_bottom = 0
	p.add_theme_stylebox_override("fill", fill_box)
	return p


static func art_rect(art_key: String, min_size: Vector2 = Vector2(180, 120)) -> TextureRect:
	var tex := TextureRect.new()
	tex.texture = load(GameData.art_path(art_key))
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.custom_minimum_size = min_size
	tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return tex


static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s


static func focus_first(root: Node) -> void:
	var buttons := root.find_children("*", "Button", true, false)
	for node in buttons:
		var b := node as Button
		if b and b.visible and not b.disabled and b.focus_mode != Control.FOCUS_NONE:
			b.grab_focus()
			return
	var edits := root.find_children("*", "LineEdit", true, false)
	for node in edits:
		var e := node as LineEdit
		if e and e.visible:
			e.grab_focus()
			return
